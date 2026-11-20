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
 * This provides information about the current compiler, incuding more
 * convenient version information, flags for vertain properties, and
 * (optional) workaround for certain issues.
 *
 * Everything within the guard macro is idempotent, but we singleton it to
 * avoid complaints from compilers that don't tolerate benign redefinitions.
 */
#ifndef _MACPORTS_COMPILER_PROPERTIES_H_
#define _MACPORTS_COMPILER_PROPERTIES_H_

/* Version parameters (allow for possible micro version) */

#ifdef __GNUC__
  #ifdef __clang__
    #define __MPLS_CLANG_VERSION \
        (__clang_major__ * 10000 + __clang_minor__ * 100)
    #define __MPLS_GCC_VERSION 0
    #ifdef __apple_build_version__
      #define __MPLS_APPLE_CLANG_VERSION __MPLS_CLANG_VERSION
    #else
      #define __MPLS_APPLE_CLANG_VERSION 0
    #endif
  #else
    #define __MPLS_GCC_VERSION (__GNUC__ * 10000 + __GNUC_MINOR__ * 100)
    #define __MPLS_CLANG_VERSION 0
    #define __MPLS_APPLE_CLANG_VERSION 0
  #endif
#else  /* !__GNUC__ */
  #define __MPLS_GCC_VERSION 0
  #define __MPLS_CLANG_VERSION 0
  #define __MPLS_APPLE_CLANG_VERSION 0
#endif  /* !__GNUC */
/*
 * pack(1) and align=reset don't mix in some versions of GCC.
 * See: https://gcc.gnu.org/bugzilla/show_bug.cgi?id=50909
 *
 * The basic problem is that since pack(1) is NOP alignment,
 * GCC 4.3+ ignores it completely, including failing to push an entry
 * onto the alignment stack.  This causes a "corresponding" align=reset
 * to malfunction or fail.  This bug has still not been fixed as of GCC 15.
 *
 * The workaround is to preload the alignment stack with enough
 * "NOP but still pushed" alignments to compensate for the failing
 * pack(1)/reset pairs in the system header.  The number required depends
 * on the SDK version.
 *
 * Although extra dummy pushes are mostly harmless, they may obfuscate
 * actual overpops in the ensuing code, and since we know the SDK version,
 * we can use the correct number.
 *
 * Here we provide the condition for needing the workaround, but the
 * specifics (including the SDK version) depend on the particular header.
 */

#define __MPLS_NEED_PRAGMA_ALIGN_FIX (__MPLS_GCC_VERSION >= 40300)

/*
 * Later Apple headers try to handle the "availability" issue more aggressively
 * by relying on compiler attributes, and providing dummy macro definitions
 * when the necessary features aren't available.  But they don't always get
 * it right, so we provide flags and actions as a workaround.
 *
 * The availability seems to come in two flavors, one being a simple
 * attribute, and another being a fancy builtin with options.  The compilers
 * report this correctly, but some Apple code assumes that the simple version
 * is sufficient for the fancy uses.  So we provide a flag for the "present
 * but not fancy" version, to enable correcting teh definitions.
 */

/* Nominal compiler condition (as used by Apple) */
#if defined(__has_feature) && defined(__has_attribute)
  #if __has_attribute(availability)
    #define __MPLS_HAVE_AVAILABILITY 1
  #else
    #define __MPLS_HAVE_AVAILABILITY 0
  #endif
#else
  #define __MPLS_HAVE_AVAILABILITY 0
#endif

/* Condition for having availability but not as the fancy builtin */
#if __MPLS_HAVE_AVAILABILITY
  # if defined(__has_builtin)
    #if __has_builtin(__builtin_available)
      #define __MPLS_BROKEN_AVAILABILITY 0
    #else
      #define __MPLS_BROKEN_AVAILABILITY 1
    #endif
  #else
    #define __MPLS_BROKEN_AVAILABILITY 1
  #endif
#else
  #define __MPLS_BROKEN_AVAILABILITY 0
#endif

#define __MPLS_NO_AVAILABILITY \
    (!__MPLS_HAVE_AVAILABILITY || __MPLS_BROKEN_AVAILABILITY)
#define __MPLS_FULL_AVAILABILITY \
    (__MPLS_HAVE_AVAILABILITY && !__MPLS_BROKEN_AVAILABILITY)

/*
 * GCC 12+ advertises the 'enumerator_attributes' feature, but gives a warning
 * if it's used.  So we also define a BROKEN_ENUM_AVAILABILITY flag.
 */

