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
 * This tests headers that run afoul of the "pragma align=reset" GCC bug.
 * The originally discovered offender was USB.h, but there are others.
 * The only actual testing here is that the headers in question can be
 * included without triggering an error.
 *
 * In addition, we provide an option to intentionally trigger an overpop
 * error, as a means to verify that we haven't added too many dummy pushes.
 */

/*
 * Extra hacks to allow testing with "reverse mismatched" SDK.
 *
 * Building for 10.15 with a <10.12 SDK fails due to referencing a
 * missing definition for uuid_t.  This situation is extremely unlikely
 * to occur "for real", so we only fix it in the test, just so that we don't
 * need to exclude this test from the allowable "reverse mismatch" tests.
 *
 * Similarly, we provide a missing (empty) definition for building
 * 26.x+ with a <12.x SDK.
 */

#include <_macports_extras/sdkversion.h>

#ifdef _MACPORTS_LEGACY_MIN_EARLY_SDK_ALLOWED

#include <_macports_extras/targetos.h>

#if __MPLS_TARGET_OSVER >= 101500 && __MPLS_TARGET_OSVER < 110000

#if __MPLS_SDK_MAJOR < 101200

#include <sys/_types.h>
typedef __darwin_uuid_t uuid_t;

#endif  /* __MPLS_SDK_MAJOR < 101200 */

#endif  /* 10.15 target */

#if __MPLS_TARGET_OSVER >= 260000

#ifndef __kernel_ptr_semantics
#define __kernel_ptr_semantics
#endif

#endif  /* 26.x+ target */

#endif  /* Older SDK allowed */

/*
 * This header doesn't have the align issue, but it's an undeclared
 * prerequisite for IOMacOSVideo.h, and we also have a wrapper for it
 * to fix some warnings.
 */
#include <IOKit/graphics/IOGraphicsTypes.h>

#include <IOKit/ndrvsupport/IOMacOSTypes.h>
#include <IOKit/ndrvsupport/IOMacOSVideo.h>

/* The SCSI header needs to be tested separately due to type conflicts. */
#if 0
  #include <IOKit/scsi/SCSICmds_MODE_Definitions.h>
#endif

#include <IOKit/storage/IOAppleLabelScheme.h>
#include <IOKit/storage/IOApplePartitionScheme.h>
#include <IOKit/storage/IOCDTypes.h>
#include <IOKit/storage/IODVDTypes.h>
#include <IOKit/storage/IOFDiskPartitionScheme.h>
#include <IOKit/storage/IOGUIDPartitionScheme.h>

#include <IOKit/usb/USB.h>

/* Include an additional optional header (that we don't retrofit) */
#if __MPLS_SDK_MAJOR >= 101500
#include <IOKit/usb/IOUSBHostFamilyDefinitions.h>
#endif

/* Optionally try a deliberate overpop, to verify detection. */
#ifdef TEST_ALIGN_OVERPOP
#if !(defined(__GNUC__) && defined(__GNUC_MINOR__) && !defined(__clang__) \
    && (__GNUC__ > 4 || (__GNUC__ == 4 && __GNUC_MINOR__ >= 3)))
#warning pragma align=reset bug is GCC 4.3+ only
#endif
#pragma options align=reset
#endif

#include <stdio.h>

int main(int argc, char *argv[]) {
  (void) argc; (void) argv;
  printf("Including align-adjusted headers succeeded\n");
  return 0;
}
