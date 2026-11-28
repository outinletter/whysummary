import SwiftUI

struct Analysis: Codable {
    var genre: String
    var genreReason: String
    var oneLine: String
    var logicSteps: [LogicStep]
    var keywords: [Keyword]
    var paragraphs: [ParagraphNote]
    var summary: String
    var script: String

    enum CodingKeys: String, CodingKey {
        case genre, keywords, paragraphs, summary, script
        case genreReason = "genre_reason"
        case oneLine = "one_line"
        case logicSteps = "logic_steps"
    }

    var genreLabel: String {
        switch genre {
        case "news": return "뉴스"
        case "story": return "이야기"
        case "novel": return "소설"
        case "opinion": return "논설·칼럼"
        default: return "기타"
        }
    }
}

struct LogicStep: Codable {
    var title: String
    var detail: String
}

struct Keyword: Codable {
    var text: String
    var category: String
    var reason: String

    var kind: KeywordCategory { KeywordCategory(rawValue: category) ?? .core }
}

struct ParagraphNote: Codable {
    var index: Int
    var role: String
    var purpose: String
    var kept: Bool
    var keepReason: String

    enum CodingKeys: String, CodingKey {
        case index, role, purpose, kept
        case keepReason = "keep_reason"
    }
}

enum KeywordCategory: String, CaseIterable {
    case core, novelty, number, scene, order, impact

    var label: String {
        switch self {
        case .core: return "핵심 사실"
        case .novelty: return "최초·유일"
        case .number: return "숫자"
        case .scene: return "장면"
        case .order: return "순서·절차"
        case .impact: return "결과·파장"
        }
    }

    var color: Color {
        switch self {
        case .core: return .blue
        case .novelty: return .red
        case .number: return .orange
        case .scene: return .green
        case .order: return .purple
        case .impact: return .teal
        }
    }
}
