//
//  DeviceIdentifier.swift
//  Dingloc
//
//  设备标识管理
//

import Foundation
import UIKit

class DeviceIdentifier {
    static let shared = DeviceIdentifier()

    private let keychainKey = "dev.dingloc.device.uuid"

    private init() {}

    /// 获取设备唯一标识
    /// 优先从 Keychain 读取，如果不存在则创建并保存
    func getDeviceUUID() -> String {
        // 先尝试从 Keychain 读取
        if let savedUUID = loadFromKeychain() {
            return savedUUID
        }

        // 如果没有，生成新的 UUID 并保存
        let newUUID = UUID().uuidString
        saveToKeychain(newUUID)
        return newUUID
    }

    /// 获取格式化的设备ID（用于显示）
    func getFormattedDeviceID() -> String {
        let uuid = getDeviceUUID()
        // 移除连字符，只保留字母和数字
        let cleanUUID = uuid.replacingOccurrences(of: "-", with: "")
        // 取前16位，格式化为 XXXX-XXXX-XXXX-XXXX
        let prefix = String(cleanUUID.prefix(16))
        return formatID(prefix)
    }

    /// 格式化ID为 XXXX-XXXX-XXXX-XXXX
    private func formatID(_ id: String) -> String {
        var formatted = ""
        for (index, char) in id.enumerated() {
            if index > 0 && index % 4 == 0 {
                formatted += "-"
            }
            formatted.append(char)
        }
        return formatted.uppercased()
    }

    // MARK: - Keychain 操作

    private func saveToKeychain(_ uuid: String) {
        let data = uuid.data(using: .utf8)!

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

    private func loadFromKeychain() -> String? {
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
              let uuid = String(data: data, encoding: .utf8) else {
            return nil
        }

        return uuid
    }
}
