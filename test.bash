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