#if defined(__has_feature) && defined(__has_attribute)
  #if __has_feature(enumerator_attributes) && __has_attribute(availability) \
     && __MPLS_GCC_VERSION >= 120000
    #define __MPLS_BROKEN_ENUM_AVAILABILITY 1
  #else
    #define __MPLS_BROKEN_ENUM_AVAILABILITY 0
  #endif
#else
  #define __MPLS_BROKEN_ENUM_AVAILABILITY 0
#endif

/*
 * Xcode 7 clang advertises the '__swift_name__' attribute, but doesn't
 * implement it correctly.  So we define a BROKEN_SWIFT_NAME flag.
 * Note that MacPorts clang doesn't have it until v12.
 */

#if __MPLS_CLANG_VERSION && __MPLS_CLANG_VERSION < 80000 \
    && defined(__has_attribute)
  #if __has_attribute(__swift_name__)
    #define __MPLS_BROKEN_SWIFT_NAME 1
  #else
    #define __MPLS_BROKEN_SWIFT_NAME 0
  #endif
#else
  #define __MPLS_BROKEN_SWIFT_NAME 0
#endif

/*
 * Some compilers have the fancy availability, but are lacking platforms.
 * Some SDKs expect the platforms to be supported.
 */

#define __MPLS_NO_MACCATALYST_AVAILABILITY \
        (__MPLS_FULL_AVAILABILITY && !(__MPLS_APPLE_CLANG_VERSION >= 110000))
#define __MPLS_NEED_MACCATALYST (__MPLS_SDK_MAJOR >= 101500)
#define __MPLS_NEED_MACCATALYST_FIX \
        (__MPLS_NEED_MACCATALYST && __MPLS_NO_MACCATALYST_AVAILABILITY)

#define __MPLS_NO_VISIONOS_AVAILABILITY \
        (__MPLS_FULL_AVAILABILITY && !(__MPLS_APPLE_CLANG_VERSION >= 130000))
#define __MPLS_NEED_VISIONOS (__MPLS_SDK_MAJOR >= 150000)
#define __MPLS_NEED_VISIONOS_FIX \
        (__MPLS_NEED_VISIONOS && __MPLS_NO_VISIONOS_AVAILABILITY)

#endif  /* _MACPORTS_COMPILER_PROPERTIES_H_ */

/* Optional (enablable) workarounds, intentionally outside the guard macro */

/* Fixes for unusable availability */

#if defined(__MPLS_FIX_AVAILABILITY) && __MPLS_FIX_AVAILABILITY \
    && __MPLS_NO_AVAILABILITY

#ifdef __API_A
#undef __API_A
#define __API_A(x)
#endif

#ifdef __API_D
#undef __API_D
#define __API_D(msg,x)
#endif

#ifdef __API_R
#undef __API_R
#define __API_R(rep,x)
#endif

#ifdef __API_U
#undef __API_U
#define __API_U(x)
#endif

#ifdef __API_DR
#undef __API_DR
#define __API_DR(rep,x)
#endif

#ifdef __API_OR
#undef __API_OR
#define __API_OR(rep,x)
#endif

#endif  /* __MPLS_FIX_AVAILABILITY && __MPLS_NO_AVAILABILITY */

#if defined(__MPLS_FIX_CF_AVAILABILITY) && __MPLS_FIX_CF_AVAILABILITY \
    && __MPLS_NO_AVAILABILITY

#ifdef CF_AVAILABLE
#undef CF_AVAILABLE
#define CF_AVAILABLE(_mac, _ios)
#endif

#ifdef CF_AVAILABLE_MAC
#undef CF_AVAILABLE_MAC
#define CF_AVAILABLE_MAC(_mac)
#endif

#ifdef CF_AVAILABLE_IOS
#undef CF_AVAILABLE_IOS
#define CF_AVAILABLE_IOS(_ios)
#endif

#endif  /* __MPLS_FIX_CF_AVAILABILITY && __MPLS_NO_AVAILABILITY */

#if defined(__MPLS_FIX_ENUM_AVAILABILITY) && __MPLS_FIX_ENUM_AVAILABILITY \
    && __MPLS_BROKEN_ENUM_AVAILABILITY

#ifdef CF_ENUM_AVAILABLE
#undef CF_ENUM_AVAILABLE
#define CF_ENUM_AVAILABLE(_mac, _ios)
#endif

