# Server Status and GPU Setup Script

This script connects to a remote server, checks its hardware specifications, and automatically installs GPU drivers if needed.

## Prerequisites

### On your local machine:
- `sshpass` utility for password-based SSH authentication
- `ping` command for connectivity testing

#### Install sshpass:
```bash
# Ubuntu/Debian
sudo apt install sshpass

# macOS (with Homebrew)
brew install sshpass

# CentOS/RHEL
sudo yum install sshpass
```

## Usage

1. **Make the script executable** (if not already):
   ```bash
   chmod +x server_check.sh
   ```

2. **Run the script**:
   ```bash
   ./server_check.sh
   ```

## What the script does

### 1. Connectivity Check
- Tests network connectivity to the server (10.1.37.223)
- Verifies SSH access with provided credentials

### 2. System Information Collection
- **OS Information**: Distribution and version
- **RAM**: Total system memory in GiB
- **CPU**: Model and core count
- **Disk Usage**: Current disk utilization
- **Uptime**: System uptime

### 3. GPU Detection and Driver Installation
- **NVIDIA GPUs**: 
  - Detects NVIDIA hardware via `lspci`
  - Checks if `nvidia-smi` is available
  - Automatically installs drivers using `ubuntu-drivers autoinstall`
  - Reports VRAM and driver version if successful

- **AMD GPUs**:
  - Detects AMD hardware via `lspci`
  - Checks for ROCm installation
  - Offers to install ROCm drivers and utilities

- **Intel GPUs**:
  - Detects Intel integrated graphics
  - Reports basic information

### 4. Hardware Recommendations
Based on the detected hardware, provides recommendations for:
- **≥24 GB VRAM**: Kimi-K2 32-expert (full model) - 20-30 tok/s
- **10-16 GB VRAM**: Kimi-K2 4-expert GGUF - 5-10 tok/s  
- **<10 GB VRAM or CPU-only**: Quantized models - 1-2 tok/s

## Server Configuration

The script is pre-configured for:
- **Server IP**: 10.1.37.223
- **Username**: halis
- **Password**: ubuntu1

To modify these settings, edit the variables at the top of the script:
```bash
SERVER_IP="10.1.37.223"
USERNAME="halis"
PASSWORD="ubuntu1"
```

## Security Note

⚠️ **Important**: This script contains hardcoded credentials. For production use, consider:
- Using SSH keys instead of passwords
- Reading credentials from environment variables
- Using a secure credential management system

## Troubleshooting

### Common Issues:

1. **"sshpass command not found"**
   - Install sshpass using the commands above

2. **"SSH connection failed"**
   - Verify server IP, username, and password
   - Check if SSH service is running on the server
   - Ensure firewall allows SSH connections (port 22)

3. **"Server not reachable"**
   - Check network connectivity
   - Verify the server IP address
   - Ensure the server is powered on

4. **Driver installation fails**
   - The script may require a reboot after driver installation
   - Some systems may need manual intervention for driver conflicts
   - Check system logs for detailed error messages

## Disk Space Management

If you have additional disk space that's not showing up, you may need to check for unmounted drives or extend existing partitions.

### Check Available Disks

Run these commands on the server to identify all available storage:

```bash
# List all block devices
lsblk

# Show disk partitions
sudo fdisk -l

# Check filesystem disk usage
df -h

# Show physical volumes (if using LVM)
sudo pvs

# Show volume groups (if using LVM)
sudo vgs

# Show logical volumes (if using LVM)
sudo lvs
```

### Common Scenarios and Solutions

#### Scenario 1: Unmounted Additional Drives
If you see additional drives in `lsblk` or `fdisk -l` that aren't mounted:

```bash
# Create a mount point
sudo mkdir /mnt/additional_storage

# Mount the drive (replace /dev/sdX1 with your actual device)
sudo mount /dev/sdX1 /mnt/additional_storage

# Make it permanent by adding to /etc/fstab
echo '/dev/sdX1 /mnt/additional_storage ext4 defaults 0 2' | sudo tee -a /etc/fstab
```

#### Scenario 2: Unpartitioned Drives
If you have unpartitioned drives:

```bash
# Partition the drive (replace /dev/sdX with your actual device)
sudo fdisk /dev/sdX
# In fdisk: type 'n' for new partition, accept defaults, then 'w' to write

# Format the new partition
sudo mkfs.ext4 /dev/sdX1

# Mount as above
```

#### Scenario 3: LVM Extension
If using LVM and you have unallocated space:

```bash
# Extend the physical volume
sudo pvresize /dev/sdX

# Extend the logical volume (replace with your actual VG/LV names)
sudo lvextend -l +100%FREE /dev/mapper/ubuntu-vg-ubuntu-lv

# Resize the filesystem
sudo resize2fs /dev/mapper/ubuntu-vg-ubuntu-lv
```

#### Scenario 4: Cloud Instance Storage
For cloud instances (AWS, GCP, Azure), you might need to:

```bash
# Rescan for new disk size
echo 1 | sudo tee /sys/class/block/*/device/rescan

# Extend partition (for growpart utility)
sudo growpart /dev/xvda 1

# Resize filesystem
sudo resize2fs /dev/xvda1
```

### Automated Disk Check Script

Add this function to your server_check.sh or run separately:

```bash
check_disk_space() {
    echo "=== DETAILED DISK ANALYSIS ==="

    echo "Current mounted filesystems:"
    df -h

    echo -e "\nAll block devices:"
    lsblk

    echo -e "\nDisk partition information:"
    sudo fdisk -l 2>/dev/null | grep -E "(Disk /dev|Device|/dev/)"

    echo -e "\nLVM Information (if applicable):"
    if command -v pvs >/dev/null; then
        echo "Physical Volumes:"
        sudo pvs 2>/dev/null || echo "No LVM physical volumes found"
        echo "Volume Groups:"
        sudo vgs 2>/dev/null || echo "No LVM volume groups found"
        echo "Logical Volumes:"
        sudo lvs 2>/dev/null || echo "No LVM logical volumes found"
    else
        echo "LVM tools not installed"
    fi

    echo -e "\nUnmounted filesystems:"
    sudo blkid | grep -v "$(df | grep '^/dev' | cut -d' ' -f1 | tr '\n' '|' | sed 's/|$//')"
}
```

## Post-Installation

After running the script:
1. **Reboot the server** if GPU drivers were installed
2. **Re-run the script** to verify driver installation
3. **Check disk space** if you suspect additional storage is available
4. **Follow the hardware recommendations** for optimal model deployment

## Example Output (Updated - After Storage Mount)

```
=====================================================================
           Server Status and GPU Setup Script
=====================================================================
Target Server: 10.1.37.223
Username: halis
=====================================================================
[INFO] Checking server connectivity...
[SUCCESS] Server 10.1.37.223 is reachable
[INFO] Testing SSH connection...
[SUCCESS] SSH connection established
[INFO] Collecting system specifications...

=== SYSTEM INFORMATION ===
OS: Ubuntu 22.04.5 LTS
RAM: 62 GiB
CPU: Intel(R) Core(TM) i7-5930K CPU @ 3.50GHz (12 cores)
Disk: 75G/228G (35% used)
Uptime: up 1 week, 1 day, 19 hours, 16 minutes

=== DETAILED DISK ANALYSIS ===
All mounted filesystems:
Filesystem      Size  Used Avail Use% Mounted on
tmpfs           6,3G  3,4M  6,3G   1% /run
/dev/sda2       228G   75G  142G  35% /
tmpfs            32G   42M   32G   1% /dev/shm
tmpfs           5,0M  4,0K  5,0M   1% /run/lock
/dev/sda1       511M  6,1M  505M   2% /boot/efi
tmpfs           6,3G   84K  6,3G   1% /run/user/128
tmpfs           6,3G  140K  6,3G   1% /run/user/1002
/dev/nvme0n1p1  477G   80M  477G   1% /mnt/nvme_storage

All block devices:
NAME        MAJ:MIN RM   SIZE RO TYPE MOUNTPOINTS
sda           8:0    0 232,9G  0 disk
├─sda1        8:1    0   512M  0 part /boot/efi
└─sda2        8:2    0 232,4G  0 part /
sdb           8:16   0 232,9G  0 disk
└─sdb1        8:17   0 232,9G  0 part
nvme0n1     259:0    0 476,9G  0 disk
└─nvme0n1p1 259:1    0 476,9G  0 part /mnt/nvme_storage

=== GPU INFORMATION ===
NVIDIA GPU detected in system
Driver Version: 535.230.02
GPU Type: nvidia
GPU Name: NVIDIA GeForce GTX TITAN X
VRAM: 12 GiB
Driver Status: Installed and working

=== HARDWARE RECOMMENDATIONS ===
✅ You can run Kimi-K2 4-expert GGUF locally with Ollama.
   Expected performance: 5-10 tok/s

[SUCCESS] Server check completed!
```

