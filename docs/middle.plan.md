# Middle-Tier Plan: Local Kimi K2 Setup & Hybrid Workflow

_Last updated: 2025-07-19_

## Objective
Run Kimi K2 **locally** (or via a LAN-hosted container) for low-latency, private coding assistance while maintaining the option to fall back to the cloud API when needed.

## Rationale
• Offline capability, no code leaves laptop.  
• Lower variable costs once model weights are downloaded.  
• Full control for fine-tuning and custom system prompts.

## Two Local Deployment Options
| Option | Stack | Pros | Cons |
|--------|-------|------|------|
| A | **Ollama + GGUF-converted Kimi K2 4-expert** | One-liner install, Apple-Silicon optimised | 4-expert checkpoint (<20 B params) slightly lower quality |
| B | **Docker + vLLM + Full 32-expert Kimi K2** | Nearly cloud parity, supports 128 K ctx with Flash-Attention 3 | Needs ≥24 GB VRAM or 64 GB RAM + swap |
| C | **KTransformers + GGUF (KVCache-ai)** | Allows advanced optimizations & NUMA tuning | Requires 600 GB RAM (!) and setup complexity |

We’ll start with Option A (works on most laptops) and later document Option B for workstations/servers.

---

## Prerequisites
- macOS or Linux with ≧ 16 GB RAM
- Git, Docker Desktop (for Option B)
- VS Code with Cline extension
- 40 GB free disk space (for full weights)

---

## Step-by-Step
### 1  Install Ollama (Option A)
```bash
brew install ollama
ollama run kimi-k2:4e
```
The first run pulls the 4-expert checkpoint (~10 GB) and starts a local REST server at `http://localhost:11434`.

### 2  Configure Cline to Point to Local Endpoint
Open VS Code → Settings → `Cline › Agent: Api Base` = `http://localhost:11434/v1`  
Model ID: `kimi-k2-4e`  
API key can be any placeholder (not validated).

### 3  Verify
Open a file, select code, trigger **Explain Selection**. Response should stream from local model (watch `ollama serve` logs).

### 4  (Advanced) Full 32-Expert via Docker
```bash
git clone https://github.com/moonshotai/kimi-k2-docker
cd kimi-k2-docker
./scripts/pull-weights.sh   # downloads shards (~30 GB)
docker compose up -d
```
Endpoint defaults to `http://localhost:8000/v1`. Update Cline accordingly.

### 5  Ultra-Scale Deployment via KTransformers (Option C)
Referencing [KVCache-ai Kimi-K2-Instruct-GGUF](https://huggingface.co/KVCache-ai/Kimi-K2-Instruct-GGUF) and [KTransformers docs](https://github.com/kvcache-ai/ktransformers/blob/main/doc/en/Kimi-K2.md):
```bash
# 1. Download quantized GGUF files (~35 GB)
huggingface-cli download --resume-download KVCache-ai/Kimi-K2-Instruct-GGUF

# 2. Install KTransformers
pip install ktransformers  # or follow full guide for CUDA build

# 3. Launch inference server
python -m ktransformers.server.main \
  --port 10002 \
  --model_path path/to/model-config.safetensors \
  --gguf_path path/to/gguf/ \
  --max_new_tokens 1024 --cache_lens 32768
```
Endpoint becomes `http://localhost:10002/v1` (OpenAI compatible).

Update Cline settings accordingly.

---

## Hybrid Routing (Local + Cloud)
Use Claude Code Router to route short prompts to local model and heavy 128 K-ctx tasks to cloud:
```bash
git clone https://github.com/musistudio/claude-code-router
cd claude-code-router
npm install
cp .env.example .env  # set OPENROUTER_API_KEY
tsc && node dist/index.js
```
Add rule in `config.ts`:
```ts
if (prompt.length < 3000) return 'local:kimi-k2-4e';
return 'remote:kimi-k2-0711-preview';
```
Point Cline `API Base` to the router (`http://localhost:3000/v1`).

---

## Acceptance Criteria
- Ollama or Docker container running locally, responds <2 s for 30-token prompts.
- Cline can switch between local and cloud via settings.
- Dev can work offline with >80 % quality of cloud.

---

## Mermaid Diagram Preview Tips
VS Code does not render Mermaid by default in Markdown preview. Options:
1. Install extension **"Markdown Preview Mermaid Support"** or **"vscode-mermaid-preview"** then use `Ctrl+Shift+V`.
2. Alternatively store raw diagram in `.mmd` files (created alongside) and use the **"Mermaid Diagram"** extension to open it.
3. For static docs, convert to SVG/PNG via CLI: `pnpm dlx @mermaid-js/mermaid-cli -i docs/diagrams/assistant-flow.mmd -o docs/diagrams/assistant-flow.svg`.