#ifdef CF_ENUM_AVAILABLE_MAC
#undef CF_ENUM_AVAILABLE_MAC
#define CF_ENUM_AVAILABLE_MAC(_mac)
#endif

#ifdef CF_ENUM_AVAILABLE_IOS
#undef CF_ENUM_AVAILABLE_IOS
#define CF_ENUM_AVAILABLE_IOS(_ios)
#endif

#ifdef CF_ENUM_DEPRECATED
#undef CF_ENUM_DEPRECATED
#define CF_ENUM_DEPRECATED(_macIntro, _macDep, _iosIntro, _iosDep, ...)
#endif

#ifdef CF_ENUM_DEPRECATED_MAC
#undef CF_ENUM_DEPRECATED_MAC
#define CF_ENUM_DEPRECATED_MAC(_macIntro, _macDep, ...)
#endif

#ifdef CF_ENUM_DEPRECATED_IOS
#undef CF_ENUM_DEPRECATED_IOS
#define CF_ENUM_DEPRECATED_IOS(_iosIntro, _iosDep, ...)
#endif

#endif  /* __MPLS_FIX_ENUM_AVAILABILITY && __MPLS_BROKEN_ENUM_AVAILABILITY */

#if (defined(__MPLS_FIX_API_AVAILABILITY) && __MPLS_FIX_API_AVAILABILITY \
     && __MPLS_BROKEN_AVAILABILITY) \
    || (defined(__MPLS_FIX_PLATFORM) && __MPLS_FIX_PLATFORM)

#ifdef API_AVAILABLE
#undef API_AVAILABLE
#define API_AVAILABLE(...)
#endif

#ifdef API_AVAILABLE_BEGIN
#undef API_AVAILABLE_BEGIN
#define API_AVAILABLE_BEGIN(...)
#endif

#ifdef API_AVAILABLE_END
#undef API_AVAILABLE_END
#define API_AVAILABLE_END
#endif

#ifdef API_DEPRECATED
#undef API_DEPRECATED
#define API_DEPRECATED(...)
#endif

#ifdef API_DEPRECATED_WITH_REPLACEMENT
#undef API_DEPRECATED_WITH_REPLACEMENT
#define API_DEPRECATED_WITH_REPLACEMENT(...)
#endif

#ifdef API_DEPRECATED_BEGIN
#undef API_DEPRECATED_BEGIN
#define API_DEPRECATED_BEGIN(...)
#endif

#ifdef API_DEPRECATED_END
#undef API_DEPRECATED_END
#define API_DEPRECATED_END
#endif

#ifdef API_DEPRECATED_WITH_REPLACEMENT_BEGIN
#undef API_DEPRECATED_WITH_REPLACEMENT_BEGIN
#define API_DEPRECATED_WITH_REPLACEMENT_BEGIN(...)
#endif

#ifdef API_DEPRECATED_WITH_REPLACEMENT_END
#undef API_DEPRECATED_WITH_REPLACEMENT_END
#define API_DEPRECATED_WITH_REPLACEMENT_END
#endif

#ifdef API_UNAVAILABLE
#undef API_UNAVAILABLE
#define API_UNAVAILABLE(...)
#endif

#ifdef API_UNAVAILABLE_BEGIN
#undef API_UNAVAILABLE_BEGIN
#define API_UNAVAILABLE_BEGIN(...)
#endif

#ifdef API_UNAVAILABLE_END
#undef API_UNAVAILABLE_END
#define API_UNAVAILABLE_END
#endif

#endif  /* __MPLS_FIX_API_AVAILABILITY && __MPLS_BROKEN_AVAILABILITY */

#if defined(__MPLS_FIX_BROKEN_SWIFT_NAME) && __MPLS_FIX_BROKEN_SWIFT_NAME \
    && __MPLS_BROKEN_SWIFT_NAME

#ifdef OS_SWIFT_NAME
#undef OS_SWIFT_NAME
#define OS_SWIFT_NAME(_name)
#endif

#ifdef CF_SWIFT_NAME
#undef CF_SWIFT_NAME
#define CF_SWIFT_NAME(_name)
#endif

#ifdef DISPATCH_SWIFT_NAME
#undef DISPATCH_SWIFT_NAME
#define DISPATCH_SWIFT_NAME(_name)
#endif

#endif  /* __MPLS_FIX_BROKEN_SWIFT_NAME && __MPLS_BROKEN_SWIFT_NAME */
