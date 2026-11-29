# teeth — 歯みがきアプリ(SwiftUI)

## ルールの置き場所

| 決まりの種類 | 置き場所 | どう効くか |
|---|---|---|
| 機械で判定できる(デザインの値の直書きなど) | `.swiftlint.yml` | ビルド中と push 前に止まる。文章には書かない |
| 機械で判定できるが、ファイルをまたいで調べる(使われていない値、CLAUDE.md とスキルに書いたパスの実在) | `scripts/audit-unused-tokens.sh`、`scripts/audit-claude-md.sh` | push 前に止まる |
| 判断が要る見た目の決まり | `.claude/skills/design-system/SKILL.md` | UIを触るときに読む。コミット後にフックが見直させる |
| 触る前に知っておくべきこと | このファイル | 毎回読まれる。長くしない |

新しい決まりは、上の行から順に当てはまるかを考えて置き場所を決める。

## 構成

| パス | 役割 |
|---|---|
| `teeth/` | 画面と記録のモデル(SwiftData の `BrushRecord`)。同期フォルダなので、ファイルを足しても pbxproj の編集は要らない |
| `teeth/DesignSystem/` | 色・文字・角丸・画面の共通の見た目。値はここにだけ書く |
| `.claude/skills/design-system/` | 見た目の決まり(どの場面でどの名前を使うか) |
| `design/` | Rive の編集用ファイル。ホーム・コース選択は `design/mint.rev` の Mint、歯みがき中は `design/toothbrush.rev` の Teeth を選び、同名の `.riv` を `teeth/` に書き出す。猫3匹(Shiro・Chatora・Kuro)の元の絵は `.rev` にだけ入っていて、Teeth には Chatora の写しを置いている(有料プランで書き出さないとスプラッシュ画面が入る) |
| `.claude/settings.json`、`scripts/` | Claude のフック(コミット後にスキルで見直させる) |
| `.githooks/` | コミット前の秘密情報の検査(Betterleaks)と、push 前の検査(CLAUDE.md とスキルのパス → 使われていない値 → ビルド。ビルドの最初の段階で SwiftLint も走る) |

## レイヤー構造

層は分けていない。画面(View)が SwiftData(`@Query`、`modelContext`)と `@AppStorage` を直接読み書きし、見た目は `teeth/DesignSystem/` の名前を使う。画面の外に出すのは、複数の画面で使う見た目(`teeth/DesignSystem/`)とデータのモデル(`BrushRecord`)だけ。ロジックが複数の画面で要るようになるまでは、ViewModel などの層を作らない。

## 注意点

- 歯みがきの記録は、最後まで磨いたときだけ保存される。途中で戻ると `.task` がキャンセルされ、保存の行まで来ない(`BrushingView`)。
- `@AppStorage` のキー(`careful`、`reminderOn`、`reminderTime`)は、名前を変えると保存済みの設定が読めなくなる。`careful` はコース選択と設定の両方の画面で使っているので、変えるなら両方を合わせる。
- `BrushRecord` に項目を足すときは既定値を付ける。付けないと、既存の記録を読み込めなくなるおそれがある。
- 歯みがき中は Rive(`teeth/toothbrush.riv` の Teeth)で、磨く面に合わせて模型を1つ表示する。外側は正面、内側とかみ合わせは対象のあごを上から見せる。`BrushingView` が数値 `step` に 0〜11 を渡す。左上・右上・右下・左下の各部位を、外側・内側・奥歯のかみ合わせの順に磨く。12 は磨き終わり。順番を変えるときは Rive 側も合わせる。
- 書体はヒラギノ丸ゴの W4 だけで、日本語には太字も斜体も効かない。
- 通知の許可を拒否されると、設定のスイッチが自動でオフに戻る。許可し直すのは iOS の設定アプリから。

## しないこと

歯みがき中の絵(Rive)で、作り直しになった描き方。

- 猫に歯みがきをさせない。猫は磨いているところを見つめて応援するだけ。
- 猫にチークを付けない。目を小さくしない。
- 猫の口を、歯や出っ歯に見える形(太い線の「ω」など)にしない。歯は描かない。
- 正面の歯を、歯ぐきなしで口の中に浮かせない。歯は歯ぐきから生やす。
- 歯ブラシを、磨いている歯から離れた場所で動かさない。
- 上から見た歯の絵は、頼まれずに形を変えない(今の形で決まっている)。

## 作業

- UIを作る・変えるときは、先に `.claude/skills/design-system/SKILL.md` を読む。
- ビルド: `xcodebuild -project teeth.xcodeproj -scheme teeth -destination 'generic/platform=iOS Simulator' build`
- SwiftLint と Betterleaks は `brew install swiftlint betterleaks` で入れる。clone し直したら `git config core.hooksPath .githooks` を1回実行する。
