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
 * This provides a simple test of readpassphrase() with RPP_STDIN set.
 * It doesn't bother testing the ~RPP_STDIN case, since that's just a
 * passthrough to the Apple function.  It's derived from Apple's similar
 * test.
 */

#include <libgen.h>
#include <readpassphrase.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

int
main(int argc, char *argv[])
{
  int ret = 0;
  char *progname = basename(argv[0]);
  int stdin_pipe[2] = { -1, -1 };
  char pwd[] = "ishouldnotbedoingthis\n";
  size_t pwdlen = sizeof(pwd) - 1;
  char buff[128];

  (void) argc; (void) argv;

  do {
    if (pipe(stdin_pipe)) {
      perror("can't create pipe");
      ret = 1; break;
    }
    if (dup2(stdin_pipe[0], STDIN_FILENO) != STDIN_FILENO) {
      perror("can't assign pipe to STDIN_FILENO");
      ret = 1; break;
    }
    if (write(stdin_pipe[1], pwd, pwdlen) != pwdlen) {
      perror("can't write to pipe");
      ret = 1; break;
    }
    if ((void *) readpassphrase("", buff, sizeof(buff), RPP_STDIN)
        != (void *) buff) {
      fprintf(stderr, "readpassphrase() returned wrong result\n");
      ret = 1; break;
    }

    /* readpassphrase() eats newlines */
    pwd[pwdlen - 1] = '\0';
    if (strcmp(buff, pwd)) {
      fprintf(stderr, "readpassphrase() returned wrong string\n");
      ret = 1; break;
    }
  } while (0);

  printf("%s %s.\n", progname, ret ? "failed" : "passed");
  return ret;
}