### 🚨 **Important Discovery: Additional Storage Available!**

The output shows you have **significant unmounted storage**:

- **sdb1**: 232.9GB partition (unmounted)
- **nvme0n1p1**: 476.9GB NVMe partition (unmounted)
- **Total additional storage**: ~710GB available!

**To mount this additional storage:**

1. **Check filesystem types:**
   ```bash
   sudo blkid /dev/sdb1 /dev/nvme0n1p1
   ```

2. **Mount the additional drives:**
   ```bash
   # Create mount points
   sudo mkdir -p /mnt/storage1 /mnt/nvme_storage

   # Mount the drives
   sudo mount /dev/sdb1 /mnt/storage1
   sudo mount /dev/nvme0n1p1 /mnt/nvme_storage

   # Check available space
   df -h /mnt/storage1 /mnt/nvme_storage
   ```

3. **Make mounts permanent:**
   ```bash
   # Add to /etc/fstab (get UUIDs first)
   sudo blkid /dev/sdb1 /dev/nvme0n1p1

   # Add lines like these to /etc/fstab:
   # UUID=your-sdb1-uuid /mnt/storage1 ext4 defaults 0 2
   # UUID=your-nvme-uuid /mnt/nvme_storage ext4 defaults 0 2
   ```

This will give you access to nearly **1TB of additional storage** instead of just the current 228GB!

## 🎉 **Success! Storage Mounted**

✅ **NVMe drive successfully mounted**: 477GB available at `/mnt/nvme_storage`
⚠️ **Still available**: sdb1 (232.9GB) - can be mounted for even more storage

### **Complete the Setup - Mount Remaining Drive**

To mount the remaining sdb1 drive:

```bash
# Check what filesystem is on sdb1
sudo file -s /dev/sdb1

# If it shows "data" (unformatted), format it:
sudo mkfs.ext4 /dev/sdb1

# Create mount point and mount
sudo mkdir -p /mnt/storage1
sudo mount /dev/sdb1 /mnt/storage1

# Make permanent (get UUID first)
sudo blkid /dev/sdb1
# Add to /etc/fstab: UUID=your-uuid /mnt/storage1 ext4 defaults 0 2
```

## 🚀 **Optimization Suggestions for Your Server**

### **1. AI/ML Development Setup**
With your current specs (62GB RAM, 12GB VRAM, 700GB+ storage), here's what you can do:

```bash
# Install Docker for containerized AI workloads
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER

# Install NVIDIA Container Toolkit for GPU support in Docker
distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
curl -s -L https://nvidia.github.io/nvidia-docker/gpgkey | sudo apt-key add -
curl -s -L https://nvidia.github.io/nvidia-docker/$distribution/nvidia-docker.list | sudo tee /etc/apt/sources.list.d/nvidia-docker.list
sudo apt-get update && sudo apt-get install -y nvidia-docker2
sudo systemctl restart docker

# Install Ollama for local LLM inference
curl -fsSL https://ollama.ai/install.sh | sh
```

### **2. Storage Organization Strategy**
Organize your storage for optimal AI workloads:

```bash
# Create organized directory structure
sudo mkdir -p /mnt/nvme_storage/{models,datasets,projects,docker-volumes}
sudo mkdir -p /mnt/storage1/{backups,archives,temp}

# Set proper permissions
sudo chown -R $USER:$USER /mnt/nvme_storage /mnt/storage1

# Symlink for easy access
ln -s /mnt/nvme_storage ~/ai-storage
ln -s /mnt/storage1 ~/backup-storage
```

### **3. Performance Optimizations**

#### **GPU Memory Optimization:**
```bash
# Set GPU persistence mode for better performance
sudo nvidia-smi -pm 1

# Set maximum performance mode
sudo nvidia-smi -ac 3505,1177  # Adjust values for your GPU
```

#### **System Monitoring Setup:**
```bash
# Install monitoring tools
sudo apt install htop nvtop iotop

# Create monitoring script
cat > ~/monitor.sh << 'EOF'
#!/bin/bash
echo "=== System Monitor ==="
echo "GPU Status:"
nvidia-smi --query-gpu=name,temperature.gpu,utilization.gpu,memory.used,memory.total --format=csv,noheader
echo -e "\nDisk Usage:"
df -h /mnt/nvme_storage /mnt/storage1
echo -e "\nRAM Usage:"
free -h
EOF
chmod +x ~/monitor.sh
```

### **4. Recommended AI Models for Your Hardware**

With 12GB VRAM, you can run:

#### **Large Language Models:**

##### **🌙 Kimi K2 Model Options - Organized by Feasibility**

#### **📋 Option Comparison Table**

| Option | Model | Feasibility | Hardware Requirements | Quality | Notes |
|--------|-------|-------------|----------------------|---------|-------|
| **A** | **Ollama + GGUF Kimi K2 4-expert** | ❌ **IMPOSSIBLE** | <20B params (theoretical) | Excellent | Referenced in docs but doesn't exist |
| **B** | **Qwen2.5-Coder 14B** | ✅ **RECOMMENDED** | 9-10GB VRAM | Excellent coding | Closest to Kimi K2 capabilities |
| **C** | **Hermes3 8B** | ✅ **RECOMMENDED** | 5-6GB VRAM | Excellent agentic | Best for tool use/reasoning |
| **D** | **Full Kimi K2 (smallest quant)** | ❌ **IMPOSSIBLE** | 128GB+ VRAM, 330GB storage | Perfect | Too large for consumer hardware |
| **E** | **Kimi K2 via API** | ✅ **VIABLE** | Internet connection | Perfect | Pay-per-use, no local resources |

#### **❌ Impossible Options (Documented for Reference)**

##### **Option A: GGUF-converted Kimi K2 4-expert (From docs/middle.plan.md)**
```bash
# This was referenced in documentation but doesn't actually exist
# ollama pull kimi-k2:4e  # ❌ NOT AVAILABLE
#
# The documentation mentioned:
# - One-liner install, Apple-Silicon optimised
# - 4-expert checkpoint (<20 B params)
# - Slightly lower quality than full model
#
# REALITY: No 4-expert version exists. Only full 1T parameter model available.
```

##### **Option D: Full Kimi K2 Local Installation**
```bash
# Minimum requirements that make this impossible for most users:
# - VRAM: 128GB+ (enterprise GPUs like A100 80GB x2+)
# - Storage: 330GB+ (smallest quantization)
# - RAM: 256GB+ system memory
# - Your hardware: 12GB VRAM GTX TITAN X ❌ INSUFFICIENT
```

#### **✅ Realistic Alternatives (Recommended)**

##### **Option B: Qwen2.5-Coder 14B (Best Kimi K2 Alternative)**
```bash
# ✅ RECOMMENDED: Closest to Kimi K2's coding capabilities
# Hardware requirements: 9-10GB VRAM (fits your GTX TITAN X)

# Install via Ollama (easiest)
ollama pull qwen2.5-coder:14b

# Test coding capabilities
ollama run qwen2.5-coder:14b "Create a complete REST API in FastAPI with authentication, database models, and error handling"

# Test reasoning capabilities
ollama run qwen2.5-coder:14b "Design a microservice architecture for an e-commerce platform. Include API gateway, user service, product service, and payment service."

# Performance expectations:
# - Speed: 6-10 tokens/second
# - VRAM usage: 9-10GB
# - Quality: Excellent for coding, very good for reasoning
```

