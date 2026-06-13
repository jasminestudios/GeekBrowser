import Foundation

/// A frequently-visited site for the new-tab start page.
struct TopSite: Identifiable, Hashable {
    var id: String { urlString }
    let host: String
    let urlString: String
    let title: String
    let visits: Int
}

/// Computes "top sites" by aggregating browse history per host. Replaces the
/// UIKit TopSites collection-view data source.
struct TopSitesProvider {
    private let history = BrowseHistoryManager()

    func topSites(limit: Int = 12) -> [TopSite] {
        struct Agg { var url: String; var title: String; var count: Int }
        var byHost: [String: Agg] = [:]

        for item in history.list() {
            guard let urlString = item.url,
                  let host = URL(string: urlString)?.host, !host.isEmpty else { continue }
            if var agg = byHost[host] {
                agg.count += 1
                // Prefer a non-empty title and the shortest (usually root) URL.
                if (item.title?.isEmpty == false) && agg.title.isEmpty { agg.title = item.title! }
                if urlString.count < agg.url.count { agg.url = urlString }
                byHost[host] = agg
            } else {
                byHost[host] = Agg(url: urlString, title: item.title ?? "", count: 1)
            }
        }

        return byHost
            .map { TopSite(host: $0.key, urlString: $0.value.url,
                           title: $0.value.title.isEmpty ? $0.key : $0.value.title,
                           visits: $0.value.count) }
            .sorted { $0.visits > $1.visits }
            .prefix(limit)
            .map { $0 }
    }
}
