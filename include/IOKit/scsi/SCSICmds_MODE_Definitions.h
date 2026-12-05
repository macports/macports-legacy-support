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
 * All versions of this header use alignment pragmas that are problematic
 * with some compilers.  Since macros aren't expanded in #pragma statements,
 * our only recourse is to supply complete copies of the Apple headers, with the
 * pragmas fixed.  Fortunately, it only comes in four versions, one for
 * 10.4, one for 10.5, one for 10.6-26, and one for 27 (at least).
 *
 * Here we use the SDK version to select the appopriate modified copy.  For
 * future SDK versions, we use 'include_next' as usual, but if the header isn't
 * updated, the current treatment will need to be extended.  This won't be
 * known until the next SDK becomes available.
 *
 * Also, this header (prior to SDK 27) mistakenly uses #if KERNEL when it should
 * be using #ifdef.  This results in some "undefined" warnings.  So we try to
 * disable that warning around the include[_next], but "diagnostic push/pop" is
 * unavailable in early GCCs, where we're stuck with it.
 */

/* Do our SDK-related setup */
#include <_macports_extras/sdkversion.h>

#if defined(__clang__)
  #pragma clang diagnostic push
  #pragma clang diagnostic ignored "-Wundef"
#elif defined(__GNUC__) \
      && (__GNUC__ >= 5 || (__GNUC__ == 4 && __GNUC_MINOR__ >= 9))
  #pragma GCC diagnostic push
  #pragma GCC diagnostic ignored "-Wundef"
#endif

#if __MPLS_SDK_MAJOR < 1050
  #include \
    <_macports_extras/10.4/Frameworks/IOKit/scsi/SCSICmds_MODE_Definitions.h>
#elif __MPLS_SDK_MAJOR < 1060
  #include \
    <_macports_extras/10.5/Frameworks/IOKit/scsi/SCSICmds_MODE_Definitions.h>
#elif __MPLS_SDK_MAJOR < 270000
  #include \
    <_macports_extras/10.6/Frameworks/IOKit/scsi/SCSICmds_MODE_Definitions.h>
#elif __MPLS_SDK_MAJOR < 280000
  #include \
    <_macports_extras/27/Frameworks/IOKit/scsi/SCSICmds_MODE_Definitions.h>
#else
  #warning SCSICmds_MODE_Definitions.h is using an unvetted SDK
  #include_next <IOKit/scsi/SCSICmds_MODE_Definitions.h>
#endif

#if defined(__clang__)
  #pragma clang diagnostic pop
#elif defined(__GNUC__) \
      && (__GNUC__ >= 5 || (__GNUC__ == 4 && __GNUC_MINOR__ >= 9))
  #pragma GCC diagnostic pop
#endif
