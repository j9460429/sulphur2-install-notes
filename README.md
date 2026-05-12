# Sulphur 2 安裝筆記

Sulphur 2 = LTX 2.3 的開源無審查 fine-tune，9B 參數，可在 ComfyUI 跑 text-to-video / image-to-video。

本 repo 是**未來換顯卡後**的一鍵安裝包。

---

## 硬體需求（裝之前先確認）

| 項目 | 最低 | 流暢 |
|------|------|------|
| GPU VRAM | 16GB | 24-32GB |
| 系統 RAM | 32GB | 48GB+ |
| Pagefile | 32GB | 64GB |
| 硬碟 free | 30GB | 50GB |
| ComfyUI | 已安裝 | 最新版 |

**目前 Lawrence 的機器：RTX 5060 8GB → 等換到 RTX 4090 / 5090 再來。**

---

## 一鍵安裝

換好顯卡後，clone 這個 repo，在 Git Bash 跑：

```bash
git clone https://github.com/j9460429/sulphur2-install-notes.git
cd sulphur2-install-notes
bash install_sulphur2.sh
```

或在 PowerShell 跑：

```powershell
.\install_sulphur2.bat
```

腳本會自動：
1. Clone `ComfyUI_LTX2_SM` 自訂節點（從你 fork 的版本 j9460429/ComfyUI_LTX2_SM）
2. pip 安裝 requirements
3. 下載 Sulphur 2 GGUF model（Q6_K，18GB）+ distill LoRA
4. 下載 LTX 2.3 VAE + text encoder
5. 設好資料夾結構
6. 提示是否設定 pagefile

預估時間：30-60 分鐘（看網速）。

---

## 手動安裝（如果腳本掛了）

### Step 1：Custom Node

```bash
cd C:/ComfyUI/ComfyUI/custom_nodes
git clone https://github.com/j9460429/ComfyUI_LTX2_SM.git
cd ComfyUI_LTX2_SM
C:/ComfyUI/python_embeded/python.exe -m pip install -r requirements.txt
```

### Step 2：下載模型檔

見 [`MODELS.md`](./MODELS.md) — 內含所有 HF URL 和檔案放置位置。

### Step 3：重啟 ComfyUI

關掉 ComfyUI（包括 console window），重開。Node 列表應出現 `LTX2_*` 開頭的節點。

### Step 4：載入測試 workflow

`workflows/sulphur2_t2v_smoke_test.json` — 384x576, 3 秒，最低 VRAM 配置。

---

## Pagefile 設定（重要）

48GB peak RAM 需求 → Windows 預設 pagefile 不夠。手動設：

```
系統內容 → 進階 → 效能設定 → 進階 → 虛擬記憶體 → 變更
取消「自動管理」→ 選 C: → 自訂大小
初始 32768 MB / 最大 65536 MB
重開機
```

---

## 相關連結

- 官方站：https://sulphur-2.com/
- HF 模型：https://huggingface.co/SulphurAI/Sulphur-2-base
- GGUF 量化版：https://huggingface.co/vantagewithai/Sulphur-2-Base-GGUF
- Civitai 整合包：https://civitai.com/models/2606616
- ComfyUI 節點原版：https://github.com/smthemex/ComfyUI_LTX2_SM
- ComfyUI 節點 fork：https://github.com/j9460429/ComfyUI_LTX2_SM

---

## 注意事項

**Sulphur 2 是「無審查」模型** — 對 prompt 模糊或惡意輸入容易生出 NSFW 內容。

**不要拿這個跑 AI 聽不聽 pipeline。** YouTube 政策很嚴，誤生敏感畫面會砍頻道。

純個人/研究用途，generate 後**人工檢視才 publish**。

---

## 版本

- v1.0 — 2026-05-12 由 Larry（Claude Code）建立
- LTX 基底版本：2.3
- Sulphur 版本：2-base
