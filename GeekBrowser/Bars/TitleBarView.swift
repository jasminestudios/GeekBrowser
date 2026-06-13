import SwiftUI

/// Compact page-title bar shown above the web content. SwiftUI replacement for
/// the UIKit `TitleBar` / `TitleBarView` (favicon + title + url). Favicon
/// loading is wired in a later phase; a globe placeholder is used for now.
struct TitleBarView: View {
    @ObservedObject var tab: TabModel

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "globe")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(tab.title.isEmpty ? (URL(string: tab.urlString)?.host ?? "Loading…") : tab.title)
                .font(.caption.weight(.medium))
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 5)
        .padding(.horizontal, 12)
    }
}
