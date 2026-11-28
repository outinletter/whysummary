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

    static func analyze(paragraphs: [String], onProgress: @escaping @MainActor (Int) -> Void) async throws -> Analysis {
        var req = URLRequest(url: endpoint)
        req.httpMethod = "POST"
        req.timeoutInterval = 240
        req.setValue("application/json", forHTTPHeaderField: "content-type")
        req.httpBody = try JSONSerialization.data(withJSONObject: ["paragraphs": paragraphs])

        // 서버가 결과를 조각조각 흘려보내므로 받는 대로 모은다.
        let (bytes, resp) = try await URLSession.shared.bytes(for: req)
        let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
        var data = Data()
        for try await byte in bytes {
            data.append(byte)
            if data.count % 512 == 0 { await onProgress(data.count) }
        }
        guard code == 200 else {
            throw AnalysisError.http(code, String(data: data, encoding: .utf8) ?? "")
        }
        guard let s = data.firstIndex(of: UInt8(ascii: "{")),
              let e = data.lastIndex(of: UInt8(ascii: "}")) else { throw AnalysisError.parse }
        do {
            return try JSONDecoder().decode(Analysis.self, from: data[s...e])
        } catch {
            throw AnalysisError.parse
        }
    }
}
