import SwiftUI

struct ResultView: View {
    let analysis: Analysis
    let paragraphs: [String]
    @State private var tab = 0

    var body: some View {
        VStack(spacing: 0) {
            Picker("보기", selection: $tab) {
                Text("원문").tag(0)
                Text("논리").tag(1)
                Text("문단").tag(2)
                Text("대본").tag(3)
            }
            .pickerStyle(.segmented)
            .padding()

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    switch tab {
                    case 0: highlightTab
                    case 1: logicTab
                    case 2: paragraphTab
                    default: scriptTab
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .textSelection(.enabled)
            }
        }
        .navigationTitle(analysis.genreLabel)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var highlightTab: some View {
        VStack(alignment: .leading, spacing: 12) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(KeywordCategory.allCases, id: \.self) { c in
                        Text(c.label)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(c.color.opacity(0.3), in: Capsule())
                    }
                }
            }
            ForEach(Array(paragraphs.enumerated()), id: \.offset) { _, p in
                Text(Highlighter.attributed(p, keywords: analysis.keywords))
            }
            Divider()
            Text("키워드를 고른 이유").font(.headline)
            ForEach(Array(analysis.keywords.enumerated()), id: \.offset) { _, k in
                VStack(alignment: .leading, spacing: 2) {
                    Text(k.text)
                        .bold()
                        .padding(.horizontal, 6)
                        .background(k.kind.color.opacity(0.3), in: RoundedRectangle(cornerRadius: 4))
                    Text("\(k.kind.label) · \(k.reason)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var logicTab: some View {
        VStack(alignment: .leading, spacing: 14) {
            card("한 문장 요약", analysis.oneLine)
            card("장르 판단: \(analysis.genreLabel)", analysis.genreReason)
            ForEach(Array(analysis.logicSteps.enumerated()), id: \.offset) { i, s in
                card("\(i + 1). \(s.title)", s.detail)
            }
        }
    }

    private var paragraphTab: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(Array(analysis.paragraphs.enumerated()), id: \.offset) { _, n in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("[\(n.index)] \(n.role)").font(.headline)
                        Spacer()
                        Text(n.kept ? "요약에 남김" : "덜어냄")
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background((n.kept ? Color.green : Color.gray).opacity(0.25), in: Capsule())
                    }
                    if n.index >= 1 && n.index <= paragraphs.count {
                        Text(paragraphs[n.index - 1])
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .lineLimit(3)
                    }
                    Text("구성 이유: \(n.purpose)")
                    Text("요약 판단: \(n.keepReason)").font(.callout)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private var scriptTab: some View {
        VStack(alignment: .leading, spacing: 14) {
            card("요약", analysis.summary)
            card("영상 대본", analysis.script)
            HStack {
                Button { UIPasteboard.general.string = analysis.script } label: {
                    Label("대본 복사", systemImage: "doc.on.doc")
                }
                .buttonStyle(.bordered)
                ShareLink(item: analysis.summary + "\n\n" + analysis.script) {
                    Label("공유", systemImage: "square.and.arrow.up")
                }
                .buttonStyle(.bordered)
            }
        }
    }

    private func card(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.headline)
            Text(body)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
    }
}

enum Highlighter {
    static func attributed(_ text: String, keywords: [Keyword]) -> AttributedString {
        var attr = AttributedString(text)
        for k in keywords where !k.text.isEmpty {
            var from = attr.startIndex
            while from < attr.endIndex, let r = attr[from..<attr.endIndex].range(of: k.text) {
                attr[r].backgroundColor = k.kind.color.opacity(0.3)
                attr[r].font = .body.bold()
                from = r.upperBound
            }
        }
        return attr
    }
}
