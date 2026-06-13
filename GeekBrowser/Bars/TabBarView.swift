import SwiftUI

/// Bottom tab strip. SwiftUI replacement for the UIKit `TabBar` +
/// collection-view cells. Horizontally scrolls open tabs with a new-tab button.
struct TabBarView: View {
    @ObservedObject var tabManager: TabManager
    let onNewTab: () -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(tabManager.tabs) { tab in
                    TabChip(tab: tab,
                            isSelected: tab.id == tabManager.selectedTabID,
                            onSelect: { tabManager.select(tab) },
                            onClose: { tabManager.closeTab(tab) })
                }
                Button(action: onNewTab) {
                    Image(systemName: "plus")
                        .frame(width: 34, height: 34)
                        .background(Color.secondary.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
        }
        .background(.bar)
    }
}

private struct TabChip: View {
    @ObservedObject var tab: TabModel
    let isSelected: Bool
    let onSelect: () -> Void
    let onClose: () -> Void

    private var label: String {
        if !tab.title.isEmpty { return tab.title }
        if !tab.urlString.isEmpty { return URL(string: tab.urlString)?.host ?? tab.urlString }
        return "New Tab"
    }

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "globe").font(.caption2).foregroundStyle(.secondary)
            Text(label).lineLimit(1).font(.caption)
            Button(action: onClose) {
                Image(systemName: "xmark").font(.caption2)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .frame(maxWidth: 170)
        .background(isSelected ? Color.accentColor.opacity(0.22) : Color.secondary.opacity(0.1))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isSelected ? Color.accentColor.opacity(0.5) : .clear, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .contentShape(Rectangle())
        .onTapGesture(perform: onSelect)
    }
}
