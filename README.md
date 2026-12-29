<!--
SPDX-License-Identifier: GPL-2.0-or-later
SPDX-FileCopyrightText: 2026 linic <linic@hotmail.ca>
-->

# glibc_c_utf8-tcz

`glibc_c_utf8.tcz` is the C.UTF-8 locale for Tiny Core 17.x x86, already
compiled: 412 KB in `/usr/lib/locale/C.utf8`, a 64 KB extension.

Tiny Core's core has only the C locale, whose character set is ASCII. Some
programs then lose or refuse accents, and tmux doesn't start:

```
tmux: need UTF-8 locale (LC_CTYPE) but have ANSI_X3.4-1968
```

Made with [tcz-kit](https://gitlab.com/linichotmailca/tcz-kit), in `kit/`, and tested
in Tiny Core with [qemu-lab](https://gitlab.com/linichotmailca/qemu-lab), in
`qemu-lab/`.

## Using it

Put `glibc_c_utf8.tcz` and its `.md5.txt` in `/etc/sysconfig/tcedir/optional/`,
then:

```sh
tce-load -i glibc_c_utf8
echo glibc_c_utf8.tcz >> /etc/sysconfig/tcedir/onboot.lst    # at every boot
```

- tmux finds the locale by itself.
- For one program: `LC_ALL=C.UTF-8 PROGRAM`.
- For everything: the boot code `lang=C.UTF-8`, with the extension in
  `onboot.lst`.

An extension whose program needs it names `glibc_c_utf8.tcz` in its `.dep`.

The terminal has to show UTF-8 too. Tiny Core's aterm doesn't: it knows
ISO-8859-1.

## What C.UTF-8 is, and isn't

It's the C locale with UTF-8 as its character set: every Unicode letter is
known, with its capital and its width. What a language decides stays as in C:
messages and dates in English, letters sorted by their code (`zèbre` before
`école`).

**Ranges of accented letters don't work in regular expressions**:
`grep '[è-ë]'` says "Invalid collation character". glibc made this choice to
keep the locale small, and its release notes for 2.35 say so
([bug 28255](https://sourceware.org/bugzilla/show_bug.cgi?id=28255)). Lists
work: `grep '[èéêë]'`.

For a language's own rules, make its locale on the machine, with Tiny Core's
`getlocale.tcz`.

## Why compiled here

Tiny Core's way is to compile a locale on the machine: `glibc_apps.tcz` has the
compiler, `localedef`, and `glibc_i18n_locale.tcz` the sources; `getlocale.tcz`
runs one on the other. No official extension has a compiled UTF-8 locale, and
C.UTF-8 isn't in `getlocale`'s list.

Compiling takes RAM, almost all of it for the map of UTF-8, which every locale
has to read:

| Locale | `localedef` needs | Result |
|---|---|---|
| `C` | 53 MB | 412 KB |
| `en_US`, `fr_CA` | 92 MB | 2.9 MB |

Once booted on a machine with 96 MB, the official Tiny Core 17.1 has 35 MB
available: too little for either. This extension holds the result.

**C, not a language's**, because it's the smallest, and because it adds UTF-8
without changing anything else: a script that sorts or reads dates keeps
working.

**A folder of files, not `locale-archive`**, the single file that `localedef`
writes by default: two extensions can't share one file, and `getlocale` puts the
locales it makes there.

**The version is glibc's**: compiled locales belong to the glibc that made them,
here the one in Tiny Core 17.x's `core.gz`.

## Building

On Debian or Ubuntu, with Docker and git installed:

```sh
git submodule update --init
make host-setup   # once: the tools of both (squashfs-tools, zsync, QEMU, ...)
make
```

`make` downloads the two official extensions, pinned by sha256; runs `localedef`
in a 32-bit Tiny Core, in Docker (`Dockerfile`); packs and checks the extension;
tests it; compiles a second time in another Tiny Core image, and stops if one
byte differs; and writes `release/2.42/`. `make help` lists the steps.

The sources archive in the release has both official extensions: Tiny Core's
mirrors only keep the newest.

## The test

`test/run.sh`, in the official Tiny Core 17.1 on QEMU's 486: glibc takes every
category of the locale; GNU grep and sed count and capitalize accented letters;
tmux starts and shows them. The same commands are run without the locale too,
to show what it changes.

Not tested: a real 486 or Pentium II.

## A new version

When Tiny Core updates its glibc, `make fetch` stops: the mirrors have other
files than those pinned.

1. In `config.mk`: `VERSION`, glibc's version (in `glibc_apps.tcz`'s `.info`),
   and the two sha256, which `make fetch` prints.
2. The same version in `info/glibc_c_utf8.tcz.info.in` and `info/COPYRIGHT`, and
   a line at the end of `info/changelog.txt`.
3. Commit, then `make`, `make push` and `make publish`
   ([the kit's guide](kit/docs/writing-a-package.md), "A new release").

## Licence

The files here are under the GPL, version 2 or later (`LICENSE`). The locale is
glibc's, under the LGPL, version 2.1 or later: `info/COPYRIGHT` ships with it.
`make lint` checks that every file says its licence.
