import SwiftUI

extension View {
    /// 画面共通: 背景色・丸ゴのタイトル・タイトルなしの戻るボタン
    func screen(_ title: String, background: Color) -> some View {
        frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(background)
            .toolbarRole(.editor)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(title)
                        .font(.screenTitle)
                        .foregroundStyle(Color.ink)
                }
            }
    }
}
