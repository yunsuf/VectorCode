#!/bin/bash

###############################################################################
# Server Status and GPU Setup Script                                         #
# Connects to remote server, checks hardware, and installs GPU drivers       #
###############################################################################

# Server configuration
SERVER_IP="10.1.37.223"
USERNAME="halis"
PASSWORD="ubuntu1"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to execute commands on remote server
execute_remote() {
    local command="$1"
    sshpass -p "$PASSWORD" ssh -o StrictHostKeyChecking=no "$USERNAME@$SERVER_IP" "$command"
}

# Function to check if server is reachable
check_server_connectivity() {
    print_status "Checking server connectivity..."
    if ping -c 1 "$SERVER_IP" >/dev/null 2>&1; then
        print_success "Server $SERVER_IP is reachable"
    else
        print_error "Server $SERVER_IP is not reachable"
       
    fi
}

# Function to check SSH connectivity
check_ssh_connectivity() {
    print_status "Testing SSH connection..."
    if execute_remote "echo 'SSH connection successful'" >/dev/null 2>&1; then
        print_success "SSH connection established"
    else
        print_error "SSH connection failed. Please check credentials."
        exit 1
    fi
}

# Function to check system specifications
check_system_specs() {
    print_status "Collecting system specifications..."
    
    # Create remote script for system check
    local remote_script='
    ###############################################################################
    # System Specifications Check                                                 #
    ###############################################################################
    
    echo "=== SYSTEM INFORMATION ==="
    
    # Total system RAM (GiB)
    if command -v free >/dev/null; then
        TOTAL_RAM_GB=$(free -g | awk "/^Mem:/ {print \$2}")
    else
        TOTAL_RAM_GB=$(($(cat /proc/meminfo | grep MemTotal | awk "{print \$2}")/1024/1024))
    fi
    
    # CPU model & core count
    if command -v lscpu >/dev/null; then
        CPU_MODEL=$(lscpu | grep "Model name" | cut -d ":" -f2 | xargs)
        CPU_CORES=$(lscpu | grep "^CPU(s):" | awk "{print \$2}")
    else
        CPU_MODEL=$(cat /proc/cpuinfo | grep "model name" | head -1 | cut -d ":" -f2 | xargs)
        CPU_CORES=$(nproc)
    fi
    
    # Disk usage
    DISK_USAGE=$(df -h / | awk "NR==2 {print \$3\"/\"\$2\" (\"\$5\" used)\"}")

    # System uptime
    UPTIME=$(uptime -p)

    # OS information
    OS_INFO=$(cat /etc/os-release | grep PRETTY_NAME | cut -d "=" -f2 | tr -d "\"")

    echo "OS: $OS_INFO"
    echo "RAM: ${TOTAL_RAM_GB} GiB"
    echo "CPU: ${CPU_MODEL} (${CPU_CORES} cores)"
    echo "Disk: $DISK_USAGE"
    echo "Uptime: $UPTIME"

    echo ""
    echo "=== DETAILED DISK ANALYSIS ==="
    echo "All mounted filesystems:"
    df -h

    echo ""
    echo "All block devices:"
    lsblk

    echo ""
    echo "Available disk devices:"
    sudo fdisk -l 2>/dev/null | grep -E "^Disk /dev" | head -10

    echo ""
    echo "LVM Information (if applicable):"
    if command -v pvs >/dev/null 2>&1; then
        echo "Physical Volumes:"
        sudo pvs 2>/dev/null || echo "No LVM physical volumes found"
        echo "Volume Groups:"
        sudo vgs 2>/dev/null || echo "No LVM volume groups found"
        echo "Logical Volumes:"
        sudo lvs 2>/dev/null || echo "No LVM logical volumes found"
    else
        echo "LVM tools not available"
    fi

    echo ""
    echo "Unmounted filesystems with labels:"
    sudo blkid 2>/dev/null | grep -v "$(df 2>/dev/null | grep "^/dev" | cut -d" " -f1 | tr "\n" "|" | sed "s/|$//")" || echo "No unmounted filesystems with labels found"
    '
    
    execute_remote "$remote_script"
}

