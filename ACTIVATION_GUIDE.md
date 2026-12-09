# Dingloc 激活系统使用说明

## 概述

Dingloc 应用集成了激活码授权系统，用户需要输入有效的激活码才能使用应用。

## 工作流程

### 用户端流程

1. **打开应用**
   - 首次打开应用会显示激活界面
   - 界面显示该设备的唯一标识（Device ID）

2. **获取设备ID**
   - 点击设备ID旁边的复制按钮
   - 将设备ID发送给管理员

3. **输入激活码**
   - 收到管理员提供的激活码后
   - 在激活界面输入激活码（会自动格式化）
   - 点击"激活"按钮

4. **激活成功**
   - 激活成功后进入应用主界面
   - 激活状态永久保存（即使卸载重装也不会丢失）

### 管理员端流程

#### 方法一：使用 Python 脚本（推荐）

1. **安装 Python**
   - 确保系统已安装 Python 3.6+

2. **运行激活码生成器**
   ```bash
   cd "E:\ipa\Reloc-1.0.7 (1)\Reloc-1.0.7"
   python activation_generator.py
   ```

3. **生成激活码**
   - 交互式模式：直接运行脚本，按提示输入设备ID
   - 单个生成：`python activation_generator.py XXXX-XXXX-XXXX-XXXX`
   - 批量生成：`python activation_generator.py ID1 ID2 ID3 ...`

4. **发送激活码**
   - 将生成的激活码发送给用户

#### 方法二：使用在线工具（备选）

如果无法使用 Python，可以使用以下 JavaScript 代码在浏览器控制台生成：

```javascript
async function generateActivationCode(deviceId) {
    const SECRET_KEY = "DINGLOC_SECRET_KEY_2024";
    const cleanId = deviceId.replace(/-/g, '').replace(/ /g, '');
    
    // 还原完整UUID
    let uuid = cleanId.length === 16 ? cleanId + cleanId : cleanId;
    if (uuid.length === 32) {
        uuid = `${uuid.substr(0,8)}-${uuid.substr(8,4)}-${uuid.substr(12,4)}-${uuid.substr(16,4)}-${uuid.substr(20,12)}`;
    }
    
    // 生成HMAC-SHA256
    const encoder = new TextEncoder();
    const keyData = encoder.encode(SECRET_KEY);
    const inputData = encoder.encode(uuid + SECRET_KEY);
    
    const key = await crypto.subtle.importKey(
        'raw', keyData, { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']
    );
    
    const signature = await crypto.subtle.sign('HMAC', key, inputData);
    const hashArray = Array.from(new Uint8Array(signature));
    const hashHex = hashArray.map(b => b.toString(16).padStart(2, '0')).join('');
    
    // 取前16位并格式化
    const code = hashHex.substr(0, 16).toUpperCase();
    return `${code.substr(0,4)}-${code.substr(4,4)}-${code.substr(8,4)}-${code.substr(12,4)}`;
}

// 使用示例
generateActivationCode('XXXX-XXXX-XXXX-XXXX').then(code => console.log('激活码:', code));
```

## 技术细节

### 安全机制

1. **设备绑定**
   - 激活码与设备唯一ID绑定
   - 一个激活码只能在对应的设备上使用
   - 无法在其他设备上使用相同激活码

2. **持久化存储**
   - 激活状态保存在 iOS Keychain 中
   - 即使应用卸载重装，激活状态依然保留
   - 只有完全重置设备才会清除激活状态

3. **加密算法**
   - 使用 HMAC-SHA256 算法生成激活码
   - 密钥：`DINGLOC_SECRET_KEY_2024`
   - 激活码长度：16个字符（格式：XXXX-XXXX-XXXX-XXXX）

### 设备标识

- 应用使用 `UUID` 作为设备唯一标识
- UUID 生成后保存在 Keychain 中
- 格式：XXXX-XXXX-XXXX-XXXX（16位显示）

## 常见问题

### Q: 如果用户更换设备怎么办？
A: 新设备会有新的设备ID，需要重新获取激活码。

### Q: 如果用户卸载重装应用？
A: 激活状态保存在 Keychain 中，重装后依然有效，无需重新激活。

### Q: 如何重置某个设备的激活状态？
A: 目前需要用户完全重置设备，或者在应用内添加管理员重置功能。

### Q: 激活码有有效期吗？
A: 目前没有有效期限制，一次激活永久有效。

### Q: 密钥泄露怎么办？
A: 需要修改应用内和生成工具中的 `SECRET_KEY`，并重新发布应用。

## 修改密钥

如果需要更改密钥，需要同时修改两个地方：

1. **应用内**：`Reloc/Core/Swift/ActivationManager.swift`
   ```swift
   private let secretKey = "YOUR_NEW_SECRET_KEY"
   ```

2. **生成工具**：`activation_generator.py`
   ```python
   SECRET_KEY = "YOUR_NEW_SECRET_KEY"
   ```

**注意**：修改密钥后，之前生成的激活码将全部失效！

## 文件清单

- `Reloc/Core/Swift/DeviceIdentifier.swift` - 设备标识管理
- `Reloc/Core/Swift/ActivationManager.swift` - 激活码验证管理
- `Reloc/UI/ActivationView.swift` - 激活界面
- `Reloc/UI/RelocApp.swift` - 应用入口（已修改）
- `activation_generator.py` - 激活码生成工具
- `ACTIVATION_GUIDE.md` - 本使用说明

## 测试建议

1. **测试未激活状态**
   - 首次安装应用应显示激活界面
   
2. **测试激活流程**
   - 复制设备ID
   - 生成激活码
   - 输入激活码
   - 验证激活成功

3. **测试持久化**
   - 激活后关闭应用
   - 重新打开应用
   - 验证直接进入主界面

4. **测试错误激活码**
   - 输入错误的激活码
   - 验证显示错误提示

## 部署清单

在发布应用前，请确认：

- [ ] 已修改 `SECRET_KEY` 为自定义密钥
- [ ] 已测试激活流程
- [ ] 已测试持久化功能
- [ ] 已准备好激活码生成工具
- [ ] 已准备好用户使用说明

---

**版本**: 1.0.0  
**更新日期**: 2024年12月
