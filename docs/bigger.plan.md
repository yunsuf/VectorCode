# Comprehensive Development Plan: Advanced Kimi K2-Powered Assistant for VS Code

_Last updated: 2025-07-19_

---

## 1. Approaches Considered
The table below summarises **10+ alternative ways** to build an AI coding assistant inside VS Code, highlighting key trade-offs.  
(★ = strength, ✖ = weakness)

| # | Approach | Model / API | Ext/Framework | Offline? | Cost | Pros | Cons |
|---|----------|-------------|---------------|---------|------|------|------|
| 1 | **Cline + Kimi K2** _(chosen)_ | Kimi K2 (OpenAI-compat) | Cline ext | Cloud | $ | ★ 128K ctx, tool-calling, OSS | Newer ecosystem |
| 2 | Continue + OpenAI GPT-4o | GPT-4o | Continue ext | Cloud | $$$ | Mature agent loop | Expensive, 128K cap |
| 3 | Cursor + Claude 3 Sonnet | Claude API | Cursor IDE fork | Cloud | $$ | Deep codebase indexing | Closed-source ext |
| 4 | GitHub Copilot Chat | GPT-4o / proprietary | Copilot ext | Cloud | $$ | Official GitHub integ. | No tool-calling |
| 5 | AWS CodeWhisperer | Titan / proprietary | AWS ext | Cloud | $ | Free tier | Limited languages |
| 6 | Codeium (Windsurf) | Small mix (OSS) | Codeium ext | Cloud | Free | Fast, open | Limited agent features |
| 7 | Tabnine Local | Tabnine GGML | Tabnine ext | Local | One-off | Offline | Small ctx, accuracy |
| 8 | LocalCodeAgent (Ollama + Code Llama 70B) | Code Llama | Custom | Local | Free | No data leave PC | GPU heavy |
| 9 | Polaris (LangSmith agents) | Mix (OpenAI / Anthropic) | Custom ext | Cloud | $$ | Flexible | Requires infra |
|10 | StackStorm DevPilot | Llama 3 70B | DevPilot ext | Cloud | $ | Dev-ops automations | Narrow scope |
|11 | VSCode native Copilot (open-sourced) | GPT-4o | Built-in | Cloud | $$ | Bundled, MS support | Less extensible |

**Verdict:** _Cline + Kimi K2_ offers the best balance of open-source extensibility, agentic abilities, large context, and competitive pricing. We will base the advanced plan on this combo, layered with custom plugins where needed.

---

## 2. Project Vision
Create a **full-featured AI pair-programmer** that can:
1. Provide inline and chat-based code suggestions.
2. Run agent loops to refactor, generate tests, and fix bugs end-to-end.
3. Understand large codebases via 128K ctx and on-disk RAG chunks.
4. Execute terminal commands (with safeguards) directly from chat.
5. Track token usage and cost in real time.
6. Support multiple models (fallback to local Llama models offline).

---

## 3. Roadmap & Timeline
| Phase | Target Date | Key Deliverables |
|-------|-------------|------------------|
| **P0 MVP** | 21 Jul | Minimal plan complete (see `minimal.plan.md`) |
| **P1 Foundations** | 25 Jul | • Clean repo skeleton  • Dev Container  • Cline configured  • API wrapper package |
| **P2 Core Features** | 31 Jul | • Slash-commands: explain, generate-tests, refactor  • Cost tracker  • Token smart-truncation |
| **P3 Agent Loops** | 7 Aug | • Auto-fix CI errors  • Multi-step refactor workflow  • Tool-calling demos |
| **P4 RAG & Context** | 14 Aug | • Code-aware chunker  • Embedding store (Chroma)  • Retrieval middleware |
| **P5 Multi-Model** | 21 Aug | • Local Llama fallback via Ollama  • Dynamic model router |
| **P6 Quality & Docs** | 25 Aug | • Jest/e2e tests  • Benchmarks vs Copilot  • Full docs & blog post |

---

## 4. Detailed Backlog
### 4.1 CLI / Scripts
- `scripts/chat.ts` – REPL with streaming output.
- `scripts/token-usage.ts` – summarise monthly spend.

### 4.2 VS Code Extension Config
- `.vscode/settings.json` defaults for Cline.
- Tasks.json to auto-run `pnpm dev`.

### 4.3 Core Slash-Commands
| Cmd | Description |
|-----|-------------|
| `Explain Selection` | Return natural-language explanation of highlighted code. |
| `Generate Tests` | Produce Jest / pytest tests for current file. |
| `Refactor To TS` | Convert JS/py to idiomatic TypeScript where possible. |
| `Fix Lints` | Run ESLint fix suggestions via Kimi. |

### 4.4 Agent Workflows
- **Auto-Bug-Fix:** Monitor compile/test errors → propose patch → open PR.
- **Feature-Branch Wizard:** Given a GitHub issue, scaffold branch & initial commits.

### 4.5 Retrieval-Augmented Generation
- Chunk codebase with tiktoken (8K char overlap).
- Store embeddings in Chroma; feed top-K chunks to Kimi.

### 4.6 Safety & Governance
- Command execution gated by confirmation unless on allow-list.
- Red-team prompts to test jailbreak resistance.

---

## 5. Repository Layout (proposed)
```
/ (monorepo root)
 ├─ packages/
 │   ├─ vscode-ext/          # extension source
 │   └─ core-sdk/            # Kimi wrapper & agent logic
 ├─ scripts/
 ├─ .vscode/
 ├─ docs/
 │   ├─ minimal.plan.md
 │   └─ bigger.plan.md    ← you are here
 └─ README.md
```

---

## 6. Acceptance Criteria for P3 (agent loops)
- Given a failing Jest test, assistant auto-fixes code to green within 3 iterations.
- Cost per run ≤ $0.08.

---

## 7. Open Questions
1. Will we need org-wide proxy caching for Kimi API?  
2. How to persist conversation context across VSCode reloads?  
3. Which license (MIT vs Apache-2.0) for extension?

---

*Please review and suggest adjustments. After approval we will break this into GitHub issues.*
