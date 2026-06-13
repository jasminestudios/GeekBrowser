import SwiftUI

/// Top address/navigation bar. SwiftUI replacement for the UIKit `UrlBar` +
/// `UrlBarView` (txtUrl/lblUrl, https indicator, back/forward, reload, share).
///
/// The text field is always present (so `@FocusState` reliably focuses it —
/// swapping a label for a field on tap left the field unfocused and untypable).
/// A lock/warning icon sits in front of it; while not editing the field mirrors
/// the page URL, and editing won't clobber what the user is typing.
struct AddressBarView: View {
    @ObservedObject var tab: TabModel
    @Binding var text: String
    @Binding var isEditing: Bool
    let onSubmit: () -> Void
    var onSettings: () -> Void = {}
    var onConsole: () -> Void = {}

    @FocusState private var focused: Bool

    private var isSecure: Bool { tab.urlString.hasPrefix("https") }

    var body: some View {
        HStack(spacing: 10) {
            Button(action: tab.goBack) { Image(systemName: "chevron.backward") }
                .disabled(!tab.canGoBack)
            Button(action: tab.goForward) { Image(systemName: "chevron.forward") }
                .disabled(!tab.canGoForward)

            field

            if tab.isLoading {
                Button(action: tab.stop) { Image(systemName: "xmark") }
            } else {
                Button(action: tab.reload) { Image(systemName: "arrow.clockwise") }
                    .disabled(tab.urlString.isEmpty)
            }

            if let url = URL(string: tab.urlString), !tab.urlString.isEmpty {
                ShareLink(item: url) { Image(systemName: "square.and.arrow.up") }
            }

            Button(action: onConsole) { Image(systemName: "terminal") }
                .accessibilityIdentifier("consoleButton")
            Button(action: onSettings) { Image(systemName: "gearshape") }
                .accessibilityIdentifier("settingsButton")
        }
        .font(.body)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .onChange(of: focused) { isEditing = $0 }
        .onChange(of: isEditing) { value in
            if focused != value { focused = value }   // parent-driven focus (Cmd-L, suggestions)
        }
        .onChange(of: tab.urlString) { newValue in
            if !focused { text = newValue }            // reflect navigation when not typing
        }
    }

    private var field: some View {
        HStack(spacing: 6) {
            if !text.isEmpty || !tab.urlString.isEmpty {
                Image(systemName: isSecure ? "lock.fill" : "exclamationmark.triangle")
                    .font(.caption)
                    .foregroundStyle(isSecure ? Color.secondary : Color.orange)
            }
            TextField("Search or enter address", text: $text)
                .focused($focused)
                .accessibilityIdentifier("addressField")
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .keyboardType(.webSearch)
                .submitLabel(.go)
                .onSubmit {
                    focused = false
                    onSubmit()
                }
            if focused && !text.isEmpty {
                Button { text = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.secondary.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
