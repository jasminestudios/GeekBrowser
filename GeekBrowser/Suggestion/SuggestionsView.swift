import SwiftUI

/// Dropdown list of address-bar suggestions. Replaces the UIKit
/// SuggestionView / SuggestionTableView stack.
struct SuggestionsView: View {
    let items: [SuggestionItem]
    let onSelect: (SuggestionItem) -> Void

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(items) { item in
                    Button { onSelect(item) } label: {
                        HStack(spacing: 12) {
                            Image(systemName: item.kind.systemImage)
                                .foregroundStyle(.secondary)
                                .frame(width: 22)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(item.title).lineLimit(1)
                                if !item.subtitle.isEmpty {
                                    Text(item.subtitle).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                                }
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    Divider().padding(.leading, 48)
                }
            }
        }
        .background(.regularMaterial)
    }
}
