# GNU Makefile for MacportsLegacySupport
# Copyright (c) 2018 Chris Jones <jonesc@macports.org>
# Copyright (c) 2019 Michael Dickens <michaelld@macports.org>
# Copyright (c) 2026 Frederick H. G. Wright II <fw@fwright.net>
#
# Permission to use, copy, modify, and distribute this software for any
# purpose with or without fee is hereby granted, provided that the above
# copyright notice and this permission notice appear in all copies.
#
# THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
# WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF
# MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR
# ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
# WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
# ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF
# OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.

DESTDIR         ?= 
PREFIX          ?= /usr/local
INCSUBDIR        = LegacySupport
PKGINCDIR        = $(PREFIX)/include/$(INCSUBDIR)
LIBDIR           = $(PREFIX)/lib
BINDIR           = $(PREFIX)/bin
MANDIR           = $(PREFIX)/share/man
MAN1DIR          = $(MANDIR)/man1
MAN2DIR          = $(MANDIR)/man2
MAN3DIR          = $(MANDIR)/man3
BINSUFFIX       ?=
BINSFXADD       := $(subst /,_,$(BINSUFFIX))
BUILDDIR        := bin$(BINSFXADD)
DLIBOBJEXT       = .dl.o
SLIBOBJEXT       = .o
AREXT            = .a
SOEXT            = .dylib
LIBNAME          = MacportsLegacySupport
SYSLIBNAME       = MacportsLegacySystem.B
SYMLIBNAME       = MacportsLegacySymbols
DLIBFILE         = lib$(LIBNAME)$(SOEXT)
SLIBFILE         = lib$(LIBNAME)$(AREXT)
SYSLIBFILE       = lib$(SYSLIBNAME)$(SOEXT)
SYMLIBFILE       = lib$(SYMLIBNAME)$(SOEXT)
DLIBPATH         = $(LIBDIR)/$(DLIBFILE)
SLIBPATH         = $(LIBDIR)/$(SLIBFILE)
SYSLIBPATH       = $(LIBDIR)/$(SYSLIBFILE)
SYMLIBPATH       = $(LIBDIR)/$(SYMLIBFILE)
BUILDLIBDIR     := lib$(BINSFXADD)
BUILDDLIBPATH    = $(BUILDLIBDIR)/$(DLIBFILE)
BUILDSLIBPATH    = $(BUILDLIBDIR)/$(SLIBFILE)
BUILDSYSLIBPATH  = $(BUILDLIBDIR)/$(SYSLIBFILE)
BUILDSYMLIBPATH  = $(BUILDLIBDIR)/$(SYMLIBFILE)
SYMLIBROOT       = $(SYMLIBNAME)
SYMLIBTMPROOT    = $(BUILDDIR)/$(SYMLIBROOT)
SYMLIBTMPALL     = $(SYMLIBTMPROOT)-all-only.tmp
SYMLIBCSRC      := $(BUILDLIBDIR)/$(SYMLIBROOT).c
SYMLIBOBJ       := $(BUILDDIR)/$(SYMLIBROOT)$(DLIBOBJEXT)
PKGCONFIG        = pkgconfig
BUILDPCDIR       = $(BUILDLIBDIR)/$(PKGCONFIG)
PKGCONFIGPC      = $(LIBNAME).pc
BUILDPC          = $(BUILDPCDIR)/$(PKGCONFIGPC)
SOCURVERSION    ?= 1.0
SOCOMPATVERSION ?= 1.0
BUILDDLIBFLAGS   = -dynamiclib -headerpad_max_install_names \
                   -install_name @executable_path/../$(BUILDDLIBPATH) \
                   -current_version $(SOCURVERSION) \
                   -compatibility_version $(SOCOMPATVERSION)
BUILDSYSLIBFLAGS = -dynamiclib -headerpad_max_install_names \
                   -install_name @executable_path/../$(BUILDSYSLIBPATH) \
                   -current_version $(SOCURVERSION) \
                   -compatibility_version $(SOCOMPATVERSION)
SYMLIBNOSTDLIB  ?=
OSLIBDIR         = /usr/lib
OSLIBNAME        = System.B
OSLIBLINK        = System
XLIBDIR         := xlib$(BINSFXADD)
XLIBPATH         = $(XLIBDIR)/lib$(OSLIBLINK)$(SOEXT)
SYSREEXPORTFLAG  = -Wl,-reexport_library,$(OSLIBDIR)/lib$(OSLIBNAME)$(SOEXT)
BUILDSLIBFLAGS   = -qcs
POSTINSTALL     ?= /usr/bin/install_name_tool

# The defaults for C[XX]FLAGS are defined as XC[XX]FLAGS, so that supplied
# definitions of C[XX]FLAGS don't override them.  If overriding these defaults
# is wanted, then override XC[XX]FLAGS.
#
# Note: Overriding CC or CXX with ?= doesn't work, since they're "defined".
ARCHS           ?=
ARCHFLAGS       ?= $(patsubst %,-arch %,$(ARCHS))
ifneq ($(strip $(ARCHS)),)
  ifneq ($(words $(ARCHS)), 1)
    UNIVERSAL          = -D__MPLS_UNIVERSAL__
  endif
endif
UNIVERSAL       ?=
DEBUG           ?=
OPT             ?= -Os
XCFLAGS_CONLY   ?= $(OPT) -Wall -Wno-deprecated-declarations -Wundef
XCFLAGS         ?= $(DEBUG) $(XCFLAGS_CONLY)
ALLCFLAGS       := $(ARCHFLAGS) $(XCFLAGS) $(CFLAGS)
ALLCFLAGS_S     := $(ARCHFLAGS) $(DEBUG) $(CFLAGS)
TOOLCFLAGS      ?= $(ARCHFLAGS) $(DEBUG) $(OPT) $(CFLAGS)
DLIBCFLAGS      ?= -fPIC
DLIBCFLAGS_S     = $(DLIBCFLAGS)
SLIBCFLAGS      ?= $(UNIVERSAL)
SLIBCFLAGS_S     = $(SLIBCFLAGS) -static
SLIBCFLAGS_ES    = $(filter-out $(UNIVERSAL),$(SLIBCFLAGS_S))
XCXXFLAGS       ?= $(DEBUG) $(OPT) -Wall
ALLCXXFLAGS     := $(ARCHFLAGS) $(XCXXFLAGS) $(CXXFLAGS)
XLDFLAGS        ?= $(DEBUG)
ALLLDFLAGS      := $(ARCHFLAGS) $(XLDFLAGS) $(LDFLAGS)
TEST_ARGS       ?=
NOADDSYMS       ?=

# Setup for possible multiarch test running
ifneq ($(strip $(ARCHS)),)
  ifndef TESTARCHS
    TESTARCHS       := $(shell tools/runnablearchs.sh $(ARCHS))
  endif
endif
TESTARCHS       ?=
ifdef TESTARCHS
  ifneq ($(words $(TESTARCHS)), 1)
    TESTMULTI        = 1
  endif
endif
ifdef TESTMULTI
  ARCHRUN        := $(shell tools/checkarchprog.sh)
  ifndef ARCHRUN
    ARCHRUN        := tools/archrun.sh
  endif
endif

# Misc programs
ARX             ?= /usr/bin/ar
UNAME           ?= uname
SED             ?= /usr/bin/sed
GREP            ?= /usr/bin/grep
CP              ?= /bin/cp

# Directory for temporary test files
TEST_DEF        := tst_data$(BINSFXADD)
TEST_TEMP       ?= $(TEST_DEF)
TESTXCFLAGS     ?=
TESTCFLAGS       = -Wshadow $(ALLCFLAGS) $(TESTXCFLAGS) \
                   '-DTEST_TEMP="$(TEST_TEMP)"'

MKINSTALLDIRS    = install -d -m 755
INSTALL_PROGRAM  = install -c -m 755
INSTALL_DATA     = install -c -m 644
INSTALL_MAN      = install -c -m 444
RM               = rm -f
RMDIR            = rm -rf

SRCDIR           = src
SRCINCDIR        = include
TESTBINDIR      := tbin$(BINSFXADD)
SYMLIBTMPDIR    := symlibtmp
# Use VAR := $(shell CMD) instead of VAR != CMD to support old make versions
FIND_LIBHEADERS := find $(SRCINCDIR) -type f \( -name '*.h' -o \
                                             \( -name 'c*' ! -name '*.*' \) \)
