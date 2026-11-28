/*
 * Copyright (c) 2026 Frederick H. G. Wright II <fw@fwright.net>
 *
 * Permission to use, copy, modify, and distribute this software for any
 * purpose with or without fee is hereby granted, provided that the above
 * copyright notice and this permission notice appear in all copies.
 *
 * THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
 * WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF
 * MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR
 * ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
 * WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
 * ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF
 * OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
 */

/*
 * In all SDKs, some definitions use multicharacter literals, which
 * provokes a warning from GCC 4.9+, so we disable that.
 */

#if !defined(__clang__) && defined(__GNUC__) \
    && (__GNUC__ >= 5 || (__GNUC__ == 4 && __GNUC_MINOR__ >= 9))
  #pragma GCC diagnostic push
  #pragma GCC diagnostic ignored "-Wmultichar"
  #define __MPLS_NEED_POP_IOGRAPHICSTYPES
#endif

/* Include the primary system IOKit/graphics/IOGraphicsTypes.h */
#include_next <IOKit/graphics/IOGraphicsTypes.h>

#ifdef __MPLS_NEED_POP_IOGRAPHICSTYPES
  #pragma GCC diagnostic pop
  #undef __MPLS_NEED_POP_IOGRAPHICSTYPES
#endif
