<!--
SPDX-License-Identifier: GPL-2.0-or-later
SPDX-FileCopyrightText: 2026 linic <linic@hotmail.ca>
-->

# Notes for working on glibc_c_utf8-tcz

A package made with tcz-kit (`kit/`): the kit's CLAUDE.md and
docs/writing-a-package.md apply. qemu-lab (`qemu-lab/`) tests it:
docs/in-a-repository.md and docs/extensions.md there. What's particular to
this one:

- There's no program: the whole build is one `localedef` command, in
  the Dockerfile, which explains its options.
- The official extensions it's made with are also its source, so they
  are in both `IMAGE_TCZ` and `SOURCE_FILES`.
- glibc always looks in `/usr/lib/locale`, whatever `LOCPATH` says: to
  test without the locale, `test/run.sh` moves the folder away.
- pure586 packs the same locale under the same name for its own system
  (its `pkg/glibc-c-utf8`): keep the name and the folder the same, so
  that an extension which depends on it works on both.
- The other packages find it through `LOCAL_DEP_DIRS`, in
  `release/VERSION/`: a new version means changing that path in them.
