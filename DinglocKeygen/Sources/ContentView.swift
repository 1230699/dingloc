import SwiftUI
import UIKit

private struct HistoryItem: Identifiable, Codable {
    let id: UUID
    let deviceID: String
    let code: String
}

struct ContentView: View {
    private static let accessPassword = "sujd4367"

    @AppStorage("keygen.unlocked") private var unlocked = false
    @AppStorage("keygen.history") private var historyRaw = ""

    @State private var password = ""
    @State private var passwordError = false
    @State private var deviceID = ""
    @State private var generatedCode = ""
    @State private var inputError = ""
    @State private var copied = false
    @State private var history: [HistoryItem] = []

    var body: some View {
        Group {
            if unlocked {
                generatorView
            } else {
                lockView
            }
        }
        .onAppear {
            history = Self.decodeHistory(historyRaw)
        }
    }

    // MARK: - 首次解锁

    private var lockView: some View {
        VStack(spacing: 22) {
            Spacer(minLength: 40)

            Image(systemName: "lock.shield.fill")
                .font(.system(size: 62))
                .foregroundStyle(.blue)

            Text("Dingloc 激活码生成器")
                .font(.title2.weight(.bold))

            Text("首次打开需输入访问密码，之后自动记住")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            SecureField("访问密码", text: $password)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal, 44)
                .onSubmit(verifyPassword)

            if passwordError {
                Text("密码不正确，请重试")
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            Button(action: verifyPassword) {
                Text("解锁")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
            }
            .buttonStyle(.borderedProminent)
            .padding(.horizontal, 44)

            Spacer()
        }
        .padding()
    }

    // MARK: - 生成器主界面

    private var generatorView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("DINGLOC")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.blue)
                        Text("激活码生成器")
                            .font(.title2.weight(.bold))
                        Text("离线 · 设备绑定")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("锁定") {
                        unlocked = false
                        generatedCode = ""
                        password = ""
                    }
                    .font(.caption)
                    .buttonStyle(.bordered)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("设备 ID")
                        .font(.headline)
                    TextField("XXXX-XXXX-XXXX-XXXX", text: $deviceID)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.asciiCapable)
                        .font(.system(size: 17, design: .monospaced))
                    Text("从用户 App 的激活界面复制，16 位，不区分大小写")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Button(action: generate) {
                    Text("生成激活码")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.borderedProminent)
                .disabled(ActivationCodeGenerator.normalize(deviceID).isEmpty)

                if !inputError.isEmpty {
                    Text(inputError)
                        .font(.caption)
                        .foregroundStyle(.red)
                }

                if !generatedCode.isEmpty {
                    VStack(spacing: 12) {
                        Text("激活码")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(generatedCode)
                            .font(.system(size: 26, weight: .bold, design: .monospaced))
                            .minimumScaleFactor(0.7)
                            .lineLimit(1)
                        Button(action: copyCode) {
                            Label(copied ? "已复制到剪贴板" : "复制激活码",
                                  systemImage: copied ? "checkmark.circle.fill" : "doc.on.doc")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color(UIColor.secondarySystemBackground))
                    )
                }

                if !history.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("最近生成")
                                .font(.headline)
                            Spacer()
                            Button("清空", role: .destructive) {
                                history = []
                                saveHistory([])
                            }
                            .font(.caption)
                        }
                        ForEach(history) { item in
                            Button {
                                UIPasteboard.general.string = item.code
                                copied = true
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.deviceID)
                                            .font(.system(size: 12, design: .monospaced))
                                            .foregroundStyle(.secondary)
                                        Text(item.code)
                                            .font(.system(size: 15, weight: .semibold, design: .monospaced))
                                            .foregroundStyle(.primary)
                                    }
                                    Spacer()
                                    Image(systemName: "doc.on.doc")
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.vertical, 4)
                            }
                            .buttonStyle(.plain)
                            Divider()
                        }
                    }
                }

                Text("完全离线运行，无需联网。\n算法与 Dingloc App / Python 脚本一致。\n密钥版本：DINGLOC_SECRET_KEY_2024")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .padding(.top, 8)
            }
            .padding()
        }
    }

    // MARK: - 行为

    private func verifyPassword() {
        if password == Self.accessPassword {
            unlocked = true
            password = ""
            passwordError = false
        } else {
            passwordError = true
        }
    }

    private func generate() {
        let clean = ActivationCodeGenerator.normalize(deviceID)
        guard clean.count == 16 else {
            inputError = "设备 ID 需为 16 位字符（当前 \(clean.count) 位）"
            generatedCode = ""
            return
        }
        guard let code = ActivationCodeGenerator.generate(deviceID: deviceID) else {
            inputError = "生成失败，请检查设备 ID"
            generatedCode = ""
            return
        }

        inputError = ""
        generatedCode = code
        copied = false

        let entry = HistoryItem(id: UUID(), deviceID: Self.formatDeviceID(clean), code: code)
        var items = history.filter { $0.deviceID != entry.deviceID }
        items.insert(entry, at: 0)
        history = Array(items.prefix(10))
        saveHistory(history)
    }

    private func copyCode() {
        UIPasteboard.general.string = generatedCode
        copied = true
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    private func saveHistory(_ items: [HistoryItem]) {
        guard let data = try? JSONEncoder().encode(items),
              let raw = String(data: data, encoding: .utf8) else { return }
        historyRaw = raw
    }

    private static func decodeHistory(_ raw: String) -> [HistoryItem] {
        guard let data = raw.data(using: .utf8),
              let items = try? JSONDecoder().decode([HistoryItem].self, from: data) else { return [] }
        return items
    }

    private static func formatDeviceID(_ clean: String) -> String {
        var out = ""
        for (index, char) in clean.enumerated() {
            if index > 0 && index % 4 == 0 {
                out += "-"
            }
            out.append(char)
        }
        return out
    }
}