LIBHEADERS      := $(shell $(FIND_LIBHEADERS))
ALLHEADERS      := $(LIBHEADERS) $(wildcard $(SRCDIR)/*.h)

ALLLIBSRCS_C    := $(patsubst $(SRCDIR)/%.c,%,$(wildcard $(SRCDIR)/*.c))
LIBSRCS_S       := $(patsubst $(SRCDIR)/%.S,%,$(wildcard $(SRCDIR)/*.S))
ADDSRCS         := add_symbols
LIBSRCS_C       := $(filter-out $(ADDSRCS),$(ALLLIBSRCS_C))

DLIBOBJS_C      := $(patsubst %,$(BUILDDIR)/%$(DLIBOBJEXT),$(LIBSRCS_C))
DLIBOBJS_S      := $(patsubst %,$(BUILDDIR)/%$(DLIBOBJEXT),$(LIBSRCS_S))
DLIBOBJS        := $(DLIBOBJS_C) $(DLIBOBJS_S)
SLIBOBJS_C      := $(patsubst %,$(BUILDDIR)/%$(SLIBOBJEXT),$(LIBSRCS_C))
SLIBOBJS_S      := $(patsubst %,$(BUILDDIR)/%$(SLIBOBJEXT),$(LIBSRCS_S))
SLIBOBJS        := $(SLIBOBJS_C) $(SLIBOBJS_S)
ADDOBJS         := $(patsubst %,$(BUILDDIR)/%$(SLIBOBJEXT),$(ADDSRCS))
SYSLIBOBJS      := $(DLIBOBJS)
ifndef NOADDSYMS
  SYSLIBOBJS    += $(ADDOBJS)
endif

# Man pages
SRCMAN2S        := $(wildcard $(SRCDIR)/*.2)
SRCMAN3S        := $(wildcard $(SRCDIR)/*.3)

# Defs for filtering out empty object files
#
# Some object files are logically empty, due to their content being
# conditionaled out for the current target.  We provide a mechanism
# for filtering out logically empty object files from the list used
# for linking the static library.  This is done by creating a reference
# empty object file, and excluding any object files with identical contents.
#
# This not only reduces the size of the static library a bit, but also
# avoids the "no symbols" warnings when creating it.
#
# Now that we have an assembler source, this is complicated by the fact
# that empty object files are slightly different for assembler and C.
#
# Another complication is that a completely empty static library is illegal,
# so we provide a dummy object to be used when the library is logically
# empty.
#
# An additional complication is that modules whose emptiness is arch-dependent
# defeat this mechanism.  To avoid that, we pass __MPLS_UNIVERSAL__ to universal
# builds, so that the sources can provide a dummy definition in the empty
# slice(s).  This does *not* get rid of the "fat archive" warning, but it
# does get rid of the "no symbols" warnings.
#
# This entire treatment is only applicable to the static library.
EMPTY_C           = empty_source_content_c
EMPTYSOBJ_C       = $(BUILDDIR)/$(EMPTY_C)$(SLIBOBJEXT)
SOBJLIST_C        = $(BUILDDIR)/slibobjs_c.tmp
EMPTY_S           = empty_source_content_s
EMPTYSOBJ_S       = $(BUILDDIR)/$(EMPTY_S)$(SLIBOBJEXT)
SOBJLIST_S        = $(BUILDDIR)/slibobjs_s.tmp
DUMMYSRC          = $(SRCDIR)/dummylib.xxc
DUMMYOBJ          = $(BUILDDIR)/dummylib.o
SOBJLIST          = $(BUILDDIR)/slibobjs.tmp

# Automatic tests that don't use the library, and are OK with -fno-builtin
XTESTDIR          = xtest
XTESTNAMEPREFIX   = $(XTESTDIR)/test_
XTESTBINPREFIX    = $(TESTBINDIR)/test_
XTESTRUNPREFIX    = run_
XTESTLDFLAGS      = $(ALLLDFLAGS)
XTESTSRCS_C      := $(wildcard $(XTESTNAMEPREFIX)*.c)
XTESTSRCS_GL     := $(wildcard $(XTESTNAMEPREFIX)opengl_*.c)
XTESTPRGS_C      := $(patsubst $(XTESTDIR)/%.c,%,$(XTESTSRCS_C))
XTESTPRGS_GL     := $(patsubst $(XTESTDIR)/%.c,%,$(XTESTSRCS_GL))
XTESTOBJS_C      := $(patsubst %,$(TESTBINDIR)/%.o,$(XTESTPRGS_C))
XTESTOBJS_GL     := $(patsubst %,$(TESTBINDIR)/%.o,$(XTESTPRGS_GL))
XTESTOBJS_NGL    := $(filter-out $(XTESTOBJS_GL),$(XTESTOBJS_C))
XTESTPRGS         = $(patsubst %,$(TESTBINDIR)/%,$(XTESTPRGS_C))
XTESTRUNS        := \
    $(patsubst $(XTESTBINPREFIX)%,$(XTESTRUNPREFIX)%,$(XTESTPRGS))
DARWINSRCS_C    := $(wildcard $(XTESTNAMEPREFIX)darwin_c*.c)
DARWINRUNS      := $(patsubst \
                     $(XTESTNAMEPREFIX)%.c,$(XTESTRUNPREFIX)%,$(DARWINSRCS_C))
DARWINSSRCS_C   := $(wildcard $(XTESTNAMEPREFIX)darwin_source*.c)
DARWINSRUNS     := $(patsubst \
                     $(XTESTNAMEPREFIX)%.c,$(XTESTRUNPREFIX)%,$(DARWINSSRCS_C))
SCANDIRSRCS_C   := $(wildcard $(XTESTNAMEPREFIX)scandir*.c)
SCANDIRRUNS     := $(patsubst \
                     $(XTESTNAMEPREFIX)%.c,$(XTESTRUNPREFIX)%,$(SCANDIRSRCS_C))
CONTEXTSSRCS_C  := $(wildcard $(XTESTNAMEPREFIX)contexts*.c)
CONTEXTSRUNS    := $(patsubst \
                     $(XTESTNAMEPREFIX)%.c,$(XTESTRUNPREFIX)%,$(CONTEXTSSRCS_C))
ALLHDRSRCS_C    := $(wildcard $(XTESTNAMEPREFIX)allheaders*.c)
ALLHDRRUNS      := $(patsubst \
                     $(XTESTNAMEPREFIX)%.c,$(XTESTRUNPREFIX)%,$(ALLHDRSRCS_C)) \
                     $(XTESTRUNPREFIX)revheaders

# Normal automatic tests
TESTDIR          = test
TESTNAMEPREFIX   = $(TESTDIR)/test_
TESTBINPREFIX    = $(TESTBINDIR)/test_
TESTRUNPREFIX    = run_
TESTLDFLAGS      = -L$(BUILDLIBDIR) $(ALLLDFLAGS)
TESTLIBS         = -l$(LIBNAME)
TESTSYMLIBS      = -l$(SYMLIBNAME)
TESTSYSLDFLAGS   = -L$(XLIBDIR) $(ALLLDFLAGS)
TESTSRCS_C      := $(wildcard $(TESTNAMEPREFIX)*.c)
TESTPRGS_C      := $(patsubst $(TESTDIR)/%.c,%,$(TESTSRCS_C))
TESTOBJS_C      := $(patsubst %,$(TESTBINDIR)/%.o,$(TESTPRGS_C))
TESTPRGS        := $(patsubst %,$(TESTBINDIR)/%,$(TESTPRGS_C))
TESTSPRGS       := $(patsubst %,%_static,$(TESTPRGS))
TESTSYSPRGS     := $(patsubst %,%_syslib,$(TESTPRGS))
TESTSYMPRGS     := $(patsubst %,%_symlib,$(TESTPRGS))
ALLTESTPRGS     := $(TESTPRGS) $(TESTSPRGS) $(TESTSYSPRGS)
TESTRUNS        := $(patsubst \
                     $(TESTBINPREFIX)%,$(TESTRUNPREFIX)%,$(TESTPRGS))
TESTSRUNS       := $(patsubst \
                     $(TESTBINPREFIX)%,$(TESTRUNPREFIX)%,$(TESTSPRGS))
TESTSYSRUNS     := $(patsubst \
                     $(TESTBINPREFIX)%,$(TESTRUNPREFIX)%,$(TESTSYSPRGS))
TESTSYMRUNS     := $(patsubst \
                     $(TESTBINPREFIX)%,$(TESTRUNPREFIX)%,$(TESTSYMPRGS))
REALPATHSRCS_C  := $(wildcard $(TESTNAMEPREFIX)realpath*.c)
REALPATHRUNS    := $(patsubst \
                     $(TESTNAMEPREFIX)%.c,$(TESTRUNPREFIX)%,$(REALPATHSRCS_C))
FDOPENDIRSRCS_C := $(wildcard $(TESTNAMEPREFIX)fdopendir*.c)
FDOPENDIRRUNS   := $(patsubst \
                     $(TESTNAMEPREFIX)%.c,$(TESTRUNPREFIX)%,$(FDOPENDIRSRCS_C))
STATXXSRCS_C    := $(wildcard $(TESTNAMEPREFIX)stat*.c)
STATXXRUNS      := $(patsubst \
                     $(TESTNAMEPREFIX)%.c,$(TESTRUNPREFIX)%,$(STATXXSRCS_C))
PACKETSRCS_C    := $(wildcard $(TESTNAMEPREFIX)packet*.c)
PACKETRUNS      := $(patsubst \
                     $(TESTNAMEPREFIX)%.c,$(TESTRUNPREFIX)%,$(PACKETSRCS_C))
ATTRLISTSRCS_C  := $(wildcard $(TESTNAMEPREFIX)attrlist*.c)
ATTRLISTRUNS    := $(patsubst \
                     $(TESTNAMEPREFIX)%.c,$(TESTRUNPREFIX)%,$(ATTRLISTSRCS_C))

# All automatic test runners
ALLTESTRUNS     := $(TESTRUNS) $(TESTSRUNS) $(TESTSYSRUNS) $(TESTSYMRUNS) \
                   $(XTESTRUNS)

# Special manual tests needing CoreFoundation framework
MANTESTSRCS_CF   := $(MANTESTPREFIX)cfstring.c
MANTESTPRGS_CF   := $(patsubst $(MANTESTPREFIX)%.c,%,$(MANTESTSRCS_CF))
MANTESTBINS_CF    := $(patsubst %,$(TESTBINDIR)/%,$(MANTESTPRGS_CF))
CFFLAGS          := -framework CoreFoundation

# Tests that are only run manually
MANTESTDIR        = manual_tests
MANTESTPREFIX     = $(MANTESTDIR)/
MANLIBTESTPFX     = $(MANTESTDIR)/libtest_
MANTESTBINPREFIX  = $(TESTBINDIR)/
MANRUNPREFIX      = mantest_
MANTESTLDFLAGS    = $(ALLLDFLAGS)
MANALLTESTSRCS_C := $(wildcard $(MANTESTPREFIX)*.c)
MANLIBTESTSRCS_C := $(wildcard $(MANLIBTESTPFX)*.c)
MANTESTSRCS_C    := $(filter-out $(MANLIBTESTSRCS_C),$(MANALLTESTSRCS_C))
MANTESTSRCS_CPP  := $(wildcard $(MANTESTPREFIX)*.cpp)
MANTESTPRGS_C    := $(patsubst $(MANTESTPREFIX)%.c,%,$(MANTESTSRCS_C))
MANLIBTESTPRGS_C := $(patsubst $(MANLIBTESTPFX)%.c,%,$(MANLIBTESTSRCS_C))
MANTESTPRGS_CPP  := $(patsubst $(MANTESTPREFIX)%.cpp,%,$(MANTESTSRCS_CPP))
MANTESTOBJS_C    := $(patsubst %,$(TESTBINDIR)/%.o,$(MANTESTPRGS_C))
MANLIBTESTOBJS_C := $(patsubst %,$(TESTBINDIR)/%.o,$(MANLIBTESTPRGS_C))
MANTESTOBJS_CPP  := $(patsubst %,$(TESTBINDIR)/%.o,$(MANTESTPRGS_CPP))
MANTESTOBJS      := $(MANTESTOBJS_C) $(MANLIBTESTOBJS_C) $(MANTESTOBJS_CPP)
MANTESTBINS_C    := $(patsubst %,$(TESTBINDIR)/%,$(MANTESTPRGS_C))
MANTESTBINS_CPP  := $(patsubst %,$(TESTBINDIR)/%,$(MANTESTPRGS_CPP))
MANTESTBINS_NF   := $(filter-out $(MANTESTBINS_CF),$(MANTESTBINS_C))
MANTESTPRGS      := $(MANTESTBINS_C) $(MANTESTBINS_CPP)
MANTESTRUNS      := $(patsubst \
                     $(TESTBINDIR)/%,$(MANRUNPREFIX)%,$(MANTESTPRGS))
MANLIBTESTBINS   := $(patsubst %,$(TESTBINDIR)/%,$(MANLIBTESTPRGS_C))
MANLIBTESTRUNS   := $(patsubst \
                     $(TESTBINDIR)/%,$(MANRUNPREFIX)%,$(MANLIBTESTBINS))
STPNCHKSRCS_C    := $(wildcard $(MANLIBTESTPFX)stpncpy_chk*.c)
STPNCHKRUNS      := $(patsubst \
                     $(MANLIBTESTPFX)%.c,$(MANRUNPREFIX)%,$(STPNCHKSRCS_C))
MANPACKETSRCS_C  := $(wildcard $(MANLIBTESTPFX)packet*.c)
MANPACKETRUNS    := $(patsubst \
                     $(MANLIBTESTPFX)%.c,$(MANRUNPREFIX)%,$(MANPACKETSRCS_C))

# All manual test runners
ALLMANTESTRUNS   := $(MANTESTRUNS) $(MANLIBTESTRUNS)

# Helper rule for symlib test (not in "all")
SYMTEST          := cmpsyms
SYMTESTSH        := $(MANTESTPREFIX)$(SYMTEST).sh
$(MANRUNPREFIX)$(SYMTEST): $(SYMTESTSH) $(BUILDDLIBPATH) $(BUILDSYMLIBPATH)
	TMPROOT=$(SYMLIBTMPDIR) $(SYMTESTSH) \
	    $(BUILDDLIBPATH) $(BUILDSYMLIBPATH) $(SYMLIBCSRC) $(ARCHS)

# C standard for tests
TESTCSTD         := c99

# Defs for Tiger-specific builds and installs
TIGERROOT        = tiger_only
TIGERSRCDIR      = $(TIGERROOT)/src
TIGERBINDIR      = $(TIGERROOT)/bin
TIGERLUTLDIR     = $(TIGERROOT)/libutil
TIGERSRCS       := \
    $(patsubst $(TIGERSRCDIR)/%.c,%,$(wildcard $(TIGERSRCDIR)/*.c))
TIGERLUTLS      := \
    $(patsubst $(TIGERLUTLDIR)/%.c,%,$(wildcard $(TIGERLUTLDIR)/*.c))
TIGERPRGS       := $(patsubst %,$(TIGERBINDIR)/%,$(TIGERSRCS))
TIGERLUOBJS     := $(patsubst %,$(TIGERBINDIR)/%$(DLIBOBJEXT),$(TIGERLUTLS))
TIGERULIB       := libutility$(SOEXT)
TIGERUSYM       := libutil$(SOEXT)
TIGERULIBPATH   := $(LIBDIR)/$(TIGERULIB)
TIGERBLDULIBPTH := $(BUILDLIBDIR)/$(TIGERULIB)
TIGERULIBVER    := 1.0.0
TIGERULIBFLAGS   = -dynamiclib -headerpad_max_install_names \
                   -install_name @executable_path/../$(TIGERBLDULIBPTH) \
                   -current_version $(TIGERULIBVER) \
                   -compatibility_version $(TIGERULIBVER)

TSYMLIBNAME      = util
TSYMLIBROOT      = libutil
TSYMLIBTMPROOT   = $(BUILDDIR)/$(TSYMLIBROOT)
TSYMLIBTMPALL    = $(TSYMLIBTMPROOT)-all-only.tmp
TSYMLIBCSRC     := $(BUILDLIBDIR)/$(TSYMLIBROOT).c
TSYMLIBOBJ      := $(BUILDDIR)/$(TSYMLIBROOT)$(DLIBOBJEXT)
TSYMLIBFILE      = lib$(TSYMLIBNAME)$(SOEXT)
TSYMLIBPATH      = $(LIBDIR)/$(TSYMLIBFILE)
TBUILDSYMLIBPATH = $(BUILDLIBDIR)/$(TSYMLIBFILE)

TIGERMAN1S      := $(wildcard $(TIGERSRCDIR)/*.1)
# For some reason, the library created on ppc64 by the apple-gcc42 linker
# causes install_name_tool to choke on a symbol ordering issue.  This does
# not happen if we use the Xcode 2.5 linker, but that causes trouble for i386,
# so we merely allow the normal choice to be overridden, expecting that this
# is limited to ppc[64].
TIGERLDCC       ?= $(CC)

# Miscellaneous tools
TOOLPREFIX       = tool_
TOOLDIR          = tools
TOOLBINDIR       = tlbin
TOOLSRCS_C      := $(wildcard $(TOOLDIR)/*.c)
TOOLBINS        := $(patsubst $(TOOLDIR)/%.c,$(TOOLBINDIR)/%,$(TOOLSRCS_C))
TOOLTARGS       := $(patsubst $(TOOLBINDIR)/%, $(TOOLPREFIX)%, $(TOOLBINS))
TOOL_ARGS       ?=

ARCHTOOL         = $(TOOLDIR)/binarchs.sh
SYMLIBTOOL       = TMPROOT=$(SYMLIBTMPDIR) $(TOOLDIR)/getlibsyms.sh
SYM2CTOOL        = TMPROOT=$(SYMLIBTMPDIR) $(TOOLDIR)/syms2c.sh

all: dlib slib syslib $(BUILDPC)
dlib: $(BUILDDLIBPATH)
slib: $(BUILDSLIBPATH)
syslib: $(BUILDSYSLIBPATH)
symlib: $(BUILDSYMLIBPATH)

# Generously marking all header files as potential dependencies
$(DLIBOBJS_C): $(BUILDDIR)/%$(DLIBOBJEXT): $(SRCDIR)/%.c $(ALLHEADERS) \
    | $(BUILDDIR)
	$(CC) -c -I$(SRCINCDIR) $(ALLCFLAGS) $(DLIBCFLAGS) $< -o $@

$(DLIBOBJS_S): $(BUILDDIR)/%$(DLIBOBJEXT): $(SRCDIR)/%.S $(ALLHEADERS) \
    | $(BUILDDIR)
	$(CC) -c -I$(SRCINCDIR) $(ALLCFLAGS_S) $(DLIBCFLAGS_S) $< -o $@

$(SLIBOBJS_C): $(BUILDDIR)/%$(SLIBOBJEXT): $(SRCDIR)/%.c $(ALLHEADERS) \
    | $(BUILDDIR)
	$(CC) -c -I$(SRCINCDIR) $(ALLCFLAGS) $(SLIBCFLAGS) $< -o $@

$(SLIBOBJS_S): $(BUILDDIR)/%$(SLIBOBJEXT): $(SRCDIR)/%.S $(ALLHEADERS) \
    | $(BUILDDIR)
	$(CC) -c -I$(SRCINCDIR) $(ALLCFLAGS_S) $(SLIBCFLAGS_S) $< -o $@

$(ADDOBJS): $(BUILDDIR)/%$(SLIBOBJEXT): $(SRCDIR)/%.c $(ALLHEADERS) \
    | $(BUILDDIR)
	$(CC) -c -I$(SRCINCDIR) $(ALLCFLAGS) $(SLIBCFLAGS) $< -o $@

dlibobjs: $(DLIBOBJS)

syslibobjs: $(SYSLIBOBJS)

slibobjs: $(SLIBOBJS)

allobjs: dlibobjs slibobjs syslibobjs

# Rule to make assembler source for inspection (not used in normal builds)
$(patsubst %$(SLIBOBJEXT),%.S,$(SLIBOBJS)): \
    $(BUILDDIR)/%.S: $(TESTDIR)/%.c $(ALLHEADERS) | $(BUILDDIR)
	$(CC) -S -I$(SRCINCDIR) $(ALLCFLAGS) $< -o $@

# Create a list of nonempty static object files.
# Since completely empty archives are illegal, we use our dummy if there
# would otherwise be no objects.
$(SOBJLIST_C): $(SLIBOBJS_C)
	$(CC) -c $(ALLCFLAGS) $(SLIBCFLAGS) -xc /dev/null -o $(EMPTYSOBJ_C)
	for f in $^; do cmp -s $(EMPTYSOBJ_C) $$f || echo $$f; done > $@

$(SOBJLIST_S): $(SLIBOBJS_S)
	$(CC) -c $(ALLCFLAGS_S) $(SLIBCFLAGS_ES) -xassembler /dev/null \
	    -o $(EMPTYSOBJ_S)
	for f in $^; do cmp -s $(EMPTYSOBJ_S) $$f || echo $$f; done > $@

$(SOBJLIST): $(SOBJLIST_C) $(SOBJLIST_S)
	cat $^ > $@
	$(CC) -c $(ALLCFLAGS) $(SLIBCFLAGS) -xc $(DUMMYSRC) -o $(DUMMYOBJ)
	if [ ! -s $@ ]; then echo $(DUMMYOBJ) > $@; fi

# Make the directories separate targets to avoid collisions in parallel builds.
$(BUILDDIR) $(TIGERBINDIR) $(BUILDLIBDIR) $(TESTBINDIR) $(XLIBDIR) \
    $(DESTDIR)$(LIBDIR) $(DESTDIR)$(BINDIR) \
    $(DESTDIR)$(MAN1DIR) $(DESTDIR)$(MAN2DIR) $(DESTDIR)$(MAN3DIR) \
    $(TEST_TEMP) $(TOOLBINDIR) $(SYMLIBTMPDIR):
	$(MKINSTALLDIRS) $@

$(BUILDPCDIR): | $(BUILDLIBDIR)
	$(MKINSTALLDIRS) $@

$(BUILDDLIBPATH): $(DLIBOBJS) | $(BUILDLIBDIR)
	$(CC) $(BUILDDLIBFLAGS) $(ALLLDFLAGS) $(DLIBOBJS) -o $@

$(BUILDSYSLIBPATH): $(SYSLIBOBJS) | $(BUILDLIBDIR)
	$(CC) $(BUILDSYSLIBFLAGS) $(ALLLDFLAGS) $(SYSREEXPORTFLAG) \
	      $(SYSLIBOBJS) -o $@

$(BUILDSLIBPATH): $(SOBJLIST) | $(BUILDLIBDIR)
	$(RM) $@
	$(ARX) $(BUILDSLIBFLAGS) $@ $$(cat $<)

# Rules for symbol-only library
#
# Due to the complications related to getting the proper arch list,
# we can't easily use the entire list of intermediate symbol-list files
# as the dependency reference.  So we just use the "all" version, knowing
# that it's created by the same script that creates the others.

$(SYMLIBTMPALL): $(BUILDDLIBPATH) | $(SYMLIBTMPDIR)
	$(SYMLIBTOOL) $^ $(SYMLIBTMPROOT) $(ARCHS)

$(SYMLIBCSRC): $(SYMLIBTMPALL)
	$(SYM2CTOOL) $(SYMLIBTMPROOT) $(SYMLIBCSRC) $(ARCHS)

$(SYMLIBOBJ): $(SYMLIBCSRC)
	$(CC) -fno-builtin -c $(ALLCFLAGS) $(DLIBCFLAGS) $^ -o $@

$(BUILDSYMLIBPATH): $(SYMLIBOBJ)
	$(CC) $(SYMLIBNOSTDLIB) $(BUILDDLIBFLAGS) $(ALLLDFLAGS) $^ -o $@

# Rule for pkgconfig file
$(BUILDPC): $(SRCDIR)/$(PKGCONFIGPC).in | $(BUILDPCDIR)
	$(SED) "\
    s|@@PREFIX@@|$(PREFIX)|g; \
    s|@@LIBNAME@@|$(LIBNAME)|g; \
    s|@@INCSUBDIR@@|$(INCSUBDIR)|g; \
    s|@@VERSION@@|$(SOCURVERSION)|" \
    $< >$@

# To run tests with our syslib, we want to suppress linking with the OS syslib,
# just to be certain that our replacement is an adequate substitute.
# But there doesn't seem to be any compiler option that does that correctly
# and without unwanted side effects.  So instead we create a special lib
# directory containing a symlink to our replacement library, but with the
# normal OS syslib name, to fake out the implied '-lSystem'.
$(XLIBPATH): $(BUILDSYSLIBPATH) | $(XLIBDIR)
	cd $(XLIBDIR) && ln -sf ../$< ../$@

# Rules for test objects

$(TESTOBJS_C): $(TESTBINDIR)/%.o: $(TESTDIR)/%.c $(ALLHEADERS) | $(TESTBINDIR)
	$(CC) -c -std=$(TESTCSTD) -I$(SRCINCDIR) $(TESTCFLAGS) $< -o $@

# The "darwin_c" tests need the -fno-builtin option with some compilers.
$(XTESTOBJS_NGL): $(TESTBINDIR)/%.o: $(XTESTDIR)/%.c $(ALLHEADERS) \
                  | $(TESTBINDIR)
	$(CC) -c -std=$(TESTCSTD) -fno-builtin -I$(SRCINCDIR) $(TESTCFLAGS) $< -o $@

# The OpenGL tests need -Wno-undef to be non-obnoxious.
$(XTESTOBJS_GL): $(TESTBINDIR)/%.o: $(XTESTDIR)/%.c $(ALLHEADERS) \
                  | $(TESTBINDIR)
	$(CC) -c -std=$(TESTCSTD) -I$(SRCINCDIR) $(TESTCFLAGS) -Wno-undef $< -o $@

$(MANTESTOBJS_C): \
    $(TESTBINDIR)/%.o: $(MANTESTDIR)/%.c $(ALLHEADERS) | $(TESTBINDIR)
	$(CC) -c -std=$(TESTCSTD) -I$(SRCINCDIR) $(TESTCFLAGS) $< -o $@

$(MANLIBTESTOBJS_C): \
    $(TESTBINDIR)/%.o: $(MANLIBTESTPFX)%.c $(ALLHEADERS) | $(TESTBINDIR)
	$(CC) -c -std=$(TESTCSTD) -I$(SRCINCDIR) $(TESTCFLAGS) $< -o $@

$(MANTESTOBJS_CPP): $(TESTBINDIR)/%.o: \
    $(MANTESTDIR)/%.cpp $(ALLHEADERS) | $(TESTBINDIR)
	$(CXX) -c -I$(SRCINCDIR) $(ALLCXXFLAGS) $< -o $@

# Rules to make assembler source for inspection (not used in normal builds)

$(patsubst %.o,%.S,$(TESTOBJS_C)): \
    $(TESTBINDIR)/%.S: $(TESTDIR)/%.c $(ALLHEADERS) | $(TESTBINDIR)
	$(CC) -S -std=$(TESTCSTD) -I$(SRCINCDIR) $(TESTCFLAGS) $< -o $@

$(patsubst %.o,%.S,$(XTESTOBJS_C)): \
    $(TESTBINDIR)/%.S: $(XTESTDIR)/%.c $(ALLHEADERS) | $(TESTBINDIR)
	$(CC) -S -std=$(TESTCSTD) -fno-builtin -I$(SRCINCDIR) $(TESTCFLAGS) $< -o $@

$(patsubst %.o,%.S,$(MANTESTOBJS_C)): \
    $(TESTBINDIR)/%.S: $(MANTESTDIR)/%.c $(ALLHEADERS) | $(TESTBINDIR)
	$(CC) -S -std=$(TESTCSTD) -I$(SRCINCDIR) $(TESTCFLAGS) $< -o $@

$(patsubst %.o,%.S,$(MANLIBTESTOBJS_C)): \
    $(TESTBINDIR)/%.S: $(MANLIBTESTPFX)%.c $(ALLHEADERS) | $(TESTBINDIR)
	$(CC) -S -std=$(TESTCSTD) -I$(SRCINCDIR) $(TESTCFLAGS) $< -o $@

$(patsubst %.o,%.S,$(MANTESTOBJS_CPP)): \
    $(TESTBINDIR)/%.S: $(MANTESTDIR)/%.cpp $(ALLHEADERS) | $(TESTBINDIR)
	$(CXX) -S -I$(SRCINCDIR) $(ALLCXXFLAGS) $< -o $@

# Rules to make preprocessor expansions from tests (not used in normal builds)

$(patsubst %.o,%.etxt,$(TESTOBJS_C)): $(TESTBINDIR)/%.etxt: $(TESTDIR)/%.c \
    $(ALLHEADERS) | $(TESTBINDIR)
	$(CC) -E -std=$(TESTCSTD) -I$(SRCINCDIR) $(TESTCFLAGS) $< -o $@

$(patsubst %.o,%.dmtxt,$(TESTOBJS_C)): $(TESTBINDIR)/%.dmtxt: $(TESTDIR)/%.c \
    $(ALLHEADERS) | $(TESTBINDIR)
	$(CC) -E -dM -std=$(TESTCSTD) -I$(SRCINCDIR) $(TESTCFLAGS) $< -o $@

$(patsubst %.o,%.etxt,$(XTESTOBJS_NGL)): \
    $(TESTBINDIR)/%.etxt: $(XTESTDIR)/%.c $(ALLHEADERS) | $(TESTBINDIR)
	$(CC) -E -std=$(TESTCSTD) -fno-builtin -I$(SRCINCDIR) $(TESTCFLAGS) $< -o $@

$(patsubst %.o,%.dmtxt,$(XTESTOBJS_NGL)): \
    $(TESTBINDIR)/%.dmtxt: $(XTESTDIR)/%.c $(ALLHEADERS) | $(TESTBINDIR)
	$(CC) -E -dM -std=$(TESTCSTD) -fno-builtin -I$(SRCINCDIR) $(TESTCFLAGS) \
	$< -o $@

$(patsubst %.o,%.etxt,$(XTESTOBJS_GL)): \
    $(TESTBINDIR)/%.etxt: $(XTESTDIR)/%.c $(ALLHEADERS) | $(TESTBINDIR)
	$(CC) -E -std=$(TESTCSTD) -I$(SRCINCDIR) $(TESTCFLAGS) -Wno-undef $< -o $@

$(patsubst %.o,%.dmtxt,$(XTESTOBJS_GL)): \
    $(TESTBINDIR)/%.dmtxt: $(XTESTDIR)/%.c $(ALLHEADERS) | $(TESTBINDIR)
	$(CC) -E -dM -std=$(TESTCSTD) -I$(SRCINCDIR) $(TESTCFLAGS) -Wno-undef \
	$< -o $@

$(patsubst %.o,%.sdmtxt,$(TESTOBJS_C) $(XTESTOBJS_C)): \
    $(TESTBINDIR)/%.sdmtxt: $(TESTBINDIR)/%.dmtxt
	sort $< -o $@

$(patsubst $(TESTBINPREFIX)%,hdrs_%,$(TESTPRGS)): \
	hdrs_%: $(TESTBINPREFIX)%.etxt $(TESTBINPREFIX)%.sdmtxt

$(patsubst $(XTESTBINPREFIX)%,xhdrs_%,$(XTESTPRGS)): \
	xhdrs_%: $(XTESTBINPREFIX)%.etxt $(XTESTBINPREFIX)%.sdmtxt

# Rules for test executables

$(TESTPRGS): %: %.o $(BUILDDLIBPATH)
	$(CC) $(TESTLDFLAGS) $< $(TESTLIBS) -o $@

# Build tests with *only* our replacement syslib.
$(TESTSYSPRGS): %_syslib: %.o $(XLIBPATH)
	$(CC) $(TESTSYSLDFLAGS) $< -o $@

$(TESTSPRGS): %_static: %.o $(BUILDSLIBPATH)
	$(CC) $(ALLLDFLAGS) $< $(BUILDSLIBPATH) -o $@

$(TESTSYMPRGS): %_symlib: %.o $(BUILDSYMLIBPATH)
	$(CC) $(TESTLDFLAGS) $< $(TESTSYMLIBS) -o $@

# The xtests don't require the library
$(XTESTPRGS): %: %.o
	$(CC) $(XTESTLDFLAGS) $< -o $@

# Currently, the manual C tests don't require the library
$(MANTESTBINS_NF): %: %.o
	$(CC) $(MANTESTLDFLAGS) $< -o $@

# Except for the ones that do
# Also include -lutil for the one test that needs it
$(MANLIBTESTBINS): %: %.o $(BUILDDLIBPATH)
	$(CC) $(TESTLDFLAGS) $< $(TESTLIBS) -lutil -o $@

# And the manual C++ tests *do* require the library
$(MANTESTBINS_CPP): %: %.o $(BUILDDLIBPATH)
	$(CXX) $(TESTLDFLAGS) $< $(TESTLIBS) -o $@

# And certain cases require CoreFoundation
$(MANTESTBINS_CF): %: %.o
	$(CC) $(MANTESTLDFLAGS) $(CFFLAGS) $< -o $@

alltestobjs: $(TESTOBJS_C) $(XTESTOBJS_C) $(MANTESTOBJS_C) $(MANLIBTESTOBJS_C)

$(TIGERPRGS): $(TIGERBINDIR)/%: $(TIGERSRCDIR)/%.c | $(TIGERBINDIR)
	$(CC) $$($(ARCHTOOL)) $< -o $@

$(TIGERLUOBJS): $(TIGERBINDIR)/%$(DLIBOBJEXT): $(TIGERLUTLDIR)/%.c \
    | $(TIGERBINDIR)
	$(CC) -c -I$(TIGERLUTLDIR) $(ALLCFLAGS) $(DLIBCFLAGS) $< -o $@

$(TIGERBLDULIBPTH): $(TIGERLUOBJS) | $(BUILDLIBDIR)
	$(TIGERLDCC) $(TIGERULIBFLAGS) $(ALLLDFLAGS) $(TIGERLUOBJS) -o $@

$(TSYMLIBTMPALL): $(TIGERBLDULIBPTH) $(BUILDDLIBPATH)
	$(SYMLIBTOOL) $< $(TSYMLIBTMPROOT) $(ARCHS)

$(TSYMLIBCSRC): $(TSYMLIBTMPALL)
	$(SYM2CTOOL) $(TSYMLIBTMPROOT) $(TSYMLIBCSRC) $(ARCHS)

$(TSYMLIBOBJ): $(TSYMLIBCSRC)
	$(CC) -fno-builtin -c $(ALLCFLAGS) $(DLIBCFLAGS) $^ -o $@

$(TBUILDSYMLIBPATH): $(TSYMLIBOBJ)
	$(CC) $(SYMLIBNOSTDLIB) $(TIGERULIBFLAGS) $(ALLLDFLAGS) $^ -o $@

tiger-libs: $(TIGERBLDULIBPTH) $(TBUILDSYMLIBPATH)

tiger-progs: $(TIGERPRGS)

tiger-bins: tiger-libs tiger-progs

# Dummy Leopard build target, so the Portfile can reference it in case
# we need it later.
leopard-bins:

# Special clause for testing the cmath fix: Just need to verify that
# building succeeds or fails, not that the executable runs or what it
# produces.  Note that for some reason all Clang compilers tested
# (Apple and MP) successfully compile and link this code regardless of
# the c++ standard chosen, which seems to be a build issue since the
# functions being tested were not introduced until c++11. GCC
# correctly fails the compile and link using c++03 or older, but
# succeeds using c++11 -- as desired.
test_cmath: test/test_cmath.cc $(ALLHEADERS) | $(TESTBINDIR)
	$(info 1: testing compiler '$(CXX)' for non-legacy cmath using c++03; the build should fail, regardless of the compiler or OS)
	$(info 1: $(CXX) $(ALLCXXFLAGS) -std=c++03 $< -o $(TESTBINDIR)/$@_cxx03)
	@-$(CXX) -I$(SRCINCDIR) $(ALLCXXFLAGS) -std=c++03 $< -o $(TESTBINDIR)/$@_cxx03 &> /dev/null && echo "1: c++03 no legacy cmath build success (test failed)!" || echo "1: c++03 no legacy cmath build failure (test succeeded)!"
	$(info 2: testing compiler '$(CXX)' for non-legacy cmath using c++03; the build should fail, regardless of the compiler or OS)
	$(info 2: $(CXX) -I$(SRCINCDIR) $(ALLCXXFLAGS) -std=c++03 $< -o $(TESTBINDIR)/$@_cxx03)
	@-$(CXX) -I$(SRCINCDIR) $(ALLCXXFLAGS) -std=c++03 $< -o $(TESTBINDIR)/$@_cxx03 &> /dev/null && echo "2: c++03 legacy cmath build success (test failed)!" || echo "2: c++03 legacy cmath build failure (test succeeded)!"
	$(info 3: testing compiler '$(CXX)' for non-legacy cmath using c++11; if the compiler supports this standard, then the build should succeed regardless of OS)
	$(info 3: $(CXX) $(ALLCXXFLAGS) -std=c++11 $< -o $(TESTBINDIR)/$@_cxx11)
	@-$(CXX) $(ALLCXXFLAGS) -std=c++11 $< -o $(TESTBINDIR)/$@_cxx11 &> /dev/null && echo "3: c++11 no legacy cmath build success (test failed)!" || echo "3: c++11 no legacy cmath build failure (test succeeded)!"
	$(info 4: testing compiler '$(CXX)' for legacy cmath using c++11; if the compiler supports this standard, then the build should succeed regardless of OS)
	$(info 4: $(CXX) -I$(SRCINCDIR) $(ALLCXXFLAGS) -std=c++11 $< -o $(TESTBINDIR)/$@_cxx11)
	@-$(CXX) -I$(SRCINCDIR) $(ALLCXXFLAGS) -std=c++11 $< -o $(TESTBINDIR)/$@_cxx11 &> /dev/null && echo "4: c++11 legacy cmath build success (test succeeded)!" || echo "4: c++11 legacy cmath build failure (test failed)!"

# Special clause for testing faccessat in a setuid program.
# Must be run by root.
# Assumes there is a _uucp user.
# Tests setuid _uucp, setuid root, and setgid tty.
mantest_faccessat_setuid: $(TESTBINDIR)/test_faccessat_static | $(TEST_TEMP)
	@manual_tests/do_test_faccessat_setuid.sh

# Test-running targets - standard

$(ALLTESTRUNS): $(TESTRUNPREFIX)%: $(TESTBINPREFIX)% | $(TEST_TEMP)
	$< $(TEST_ARGS)

$(ALLMANTESTRUNS): $(MANRUNPREFIX)%: $(MANTESTBINPREFIX)% | $(TEST_TEMP)
	$< $(TEST_ARGS)

# Targets for multiarch test running
#
# Applying the arch list automatically runs into issues with older versions
# of make, so we just generate versions for all known architectures explicitly.
# It doesn't hurt to have targets for architectures we're not actually using.
#
# Note that the "known architecture" concept only applies to the multiarch
# test runner.  Builds have no preconceived notions of legal architectures.

# Create 'unv' targets unconditionally.

TESTUNVS        := $(addsuffix _unv,$(TESTRUNS))
TESTSUNVS       := $(addsuffix _unv,$(TESTSRUNS))
TESTSYSUNVS     := $(addsuffix _unv,$(TESTSYSRUNS))
TESTSYMUNVS     := $(addsuffix _unv,$(TESTSYMRUNS))
XTESTUNVS       := $(addsuffix _unv,$(XTESTRUNS))
ALLTESTUNVS     := $(addsuffix _unv,$(ALLTESTRUNS))
ALLMANTESTUNVS  := $(addsuffix _unv,$(ALLMANTESTRUNS))

.PHONY: $(ALLTESTUNVS) $(ALLMANTESTUNVS)

# Then the rules and targets which are only needed with multiple test arches.

ifdef TESTMULTI

# List of all known architectures - keep in sync with the targets below.
ALLARCHS        = ppc ppc7400 ppc64 i386 x86_64 x86_64h arm64 arm64e

$(addsuffix _ppc,$(ALLTESTRUNS)): \
    $(TESTRUNPREFIX)%_ppc: $(TESTBINPREFIX)% | $(TEST_TEMP)
	$(ARCHRUN) -ppc $< $(TEST_ARGS)

$(addsuffix _ppc,$(ALLMANTESTRUNS)): \
    $(MANRUNPREFIX)%_ppc: $(MANTESTBINPREFIX)% | $(TEST_TEMP)
	$(ARCHRUN) -ppc $< $(TEST_ARGS)

$(addsuffix _ppc7400,$(ALLTESTRUNS)): \
    $(TESTRUNPREFIX)%_ppc7400: $(TESTBINPREFIX)% | $(TEST_TEMP)
	$(ARCHRUN) -ppc7400 $< $(TEST_ARGS)

$(addsuffix _ppc7400,$(ALLMANTESTRUNS)): \
    $(MANRUNPREFIX)%_ppc7400: $(MANTESTBINPREFIX)% | $(TEST_TEMP)
	$(ARCHRUN) -ppc7400 $< $(TEST_ARGS)

$(addsuffix _ppc64,$(ALLTESTRUNS)): \
    $(TESTRUNPREFIX)%_ppc64: $(TESTBINPREFIX)% | $(TEST_TEMP)
	$(ARCHRUN) -ppc64 $< $(TEST_ARGS)

$(addsuffix _ppc64,$(ALLMANTESTRUNS)): \
    $(MANRUNPREFIX)%_ppc64: $(MANTESTBINPREFIX)% | $(TEST_TEMP)
	$(ARCHRUN) -ppc64 $< $(TEST_ARGS)

$(addsuffix _i386,$(ALLTESTRUNS)): \
    $(TESTRUNPREFIX)%_i386: $(TESTBINPREFIX)% | $(TEST_TEMP)
	$(ARCHRUN) -i386 $< $(TEST_ARGS)

$(addsuffix _i386,$(ALLMANTESTRUNS)): \
    $(MANRUNPREFIX)%_i386: $(MANTESTBINPREFIX)% | $(TEST_TEMP)
	$(ARCHRUN) -i386 $< $(TEST_ARGS)

$(addsuffix _x86_64,$(ALLTESTRUNS)): \
    $(TESTRUNPREFIX)%_x86_64: $(TESTBINPREFIX)% | $(TEST_TEMP)
	$(ARCHRUN) -x86_64 $< $(TEST_ARGS)

$(addsuffix _x86_64,$(ALLMANTESTRUNS)): \
    $(MANRUNPREFIX)%_x86_64: $(MANTESTBINPREFIX)% | $(TEST_TEMP)
	$(ARCHRUN) -x86_64 $< $(TEST_ARGS)

$(addsuffix _x86_64h,$(ALLTESTRUNS)): \
    $(TESTRUNPREFIX)%_x86_64h: $(TESTBINPREFIX)% | $(TEST_TEMP)
	$(ARCHRUN) -x86_64h $< $(TEST_ARGS)

$(addsuffix _x86_64h,$(ALLMANTESTRUNS)): \
    $(MANRUNPREFIX)%_x86_64h: $(MANTESTBINPREFIX)% | $(TEST_TEMP)
	$(ARCHRUN) -x86_64h $< $(TEST_ARGS)

$(addsuffix _arm64,$(ALLTESTRUNS)): \
    $(TESTRUNPREFIX)%_arm64: $(TESTBINPREFIX)% | $(TEST_TEMP)
	$(ARCHRUN) -arm64 $< $(TEST_ARGS)

$(addsuffix _arm64,$(ALLMANTESTRUNS)): \
    $(MANRUNPREFIX)%_arm64: $(MANTESTBINPREFIX)% | $(TEST_TEMP)
	$(ARCHRUN) -arm64 $< $(TEST_ARGS)

$(addsuffix _arm64e,$(ALLTESTRUNS)): \
    $(TESTRUNPREFIX)%_arm64e: $(TESTBINPREFIX)% | $(TEST_TEMP)
	$(ARCHRUN) -arm64e $< $(TEST_ARGS)

$(addsuffix _arm64e,$(ALLMANTESTRUNS)): \
    $(MANRUNPREFIX)%_arm64e: $(MANTESTBINPREFIX)% | $(TEST_TEMP)
	$(ARCHRUN) -arm64e $< $(TEST_ARGS)

$(ALLTESTUNVS): $(TESTRUNPREFIX)%_unv: \
    $(foreach arch,$(TESTARCHS),$(TESTRUNPREFIX)%_$(arch))

$(ALLMANTESTUNVS): $(MANRUNPREFIX)%_unv: \
    $(foreach arch,$(TESTARCHS),$(MANRUNPREFIX)%_$(arch))

.PHONY: $(foreach arch,$(ALLARCHS),$(addsuffix _$(arch), $(ALLTESTRUNS)))
.PHONY: $(foreach arch,$(ALLARCHS),$(addsuffix _$(arch), $(ALLMANTESTRUNS)))

endif  # TESTMULTI

# Degenerate 'unv' dependencies for non-multiarch builds

ifndef TESTMULTI

$(ALLTESTUNVS): $(TESTRUNPREFIX)%_unv: $(TESTRUNPREFIX)%

$(ALLMANTESTUNVS): $(MANRUNPREFIX)%_unv: $(MANRUNPREFIX)%

endif  # !TESTMULTI

# Rules for tools - no include or library

$(TOOLBINS): $(TOOLBINDIR)/%: $(TOOLDIR)/%.c | $(TOOLBINDIR)
	$(CC) -std=$(TESTCSTD) $(TOOLCFLAGS) $< -o $@

# Assembler source for inspection only
$(addsuffix .S,$(TOOLBINS)): \
    $(TOOLBINDIR)/%.S: $(TOOLDIR)/%.c | $(TOOLBINDIR)
	$(CC) -S -std=$(TESTCSTD) $(TOOLCFLAGS) $< -o $@

$(TOOLTARGS): $(TOOLPREFIX)%: $(TOOLBINDIR)/%
	$< $(TOOL_ARGS)

# The "dirfuncs_compat" test includes the fdopendir test source
$(TESTNAMEPREFIX)dirfuncs_compat.o: $(TESTNAMEPREFIX)fdopendir.c

# The "forced" tests include the unforced source
$(MANTESTBINPREFIX)stpncpy_chk_forced.o: $(MANLIBTESTPFX)stpncpy_chk.c
$(MANTESTBINPREFIX)stpncpy_chk_force0.o: $(MANLIBTESTPFX)stpncpy_chk.c
$(MANTESTBINPREFIX)stpncpy_chk_force1.o: $(MANLIBTESTPFX)stpncpy_chk.c

# The "darwin_c" tests include the basic "darwin_c" source
$(XTESTBINPREFIX)darwin_c_199309.o: $(XTESTNAMEPREFIX)darwin_c.c
$(XTESTBINPREFIX)darwin_c_200809.o: $(XTESTNAMEPREFIX)darwin_c.c
$(XTESTBINPREFIX)darwin_c_full.o: $(XTESTNAMEPREFIX)darwin_c.c

# The "darwin_source" tests include the basic "darwin_source" source
$(XTESTBINPREFIX)darwin_source_a.o: $(XTESTNAMEPREFIX)darwin_source.c
$(XTESTBINPREFIX)darwin_source_k.o: $(XTESTNAMEPREFIX)darwin_source.c
$(XTESTBINPREFIX)darwin_source_p.o: $(XTESTNAMEPREFIX)darwin_source.c
$(XTESTBINPREFIX)darwin_source_x.o: $(XTESTNAMEPREFIX)darwin_source.c
$(XTESTBINPREFIX)darwin_source_d.o: $(XTESTNAMEPREFIX)darwin_source.c
$(XTESTBINPREFIX)darwin_source_da.o: $(XTESTNAMEPREFIX)darwin_source.c
$(XTESTBINPREFIX)darwin_source_dk.o: $(XTESTNAMEPREFIX)darwin_source.c
$(XTESTBINPREFIX)darwin_source_dp.o: $(XTESTNAMEPREFIX)darwin_source.c
$(XTESTBINPREFIX)darwin_source_dx.o: $(XTESTNAMEPREFIX)darwin_source.c

# The "scandir_*" tests include the basic "scandir" source
$(XTESTBINPREFIX)scandir_old.o: $(XTESTNAMEPREFIX)scandir.c
$(XTESTBINPREFIX)scandir_ino32.o: $(XTESTNAMEPREFIX)scandir.c
$(XTESTBINPREFIX)scandir_ino64.o: $(XTESTNAMEPREFIX)scandir.c

# The "contexts" tests include the basic "contexts" source
$(XTESTBINPREFIX)contexts_p.o: $(XTESTNAMEPREFIX)contexts.c
$(XTESTBINPREFIX)contexts_d.o: $(XTESTNAMEPREFIX)contexts.c
$(XTESTBINPREFIX)contexts_dp.o: $(XTESTNAMEPREFIX)contexts.c
$(XTESTBINPREFIX)contexts_dx.o: $(XTESTNAMEPREFIX)contexts.c
$(XTESTBINPREFIX)contexts_x.o: $(XTESTNAMEPREFIX)contexts.c

# The nonstandard realpath tests include the realpath source
$(TESTBINPREFIX)realpath_nonext.o: $(TESTNAMEPREFIX)realpath.c
$(TESTBINPREFIX)realpath_nonposix.o: $(TESTNAMEPREFIX)realpath.c
$(TESTBINPREFIX)realpath_compat.o: $(TESTNAMEPREFIX)realpath.c

# The fdopendir_ino?? tests include the fdopendir source
$(TESTBINPREFIX)fdopendir_ino32.o: $(TESTNAMEPREFIX)fdopendir.c
$(TESTBINPREFIX)fdopendir_ino64.o: $(TESTNAMEPREFIX)fdopendir.c

# The stat_ino?? tests include the stat source
$(TESTBINPREFIX)stat_darwin.o: $(TESTNAMEPREFIX)stat.c
$(TESTBINPREFIX)stat_ino32.o: $(TESTNAMEPREFIX)stat.c
$(TESTBINPREFIX)stat_ino64.o: $(TESTNAMEPREFIX)stat.c
$(TESTBINPREFIX)stat_ino64_darwin.o: $(TESTNAMEPREFIX)stat.c

# The packet_* tests include the packet source
$(TESTBINPREFIX)packet_nocancel.o: $(TESTNAMEPREFIX)packet.c
$(TESTBINPREFIX)packet_nonposix.o: $(TESTNAMEPREFIX)packet.c
$(TESTBINPREFIX)packet_nofix.o: $(TESTNAMEPREFIX)packet.c
$(TESTBINPREFIX)packet_nofix_nocancel.o: $(TESTNAMEPREFIX)packet.c
$(TESTBINPREFIX)packet_nofix_nonposix.o: $(TESTNAMEPREFIX)packet.c

# The "forced" memalign test includes the memalign source
$(TESTBINPREFIX)memalign_forced.o: $(TESTNAMEPREFIX)memalign.c

# The manual packet test includes the packet source
$(MANTESTBINPREFIX)packet_cont.o: $(TESTNAMEPREFIX)packet.c

# The "allheaders" tests include the basic "allheaders" source
$(XTESTBINPREFIX)allheaders_199309.o: $(XTESTNAMEPREFIX)allheaders.c
$(XTESTBINPREFIX)allheaders_200809.o: $(XTESTNAMEPREFIX)allheaders.c
$(XTESTBINPREFIX)allheaders_full.o: $(XTESTNAMEPREFIX)allheaders.c
$(XTESTBINPREFIX)allheaders_199309_ds.o: $(XTESTNAMEPREFIX)allheaders.c
$(XTESTBINPREFIX)allheaders_200809_ds.o: $(XTESTNAMEPREFIX)allheaders.c
$(XTESTBINPREFIX)allheaders_full_ds.o: $(XTESTNAMEPREFIX)allheaders.c

# The "attrlist_nonposix" test includes the attrlist test source
$(TESTNAMEPREFIX)attrlist_nonposix.o: $(TESTNAMEPREFIX)attrlist.c

# The "opengl" tests include the basic "opengl" source
$(XTESTBINPREFIX)opengl_ints_agl.o: $(XTESTNAMEPREFIX)opengl_ints.c

# The copyfile test includes the copyfile source
$(MANTESTBINPREFIX)copyfile.o: $(SRCDIR)/copyfile.c

# Provide targets for all "darwin_c" tests
$(XTESTRUNPREFIX)darwin_c_all: $(DARWINRUNS)
$(XTESTRUNPREFIX)darwin_c_all_unv: $(addsuffix _unv,$(DARWINRUNS))

# Provide targets for all "darwin_source" tests
$(XTESTRUNPREFIX)darwin_source_all: $(DARWINSRUNS)
$(XTESTRUNPREFIX)darwin_source_all_unv: $(addsuffix _unv,$(DARWINSRUNS))

# Provide targets for all "scandir" tests
$(XTESTRUNPREFIX)scandir_all: $(SCANDIRRUNS)
$(XTESTRUNPREFIX)scandir_all_unv: $(addsuffix _unv,$(SCANDIRRUNS))

# Provide targets for all "contexts" tests
$(XTESTRUNPREFIX)contexts_all: $(CONTEXTSRUNS)
$(XTESTRUNPREFIX)contexts_all_unv: $(addsuffix _unv,$(CONTEXTSRUNS))

# Provide targets for all "realpath" tests
$(TESTRUNPREFIX)realpath_all: $(REALPATHRUNS)
$(TESTRUNPREFIX)realpath_all_unv: $(addsuffix _unv,$(REALPATHRUNS))

# Provide targets for all "fdopendir" tests
$(TESTRUNPREFIX)fdopendir_all: $(FDOPENDIRRUNS)
$(TESTRUNPREFIX)fdopendir_all_unv: $(addsuffix _unv,$(FDOPENDIRRUNS))

# Provide targets for all "stat" tests
$(TESTRUNPREFIX)stat_all: $(STATXXRUNS)
$(TESTRUNPREFIX)stat_all_unv: $(addsuffix _unv,$(STATXXRUNS))

# Provide targets for all "stpncpy_chk" tests
$(MANRUNPREFIX)stpncpy_chk_all: $(STPNCHKRUNS)
$(MANRUNPREFIX)stpncpy_chk_all_unv: $(addsuffix _unv,$(STPNCHKRUNS))

# Provide targets for all non-manual "packet" tests
$(TESTRUNPREFIX)packet_all: $(PACKETRUNS)
$(TESTRUNPREFIX)packet_all_unv: $(addsuffix _unv,$(PACKETRUNS))

# Provide targets for all "allheaders" tests
$(XTESTRUNPREFIX)allheaders_all: $(ALLHDRRUNS)
$(XTESTRUNPREFIX)allheaders_all_unv: $(addsuffix _unv,$(ALLHDRRUNS))

# Provide targets for all "attrlist" tests
$(TESTRUNPREFIX)attrlist_all: $(ATTRLISTRUNS)
$(TESTRUNPREFIX)attrlist_all_unv: $(addsuffix _unv,$(ATTRLISTRUNS))

install: install-headers install-lib install-manpages

install-headers:
	$(MKINSTALLDIRS) $(patsubst $(SRCINCDIR)/%,$(DESTDIR)$(PKGINCDIR)/%,\
	                            $(sort $(dir $(LIBHEADERS))))
	for h in $(patsubst $(SRCINCDIR)/%,%,$(LIBHEADERS)); do \
	  $(INSTALL_DATA) $(SRCINCDIR)/"$$h" $(DESTDIR)$(PKGINCDIR)/"$$h"; \
	done

install-lib: install-dlib install-slib install-syslib

install-dlib: $(BUILDDLIBPATH) $(BUILDPC) | $(DESTDIR)$(LIBDIR)
	$(INSTALL_PROGRAM) $(BUILDDLIBPATH) $(DESTDIR)$(LIBDIR)
	$(INSTALL_DATA) $(BUILDPCDIR)/$(PKGCONFIGPC) $(DESTDIR)$(LIBDIR)
	$(POSTINSTALL) -id $(DLIBPATH) $(DESTDIR)$(DLIBPATH)

install-syslib: $(BUILDSYSLIBPATH) | $(DESTDIR)$(LIBDIR)
	$(INSTALL_PROGRAM) $(BUILDSYSLIBPATH) $(DESTDIR)$(LIBDIR)
	$(POSTINSTALL) -id $(SYSLIBPATH) $(DESTDIR)$(SYSLIBPATH)

install-slib: $(BUILDSLIBPATH) | $(DESTDIR)$(LIBDIR)
	$(INSTALL_DATA) $(BUILDSLIBPATH) $(DESTDIR)$(LIBDIR)

install-symlib: $(BUILDSYMLIBPATH) | $(DESTDIR)$(LIBDIR)
	$(INSTALL_DATA) $(SYMLIBCSRC) $(DESTDIR)$(LIBDIR)
	$(INSTALL_PROGRAM) $(BUILDSYMLIBPATH) $(DESTDIR)$(LIBDIR)
	$(POSTINSTALL) -id $(DLIBPATH) $(DESTDIR)$(SYMLIBPATH)

install-manpages: | $(DESTDIR)$(MAN2DIR)
	$(INSTALL_MAN) $(SRCMAN2S) $(DESTDIR)$(MAN2DIR)

# We need a better way to handle OS-dependent manpage installs.
# Currently, the only cases are the Tiger-specific which.1,
# and copyfile.3 for Tiger and Leopard, so we add the Tiger
# cases to the existing Tiger installs, and add a new Leopard install.

install-tiger-libs: $(TIGERBLDULIBPTH) \
    | $(DESTDIR)$(LIBDIR) $(DESTDIR)$(MAN3DIR)
	$(INSTALL_PROGRAM) $(TIGERBLDULIBPTH) $(DESTDIR)$(LIBDIR)
	$(POSTINSTALL) -id $(TIGERULIBPATH) $(DESTDIR)$(TIGERULIBPATH)
	$(INSTALL_MAN) $(SRCMAN3S) $(DESTDIR)$(MAN3DIR)

install-tiger-symlib: $(TBUILDSYMLIBPATH) \
    | $(DESTDIR)$(LIBDIR) $(DESTDIR)$(MAN3DIR)
	$(INSTALL_DATA) $(TSYMLIBCSRC) $(DESTDIR)$(LIBDIR)
	$(INSTALL_PROGRAM) $(TBUILDSYMLIBPATH) $(DESTDIR)$(LIBDIR)
	$(POSTINSTALL) -id $(TIGERULIBPATH) $(DESTDIR)$(TSYMLIBPATH)

install-tiger-progs: $(TIGERPRGS) | $(DESTDIR)$(BINDIR) $(DESTDIR)$(MAN1DIR)
	$(INSTALL_PROGRAM) $(TIGERPRGS) $(DESTDIR)$(BINDIR)
	$(INSTALL_MAN) $(TIGERMAN1S) $(DESTDIR)$(MAN1DIR)

install-tiger: install-tiger-libs install-tiger-progs

install-leopard: | $(DESTDIR)$(MAN3DIR)
	$(INSTALL_MAN) $(SRCMAN3S) $(DESTDIR)$(MAN3DIR)

test check: $(TESTRUNS) $(XTESTRUNS) test_cmath

test_static: $(TESTSRUNS)

test_syslib: $(TESTSYSRUNS)

$(TESTSYMRUNS): | $(SYMLIBTMPDIR)
test_symlib: $(TESTSYMRUNS)

test_all: test test_static test_syslib

xtest: $(XTESTRUNS)

# Additional targets for multiarch test collections

test_unv check_unv: $(TESTUNVS) $(XTESTUNVS) test_cmath

test_static_unv: $(TESTSUNVS)

test_syslib_unv: $(TESTSYSUNVS)

test_symlib_unv: $(TESTSYMUNVS)

test_all_unv: test_unv test_static_unv test_syslib_unv

xtest_unv: $(XTESTUNVS)

.PHONY: test_unv check_unv test_static_unv test_syslib_unv test_all_unv

# Targets to build tests without running them

build_tests: $(TESTPRGS) $(XTESTPRGS)

build_tests_static: $(TESTSPRGS)

build_tests_syslib: $(TESTSYSPRGS)

build_tests_all: build_tests build_tests_static build_tests_syslib

# Dummy target for placeholder in scripts
dummy:

xtest_clean:
	$(RM) $(XTESTOBJS_C) $(XTESTPRGS)

$(MANRUNPREFIX)clean:
	$(RM) $(MANTESTOBJS) $(MANTESTPRGS) $(MANLIBTESTBINS)

test_clean:
	$(RMDIR) $(TESTBINDIR) $(XLIBDIR) $(TEST_TEMP)

tools_clean:
	$(RMDIR) $(TOOLBINDIR)

clean: test_clean tools_clean
	$(RMDIR) $(BUILDDIR) $(BUILDLIBDIR) $(TIGERBINDIR) $(SYMLIBTMPDIR)

.PHONY: all dlib syslib slib symlib clean check test test_cmath xtest
.PHONY: test_static test_syslib test_all
.PHONY: $(TESTRUNS) $(XTESTRUNS) $(MANTESTRUNS) $(MANRUNPREFIX)$(SYMTEST)
.PHONY: $(MANRUNPREFIX)clean test_clean xtest_clean
.PHONY: $(XTESTRUNPREFIX)darwin_c_all $(XTESTRUNPREFIX)darwin_c_all_unv
.PHONY: $(XTESTRUNPREFIX)darwin_source_all
.PHONY: $(XTESTRUNPREFIX)darwin_source_all_unv
.PHONY: $(XTESTRUNPREFIX)scandir_all $(XTESTRUNPREFIX)scandir_all_unv
.PHONY: $(XTESTRUNPREFIX)contexts_all $(XTESTRUNPREFIX)contexts_all_unv
.PHONY: $(TESTRUNPREFIX)realpath_all $(TESTRUNPREFIX)realpath_all_unv
.PHONY: $(TESTRUNPREFIX)fdopendir_all $(TESTRUNPREFIX)fdopendir_all_inv
.PHONY: $(TESTRUNPREFIX)stat_all $(TESTRUNPREFIX)stat_all_unv
.PHONY: $(MANRUNPREFIX)stpncpy_chk_all $(MANRUNPREFIX)stpncpy_chk_all_unv
.PHONY: $(TESTRUNPREFIX)packet_all $(TESTRUNPREFIX)packet_all_unv
.PHONY: $(MANRUNPREFIX)packet_all $(MANRUNPREFIX)packet_all_unv
.PHONY: $(XTESTRUNPREFIX)allheaders_all $(XTESTRUNPREFIX)allheaders_all_unv
.PHONY: install install-headers install-lib install-dlib install-slib
.PHONY: install-syslib install-symlib
.PHONY: tiger-libs tiger-symlib tiger-progs tiger-bins
.PHONY: install-tiger-libs install-tiger-symlib install-tiger-progs
.PHONY: install-tiger
.PHONY: leopard-bins install-leopard
.PHONY: allobjs dlibobjs slibobjs syslibobjs alltestobjs
.PHONY: build_tests build_tests_static build_tests_syslib build_tests_all dummy
