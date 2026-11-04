/*
 * Copyright (c) 2026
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

#ifndef _MACPORTS_SYS__TYPES__MBSTATE_T_H_
#define _MACPORTS_SYS__TYPES__MBSTATE_T_H_

/* MP support header */
#include "MacportsLegacySupport.h"

/* Do our SDK-related setup */
#include <_macports_extras/sdkversion.h>

/*
 * Before the 10.10 SDK, this header uses __darwin_mbstate_t without
 * including <sys/_types.h>, which defines it.  Current libc++
 * (<__mbstate_t.h>, reached via <iosfwd>) includes this header first and
 * on its own, so on those SDKs every C++ build with a current libc++
 * fails with "unknown type name '__darwin_mbstate_t'".
 *
 * Before the 10.9 SDK the header doesn't exist; libc++ only includes it
 * if __has_include() finds it, which it now does (this wrapper), so
 * provide the definition here instead of including a missing header.
 */

#if __MPLS_SDK_MBSTATE_T_FIX__
#include <sys/_types.h>
#endif

#if __MPLS_SDK_MAJOR >= 1090

/* Include the primary system sys/_types/_mbstate_t.h */
#include_next <sys/_types/_mbstate_t.h>

#else /* __MPLS_SDK_MAJOR < 1090 */

#ifndef _MBSTATE_T
#define _MBSTATE_T
typedef __darwin_mbstate_t mbstate_t;
#endif /* _MBSTATE_T */

#endif /* __MPLS_SDK_MAJOR < 1090 */

#endif /* _MACPORTS_SYS__TYPES__MBSTATE_T_H_ */
