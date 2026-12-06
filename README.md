# EMERALD SKY

縦スクロールの弾幕シューティングゲーム。
[Dorothy](https://github.com/tombee-studio/dorothy) の Glinda Framework（SDL2）と、スクリプト言語 Munchkin（`.mck`）で作る。
ゲームのルール（自機・敵の動き、弾幕のパターン、ウェーブの進行、スコア・残機・ボム）は Munchkin スクリプト `scripts/*.mck` に書き、Dorothy 側は描画・入力と、スクリプトから呼ぶホスト関数、敵の弾の移動と当たり判定を受け持つ。

| タイトル | ザコのウェーブ | ボス（段階 1） | ボス（段階 2） |
| --- | --- | --- | --- |
| ![](docs/title.png) | ![](docs/wave.png) | ![](docs/boss1.png) | ![](docs/boss2.png) |

## 必要なもの

- dorothy リポジトリ（既定は `~/Documents/CppProjects/dorothy`）
  - コンパイラはリポジトリの `dist/dorothy` を使う（`/usr/local/bin/dorothy` は古く `pointer` 型に未対応）
  - Glinda と Munchkin はシンボリックリンク `lib/glinda.dorothy` / `lib/munchkin.dorothy` で参照する（make が作る）
- clang、SDL2、pkg-config（`brew install sdl2 pkg-config`）

## ビルドと実行

```sh
make run
```

dorothy リポジトリが別の場所にある場合:

```sh
make run DOROTHY_DIR=/path/to/dorothy
```

スクリプトを相対パスで読むので、プロジェクトのフォルダから起動する。`scripts/` の `.mck` を書き換えただけならビルドし直さなくてよい（起動時に読む）。

## 遊び方

| キー | 動作 |
| --- | --- |
| ← → ↑ ↓ / WASD | 移動 |
| Z / Space | ショット（押しっぱなしで連射） |
| Shift | 低速移動。当たり判定の点が出て、ショットが前に集中する |
| X | ボム（画面の弾を消し、敵にダメージ、少しの間無敵。やられるたびに 3 発に戻る） |
| Enter / Z | スタート・やり直し |
| ESC | 終了 |

- 当たり判定は自機の中心の小さな点だけ。弾をかすると **GRAZE**（1 発 20 点）
- 残機 3。5 ウェーブごとにボスが出て、倒すと残機が 1 増える（最大 5）
- ウェーブ 1〜4 はザコ（ドローン）の編隊と砲台。ウェーブが進むほど弾が増え、ウェーブ 4 からはザコを倒すと撃ち返し弾が出る
  - ドローン: うねりながら降りてきて、途中で 1 度だけ自機狙いの扇を撃つ
  - 砲台: 止まって 3 種類のどれかの弾幕を張る（狙いの扇の連射 / 2 本の渦巻き / 左右に曲がる花の輪）
- ボスは体力で 3 段階に変わる（変わるときに画面の弾が消える）
  1. 回る 2 本の渦巻き + 自機狙いの 7 方向
  2. 左右に曲がる緑の輪を交互に + 大きい赤玉の 3 方向
  3. 揺れながら回る 3 本の渦巻き + 加速する輪

| 得点 | |
| --- | --- |
| ドローン | 100 |
| 砲台 | 1000 |
| ボス | 弾 1 発ごとに 10、倒して 20000 |
| ボム・ボスの段階の切り替えで消えた弾 | 1 発 10 |
| グレイズ | 1 発 20 |

ハイスコアはやり直しても残る（アプリを閉じると消える）。

## 構成

```
scripts/game.mck        ゲームの進行（Munchkin の scenario game: ウェーブ・スコア・残機・やられたとき・爆発）。ホスト関数の一覧もここ
scripts/player.mck      entity player（自機）/ prefab shot（自機の弾）
scripts/enemies.mck     prefab drone / gunner（ザコ）
scripts/boss.mck        prefab boss
scripts/effects.mck     prefab spark / ember（爆発の破片）
src/main.dorothy        アプリ・Munchkin ランタイム・Scene の組み立て
src/scripts.dorothy     scripts/ の .mck をつないで 1 つのプログラムとして読む
src/app.dorothy         ShooterApp（GlindaApp を継承してメインループを差し替え、スプライト・弾・HUD を重ねて描く）
src/funcs.dorothy       スクリプトから呼ぶホスト関数（key / rand / sin / cos / sqrt / hit_tag / clear_tag / god と弾幕の関数）
src/bullets.dorothy     BulletPool: 敵の弾をまとめて動かし、描き、当たり判定とグレイズを調べる
src/sprites.dorothy     ドット絵のスプライト（起動時にテクスチャに焼く）と、インスタンスをスプライトで描く SpriteLayer
src/sprite_data.dorothy スプライトのデータ（tools/gen_sprites.py が生成）
src/hud.dorothy         スコア・残機・ボム・グレイズ・ウェーブの表示、ボスの体力、タイトル / ゲームオーバー
src/stars.dorothy       流れる星空
src/keys.dorothy        キーボード → KeyState（と、動作確認用の自動操縦）
src/janitor.dorothy     消えたインスタンスの片付け、やり直し、動作確認用の状態表示
src/mathutil.dorothy    sqrt / sin / cos / atan2
src/font.dorothy        矩形で描く 5x9 ビットマップフォント（glinda-hack から）
src/font_data.dorothy   フォントデータ（tools/gen_font.py が生成）
src/consts.dorothy      画面サイズ・色・キーの番号などの定数
tools/gen_sprites.py    スプライトの絵（ここで編集して make sprites）
tools/gen_font.py       フォントの生成
tools/check_assoc.py    右結合に引っかかる式の検出（make check）
tools/bmp2png.py        スクリーンショットの変換
lib/                    Glinda / Munchkin へのリンク（make が作る）
build/                  生成物（つないだスクリプト build/scripts.mck も）
```

## スクリプト（Munchkin）とホストのやりとり

- **スクリプトはファイルに分けてある。** Munchkin には別のファイルを読む `import` が無く、`rt.load` を 2 回呼ぶと後のファイルで置き換わるので、ホストが `src/consts.dorothy` の `script_files` の順にファイルをつなぎ、1 つのプログラムとして読む（`src/scripts.dorothy`）。つないだ後は 1 つなので、ファイルをまたいで `game.*` を読んだり、別のファイルの prefab を `@spawn` したりできる
  - ファイルを増やしたら `script_files` に足してビルドし直す
  - つないだものは `build/scripts.mck` に書き出す。Munchkin の警告（`[munchkin] warning: build/scripts.mck:623: ...`）の行番号はこのファイルでの行番号。各ファイルの先頭に `// ==== scripts/xxx.mck ====` の行が入っているので、どのファイルか分かる
- 自機・ザコ・砲台・ボス・自機の弾・爆発の破片は Munchkin の `entity` / `prefab`。`on update(dt)` で動き、`hit_tag(this, "shot")` で自機の弾との当たりを調べる
- **敵の弾だけは Munchkin のインスタンスにしない。** 弾幕では数百発が同時に飛ぶので、1 発ずつスクリプトを実行すると間に合わない。スクリプトは `shoot` / `nway` / `ring` で撃つだけで、移動・描画・当たり判定は `src/bullets.dorothy` がまとめて行う（弾 300 発でも 1 フレーム 3 ms 程度）

  | 関数 | |
  | --- | --- |
  | `shoot(x, y, angle, speed, kind [, turn, accel])` | 1 発 |
  | `nway(x, y, n, center, spread, speed, kind [, turn, accel])` | `center` を中心に `spread` ラジアンの扇に n 発 |
  | `ring(x, y, n, base, speed, kind [, turn, accel])` | `base` から全方位に n 発 |
  | `aim(x, y)` | (x, y) から自機への角度 |
  | `bullet_hit(inst)` / `graze(inst)` | 当たった弾があれば消して 1 / 初めてかすった弾の数 |
  | `clear_bullets()` / `bullet_count()` | すべて消して消した数を返す / 飛んでいる数 |

  角度はラジアンで右 = 0、下 = π/2。速さはドット / 秒。`turn` は 1 秒に曲がる角度（カーブする弾）、`accel` は 1 秒あたりの速さの倍率。`kind` は 0 ピンク / 1 青 / 2 黄色の粒 / 3 大きい赤玉 / 4 緑
- 見た目: `entity` / `prefab` と同じ名前のスプライトがあれば、`RectRenderer`（当たり判定の大きさ。色の不透明度は 0）の中心にその絵を描く。インスタンス変数 `hidden` / `blink` / `flash` / `core` で隠す・点滅・白く光る・当たり判定の点を出す
- HUD はスクリプトの `game.*`（`score` / `hiscore` / `lives` / `bombs` / `graze` / `wave` / `state` / `boss_hp` / `boss_max` / `bomb_flash`）を毎フレーム読む
- スクリプトが `game.restart = 1` にすると、ホストがプログラムを最初から実行し直す（ハイスコアを引き継ぎ、タイトルは飛ばす）
- Munchkin は `@destroy` したインスタンスを一覧と Scene に残し続けるので、`src/janitor.dorothy` が毎フレーム外している（これが無いと弾を撃つほど遅くなる）

## 開発用

- `make auto` — 無敵の自動操縦で 3600 フレーム遊び、600 フレームごとに状態（ウェーブ・スコア・インスタンス数・弾の数・1 フレームの処理時間）を表示して終了（`make auto FRAMES=6000`）
- `make shot FRAME=4300` — 無敵の自動操縦で遊び、そのフレームの画面を `build/screenshot.bmp` に保存して終了
- 環境変数: `SG_AUTO=1`（自動操縦）/ `SG_AUTO=2`（動かずに撃つだけ）/ `SG_GOD=1`（無敵）/ `SG_FRAMES=<n>` / `SG_SCREENSHOT=<frame>` / `SG_SHOT_PATH=<file>` / `SG_LIVES=<n>`（最初の残機）/ `SG_SHOT_ON_OVER=1`（ゲームオーバーの 1 秒後の画面を保存して終了）
- `python3 tools/bmp2png.py build/screenshot.bmp out.png` — スクリーンショットを PNG に
- `make sprites` — `tools/gen_sprites.py` の絵からスプライトのデータを作り直す
- `make check` — 下の「右結合」に引っかかる式がないか調べる（何も出なければ OK）

## Munchkin で気をつけること

- 引数の無いハンドラ（`on start` / `on bomb` など）では、最初の `var` がインスタンスの変数になる。そういうハンドラの中では `var` を宣言せず、`game.*` やインスタンスの変数を使う
- `when (...)` は毎フレーム条件を評価してメモリを確保するので使わない
- `@destroy this` の後も、そのハンドラの残りは実行される（最後に書く）
- 生まれる弾や破片に値を渡すときは、`@spawn` の前に `game.*` に入れておき、prefab の `var` の初期値で読む（`@spawn` で渡せるのは位置だけ）

## Dorothy で気をつけること（glinda-hack と同じ）

- 二項演算子が右から結合される（`10 - 3 - 2` = 9）。同じ優先順位の演算子を並べるときは括弧を付ける（`make check`）
- ループの中で変数を宣言しない（回るたびにスタックに確保され、関数を抜けるまで返らない。dorothy#118）
- `math.h` の `sqrt` / `sin` などは戻り値の小数部が落ちる。クラスの外の関数で `double` を返しても落ちる（dorothy#115）。小数を返す計算はメソッドにする（`MathUtil`）
- 文字列は解放されないので、毎フレーム新しい文字列を作らない（数字は `drawNumber` で直接描く）
