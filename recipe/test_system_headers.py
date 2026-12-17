"""Includes common C and POSIX headers in the interpreter.

Most of them are not part of the libc module and are parsed from disk on top
of it, so they fail if they do not come from the C library that the modules
were built from (e.g. on macOS with a newer SDK than the build's).
"""

import sys

import ROOT

HEADERS = """
stdio.h stdlib.h string.h time.h sys/types.h sys/stat.h sys/socket.h
netinet/in.h arpa/inet.h netdb.h poll.h pthread.h signal.h unistd.h fcntl.h
dirent.h dlfcn.h sys/mman.h sys/time.h sys/wait.h termios.h locale.h wchar.h
wctype.h math.h complex.h fenv.h inttypes.h stdint.h limits.h errno.h setjmp.h
stdarg.h stddef.h assert.h ctype.h float.h iconv.h glob.h regex.h
""".split()

failed = [h for h in HEADERS if not ROOT.gInterpreter.Declare(f"#include <{h}>")]
if failed:
    sys.exit(f"Cannot include: {' '.join(failed)}")
print(f"Included {len(HEADERS)} headers")
