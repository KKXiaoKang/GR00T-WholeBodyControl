#!/bin/bash
# TensorRT 10.13.0 安装脚本（使用 .deb 包）
# 从本地仓库包安装

set -e

DEB_FILE="/home/lab/GR00T-WholeBodyControl/nv-tensorrt-local-repo-ubuntu2004-10.13.0-cuda-12.9_1.0-1_amd64.deb"

echo "=========================================="
echo "TensorRT 10.13.0 安装脚本"
echo "=========================================="
echo ""

# 检查文件是否存在
if [ ! -f "$DEB_FILE" ]; then
    echo "❌ 错误: 找不到文件 $DEB_FILE"
    exit 1
fi

echo "📦 找到 TensorRT 本地仓库包: $DEB_FILE"
echo ""

# 步骤1: 安装本地仓库包
echo "步骤 1/4: 安装本地仓库包..."
sudo dpkg -i "$DEB_FILE"

if [ $? -ne 0 ]; then
    echo "❌ 安装本地仓库包失败"
    exit 1
fi

echo "✅ 本地仓库包安装成功"
echo ""

# 步骤2: 添加 GPG 密钥
echo "步骤 2/4: 添加 GPG 密钥..."
# 现代Ubuntu使用 /usr/share/keyrings/ 目录，使用keyring格式
if [ -f "/var/nv-tensorrt-local-repo-ubuntu2004-10.13.0-cuda-12.9/nv-tensorrt-local-2052882F-keyring.gpg" ]; then
    sudo cp /var/nv-tensorrt-local-repo-ubuntu2004-10.13.0-cuda-12.9/nv-tensorrt-local-2052882F-keyring.gpg /usr/share/keyrings/
    echo "✅ GPG 密钥已复制到 /usr/share/keyrings/"
elif [ -f "/var/nv-tensorrt-local-repo-ubuntu2004-10.13.0-cuda-12.9/2052882F.pub" ]; then
    # 如果只有pub文件，需要转换为keyring格式
    sudo gpg --no-default-keyring --keyring /usr/share/keyrings/nv-tensorrt-local-2052882F-keyring.gpg --import /var/nv-tensorrt-local-repo-ubuntu2004-10.13.0-cuda-12.9/2052882F.pub 2>/dev/null || {
        # 备用方法：使用dearmor
        sudo gpg --dearmor < /var/nv-tensorrt-local-repo-ubuntu2004-10.13.0-cuda-12.9/2052882F.pub | sudo tee /usr/share/keyrings/nv-tensorrt-local-2052882F-keyring.gpg > /dev/null
    }
    echo "✅ GPG 密钥已转换为keyring格式"
else
    echo "⚠️  未找到GPG密钥文件，尝试从Release.gpg导入..."
    if [ -f "/var/nv-tensorrt-local-repo-ubuntu2004-10.13.0-cuda-12.9/Release.gpg" ]; then
        sudo gpg --dearmor < /var/nv-tensorrt-local-repo-ubuntu2004-10.13.0-cuda-12.9/Release.gpg | sudo tee /usr/share/keyrings/nv-tensorrt-local-2052882F-keyring.gpg > /dev/null
        echo "✅ GPG 密钥已从Release.gpg导入"
    else
        echo "❌ 无法找到GPG密钥文件"
        exit 1
    fi
fi

# 清理之前错误放置的文件
sudo rm -f /etc/apt/trusted.gpg.d/nv-tensorrt.gpg 2>/dev/null

echo "✅ GPG 密钥处理完成"
echo ""

# 步骤3: 更新 apt 仓库
echo "步骤 3/4: 更新 apt 仓库..."
sudo apt-get update

if [ $? -ne 0 ]; then
    echo "❌ apt-get update 失败"
    exit 1
fi

echo "✅ apt 仓库更新成功"
echo ""

# 步骤4: 安装 TensorRT
echo "步骤 4/4: 安装 TensorRT 10.13.0..."
echo ""
echo "可用的 TensorRT 包："
apt-cache search tensorrt | grep -E "^tensorrt|^libnvinfer" | head -10
echo ""

# 安装主要包
echo "正在安装 TensorRT 核心包..."
sudo apt-get install -y tensorrt

if [ $? -ne 0 ]; then
    echo "❌ TensorRT 安装失败"
    exit 1
fi

# 安装开发包（如果需要）
echo ""
echo "是否安装 TensorRT 开发包？(y/n)"
read -r response
if [[ "$response" =~ ^([yY][eE][sS]|[yY])$ ]]; then
    sudo apt-get install -y libnvinfer-dev libnvinfer-plugin-dev libnvonnxparsers-dev libnvparsers-dev
    echo "✅ 开发包安装完成"
fi

# 安装 Python 包（如果需要）
echo ""
echo "是否安装 TensorRT Python 包？(y/n)"
read -r response
if [[ "$response" =~ ^([yY][eE][sS]|[yY])$ ]]; then
    sudo apt-get install -y python3-libnvinfer python3-libnvinfer-dev
    echo "✅ Python 包安装完成"
fi

echo ""
echo "=========================================="
echo "安装完成！"
echo "=========================================="
echo ""

# 查找安装位置
echo "📋 TensorRT 安装位置："
TENSORRT_INCLUDE=$(find /usr/include -name "NvInferVersion.h" 2>/dev/null | head -1)
if [ -n "$TENSORRT_INCLUDE" ]; then
    TENSORRT_DIR=$(dirname "$TENSORRT_INCLUDE")
    echo "  头文件: $TENSORRT_DIR"
    echo "  版本信息:"
    cat "$TENSORRT_INCLUDE" | grep -E "NV_TENSORRT_(MAJOR|MINOR|PATCH)" | head -3
else
    echo "  ⚠️  未找到头文件，可能安装位置不同"
fi

TENSORRT_LIB=$(find /usr/lib -name "libnvinfer.so*" 2>/dev/null | head -1)
if [ -n "$TENSORRT_LIB" ]; then
    TENSORRT_LIB_DIR=$(dirname "$TENSORRT_LIB")
    echo "  库文件: $TENSORRT_LIB_DIR"
    ls -lh "$TENSORRT_LIB_DIR"/libnvinfer.so* | head -3
fi

echo ""
echo "📋 设置环境变量（可选，如果CMake找不到TensorRT）："
echo ""
echo "如果 CMake 找不到 TensorRT，可以设置："
if [ -n "$TENSORRT_DIR" ]; then
    TENSORRT_ROOT=$(dirname "$TENSORRT_DIR")
    echo "  export TensorRT_ROOT=$TENSORRT_ROOT"
    echo "  添加到 ~/.zshrc:"
    echo "  echo 'export TensorRT_ROOT=$TENSORRT_ROOT' >> ~/.zshrc"
else
    echo "  export TensorRT_ROOT=/usr"
    echo "  添加到 ~/.zshrc:"
    echo "  echo 'export TensorRT_ROOT=/usr' >> ~/.zshrc"
fi

echo ""
echo "✅ 安装完成！现在可以重新编译项目："
echo "  cd ~/GR00T-WholeBodyControl/gear_sonic_deploy"
echo "  rm -rf build"
echo "  bash deploy.sh sim --input-type keyboard"
