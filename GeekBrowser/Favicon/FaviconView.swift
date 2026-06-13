import SwiftUI

/// Small favicon for a page URL. Uses DuckDuckGo's icon service (privacy-aligned,
/// no per-site request to Google) and AsyncImage for loading/caching. A globe
/// placeholder is shown while loading or when no icon is available.
///
/// A future optimization is to cache bytes in the ported FaviconTable instead of
/// relying on URLCache; for now AsyncImage + the system cache is enough.
struct FaviconView: View {
    let urlString: String
    var size: CGFloat = 16

    private var iconURL: URL? {
        guard let host = URL(string: urlString)?.host else { return nil }
        return URL(string: "https://icons.duckduckgo.com/ip3/\(host).ico")
    }

    var body: some View {
        Group {
            if let iconURL {
                AsyncImage(url: iconURL) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().aspectRatio(contentMode: .fit)
                    default:
                        placeholder
                    }
                }
            } else {
                placeholder
            }
        }
        .frame(width: size, height: size)
    }

    private var placeholder: some View {
        Image(systemName: "globe")
            .font(.system(size: size * 0.8))
            .foregroundStyle(.secondary)
    }
}