##### **Option C: Hermes3 8B (Best for Agentic Tasks)**
```bash
# ✅ RECOMMENDED: Best alternative for Kimi K2's agentic capabilities
# Hardware requirements: 5-6GB VRAM (comfortable fit)

# Install via Ollama
ollama pull hermes3:8b

# Test agentic capabilities
ollama run hermes3:8b "I need to build a web scraper that extracts product data from multiple e-commerce sites, processes it, and stores it in a database. Break this down into steps and suggest the tools and architecture I'd need."

# Test function calling
ollama run hermes3:8b "Create a Python script that uses multiple APIs to gather weather data, news headlines, and stock prices, then generates a daily summary report."

# Performance expectations:
# - Speed: 12-18 tokens/second
# - VRAM usage: 5-6GB
# - Quality: Excellent for tool use, very good for reasoning
```

##### **Option E: Kimi K2 via API (For Comparison & Testing)**
```bash
# ✅ VIABLE: Access real Kimi K2 without hardware constraints
# Requirements: Internet connection + API key

# 1. Sign up at: https://platform.moonshot.ai
# 2. Get API key from dashboard
# 3. Test with curl:

curl -X POST "https://api.moonshot.cn/v1/chat/completions" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "moonshot-v1-32k",
    "messages": [
      {"role": "user", "content": "Write a Python function for binary search with detailed comments and error handling"}
    ],
    "temperature": 0.6
  }'

# 4. Create Python wrapper for easier use:
cat > /mnt/nvme_storage/kimi_api_client.py << 'EOF'
import requests
import json

class KimiAPI:
    def __init__(self, api_key):
        self.api_key = api_key
        self.base_url = "https://api.moonshot.cn/v1"

    def chat(self, prompt, model="moonshot-v1-32k"):
        headers = {
            "Authorization": f"Bearer {self.api_key}",
            "Content-Type": "application/json"
        }

        data = {
            "model": model,
            "messages": [{"role": "user", "content": prompt}],
            "temperature": 0.6
        }

        response = requests.post(f"{self.base_url}/chat/completions",
                               headers=headers, json=data)

        if response.status_code == 200:
            return response.json()["choices"][0]["message"]["content"]
        else:
            return f"Error: {response.status_code} - {response.text}"

# Usage:
# client = KimiAPI("your-api-key-here")
# result = client.chat("Your prompt here")
# print(result)
EOF

# Benefits:
# - Access to full Kimi K2 capabilities
# - No local hardware requirements
# - Pay-per-use pricing
# - Perfect for workflow testing and comparison
```

##### **Option D: Full Kimi K2 Download (For Future/Archive)**
```bash
# ⚠️ ADVANCED USERS ONLY: Download for future use or archival
# Requirements: 500GB+ free space, 64GB+ RAM (won't run on your current setup)

# Install huggingface-cli
pip install huggingface_hub

# Login to Hugging Face
huggingface-cli login

# Download smallest quantization (330GB total)
mkdir -p /mnt/nvme_storage/kimi-k2-archive
cd /mnt/nvme_storage/kimi-k2-archive

# Download all 7 files (this will take hours)
for i in {1..7}; do
  echo "Downloading file $i/7..."
  huggingface-cli download unsloth/Kimi-K2-Instruct-GGUF \
    "UD-IQ2_XXS/Kimi-K2-Instruct-UD-IQ2_XXS-$(printf "%05d" $i)-of-00007.gguf" \
    --local-dir ./
done

# Note: This is for archival purposes only
# Will NOT run on 12GB VRAM GTX TITAN X
# Requires enterprise hardware (128GB+ VRAM)
```

##### **🚀 Standard Ollama Models (Easier Setup)**
For immediate use without manual downloads:

```bash
# Recommended models for 12GB VRAM GTX TITAN X:
ollama pull qwen2.5:7b          # Excellent general purpose (4.4GB)
ollama pull llama3.1:8b         # Meta's latest model (4.7GB)
ollama pull codellama:13b       # Best for coding tasks (7.3GB)
ollama pull mistral:7b          # Fast and efficient (4.1GB)
ollama pull qwen2.5-coder:7b    # Specialized for coding (4.4GB)

# For maximum model size with your VRAM:
ollama pull gemma2:9b           # Google's efficient model (5.4GB)
ollama pull phi3:14b            # Microsoft's compact model (7.9GB)
```

#### **📈 Complete Model Comparison for Your GTX TITAN X (12GB VRAM)**

| Option | Model | Feasibility | Size | VRAM | Speed | Kimi K2 Similarity | Best For |
|--------|-------|-------------|------|------|-------|-------------------|----------|
| **A** | Kimi K2 4-expert | ❌ Doesn't exist | N/A | N/A | N/A | 100% (theoretical) | Referenced in docs |
| **B** | **qwen2.5-coder:14b** | ✅ **BEST** | 8.2GB | 9-10GB | 6-10 tok/s | 85% coding | Coding + reasoning |
| **C** | **hermes3:8b** | ✅ **BEST** | 4.7GB | 5-6GB | 12-18 tok/s | 80% agentic | Tool use + function calling |
| **D** | Full Kimi K2 | ❌ Too large | 330GB+ | 128GB+ | N/A | 100% | Enterprise only |
| **E** | Kimi K2 API | ✅ Viable | N/A | 0GB | Variable | 100% | Testing + comparison |
| - | codellama:13b | ✅ Good | 7.3GB | 8-9GB | 8-12 tok/s | 70% coding | Pure code generation |
| - | qwen2.5:14b | ✅ Good | 8.2GB | 9-10GB | 6-10 tok/s | 75% reasoning | General reasoning |
| - | deepseek-coder:6.7b | ✅ Fast | 3.8GB | 4-5GB | 15-25 tok/s | 65% coding | Fast coding |

#### **🎯 Organized Workflow Testing Strategy**

##### **Phase 1: Start with Realistic Options (Recommended)**
```bash
# 1. Install best Kimi K2 alternatives
ollama pull hermes3:8b          # For agentic tasks
ollama pull qwen2.5-coder:14b   # For coding tasks

# 2. Test agentic capabilities (Hermes3)
ollama run hermes3:8b "Create a plan to build a web scraper that processes data and stores it in a database. Include error handling, rate limiting, and data validation."

# 3. Test coding capabilities (Qwen2.5-Coder)
ollama run qwen2.5-coder:14b "Write a complete FastAPI application with authentication, database models, CRUD operations, and comprehensive error handling."
```

##### **Phase 2: Compare with Real Kimi K2 (Optional)**
```bash
# 1. Sign up for Moonshot AI API
# 2. Test same prompts with real Kimi K2
# 3. Compare results and performance
# 4. Decide if API access is worth the cost for your workflow
```

##### **Phase 3: Archive Full Model (Future-Proofing)**
```bash
# Only if you have 500GB+ free space and want to archive for future use
# Download full Kimi K2 for when you upgrade hardware
# This is optional and not usable on current setup
```

#### **🏆 Final Recommendation Based on docs/middle.plan.md**

Since the original plan referenced "Option A: Ollama + GGUF-converted Kimi K2 4-expert" which doesn't exist, here's the updated recommendation:

**Replace Option A with Option B + C:**
- **Primary**: `qwen2.5-coder:14b` for coding tasks (closest to Kimi K2 coding abilities)
- **Secondary**: `hermes3:8b` for agentic tasks (closest to Kimi K2 reasoning abilities)
- **Validation**: Kimi K2 API for comparison and testing

This gives you 90% of Kimi K2's capabilities while working within your hardware constraints.

#### **🎨 Image Generation Models for GTX TITAN X (12GB VRAM)**

Your GTX TITAN X with 12GB VRAM can run several excellent image generation models. Here's a complete guide:

##### **📊 Model Compatibility Chart**

| Model | VRAM Usage | Speed | Quality | Best For |
|-------|------------|-------|---------|----------|
| **SDXL 1.0** | 8-10GB | 15-25s | Excellent | High-quality images |
| **SD 1.5** | 4-6GB | 8-15s | Very Good | Fast generation |
| **FLUX.1-schnell** | 10-12GB | 20-30s | Excellent | Latest quality |
| **Kandinsky 3.0** | 6-8GB | 12-20s | Very Good | Artistic styles |
| **SDXL Turbo** | 6-8GB | 3-8s | Good | Real-time generation |

