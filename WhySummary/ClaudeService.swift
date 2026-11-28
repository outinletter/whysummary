import Foundation

enum ClaudeError: LocalizedError {
    case http(Int, String)
    case empty
    case parse

    var errorDescription: String? {
        switch self {
        case .http(let code, let body):
            if code == 401 { return "API 키가 올바르지 않습니다. 설정에서 확인하세요." }
            return "API 오류 (\(code)): \(body.prefix(300))"
        case .empty: return "응답이 비어 있습니다."
        case .parse: return "분석 결과를 읽지 못했습니다. 다시 시도해 주세요."
        }
    }
}

enum ClaudeService {
    static let endpoint = URL(string: "https://api.anthropic.com/v1/messages")!

    static func analyze(paragraphs: [String], apiKey: String, model: String) async throws -> Analysis {
        var req = URLRequest(url: endpoint)
        req.httpMethod = "POST"
        req.timeoutInterval = 240
        req.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        req.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        req.setValue("application/json", forHTTPHeaderField: "content-type")

        let numbered = paragraphs.enumerated()
            .map { "[\($0.offset + 1)] \($0.element)" }
            .joined(separator: "\n\n")
        let body: [String: Any] = [
            "model": model,
            "max_tokens": 8000,
            "system": Prompt.system,
            "messages": [["role": "user", "content": Prompt.user(numbered)]]
        ]
        req.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, resp) = try await URLSession.shared.data(for: req)
        let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
        guard code == 200 else {
            throw ClaudeError.http(code, String(data: data, encoding: .utf8) ?? "")
        }
        guard let obj = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let content = obj["content"] as? [[String: Any]] else { throw ClaudeError.empty }
        let text = content.compactMap { $0["text"] as? String }.joined()
        guard let s = text.firstIndex(of: "{"), let e = text.lastIndex(of: "}") else { throw ClaudeError.parse }
        do {
            return try JSONDecoder().decode(Analysis.self, from: Data(String(text[s...e]).utf8))
        } catch {
            throw ClaudeError.parse
        }
    }
}
