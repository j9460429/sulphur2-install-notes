#!/bin/bash
# Sulphur 2 一鍵安裝腳本（Git Bash）
# 假設 ComfyUI 在 C:/ComfyUI/ComfyUI/

set -e

COMFYUI="${COMFYUI:-C:/ComfyUI/ComfyUI}"
EMBEDED_PY="C:/ComfyUI/python_embeded/python.exe"
FORK_USER="${FORK_USER:-j9460429}"

echo "═══════════════════════════════════════════"
echo "Sulphur 2 安裝腳本"
echo "═══════════════════════════════════════════"
echo "ComfyUI: $COMFYUI"
echo "GitHub fork user: $FORK_USER"
echo ""

# 預檢
if [ ! -d "$COMFYUI" ]; then
  echo "✗ 找不到 ComfyUI: $COMFYUI"
  echo "  改用環境變數：COMFYUI=/your/path bash install_sulphur2.sh"
  exit 1
fi

if [ ! -f "$EMBEDED_PY" ]; then
  echo "⚠ 找不到內嵌 Python: $EMBEDED_PY"
  echo "  將使用系統 python（可能不相容）"
  EMBEDED_PY="python"
fi

# VRAM 檢查
VRAM_MB=$(nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits 2>/dev/null | head -1)
if [ -n "$VRAM_MB" ]; then
  echo "GPU VRAM: ${VRAM_MB} MB"
  if [ "$VRAM_MB" -lt 16000 ]; then
    echo ""
    echo "⚠ 警告：VRAM < 16GB，Sulphur 2 跑起來會很慢或 OOM。"
    read -p "  仍要繼續？(y/N) " confirm
    [[ "$confirm" =~ ^[Yy]$ ]] || exit 1
  fi
fi

# Step 1: Custom Node
echo ""
echo "Step 1/4: Clone custom node..."
cd "$COMFYUI/custom_nodes"
if [ -d "ComfyUI_LTX2_SM" ]; then
  echo "  ✓ ComfyUI_LTX2_SM 已存在，跳過 clone"
else
  git clone "https://github.com/${FORK_USER}/ComfyUI_LTX2_SM.git"
fi

# Step 2: pip install
echo ""
echo "Step 2/4: 安裝 Python 依賴..."
cd "$COMFYUI/custom_nodes/ComfyUI_LTX2_SM"
"$EMBEDED_PY" -m pip install -r requirements.txt

# Step 3: 建立資料夾
echo ""
echo "Step 3/4: 建立模型資料夾..."
mkdir -p "$COMFYUI/models/gguf"
mkdir -p "$COMFYUI/models/loras"
mkdir -p "$COMFYUI/models/vae"
mkdir -p "$COMFYUI/models/text_encoders"
mkdir -p "$COMFYUI/models/Sulphur/promptenhancer"

# Step 4: 下載模型（依 VRAM 自動選量化）
echo ""
echo "Step 4/4: 下載模型..."

# 依 VRAM 選量化等級
if [ -n "$VRAM_MB" ] && [ "$VRAM_MB" -ge 24000 ]; then
  QUANT="Q8_0"
elif [ -n "$VRAM_MB" ] && [ "$VRAM_MB" -ge 16000 ]; then
  QUANT="Q6_K"
elif [ -n "$VRAM_MB" ] && [ "$VRAM_MB" -ge 12000 ]; then
  QUANT="Q4_K_S"
else
  QUANT="Q3_K_S"
fi
echo "  選用量化等級：$QUANT"

GGUF_URL="https://huggingface.co/vantagewithai/Sulphur-2-Base-GGUF/resolve/main/sulphur_distil-${QUANT}.gguf"
GGUF_DEST="$COMFYUI/models/gguf/sulphur_distil-${QUANT}.gguf"

if [ -f "$GGUF_DEST" ]; then
  echo "  ✓ Main model 已存在，跳過"
else
  echo "  下載 main model..."
  curl -L -o "$GGUF_DEST" "$GGUF_URL"
fi

LORA_DEST="$COMFYUI/models/loras/sulphur_distil_lora.safetensors"
if [ -f "$LORA_DEST" ]; then
  echo "  ✓ Distill LoRA 已存在，跳過"
else
  echo "  下載 distill LoRA..."
  curl -L -o "$LORA_DEST" \
    "https://huggingface.co/SulphurAI/Sulphur-2-base/resolve/main/sulphur_distil_lora.safetensors"
fi

VAE_DEST="$COMFYUI/models/vae/ltx_2.3_vae.safetensors"
if [ -f "$VAE_DEST" ]; then
  echo "  ✓ VAE 已存在，跳過"
else
  echo "  下載 VAE..."
  curl -L -o "$VAE_DEST" \
    "https://huggingface.co/Lightricks/LTX-Video-2.3/resolve/main/vae.safetensors"
fi

T5_DEST="$COMFYUI/models/text_encoders/ltx_2.3_t5.safetensors"
if [ -f "$T5_DEST" ]; then
  echo "  ✓ T5 已存在，跳過"
else
  echo "  下載 T5 text encoder..."
  curl -L -o "$T5_DEST" \
    "https://huggingface.co/Lightricks/LTX-Video-2.3/resolve/main/text_encoder.safetensors"
fi

echo ""
echo "═══════════════════════════════════════════"
echo "✓ 安裝完成！"
echo "═══════════════════════════════════════════"
echo ""
echo "下一步："
echo "1. 重啟 ComfyUI（關掉 console window 後重開）"
echo "2. 載入 workflows/sulphur2_t2v_smoke_test.json 測試"
echo ""
echo "如果用 16GB 以下 VRAM，記得先設大 Windows pagefile：見 README.md"
