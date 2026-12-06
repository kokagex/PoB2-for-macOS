/*
 * SimpleGraphic - Memory Budget Manager
 * Queries macOS system RAM via sysctl and enforces 15% budget.
 */

#include "sg_memory.h"
#include <sys/types.h>
#include <sys/sysctl.h>
#include <stdio.h>
#include <stdlib.h>
#include <stdatomic.h>

static size_t s_total_ram = 0;
static size_t s_budget = 0;
static _Atomic size_t s_usage = 0;
static bool s_initialized = false;

void sg_memory_init(void) {
    if (s_initialized) return;

    int mib[2] = { CTL_HW, HW_MEMSIZE };
    size_t len = sizeof(s_total_ram);
    if (sysctl(mib, 2, &s_total_ram, &len, NULL, 0) != 0) {
        /* sysctl failed - assume 8GB as safe default */
        s_total_ram = (size_t)8 * 1024 * 1024 * 1024;
        fprintf(stderr, "SG_Memory: sysctl failed, assuming 8GB RAM\n");
    }

    s_budget = s_total_ram * 15 / 100;
    atomic_store(&s_usage, 0);
    s_initialized = true;

    printf("SG_Memory: RAM=%zuMB, Budget=%zuMB (15%%)\n",
           s_total_ram / (1024 * 1024), s_budget / (1024 * 1024));
}

void sg_memory_shutdown(void) {
    size_t final_usage = atomic_load(&s_usage);
    if (final_usage > 0) {
        fprintf(stderr, "SG_Memory: %zuKB still tracked at shutdown\n",
                final_usage / 1024);
    }
    atomic_store(&s_usage, 0);
    s_initialized = false;
}

size_t sg_memory_get_budget(void) {
    return s_budget;
}

size_t sg_memory_get_usage(void) {
    return atomic_load(&s_usage);
}

bool sg_memory_can_alloc(size_t sz) {
    return (atomic_load(&s_usage) + sz) <= s_budget;
}

void* sg_memory_alloc(size_t sz) {
    if (sz == 0) return NULL;
    void* ptr = malloc(sz);
    if (ptr) {
        atomic_fetch_add(&s_usage, sz);
    }
    return ptr;
}

void* sg_memory_realloc(void* ptr, size_t old_sz, size_t new_sz) {
    if (new_sz == 0) {
        sg_memory_free(ptr, old_sz);
        return NULL;
    }
    void* new_ptr = realloc(ptr, new_sz);
    if (new_ptr) {
        if (new_sz > old_sz) {
            atomic_fetch_add(&s_usage, new_sz - old_sz);
        } else {
            atomic_fetch_sub(&s_usage, old_sz - new_sz);
        }
    }
    return new_ptr;
}

void sg_memory_free(void* ptr, size_t sz) {
    if (!ptr || sz == 0) return;
    free(ptr);
    atomic_fetch_sub(&s_usage, sz);
}

void sg_memory_track(size_t sz) {
    if (sz > 0) {
        atomic_fetch_add(&s_usage, sz);
    }
}

void sg_memory_untrack(size_t sz) {
    if (sz > 0) {
        atomic_fetch_sub(&s_usage, sz);
    }
}
