# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: 2026 linic <linic@hotmail.ca>

# Everything that changes from one release to the next. The Makefile
# includes this file before kit/tcz.mk.

# glibc's version: a compiled locale is made by one glibc, for that
# glibc. It has to be the one in Tiny Core's core.gz, which is also
# glibc_apps.tcz's.
VERSION = 2.42

# The two official extensions the locale is made with, pinned:
#   glibc_apps          localedef, the compiler of locales
#   glibc_i18n_locale   the locales' source: locales/C, charmaps/UTF-8
# When Tiny Core updates its glibc, the mirrors have other files, and
# "make fetch" stops and prints their sha256: that's a new version
# (README, "A new version").
IMAGE_TCZ = glibc_apps glibc_i18n_locale
IMAGE_TCZ_SHA256_glibc_apps = 6c45a3a151855556ced8a3a5b2f9c066752dd2d4064a3555c9780ab1bd275070
IMAGE_TCZ_SHA256_glibc_i18n_locale = 70f23588832ea590fb81d016ad03c1b84e2cd83a391fa37f2b804ae3f7d830c6

# Both go in the release's sources archive. One is the source, and the
# mirrors only keep the newest of each: without them, nobody could make
# this version again after Tiny Core's next glibc.
SOURCE_FILES = $(IMAGE_TCZ:%=$(IMAGE_TCZ_DIR)/%.tcz)

# ---------------------------------------------------------------
# The extension, for kit/tcz.mk

# Named like Tiny Core's own parts of glibc (glibc_apps, glibc_gconv,
# glibc_i18n_locale).
NAME = glibc_c_utf8

# ---------------------------------------------------------------
# The test (test/run.sh) in Tiny Core, for qemu-lab/extensions.mk

# What has to pass before a release: qemu-lab's "make test".
RELEASE_TESTS = test

# Official programs that act on the locale: Tiny Core's own grep and sed
# are busybox's, which don't. deps-scan looks at these too.
TEST_DEPS = tmux grep sed
DEPS_SCAN_EXTRA = $(TEST_DEPS)

# For make host-setup: what qemu-lab needs on the build machine.
HOST_PACKAGES = qemu-system-x86 e2fsprogs

# ---------------------------------------------------------------

LINT_FILES = test/run.sh

# "make push" and "make publish": the same branch and the same signed
# release on both hosts. linic.asc is the public part of the key.
PROJECT_URL = https://gitlab.com/linichotmailca/glibc_c_utf8-tcz
GITHUB_URL = https://github.com/linic/glibc_c_utf8-tcz
SIGNING_KEY = linic.asc
SIGNING_KEY_FPR = 94F088788DDCF62B42051F555A047790CC06309F
