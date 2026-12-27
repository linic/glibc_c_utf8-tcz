#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: 2026 linic <linic@hotmail.ca>

##################################################################
# The package's test. Runs inside Tiny Core 17.1 on an emulated 486
# (the kit's QEMU_CPU), as user tc, after the kit's guest/run.sh loaded
# glibc_c_utf8.tcz with tce-load, then TEST_DEPS (config.mk). Exit
# status 0 means it passed.
#
#   1. The locale is there, and glibc takes all of its categories.
#   2. GNU grep and sed, Tiny Core's official ones, see letters where
#      they saw bytes.
#   3. tmux, which refuses to start without a UTF-8 locale, starts and
#      shows accents.
#
# What matters is also checked without the locale, to show that it's
# this extension that makes the difference: its folder is moved away for
# that one command.
#
# This file is in UTF-8. Busybox ash.
##################################################################

set -u
failures=0
locale=/usr/lib/locale/C.utf8
unset LC_ALL LC_CTYPE LANG

# check DESCRIPTION COMMAND...: run a test command, say ok or FAILED.
check()
{
  description=$1
  shift
  if "$@"; then
    echo "ok: $description"
  else
    echo "FAILED: $description"
    failures=$((failures + 1))
  fi
}

# same DESCRIPTION EXPECTED ACTUAL
same()
{
  check "$1: $2" [ "$2" = "$3" ]
  [ "$2" = "$3" ] || echo "    got: $3"
}

# with COMMAND...: in C.UTF-8.
with()
{
  LC_ALL=C.UTF-8 "$@" 2>&1
}

# hidden COMMAND...: while the locale isn't there.
hidden()
{
  sudo mv "$locale" "$locale.away"
  "$@" 2>&1
  sudo mv "$locale.away" "$locale"
}

echo "-- the locale"
check "it comes from glibc_c_utf8.tcz" \
  [ "$(readlink $locale/LC_CTYPE)" = "/tmp/tcloop/glibc_c_utf8$locale/LC_CTYPE" ]
check "locale -a lists it" sh -c 'locale -a | grep -qx C.utf8'
# One category that glibc doesn't take, and it says "Cannot set LC_ALL"
same "its character set, and no complaint" "UTF-8" "$(with locale charmap)"
same "without it" "ANSI_X3.4-1968" "$(hidden with locale charmap | tail -n 1)"

echo "-- grep and sed"
# The official ones, in /usr/local/bin; busybox has the others.
grep=/usr/local/bin/grep
sed=/usr/local/bin/sed
# 11 letters, 14 bytes
word='Été à Lévis'
count_letters()
{
  echo "$word" | "$@" "$grep" -o . | wc -l
}
same "letters in \"$word\"" 11 "$(count_letters with)"
check "not so without it" [ "$(hidden count_letters with)" -ne 11 ]
same "in capitals" "ÉTÉ À LÉVIS" "$(echo "$word" | with "$sed" 's/.*/\U&/')"
# A list, not a range: [è-ë] is refused in C.UTF-8 (README)
same "one of a list" "à" "$(echo "$word" | with "$grep" -o '[àâ]')"

echo "-- tmux"
# No locale is named here: tmux looks for a UTF-8 one by itself.
T()
{
  tmux -L locale-test "$@"
}
said=$(hidden tmux -V)
check "without it, tmux says: $said" [ "${said#*UTF-8}" != "$said" ]
T -f /dev/null new-session -d -x 60 -y 5 "echo 'Hôtel à Québec, 5 €'; sleep 60"
sleep 5
same "tmux shows" "Hôtel à Québec, 5 €" "$(T capture-pane -p | head -n 1)"
T kill-server

[ "$failures" -eq 0 ]
