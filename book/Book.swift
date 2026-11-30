import Foundation
import SwiftData

@Model
final class Book {
    var title: String
    var createdAt: Date = Date.now
    @Relationship(deleteRule: .cascade, inverse: \Note.book) var notes: [Note] = []

    init(title: String) {
        self.title = title
    }

    /// どこまで読んだか。進み具合は別に入力させず、記録に書いたページのいちばん後ろを使う
    var lastPage: Int? { notes.compactMap(\.page).max() }
}

@Model
final class Note {
    // 保存されるのは rawValue。画面に出す名前を変えるときは label だけを変える
    enum Kind: String, Codable, CaseIterable {
        case expression, thought

        var label: String { self == .expression ? "表現" : "感想" }
    }

    var kind: Kind
    var text: String
    /// 表現の読み・意味・気になった理由
    var memo: String = ""
    var page: Int?
    var date: Date = Date.now
    var book: Book?

    init(kind: Kind, text: String, memo: String, page: Int?, book: Book) {
        self.kind = kind
        self.text = text
        self.memo = memo
        self.page = page
        self.book = book
    }
}
