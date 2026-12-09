#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Dingloc 激活码生成工具
用于根据设备ID生成激活码

使用方法：
    python activation_generator.py

或者直接运行生成单个激活码：
    python activation_generator.py XXXX-XXXX-XXXX-XXXX
"""

import hashlib
import hmac
import sys

# 密钥 - 必须与应用内的密钥保持一致
SECRET_KEY = "DINGLOC_SECRET_KEY_2024"


def generate_activation_code(device_id: str) -> str:
    """
    根据设备ID生成激活码

    Args:
        device_id: 设备唯一标识（格式：XXXX-XXXX-XXXX-XXXX）

    Returns:
        激活码（格式：XXXX-XXXX-XXXX-XXXX）
    """
    # 移除连字符，获取原始UUID
    clean_id = device_id.replace("-", "").replace(" ", "")

    # 还原完整UUID格式（添加连字符）
    if len(clean_id) == 16:
        # 16位格式，补充为32位
        uuid = f"{clean_id}{clean_id}"
    elif len(clean_id) == 32:
        uuid = clean_id
    else:
        # 假设已经是完整UUID格式
        uuid = clean_id

    # 格式化为标准UUID格式
    if len(uuid) == 32:
        uuid = f"{uuid[:8]}-{uuid[8:12]}-{uuid[12:16]}-{uuid[16:20]}-{uuid[20:32]}"

    # 生成HMAC-SHA256签名
    input_data = uuid + SECRET_KEY
    signature = hmac.new(
        SECRET_KEY.encode('utf-8'),
        input_data.encode('utf-8'),
        hashlib.sha256
    ).hexdigest()

    # 取前16位
    code = signature[:16].upper()

    # 格式化为 XXXX-XXXX-XXXX-XXXX
    formatted_code = f"{code[0:4]}-{code[4:8]}-{code[8:12]}-{code[12:16]}"

    return formatted_code


def format_device_id(device_id: str) -> str:
    """格式化设备ID显示"""
    clean_id = device_id.replace("-", "").replace(" ", "").upper()
    return f"{clean_id[0:4]}-{clean_id[4:8]}-{clean_id[8:12]}-{clean_id[12:16]}"


def interactive_mode():
    """交互式模式"""
    print("=" * 60)
    print("          Dingloc 激活码生成工具")
    print("=" * 60)
    print()

    while True:
        print("请输入设备ID（格式：XXXX-XXXX-XXXX-XXXX）")
        print("或输入 'q' 退出")
        print("-" * 60)

        device_id = input("设备ID: ").strip()

        if device_id.lower() == 'q':
            print("\n再见！")
            break

        if not device_id:
            print("❌ 设备ID不能为空\n")
            continue

        try:
            # 生成激活码
            activation_code = generate_activation_code(device_id)
            formatted_id = format_device_id(device_id)

            print()
            print("=" * 60)
            print("✅ 激活码生成成功！")
            print("=" * 60)
            print(f"设备ID:   {formatted_id}")
            print(f"激活码:   {activation_code}")
            print("=" * 60)
            print()

        except Exception as e:
            print(f"❌ 生成失败: {e}\n")


def batch_mode(device_ids: list):
    """批量生成模式"""
    print("=" * 60)
    print("          Dingloc 激活码批量生成")
    print("=" * 60)
    print()

    results = []
    for device_id in device_ids:
        try:
            activation_code = generate_activation_code(device_id)
            formatted_id = format_device_id(device_id)
            results.append((formatted_id, activation_code))
        except Exception as e:
            print(f"❌ 设备ID {device_id} 生成失败: {e}")

    if results:
        print(f"{'设备ID':<20} | {'激活码':<20}")
        print("-" * 60)
        for device_id, code in results:
            print(f"{device_id:<20} | {code:<20}")
        print("=" * 60)
        print(f"共生成 {len(results)} 个激活码")


def main():
    if len(sys.argv) > 1:
        # 命令行参数模式
        if sys.argv[1] in ['-h', '--help']:
            print(__doc__)
            return

        # 批量生成
        device_ids = sys.argv[1:]
        batch_mode(device_ids)
    else:
        # 交互式模式
        interactive_mode()


if __name__ == "__main__":
    main()
