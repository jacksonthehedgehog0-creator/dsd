import SwiftUI

struct ContentView: View {
    @StateObject private var model = CatalogViewModel()
    @State private var showingSources = false
    @State private var searchText = ""

    private var filteredApps: [(app: CatalogApp, source: String)] {
        guard !searchText.isEmpty else { return model.apps }
        return model.apps.filter {
            $0.app.name.localizedCaseInsensitiveContains(searchText) ||
            ($0.app.developerName ?? "").localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationView {
            Group {
                if model.isLoading && model.apps.isEmpty {
                    ProgressView("Loading IPA catalogs…")
                } else if filteredApps.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "shippingbox").font(.system(size: 34)).foregroundStyle(.secondary)
                        Text("No IPAs found").font(.headline)
                        Text("Add an AltStore-compatible source or refresh your catalogs.")
                            .font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
                    }.padding()
                } else {
                    List(filteredApps, id: \.app.id) { item in
                        AppRow(app: item.app, source: item.source)
                    }
                    .listStyle(.insetGrouped)
                    .refreshable { await model.refresh() }
                }
            }
            .navigationTitle("IPA Hub")
            .searchable(text: $searchText, prompt: "Search apps")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { showingSources = true } label: { Label("Sources", systemImage: "shippingbox") }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { Task { await model.refresh() } } label: { Image(systemName: "arrow.clockwise") }
                        .disabled(model.isLoading)
                }
            }
            .overlay(alignment: .bottom) {
                if let message = model.errorMessage {
                    Text(message).font(.footnote).padding(10).frame(maxWidth: .infinity)
                        .background(.ultraThinMaterial)
                }
            }
            .sheet(isPresented: $showingSources) { SourcesView(model: model) }
        }
        .navigationViewStyle(.stack)
    }
}

struct AppRow: View {
    let app: CatalogApp
    let source: String
    private var latest: AppVersion? {
        app.versions?.first(where: { $0.downloadURL != nil }) ?? app.versions?.first
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(app.name).font(.headline)
                    Text(app.developerName ?? source).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                if let version = latest?.version {
                    Text(version).font(.caption.monospaced()).foregroundStyle(.secondary)
                }
            }
            if let description = app.localizedDescription, !description.isEmpty {
                Text(description).font(.subheadline).foregroundStyle(.secondary).lineLimit(3)
            }
            HStack {
                Text(source).font(.caption2).foregroundStyle(.tertiary)
                Spacer()
                if let download = latest?.downloadURL, let target = SideInstallerLink.make(for: download) {
                    Link(destination: target) {
                        Label("Install", systemImage: "arrow.down.app.fill")
                            .font(.subheadline.weight(.semibold))
                    }.buttonStyle(.borderedProminent)
                } else {
                    Text("No IPA link").font(.caption).foregroundStyle(.secondary)
                }
            }
        }.padding(.vertical, 5)
    }
}

struct SourcesView: View {
    @ObservedObject var model: CatalogViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            List {
                Section("Add an AltStore-compatible source") {
                    TextField("https://example.com/source.json", text: $model.sourceURL)
                        .keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled()
                    Button("Add source") { model.addSource() }
                        .disabled(model.sourceURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                Section("Your sources") {
                    ForEach(model.sources) { source in
                        VStack(alignment: .leading, spacing: 3) {
                            Text(source.name).font(.headline)
                            Text(source.url).font(.caption).foregroundStyle(.secondary)
                        }
                        .swipeActions {
                            Button("Remove", role: .destructive) { model.removeSource(source) }
                        }
                    }
                }
                Section {
                    Text("Only add sources you trust. IPA Hub sends the selected HTTPS IPA link to SideInstaller, which shows the download origin and asks before downloading.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Sources")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
    }
}