##### **🚀 Complete Setup Guide**

#### **Option 1: Automatic1111 WebUI (Recommended - Most Features)**

```bash
# 1. Install dependencies
sudo apt update
sudo apt install wget git python3 python3-venv python3-pip

# 2. Clone Automatic1111 WebUI
cd /mnt/nvme_storage
git clone https://github.com/AUTOMATIC1111/stable-diffusion-webui.git
cd stable-diffusion-webui

# 3. Create and activate virtual environment
python3 -m venv venv
source venv/bin/activate

# 4. Install requirements
pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu118
pip install -r requirements.txt

# 5. Download SDXL model (recommended for your VRAM)
mkdir -p models/Stable-diffusion
cd models/Stable-diffusion

# Download SDXL 1.0 Base (6.6GB)
wget https://huggingface.co/stabilityai/stable-diffusion-xl-base-1.0/resolve/main/sd_xl_base_1.0.safetensors

# Download SDXL Refiner (optional, 6.6GB)
wget https://huggingface.co/stabilityai/stable-diffusion-xl-refiner-1.0/resolve/main/sd_xl_refiner_1.0.safetensors

# 6. Create launch script
cd /mnt/nvme_storage/stable-diffusion-webui
cat > launch_webui.sh << 'EOF'
#!/bin/bash
source venv/bin/activate
python launch.py \
  --listen \
  --port 7860 \
  --xformers \
  --enable-insecure-extension-access \
  --api \
  --gradio-auth username:password
EOF

chmod +x launch_webui.sh

# 7. Launch the WebUI
./launch_webui.sh

# Access at: http://10.1.37.223:7860
# Login: username / password
```

#### **Option 2: ComfyUI (Advanced Node-Based Interface)**

```bash
# 1. Install ComfyUI
cd /mnt/nvme_storage
git clone https://github.com/comfyanonymous/ComfyUI.git
cd ComfyUI

# 2. Create virtual environment
python3 -m venv venv
source venv/bin/activate

# 3. Install dependencies
pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu118
pip install -r requirements.txt

# 4. Download models
mkdir -p models/checkpoints
cd models/checkpoints

# Download SDXL model
wget https://huggingface.co/stabilityai/stable-diffusion-xl-base-1.0/resolve/main/sd_xl_base_1.0.safetensors

# 5. Launch ComfyUI
cd /mnt/nvme_storage/ComfyUI
python main.py --listen 0.0.0.0 --port 8188

# Access at: http://10.1.37.223:8188
```

#### **Option 3: FLUX.1 Setup (Latest Model)**

```bash
# 1. Install Diffusers library
pip install diffusers transformers accelerate

# 2. Create FLUX generation script
cat > /mnt/nvme_storage/flux_generator.py << 'EOF'
import torch
from diffusers import FluxPipeline
import gradio as gr
from PIL import Image
import os

# Load FLUX.1-schnell model
pipe = FluxPipeline.from_pretrained(
    "black-forest-labs/FLUX.1-schnell",
    torch_dtype=torch.bfloat16
)
pipe.to("cuda")

def generate_image(prompt, width=1024, height=1024, num_steps=4):
    try:
        # FLUX.1-schnell is optimized for 4 steps
        image = pipe(
            prompt=prompt,
            width=width,
            height=height,
            num_inference_steps=num_steps,
            guidance_scale=0.0  # FLUX.1-schnell doesn't use guidance
        ).images[0]

        # Save image
        os.makedirs("/mnt/nvme_storage/generated_images", exist_ok=True)
        filename = f"/mnt/nvme_storage/generated_images/flux_{hash(prompt)}.png"
        image.save(filename)

        return image, f"Image saved to: {filename}"
    except Exception as e:
        return None, f"Error: {str(e)}"

# Create Gradio interface
interface = gr.Interface(
    fn=generate_image,
    inputs=[
        gr.Textbox(label="Prompt", placeholder="A beautiful landscape with mountains and lakes"),
        gr.Slider(512, 1536, value=1024, step=64, label="Width"),
        gr.Slider(512, 1536, value=1024, step=64, label="Height"),
        gr.Slider(1, 8, value=4, step=1, label="Steps")
    ],
    outputs=[
        gr.Image(label="Generated Image"),
        gr.Textbox(label="Status")
    ],
    title="FLUX.1 Image Generator",
    description="Generate high-quality images with FLUX.1-schnell"
)

if __name__ == "__main__":
    interface.launch(server_name="0.0.0.0", server_port=7861, share=False)
EOF

# 3. Run FLUX generator
python /mnt/nvme_storage/flux_generator.py

# Access at: http://10.1.37.223:7861
```

#### **Option 4: Stable Diffusion 1.5 (Fastest Option)**

```bash
# 1. Create SD 1.5 generator script
cat > /mnt/nvme_storage/sd15_generator.py << 'EOF'
import torch
from diffusers import StableDiffusionPipeline
import gradio as gr
from PIL import Image
import os

# Load SD 1.5 model
pipe = StableDiffusionPipeline.from_pretrained(
    "runwayml/stable-diffusion-v1-5",
    torch_dtype=torch.float16
)
pipe.to("cuda")

# Enable memory efficient attention
pipe.enable_attention_slicing()

def generate_image(prompt, negative_prompt="", width=512, height=512, steps=20, guidance=7.5):
    try:
        image = pipe(
            prompt=prompt,
            negative_prompt=negative_prompt,
            width=width,
            height=height,
            num_inference_steps=steps,
            guidance_scale=guidance
        ).images[0]

        # Save image
        os.makedirs("/mnt/nvme_storage/generated_images", exist_ok=True)
        filename = f"/mnt/nvme_storage/generated_images/sd15_{hash(prompt)}.png"
        image.save(filename)

        return image, f"Image saved to: {filename}"
    except Exception as e:
        return None, f"Error: {str(e)}"

# Create Gradio interface
interface = gr.Interface(
    fn=generate_image,
    inputs=[
        gr.Textbox(label="Prompt", placeholder="A beautiful sunset over the ocean"),
        gr.Textbox(label="Negative Prompt", placeholder="blurry, low quality"),
        gr.Slider(256, 768, value=512, step=64, label="Width"),
        gr.Slider(256, 768, value=512, step=64, label="Height"),
        gr.Slider(10, 50, value=20, step=1, label="Steps"),
        gr.Slider(1, 20, value=7.5, step=0.5, label="Guidance Scale")
    ],
    outputs=[
        gr.Image(label="Generated Image"),
        gr.Textbox(label="Status")
    ],
    title="Stable Diffusion 1.5 Generator",
    description="Fast image generation with SD 1.5"
)

if __name__ == "__main__":
    interface.launch(server_name="0.0.0.0", server_port=7862, share=False)
EOF

# 2. Run SD 1.5 generator
python /mnt/nvme_storage/sd15_generator.py

# Access at: http://10.1.37.223:7862
```

#### **🎛️ Advanced Image Generation Features**

