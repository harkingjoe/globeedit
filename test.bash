#!/bin/bash
# SPDX-FileCopyrightText: 2026 harkingjoe
# SPDX-License-Identifier: BSD-3-Clause

ng () {
	echo "${1}行目のテスト失敗"
	res=1
}

res=0


repo=$(pwd)
work=/tmp/globeedit_test
rm -rf $work
mkdir $work
cd $work

cmd=$repo/globeedit

cp "$repo"/testdata/*.png .
echo hello > text.png

### ASPECT RATIO MISMATCH ###
out=$("$cmd" --base earth.png --middle square.png 2> err)
[ "$?" = 1 ]      || ng "$LINENO"
[ "${out}" = "" ] || ng "$LINENO"
[ "$(cat err)" = "globeedit: aspect ratio mismatch: square.png" ] || ng "$LINENO"

### MISMATCH WITH --in ###
mkdir in
cp earth.png square.png in/
out=$("$cmd" --in in --base earth.png --middle square.png 2> err)
[ "$?" = 1 ]      || ng "$LINENO"
[ "${out}" = "" ] || ng "$LINENO"
[ "$(cat err)" = "globeedit: aspect ratio mismatch: square.png" ] || ng "$LINENO"

### MISSING BASE IMAGE ###
out=$("$cmd" --base nofile.png 2> err)
[ "$?" = 1 ]      || ng "$LINENO"
[ "${out}" = "" ] || ng "$LINENO"
[ "$(cat err)" = "globeedit: cannot read: nofile.png" ] || ng "$LINENO"

### NOT A PNG IMAGE ###
out=$("$cmd" --base text.png 2> err)
[ "$?" = 1 ]      || ng "$LINENO"
[ "${out}" = "" ] || ng "$LINENO"
[ "$(cat err)" = "globeedit: not a PNG image: text.png" ] || ng "$LINENO"

### BAD OPTIONS ###
out=$("$cmd" --base earth.png --out nodir 2> err)
[ "$?" = 1 ]      || ng "$LINENO"
[ "${out}" = "" ] || ng "$LINENO"
[ "$(cat err)" = "globeedit: not a directory: nodir" ] || ng "$LINENO"

out=$("$cmd" --base earth.png --name a/b 2> err)
[ "$?" = 1 ]      || ng "$LINENO"
[ "${out}" = "" ] || ng "$LINENO"
[ "$(cat err)" = "globeedit: invalid name: a/b" ] || ng "$LINENO"

out=$("$cmd" --unknown 2> err)
[ "$?" = 2 ]      || ng "$LINENO"
[ "${out}" = "" ] || ng "$LINENO"

out=$("$cmd" --base 2> err)    # 値がない
[ "$?" = 2 ]      || ng "$LINENO"
[ "${out}" = "" ] || ng "$LINENO"

[ "${res}" = 0 ] && echo OK
exit $res