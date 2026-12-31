import Foundation

enum SideInstallerLink {
    static func make(for ipaURL: String) -> URL? {
        guard let source = URL(string: ipaURL),
              source.scheme?.lowercased() == "https",
              source.host != nil else { return nil }
        var components = URLComponents(string: "https://sideinstaller.net/open.html")
        components?.queryItems = [URLQueryItem(name: "url", value: source.absoluteString)]
        return components?.url
    }
}