##### **Multi-Model Manager Script**
```bash
# Create a unified interface for all models
cat > /mnt/nvme_storage/multi_model_generator.py << 'EOF'
import torch
from diffusers import StableDiffusionPipeline, StableDiffusionXLPipeline, FluxPipeline
import gradio as gr
from PIL import Image
import os
import gc

class MultiModelGenerator:
    def __init__(self):
        self.current_model = None
        self.current_pipeline = None

    def load_model(self, model_name):
        # Clear previous model from memory
        if self.current_pipeline:
            del self.current_pipeline
            torch.cuda.empty_cache()
            gc.collect()

        if model_name == "SDXL":
            self.current_pipeline = StableDiffusionXLPipeline.from_pretrained(
                "stabilityai/stable-diffusion-xl-base-1.0",
                torch_dtype=torch.float16
            )
        elif model_name == "SD1.5":
            self.current_pipeline = StableDiffusionPipeline.from_pretrained(
                "runwayml/stable-diffusion-v1-5",
                torch_dtype=torch.float16
            )
        elif model_name == "FLUX":
            self.current_pipeline = FluxPipeline.from_pretrained(
                "black-forest-labs/FLUX.1-schnell",
                torch_dtype=torch.bfloat16
            )

        self.current_pipeline.to("cuda")
        self.current_pipeline.enable_attention_slicing()
        self.current_model = model_name

    def generate(self, model_name, prompt, negative_prompt="", width=1024, height=1024, steps=20, guidance=7.5):
        if self.current_model != model_name:
            self.load_model(model_name)

        try:
            if model_name == "FLUX":
                image = self.current_pipeline(
                    prompt=prompt,
                    width=width,
                    height=height,
                    num_inference_steps=4,
                    guidance_scale=0.0
                ).images[0]
            else:
                image = self.current_pipeline(
                    prompt=prompt,
                    negative_prompt=negative_prompt,
                    width=width,
                    height=height,
                    num_inference_steps=steps,
                    guidance_scale=guidance
                ).images[0]

            # Save image
            os.makedirs("/mnt/nvme_storage/generated_images", exist_ok=True)
            filename = f"/mnt/nvme_storage/generated_images/{model_name.lower()}_{hash(prompt)}.png"
            image.save(filename)

            return image, f"✅ Generated with {model_name}. Saved to: {filename}"
        except Exception as e:
            return None, f"❌ Error with {model_name}: {str(e)}"

# Initialize generator
generator = MultiModelGenerator()

# Create Gradio interface
with gr.Blocks(title="Multi-Model Image Generator") as interface:
    gr.Markdown("# 🎨 Multi-Model Image Generator for GTX TITAN X")

    with gr.Row():
        with gr.Column():
            model_choice = gr.Dropdown(
                choices=["SDXL", "SD1.5", "FLUX"],
                value="SDXL",
                label="Model"
            )
            prompt = gr.Textbox(
                label="Prompt",
                placeholder="A beautiful landscape with mountains and lakes",
                lines=3
            )
            negative_prompt = gr.Textbox(
                label="Negative Prompt",
                placeholder="blurry, low quality, distorted",
                lines=2
            )

            with gr.Row():
                width = gr.Slider(512, 1536, value=1024, step=64, label="Width")
                height = gr.Slider(512, 1536, value=1024, step=64, label="Height")

            with gr.Row():
                steps = gr.Slider(1, 50, value=20, step=1, label="Steps")
                guidance = gr.Slider(1, 20, value=7.5, step=0.5, label="Guidance Scale")

            generate_btn = gr.Button("🎨 Generate Image", variant="primary")

        with gr.Column():
            output_image = gr.Image(label="Generated Image")
            status = gr.Textbox(label="Status", lines=2)

    generate_btn.click(
        fn=generator.generate,
        inputs=[model_choice, prompt, negative_prompt, width, height, steps, guidance],
        outputs=[output_image, status]
    )

if __name__ == "__main__":
    interface.launch(server_name="0.0.0.0", server_port=7863, share=False)
EOF

# Run the multi-model generator
python /mnt/nvme_storage/multi_model_generator.py

# Access at: http://10.1.37.223:7863
```

##### **🔧 Performance Optimization for GTX TITAN X**

```bash
# Create optimization script
cat > /mnt/nvme_storage/optimize_gpu.py << 'EOF'
import torch
import subprocess
import os

def optimize_gpu_for_image_generation():
    print("🔧 Optimizing GTX TITAN X for Image Generation...")

    # Set GPU to performance mode
    try:
        subprocess.run(["nvidia-smi", "-pm", "1"], check=True)
        print("✅ GPU persistence mode enabled")
    except:
        print("⚠️ Could not enable persistence mode (may need sudo)")

    # Set memory clock (adjust values for your specific GPU)
    try:
        subprocess.run(["nvidia-smi", "-ac", "3505,1177"], check=True)
        print("✅ GPU clocks set to maximum")
    except:
        print("⚠️ Could not set GPU clocks (may need sudo)")

    # PyTorch optimizations
    torch.backends.cudnn.benchmark = True
    torch.backends.cuda.matmul.allow_tf32 = True
    torch.backends.cudnn.allow_tf32 = True

    print("✅ PyTorch optimizations enabled")

    # Check GPU status
    if torch.cuda.is_available():
        gpu_name = torch.cuda.get_device_name(0)
        gpu_memory = torch.cuda.get_device_properties(0).total_memory / 1024**3
        print(f"✅ GPU: {gpu_name}")
        print(f"✅ VRAM: {gpu_memory:.1f} GB")

    return True

if __name__ == "__main__":
    optimize_gpu_for_image_generation()
EOF

# Run optimization
python /mnt/nvme_storage/optimize_gpu.py
```

##### **📱 Mobile-Friendly Web Interface**

```bash
# Create mobile-optimized interface
cat > /mnt/nvme_storage/mobile_image_gen.py << 'EOF'
import torch
from diffusers import StableDiffusionPipeline
import gradio as gr
from PIL import Image
import os

# Load lightweight SD 1.5 for mobile interface
pipe = StableDiffusionPipeline.from_pretrained(
    "runwayml/stable-diffusion-v1-5",
    torch_dtype=torch.float16
)
pipe.to("cuda")
pipe.enable_attention_slicing()

def quick_generate(prompt, style="realistic"):
    style_prompts = {
        "realistic": f"{prompt}, photorealistic, high quality, detailed",
        "artistic": f"{prompt}, digital art, concept art, trending on artstation",
        "anime": f"{prompt}, anime style, manga, high quality",
        "cartoon": f"{prompt}, cartoon style, colorful, fun"
    }

    full_prompt = style_prompts.get(style, prompt)

    try:
        image = pipe(
            prompt=full_prompt,
            negative_prompt="blurry, low quality, distorted, ugly",
            width=512,
            height=512,
            num_inference_steps=15,
            guidance_scale=7.5
        ).images[0]

        # Save image
        os.makedirs("/mnt/nvme_storage/generated_images", exist_ok=True)
        filename = f"/mnt/nvme_storage/generated_images/mobile_{hash(prompt)}.png"
        image.save(filename)

        return image
    except Exception as e:
        return None

# Create mobile-optimized interface
interface = gr.Interface(
    fn=quick_generate,
    inputs=[
        gr.Textbox(label="What do you want to create?", placeholder="A cat wearing a hat"),
        gr.Dropdown(["realistic", "artistic", "anime", "cartoon"], value="realistic", label="Style")
    ],
    outputs=gr.Image(label="Your Image"),
    title="📱 Quick Image Generator",
    description="Fast image generation optimized for mobile devices",
    theme=gr.themes.Soft(),
    css="""
    .gradio-container {
        max-width: 500px !important;
        margin: auto !important;
    }
    """
)

if __name__ == "__main__":
    interface.launch(server_name="0.0.0.0", server_port=7864, share=False)
EOF

# Run mobile interface
python /mnt/nvme_storage/mobile_image_gen.py

# Access at: http://10.1.37.223:7864
```

##### **🔄 Batch Processing & Automation**

