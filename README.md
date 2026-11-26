# globeedit

![test](https://github.com/harkingjoe/globeedit/actions/workflows/test.yml/badge.svg)

地図画像を3Dの地球儀に貼って編集し、合成結果をPNG画像で書き出すコマンドです。編集には[GlobeEditor](https://github.com/harkingjoe/GlobeEditor)を利用します。

GlobeEditorは決まった名前のファイルしか読み書きできませんが、この`globeedit`を使うと、画像のあるフォルダやファイル名、保存名を指定できるようになります。また、パイプで画像を受け渡しすることも可能です。

## 動作環境

- Ubuntu 24.04 LTS
- Python 3.10〜3.14
- 画像は正距円筒図法のPNG画像（縦横比2:1）を想定。

## インストール

必要なパッケージをインストールします。

```bash
$ sudo apt install git python3 g++ make freeglut3-dev libglu1-mesa-dev
```

ホームディレクトリにサブモジュールごとリポジトリを取得し、GlobeEditorをビルドします。

```bash
$ cd ~
$ git clone --recurse-submodules https://github.com/harkingjoe/globeedit.git
$ cd globeedit
$ make -C lib/GlobeEditor
```

どのフォルダからでも実行できるように、`PATH`に追加します。

```bash
$ echo 'PATH=$PATH:~/globeedit' >> ~/.bashrc
$ source ~/.bashrc
```

## 使い方

```bash
$ globeedit [--in フォルダ] [--out フォルダ] [--base 背景画像] [--middle 中間レイヤー画像] [--name 保存名]
```

| オプション | 意味 | 省略したとき |
|---|---|---|
| `--in` | `--base`と`--middle`を相対パスで書いたときに探すフォルダ | カレントディレクトリ |
| `--out` | 書き出し先のフォルダ | カレントディレクトリ |
| `--base` | 背景画像 | GlobeEditorに同梱の`map_initial.PNG`（4000×2000） |
| `--middle` | 中間レイヤー画像 | 標準入力から読む（標準入力がなければ利用しない） |
| `--name` | 保存名 | `map_edited` |

GlobeEditorのウィンドウで編集してExportボタンを押し、ウィンドウを閉じると、次のファイルが`--out`のフォルダに保存されます。

- `保存名.png`: 書き出した合成画像
- `保存名_layer.png`: Ctrl+Sで保存した編集レイヤー（次に同じ保存名で起動すると、続きから編集できます）

標準出力をファイルやパイプにつないだときは、書き出した画像を標準出力にも出します。GlobeEditorのメッセージは標準エラー出力に出ます。

### 例

フォルダとファイルを指定して起動します。

```bash
$ globeedit --in ~/maps/in --out ~/maps/out --base earth.png --middle plates.png --name edited
```

中間レイヤーの画像を標準入力から渡し、書き出した画像を標準出力へ出します。

```bash
$ cat plates.png | globeedit --out ~/maps/out --base ~/maps/in/earth.png --name edited > result.png
```

背景画像と縦横比が合わない画像を渡すと、ウィンドウを開かずに、標準エラー出力にエラーを出して異常終了します。標準出力には何も出しません。標準入力から渡した画像は`-`と表示します。

```bash
$ globeedit --base earth.png --middle square.png > result.png
globeedit: aspect ratio mismatch: square.png
$ echo $?
1
$ cat square.png | globeedit --base earth.png > result.png
globeedit: aspect ratio mismatch: -
```

### GlobeEditorの主な操作

| 操作 | 動作 |
|---|---|
| 左ドラッグ | ブラシで描く |
| 右ドラッグ | 消しゴム |
| 中ドラッグ | 地球儀を回す |
| ホイール | 拡大・縮小 |
| `l` / `Shift`+`l` | 中間レイヤーを表示する / 消す |
| Ctrl+Z / Ctrl+Y | 取り消し / やり直し |
| Ctrl+S | 編集レイヤーを保存 |
| 右下のExportボタン | 合成画像を書き出す |
| `Shift`+`Esc` | 終了 |

### 終了ステータス

| 値 | 意味 |
|---|---|
| 0 | 画像を書き出した |
| 1 | 画像の読み込みや縦横比のエラー、または書き出さずに終了した |
| 2 | オプションの誤り |

## テスト

リポジトリのトップで`test.bash`を実行してテストします。GUIは操作できないので、`/tmp/globeedit_test`に`globeedit`をコピーし、GlobeEditorを偽物（`testdata/fake_editor`）に差し替えて動かします。GlobeEditorのビルドは不要です。

```bash
$ ./test.bash
OK
```

## ライセンス

- このソフトウェアパッケージは、3条項BSDライセンスの下、再頒布および使用が許可されます。
- このパッケージは、[GlobeEditor](https://github.com/harkingjoe/GlobeEditor)（MITライセンス、© 2026 harkingjoe）を利用しています。
- GlobeEditorは、[stb](https://github.com/nothings/stb)の`stb_image.h`と`stb_image_write.h`（© 2017 Sean Barrett）を利用しています。
- © 2026 harkingjoe
