
import SwiftUI

struct HistoryView: View {
    @ObservedObject var timerModel: TimerModel
    var onBack: () -> Void

    @State private var query: String = ""

    private var filtered: [SessionLog] {
        if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return timerModel.sessionLogs }
        return timerModel.sessionLogs.filter { $0.note.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Button(action: onBack) { Label("Volver", systemImage: "chevron.left") }
                    .buttonStyle(.bordered)

                Spacer()
                Text("Historial").font(.title2).bold()
                Spacer()
            }

            HStack {
                Image(systemName: "magnifyingglass")
                TextField("Buscar notas…", text: $query)
            }
            .padding(8)
            .background(RoundedRectangle(cornerRadius: 10).fill(.quaternary.opacity(0.5)))

            List {
                ForEach(filtered) { log in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(log.date, style: .date)
                            Text(log.date, style: .time).foregroundStyle(.secondary)
                            Spacer()
                            Text("\(log.durationInMinutes) min").foregroundStyle(.secondary)
                        }.font(.subheadline)
                        Text(log.note)
                    }
                    .listRowBackground(Color.clear)
                }
                .onDelete(perform: timerModel.deleteLogs)
            }
            .listStyle(.plain)
        }
        .padding(8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}