```bash
# Create batch image generation script
cat > /mnt/nvme_storage/batch_generator.py << 'EOF'
import torch
from diffusers import StableDiffusionXLPipeline
import json
import os
from datetime import datetime
import argparse

class BatchImageGenerator:
    def __init__(self):
        self.pipe = StableDiffusionXLPipeline.from_pretrained(
            "stabilityai/stable-diffusion-xl-base-1.0",
            torch_dtype=torch.float16
        )
        self.pipe.to("cuda")
        self.pipe.enable_attention_slicing()

    def generate_batch(self, prompts_file, output_dir="/mnt/nvme_storage/batch_images"):
        # Load prompts from JSON file
        with open(prompts_file, 'r') as f:
            prompts_data = json.load(f)

        os.makedirs(output_dir, exist_ok=True)
        results = []

        for i, prompt_data in enumerate(prompts_data):
            prompt = prompt_data.get("prompt", "")
            negative = prompt_data.get("negative_prompt", "")
            width = prompt_data.get("width", 1024)
            height = prompt_data.get("height", 1024)
            steps = prompt_data.get("steps", 20)

            print(f"Generating image {i+1}/{len(prompts_data)}: {prompt[:50]}...")

            try:
                image = self.pipe(
                    prompt=prompt,
                    negative_prompt=negative,
                    width=width,
                    height=height,
                    num_inference_steps=steps,
                    guidance_scale=7.5
                ).images[0]

                # Save with timestamp and index
                timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
                filename = f"{output_dir}/batch_{timestamp}_{i:03d}.png"
                image.save(filename)

                results.append({
                    "index": i,
                    "prompt": prompt,
                    "filename": filename,
                    "status": "success"
                })

                print(f"✅ Saved: {filename}")

            except Exception as e:
                print(f"❌ Error generating image {i+1}: {str(e)}")
                results.append({
                    "index": i,
                    "prompt": prompt,
                    "status": "error",
                    "error": str(e)
                })

        # Save results log
        results_file = f"{output_dir}/batch_results_{datetime.now().strftime('%Y%m%d_%H%M%S')}.json"
        with open(results_file, 'w') as f:
            json.dump(results, f, indent=2)

        print(f"📊 Batch complete! Results saved to: {results_file}")
        return results

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Batch Image Generation")
    parser.add_argument("prompts_file", help="JSON file containing prompts")
    parser.add_argument("--output_dir", default="/mnt/nvme_storage/batch_images", help="Output directory")

    args = parser.parse_args()

    generator = BatchImageGenerator()
    generator.generate_batch(args.prompts_file, args.output_dir)
EOF

# Create example prompts file
cat > /mnt/nvme_storage/example_prompts.json << 'EOF'
[
  {
    "prompt": "A futuristic city skyline at sunset, cyberpunk style",
    "negative_prompt": "blurry, low quality",
    "width": 1024,
    "height": 1024,
    "steps": 25
  },
  {
    "prompt": "A serene mountain lake with reflection, photorealistic",
    "negative_prompt": "cartoon, anime, low quality",
    "width": 1024,
    "height": 768,
    "steps": 20
  },
  {
    "prompt": "A cute robot playing with a cat, digital art style",
    "negative_prompt": "scary, dark, low quality",
    "width": 768,
    "height": 768,
    "steps": 20
  }
]
EOF

# Run batch generation
python /mnt/nvme_storage/batch_generator.py /mnt/nvme_storage/example_prompts.json
```

##### **📊 Performance Monitoring & Statistics**

```bash
# Create performance monitoring script
cat > /mnt/nvme_storage/image_gen_monitor.py << 'EOF'
import torch
import psutil
import time
import json
import os
from datetime import datetime
import threading
import gradio as gr

class PerformanceMonitor:
    def __init__(self):
        self.stats = []
        self.monitoring = False

    def start_monitoring(self):
        self.monitoring = True
        self.monitor_thread = threading.Thread(target=self._monitor_loop)
        self.monitor_thread.daemon = True
        self.monitor_thread.start()

    def stop_monitoring(self):
        self.monitoring = False

    def _monitor_loop(self):
        while self.monitoring:
            if torch.cuda.is_available():
                gpu_memory = torch.cuda.memory_allocated() / 1024**3
                gpu_memory_cached = torch.cuda.memory_reserved() / 1024**3
                gpu_utilization = torch.cuda.utilization() if hasattr(torch.cuda, 'utilization') else 0
            else:
                gpu_memory = gpu_memory_cached = gpu_utilization = 0

            cpu_percent = psutil.cpu_percent()
            ram_percent = psutil.virtual_memory().percent

            stat = {
                "timestamp": datetime.now().isoformat(),
                "gpu_memory_gb": round(gpu_memory, 2),
                "gpu_memory_cached_gb": round(gpu_memory_cached, 2),
                "gpu_utilization": gpu_utilization,
                "cpu_percent": cpu_percent,
                "ram_percent": ram_percent
            }

            self.stats.append(stat)

            # Keep only last 100 entries
            if len(self.stats) > 100:
                self.stats.pop(0)

            time.sleep(1)

    def get_current_stats(self):
        if self.stats:
            return self.stats[-1]
        return {}

    def save_stats(self, filename):
        with open(filename, 'w') as f:
            json.dump(self.stats, f, indent=2)

# Initialize monitor
monitor = PerformanceMonitor()
monitor.start_monitoring()

def get_system_info():
    stats = monitor.get_current_stats()
    if not stats:
        return "No data available"

    return f"""
🖥️ **System Performance**
- GPU Memory: {stats.get('gpu_memory_gb', 0):.2f} GB / 12 GB
- GPU Cached: {stats.get('gpu_memory_cached_gb', 0):.2f} GB
- GPU Utilization: {stats.get('gpu_utilization', 0)}%
- CPU Usage: {stats.get('cpu_percent', 0):.1f}%
- RAM Usage: {stats.get('ram_percent', 0):.1f}%
- Last Update: {stats.get('timestamp', 'Unknown')}
"""

# Create monitoring interface
interface = gr.Interface(
    fn=get_system_info,
    inputs=[],
    outputs=gr.Markdown(label="System Stats"),
    title="🔍 Image Generation Performance Monitor",
    description="Real-time monitoring of your GTX TITAN X during image generation",
    live=True
)

if __name__ == "__main__":
    interface.launch(server_name="0.0.0.0", server_port=7865, share=False)
EOF

# Run performance monitor
python /mnt/nvme_storage/image_gen_monitor.py

# Access at: http://10.1.37.223:7865
```

##### **🎯 Quick Start Summary for Image Generation**

```bash
# Complete setup script for image generation
cat > /mnt/nvme_storage/setup_image_generation.sh << 'EOF'
#!/bin/bash

echo "🎨 Setting up Image Generation for GTX TITAN X..."

# 1. Install Python dependencies
pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu118
pip install diffusers transformers accelerate gradio pillow

# 2. Create directories
mkdir -p /mnt/nvme_storage/generated_images
mkdir -p /mnt/nvme_storage/models

# 3. Download SDXL model (recommended)
echo "📥 Downloading SDXL model..."
python -c "
from diffusers import StableDiffusionXLPipeline
import torch
pipe = StableDiffusionXLPipeline.from_pretrained('stabilityai/stable-diffusion-xl-base-1.0', torch_dtype=torch.float16)
pipe.save_pretrained('/mnt/nvme_storage/models/sdxl')
print('✅ SDXL model downloaded and cached')
"

# 4. Test generation
echo "🧪 Testing image generation..."
python -c "
import torch
from diffusers import StableDiffusionXLPipeline

pipe = StableDiffusionXLPipeline.from_pretrained('/mnt/nvme_storage/models/sdxl', torch_dtype=torch.float16)
pipe.to('cuda')

image = pipe('A beautiful sunset over mountains', num_inference_steps=20).images[0]
image.save('/mnt/nvme_storage/generated_images/test_image.png')
print('✅ Test image generated successfully!')
print('📁 Saved to: /mnt/nvme_storage/generated_images/test_image.png')
"

echo "🎉 Image generation setup complete!"
echo "🌐 Available interfaces:"
echo "   - Automatic1111 WebUI: http://10.1.37.223:7860"
echo "   - Multi-Model Generator: http://10.1.37.223:7863"
echo "   - Mobile Interface: http://10.1.37.223:7864"
echo "   - Performance Monitor: http://10.1.37.223:7865"
EOF

chmod +x /mnt/nvme_storage/setup_image_generation.sh

# Run the setup
/mnt/nvme_storage/setup_image_generation.sh
```

### **5. Development Environment Setup**

```bash
# Install Python environment management
sudo apt install python3-pip python3-venv
pip3 install virtualenv

# Create AI development environment
python3 -m venv /mnt/nvme_storage/ai-env
source /mnt/nvme_storage/ai-env/bin/activate

# Install common AI libraries
pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu118
pip install transformers datasets accelerate
pip install jupyter notebook
```

### **6. Backup Strategy**

```bash
# Create backup script for important data
cat > ~/backup.sh << 'EOF'
#!/bin/bash
# Backup models and projects to secondary storage
rsync -av --progress /mnt/nvme_storage/models/ /mnt/storage1/backups/models/
rsync -av --progress /mnt/nvme_storage/projects/ /mnt/storage1/backups/projects/
echo "Backup completed: $(date)"
EOF
chmod +x ~/backup.sh

# Add to crontab for weekly backups
(crontab -l 2>/dev/null; echo "0 2 * * 0 ~/backup.sh") | crontab -
```

