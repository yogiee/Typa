import SwiftUI

struct FindBarView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.colorScheme) private var colorScheme
    @FocusState private var inputFocused: Bool

    var body: some View {
        VStack(alignment: .trailing, spacing: 0) {
            mainRow
            if appState.replaceMode && appState.findReplaceEnabled {
                Divider().opacity(0.5)
                replaceRow
            }
        }
        .onChange(of: appState.findReplaceEnabled) { _, enabled in
            if !enabled { appState.replaceMode = false }
        }
        .frame(width: 360)
        .background(DesignTokens.bgFloat(colorScheme))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .shadow(color: DesignTokens.shadowFloat(colorScheme), radius: 24, x: 0, y: 8)
        .overlay(RoundedRectangle(cornerRadius: 8)
            .stroke(DesignTokens.lineStrong(colorScheme),
                    lineWidth: colorScheme == .dark ? 1 : 0.5))
        .padding(.top, 8)
        .padding(.trailing, 12)
        .onAppear { inputFocused = true }
        .onKeyPress(.escape) {
            appState.findOpen = false
            return .handled
        }
    }

    private var mainRow: some View {
        HStack(spacing: 4) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 12))
                .foregroundStyle(DesignTokens.fgMute(colorScheme))

            TextField("Find", text: Bindable(appState).findQuery)
                .font(DesignTokens.font(13))
                .textFieldStyle(.plain)
                .focused($inputFocused)
                .frame(maxWidth: .infinity)
                .onSubmit { appState.findNext() }

            if appState.findCount > 0 || !appState.findQuery.isEmpty {
                Text(appState.findQuery.isEmpty ? "" : "\(appState.findCount) match\(appState.findCount == 1 ? "" : "es")")
                    .font(DesignTokens.font(11))
                    .foregroundStyle(DesignTokens.fgMute(colorScheme))
                    .padding(.trailing, 2)
            }

            FindBarButton(systemImage: "chevron.up", help: "Previous match") { appState.findPrev() }
            FindBarButton(systemImage: "chevron.down", help: "Next match") { appState.findNext() }

            if appState.findReplaceEnabled {
                Divider().frame(height: 14).opacity(0.6)
                FindBarButton(systemImage: "arrow.left.arrow.right",
                              help: "Replace",
                              isActive: appState.replaceMode) {
                    appState.replaceMode.toggle()
                }
            }

            FindBarButton(systemImage: "xmark", help: "Close") {
                appState.findOpen = false
            }
        }
        .padding(.leading, 10)
        .padding(.trailing, 6)
        .frame(height: 38)
    }

    private var replaceRow: some View {
        HStack(spacing: 6) {
            Image(systemName: "arrow.turn.down.right")
                .font(.system(size: 12))
                .foregroundStyle(DesignTokens.fgMute(colorScheme))

            TextField("Replace with", text: Bindable(appState).replaceQuery)
                .font(DesignTokens.font(13))
                .textFieldStyle(.plain)
                .frame(maxWidth: .infinity)
                .onSubmit { appState.replaceAll() }

            FindBarTextButton(title: "Replace all") { appState.replaceAll() }
        }
        .padding(.leading, 10)
        .padding(.trailing, 6)
        .frame(height: 36)
    }
}

// MARK: - Buttons

// Icon button with a full 24×24 hit area and a hover fill, so it's obvious
// the control is live. The arrow cursor over the bar is enforced by the
// editor (ActiveLineTextView.mouseMoved) — SwiftUI content floating over an
// NSTextView otherwise inherits its I-beam.
private struct FindBarButton: View {
    @Environment(AppState.self) private var appState
    @Environment(\.colorScheme) private var colorScheme
    @State private var hovering = false

    let systemImage: String
    let help: String
    var isActive: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(isActive || hovering
                                 ? (isActive ? appState.accentColor : DesignTokens.fg(colorScheme))
                                 : DesignTokens.fgMute(colorScheme))
                .frame(width: 24, height: 24)
                .background(
                    RoundedRectangle(cornerRadius: 5)
                        .fill(hovering ? DesignTokens.lineStrong(colorScheme) : .clear)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(help)
        .onHover { hovering = $0 }
        .animation(.easeOut(duration: 0.15), value: hovering)
    }
}

private struct FindBarTextButton: View {
    @Environment(AppState.self) private var appState
    @Environment(\.colorScheme) private var colorScheme
    @State private var hovering = false

    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(DesignTokens.font(11))
                .foregroundStyle(appState.accentColor)
                .padding(.horizontal, 8)
                .frame(height: 24)
                .background(
                    RoundedRectangle(cornerRadius: 5)
                        .fill(hovering ? DesignTokens.lineStrong(colorScheme) : .clear)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .animation(.easeOut(duration: 0.15), value: hovering)
    }
}
