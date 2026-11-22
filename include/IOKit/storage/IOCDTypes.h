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
 * The 10.4 version of this header uses alignment pragmas that are problematic
 * with some compilers.  Since macros aren't expanded in #pragma statements,
 * our only recourse is to supply a complete copy of the 10.4 header, with the
 * pragmas fixed.  This essentially copies the arrangement in the 10.5+ headers.
 * We retain the 2-byte alignment for consistency, even though the 10.5+
 * headers specify 1-byte, but the particulars are such that it doesn't matter.
 *
 * Another issue with this header in 10.5-10.7 is that it includes a
 * statement of the form "typedef enum { ... };", where the "typedef" portion
 * is superfluous.  This provokes warnings from pretty much all compilers,
 * though it's suppressible in clang.  If there's a way to suppress it
 * in GCC, that's not currently known (and multiple suggestions are known
 * not to work).  So we suppress it in the clang case and live with the
 * warning in the GCC case.
 */

/* Do our SDK-related setup */
#include <_macports_extras/sdkversion.h>

#if __MPLS_SDK_MAJOR < 1050
  #include <_macports_extras/10.4/Frameworks/IOKit/storage/IOCDTypes.h>
#else

  #if __MPLS_SDK_MAJOR < 1080 && defined(__clang__)
    #pragma clang diagnostic push
    #pragma clang diagnostic ignored "-Wmissing-declarations"
  #endif  /* 10.5-10.7 && clang */

  #include_next <IOKit/storage/IOCDTypes.h>

  #if __MPLS_SDK_MAJOR < 1080 && defined(__clang__)
    #pragma clang diagnostic pop
  #endif  /* 10.5-10.7 && clang */

#endif
