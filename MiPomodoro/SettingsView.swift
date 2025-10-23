
import SwiftUI
import AppKit

struct SettingsView: View {
    @ObservedObject var timerModel: TimerModel
    @AppStorage("appearancePreference") private var appearancePreference: AppearancePreference = .system
    @EnvironmentObject var themeManager: ThemeManager

    var onBack: () -> Void

    let workDurations = [20, 25, 30, 35, 40]
    let shortBreaks = [3, 5, 7, 10]
    let longBreaks = [10, 15, 20, 25]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Button(action: onBack) { Label("Volver", systemImage: "chevron.left") }
                    .buttonStyle(.bordered)

                Spacer()
                Text("Ajustes").font(.title2).bold()
                Spacer()
            }

            Form {
                Section("Duraciones") {
                    Picker("Trabajo (min)", selection: $timerModel.workDurationInMinutes) {
                        ForEach(workDurations, id: \.self) { m in
                            Text("\(m)").tag(Double(m))
                        }
                    }
                    Picker("Descanso corto (min)", selection: $timerModel.shortBreakDurationInMinutes) {
                        ForEach(shortBreaks, id: \.self) { m in
                            Text("\(m)").tag(Double(m))
                        }
                    }
                    Picker("Descanso largo (min)", selection: $timerModel.longBreakDurationInMinutes) {
                        ForEach(longBreaks, id: \.self) { m in
                            Text("\(m)").tag(Double(m))
                        }
                    }
                }

                Section("Comportamiento") {
                    Toggle("Auto-iniciar siguiente sesión", isOn: $timerModel.autoStartNextSession)
                    Toggle("Pedir nota al terminar trabajo", isOn: $timerModel.requireNoteAfterWork)
                    Toggle("Pedir nota al terminar descanso largo", isOn: $timerModel.requireNoteAfterLongBreak)
                }

                Section("Apariencia") {
                    Picker("Apariencia", selection: $appearancePreference) {
                        ForEach(AppearancePreference.allCases) { pref in
                            Text(pref.localizedName).tag(pref)
                        }
                    }
                }

                Section("Tema") {
                    HStack {
                        Text(themeManager.currentTheme.name)
                        Spacer()
                        Button("Cambiar…") { /* navega desde ContentView */ }
                            .disabled(true)
                            .help("Cambia el tema desde la pestaña Tema")
                    }
                }

                Section("Historial") {
                    Button {
                        exportCSV(logs: timerModel.sessionLogs)
                    } label {
                        Label("Exportar CSV…", systemImage: "square.and.arrow.up")
                    }
                }

                Section("Aplicación") {
                    Button(role: .destructive) {
                        NSApp.terminate(nil)
                    } label: {
                        Label("Salir de la app", systemImage: "power")
                    }
                }
            }
            .formStyle(.grouped)
        }
        .padding(8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    // Exportación simple a CSV mediante NSSavePanel
    private func exportCSV(logs: [SessionLog]) {
        let formatter = ISO8601DateFormatter()
        let header = "id,fecha,duracion_min,nota\n"
        let rows = logs.map { log in
            let d = formatter.string(from: log.date)
            let note = log.note.replacingOccurrences(of: "\n", with: " ").replacingOccurrences(of: ",", with: " ")
            return "\(log.id.uuidString),\(d),\(log.durationInMinutes),\(note)"
        }.joined(separator: "\n")

        let csv = header + rows
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.commaSeparatedText]
        panel.nameFieldStringValue = "historial_pomodoro.csv"
        if panel.runModal() == .OK, let url = panel.url {
            do { try csv.data(using: .utf8)?.write(to: url) } catch { print("Error guardando CSV: \(error)") }
        }
    }
}
