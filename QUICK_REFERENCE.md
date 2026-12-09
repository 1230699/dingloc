# 激活码快速生成参考

## 快速生成命令

```bash
# 进入项目目录
cd "E:\ipa\Reloc-1.0.7 (1)\Reloc-1.0.7"

# 单个生成（推荐）
python activation_generator.py XXXX-XXXX-XXXX-XXXX

# 交互式生成
python activation_generator.py

# 批量生成
python activation_generator.py ID1 ID2 ID3
```

## 示例

### 输入
```
设备ID: A1B2-C3D4-E5F6-G7H8
```

### 输出
```
激活码: 42F7-7C49-052C-AF53
```

## 生成测试激活码

如果你想现在就测试，可以运行：

```bash
cd "E:\ipa\Reloc-1.0.7 (1)\Reloc-1.0.7"
python activation_generator.py TEST-1234-5678-9ABC
```

这会生成一个测试用的激活码。

## 注意事项

⚠️ **密钥安全**
- 当前密钥：`DINGLOC_SECRET_KEY_2024`
- 建议在正式发布前修改为自定义密钥
- 修改位置：
  - `Reloc/Core/Swift/ActivationManager.swift` (第12行)
  - `activation_generator.py` (第18行)

⚠️ **激活码特性**
- 每个设备ID对应唯一的激活码
- 激活码只能在对应设备上使用
- 激活后永久有效（除非重置设备）

## 故障排除

### Python 未安装
下载安装：https://www.python.org/downloads/

### 编码问题
如果看到乱码，可以使用：
```bash
chcp 65001
python activation_generator.py
```

### 验证算法一致性
可以用同一个设备ID多次生成，应该得到相同的激活码。