# Function to check GPU status and type
check_gpu_status() {
    print_status "Checking GPU status..."
    
    local gpu_check_script='
    echo "=== GPU INFORMATION ==="
    
    GPU_NAME="None detected"
    VRAM_GB=0
    GPU_DRIVER_STATUS="Not installed"
    GPU_TYPE="unknown"
    
    # Check for NVIDIA GPU
    if lspci | grep -i nvidia >/dev/null 2>&1; then
        GPU_TYPE="nvidia"
        echo "NVIDIA GPU detected in system"
        
        if command -v nvidia-smi >/dev/null; then
            GPU_NAME=$(nvidia-smi --query-gpu=name --format=csv,noheader | head -n1)
            VRAM_GB=$(nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits | head -n1)
            VRAM_GB=$((VRAM_GB/1024))
            GPU_DRIVER_STATUS="Installed and working"
            DRIVER_VERSION=$(nvidia-smi --query-gpu=driver_version --format=csv,noheader | head -n1)
            echo "Driver Version: $DRIVER_VERSION"
        else
            echo "NVIDIA drivers not installed or not working"
            GPU_DRIVER_STATUS="Not installed"
        fi
    # Check for AMD GPU
    elif lspci | grep -i amd | grep -i vga >/dev/null 2>&1; then
        GPU_TYPE="amd"
        echo "AMD GPU detected in system"
        GPU_NAME=$(lspci | grep -i amd | grep -i vga | head -1)
        
        if command -v rocm-smi >/dev/null; then
            GPU_DRIVER_STATUS="ROCm installed"
        else
            GPU_DRIVER_STATUS="ROCm not installed"
        fi
    # Check for Intel GPU
    elif lspci | grep -i intel | grep -i vga >/dev/null 2>&1; then
        GPU_TYPE="intel"
        echo "Intel GPU detected in system"
        GPU_NAME=$(lspci | grep -i intel | grep -i vga | head -1)
    else
        echo "No discrete GPU detected"
    fi
    
    echo "GPU Type: $GPU_TYPE"
    echo "GPU Name: $GPU_NAME"
    echo "VRAM: ${VRAM_GB} GiB"
    echo "Driver Status: $GPU_DRIVER_STATUS"
    
    # Export variables for use in driver installation
    echo "export GPU_TYPE=$GPU_TYPE" > /tmp/gpu_info.sh
    echo "export GPU_DRIVER_STATUS=\"$GPU_DRIVER_STATUS\"" >> /tmp/gpu_info.sh
    '
    
    execute_remote "$gpu_check_script"
}

# Function to install NVIDIA drivers
install_nvidia_drivers() {
    print_status "Installing NVIDIA drivers..."
    
    local nvidia_install_script='
    # Update package list
    sudo apt update
    
    # Install required packages
    sudo apt install -y ubuntu-drivers-common
    
    # Detect and install recommended NVIDIA driver
    sudo ubuntu-drivers autoinstall
    
    # Alternative method if autoinstall fails
    if ! command -v nvidia-smi >/dev/null; then
        echo "Trying alternative installation method..."
        sudo apt install -y nvidia-driver-535 nvidia-dkms-535
    fi
    
    echo "NVIDIA driver installation completed. Reboot may be required."
    '
    
    execute_remote "$nvidia_install_script"
}

# Function to install AMD drivers (ROCm)
install_amd_drivers() {
    print_status "Installing AMD ROCm drivers..."
    
    local amd_install_script='
    # Add ROCm repository
    wget -q -O - https://repo.radeon.com/rocm/rocm.gpg.key | sudo apt-key add -
    echo "deb [arch=amd64] https://repo.radeon.com/rocm/apt/debian/ ubuntu main" | sudo tee /etc/apt/sources.list.d/rocm.list
    
    # Update package list
    sudo apt update
    
    # Install ROCm
    sudo apt install -y rocm-dkms rocm-libs rocm-dev rocm-utils
    
    # Add user to render group
    sudo usermod -a -G render,video $USER
    
    echo "AMD ROCm installation completed. Reboot may be required."
    '
    
    execute_remote "$amd_install_script"
}

