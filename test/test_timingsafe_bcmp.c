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
 * This provides a simple test of timingsafe_bcmp() by comparing its results
 * to standard bcmp(), using a few different offsets and lengths in a test
 * buffer.
 */

#include <libgen.h>
#include <stdio.h>
#include <string.h>
#include <strings.h>

#define SEQ_LEN  8
#define SEQ_REPS 3
#define MAX_CMP  3

#define BUF_LEN  (SEQ_LEN * SEQ_REPS)
#define MAX_OFS (BUF_LEN - MAX_CMP)

unsigned char data[BUF_LEN];

int
main(int argc, char *argv[])
{
  int verbose = 0, err = 0, ret = 0;
  int i, j, k, bc, tsbc;
  char *progname = basename(argv[0]);

  if (argc > 1 && !strcmp(argv[1], "-v")) verbose = 1;

  if (verbose) printf("Starting %s\n", progname);

  for (i = 0; i < SEQ_REPS; ++i) {
    for (j = 0; j < SEQ_LEN; ++j) {
      data[i * SEQ_LEN + j] = j;
    }
  }

  for (i = 0; i < MAX_OFS; ++i) {
    for (j = 0; j < MAX_OFS; ++j) {
      for (k = 1; k <= MAX_CMP; ++k) {
        bc = bcmp(&data[i], &data[j], k);
        tsbc = timingsafe_bcmp(&data[i], &data[j], k);
        err = (tsbc != 0) != (bc != 0);
        ret |= err;
        if (err) {
          printf("  *** mismatch at offsets %d, %d, length %d\n", i, j, k);
          if (!verbose) break;
        }
      }
      if (err && !verbose) break;
    }
    if (err && !verbose) break;
  }

  printf("%s %s.\n", progname, ret ? "failed" : "succeeded");
  return ret;
}
