import SwiftUI

/// Top address/navigation bar. SwiftUI replacement for the UIKit `UrlBar` +
/// `UrlBarView` (txtUrl/lblUrl toggle, https indicator, back/forward, reload,
/// share). Shows a compact host + lock when idle and a full editable field when
/// focused, mirroring the original lblUrl ↔ txtUrl behavior.
struct AddressBarView: View {
    @ObservedObject var tab: TabModel
    @Binding var text: String
    @Binding var isEditing: Bool
    let onSubmit: () -> Void
    var onSettings: () -> Void = {}
    var onConsole: () -> Void = {}

    @FocusState private var editing: Bool

    private var isSecure: Bool { tab.urlString.hasPrefix("https") }
    private var host: String {
        URL(string: tab.urlString)?.host ?? tab.urlString
    }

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
        .onChange(of: editing) { focused in
            if focused { text = tab.urlString }   // reveal full URL for editing
            isEditing = focused
        }
        .onChange(of: isEditing) { value in
            // Allow the parent (e.g. choosing a suggestion) to end editing.
            if editing != value { editing = value }
        }
    }

    @ViewBuilder
    private var field: some View {
        ZStack {
            // Idle display: lock + host, tap to edit
            if !editing {
                HStack(spacing: 6) {
                    Image(systemName: isSecure ? "lock.fill" : "exclamationmark.triangle")
                        .font(.caption)
                        .foregroundStyle(isSecure ? Color.secondary : Color.orange)
                    Text(host.isEmpty ? "Search or enter address" : host)
                        .foregroundStyle(host.isEmpty ? Color.secondary : Color.primary)
                        .lineLimit(1)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .frame(maxWidth: .infinity)
                .background(Color.secondary.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .contentShape(Rectangle())
                .onTapGesture { editing = true }
            } else {
                TextField("Search or enter address", text: $text)
                    .focused($editing)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .keyboardType(.webSearch)
                    .submitLabel(.go)
                    .onSubmit {
                        editing = false
                        onSubmit()
                    }
            }
        }
    }
}
