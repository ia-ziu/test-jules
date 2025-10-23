
import SwiftUI

struct NoteEntryView: View {
    var onSave: (String) -> Void
    @State private var note: String = ""
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Registrar nota").font(.title2).bold()
            Text("Cuéntame en pocas palabras qué hiciste o cómo te fue.")
                .foregroundStyle(.secondary)

            TextEditor(text: $note)
                .font(.body)
                .frame(minHeight: 120)
                .padding(8)
                .background(RoundedRectangle(cornerRadius: 12).fill(.quaternary.opacity(0.4)))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(.secondary.opacity(0.2)))

            HStack {
                Spacer()
                Button("Guardar") {
                    onSave(note)
                }
                .keyboardShortcut(.return, modifiers: [.command])
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(16)
        .onAppear { focused = true }
        .frame(minWidth: 380, minHeight: 240)
    }
}
