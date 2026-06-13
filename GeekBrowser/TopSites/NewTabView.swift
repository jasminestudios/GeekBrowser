import SwiftUI

/// Start page shown for an empty tab: a grid of frequently-visited sites drawn
/// from browse history. Tapping a site loads it in the current tab.
struct NewTabView: View {
    let onOpen: (String) -> Void

    @State private var sites: [TopSite] = []
    private let provider = TopSitesProvider()

    private let columns = [GridItem(.adaptive(minimum: 84), spacing: 16)]

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Image(systemName: "globe")
                    .font(.system(size: 44))
                    .foregroundStyle(.tint)
                    .padding(.top, 40)
                Text("Geek Browser").font(.title2.bold())

                if sites.isEmpty {
                    Text("Sites you visit often will appear here.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.top, 8)
                } else {
                    LazyVGrid(columns: columns, spacing: 18) {
                        ForEach(sites) { site in
                            Button { onOpen(site.urlString) } label: { tile(site) }
                                .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)
                }
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity)
        }
        .onAppear { sites = provider.topSites() }
    }

    private func tile(_ site: TopSite) -> some View {
        VStack(spacing: 6) {
            FaviconView(urlString: site.urlString, size: 32)
                .frame(width: 56, height: 56)
                .background(Color.secondary.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 14))
            Text(site.title)
                .font(.caption2)
                .lineLimit(1)
                .frame(maxWidth: 80)
        }
    }
}
