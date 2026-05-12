@echo off
REM Sulphur 2 一鍵安裝腳本（Windows CMD / PowerShell）
chcp 65001 >nul
setlocal enabledelayedexpansion

set COMFYUI=C:\ComfyUI\ComfyUI
set EMBEDED_PY=C:\ComfyUI\python_embeded\python.exe
set FORK_USER=j9460429

echo ═══════════════════════════════════════════
echo Sulphur 2 安裝腳本
echo ═══════════════════════════════════════════
echo ComfyUI: %COMFYUI%
echo GitHub fork user: %FORK_USER%
echo.

if not exist "%COMFYUI%" (
  echo X 找不到 ComfyUI: %COMFYUI%
  exit /b 1
)

if not exist "%EMBEDED_PY%" (
  echo ! 找不到內嵌 Python，改用系統 python
  set EMBEDED_PY=python
)

REM Step 1: Custom Node
echo.
echo Step 1/4: Clone custom node...
cd /d "%COMFYUI%\custom_nodes"
if exist "ComfyUI_LTX2_SM" (
  echo   - 已存在，跳過 clone
) else (
  git clone https://github.com/%FORK_USER%/ComfyUI_LTX2_SM.git
)

REM Step 2: pip install
echo.
echo Step 2/4: 安裝 Python 依賴...
cd /d "%COMFYUI%\custom_nodes\ComfyUI_LTX2_SM"
"%EMBEDED_PY%" -m pip install -r requirements.txt

REM Step 3: 建立資料夾
echo.
echo Step 3/4: 建立模型資料夾...
if not exist "%COMFYUI%\models\gguf" mkdir "%COMFYUI%\models\gguf"
if not exist "%COMFYUI%\models\loras" mkdir "%COMFYUI%\models\loras"
if not exist "%COMFYUI%\models\vae" mkdir "%COMFYUI%\models\vae"
if not exist "%COMFYUI%\models\text_encoders" mkdir "%COMFYUI%\models\text_encoders"
if not exist "%COMFYUI%\models\Sulphur\promptenhancer" mkdir "%COMFYUI%\models\Sulphur\promptenhancer"

REM Step 4: 下載模型（預設 Q6_K，可手動改）
echo.
echo Step 4/4: 下載模型（Q6_K，~18GB，需要 16GB+ VRAM）...
echo   要換量化等級請編輯本 bat 改 QUANT 變數
echo.

set QUANT=Q6_K

set GGUF_DEST=%COMFYUI%\models\gguf\sulphur_distil-%QUANT%.gguf
if exist "%GGUF_DEST%" (
  echo   - Main model 已存在，跳過
) else (
  echo   下載 main model...
  curl -L -o "%GGUF_DEST%" "https://huggingface.co/vantagewithai/Sulphur-2-Base-GGUF/resolve/main/sulphur_distil-%QUANT%.gguf"
)

set LORA_DEST=%COMFYUI%\models\loras\sulphur_distil_lora.safetensors
if exist "%LORA_DEST%" (
  echo   - LoRA 已存在，跳過
) else (
  echo   下載 distill LoRA...
  curl -L -o "%LORA_DEST%" "https://huggingface.co/SulphurAI/Sulphur-2-base/resolve/main/sulphur_distil_lora.safetensors"
)

set VAE_DEST=%COMFYUI%\models\vae\ltx_2.3_vae.safetensors
if exist "%VAE_DEST%" (
  echo   - VAE 已存在，跳過
) else (
  echo   下載 VAE...
  curl -L -o "%VAE_DEST%" "https://huggingface.co/Lightricks/LTX-Video-2.3/resolve/main/vae.safetensors"
)

set T5_DEST=%COMFYUI%\models\text_encoders\ltx_2.3_t5.safetensors
if exist "%T5_DEST%" (
  echo   - T5 已存在，跳過
) else (
  echo   下載 T5...
  curl -L -o "%T5_DEST%" "https://huggingface.co/Lightricks/LTX-Video-2.3/resolve/main/text_encoder.safetensors"
)

echo.
echo ═══════════════════════════════════════════
echo ✓ 安裝完成！
echo ═══════════════════════════════════════════
echo.
echo 下一步：
echo 1. 重啟 ComfyUI（關掉 console window 後重開）
echo 2. 載入 workflows\sulphur2_t2v_smoke_test.json 測試
echo.
pause
endlocal
