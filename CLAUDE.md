# book — 読書で気になった表現を集めるアプリ(SwiftUI)

歯みがきアプリ teeth として作り始め、読書アプリに作り変えた。リポジトリのフォルダと GitHub の名前は teeth のまま。歯みがきアプリの最後の姿は、タグ teeth-final にある。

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
| `book/` | 画面とモデル(SwiftData の `Book` と `Note`)。同期フォルダなので、ファイルを足しても pbxproj の編集は要らない |
| `book/DesignSystem/` | 色・文字・角丸・画面の共通の見た目。値はここにだけ書く |
| `.claude/skills/design-system/` | 見た目の決まり(どの場面でどの名前を使うか) |
| `.claude/settings.json`、`scripts/` | Claude のフック(コミット後にスキルで見直させる) |
| `.githooks/` | コミット前の秘密情報の検査(Betterleaks)と、push 前の検査(CLAUDE.md とスキルのパス → 使われていない値 → ビルド。ビルドの最初の段階で SwiftLint も走る) |

## レイヤー構造

層は分けていない。画面(View)が SwiftData(`@Query`、`modelContext`)を直接読み書きし、見た目は `book/DesignSystem/` の名前を使う。画面の外に出すのは、複数の画面で使う見た目(`book/DesignSystem/`)とデータのモデル(`Book`、`Note`)だけ。ロジックが複数の画面で要るようになるまでは、ViewModel などの層を作らない。

## 注意点

- 主役は「表現」を集めること。感想と、どこまで読んだかは脇役なので、そのための画面や入力を増やさない。
- どこまで読んだかは入力させない。記録に書いたページのいちばん後ろ(`Book` の `lastPage`)を使う。
- 記録の種類(`Note.Kind`)は rawValue で保存される。case の名前を変えると保存済みの記録が読めなくなる。画面に出す名前は `label` で変える。
- `Book` や `Note` に項目を足すときは既定値を付ける。付けないと、既存の記録を読み込めなくなるおそれがある。
- 本を消すと、その本の記録もまとめて消える(cascade)。だから本を消す前には確認を出している。
- 書体はヒラギノ丸ゴの W4 だけで、日本語には太字も斜体も効かない。

## 作業

- UIを作る・変えるときは、先に `.claude/skills/design-system/SKILL.md` を読む。
- ビルド: `xcodebuild -project book.xcodeproj -scheme book -destination 'generic/platform=iOS Simulator' build`
- SwiftLint と Betterleaks は `brew install swiftlint betterleaks` で入れる。clone し直したら `git config core.hooksPath .githooks` を1回実行する。
