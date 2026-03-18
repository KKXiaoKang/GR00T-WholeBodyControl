# Boost-Python 库版本冲突修复说明

## 问题描述

运行 `python3 gear_sonic/scripts/run_sim_loop.py` 时出现以下错误：

```
ImportError: /lib/x86_64-linux-gnu/libboost_python38.so.1.71.0: undefined symbol: _Py_fopen
```

## 问题原因

这是一个 Python 版本与 Boost.Python 库不匹配的问题：

1. **虚拟环境使用 Python 3.10**，pinocchio 包已正确安装并包含 `libboost_python310.so.1.83.0`
2. **系统库路径中有 Python 3.8 版本的 Boost.Python** (`libboost_python38.so.1.71.0`)
3. 由于库搜索顺序问题，系统优先加载了 Python 3.8 版本的库，导致符号不兼容

## 解决方案

已修改虚拟环境的激活脚本 (`.venv_sim/bin/activate`)，在激活虚拟环境时自动设置 `LD_LIBRARY_PATH`，优先使用虚拟环境中的 `boost-python310` 库。

### 使用方法

1. **重新激活虚拟环境**（如果已经激活，需要先退出再重新激活）：
   ```bash
   deactivate  # 如果已经激活
   source .venv_sim/bin/activate
   ```

2. **运行脚本**：
   ```bash
   python3 gear_sonic/scripts/run_sim_loop.py
   ```

   或者使用提供的包装脚本：
   ```bash
   bash gear_sonic/scripts/run_sim_loop.sh
   ```

## 技术细节

修复在激活脚本中添加了以下逻辑：

1. 保存当前的 `LD_LIBRARY_PATH` 到 `_OLD_VIRTUAL_LD_LIBRARY_PATH`
2. 将虚拟环境中的 cmeel.prefix/lib 路径添加到 `LD_LIBRARY_PATH` 的最前面
3. 在 deactivate 时恢复原来的 `LD_LIBRARY_PATH`

这确保了动态链接器优先使用虚拟环境中的正确版本的 boost-python 库。

## 验证

可以通过以下命令验证修复是否生效：

```bash
source .venv_sim/bin/activate
python3 -c "import pinocchio as pin; print('Pinocchio imported successfully!')"
```

如果看到 "Pinocchio imported successfully!"，说明修复成功。
