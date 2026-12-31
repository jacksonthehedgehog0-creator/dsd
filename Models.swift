import Foundation

struct CatalogSource: Identifiable, Codable, Hashable {
    var id: String { url }
    let name: String
    let url: String
}

struct SourceDocument: Decodable {
    let name: String?
    let apps: [CatalogApp]?
}

struct CatalogApp: Decodable, Identifiable {
    var id: String { bundleIdentifier ?? name }
    let name: String
    let bundleIdentifier: String?
    let developerName: String?
    let localizedDescription: String?
    let iconURL: String?
    let versions: [AppVersion]?
}

struct AppVersion: Decodable {
    let version: String?
    let date: String?
    let downloadURL: String?
    let size: Int?
}
