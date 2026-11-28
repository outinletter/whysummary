import SwiftUI
import UniformTypeIdentifiers
import PDFKit

struct ContentView: View {
    @State private var input = ""
    @State private var analysis: Analysis?
    @State private var paragraphs: [String] = []
    @State private var loading = false
    @State private var errorText: String?
    @State private var showImporter = false
    @State private var showSettings = false
    @State private var showResult = false
    @AppStorage("model") private var model = "claude-sonnet-5-5"

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                TextEditor(text: $input)
                    .padding(8)
                    .overlay(alignment: .topLeading) {
                        if input.isEmpty {
                            Text("기사·이야기·소설·칼럼을 붙여넣거나 파일을 불러오세요")
                                .foregroundStyle(.secondary)
                                .padding(16)
                                .allowsHitTesting(false)
                        }
                    }
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(.separator)))

                HStack {
                    Button { showImporter = true } label: {
                        Label("파일", systemImage: "doc")
                    }
                    .buttonStyle(.bordered)
                    Button { input = UIPasteboard.general.string ?? input } label: {
                        Label("붙여넣기", systemImage: "doc.on.clipboard")
                    }
                    .buttonStyle(.bordered)
                    Spacer()
                    Text("\(input.count)자").font(.caption).foregroundStyle(.secondary)
                }

                Button { Task { await run() } } label: {
                    HStack {
                        if loading { ProgressView().tint(.white) }
                        Text(loading ? "분석 중…" : "왜 이렇게 요약하는지 보기")
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                }
                .buttonStyle(.borderedProminent)
                .disabled(loading || input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                if let errorText {
                    Text(errorText).font(.footnote).foregroundStyle(.red).lineLimit(6)
                }
            }
            .padding()
            .navigationTitle("WhySummary")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showSettings = true } label: { Image(systemName: "gearshape") }
                }
            }
            .sheet(isPresented: $showSettings) { SettingsView() }
            .navigationDestination(isPresented: $showResult) {
                if let analysis {
                    ResultView(analysis: analysis, paragraphs: paragraphs)
                }
            }
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.plainText, .pdf]) { result in
                load(result)
            }
        }
    }

    private func load(_ result: Result<URL, Error>) {
        guard case .success(let url) = result else { return }
        let ok = url.startAccessingSecurityScopedResource()
        defer { if ok { url.stopAccessingSecurityScopedResource() } }
        if url.pathExtension.lowercased() == "pdf" {
            input = PDFDocument(url: url)?.string ?? ""
        } else {
            input = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
        }
    }

    @MainActor
    private func run() async {
        let key = Keychain.load(account: "anthropic")
        guard !key.isEmpty else {
            errorText = "설정에서 API 키를 먼저 입력하세요."
            showSettings = true
            return
        }
        guard input.count <= 30000 else {
            errorText = "글이 너무 깁니다. 3만 자 이하로 넣어 주세요."
            return
        }
        let paras = input.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        loading = true
        errorText = nil
        defer { loading = false }
        do {
            analysis = try await ClaudeService.analyze(paragraphs: paras, apiKey: key, model: model)
            paragraphs = paras
            showResult = true
        } catch {
            errorText = error.localizedDescription
        }
    }
}
