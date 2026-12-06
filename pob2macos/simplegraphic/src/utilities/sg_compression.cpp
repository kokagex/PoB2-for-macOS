/*
 * SimpleGraphic - Compression Utilities
 * zlib compression/decompression
 */

#include "sg_internal.h"
#include <zlib.h>
#include <stdlib.h>
#include <string.h>

// Static buffers for returned data (caller doesn't free)
static char* s_inflateBuffer = NULL;
static size_t s_inflateBufferSize = 0;
static char* s_deflateBuffer = NULL;
static size_t s_deflateBufferSize = 0;

/* ===== Public API ===== */

const char* Inflate(const char* data, int dataLen, int* outLen) {
    if (!data || dataLen <= 0 || !outLen) {
        if (outLen) *outLen = 0;
        return NULL;
    }

    // Start with 4x input size, grow as needed
    size_t bufSize = (size_t)dataLen * 4;
    if (bufSize < 1024) bufSize = 1024;

    z_stream strm;
    memset(&strm, 0, sizeof(strm));
    strm.next_in = (Bytef*)data;
    strm.avail_in = (uInt)dataLen;

    // Use raw inflate (-MAX_WBITS) to match PoB's format
    int ret = inflateInit2(&strm, -MAX_WBITS);
    if (ret != Z_OK) {
        *outLen = 0;
        return NULL;
    }

    // Allocate/grow static buffer
    if (bufSize > s_inflateBufferSize) {
        free(s_inflateBuffer);
        s_inflateBuffer = (char*)malloc(bufSize);
        s_inflateBufferSize = bufSize;
    }

    size_t totalOut = 0;
    do {
        if (totalOut >= s_inflateBufferSize) {
            s_inflateBufferSize *= 2;
            char* newBuf = (char*)realloc(s_inflateBuffer, s_inflateBufferSize);
            if (!newBuf) {
                inflateEnd(&strm);
                *outLen = 0;
                return NULL;
            }
            s_inflateBuffer = newBuf;
        }
        strm.next_out = (Bytef*)(s_inflateBuffer + totalOut);
        strm.avail_out = (uInt)(s_inflateBufferSize - totalOut);
        ret = inflate(&strm, Z_NO_FLUSH);
        if (ret != Z_OK && ret != Z_STREAM_END) {
            inflateEnd(&strm);
            *outLen = 0;
            return NULL;
        }
        totalOut = strm.total_out;
    } while (ret != Z_STREAM_END);

    inflateEnd(&strm);
    *outLen = (int)totalOut;
    return s_inflateBuffer;
}

const char* Deflate(const char* data, int dataLen, int* outLen) {
    if (!data || dataLen <= 0 || !outLen) {
        if (outLen) *outLen = 0;
        return NULL;
    }

    // Worst case: deflate output slightly larger than input
    size_t bufSize = compressBound((uLong)dataLen);

    z_stream strm;
    memset(&strm, 0, sizeof(strm));
    strm.next_in = (Bytef*)data;
    strm.avail_in = (uInt)dataLen;

    // Use raw deflate (-MAX_WBITS) to match PoB's format
    int ret = deflateInit2(&strm, Z_DEFAULT_COMPRESSION, Z_DEFLATED, -MAX_WBITS, 8, Z_DEFAULT_STRATEGY);
    if (ret != Z_OK) {
        *outLen = 0;
        return NULL;
    }

    // Allocate/grow static buffer
    if (bufSize > s_deflateBufferSize) {
        free(s_deflateBuffer);
        s_deflateBuffer = (char*)malloc(bufSize);
        s_deflateBufferSize = bufSize;
    }

    strm.next_out = (Bytef*)s_deflateBuffer;
    strm.avail_out = (uInt)s_deflateBufferSize;

    ret = deflate(&strm, Z_FINISH);
    if (ret != Z_STREAM_END) {
        deflateEnd(&strm);
        *outLen = 0;
        return NULL;
    }

    *outLen = (int)strm.total_out;
    deflateEnd(&strm);
    return s_deflateBuffer;
}
