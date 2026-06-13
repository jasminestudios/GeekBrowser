import SwiftUI

/// Developer console panel showing JavaScript console output for the active tab.
/// SwiftUI replacement for the UIKit Console / ConsoleObject stack.
struct ConsoleView: View {
    @ObservedObject var tab: TabModel
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Label("Console", systemImage: "terminal")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Text("\(tab.consoleEntries.count)")
                    .font(.caption).foregroundStyle(.secondary)
                Button { tab.clearConsole() } label: { Image(systemName: "trash") }
                Button(action: onClose) { Image(systemName: "xmark.circle.fill") }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            Divider()

            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        if tab.consoleEntries.isEmpty {
                            Text("No console output for this page.")
                                .font(.footnote).foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(12)
                        }
                        ForEach(tab.consoleEntries) { entry in
                            HStack(alignment: .top, spacing: 8) {
                                Text(entry.level.rawValue.uppercased())
                                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                                    .foregroundStyle(entry.level.color)
                                    .frame(width: 40, alignment: .leading)
                                Text(entry.text)
                                    .font(.system(size: 12, design: .monospaced))
                                    .foregroundStyle(entry.level.color)
                                    .textSelection(.enabled)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 12).padding(.vertical, 3)
                            .id(entry.id)
                        }
                    }
                }
                .onChange(of: tab.consoleEntries.count) { _ in
                    if let last = tab.consoleEntries.last { proxy.scrollTo(last.id, anchor: .bottom) }
                }
            }
        }
        .frame(height: 220)
        .background(.regularMaterial)
        .accessibilityIdentifier("consolePanel")
    }
}
