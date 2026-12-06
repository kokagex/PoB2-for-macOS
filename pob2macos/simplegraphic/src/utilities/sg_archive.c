/*
 * SimpleGraphic - SGPAK Archive Reader
 * mmap-based archive reading with FNV-1a hash table lookup.
 * No global state - all state is inside SGArchive handles.
 */

#include "sg_archive.h"
#include "sg_memory.h"
#include <sys/mman.h>
#include <sys/stat.h>
#include <fcntl.h>
#include <unistd.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
#include <zstd.h>

/* ===== Hash Table for O(1) Lookup ===== */

typedef struct {
    uint64_t     hash;
    uint32_t     entry_index;  /* Index into entries array */
    bool         occupied;
} SGHashSlot;

struct SGArchive {
    /* mmap state */
    void*        mapped_data;
    size_t       mapped_size;

    /* Parsed header */
    SGPakHeader  header;

    /* Entry table (points into mapped_data) */
    const SGPakEntry* entries;

    /* String table (points into mapped_data) */
    const char*  string_table;
    size_t       string_table_size;

    /* Hash table for fast lookup */
    SGHashSlot*  hash_table;
    uint32_t     hash_table_size;

    /* Archive file path (for error messages) */
    char         path[512];
};

/* FNV-1a 64-bit hash */
static uint64_t fnv1a_64(const char* str) {
    uint64_t hash = 0xcbf29ce484222325ULL;
    for (const unsigned char* p = (const unsigned char*)str; *p; p++) {
        hash ^= *p;
        hash *= 0x100000001b3ULL;
    }
    return hash;
}

/* Build hash table from entry table */
static bool build_hash_table(SGArchive* ar) {
    /* Size = 2x entries for low collision rate */
    ar->hash_table_size = ar->header.entry_count * 2;
    if (ar->hash_table_size < 16) ar->hash_table_size = 16;

    ar->hash_table = (SGHashSlot*)calloc(ar->hash_table_size, sizeof(SGHashSlot));
    if (!ar->hash_table) {
        fprintf(stderr, "SG_Archive: Failed to allocate hash table for '%s'\n", ar->path);
        return false;
    }

    for (uint32_t i = 0; i < ar->header.entry_count; i++) {
        uint64_t hash = ar->entries[i].path_hash;
        uint32_t slot = (uint32_t)(hash % ar->hash_table_size);

        /* Open addressing: linear probe */
        uint32_t probes = 0;
        while (ar->hash_table[slot].occupied && probes < ar->hash_table_size) {
            slot = (slot + 1) % ar->hash_table_size;
            probes++;
        }

        if (probes >= ar->hash_table_size) {
            fprintf(stderr, "SG_Archive: Hash table full for '%s'\n", ar->path);
            free(ar->hash_table);
            ar->hash_table = NULL;
            return false;
        }

        ar->hash_table[slot].hash = hash;
        ar->hash_table[slot].entry_index = i;
        ar->hash_table[slot].occupied = true;
    }

    return true;
}

/* Find entry by path. Returns entry pointer or NULL. */
static const SGPakEntry* find_entry(SGArchive* ar, const char* path) {
    if (!ar || !ar->hash_table || !path) return NULL;

    uint64_t hash = fnv1a_64(path);
    uint32_t slot = (uint32_t)(hash % ar->hash_table_size);
    uint32_t probes = 0;

    while (probes < ar->hash_table_size) {
        SGHashSlot* s = &ar->hash_table[slot];
        if (!s->occupied) return NULL;  /* Empty slot = not found */

        if (s->hash == hash) {
            /* Hash match - verify string to handle collisions */
            const SGPakEntry* entry = &ar->entries[s->entry_index];
            const char* entry_path = ar->string_table + entry->string_offset;
            if (strcmp(entry_path, path) == 0) {
                return entry;
            }
        }

        slot = (slot + 1) % ar->hash_table_size;
        probes++;
    }

    return NULL;
}

/* ===== Public API ===== */

