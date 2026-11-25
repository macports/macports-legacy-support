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

#ifndef _MACPORTS_OS_AVAILABILITY_H_
#define _MACPORTS_OS_AVAILABILITY_H_

/* This uses the broken availability fixup in CompilerProperties.h. */

/* Do our SDK-related setup */
#include <_macports_extras/sdkversion.h>

/* First include the system header */
#include_next <os/availability.h>

#define __MPLS_FIX_API_AVAILABILITY 1
#define __MPLS_FIX_PLATFORM \
        (__MPLS_NEED_MACCATALYST_FIX || __MPLS_NEED_VISIONOS_FIX)
#include <_macports_extras/CompilerProperties.h>

#endif /* _MACPORTS_OS_AVAILABILITY_H_ */
