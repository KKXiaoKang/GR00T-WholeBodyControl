#!/bin/bash
# TensorRT 10.13.0 安装脚本（修复版）
# GPG密钥问题已修复

set -e

echo "=========================================="
echo "TensorRT 10.13.0 安装脚本（修复版）"
echo "=========================================="
echo ""

# 步骤1: 确保GPG密钥正确安装
echo "步骤 1/4: 检查并安装 GPG 密钥..."
if [ ! -f "/usr/share/keyrings/nv-tensorrt-local-2052882F-keyring.gpg" ]; then
    if [ -f "/var/nv-tensorrt-local-repo-ubuntu2004-10.13.0-cuda-12.9/nv-tensorrt-local-2052882F-keyring.gpg" ]; then
        sudo cp /var/nv-tensorrt-local-repo-ubuntu2004-10.13.0-cuda-12.9/nv-tensorrt-local-2052882F-keyring.gpg /usr/share/keyrings/
        echo "✅ GPG 密钥已安装"
    else
        echo "❌ 找不到GPG密钥文件"
        exit 1
    fi
else
    echo "✅ GPG 密钥已存在"
fi

# 清理可能存在的错误密钥文件
sudo rm -f /etc/apt/trusted.gpg.d/nv-tensorrt.gpg 2>/dev/null

echo ""

# 步骤2: 更新 apt 仓库
echo "步骤 2/4: 更新 apt 仓库..."
sudo apt-get update

if [ $? -ne 0 ]; then
    echo "❌ apt-get update 失败，请检查GPG密钥配置"
    exit 1
fi

echo "✅ apt 仓库更新成功"
echo ""

# 步骤3: 查看可用的 TensorRT 包
echo "步骤 3/4: 查看可用的 TensorRT 包..."
echo ""
apt-cache search tensorrt | grep -E "^tensorrt|^libnvinfer" | head -10
echo ""

# 步骤4: 安装 TensorRT
echo "步骤 4/4: 安装 TensorRT 10.13.0..."
echo ""
echo "正在安装 TensorRT 核心包和开发包..."
sudo apt-get install -y tensorrt libnvinfer-dev libnvinfer-plugin-dev libnvonnxparsers-dev libnvparsers-dev

if [ $? -ne 0 ]; then
    echo "❌ TensorRT 安装失败"
    exit 1
fi

echo "✅ TensorRT 安装成功"
echo ""

# 验证安装
echo "=========================================="
echo "验证安装"
echo "=========================================="
echo ""

# 查找安装位置
TENSORRT_INCLUDE=$(find /usr/include -name "NvInferVersion.h" 2>/dev/null | head -1)
if [ -n "$TENSORRT_INCLUDE" ]; then
    TENSORRT_DIR=$(dirname "$TENSORRT_INCLUDE")
    echo "📋 TensorRT 安装位置："
    echo "  头文件: $TENSORRT_DIR"
    echo "  版本信息:"
    cat "$TENSORRT_INCLUDE" | grep -E "NV_TENSORRT_(MAJOR|MINOR|PATCH)" | head -3
else
    echo "⚠️  未找到头文件，尝试其他位置..."
    find /usr -name "NvInferVersion.h" 2>/dev/null | head -1 | xargs grep -E "NV_TENSORRT_(MAJOR|MINOR|PATCH)" | head -3
fi

TENSORRT_LIB=$(find /usr/lib -name "libnvinfer.so*" 2>/dev/null | head -1)
if [ -n "$TENSORRT_LIB" ]; then
    TENSORRT_LIB_DIR=$(dirname "$TENSORRT_LIB")
    echo "  库文件: $TENSORRT_LIB_DIR"
    ls -lh "$TENSORRT_LIB_DIR"/libnvinfer.so* | head -3
fi

echo ""
echo "=========================================="
echo "安装完成！"
echo "=========================================="
echo ""
echo "✅ TensorRT 10.13.0 已成功安装"
echo ""
echo "现在可以重新编译项目："
echo "  cd ~/GR00T-WholeBodyControl/gear_sonic_deploy"
echo "  rm -rf build"
echo "  bash deploy.sh sim --input-type keyboard"
echo ""
