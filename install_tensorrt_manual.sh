#!/bin/bash
# TensorRT 10.13.0 手动安装脚本（跳过samples包）
# 只安装编译所需的包

set -e

echo "=========================================="
echo "TensorRT 10.13.0 安装脚本（跳过samples）"
echo "=========================================="
echo ""

# 确保GPG密钥已安装
if [ ! -f "/usr/share/keyrings/nv-tensorrt-local-2052882F-keyring.gpg" ]; then
    echo "安装GPG密钥..."
    sudo cp /var/nv-tensorrt-local-repo-ubuntu2004-10.13.0-cuda-12.9/nv-tensorrt-local-2052882F-keyring.gpg /usr/share/keyrings/
    sudo apt-get update
fi

echo "正在安装 TensorRT 核心包（跳过samples）..."
echo ""

# 安装运行时库
echo "1. 安装运行时库..."
sudo apt-get install -y \
    libnvinfer10 \
    libnvinfer-plugin10 \
    libnvonnxparsers10 \
    libnvinfer-lean10 \
    libnvinfer-dispatch10 \
    libnvinfer-vc-plugin10 \
    libnvinfer-bin

# 安装开发库
echo ""
echo "2. 安装开发库..."
sudo apt-get install -y \
    libnvinfer-dev \
    libnvinfer-plugin-dev \
    libnvonnxparsers-dev \
    libnvinfer-lean-dev \
    libnvinfer-dispatch-dev \
    libnvinfer-vc-plugin-dev \
    libnvinfer-headers-dev

echo ""
echo "✅ TensorRT 核心包安装完成"
echo ""

# 验证安装
echo "=========================================="
echo "验证安装"
echo "=========================================="
echo ""

TENSORRT_INCLUDE=$(find /usr/include -name "NvInferVersion.h" 2>/dev/null | head -1)
if [ -n "$TENSORRT_INCLUDE" ]; then
    echo "📋 TensorRT 版本："
    cat "$TENSORRT_INCLUDE" | grep -E "NV_TENSORRT_(MAJOR|MINOR|PATCH)" | head -3
    echo ""
    echo "📋 安装位置："
    echo "  头文件: $(dirname "$TENSORRT_INCLUDE")"
    TENSORRT_LIB=$(find /usr/lib -name "libnvinfer.so*" 2>/dev/null | head -1)
    if [ -n "$TENSORRT_LIB" ]; then
        echo "  库文件: $(dirname "$TENSORRT_LIB")"
    fi
else
    echo "⚠️  未找到 TensorRT 头文件"
fi

echo ""
echo "=========================================="
echo "安装完成！"
echo "=========================================="
echo ""
echo "现在可以重新编译项目："
echo "  cd ~/GR00T-WholeBodyControl/gear_sonic_deploy"
echo "  rm -rf build"
echo "  bash deploy.sh sim --input-type keyboard"
echo ""
