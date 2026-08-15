/// Networking primitives for connecting the iOS app to a Companion Bridge.
import Foundation

/// Errors produced before or while negotiating with a Companion Bridge.
enum BridgeClientError: LocalizedError {
    case invalidHost
    case unexpectedResponse
    case unsupportedService(String)

    /// Returns a user-facing explanation for the connection screen.
    var errorDescription: String? {
        switch self {
        case .invalidHost:
            return "请输入电脑的局域网 IP 地址。"
        case .unexpectedResponse:
            return "Bridge 返回了无法识别的响应。"
        case .unsupportedService(let service):
            return "目标服务不是 DSH Companion Bridge：\(service)"
        }
    }
}

/// Performs versioned HTTP requests against one Bridge endpoint.
struct BridgeClient {
    private let session: URLSession

    /// Creates a client with an injectable URL session for future tests.
    init(session: URLSession = .shared) {
        self.session = session
    }

    /// Fetches the public health response from the supplied host and port.
    func health(host: String, port: Int) async throws -> BridgeHealth {
        let normalizedHost = host.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedHost.isEmpty else {
            throw BridgeClientError.invalidHost
        }
        var components = URLComponents()
        components.scheme = "http"
        components.host = normalizedHost
        components.port = port
        components.path = "/v1/health"
        guard let url = components.url else {
            throw BridgeClientError.invalidHost
        }

        var request = URLRequest(url: url)
        request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        request.timeoutInterval = 8
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw BridgeClientError.unexpectedResponse
        }
        let health = try JSONDecoder().decode(BridgeHealth.self, from: data)
        guard health.service == "dsh-ios-companion" else {
            throw BridgeClientError.unsupportedService(health.service)
        }
        return health
    }
}
