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

editor=$work/app/lib/GlobeEditor/GlobeEditor
+mkdir -p app/lib/GlobeEditor
+cp "$repo/globeedit" app/
+cp "$repo/testdata/fake_editor" $editor
+cp "$repo/testdata/bundled.png" app/lib/GlobeEditor/map_initial.PNG   # 同梱の背景画像のかわり
+cmd=$work/app/globeedit

cp "$repo"/testdata/*.png .
echo hello > text.png
touch empty                   # 空の標準入力に使う

### ASPECT RATIO MISMATCH (STDIN) ###
out=$(cat square.png | "$cmd" --base earth.png 2> err)
[ "$?" = 1 ]      || ng "$LINENO"
[ "${out}" = "" ] || ng "$LINENO"
[ "$(cat err)" = "globeedit: aspect ratio mismatch: -" ] || ng "$LINENO"

### ASPECT RATIO MISMATCH (FILE) ###
out=$("$cmd" --base earth.png --middle square.png 2> err)
[ "$?" = 1 ]      || ng "$LINENO"
[ "${out}" = "" ] || ng "$LINENO"
[ "$(cat err)" = "globeedit: aspect ratio mismatch: square.png" ] || ng "$LINENO"

### MISMATCH WITH --in ###
mkdir in
cp earth.png square.png in/
"$cmd" --in in --out out --base earth.png --middle plates.png --name edited > result.png 2> err
[ "$?" = 1 ]      || ng "$LINENO"
[ "${out}" = "" ] || ng "$LINENO"
[ "$(cat err)" = "globeedit: aspect ratio mismatch: square.png" ] || ng "$LINENO"

### MISSING BASE IMAGE ###
out=$("$cmd" --base nofile.png < empty 2> err)
[ "$?" = 1 ]      || ng "$LINENO"
[ "${out}" = "" ] || ng "$LINENO"
[ "$(cat err)" = "globeedit: cannot read: nofile.png" ] || ng "$LINENO"

### NOT A PNG IMAGE ###
out=$(cat text.png | "$cmd" --base earth.png 2> err)
[ "$?" = 1 ]      || ng "$LINENO"
[ "${out}" = "" ] || ng "$LINENO"
[ "$(cat err)" = "globeedit: not a PNG image: -" ] || ng "$LINENO"

### BAD OPTIONS ###
out=$("$cmd" --base earth.png --out nodir < empty 2> err)
[ "$?" = 1 ]      || ng "$LINENO"
[ "${out}" = "" ] || ng "$LINENO"
[ "$(cat err)" = "globeedit: not a directory: nodir" ] || ng "$LINENO"

out=$("$cmd" --base earth.png --name a/b < empty 2> err)
[ "$?" = 1 ]      || ng "$LINENO"
[ "${out}" = "" ] || ng "$LINENO"
[ "$(cat err)" = "globeedit: invalid name: a/b" ] || ng "$LINENO"

out=$("$cmd" --unknown < empty 2> err)
[ "$?" = 2 ]      || ng "$LINENO"
[ "${out}" = "" ] || ng "$LINENO"

out=$("$cmd" --base < empty 2> err)    # 値がない
[ "$?" = 2 ]      || ng "$LINENO"
[ "${out}" = "" ] || ng "$LINENO"

### NORMAL INPUT ###
# フォルダとファイルを指定して起動する
mkdir out
cp plates.png in/
"$cmd" --in in --out out --base earth.png --middle plates.png --name edited 2> err
[ "$?" = 0 ] || ng "$LINENO"
files=$(ls seen)
[ "$(echo $files)" = "map_initial.PNG map_middle.PNG" ] || ng "$LINENO"
cmp seen/map_initial.PNG earth.png  || ng "$LINENO"
cmp seen/map_middle.PNG plates.png  || ng "$LINENO"
cmp result.png out/edited.png      || ng "$LINENO"
cmp out/edited.png earth.png        || ng "$LINENO"
cmp result.png out/edited.png       || ng "$LINENO"
[ "$(ls out/edited_layer.png)" = "out/edited_layer.png" ] || ng "$LINENO"

# 2回目は、保存した編集レイヤーを渡して続きから編集できる
"$cmd" --in in --out out --base earth.png --name edited < empty > result.png 2> err
[ "$?" = 0 ] || ng "$LINENO"
files=$(ls seen)
[ "$(echo $files)" = "map_initial.PNG saved_layer.png" ] || ng "$LINENO"

# 中間レイヤーを標準入力から渡す
rm -r out
mkdir out
cat plates.png | "$cmd" --out out --base "$work/in/earth.png" --name edited > result.png 2> err
[ "$?" = 0 ] || ng "$LINENO"
cmp seen/map_middle.PNG plates.png || ng "$LINENO"
cmp result.png out/edited.png      || ng "$LINENO"

# 省略時は、GlobeEditor同梱の背景画像を使用
"$cmd" < empty 2> err
"$cmd" < empty > result.png 2> err
[ "$?" = 0 ] || ng "$LINENO"
cmp seen/map_initial.PNG app/lib/GlobeEditor/map_initial.PNG || ng "$LINENO"
cmp map_edited.png app/lib/GlobeEditor/map_initial.PNG || ng "$LINENO"
cmp result.png map_edited.png || ng "$LINENO"

### EDITOR FAILURES ###
echo '#!/bin/bash' > $editor    # 書き出さずに閉じた場合
echo 'exit 0' >> $editor
out=$("$cmd" --base earth.png < empty 2> err)
[ "$?" = 1 ]      || ng "$LINENO"
[ "${out}" = "" ] || ng "$LINENO"
[ "$(cat err)" = "globeedit: nothing exported" ] || ng "$LINENO"

echo '#!/bin/bash' > $editor    # 異常終了した場合
echo 'exit 3' >> $editor
out=$("$cmd" --base earth.png < empty 2> err)
[ "$?" = 1 ]      || ng "$LINENO"
[ "${out}" = "" ] || ng "$LINENO"
[ "$(cat err)" = "globeedit: GlobeEditor failed (exit 3)" ] || ng "$LINENO"

rm $editor                      # GlobeEditorがない場合い
out=$("$cmd" --base earth.png < empty 2> err)
[ "$?" = 1 ]      || ng "$LINENO"
[ "${out}" = "" ] || ng "$LINENO"
[ "$(cat err)" = "globeedit: cannot run GlobeEditor: $editor" ] || ng "$LINENO"

[ "${res}" = 0 ] && echo OK
exit $res