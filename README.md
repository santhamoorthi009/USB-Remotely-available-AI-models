# Portable Local AI USB (`llama.cpp` + Remote Access)

Run local LLMs (**Qwen 3 8B** and **Gemma 3 12B**) directly from an **exFAT** USB flash drive with zero software installation on the host PC, complete with a built-in web UI model switcher (**Router Mode**) and remote access from your phone or another laptop via **Tailscale** or **Cloudflare Quick Tunnel**.

---

## Folder Structure

```text
E:\
├── llama\
│   ├── llama-server.exe        # CUDA 12.4 build (NVIDIA GPU)
│   ├── *.dll                   # CUDA runtime & llama.cpp DLLs
│   ├── cloudflared.exe         # Optional: for Cloudflare Quick Tunnel
│   └── start_ai.bat            # One-click launcher (Router Mode)
├── llama_igpu\                 # Optional: for iGPU-only laptops
│   ├── llama-server.exe        # Vulkan build
│   └── start_igpu.bat
├── models\
│   ├── Qwen3-8B-Q4_K_M.gguf
│   └── gemma-3-12b-it-IQ4_XS.gguf
├── .gitignore
└── README.md
```

---

## Hardware & Drive Notes

* **Drive Format:** Must be formatted as **exFAT** (FAT32 does not support files larger than 4 GB).
* **USB 2.0 Drives (e.g., SanDisk Cruzer Blade 32GB):**
  * Usable capacity: \~28.8 GB (comfortably holds multiple 4-bit quantized models).
  * Initial load time into VRAM: **\~3–5 minutes** for a 5–6.5 GB model due to USB 2.0 read speeds (\~15–28 MB/s).
  * Once loaded into VRAM, generation speed depends only on your GPU/RAM, not the pendrive.
* **Tested Host PC Specs:**
  * **CPU:** Intel i7-13620H
  * **GPU:** NVIDIA RTX 4060 (8GB VRAM)
  * **RAM:** 16GB
  * **Expected Speed:** \~32–40 tokens/sec on Qwen 3 8B (`Q4_K_M`).

---

## Setup Instructions

### 1. Format the Pendrive & Create Folders

1. Back up any important files on your pendrive.
2. Open **File Explorer**, right-click the pendrive (`E:`), and select **Format...**.
3. Set **File system** to **exFAT** and click **Start**.
4. Create two folders on `E:\`:
   * `llama`
   * `models`

### 2. Download `llama.cpp` Binaries

Grab the latest Windows release from [ggml-org/llama.cpp Releases](https://github.com/ggml-org/llama.cpp/releases):

* **NVIDIA GPU (CUDA 12.4):** Download **both** zips and extract all `.exe` and `.dll` files directly into `E:\llama\`:
  * `llama-bXXXX-bin-win-cuda-12.4-x64.zip`
  * `cudart-llama-bin-win-cuda-12.4-x64.zip`
* **iGPU-Only Laptops (Vulkan, Optional):** Create `E:\llama_igpu\`, download `llama-bXXXX-bin-win-vulkan-x64.zip`, and extract it into `E:\llama_igpu\`.

To verify your NVIDIA GPU is detected, open Command Prompt (`cmd`) inside `E:\llama` and run:

```bat
llama-server.exe --list-devices
```

### 3. Download Models into `E:\models\`

Download the `.gguf` files to your PC's **Downloads** folder first (to avoid browser timeouts), then copy them into `E:\models\`:

#### Standard Models (8GB VRAM)

* **Qwen 3 8B (`Q4_K_M`, \~5.0 GB):** Best for coding, logic, and long context.
  * [Qwen/Qwen3-8B-GGUF on Hugging Face](https://huggingface.co/Qwen/Qwen3-8B-GGUF/tree/main)
* **Gemma 3 12B (`IQ4_XS`, \~6.55 GB):** Best for natural writing and general chat.
  * [unsloth/gemma-3-12b-it-GGUF on Hugging Face](https://huggingface.co/unsloth/gemma-3-12b-it-GGUF/blob/main/gemma-3-12b-it-IQ4_XS.gguf)

#### Optional Uncensored / Abliterated Versions

* **Qwen 3 8B Uncensored (`Q4_K_M`, \~5.0 GB):**
  * [mradermacher/Qwen3-8B-Uncensor-v2-GGUF on Hugging Face](https://huggingface.co/mradermacher/Qwen3-8B-Uncensor-v2-GGUF)
* **Gemma 3 12B Abliterated (`Q3_K_M`, \~6.01 GB):**
  * [mlabonne/gemma-3-12b-it-abliterated-GGUF on Hugging Face](https://huggingface.co/mlabonne/gemma-3-12b-it-abliterated-GGUF)

#### Optional Smaller Models (for iGPU Laptops)

* **Qwen 3 4B (`Q4_K_M`, \~2.5 GB)**
* **Gemma 3 4B (`Q4_K_M`, \~2.5 GB)**
* **Qwen 2.5 Coder 1.5B / 3B (`Q4_K_M`, \~1.1–2.0 GB)**

---

## Launch Scripts

### `E:\llama\start_ai.bat` (RTX 4060 / NVIDIA GPU)

Save this in `E:\llama\` as `start_ai.bat` (replace `YOUR_API_KEY` with your own password):

```bat
@echo off
cd /d E:\llama
llama-server.exe --models-dir E:\models --models-max 1 --host 0.0.0.0 --port 8080 -ngl 99 -c 8192 --api-key YOUR_API_KEY
pause
```

* `--models-dir E:\models` — Detects all `.gguf` files in `E:\models` and adds them to the web UI dropdown.
* `--models-max 1` — Keeps only 1 model in your 8GB VRAM at a time and automatically unloads the previous one when switching.
* `-ngl 99` — Offloads all layers to your RTX 4060.
* `-c 8192` — Caps the context window at 8K tokens to prevent VRAM overflow (lower to `-c 4096` if needed).
* `--api-key` — Protects your server when exposed remotely.

### `E:\llama_igpu\start_igpu.bat` (iGPU-Only Laptops)

```bat
@echo off
cd /d E:\llama_igpu
llama-server.exe --models-dir E:\models --models-max 1 --host 0.0.0.0 --port 8080 -ngl 99 -c 4096 --api-key YOUR_API_KEY
pause
```

---

## Running Locally & Offline

1. Double-click `E:\llama\start_ai.bat`.
2. Open **`http://localhost:8080`** in your browser.
3. Select your model from the built-in **Router Mode dropdown** and start chatting.
4. This works **100% offline**—you can disconnect Wi-Fi/internet after downloading the files.

