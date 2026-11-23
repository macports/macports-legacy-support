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
 * This wrapper exists to work around misbehavior of __has_include() in
 * early GCC versions, which doesn't seem to be fixable via the dummy
 * definition in the Availability.h wrapper.  The problem only exists
 * in SDK 15+ (for some mysterious reason), but we may not know the SDK
 * version here, and can't afford to include sdkversion.h due to possible
 * recursion, so we assume we need the workaround if we don't know the SDK
 * version (and it's a relevant GCC).
 */

#if defined(__has_include) \
    && !((!defined(__MPLS_SDK_MAJOR) || __MPLS_SDK_MAJOR >= 150000) \
    && defined(__GNUC__) && !defined(__clang__) \
    && (__GNUC__ < 4 || (__GNUC__ == 4 && __GNUC_MINOR__ < 9)))
  #if __has_include_next(<AvailabilityProhibitedInternal.h>)
    #include_next <AvailabilityProhibitedInternal.h>
  #endif
#endif
