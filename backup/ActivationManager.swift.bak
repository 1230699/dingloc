//
//  ActivationManager.swift
//  Dingloc
//
//  激活码管理与验证
//

import Foundation
import CryptoKit

class ActivationManager {
    static let shared = ActivationManager()

    private let keychainKey = "dev.dingloc.activation.status"
    private let secretKey = "DINGLOC_SECRET_KEY_2024" // 密钥，用于生成和验证激活码

    private init() {}

    /// 检查是否已激活
    func isActivated() -> Bool {
        return loadActivationStatus()
    }

    /// 验证激活码
    /// - Parameter activationCode: 用户输入的激活码（格式：XXXX-XXXX-XXXX-XXXX）
    /// - Returns: 验证是否成功
    func validateActivationCode(_ activationCode: String) -> Bool {
        // 移除连字符和空格，转为大写
        let cleanCode = activationCode.replacingOccurrences(of: "-", with: "")
            .replacingOccurrences(of: " ", with: "")
            .uppercased()

        // 检查长度
        guard cleanCode.count == 16 else {
            return false
        }

        // 生成当前设备的正确激活码
        // 注意：必须基于激活界面展示的 16 位设备ID（而非完整UUID），
        // 否则与激活码生成工具的输入不一致，会导致永远无法激活
        let deviceID = DeviceIdentifier.shared.getFormattedDeviceID()
            .replacingOccurrences(of: "-", with: "")
        let correctCode = generateActivationCode(for: deviceID)

        // 验证是否匹配
        if cleanCode == correctCode {
            // 保存激活状态
            saveActivationStatus(true)
            return true
        }

        return false
    }

    /// 生成激活码（内部使用，与管理员工具使用相同算法）
    /// - Parameter deviceID: 16 位设备ID（无连字符，与激活界面展示的一致）
    /// - Returns: 16位激活码（无连字符）
    func generateActivationCode(for deviceID: String) -> String {
        let input = deviceID.uppercased() + secretKey
        let inputData = Data(input.utf8)

        // 使用 HMAC-SHA256 生成哈希
        let key = SymmetricKey(data: Data(secretKey.utf8))
        let signature = HMAC<SHA256>.authenticationCode(for: inputData, using: key)

        // 转换为十六进制字符串
        let hexString = signature.map { String(format: "%02x", $0) }.joined()

        // 取前16位并转为大写
        return String(hexString.prefix(16)).uppercased()
    }

    /// 格式化激活码为 XXXX-XXXX-XXXX-XXXX
    func formatActivationCode(_ code: String) -> String {
        let cleanCode = code.replacingOccurrences(of: "-", with: "")
        var formatted = ""
        for (index, char) in cleanCode.enumerated() {
            if index > 0 && index % 4 == 0 {
                formatted += "-"
            }
            formatted.append(char)
        }
        return formatted.uppercased()
    }

    /// 重置激活状态（用于测试）
    func resetActivation() {
        saveActivationStatus(false)
    }

    // MARK: - Keychain 操作

    private func saveActivationStatus(_ isActivated: Bool) {
        let data = (isActivated ? "activated" : "not_activated").data(using: .utf8)!

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: keychainKey,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock
        ]

        // 先删除旧的
        SecItemDelete(query as CFDictionary)

        // 添加新的
        SecItemAdd(query as CFDictionary, nil)
    }

    private func loadActivationStatus() -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: keychainKey,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess,
              let data = result as? Data,
              let statusString = String(data: data, encoding: .utf8) else {
            return false
        }

        return statusString == "activated"
    }
}
