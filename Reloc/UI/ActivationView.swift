//
//  ActivationView.swift
//  Dingloc
//
//  激活界面
//

import SwiftUI

struct ActivationView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var activationCode: String = ""
    @State private var showError: Bool = false
    @State private var errorMessage: String = ""
    @State private var isActivating: Bool = false

    private let deviceID = DeviceIdentifier.shared.getFormattedDeviceID()

    var body: some View {
        NavigationView {
            ZStack {
                // 背景渐变
                LinearGradient(
                    gradient: Gradient(colors: [Color.blue.opacity(0.1), Color.cyan.opacity(0.1)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 30) {
                        // Logo 和标题
                        VStack(spacing: 16) {
                            Image(systemName: "lock.shield")
                                .font(.system(size: 70))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.blue, .cyan],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .padding(.top, 40)

                            Text("激活 Dingloc")
                                .font(.system(size: 32, weight: .bold))

                            Text("激活后即可解锁定位功能")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }

                        // 设备ID卡片
                        VStack(alignment: .leading, spacing: 12) {
                            Text("设备标识")
                                .font(.headline)
                                .foregroundColor(.secondary)

                            HStack {
                                Text(deviceID)
                                    .font(.system(.body, design: .monospaced))
                                    .fontWeight(.medium)
                                    .padding()
                                    .frame(maxWidth: .infinity)
                                    .background(Color(.systemGray6))
                                    .cornerRadius(10)

                                Button(action: copyDeviceID) {
                                    Image(systemName: "doc.on.doc")
                                        .font(.title3)
                                        .foregroundColor(.blue)
                                        .frame(width: 44, height: 44)
                                        .background(Color(.systemGray6))
                                        .cornerRadius(10)
                                }
                            }

                            Text("请将此设备标识发送给管理员以获取激活码")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)

                        // 激活码输入卡片
                        VStack(alignment: .leading, spacing: 12) {
                            Text("激活码")
                                .font(.headline)
                                .foregroundColor(.secondary)

                            TextField("XXXX-XXXX-XXXX-XXXX", text: $activationCode)
                                .font(.system(.body, design: .monospaced))
                                .textFieldStyle(.plain)
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(10)
                                .autocapitalization(.allCharacters)
                                .disableAutocorrection(true)
                                .onChange(of: activationCode) { newValue in
                                    // 自动格式化输入
                                    formatActivationCodeInput(newValue)
                                }

                            if showError {
                                HStack {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .foregroundColor(.red)
                                    Text(errorMessage)
                                        .font(.caption)
                                        .foregroundColor(.red)
                                }
                            }
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)

                        // 激活按钮
                        Button(action: activateApp) {
                            HStack {
                                if isActivating {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                } else {
                                    Text("激活")
                                        .fontWeight(.semibold)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    colors: activationCode.isEmpty ? [Color.gray] : [Color.blue, Color.cyan],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                        .disabled(activationCode.isEmpty || isActivating)
                        .padding(.horizontal)

                        Button {
                            dismiss()
                        } label: {
                            Text("先逛逛，暂不激活")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 4)

                        Spacer()
                    }
                    .padding()
                }
            }
            .navigationBarHidden(true)
        }
    }

    // 复制设备ID
    private func copyDeviceID() {
        UIPasteboard.general.string = deviceID

        // 触觉反馈
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }

    // 格式化激活码输入
    private func formatActivationCodeInput(_ newValue: String) {
        // 移除非字母数字字符
        let cleaned = newValue.filter { $0.isLetter || $0.isNumber }

        // 限制长度为16个字符
        let limited = String(cleaned.prefix(16))

        // 格式化为 XXXX-XXXX-XXXX-XXXX
        var formatted = ""
        for (index, char) in limited.uppercased().enumerated() {
            if index > 0 && index % 4 == 0 {
                formatted += "-"
            }
            formatted.append(char)
        }

        if formatted != activationCode {
            activationCode = formatted
        }
    }

    // 激活应用
    private func activateApp() {
        showError = false
        isActivating = true

        // 模拟网络延迟（增强用户体验）
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            if ActivationManager.shared.validateActivationCode(activationCode) {
                // 激活成功：刷新全局激活状态并关闭弹窗（横幅消失、按钮解锁）
                Task { @MainActor in
                    RelocViewModel.shared.refreshActivationStatus()
                    dismiss()
                }

                // 触觉反馈
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.success)
            } else {
                // 激活失败
                showError = true
                errorMessage = "激活码无效，请检查后重试"
                activationCode = ""

                // 触觉反馈
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.error)
            }

            isActivating = false
        }
    }
}

#Preview {
    ActivationView()
}
