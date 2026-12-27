// SPDX-License-Identifier: GPL-3.0-or-later
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>

// Peanuts Native's LSFG backend loads SPIR-V Lossless.dll builds; DXBC translation is not linked.
int lsfg_npu_translate_dxbc(const void *dxbc, size_t len, uint32_t **out, size_t *out_words, char *why, size_t n) {
    (void)dxbc; (void)len; (void)out; (void)out_words;
    if (why && n) snprintf(why, n, "DXBC shaders are not supported (use a SPIR-V Lossless.dll)");
    return -1;
}
