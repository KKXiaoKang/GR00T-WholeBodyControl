#!/bin/bash
# TensorRT 升级脚本：从 8.6.1.6 升级到 10.3.0
# 保持 CUDA 12.2 和驱动版本不变

set -e

echo "=========================================="
echo "TensorRT 升级脚本"
echo "从 8.6.1.6 升级到 10.3.0"
echo "=========================================="
echo ""

# 检查当前版本
echo "📋 检查当前 TensorRT 版本..."
if [ -f "/usr/local/cuda-12.2/targets/x86_64-linux/include/NvInferVersion.h" ]; then
    CURRENT_MAJOR=$(grep "NV_TENSORRT_MAJOR" /usr/local/cuda-12.2/targets/x86_64-linux/include/NvInferVersion.h | awk '{print $3}')
    CURRENT_MINOR=$(grep "NV_TENSORRT_MINOR" /usr/local/cuda-12.2/targets/x86_64-linux/include/NvInferVersion.h | awk '{print $3}')
    CURRENT_PATCH=$(grep "NV_TENSORRT_PATCH" /usr/local/cuda-12.2/targets/x86_64-linux/include/NvInferVersion.h | awk '{print $3}')
    CURRENT_BUILD=$(grep "NV_TENSORRT_BUILD" /usr/local/cuda-12.2/targets/x86_64-linux/include/NvInferVersion.h | awk '{print $3}')
    echo "当前版本: ${CURRENT_MAJOR}.${CURRENT_MINOR}.${CURRENT_PATCH}.${CURRENT_BUILD}"
else
    echo "❌ 未找到 TensorRT 安装"
    exit 1
fi

# 检查 CUDA 版本
echo ""
echo "📋 检查 CUDA 版本..."
if command -v nvcc &> /dev/null; then
    CUDA_VERSION=$(nvcc --version | grep "release" | awk '{print $5}' | cut -d',' -f1)
    echo "CUDA 版本: ${CUDA_VERSION}"
else
    echo "❌ 未找到 CUDA"
    exit 1
fi

# 检查驱动版本
echo ""
echo "📋 检查驱动版本..."
if command -v nvidia-smi &> /dev/null; then
    DRIVER_VERSION=$(nvidia-smi --query-gpu=driver_version --format=csv,noheader | head -1)
    echo "驱动版本: ${DRIVER_VERSION}"
else
    echo "❌ 未找到 NVIDIA 驱动"
    exit 1
fi

echo ""
echo "=========================================="
echo "升级步骤："
echo "=========================================="
echo ""
echo "1. 下载 TensorRT 10.3.0"
echo "   访问: https://developer.nvidia.com/tensorrt"
echo "   选择: TensorRT 10.3.0 for Linux x86_64 and CUDA 12.x"
echo "   或使用以下命令（如果已登录NVIDIA开发者账号）:"
echo ""
echo "   wget https://developer.nvidia.com/downloads/compute/machine-learning/tensorrt/secure/10.3.0/tars/TensorRT-10.3.0.Linux.x86_64-gnu.cuda-12.4.cudnn9.1.tar.gz"
echo ""
echo "2. 解压到独立目录（不覆盖CUDA安装）"
echo "   cd ~/Downloads"
echo "   tar -xzvf TensorRT-10.3.0.Linux.x86_64-gnu.cuda-12.4.cudnn9.1.tar.gz"
echo "   sudo mv TensorRT-10.3.0 /opt/TensorRT-10.3.0"
echo ""
echo "3. 设置环境变量（添加到 ~/.bashrc 或 ~/.zshrc）"
echo "   export TensorRT_ROOT=/opt/TensorRT-10.3.0"
echo "   export LD_LIBRARY_PATH=\$TensorRT_ROOT/lib:\$LD_LIBRARY_PATH"
echo "   export PATH=\$TensorRT_ROOT/bin:\$PATH"
echo ""
echo "4. 安装 Python 包（可选，如果需要 Python 接口）"
echo "   cd /opt/TensorRT-10.3.0/python"
echo "   pip install tensorrt-*-cp310-cp310-linux_x86_64.whl"
echo ""
echo "5. 重新编译项目"
echo "   cd ~/GR00T-WholeBodyControl/gear_sonic_deploy"
echo "   rm -rf build"
echo "   bash deploy.sh sim --input-type keyboard"
echo ""
echo "=========================================="
echo "注意事项："
echo "=========================================="
echo "1. 新版本安装在 /opt/TensorRT-10.3.0，不会覆盖 CUDA 12.2 中的旧版本"
echo "2. 通过环境变量 TensorRT_ROOT 指向新版本"
echo "3. CMake 会自动使用 TensorRT_ROOT 找到新版本"
echo "4. 如果遇到问题，可以删除 TensorRT_ROOT 环境变量回退到旧版本"
echo ""
echo "是否要继续？(y/n)"
read -r response
if [[ "$response" =~ ^([yY][eE][sS]|[yY])$ ]]; then
    echo ""
    echo "请按照上述步骤手动执行。"
    echo "完成后运行以下命令验证："
    echo "  cat /opt/TensorRT-10.3.0/include/NvInferVersion.h | grep NV_TENSORRT_MAJOR"
else
    echo "已取消。"
fi
