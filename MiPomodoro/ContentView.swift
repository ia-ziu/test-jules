
import SwiftUI

enum ActiveView {
    case timer, settings, history, themeSelection
}

struct ContentView: View {
    @ObservedObject var timerModel: TimerModel
    @EnvironmentObject var themeManager: ThemeManager

    @State private var currentView: ActiveView = .timer

    private var progress: Double {
        let total: Double
        switch timerModel.currentState {
        case .working: total = timerModel.workDurationInMinutes * 60
        case .shortBreak: total = timerModel.shortBreakDurationInMinutes * 60
        case .longBreak: total = timerModel.longBreakDurationInMinutes * 60
        case .idle: total = 1
        }
        if total <= 0 { return 0 }
        return 1 - (Double(timerModel.secondsRemaining) / total)
    }

    var body: some View {
        ZStack {
            // Fondo dinámico: gradiente suave + material
            LinearGradient(colors: [themeManager.currentTheme.gradientStart, themeManager.currentTheme.gradientEnd], startPoint: .topLeading, endPoint: .bottomTrailing)
                .overlay(.ultraThinMaterial)
                .ignoresSafeArea()

            Group {
                switch currentView {
                case .timer:
                    timerView

                case .settings:
                    SettingsView(timerModel: timerModel, onBack: { withAnimation { currentView = .timer } })
                        .transition(.move(edge: .trailing))

                case .history:
                    HistoryView(timerModel: timerModel, onBack: { withAnimation { currentView = .timer } })
                        .transition(.move(edge: .trailing))

                case .themeSelection:
                    ThemeSelectionView(onBack: { withAnimation { currentView = .settings } })
                        .transition(.move(edge: .trailing))
                }
            }
            .padding(24)
            .frame(width: 420, height: 560)
        }
        .sheet(isPresented: $timerModel.isShowingNoteEntry) {
            NoteEntryView { text in
                timerModel.addLog(note: text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Sin nota" : text)
            }
            .frame(width: 420, height: 300)
        }
    }

    // MARK: - Timer View
    private var timerView: some View {
        VStack(spacing: 20) {
            headerBar

            Text(timerModel.currentState.rawValue)
                .font(.headline)
                .textCase(.uppercase)
                .foregroundStyle(.secondary)

            ZStack {
                Circle()
                    .strokeBorder(.secondary.opacity(0.2), lineWidth: 26)

                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(AngularGradient(gradient: Gradient(colors: [themeManager.currentTheme.accent, themeManager.currentTheme.secondaryAccent]), center: .center),
                            style: StrokeStyle(lineWidth: 26, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .shadow(radius: 12)

                Text(timerModel.formatTime())
                    .font(.system(size: 48, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .padding(.top, 4)
            }
            .frame(width: 260, height: 260)

            controlBar

            HStack(spacing: 16) {
                Button { withAnimation { currentView = .settings } } label { Label("Ajustes", systemImage: "gearshape") }
                Button { withAnimation { currentView = .history } } label { Label("Historial", systemImage: "list.bullet.rectangle") }
                Button { withAnimation { currentView = .themeSelection } } label { Label("Tema", systemImage: "paintpalette") }
            }
            .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .animation(.spring(), value: timerModel.currentState)
        .animation(.easeInOut, value: progress)
    }

    private var headerBar: some View {
        HStack {
            Text("Mi Pomodoro")
                .font(.title3).bold()

            Spacer()

            Button {
                timerModel.reset()
            } label {
                Label("Reiniciar", systemImage: "arrow.counterclockwise")
            }
            .buttonStyle(.bordered)
        }
    }

    private var controlBar: some View {
        HStack(spacing: 12) {
            Button { timerModel.startWork() } label { Label("Trabajo", systemImage: "timer") }
            Button { timerModel.startShortBreak() } label { Label("Descanso", systemImage: "cup.and.saucer") }
            Button { timerModel.startLongBreak() } label { Label("Descanso largo", systemImage: "bed.double") }
            if timerModel.isRunning {
                Button { timerModel.pause() } label { Label("Pausar", systemImage: "pause.fill") }
            }
        }
        .buttonStyle(.borderedProminent)
        .tint(themeManager.currentTheme.accent)
    }
}
