import Foundation
import SwiftUI

@MainActor
final class CatalogViewModel: ObservableObject {
    @Published var sources: [CatalogSource] = []
    @Published var apps: [(app: CatalogApp, source: String)] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var sourceURL = ""

    private let storageKey = "ipahub.sources.v1"

    init() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let saved = try? JSONDecoder().decode([CatalogSource].self, from: data) {
            sources = saved
        } else {
            sources = [CatalogSource(name: "Kevin's Sideload Sources",
                url: "https://kb01111.github.io/Sideload-Sources/source.json")]
            save()
        }
        Task { await refresh() }
    }

    func addSource() {
        let trimmed = sourceURL.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: trimmed), url.scheme == "https" else {
            errorMessage = "Enter a valid HTTPS source.json URL."
            return
        }
        if !sources.contains(where: { $0.url == trimmed }) {
            sources.append(CatalogSource(name: url.host ?? "Custom source", url: trimmed))
            save()
        }
        sourceURL = ""
        Task { await refresh() }
    }

    func removeSource(_ source: CatalogSource) {
        sources.removeAll { $0.id == source.id }
        save()
        Task { await refresh() }
    }

    func refresh() async {
        isLoading = true
        errorMessage = nil
        var loaded: [(app: CatalogApp, source: String)] = []
        for source in sources {
            guard let url = URL(string: source.url) else { continue }
            do {
                var request = URLRequest(url: url)
                request.timeoutInterval = 20
                request.setValue("IPAHub/1.0", forHTTPHeaderField: "User-Agent")
                let (data, _) = try await URLSession.shared.data(for: request)
                let document = try JSONDecoder().decode(SourceDocument.self, from: data)
                loaded.append(contentsOf: (document.apps ?? []).map { ($0, document.name ?? source.name) })
            } catch {
                errorMessage = "Some sources could not be loaded. Check the source URL or try again."
            }
        }
        apps = loaded.sorted { $0.app.name.localizedCaseInsensitiveCompare($1.app.name) == .orderedAscending }
        isLoading = false
    }

    private func save() {
        if let data = try? JSONEncoder().encode(sources) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
}
