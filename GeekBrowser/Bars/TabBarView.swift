import SwiftUI

/// Bottom tab strip. SwiftUI replacement for the UIKit `TabBar` +
/// collection-view cells. Horizontally scrolls open tabs with a new-tab button.
struct TabBarView: View {
    @ObservedObject var tabManager: TabManager
    let isIncognito: Bool
    let onNewTab: () -> Void
    let onToggleIncognito: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Button(action: onToggleIncognito) {
                Image(systemName: isIncognito ? "eyeglasses" : "eyeglasses")
                    .frame(width: 34, height: 34)
                    .background((isIncognito ? Color.purple : Color.secondary).opacity(isIncognito ? 0.25 : 0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .buttonStyle(.plain)
            .foregroundStyle(isIncognito ? Color.purple : Color.secondary)
            .accessibilityLabel(isIncognito ? "Exit Private Browsing" : "Private Browsing")
            .accessibilityIdentifier("incognitoButton")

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
                .padding(.vertical, 6)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 2)
        .background(isIncognito ? Color.purple.opacity(0.12) : Color(.secondarySystemBackground))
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
            FaviconView(urlString: tab.urlString, size: 14)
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
