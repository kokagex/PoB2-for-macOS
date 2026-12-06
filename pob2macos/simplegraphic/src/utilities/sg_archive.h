/*
 * SimpleGraphic - SGPAK Archive Reader
 * Reads .sgpak archive files via mmap. No global state.
 * Archive handles are opaque - lifecycle managed by Lua via package.loaded.
 *
 * SGPAK format:
 *   Header (24B) | Entry Table (32B * N) | Data Section | String Table
 */

#ifndef SG_ARCHIVE_H
#define SG_ARCHIVE_H

#include <stddef.h>
#include <stdbool.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/* Opaque archive handle */
typedef struct SGArchive SGArchive;

/*
 * Open an archive file. Returns NULL on failure with error printed to stderr.
 * Validates magic, version, and CRC32. No silent failures.
 */
SGArchive* sg_archive_open(const char* path);

/*
 * Close archive and munmap. handle becomes invalid after this call.
 */
void sg_archive_close(SGArchive* archive);

/*
 * Check if archive contains an entry for the given path.
 * Returns 1 if found, 0 if not found.
 */
int sg_archive_contains(SGArchive* archive, const char* path);

/*
 * Read an entry from the archive. Decompresses if needed.
 * Returns newly allocated buffer (caller must free with sg_archive_free_data).
 * Returns NULL on failure with error printed to stderr.
 * out_size receives the decompressed size.
 */
void* sg_archive_read(SGArchive* archive, const char* path, size_t* out_size);

/*
 * Free data returned by sg_archive_read.
 */
void sg_archive_free_data(void* data, size_t size);

/*
 * Get number of entries in archive.
 */
int sg_archive_entry_count(SGArchive* archive);

/* ===== SGPAK Format Structures (for pak_builder compatibility) ===== */

#define SGPAK_MAGIC       0x4B504753  /* "SGPK" little-endian */
#define SGPAK_VERSION     1
#define SGPAK_HEADER_SIZE 24
#define SGPAK_ENTRY_SIZE  32

#define SGPAK_FLAG_ZSTD   0x01  /* Entry is zstd-compressed */
#define SGPAK_FLAG_RAW    0x00  /* Entry is stored raw */

typedef struct __attribute__((packed)) {
    uint32_t magic;              /* "SGPK" = 0x4B504753 */
    uint32_t version;            /* Format version (1) */
    uint32_t entry_count;        /* Number of entries */
    uint64_t string_table_offset;/* Byte offset to string table */
    uint32_t flags;              /* Reserved */
} SGPakHeader;

typedef struct __attribute__((packed)) {
    uint64_t path_hash;          /* FNV-1a 64-bit hash of path */
    uint32_t string_offset;      /* Offset into string table */
    uint64_t data_offset;        /* Offset into data section */
    uint32_t compressed_size;    /* Size in archive */
    uint32_t original_size;      /* Decompressed size */
    uint32_t flags;              /* SGPAK_FLAG_ZSTD or SGPAK_FLAG_RAW */
} SGPakEntry;

#ifdef __cplusplus
}
#endif

#endif /* SG_ARCHIVE_H */
