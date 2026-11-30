import SwiftUI

// 文字はすべてヒラギノ丸ゴ。.rounded にしないのは、丸くなるのが英数字だけで日本語は角ゴのままになるため。
// iOS に入っている丸ゴは W4 の1種類だけなので、太さと斜体は指定しない(指定しても日本語には効かない)。
// relativeTo を付けて、端末の文字サイズ設定に合わせて大きさが変わるようにする
extension Font {
    private static func maru(_ size: CGFloat, relativeTo style: TextStyle) -> Font {
        custom("HiraMaruProN-W4", size: size, relativeTo: style)
    }

    /// 画面のタイトル
    static let screenTitle = maru(26, relativeTo: .title)
    /// 大きめの見出し・ボタンの文字
    static let heading = maru(22, relativeTo: .title2)
    /// 一覧の行の主役の文字(本の題名、記録の本文)
    static let section = maru(20, relativeTo: .title3)
    static let bodyText = maru(17, relativeTo: .body)
    /// 記録の種類のバッジ
    static let badge = maru(15, relativeTo: .subheadline)
    /// ページや件数などの添え書き
    static let note = maru(13, relativeTo: .footnote)
}
