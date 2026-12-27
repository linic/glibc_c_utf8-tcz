# check=skip=InvalidDefaultArgInFrom
# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: 2026 linic <linic@hotmail.ca>

# Compiles the C.UTF-8 locale in a 32-bit Tiny Core 17.1, with Tiny
# Core's own localedef. The kit's tcz-docker-export builds the "export"
# stage and writes its files to build/compile/.
#
# TC_IMAGE is the image to compile in: the kit pins it by digest
# (kit/lib/images.mk). It has no default here, so the pin lives in one
# place; the first line keeps Docker from warning about that.

ARG TC_IMAGE

FROM ${TC_IMAGE} AS compile
# glibc_apps and glibc_i18n_locale (config.mk). Mounted for this RUN
# only. No network: nothing here downloads.
RUN --network=none --mount=type=bind,source=cache/image-tcz,target=/tmp/image-tcz \
    for tcz in /tmp/image-tcz/*.tcz; do tce-load -i "$tcz" > /dev/null || exit 1; done

# -i C, -f UTF-8   the C locale's rules, with UTF-8 as its characters:
#                  /usr/share/i18n/locales/C and charmaps/UTF-8.gz
# --no-archive     a folder of files. The other form, one file for all
#                  locales (/usr/lib/locale/locale-archive), can't be
#                  shared by two extensions: the first one loaded would
#                  hide the other's.
# C.utf8           where glibc looks for "C.UTF-8", "C.utf8", "C.UTF8":
#                  it writes the character set in lower case, without
#                  the dash
RUN --network=none mkdir -p /home/tc/out/usr/lib/locale \
    && localedef --no-archive -i C -f UTF-8 /home/tc/out/usr/lib/locale/C.utf8

FROM scratch AS export
COPY --from=compile /home/tc/out/ /
