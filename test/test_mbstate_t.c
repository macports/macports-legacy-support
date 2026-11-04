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

/*
 * Test that <sys/_types/_mbstate_t.h> is self-contained.
 *
 * It must be the first include, since anything else might pull in
 * <sys/_types.h> and hide the problem.  The real test is that this
 * compiles; current libc++ includes the header the same way.
 */

#include <sys/_types/_mbstate_t.h>

#include <libgen.h>
#include <stdio.h>
#include <string.h>
#include <wchar.h>

int
main(int argc, char *argv[])
{
  mbstate_t state;
  wchar_t wc;
  char *progname = basename(argv[0]);

  (void) argc;
  memset(&state, 0, sizeof(state));
  if (sizeof(state) != sizeof(__darwin_mbstate_t)
      || !mbsinit(&state)
      || mbrtowc(&wc, "A", 1, &state) != 1 || wc != L'A') {
    printf("%s failed.\n", progname);
    return 1;
  }
  printf("%s passed.\n", progname);
  return 0;
}
