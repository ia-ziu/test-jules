
import SwiftUI
import UserNotifications
import AppKit

@main
struct MyPomodoroApp: App {
    @StateObject private var timerModel = TimerModel()
    @StateObject private var themeManager = ThemeManager()
    @AppStorage("appearancePreference") private var appearancePreference: AppearancePreference = .system

    // Manejo de acciones de notificación para "Añadir nota"
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    init() {
        // Registrar categorías de notificación con acción "Añadir nota"
        let addNoteAction = UNNotificationAction(identifier: "ADD_NOTE_ACTION", title: "Añadir nota", options: [.foreground])
        let category = UNNotificationCategory(identifier: "SESSION_ENDED", actions: [addNoteAction], intentIdentifiers: [], options: [])
        UNUserNotificationCenter.current().setNotificationCategories([category])
    }

    var body: some Scene {
        MenuBarExtra {
            ContentView(timerModel: timerModel)
                .environmentObject(themeManager)
                // Permite forzar Light/Dark o seguir el sistema
                .preferredColorScheme(appearancePreference.colorScheme)
                .onAppear {
                    // Pasar referencia al AppDelegate para manejar acciones
                    appDelegate.timerModel = timerModel
                    // Pedir permiso de notificaciones
                    timerModel.requestNotificationPermission()
                }
        } label: {
            Text("🍅 " + timerModel.formatTime())
        }
        .menuBarExtraStyle(.window)
    }
}

// MARK: - AppDelegate para acciones de notificación
final class AppDelegate: NSObject, NSApplicationDelegate, UNUserNotificationCenterDelegate {
    weak var timerModel: TimerModel?

    func applicationDidFinishLaunching(_ notification: Notification) {
        UNUserNotificationCenter.current().delegate = self
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        if response.actionIdentifier == "ADD_NOTE_ACTION" {
            await MainActor.run {
                NSApp.activate(ignoringOtherApps: true)
                timerModel?.presentNoteEntry = true
            }
        }
    }
}

// Preferencia de apariencia con mapeo a ColorScheme
enum AppearancePreference: String, Codable, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    var localizedName: String {
        switch self {
        case .system: return "Seguir sistema"
        case .light: return "Claro"
        case .dark:  return "Oscuro"
        }
    }
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light:  return .light
        case .dark:   return .dark
        }
    }
}