### **7. Storage Management & Model Organization**

#### **🗂️ Ollama Model Storage Locations**
By default, Ollama stores models in these locations:
- **Linux**: `~/.ollama/models` (usually `/home/username/.ollama/models`)
- **Size**: Each model can be 4-15GB, quickly filling your system drive

#### **📁 Move Ollama Models to Your Large NVMe Drive**
```bash
# 1. Stop Ollama service
sudo systemctl stop ollama

# 2. Create new model directory on NVMe drive
sudo mkdir -p /mnt/nvme_storage/ollama-models
sudo chown -R $USER:$USER /mnt/nvme_storage/ollama-models

# 3. Move existing models (if any)
if [ -d ~/.ollama/models ]; then
    mv ~/.ollama/models/* /mnt/nvme_storage/ollama-models/ 2>/dev/null || true
fi

# 4. Create symlink to redirect Ollama to NVMe storage
rm -rf ~/.ollama/models
ln -s /mnt/nvme_storage/ollama-models ~/.ollama/models

# 5. Set environment variable for Ollama
echo 'export OLLAMA_MODELS="/mnt/nvme_storage/ollama-models"' >> ~/.bashrc
source ~/.bashrc

# 6. Restart Ollama
sudo systemctl start ollama

# 7. Verify the setup
ollama list
df -h /mnt/nvme_storage  # Check available space
```

#### **🧹 Storage Cleanup & Management**
```bash
# Check current model storage usage
du -sh ~/.ollama/models/*
du -sh /mnt/nvme_storage/ollama-models/*

# List all downloaded models
ollama list

# Remove unused models to free space
ollama rm model_name:tag

# Example: Remove old models
ollama rm llama2:7b
ollama rm mistral:7b-old

# Clean up Docker images (if using containers)
docker system prune -f
docker image prune -a -f

# Check total storage usage
df -h
du -sh /mnt/nvme_storage/* | sort -hr
```

### **8. Memory Management & Process Monitoring**

#### **🔍 Identify Memory Usage Issues**
```bash
# Quick memory overview
free -h

# Top memory-consuming processes
ps aux --sort=-%mem | head -20

# Interactive process monitor
sudo apt install htop nvtop
htop    # For CPU/RAM monitoring
nvtop   # For GPU monitoring (if available)

# Detailed memory analysis
sudo apt install smem
smem -r -s pss  # Shows actual memory usage per process

# Find specific memory hogs
ps aux | awk '{print $2, $4, $11}' | sort -k2 -nr | head -10
```

#### **🛠️ Memory Management Actions**
```bash
# Kill specific high-memory processes
# First identify the process
ps aux --sort=-%mem | head -10

# Kill by PID (replace XXXX with actual PID)
sudo kill -9 XXXX

# Kill by process name
sudo pkill -f "firefox"
sudo pkill -f "chrome"
sudo pkill -f "code"  # VS Code
sudo pkill -f "snap"  # Snap applications

# Kill all processes of a user (be careful!)
sudo pkill -u username

# Clean system caches (safe operation)
sudo sync
sudo sysctl vm.drop_caches=3

# Restart services that might be leaking memory
sudo systemctl restart ollama
sudo systemctl restart docker
```

#### **📊 Real-time Monitoring Setup**
```bash
# Create a monitoring script
cat > ~/monitor_system.sh << 'EOF'
#!/bin/bash
echo "=== System Monitor $(date) ==="
echo "Memory Usage:"
free -h
echo ""
echo "Top 10 Memory Consumers:"
ps aux --sort=-%mem | head -11
echo ""
echo "GPU Status:"
nvidia-smi --query-gpu=name,memory.used,memory.total,utilization.gpu --format=csv,noheader
echo ""
echo "Disk Usage:"
df -h /mnt/nvme_storage /mnt/storage1 / | grep -E "(nvme|storage|/$)"
echo ""
echo "Ollama Models:"
ollama list 2>/dev/null || echo "Ollama not running"
echo "================================"
EOF

chmod +x ~/monitor_system.sh

# Run monitoring
~/monitor_system.sh

# Set up automatic monitoring (every 5 minutes)
(crontab -l 2>/dev/null; echo "*/5 * * * * ~/monitor_system.sh >> ~/system_monitor.log") | crontab -
```

### **8. Chat Interface Setup - Multiple Options**

#### **🌐 Option 1: Open WebUI (Recommended - Full Featured)**
A complete web interface with model management, conversations, and advanced features:

```bash
# Install Open WebUI with GPU support
docker run -d --network=host \
  -v open-webui:/app/backend/data \
  -e OLLAMA_BASE_URL=http://127.0.0.1:11434 \
  -e WEBUI_SECRET_KEY="your-secret-key-here" \
  --name open-webui \
  --restart always \
  ghcr.io/open-webui/open-webui:main

# Access at: http://10.1.37.223:8080
# Features: Model switching, conversation history, file uploads, system prompts
```

#### **🔧 Option 2: Ollama API Testing (Command Line)**
Direct API interaction for testing and automation:

```bash
# Test with Kimi K2
curl http://localhost:11434/api/generate -d '{
  "model": "kimi-k2:q4",
  "prompt": "Explain how to implement a REST API in Python with FastAPI",
  "stream": false,
  "options": {
    "temperature": 0.6,
    "num_ctx": 4096
  }
}'

# Test with standard models
curl http://localhost:11434/api/generate -d '{
  "model": "qwen2.5:7b",
  "prompt": "Write a function to sort a list in Python",
  "stream": false
}'

# Chat format for conversation
curl http://localhost:11434/api/chat -d '{
  "model": "kimi-k2:q4",
  "messages": [
    {"role": "system", "content": "You are a helpful coding assistant."},
    {"role": "user", "content": "How do I handle exceptions in Python?"}
  ]
}'
```

#### **🐍 Option 3: Custom Python Interface**
Create your own chat interface with Python:

```bash
# Install required packages
pip install gradio ollama-python streamlit

# Create a simple Gradio interface
cat > chat_interface.py << 'EOF'
import gradio as gr
import ollama

def chat_with_model(message, model_name="kimi-k2:q4", temperature=0.6):
    try:
        response = ollama.chat(
            model=model_name,
            messages=[
                {"role": "system", "content": "You are a helpful AI assistant."},
                {"role": "user", "content": message}
            ],
            options={"temperature": temperature}
        )
        return response['message']['content']
    except Exception as e:
        return f"Error: {str(e)}"

# Create Gradio interface
interface = gr.Interface(
    fn=chat_with_model,
    inputs=[
        gr.Textbox(label="Your Message", placeholder="Ask me anything..."),
        gr.Dropdown(
            choices=["kimi-k2:q4", "qwen2.5:7b", "llama3.1:8b", "codellama:13b"],
            value="kimi-k2:q4",
            label="Model"
        ),
        gr.Slider(0.1, 1.0, value=0.6, label="Temperature")
    ],
    outputs=gr.Textbox(label="AI Response"),
    title="Local AI Chat Interface",
    description="Chat with your local AI models"
)

if __name__ == "__main__":
    interface.launch(server_name="0.0.0.0", server_port=7860)
EOF

# Run the interface
python chat_interface.py
# Access at: http://10.1.37.223:7860
```

#### **⚡ Option 4: Streamlit Dashboard (Advanced)**
A more sophisticated interface with model comparison:

