import Foundation
import CryptoKit

/// 激活码生成算法。
/// 与 Dingloc App (ActivationManager.swift)、Python 脚本、网页生成器完全一致：
///   HMAC-SHA256(key = SECRET_KEY, message = 16位大写设备ID + SECRET_KEY)
///   取十六进制前 16 位大写，再按 XXXX-XXXX-XXXX-XXXX 分段。
enum ActivationCodeGenerator {
    static let secretKey = "DINGLOC_SECRET_KEY_2024"

    /// 归一化设备ID：仅保留字母与数字并转为大写（连字符/空格/小写都兼容）
    static func normalize(_ deviceID: String) -> String {
        return deviceID.uppercased().filter { $0.isLetter || $0.isNumber }
    }

    /// 生成激活码；设备ID 非 16 位时返回 nil
    static func generate(deviceID: String) -> String? {
        let clean = normalize(deviceID)
        guard clean.count == 16 else { return nil }

        let input = clean + secretKey
        let key = SymmetricKey(data: Data(secretKey.utf8))
        let signature = HMAC<SHA256>.authenticationCode(for: Data(input.utf8), using: key)
        let hex = signature.map { String(format: "%02x", $0) }.joined()
        let code = String(hex.prefix(16)).uppercased()

        var formatted = ""
        for (index, char) in code.enumerated() {
            if index > 0 && index % 4 == 0 {
                formatted += "-"
            }
            formatted.append(char)
        }
        return formatted
    }
}
