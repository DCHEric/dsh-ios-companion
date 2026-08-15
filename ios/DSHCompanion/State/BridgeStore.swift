/// Observable connection state shared by the SwiftUI connection screen.
import Foundation

/// Coordinates editable endpoint settings and the asynchronous health check.
@MainActor
final class BridgeStore: ObservableObject {
    @Published var host = ""
    @Published var port = "3090"
    @Published private(set) var health: BridgeHealth?
    @Published private(set) var errorMessage: String?
    @Published private(set) var isConnecting = false

    private let client: BridgeClient

    /// Creates the store with an injectable protocol client.
    init(client: BridgeClient = BridgeClient()) {
        self.client = client
    }

    /// Validates the endpoint and refreshes the Bridge health state.
    func connect() async {
        guard let parsedPort = Int(port), (1...65_535).contains(parsedPort) else {
            health = nil
            errorMessage = "端口必须是 1 到 65535 之间的数字。"
            return
        }

        isConnecting = true
        health = nil
        errorMessage = nil
        defer { isConnecting = false }

        do {
            health = try await client.health(host: host, port: parsedPort)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
