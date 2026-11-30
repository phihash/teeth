import SwiftData
import SwiftUI

/// 記録を足す・直すシート。note を渡すと直す
struct NoteSheet: View {
    let book: Book
    var note: Note?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var kind = Note.Kind.expression
    @State private var text = ""
    @State private var memo = ""
    @State private var page = ""
    @FocusState private var focused: Bool
    private var trimmed: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        VStack(spacing: 16) {
            Picker("種類", selection: $kind) {
                ForEach(Note.Kind.allCases, id: \.self) { Text($0.label) }
            }
            .pickerStyle(.segmented)

            field(kind == .expression ? "気になった表現" : "感想", text: $text)
                .focused($focused)
            if kind == .expression {
                field("読み・意味・メモ", text: $memo)
            }
            field("ページ", text: $page)
                .keyboardType(.numberPad)

            Spacer()

            Button(action: save) {
                Text("のこす")
                    .font(.heading)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
                    .background(trimmed.isEmpty ? Color.slateMuted : .black, in: .capsule)
            }
            .disabled(trimmed.isEmpty)
        }
        .foregroundStyle(Color.ink)
        .padding(.horizontal, 28)
        .padding(.top, 32)
        .padding(.bottom, 12)
        .presentationBackground(Color.cream)
        .presentationCornerRadius(Radius.sheet)
        .onAppear {
            if let note {
                kind = note.kind
                text = note.text
                memo = note.memo
                page = note.page.map(String.init) ?? ""
            }
            focused = true
        }
    }

    private func field(_ prompt: String, text: Binding<String>) -> some View {
        TextField(prompt, text: text, axis: .vertical)
            .padding(14)
            .background(Color.sand, in: .rect(cornerRadius: Radius.m))
    }

    private func save() {
        if let note {
            note.kind = kind
            note.text = trimmed
            note.memo = memo
            note.page = Int(page)
        } else {
            context.insert(Note(kind: kind, text: trimmed, memo: memo, page: Int(page), book: book))
        }
        dismiss()
    }
}

#Preview {
    NoteSheet(book: Book(title: "半生の記"))
        .modelContainer(for: [Book.self, Note.self], inMemory: true)
}
