import SwiftUI
import AppKit

struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var model = model
        Form {
            Section("Windscribe CLI") {
                LabeledContent("CLI path") {
                    HStack {
                        TextField("CLI path", text: $model.cliPath)
                            .textFieldStyle(.roundedBorder)
                            .labelsHidden()
                            .onChange(of: model.cliPath) { _, _ in model.persist() }
                        Button("Detect") {
                            model.cliPath = WindscribeCLI.detectPath()
                            model.persist()
                        }
                        Button("Browse…") { browseCLI() }
                    }
                }
                HStack {
                    Image(systemName: model.cliAvailable ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundStyle(model.cliAvailable ? Palette.success : Palette.fail)
                    Text(model.cliAvailable ? "CLI found" : "CLI not found at this path")
                        .foregroundStyle(.secondary)
                }
                Text("Connect uses the datacenter nickname, for example Magic City. Windscribe must already be installed and logged in.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Interface") {
                LabeledContent("UI scale") {
                    HStack(spacing: 8) {
                        ForEach([1.0, 1.5, 2.0], id: \.self) { value in
                            let selected = abs(model.uiScale - value) < 0.01
                            Button(scaleLabel(value)) {
                                model.uiScale = value
                                model.persist()
                            }
                            .buttonStyle(.bordered)
                            .tint(selected ? Palette.accent : Color.secondary)
                            .fontWeight(selected ? .semibold : .regular)
                        }
                    }
                }
                Text("Zooms the main window. 1× is the default size.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Test") {
                Stepper(value: $model.timeoutSeconds, in: 5...60, step: 1) {
                    LabeledContent("Connect timeout", value: "\(model.timeoutSeconds) seconds")
                }
                .onChange(of: model.timeoutSeconds) { _, _ in model.persist() }

                LabeledContent("Ping target") {
                    VStack(alignment: .trailing, spacing: 6) {
                        TextField("Host or IP", text: $model.pingTarget)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 180)
                            .onChange(of: model.pingTarget) { _, _ in model.persist() }
                        HStack {
                            ForEach(["1.1.1.1", "8.8.8.8", "9.9.9.9"], id: \.self) { host in
                                Button(host) {
                                    model.pingTarget = host
                                    model.persist()
                                }
                                .controlSize(.small)
                            }
                        }
                    }
                }

                Toggle("Stable check", isOn: $model.stableCheckEnabled)
                    .onChange(of: model.stableCheckEnabled) { _, _ in model.persist() }
                if model.stableCheckEnabled {
                    Stepper(value: $model.stableCheckSeconds, in: 3...60, step: 1) {
                        LabeledContent("Recheck after", value: "\(model.stableCheckSeconds) seconds")
                    }
                    .onChange(of: model.stableCheckSeconds) { _, _ in model.persist() }
                }
                Text("After a connect succeeds, wait and confirm the tunnel is still up before pinging. Drops during that wait are marked Unstable.")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Toggle("Stay connected to the fastest result", isOn: $model.stayConnectedToBest)
                    .onChange(of: model.stayConnectedToBest) { _, _ in model.persist() }
                Text("After a full run, reconnect to the lowest-ping server instead of disconnecting.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("About") {
                LabeledContent("Servers loaded", value: "\(model.servers.count)")
                LabeledContent("Inventory source", value: model.inventorySource.isEmpty ? "—" : model.inventorySource)
                LabeledContent("Queue", value: "\(model.queuedNicks.count) servers")
            }
        }
        .formStyle(.grouped)
        .frame(width: 560, height: 680)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") { dismiss() }
            }
        }
    }

    private func scaleLabel(_ value: Double) -> String {
        if value == 1.5 { return "1.5×" }
        if value == 2.0 { return "2×" }
        return "1×"
    }

    private func browseCLI() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.directoryURL = URL(fileURLWithPath: "/usr/local/bin")
        panel.prompt = "Choose"
        if panel.runModal() == .OK, let path = panel.url?.path {
            model.cliPath = path
            model.persist()
        }
    }
}
