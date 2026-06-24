import Foundation

enum ServiceError: Error, Equatable {
    case userNotFound(username: String)
    case rateLimited
    case networkUnavailable
    case invalidResponse
    case decodingFailed(String)

    var localizedMessage: String {
        switch self {
        case .userNotFound(let username):
            return "用户 \(username) 不存在"
        case .rateLimited:
            return "GitHub API 限流，1 小时后再试"
        case .networkUnavailable:
            return "无网络连接，请检查网络设置"
        case .invalidResponse:
            return "服务器返回异常，请稍后重试"
        case .decodingFailed:
            return "数据解析失败，请稍后重试"
        }
    }

    var supportsRetry: Bool {
        switch self {
        case .userNotFound, .rateLimited:
            return false
        case .networkUnavailable, .invalidResponse, .decodingFailed:
            return true
        }
    }

    static func from(_ error: Error) -> ServiceError {
        if let serviceError = error as? ServiceError {
            return serviceError
        }

        if let urlError = error as? URLError {
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed:
                return .networkUnavailable
            default:
                return .networkUnavailable
            }
        }

        return .invalidResponse
    }
}
