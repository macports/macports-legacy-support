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
 * The 10.4 version of this header includes an "align=mac68k" case, which
 * is an error with some compilers, and may fail to apply the align "push"
 * to match the later reset.  Since macros aren't expanded in #pragma
 * statements, our only recourse is to supply a complete copy of the 10.4
 * header, with the #pragma align fixed.
 *
 * Since `include_next` doesn't handle framework paths properly, we do some
 * weird gyrations in the include paths to make this wrapper header work.
 */

/* Do our SDK-related setup */
#include <_macports_extras/sdkversion.h>

#if __MPLS_SDK_MAJOR < 1050
  #include <_macports_extras/10.4/Frameworks/CarbonCore/MacTypes.h>
#else
  #include_next \
  <CoreServices/../Frameworks/CarbonCore.framework/Headers/MacTypes.h>
#endif
