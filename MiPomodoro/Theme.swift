
import SwiftUI

// Tema básico: solo define acentos/gradientes; el texto usa colores dinámicos del sistema (.primary)
struct Theme: Identifiable, Hashable {
    let id: String
    let name: String
    let accent: Color
    let secondaryAccent: Color
    let gradientStart: Color
    let gradientEnd: Color
}

struct ThemeProvider {
    static let themes: [Theme] = [
        Theme(id: "default", name: "Ruby", accent: Color(red: 0.90, green: 0.10, blue: 0.30), secondaryAccent: Color(red: 1.0, green: 0.40, blue: 0.60), gradientStart: Color.red.opacity(0.35), gradientEnd: Color.pink.opacity(0.20)),
        Theme(id: "sapphire", name: "Sapphire", accent: Color.blue, secondaryAccent: Color.cyan, gradientStart: Color.blue.opacity(0.30), gradientEnd: Color.indigo.opacity(0.20)),
        Theme(id: "emerald", name: "Emerald", accent: Color.green, secondaryAccent: Color.mint, gradientStart: Color.green.opacity(0.30), gradientEnd: Color.teal.opacity(0.20)),
        Theme(id: "grape", name: "Grape", accent: Color.purple, secondaryAccent: Color.pink, gradientStart: Color.purple.opacity(0.30), gradientEnd: Color.pink.opacity(0.20))
    ]
}

final class ThemeManager: ObservableObject {
    @AppStorage("selectedThemeID") private var selectedThemeID: String = "default"
    @Published var currentTheme: Theme

    init() {
        let initial = ThemeProvider.themes.first { $0.id == selectedThemeID } ?? ThemeProvider.themes[0]
        currentTheme = initial
    }

    func setTheme(to theme: Theme) {
        selectedThemeID = theme.id
        currentTheme = theme
    }
}
