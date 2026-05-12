# Sulphur 2 模型檔案清單

所有檔案 HF 直接下載 URL + ComfyUI 放置位置。

---

## 必要檔案

### 1. Sulphur 2 Main Model（GGUF 量化版）

| 量化等級 | 檔名 | 大小 | VRAM 需求 | 推薦給 |
|---------|------|------|----------|--------|
| Q8_0 | `sulphur_distil-Q8_0.gguf` | ~22GB | 24GB+ | 4090/5090 |
| **Q6_K** | `sulphur_distil-Q6_K.gguf` | **~18GB** | **16-24GB** | **4080/4090** ⭐ |
| Q5_K_M | `sulphur_distil-Q5_K_M.gguf` | ~15GB | 16GB | 4070 Ti |
| Q4_K_S | `sulphur_distil-Q4_K_S.gguf` | ~12GB | 12-16GB | 4070 |
| Q3_K_S | `sulphur_distil-Q3_K_S.gguf` | ~9GB | 8-12GB | 3060 / 5060 Ti |

**下載 URL（替換 FILENAME）：**
```
https://huggingface.co/vantagewithai/Sulphur-2-Base-GGUF/resolve/main/FILENAME
```

**放置位置：**
```
C:/ComfyUI/ComfyUI/models/gguf/
```

⚠️ 重要：放 `models/gguf/`，不是 `models/unet/` 或 `models/diffusion_models/`，不然 dropdown 找不到。

---

### 2. Distill LoRA（加速生成）

```
URL: https://huggingface.co/SulphurAI/Sulphur-2-base/resolve/main/sulphur_distil_lora.safetensors
放在: C:/ComfyUI/ComfyUI/models/loras/
```

**注意：** LoRA 跟 distil 完整模型**二擇一**，不要同時用。

---

### 3. LTX 2.3 VAE

```
URL: https://huggingface.co/Lightricks/LTX-Video-2.3/resolve/main/vae.safetensors
放在: C:/ComfyUI/ComfyUI/models/vae/
重新命名: ltx_2.3_vae.safetensors
```

---

### 4. Text Encoder（T5）

```
URL: https://huggingface.co/Lightricks/LTX-Video-2.3/resolve/main/text_encoder.safetensors
放在: C:/ComfyUI/ComfyUI/models/text_encoders/
重新命名: ltx_2.3_t5.safetensors
```

---

## 選用檔案

### 5. Prompt Enhancer（純 CPU，不吃 VRAM）

讓 prompt 自動改寫成更詳細的版本。

```
建立資料夾: C:/ComfyUI/ComfyUI/models/Sulphur/promptenhancer/

下載這兩個檔案進去：
- prompt_enhancer.gguf (Qwen 2.5 7B 基底, ~5GB)
- mmproj.gguf (~700MB)

URL: https://huggingface.co/SulphurAI/Sulphur-2-base/tree/main/prompt_enhancer
```

---

## 一鍵下載清單（用 wget / curl）

```bash
# 設定 ComfyUI 根目錄
COMFYUI=C:/ComfyUI/ComfyUI

# Main model (Q6_K — 給 16-24GB VRAM 卡)
mkdir -p $COMFYUI/models/gguf
wget -O $COMFYUI/models/gguf/sulphur_distil-Q6_K.gguf \
  https://huggingface.co/vantagewithai/Sulphur-2-Base-GGUF/resolve/main/sulphur_distil-Q6_K.gguf

# Distill LoRA
mkdir -p $COMFYUI/models/loras
wget -O $COMFYUI/models/loras/sulphur_distil_lora.safetensors \
  https://huggingface.co/SulphurAI/Sulphur-2-base/resolve/main/sulphur_distil_lora.safetensors

# VAE
wget -O $COMFYUI/models/vae/ltx_2.3_vae.safetensors \
  https://huggingface.co/Lightricks/LTX-Video-2.3/resolve/main/vae.safetensors

# Text Encoder
mkdir -p $COMFYUI/models/text_encoders
wget -O $COMFYUI/models/text_encoders/ltx_2.3_t5.safetensors \
  https://huggingface.co/Lightricks/LTX-Video-2.3/resolve/main/text_encoder.safetensors
```

⚠️ HuggingFace 部分大檔需要 `huggingface-cli login` 認證才能下。如果 wget 失敗：

```bash
pip install huggingface_hub
huggingface-cli login  # 輸入 HF token
huggingface-cli download vantagewithai/Sulphur-2-Base-GGUF sulphur_distil-Q6_K.gguf \
  --local-dir C:/ComfyUI/ComfyUI/models/gguf/
```

---

## 檔案大小總覽

| 配置 | 總大小 |
|------|--------|
| 最小（Q3 + LoRA + VAE + T5） | ~15GB |
| 標準（Q6 + LoRA + VAE + T5） | ~25GB |
| 完整（Q8 + LoRA + VAE + T5 + Enhancer） | ~35GB |

預留 50GB 硬碟空間比較保險。
