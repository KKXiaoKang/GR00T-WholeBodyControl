#!/usr/bin/env bash
# TensorRT 本地仓库 (.deb) 安装脚本（非交互 / 可重复运行）
#
# 用法：
#   bash install_tensorrt_local_repo.sh \
#     --deb /home/lab/GR00T-WholeBodyControl/nv-tensorrt-local-repo-ubuntu2004-8.6.1-cuda-12.0_1.0-1_amd64.deb \
#     --prefer-version 8.6.1.6-1+cuda12.0
#
# 说明：
# - 该脚本会把本地 repo 注册到 apt，然后 **强制安装指定版本**（默认 8.6.1.6-1+cuda12.0）。
# - 如果系统已安装 TensorRT 10.x，会先卸载再安装 8.x，避免头文件/库混用。
# - 会把 TensorRT_ROOT 写入 ~/.zshrc（你当前 shell 是 zsh）。

set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

DEB_PATH_DEFAULT="/home/lab/GR00T-WholeBodyControl/nv-tensorrt-local-repo-ubuntu2004-8.6.1-cuda-12.0_1.0-1_amd64.deb"
PREFER_VER_DEFAULT="8.6.1.6-1+cuda12.0"

DEB_PATH="$DEB_PATH_DEFAULT"
PREFER_VER="$PREFER_VER_DEFAULT"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --deb)
      DEB_PATH="${2:-}"; shift 2;;
    --prefer-version)
      PREFER_VER="${2:-}"; shift 2;;
    -h|--help)
      sed -n '1,40p' "$0"
      exit 0;;
    *)
      echo "❌ 未知参数: $1" >&2
      exit 2;;
  esac
done

if [[ ! -f "$DEB_PATH" ]]; then
  echo "❌ 找不到本地 repo deb: $DEB_PATH" >&2
  exit 1
fi

echo "=========================================="
echo "TensorRT 本地仓库安装（目标版本：$PREFER_VER）"
echo "=========================================="
echo ""
echo "📦 使用本地 repo deb: $DEB_PATH"

echo ""
echo "### 1) 注册本地 apt 仓库"
sudo dpkg -i "$DEB_PATH"

repo_dir="$(dpkg-deb -f "$DEB_PATH" Package 2>/dev/null | awk '{print $1}' || true)"
if [[ -n "$repo_dir" ]]; then
  # 实际目录名是 /var/nv-tensorrt-local-repo-...，这里按文件系统存在性兜底
  repo_dir="$(ls -d /var/nv-tensorrt-local-repo-ubuntu2004-8.6.1-cuda-12.0* 2>/dev/null | head -n 1 || true)"
fi

if [[ -z "$repo_dir" || ! -d "$repo_dir" ]]; then
  repo_dir="$(ls -d /var/nv-tensorrt-local-repo-ubuntu2004-* 2>/dev/null | tail -n 1 || true)"
fi

echo "🔍 repo 目录: ${repo_dir:-<unknown>}"

echo ""
echo "### 2) 安装 keyring（如果存在）"
if [[ -n "${repo_dir:-}" ]] && ls "$repo_dir"/*keyring.gpg >/dev/null 2>&1; then
  sudo cp "$repo_dir"/*keyring.gpg /usr/share/keyrings/
  echo "✅ keyring 已复制到 /usr/share/keyrings/"
else
  echo "⚠️  未找到 *keyring.gpg（如果 apt update 报 GPG 错误，请手动检查 $repo_dir）"
fi

echo ""
echo "### 3) apt update"
sudo apt-get update

echo ""
echo "### 4) 创建 apt pin：优先安装 TensorRT $PREFER_VER"
PIN_FILE="/etc/apt/preferences.d/nvidia-tensorrt-local-pin"
sudo tee "$PIN_FILE" >/dev/null <<EOF
Package: tensorrt tensorrt-dev tensorrt-libs libnvinfer* libnvonnxparsers* libnvparsers* graphsurgeon* onnx-graphsurgeon uff-converter-tf python3-libnvinfer*
Pin: version $PREFER_VER
Pin-Priority: 1001
EOF
echo "✅ 已写入: $PIN_FILE"

echo ""
echo "### 5) 卸载已安装的 TensorRT 10.x（如果有）"
sudo apt-get remove -y --purge \
  libnvinfer10 libnvinfer-plugin10 libnvonnxparsers10 \
  libnvinfer-dev libnvinfer-plugin-dev libnvonnxparsers-dev libnvparsers-dev \
  libnvinfer-headers-dev libnvinfer-headers-plugin-dev \
  tensorrt tensorrt-dev tensorrt-libs || true

echo ""
echo "### 6) 安装 TensorRT 8.6.1（固定版本）"
sudo apt-get install -y --allow-downgrades \
  "tensorrt=${PREFER_VER}" \
  "tensorrt-libs=${PREFER_VER}" \
  "tensorrt-dev=${PREFER_VER}" \
  "libnvinfer-bin=${PREFER_VER}" \
  "libnvinfer8=${PREFER_VER}" \
  "libnvinfer-plugin8=${PREFER_VER}" \
  "libnvonnxparsers8=${PREFER_VER}" \
  "libnvparsers8=${PREFER_VER}" \
  "libnvinfer-dev=${PREFER_VER}" \
  "libnvinfer-plugin-dev=${PREFER_VER}" \
  "libnvonnxparsers-dev=${PREFER_VER}" \
  "libnvparsers-dev=${PREFER_VER}"

echo ""
echo "### 7) 更新 shell 环境（zsh）"
ZSHRC="$HOME/.zshrc"
mkdir -p "$(dirname "$ZSHRC")"
touch "$ZSHRC"

{
  echo ""
  echo "# >>> GR00T TensorRT (auto-managed) >>>"
  echo "export TensorRT_ROOT=/usr"
  echo "export LD_LIBRARY_PATH=/usr/lib/x86_64-linux-gnu:\\$LD_LIBRARY_PATH"
  echo "# <<< GR00T TensorRT (auto-managed) <<<"
} >> "$ZSHRC"

echo "✅ 已追加到 $ZSHRC：TensorRT_ROOT 与 LD_LIBRARY_PATH"
echo "⚠️  提示：请执行一次 'source ~/.zshrc' 或重新打开终端使其生效"

echo ""
echo "### 8) 验证安装"
echo "# dpkg:"
dpkg -l | grep -E '^(ii|hi)\s+(tensorrt|libnvinfer8|libnvinfer10|libnvonnxparsers|libnvparsers|libnvinfer-dev)' || true
echo ""
echo "# /usr/include/.../NvInferVersion.h:"
if [[ -f /usr/include/x86_64-linux-gnu/NvInferVersion.h ]]; then
  grep -E 'NV_TENSORRT_(MAJOR|MINOR|PATCH|BUILD)' /usr/include/x86_64-linux-gnu/NvInferVersion.h | head -n 4 || true
else
  echo "⚠️  未找到 /usr/include/x86_64-linux-gnu/NvInferVersion.h"
fi
echo ""
echo "# libnvinfer.so:"
ls -l /usr/lib/x86_64-linux-gnu/libnvinfer.so* 2>/dev/null | head -n 20 || true

echo ""
echo "✅ 完成：TensorRT 已按指定版本安装。"

