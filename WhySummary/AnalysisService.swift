import Foundation

enum AnalysisError: LocalizedError {
    case http(Int, String)
    case parse

    var errorDescription: String? {
        switch self {
        case .http(413, _): return "글이 너무 깁니다. 3만 자 이하로 넣어 주세요."
        case .http(let code, let body): return "서버 오류 (\(code)): \(body.prefix(200))"
        case .parse: return "분석 결과를 읽지 못했습니다. 다시 시도해 주세요."
        }
    }
}

enum AnalysisService {
    static let endpoint = URL(string: "https://whysummary.outinletter.workers.dev/analyze")!

    static func analyze(paragraphs: [String]) async throws -> Analysis {
        var req = URLRequest(url: endpoint)
        req.httpMethod = "POST"
        req.timeoutInterval = 240
        req.setValue("application/json", forHTTPHeaderField: "content-type")
        req.httpBody = try JSONSerialization.data(withJSONObject: ["paragraphs": paragraphs])

        let (data, resp) = try await URLSession.shared.data(for: req)
        let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
        guard code == 200 else {
            throw AnalysisError.http(code, String(data: data, encoding: .utf8) ?? "")
        }
        do {
            return try JSONDecoder().decode(Analysis.self, from: data)
        } catch {
            throw AnalysisError.parse
        }
    }
}