---

## Remote Access (Phone or Another Laptop)

### Option A: Tailscale (Private & Recommended)

1. Install [Tailscale](https://tailscale.com/download) on your host PC and your phone/remote laptop.
2. Sign in with the **same account** on both devices.
3. With `start_ai.bat` running, open a browser on your remote device and go to:

   ```text
   http://<host-tailscale-ip>:8080
   ```
4. Enter your `--api-key` in the UI settings if prompted.

### Option B: Cloudflare Quick Tunnel (No App on Client)

1. Download `cloudflared-windows-amd64.exe` from [Cloudflare Tunnel Downloads](https://developers.cloudflare.com/tunnel/downloads/), rename it to `cloudflared.exe`, and place it inside `E:\llama\`.
2. While `start_ai.bat` is running, open **Command Prompt (`cmd`)** in `E:\llama` and run:

   ```bat
   cloudflared.exe tunnel --url http://localhost:8080
   ```
3. Open the generated `https://*.trycloudflare.com` URL from any browser.

### Firewall & Power Tips

* If Windows Defender Firewall prompts you when `start_ai.bat` launches, allow `llama-server.exe` on Private networks.
* Set Windows **Sleep** to **Never** when plugged in so remote connections stay active.

---

## QLoRA Fine-Tuning Notes

* Do **not** train directly on a USB 2.0 pendrive; train on your internal SSD (e.g., using **Unsloth** on your RTX 4060 8GB).
* Export and **merge** your trained LoRA adapter into a `Q4_K_M` `.gguf` file.
* Drop the merged `.gguf` into `E:\models\`—generation speed remains the same (\~32–40 tokens/sec on Qwen 3 8B).

---

## Git & `.gitignore`

Large files (`.gguf`, `.exe`, `.dll`, `.zip`) cannot be pushed to GitHub. Create `E:\.gitignore` with:

```gitignore
# Ignore large AI model weights
models/
*.gguf

# Ignore llama.cpp & cloudflared binaries/DLLs
*.exe
*.dll
*.zip
```

Push from **Command Prompt (`cmd`)** inside `E:\`:

```bat
E:
git init
git add .
git status
git commit -m "Initial portable llama.cpp setup and README"
git branch -M main
git remote add origin https://github.com/<your-username>/portable-ai-usb.git
git push -u origin main
```

*(Always scrub or replace your real `--api-key` before committing or uploading `start_ai.bat`.)*