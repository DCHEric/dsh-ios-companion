# DSH iOS Companion

DSH iOS Companion is a native SwiftUI remote for [DeepSeek Harness](https://github.com/deepseek-ai/deepseek-harness). DeepSeek Harness continues to run on a Mac, PC, or server; the iPhone app connects through a dedicated Cordis bridge plugin.

> Early development: the first milestone implements bridge discovery and a health check. Session streaming, pairing, approvals, and notifications are planned next.

## Architecture

```mermaid
flowchart LR
  IOS["iPhone · SwiftUI"] <-->|"versioned HTTP / WebSocket protocol"| BRIDGE["DSH Companion Bridge · Cordis plugin"]
  BRIDGE <--> DSH["DeepSeek Harness"]
  DSH --> HOST["workspace · Git · shell · tools"]
```

The bridge owns a separate network listener so installing it never exposes the unauthenticated Harness browser API. The public health response contains no session or host filesystem data. Later privileged endpoints will require device pairing and authentication.

## Repository layout

```text
bridge/                  TypeScript Cordis plugin and mobile network gateway
ios/                     Native SwiftUI application
protocol/                Versioned wire protocol documentation
cordis.patch.yml         DeepSeek Harness bundle patch
package.json             Installable DSH bundle manifest
```

## Current milestone

1. Install and load the Bridge plugin.
2. Enter the computer's LAN address in the iOS app.
3. Call `GET /v1/health` and display the negotiated protocol version.

## Local plugin installation

The Bridge requires Node.js 22.19 or newer. If you use nvm, select the repository version before installing dependencies:

```sh
nvm use
```

The package is designed to be installed as a DeepSeek Harness bundle:

```sh
dsh plugin --profile web add github:DCHERIC/dsh-ios-companion
```

Git dependencies run the package `prepare` script. pnpm 10 or newer may require explicitly allowing this package in the profile's `pnpm-workspace.yaml` before repeating the install:

```yaml
allowBuilds:
  dsh-ios-companion: true
```

The default bridge address is `127.0.0.1:3090`. To test from a physical iPhone, override the bundle row in the profile's `cordis.patch.yml`:

```yaml
- id: ios-companion-bridge
  config:
    host: 0.0.0.0
    port: 3090
```

Only use the current milestone on a trusted local network. Authentication is required before session or tool capabilities are added.

## iOS app

Open `ios/DSHCompanion.xcodeproj` in Xcode, select an iPhone target, and run the app. Enter the host computer's LAN IP and bridge port. The app currently performs only the public health check.

## Roadmap

- QR-based device pairing and Keychain-backed credentials
- Session list and durable event replay
- Streaming assistant and tool activity
- User questions and tool approval decisions
- Goal, plan, todo, and subagent views
- Local notifications and optional APNs relay

## License

MIT
