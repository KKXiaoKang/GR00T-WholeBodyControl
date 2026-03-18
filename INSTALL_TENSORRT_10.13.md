# TensorRT 10.13.0 安装指南（使用 .deb 包）

## 文件信息
- **文件**: `nv-tensorrt-local-repo-ubuntu2004-10.13.0-cuda-12.9_1.0-1_amd64.deb`
- **版本**: TensorRT 10.13.0
- **系统**: Ubuntu 20.04 ✅
- **CUDA**: 12.9（你的CUDA 12.2兼容）

## 快速安装（推荐）

### 方法1: 使用自动安装脚本
```bash
cd ~/GR00T-WholeBodyControl
./install_tensorrt_deb.sh
```

### 方法2: 手动安装步骤

#### 步骤1: 安装本地仓库包
```bash
cd ~/GR00T-WholeBodyControl
sudo dpkg -i nv-tensorrt-local-repo-ubuntu2004-10.13.0-cuda-12.9_1.0-1_amd64.deb
```

#### 步骤2: 添加 GPG 密钥
```bash
# 方法1: 复制公钥文件
sudo cp /var/nv-tensorrt-local-repo-ubuntu2004-10.13.0-cuda-12.9/2052882F.pub /etc/apt/trusted.gpg.d/nv-tensorrt.gpg

# 或者方法2: 使用gpg导入（如果方法1失败）
sudo gpg --dearmor < /var/nv-tensorrt-local-repo-ubuntu2004-10.13.0-cuda-12.9/Release.gpg | sudo tee /etc/apt/trusted.gpg.d/nv-tensorrt.gpg > /dev/null
```

#### 步骤3: 更新 apt 仓库
```bash
sudo apt-get update
```

#### 步骤4: 查看可用的 TensorRT 包
```bash
apt-cache search tensorrt | grep -E "^tensorrt|^libnvinfer"
```

#### 步骤5: 安装 TensorRT（必需包）
```bash
# 安装核心包（包含运行时库）
sudo apt-get install -y tensorrt

# 安装开发包（编译需要）
sudo apt-get install -y libnvinfer-dev libnvinfer-plugin-dev libnvonnxparsers-dev libnvparsers-dev
```

#### 步骤6: 安装 Python 包（可选）
```bash
sudo apt-get install -y python3-libnvinfer python3-libnvinfer-dev
```

## 验证安装

### 检查版本
```bash
# 查找头文件
find /usr/include -name "NvInferVersion.h" 2>/dev/null | xargs grep -E "NV_TENSORRT_(MAJOR|MINOR|PATCH)" | head -3

# 应该显示:
# #define NV_TENSORRT_MAJOR 10
# #define NV_TENSORRT_MINOR 13
# #define NV_TENSORRT_PATCH 0
```

### 检查库文件
```bash
find /usr/lib -name "libnvinfer.so*" 2>/dev/null | head -3
```

## 配置环境变量（如果需要）

如果 CMake 找不到 TensorRT，可以设置环境变量：

```bash
# 添加到 ~/.zshrc
echo 'export TensorRT_ROOT=/usr' >> ~/.zshrc
source ~/.zshrc
```

或者如果 TensorRT 安装在非标准位置：
```bash
# 查找实际安装位置
TENSORRT_INCLUDE=$(find /usr/include -name "NvInferVersion.h" 2>/dev/null | head -1)
TENSORRT_DIR=$(dirname "$TENSORRT_INCLUDE")
TENSORRT_ROOT=$(dirname "$TENSORRT_DIR")

echo "export TensorRT_ROOT=$TENSORRT_ROOT" >> ~/.zshrc
source ~/.zshrc
```

## 重新编译项目

```bash
cd ~/GR00T-WholeBodyControl/gear_sonic_deploy
rm -rf build
bash deploy.sh sim --input-type keyboard
```

## 注意事项

1. **CUDA 兼容性**: 这个包是为 CUDA 12.9 构建的，但你的 CUDA 12.2 应该兼容（TensorRT 通常向后兼容）
2. **不覆盖旧版本**: 新版本会安装在 `/usr`，不会覆盖 `/usr/local/cuda-12.2` 中的旧版本
3. **CMake 自动检测**: CMake 的 `FindTensorRT.cmake` 会自动在 `/usr` 中找到新版本
4. **如果遇到问题**: 可以设置 `TensorRT_ROOT=/usr` 环境变量强制指定路径

## 卸载（如果需要回退）

```bash
# 卸载 TensorRT 包
sudo apt-get remove --purge tensorrt libnvinfer-dev libnvinfer-plugin-dev libnvonnxparsers-dev libnvparsers-dev

# 移除本地仓库
sudo rm -rf /var/nv-tensorrt-local-repo-ubuntu2004-10.13.0-cuda-12.9
sudo rm /etc/apt/sources.list.d/nv-tensorrt-local-ubuntu2004-10.13.0-cuda-12.9.list
sudo rm /etc/apt/trusted.gpg.d/nv-tensorrt.gpg
sudo apt-get update
```
