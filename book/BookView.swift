import SwiftData
import SwiftUI

struct BookView: View {
    let book: Book
    @Environment(\.modelContext) private var context
    @State private var adding = false
    @State private var editing: Note?
    private var notes: [Note] { book.notes.sorted { $0.date > $1.date } }

    var body: some View {
        List {
            ForEach(notes) { note in
                Button { editing = note } label: { NoteRow(note: note) }
            }
            .onDelete { offsets in
                let shown = notes
                offsets.forEach { context.delete(shown[$0]) }
            }
            .listRowBackground(Color.glass)
        }
        .scrollContentBackground(.hidden)
        .overlay {
            if notes.isEmpty {
                Text("気になった表現を見つけたら\n右上の ＋ からのこそう")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color.slateMuted)
            }
        }
        .screen(book.title, background: .sky)
        .toolbar {
            Button("記録を足す", systemImage: "plus") { adding = true }
        }
        .sheet(isPresented: $adding) { NoteSheet(book: book) }
        .sheet(item: $editing) { NoteSheet(book: book, note: $0) }
    }
}

/// 記録1件。本の画面と「あつめた表現」の両方で使う
struct NoteRow: View {
    let note: Note
    var showsBook = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(note.kind.label)
                    .font(.badge)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.sky, in: .rect(cornerRadius: Radius.xs))
                Spacer()
                if let page = note.page {
                    Text("p.\(page)").font(.note)
                }
            }
            Text(note.text)
                .font(.section)
                .foregroundStyle(Color.ink)
            if !note.memo.isEmpty {
                Text(note.memo)
            }
            if showsBook, let title = note.book?.title {
                Text(title)
                    .font(.note)
                    .foregroundStyle(Color.slateMuted)
            }
        }
        .foregroundStyle(Color.slate)
        .padding(.vertical, 4)
    }
}

struct ExpressionsView: View {
    @Query(sort: \Note.date, order: .reverse) private var notes: [Note]
    // ponytail: 全件を読んでから絞る。数千件で遅くなったら kind を文字列で持って #Predicate で絞る
    private var expressions: [Note] { notes.filter { $0.kind == .expression } }

    var body: some View {
        List(expressions) { NoteRow(note: $0, showsBook: true).listRowBackground(Color.glass) }
            .scrollContentBackground(.hidden)
            .overlay {
                if expressions.isEmpty {
                    Text("本を読んでのこした表現が\nここにたまっていくよ")
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Color.slateMuted)
                }
            }
            .screen("あつめた表現", background: .sky)
    }
}

#Preview {
    NavigationStack { ExpressionsView() }
        .modelContainer(for: [Book.self, Note.self], inMemory: true)
}
