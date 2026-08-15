/// First-run connection interface for the DeepSeek Harness Companion Bridge.
import SwiftUI

/// Presents endpoint configuration and the negotiated Bridge status.
struct ContentView: View {
    @EnvironmentObject private var bridge: BridgeStore

    /// Builds the connection form and current status card.
    var body: some View {
        NavigationStack {
            Form {
                Section("电脑上的 Bridge") {
                    TextField("局域网 IP，例如 192.168.1.10", text: $bridge.host)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.numbersAndPunctuation)

                    TextField("端口", text: $bridge.port)
                        .keyboardType(.numberPad)

                    Button {
                        Task { await bridge.connect() }
                    } label: {
                        HStack {
                            if bridge.isConnecting {
                                ProgressView()
                            }
                            Text(bridge.isConnecting ? "正在连接…" : "连接")
                        }
                    }
                    .disabled(bridge.isConnecting || bridge.host.isEmpty)
                }

                if let health = bridge.health {
                    Section("已连接") {
                        LabeledContent("服务", value: health.service)
                        LabeledContent("协议版本", value: health.protocolVersion)
                        LabeledContent("能力", value: health.capabilities.joined(separator: ", "))
                    }
                }

                if let errorMessage = bridge.errorMessage {
                    Section("连接失败") {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }

                Section {
                    Text("第一版只执行公开健康检查，不读取会话，也不会发送 DeepSeek API Key。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("DSH Companion")
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(BridgeStore())
}
