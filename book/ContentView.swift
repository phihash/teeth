import SwiftData
import SwiftUI

struct ContentView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Book.createdAt, order: .reverse) private var books: [Book]
    @State private var adding = false
    @State private var title = ""
    @State private var deleting: Book?

    var body: some View {
        NavigationStack {
            List {
                NavigationLink { ExpressionsView() } label: {
                    Label("あつめた表現", systemImage: "text.quote")
                        .font(.section)
                        .foregroundStyle(Color.ink)
                }
                .listRowBackground(Color.glass)

                Section {
                    ForEach(books) { book in
                        NavigationLink { BookView(book: book) } label: { BookRow(book: book) }
                            .swipeActions {
                                Button("消す", role: .destructive) { deleting = book }
                            }
                    }
                    .listRowBackground(Color.glass)
                }
            }
            .scrollContentBackground(.hidden)
            .overlay {
                if books.isEmpty {
                    Text("右上の ＋ から\n読んでいる本を足そう")
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Color.slateMuted)
                }
            }
            .screen("本だな", background: .sky)
            .toolbar {
                Button("本を足す", systemImage: "plus") { adding = true }
            }
            .alert("本を足す", isPresented: $adding) {
                TextField("題名", text: $title)
                Button("足す") {
                    let name = title.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !name.isEmpty { context.insert(Book(title: name)) }
                    title = ""
                }
                Button("やめる", role: .cancel) { title = "" }
            }
            // 本を消すと記録もまとめて消えるので、確かめてから消す
            .confirmationDialog("「\(deleting?.title ?? "")」と、その記録をぜんぶ消す？", isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }), titleVisibility: .visible) {
                Button("消す", role: .destructive) {
                    if let deleting { context.delete(deleting) }
                }
            }
        }
        .tint(.slate)
    }
}

private struct BookRow: View {
    let book: Book

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(book.title)
                .font(.section)
                .foregroundStyle(Color.ink)
            Text("記録 \(book.notes.count)件" + (book.lastPage.map { " · p.\($0) まで" } ?? ""))
                .font(.note)
                .foregroundStyle(Color.slate)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Book.self, Note.self], inMemory: true)
}
