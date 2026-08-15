/** Stable protocol values shared by every Bridge response. */

/** Wire protocol version implemented by this Bridge release. */
export const PROTOCOL_VERSION = '1'

/** Public capabilities exposed without device authentication. */
export const PUBLIC_CAPABILITIES = ['health'] as const

/** Public health response returned during discovery and connection checks. */
export interface HealthResponse {
  service: 'dsh-ios-companion'
  protocolVersion: typeof PROTOCOL_VERSION
  capabilities: typeof PUBLIC_CAPABILITIES
}

/** Creates the immutable public health payload. */
export function createHealthResponse(): HealthResponse {
  return {
    service: 'dsh-ios-companion',
    protocolVersion: PROTOCOL_VERSION,
    capabilities: PUBLIC_CAPABILITIES,
  }
}
