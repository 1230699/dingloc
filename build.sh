#!/bin/bash
# Dingloc 自动编译脚本
# 在 Mac 上运行此脚本可自动编译应用

set -e

echo "=================================="
echo "  Dingloc 自动编译脚本"
echo "=================================="
echo ""

# 项目配置
PROJECT_NAME="Reloc"
SCHEME_NAME="Reloc"
CONFIGURATION="Release"
OUTPUT_DIR="./build"

# 检查是否在 Mac 上
if [[ "$OSTYPE" != "darwin"* ]]; then
    echo "❌ 错误：此脚本只能在 macOS 上运行"
    exit 1
fi

# 检查 Xcode 是否安装
if ! command -v xcodebuild &> /dev/null; then
    echo "❌ 错误：未找到 Xcode，请先安装 Xcode"
    exit 1
fi

echo "✓ 检查通过"
echo ""

# 清理旧的构建
echo "🧹 清理旧的构建文件..."
rm -rf "$OUTPUT_DIR"
mkdir -p "$OUTPUT_DIR"

# 如果使用 XcodeGen，先生成项目
if [ -f "project.yml" ]; then
    echo "📦 检测到 project.yml，使用 XcodeGen 生成项目..."
    if command -v xcodegen &> /dev/null; then
        xcodegen generate
        echo "✓ 项目文件已生成"
    else
        echo "⚠️  警告：未安装 XcodeGen，跳过项目生成"
        echo "   如果编译失败，请安装：brew install xcodegen"
    fi
    echo ""
fi

# 编译选项
echo "请选择编译目标："
echo "1) 模拟器（仅供测试，无法安装到真机）"
echo "2) 真机（生成 IPA，可安装到真机）"
echo ""
read -p "请输入选项 (1/2): " choice

case $choice in
    1)
        echo ""
        echo "🔨 正在编译模拟器版本..."
        xcodebuild -project "${PROJECT_NAME}.xcodeproj" \
                   -scheme "$SCHEME_NAME" \
                   -configuration "$CONFIGURATION" \
                   -sdk iphonesimulator \
                   -derivedDataPath "$OUTPUT_DIR/DerivedData" \
                   clean build

        echo ""
        echo "✅ 编译完成！"
        echo "📁 编译产物位置："
        find "$OUTPUT_DIR" -name "*.app" -type d
        ;;

    2)
        echo ""
        echo "🔨 正在编译真机版本..."

        # 编译
        xcodebuild -project "${PROJECT_NAME}.xcodeproj" \
                   -scheme "$SCHEME_NAME" \
                   -configuration "$CONFIGURATION" \
                   -sdk iphoneos \
                   -derivedDataPath "$OUTPUT_DIR/DerivedData" \
                   CODE_SIGN_IDENTITY="" \
                   CODE_SIGNING_REQUIRED=NO \
                   CODE_SIGNING_ALLOWED=NO \
                   clean build

        # 查找 .app 文件
        APP_PATH=$(find "$OUTPUT_DIR/DerivedData" -name "*.app" -type d | head -n 1)

        if [ -z "$APP_PATH" ]; then
            echo "❌ 错误：未找到编译产物"
            exit 1
        fi

        echo "✓ 编译完成"
        echo ""
        echo "📦 正在打包 IPA..."

        # 创建 Payload 目录
        PAYLOAD_DIR="$OUTPUT_DIR/Payload"
        mkdir -p "$PAYLOAD_DIR"

        # 复制 .app 到 Payload
        cp -r "$APP_PATH" "$PAYLOAD_DIR/"

        # 打包成 IPA
        IPA_NAME="Dingloc_unsigned.ipa"
        cd "$OUTPUT_DIR"
        zip -r "$IPA_NAME" Payload
        cd ..

        echo "✓ 打包完成"
        echo ""
        echo "✅ 构建成功！"
        echo ""
        echo "📁 IPA 文件位置："
        echo "   $OUTPUT_DIR/$IPA_NAME"
        echo ""
        echo "📝 说明："
        echo "   - 这是一个未签名的 IPA"
        echo "   - 需要使用 Sideloadly / AltStore 等工具签名后安装"
        echo "   - 或使用企业证书重新签名"
        ;;

    *)
        echo "❌ 无效的选项"
        exit 1
        ;;
esac

echo ""
echo "=================================="
echo "  编译完成"
echo "=================================="
