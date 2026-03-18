# TensorRT 升级指南：从 8.6.1.6 升级到 10.3.0

## 当前状态
- **TensorRT版本**: 8.6.1.6（已确认，位于 `/usr/local/cuda-12.2/targets/x86_64-linux/`）
- **CUDA版本**: 12.2
- **驱动版本**: 535.183.01
- **问题**: TensorRT 8.6不支持Einsum操作中的ellipsis（`...`），导致planner模型无法转换

## 错误信息
```
ERROR: [einsumLayer.cpp::validateEquation::63] Error Code 3: Internal Error 
((Unnamed Layer* 8665) [Einsum]: ellipsis is not permitted in Einsum equation)
```

## TensorRT 10.3.0 兼容性
- **CUDA要求**: CUDA 12.0+ (你的CUDA 12.2满足要求) ✅
- **驱动要求**: 535.54.03+ (你的535.183.01满足要求) ✅
- **支持**: Einsum ellipsis操作 ✅
- **注意**: TensorRT 10.3.0 是当前稳定版本，10.13可能是指10.3.0的误写

## 升级步骤

### 方法1: 使用NVIDIA官方安装包（推荐，不覆盖CUDA安装）

1. **下载TensorRT 10.3.0 (对应CUDA 12.x)**
   ```bash
   # 访问 NVIDIA Developer 网站下载（需要登录）
   # https://developer.nvidia.com/tensorrt
   # 选择: TensorRT 10.3.0 for Linux x86_64 and CUDA 12.x
   # 或直接下载链接（如果已登录）:
   # wget https://developer.nvidia.com/downloads/compute/machine-learning/tensorrt/secure/10.3.0/tars/TensorRT-10.3.0.Linux.x86_64-gnu.cuda-12.4.cudnn9.1.tar.gz
   ```

2. **解压到独立目录（不覆盖CUDA 12.2中的旧版本）**
   ```bash
   cd ~/Downloads  # 或你的下载目录
   tar -xzvf TensorRT-10.3.0.Linux.x86_64-gnu.cuda-12.4.cudnn9.1.tar.gz
   sudo mv TensorRT-10.3.0 /opt/TensorRT-10.3.0
   ```

3. **设置环境变量（添加到 ~/.bashrc 或 ~/.zshrc）**
   ```bash
   # 添加到 ~/.bashrc 或 ~/.zshrc
   export TensorRT_ROOT=/opt/TensorRT-10.3.0
   export LD_LIBRARY_PATH=$TensorRT_ROOT/lib:$LD_LIBRARY_PATH
   export PATH=$TensorRT_ROOT/bin:$PATH
   
   # 重新加载配置
   source ~/.bashrc  # 或 source ~/.zshrc
   ```

4. **安装Python包（如果需要）**
   ```bash
   cd /opt/TensorRT-10.3.0/python
   pip install tensorrt-*-cp310-cp310-linux_x86_64.whl  # 根据你的Python版本选择
   ```

5. **验证安装**
   ```bash
   cat /opt/TensorRT-10.3.0/include/NvInferVersion.h | grep NV_TENSORRT_MAJOR
   # 应该显示: #define NV_TENSORRT_MAJOR 10
   ```

### 方法2: 使用pip安装（简单但可能版本不匹配）

```bash
pip install --upgrade tensorrt
```

### 方法3: 使用conda（如果使用conda环境）

```bash
conda install -c nvidia tensorrt
```

## 验证安装

1. **检查版本**
   ```bash
   # C++方式
   cat /opt/TensorRT-10.3.0/include/NvInferVersion.h | grep NV_TENSORRT_MAJOR
   # 应该显示: #define NV_TENSORRT_MAJOR 10
   
   # Python方式（如果安装了Python包）
   python3 -c "import tensorrt; print(tensorrt.__version__)"
   ```

2. **检查CMake是否能找到新版本**
   ```bash
   cd ~/GR00T-WholeBodyControl/gear_sonic_deploy
   rm -rf build
   mkdir build && cd build
   cmake .. 2>&1 | grep -i tensorrt
   # 应该显示找到 TensorRT 10.3.0
   ```

3. **重新编译项目**
   ```bash
   cd ~/GR00T-WholeBodyControl/gear_sonic_deploy
   rm -rf build
   bash deploy.sh sim --input-type keyboard
   ```

## 注意事项

1. **保持CUDA版本不变**: TensorRT 10.3.0支持CUDA 12.x，你的CUDA 12.2完全兼容 ✅
2. **不需要更新驱动**: 你的驱动版本535.183.01已经满足要求 ✅
3. **不覆盖旧版本**: 新版本安装在 `/opt/TensorRT-10.3.0`，不会影响 `/usr/local/cuda-12.2` 中的旧版本
4. **CMake配置**: 通过`TensorRT_ROOT`环境变量，CMake会自动找到新版本，优先于系统路径
5. **回退简单**: 如果遇到问题，只需取消设置`TensorRT_ROOT`环境变量即可回退到旧版本

## 如果遇到问题

1. **检查CMake是否找到新版本**
   ```bash
   cd ~/GR00T-WholeBodyControl/gear_sonic_deploy
   rm -rf build
   mkdir build && cd build
   cmake .. 2>&1 | grep -i tensorrt
   ```

2. **手动指定TensorRT路径**
   在CMakeLists.txt或命令行中：
   ```bash
   cmake -DTensorRT_ROOT=/path/to/TensorRT-10.3.0 ..
   ```

3. **检查库路径**
   ```bash
   ldconfig -p | grep nvinfer
   ```

## 回退方案

如果升级后出现问题，可以：
1. 恢复`LD_LIBRARY_PATH`到旧版本
2. 或者使用Docker容器隔离不同版本的TensorRT