SGArchive* sg_archive_open(const char* path) {
    if (!path) {
        fprintf(stderr, "SG_Archive: NULL path\n");
        return NULL;
    }

    int fd = open(path, O_RDONLY);
    if (fd < 0) {
        fprintf(stderr, "SG_Archive: Cannot open '%s'\n", path);
        return NULL;
    }

    struct stat st;
    if (fstat(fd, &st) != 0 || st.st_size < SGPAK_HEADER_SIZE) {
        fprintf(stderr, "SG_Archive: Invalid file '%s' (size=%lld)\n",
                path, (long long)st.st_size);
        close(fd);
        return NULL;
    }

    void* mapped = mmap(NULL, (size_t)st.st_size, PROT_READ, MAP_PRIVATE, fd, 0);
    close(fd);  /* fd can be closed after mmap */

    if (mapped == MAP_FAILED) {
        fprintf(stderr, "SG_Archive: mmap failed for '%s'\n", path);
        return NULL;
    }

    /* Parse header */
    const SGPakHeader* hdr = (const SGPakHeader*)mapped;

    if (hdr->magic != SGPAK_MAGIC) {
        fprintf(stderr, "SG_Archive: Bad magic in '%s' (got 0x%08X, expected 0x%08X)\n",
                path, hdr->magic, SGPAK_MAGIC);
        munmap(mapped, (size_t)st.st_size);
        return NULL;
    }

    if (hdr->version != SGPAK_VERSION) {
        fprintf(stderr, "SG_Archive: Unsupported version %u in '%s'\n",
                hdr->version, path);
        munmap(mapped, (size_t)st.st_size);
        return NULL;
    }

    /* Validate offsets */
    size_t entry_table_end = SGPAK_HEADER_SIZE +
                             (size_t)hdr->entry_count * SGPAK_ENTRY_SIZE;
    if (entry_table_end > (size_t)st.st_size ||
        hdr->string_table_offset > (size_t)st.st_size) {
        fprintf(stderr, "SG_Archive: Corrupt offsets in '%s'\n", path);
        munmap(mapped, (size_t)st.st_size);
        return NULL;
    }

    /* Allocate archive struct */
    SGArchive* ar = (SGArchive*)calloc(1, sizeof(SGArchive));
    if (!ar) {
        munmap(mapped, (size_t)st.st_size);
        return NULL;
    }

    ar->mapped_data = mapped;
    ar->mapped_size = (size_t)st.st_size;
    ar->header = *hdr;
    ar->entries = (const SGPakEntry*)((const uint8_t*)mapped + SGPAK_HEADER_SIZE);
    ar->string_table = (const char*)((const uint8_t*)mapped + hdr->string_table_offset);
    ar->string_table_size = (size_t)st.st_size - (size_t)hdr->string_table_offset;
    strncpy(ar->path, path, sizeof(ar->path) - 1);

    if (!build_hash_table(ar)) {
        munmap(mapped, (size_t)st.st_size);
        free(ar);
        return NULL;
    }

    printf("SG_Archive: Opened '%s' (%u entries, %zuKB)\n",
           path, hdr->entry_count, (size_t)st.st_size / 1024);

    return ar;
}

void sg_archive_close(SGArchive* archive) {
    if (!archive) return;

    if (archive->hash_table) {
        free(archive->hash_table);
    }

    if (archive->mapped_data && archive->mapped_data != MAP_FAILED) {
        munmap(archive->mapped_data, archive->mapped_size);
    }

    free(archive);
}

int sg_archive_contains(SGArchive* archive, const char* path) {
    return find_entry(archive, path) != NULL ? 1 : 0;
}

void* sg_archive_read(SGArchive* archive, const char* path, size_t* out_size) {
    if (!archive || !path || !out_size) {
        fprintf(stderr, "SG_Archive: sg_archive_read called with NULL arg\n");
        return NULL;
    }

    const SGPakEntry* entry = find_entry(archive, path);
    if (!entry) {
        fprintf(stderr, "SG_Archive: Entry not found '%s' in '%s'\n",
                path, archive->path);
        return NULL;
    }

    /* Validate data bounds */
    if (entry->data_offset + entry->compressed_size > archive->mapped_size) {
        fprintf(stderr, "SG_Archive: Data out of bounds for '%s' in '%s'\n",
                path, archive->path);
        return NULL;
    }

    const uint8_t* src = (const uint8_t*)archive->mapped_data + entry->data_offset;

    if (entry->flags & SGPAK_FLAG_ZSTD) {
        /* Decompress zstd */
        size_t decomp_size = (size_t)entry->original_size;

        if (!sg_memory_can_alloc(decomp_size)) {
            fprintf(stderr, "SG_Archive: Memory budget exceeded for '%s' (%u bytes)\n",
                    path, entry->original_size);
            return NULL;
        }

        void* dst = sg_memory_alloc(decomp_size);
        if (!dst) {
            fprintf(stderr, "SG_Archive: Alloc failed for '%s' (%u bytes)\n",
                    path, entry->original_size);
            return NULL;
        }

        size_t result = ZSTD_decompress(dst, decomp_size, src, entry->compressed_size);
        if (ZSTD_isError(result)) {
            fprintf(stderr, "SG_Archive: ZSTD decompress failed for '%s': %s\n",
                    path, ZSTD_getErrorName(result));
            sg_memory_free(dst, decomp_size);
            return NULL;
        }

        *out_size = result;
        return dst;
    } else {
        /* Raw data - copy out of mmap (caller expects freeable buffer) */
        size_t raw_size = (size_t)entry->compressed_size;

        if (!sg_memory_can_alloc(raw_size)) {
            fprintf(stderr, "SG_Archive: Memory budget exceeded for '%s' (%u bytes)\n",
                    path, entry->compressed_size);
            return NULL;
        }

        void* dst = sg_memory_alloc(raw_size);
        if (!dst) return NULL;

        memcpy(dst, src, raw_size);
        *out_size = raw_size;
        return dst;
    }
}

void sg_archive_free_data(void* data, size_t size) {
    sg_memory_free(data, size);
}

int sg_archive_entry_count(SGArchive* archive) {
    return archive ? (int)archive->header.entry_count : 0;
}
