
import SwiftUI

struct ThemeSelectionView: View {
    @EnvironmentObject var themeManager: ThemeManager
    var onBack: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Button(action: onBack) { Label("Volver", systemImage: "chevron.left") }
                    .buttonStyle(.bordered)
                Spacer()
                Text("Seleccionar tema").font(.title2).bold()
                Spacer()
            }

            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: 16)], spacing: 16) {
                    ForEach(ThemeProvider.themes, id: \.self) { theme in
                        Button {
                            withAnimation(.spring()) {
                                themeManager.setTheme(to: theme)
                            }
                        } label: {
                            ZStack(alignment: .bottomLeading) {
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(LinearGradient(colors: [theme.gradientStart, theme.gradientEnd], startPoint: .topLeading, endPoint: .bottomTrailing))
                                    .frame(height: 110)
                                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(.secondary.opacity(0.2)))

                                VStack(alignment: .leading) {
                                    Text(theme.name).bold()
                                    HStack {
                                        Circle().fill(theme.accent).frame(width: 12, height: 12)
                                        Circle().fill(theme.secondaryAccent).frame(width: 12, height: 12)
                                    }
                                }
                                .padding(10)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}
