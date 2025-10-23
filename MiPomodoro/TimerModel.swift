
import Foundation
import SwiftUI
import UserNotifications
import AppKit

struct SessionLog: Codable, Identifiable, Hashable {
    let id: UUID
    let date: Date
    let durationInMinutes: Int
    let note: String
}

enum PomodoroState: String, Codable {
    case working = "Trabajo"
    case shortBreak = "Descanso corto"
    case longBreak = "Descanso largo"
    case idle = "Listo"
}

final class TimerModel: ObservableObject {
    // MARK: - Publicado / Estado
    @Published var currentState: PomodoroState = .idle
    @Published var secondsRemaining: Int = 0
    @Published var isRunning: Bool = false
    @Published var sessionLogs: [SessionLog] = []
    @Published var isShowingNoteEntry: Bool = false   // Disparar hoja de nota cuando termine trabajo

    // Preferencias
    @AppStorage("workDurationInMinutes") var workDurationInMinutes: Double = 25
    @AppStorage("shortBreakDurationInMinutes") var shortBreakDurationInMinutes: Double = 5
    @AppStorage("longBreakDurationInMinutes") var longBreakDurationInMinutes: Double = 15
    @AppStorage("autoStartNextSession") var autoStartNextSession: Bool = false
    @AppStorage("requireNoteAfterWork") var requireNoteAfterWork: Bool = true
    @AppStorage("requireNoteAfterLongBreak") var requireNoteAfterLongBreak: Bool = false

    // Persistencia de “nota pendiente” (por si el usuario cierra sin escribir)
    @AppStorage("hasPendingNote") private var hasPendingNote: Bool = false
    @AppStorage("pendingNoteDuration") private var pendingNoteDuration: Int = 25

    private var timer: Timer?
    private let logsKey = "SessionLogsKey"

    init() {
        loadLogs()
        // Si hay una nota pendiente de la última sesión, muéstrala
        if hasPendingNote {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                NSApp.activate(ignoringOtherApps: true)
                self.isShowingNoteEntry = true
            }
        }
    }

    // MARK: - Formato de tiempo para el menú
    func formatTime() -> String {
        let m = secondsRemaining / 60
        let s = secondsRemaining % 60
        return String(format: "%02d:%02d", m, s)
    }

    // MARK: - Control de temporizador
    func startWork() {
        start(state: .working, minutes: Int(workDurationInMinutes))
    }

    func startShortBreak() {
        start(state: .shortBreak, minutes: Int(shortBreakDurationInMinutes))
    }

    func startLongBreak() {
        start(state: .longBreak, minutes: Int(longBreakDurationInMinutes))
    }

    func pause() {
        timer?.invalidate()
        isRunning = false
    }

    func reset() {
        timer?.invalidate()
        isRunning = false
        secondsRemaining = 0
        currentState = .idle
    }

    private func start(state: PomodoroState, minutes: Int) {
        timer?.invalidate()
        currentState = state
        secondsRemaining = max(1, minutes * 60) // evitar 0
        isRunning = true

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] t in
            guard let self = self else { return }
            if self.secondsRemaining > 0 {
                self.secondsRemaining -= 1
            } else {
                t.invalidate()
                self.isRunning = false
                self.handleSessionEnded(state: state, minutes: minutes)
            }
        }
        RunLoop.current.add(timer!, forMode: .common)
    }

    // MARK: - Fin de sesión
    private func handleSessionEnded(state: PomodoroState, minutes: Int) {
        sendNotificationForEnd(state: state)

        if state == .working && requireNoteAfterWork {
            // Forzar registro de nota
            NSApp.activate(ignoringOtherApps: true)
            pendingNoteDuration = minutes
            hasPendingNote = true
            isShowingNoteEntry = true
        } else if state == .longBreak && requireNoteAfterLongBreak {
            NSApp.activate(ignoringOtherApps: true)
            pendingNoteDuration = minutes
            hasPendingNote = true
            isShowingNoteEntry = true
        }

        // Autoiniciar siguiente sesión si está activo
        if autoStartNextSession {
            switch state {
            case .working:
                startShortBreak()
            case .shortBreak:
                startWork()
            case .longBreak:
                startWork()
            case .idle:
                break
            }
        }
    }

    // MARK: - Logs
    func addLog(note: String) {
        let duration = hasPendingNote ? pendingNoteDuration : Int(workDurationInMinutes)
        let log = SessionLog(id: UUID(), date: Date(), durationInMinutes: duration, note: note)
        sessionLogs.insert(log, at: 0)
        saveLogs()
        hasPendingNote = false
        isShowingNoteEntry = false
    }

    func deleteLogs(at offsets: IndexSet) {
        sessionLogs.remove(atOffsets: offsets)
        saveLogs()
    }

    // MARK: - Persistencia
    private func saveLogs() {
        do {
            let data = try JSONEncoder().encode(sessionLogs)
            UserDefaults.standard.set(data, forKey: logsKey)
        } catch {
            print("Error encoding logs: \(error)")
        }
    }

    private func loadLogs() {
        guard let data = UserDefaults.standard.data(forKey: logsKey) else { return }
        do {
            let logs = try JSONDecoder().decode([SessionLog].self, from: data)
            sessionLogs = logs
        } catch {
            print("Error decoding logs: \(error)")
        }
    }

    // MARK: - Notificaciones
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    private func sendNotificationForEnd(state: PomodoroState) {
        let content = UNMutableNotificationContent()
        content.title = "Temporizador finalizado"
        switch state {
        case .working:
            content.body = "Terminaste una sesión de trabajo. Añade una nota al historial."
        case .shortBreak:
            content.body = "Terminó el descanso corto."
        case .longBreak:
            content.body = "Terminó el descanso largo."
        case .idle:
            content.body = "Sesión finalizada."
        }
        content.sound = .default
        content.categoryIdentifier = "SESSION_ENDED"
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
}
