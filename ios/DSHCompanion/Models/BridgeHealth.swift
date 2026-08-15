/// Codable values returned by the public Bridge health endpoint.
import Foundation

/// Describes the Bridge identity, protocol version, and public capabilities.
struct BridgeHealth: Decodable, Equatable {
    let service: String
    let protocolVersion: String
    let capabilities: [String]
}
