/*
 * SimpleGraphic - Memory Budget Manager
 * Tracks native memory usage and enforces a 15% system RAM budget.
 * No global state beyond atomic counters - safe across Lua Restart().
 */

#ifndef SG_MEMORY_H
#define SG_MEMORY_H

#include <stddef.h>
#include <stdbool.h>

#ifdef __cplusplus
extern "C" {
#endif

/* Initialize memory subsystem (queries system RAM, sets budget) */
void     sg_memory_init(void);

/* Shutdown memory subsystem */
void     sg_memory_shutdown(void);

/* Get memory budget in bytes (system RAM * 0.15) */
size_t   sg_memory_get_budget(void);

/* Get current tracked memory usage in bytes */
size_t   sg_memory_get_usage(void);

/* Check if allocation of sz bytes would stay within budget */
bool     sg_memory_can_alloc(size_t sz);

/* Tracked malloc: allocates and adds sz to usage counter */
void*    sg_memory_alloc(size_t sz);

/* Tracked realloc: adjusts usage counter by (new_sz - old_sz) */
void*    sg_memory_realloc(void* ptr, size_t old_sz, size_t new_sz);

/* Tracked free: frees ptr and subtracts sz from usage counter */
void     sg_memory_free(void* ptr, size_t sz);

/* Track an externally-allocated block (add sz to usage counter) */
void     sg_memory_track(size_t sz);

/* Untrack an externally-allocated block (subtract sz from usage counter) */
void     sg_memory_untrack(size_t sz);

#ifdef __cplusplus
}
#endif

#endif /* SG_MEMORY_H */
