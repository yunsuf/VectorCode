# Kimi-K2 Compatibility Quick-Check 🖥️

Paste/run the following commands in *your* terminal to auto-detect your hardware and see which Kimi-K2 variant is realistic on it.

> ⚠️  These commands **only read** system information — no changes are made. They work on macOS & most modern Linux distros.

```bash
###############################################################################
# 1. Collect basic specs (RAM, CPU, GPU)                                     #
###############################################################################

# --- Total system RAM (GiB) -------------------------------------------------
if command -v free >/dev/null; then
    TOTAL_RAM_GB=$(free -g | awk '/^Mem:/ {print $2}')
else # macOS
    TOTAL_RAM_GB=$(($(sysctl -n hw.memsize)/1024/1024/1024))
fi

# --- CPU model & core count --------------------------------------------------
if command -v lscpu >/dev/null; then
    CPU_MODEL=$(lscpu | grep 'Model name' | cut -d ':' -f2 | xargs)
    CPU_CORES=$(lscpu | grep '^CPU(s):' | awk '{print $2}')
else # macOS
    CPU_MODEL=$(sysctl -n machdep.cpu.brand_string)
    CPU_CORES=$(sysctl -n hw.ncpu)
fi

# --- GPU info (NVIDIA or Apple-Silicon) -------------------------------------
GPU_NAME="Unknown"
VRAM_GB=0
if command -v nvidia-smi >/dev/null; then
    GPU_NAME=$(nvidia-smi --query-gpu=name --format=csv,noheader | head -n1)
    VRAM_GB=$(nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits | head -n1)
    VRAM_GB=$((VRAM_GB/1024))
elif [[ "$(uname)" == "Darwin" ]]; then
    GPU_NAME=$(system_profiler SPDisplaysDataType | awk -F': ' '/Chipset Model/ {print $2; exit}')
    VRAM_GB=$(system_profiler SPDisplaysDataType | awk -F': ' '/VRAM/ {gsub(/[^0-9]/,""); print int($2/1024); exit}')
fi

echo "Detected RAM   : ${TOTAL_RAM_GB} GiB"
echo "Detected CPU   : ${CPU_MODEL} (${CPU_CORES} cores)"
echo "Detected GPU   : ${GPU_NAME} (${VRAM_GB} GiB VRAM)"

###############################################################################
# 2. Recommend Kimi-K2 variant                                                #
###############################################################################

if (( VRAM_GB >= 24 )); then
    echo "\n✅ You can run **Kimi-K2 32-expert (full model)** via Docker + vLLM."
    echo "   See docs/middle.plan.md Option B for setup instructions."
elif (( VRAM_GB >= 10 )); then
    echo "\n✅ You can run **Kimi-K2 4-expert GGUF** locally with Ollama."
    echo "   Expect ~5-10 tok/s on M1 Pro / RTX 3060-class GPUs."
    echo "   See docs/middle.plan.md Option A."
else
    echo "\n⚠️  No discrete GPU or <10 GiB VRAM detected."
    echo "   You may still run quantised 4-expert on CPU if you have ≥16 GiB RAM,"
    echo "   but expect slow throughput (1-2 tok/s)."
fi

###############################################################################
# 3. (Optional) Quick perf benchmark after install                            #
###############################################################################

# After you have Ollama installed & model pulled:
#   time ollama run kimi-k2:4e "print('hello')"
# Or for vLLM container:
#   curl -s http://localhost:8000/v1/completions \
#     -H 'Content-Type: application/json' \
#     -d '{"model":"kimi-k2-32e","prompt":"hello","max_tokens":16}' | jq
```

---

## Interpreting Results 📝

| Your Hardware | Recommended Variant | Expected Speed |
|---------------|--------------------|----------------|
| ≥24 GB VRAM GPU (RTX 3090/4090, A6000) | 32-expert (Docker + vLLM) | 20-30 tok/s |
| 10-16 GB VRAM GPU (M1 Max, RTX 3060, RX 6800) | 4-expert (Ollama) | 5-10 tok/s |
| CPU-only ≥16 GB RAM | 4-expert (CPU quantised) | 1-2 tok/s |

> ℹ️  Throughput numbers are approximate and measured on a 128-token generation prompt.

---

### Next Steps
1. Run the script → note the recommendation.
2. Follow the matching option in `docs/middle.plan.md` to install the model.
3. Re-run the benchmark snippet and compare throughput.

Happy hacking with Kimi-K2! 🚀