# Function to install GPU drivers based on detected type
install_gpu_drivers() {
    print_status "Checking if GPU drivers need to be installed..."
    
    # Get GPU info from remote server
    local gpu_info=$(execute_remote "source /tmp/gpu_info.sh 2>/dev/null; echo \$GPU_TYPE:\$GPU_DRIVER_STATUS")
    local gpu_type=$(echo "$gpu_info" | cut -d: -f1)
    local driver_status=$(echo "$gpu_info" | cut -d: -f2)
    
    if [[ "$driver_status" == *"Not installed"* ]]; then
        case "$gpu_type" in
            "nvidia")
                print_warning "NVIDIA GPU detected but drivers not installed"
                read -p "Install NVIDIA drivers? (y/n): " -n 1 -r
                echo
                if [[ $REPLY =~ ^[Yy]$ ]]; then
                    install_nvidia_drivers
                fi
                ;;
            "amd")
                print_warning "AMD GPU detected but ROCm not installed"
                read -p "Install AMD ROCm drivers? (y/n): " -n 1 -r
                echo
                if [[ $REPLY =~ ^[Yy]$ ]]; then
                    install_amd_drivers
                fi
                ;;
            *)
                print_warning "GPU detected but no specific drivers available for automatic installation"
                ;;
        esac
    else
        print_success "GPU drivers are already installed and working"
    fi
}

# Function to provide recommendations based on hardware
provide_recommendations() {
    print_status "Analyzing hardware and providing recommendations..."
    
    local recommendation_script='
    source /tmp/gpu_info.sh 2>/dev/null
    
    echo "=== HARDWARE RECOMMENDATIONS ==="
    
    # Get VRAM info if available
    VRAM_GB=0
    if command -v nvidia-smi >/dev/null; then
        VRAM_GB=$(nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits | head -n1)
        VRAM_GB=$((VRAM_GB/1024))
    fi
    
    if (( VRAM_GB >= 24 )); then
        echo "✅ You can run Kimi-K2 32-expert (full model) via Docker + vLLM."
        echo "   Expected performance: 20-30 tok/s"
    elif (( VRAM_GB >= 10 )); then
        echo "✅ You can run Kimi-K2 4-expert GGUF locally with Ollama."
        echo "   Expected performance: 5-10 tok/s"
    elif [[ "$GPU_TYPE" != "unknown" && "$GPU_TYPE" != "" ]]; then
        echo "⚠️  GPU detected but VRAM <10 GiB or drivers not working properly."
        echo "   You may run quantized models on CPU if you have ≥16 GiB RAM."
        echo "   Expected performance: 1-2 tok/s"
    else
        echo "⚠️  No discrete GPU detected."
        echo "   CPU-only inference available with ≥16 GiB RAM."
        echo "   Expected performance: 1-2 tok/s"
    fi
    '
    
    execute_remote "$recommendation_script"
}

# Main execution
main() {
    echo "====================================================================="
    echo "           Server Status and GPU Setup Script"
    echo "====================================================================="
    echo "Target Server: $SERVER_IP"
    echo "Username: $USERNAME"
    echo "====================================================================="
    
    # Check if sshpass is installed
    if ! command -v sshpass >/dev/null; then
        print_error "sshpass is required but not installed."
        print_status "Install it with: sudo apt install sshpass (Ubuntu/Debian) or brew install sshpass (macOS)"
        exit 1
    fi
    
    check_server_connectivity
    check_ssh_connectivity
    check_system_specs
    check_gpu_status
    install_gpu_drivers
    provide_recommendations
    
    print_success "Server check completed!"
    print_status "If drivers were installed, you may need to reboot the server for changes to take effect."
}

# Run main function
main "$@"