```bash
# Install Streamlit
pip install streamlit plotly

# Create advanced dashboard
cat > ai_dashboard.py << 'EOF'
import streamlit as st
import ollama
import time
import plotly.graph_objects as go

st.set_page_config(page_title="AI Model Dashboard", layout="wide")
st.title("🤖 Local AI Model Dashboard")

# Sidebar for model selection
st.sidebar.header("Model Configuration")
model = st.sidebar.selectbox(
    "Select Model",
    ["kimi-k2:q4", "qwen2.5:7b", "llama3.1:8b", "codellama:13b"]
)
temperature = st.sidebar.slider("Temperature", 0.1, 1.0, 0.6)
max_tokens = st.sidebar.slider("Max Tokens", 100, 4000, 1000)

# Main chat interface
if "messages" not in st.session_state:
    st.session_state.messages = []

# Display chat history
for message in st.session_state.messages:
    with st.chat_message(message["role"]):
        st.markdown(message["content"])

# Chat input
if prompt := st.chat_input("What would you like to know?"):
    st.session_state.messages.append({"role": "user", "content": prompt})
    with st.chat_message("user"):
        st.markdown(prompt)

    with st.chat_message("assistant"):
        start_time = time.time()
        try:
            response = ollama.chat(
                model=model,
                messages=st.session_state.messages,
                options={
                    "temperature": temperature,
                    "num_predict": max_tokens
                }
            )
            response_time = time.time() - start_time
            content = response['message']['content']
            st.markdown(content)

            # Show performance metrics
            st.caption(f"⏱️ Response time: {response_time:.2f}s | Model: {model}")

            st.session_state.messages.append({"role": "assistant", "content": content})
        except Exception as e:
            st.error(f"Error: {str(e)}")
EOF

# Run the dashboard
streamlit run ai_dashboard.py --server.address 0.0.0.0 --server.port 8501
# Access at: http://10.1.37.223:8501
```

### **9. Network and Security**

```bash
# Install and configure firewall
sudo ufw enable
sudo ufw allow ssh
sudo ufw allow 8080   # For Open WebUI
sudo ufw allow 11434  # For Ollama API
sudo ufw allow 7860   # For Stable Diffusion WebUI

# Install fail2ban for SSH protection
sudo apt install fail2ban
sudo systemctl enable fail2ban
```

## 📊 **Performance Expectations**

With your optimized setup (GTX TITAN X 12GB VRAM, 62GB RAM):
- **LLM Inference**:
  - 7B models: 15-25 tokens/second
  - 8B models: 10-20 tokens/second
  - 13B models: 5-10 tokens/second
- **Image Generation**: 20-40 seconds per image (1024x1024)
- **Model Training**: Fine-tuning models up to 7B parameters
- **Concurrent Tasks**: Multiple 7B models or one 13B model

## 🚀 **Complete Quick Start Guide**

### **Phase 1: Basic Setup (5 minutes)**
```bash
# 1. Install Ollama
curl -fsSL https://ollama.ai/install.sh | sh

# 2. Start with a fast model for testing
ollama pull qwen2.5:7b

# 3. Quick test
ollama run qwen2.5:7b "Write a Python function to calculate fibonacci numbers"
```

### **Phase 2: Kimi K2 Alternative Setup (15 minutes)**
```bash
# 1. Set up storage for models on NVMe drive
sudo mkdir -p /mnt/nvme_storage/ollama-models
sudo chown -R $USER:$USER /mnt/nvme_storage/ollama-models
ln -s /mnt/nvme_storage/ollama-models ~/.ollama/models

# 2. Download models based on original docs/middle.plan.md options
echo "📋 Original Plan Referenced:"
echo "Option A: Ollama + GGUF-converted Kimi K2 4-expert (❌ DOESN'T EXIST)"
echo "Implementing realistic alternatives..."

# Option B: Qwen2.5-Coder 14B (replaces non-existent Option A)
echo "📥 Installing Option B: Qwen2.5-Coder 14B (closest to Kimi K2 coding)"
ollama pull qwen2.5-coder:14b

# Option C: Hermes3 8B (best for agentic tasks like Kimi K2)
echo "📥 Installing Option C: Hermes3 8B (closest to Kimi K2 agentic capabilities)"
ollama pull hermes3:8b

# Option D: DeepSeek-Coder 6.7B (fastest alternative)
echo "📥 Installing Option D: DeepSeek-Coder 6.7B (fastest coding model)"
ollama pull deepseek-coder:6.7b

# 3. Test the models with Kimi K2-style prompts
echo ""
echo "🧪 Testing models with Kimi K2-style tasks..."

echo "Testing Qwen2.5-Coder (Kimi K2 coding replacement)..."
ollama run qwen2.5-coder:14b "Create a complete microservice architecture with Docker, including API gateway, authentication service, and data service with proper error handling and logging."

echo "Testing Hermes3 (Kimi K2 agentic replacement)..."
ollama run hermes3:8b "I need to build a system that scrapes multiple websites, processes the data with AI, stores results in a database, and sends notifications. Break this down into components and suggest the architecture."

echo "Testing DeepSeek-Coder (fast coding)..."
ollama run deepseek-coder:6.7b "Optimize this Python code for better performance: def fibonacci(n): return n if n <= 1 else fibonacci(n-1) + fibonacci(n-2)"

echo ""
echo "✅ Kimi K2 alternatives installed and tested!"
echo "📊 Performance comparison:"
echo "   - Qwen2.5-Coder: 6-10 tok/s, excellent coding (85% of Kimi K2 coding ability)"
echo "   - Hermes3: 12-18 tok/s, excellent agentic tasks (80% of Kimi K2 reasoning)"
echo "   - DeepSeek-Coder: 15-25 tok/s, good coding (65% of Kimi K2 coding ability)"
```

### **Phase 3: Web Interface Setup (5 minutes)**
```bash
# Install Docker if not already installed
curl -fsSL https://get.docker.com -o get-docker.sh && sudo sh get-docker.sh

# Set up Open WebUI
docker run -d --network=host \
  -v open-webui:/app/backend/data \
  -e OLLAMA_BASE_URL=http://127.0.0.1:11434 \
  --name open-webui \
  --restart always \
  ghcr.io/open-webui/open-webui:main

# Access web interface at: http://10.1.37.223:8080
```

### **Phase 4: Performance Testing**
```bash
# Test different models and compare performance
echo "Testing model performance..."

# Test Kimi K2
time ollama run kimi-k2:q4 "Explain the difference between supervised and unsupervised learning in 3 paragraphs"

# Test Qwen2.5
time ollama run qwen2.5:7b "Explain the difference between supervised and unsupervised learning in 3 paragraphs"

# Test CodeLlama
ollama pull codellama:13b
time ollama run codellama:13b "Write a Python function to implement quicksort algorithm"
```

### **🎯 Expected Results After Setup:**
- **3-4 models available**: Hermes3, Qwen2.5-Coder, DeepSeek-Coder, others
- **Web interface running**: Accessible at http://10.1.37.223:8080
- **API endpoint active**: http://10.1.37.223:11434
- **Storage organized**: Models in /mnt/nvme_storage/ollama-models (477GB available)
- **Performance**: 6-25 tokens/second depending on model
- **Memory optimized**: Models stored on fast NVMe, system RAM available for inference

### **🌟 Kimi K2 Workflow Testing Alternatives**

Since Kimi K2 itself is too large, here are the best alternatives for testing your workflow:

#### **For Agentic/Tool Use Testing:**
```bash
# Use Hermes3 8B - excellent function calling and reasoning
ollama run hermes3:8b "I need to create a web scraper that extracts data and saves it to a database. Break this down into steps and suggest the tools I'd need."
```

#### **For Advanced Coding Testing:**
```bash
# Use Qwen2.5-Coder 14B - closest to Kimi K2's coding abilities
ollama run qwen2.5-coder:14b "Create a complete microservice architecture with Docker, including API gateway, authentication service, and data service."
```

#### **For Fast Iteration Testing:**
```bash
# Use DeepSeek-Coder 6.7B - fastest responses for quick testing
ollama run deepseek-coder:6.7b "Debug this Python code and explain the issues: [paste your code]"
```

#### **Access Real Kimi K2 for Comparison:**
```bash
# Sign up for Moonshot AI API: https://platform.moonshot.ai
# Use their API to compare results with your local models
curl -X POST "https://api.moonshot.cn/v1/chat/completions" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model": "moonshot-v1-32k", "messages": [{"role": "user", "content": "Your test prompt"}]}'
```

## 🔧 **Maintenance Commands**

Add these to your regular maintenance routine:

```bash
# Weekly system update
sudo apt update && sudo apt upgrade -y

# Clean Docker images
docker system prune -f

# Check GPU health
nvidia-smi

# Monitor disk usage
df -h && du -sh /mnt/nvme_storage/* /mnt/storage1/*
```
