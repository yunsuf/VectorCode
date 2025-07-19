# Minimal Development Plan: MVP Kimi K2 Assistant in VS Code

_Last updated: 2025-07-19_

## Objective
Achieve a working **minimum viable product (MVP)** that lets you chat with Kimi K2 directly inside VS Code in one working session.

## Deliverables
1. **VS Code Extension Setup** – Cline installed and connected to Kimi K2.
2. **Environment Config** – `KIMI_API_KEY` stored in `.env`, `package.json` ready.
3. **Hello-Kimi Test** – Run a simple chat request from a script (`pnpm dev`) and via Cline panel.
4. **Quick-Start Guide** – 1-page README for teammates.

## Tasks & Sequencing
| # | Task | ETA |
|---|------|-----|
| 1 | Obtain Kimi K2 API key | 30 min |
| 2 | Install Node 20 & pnpm | 15 min |
| 3 | Install VS Code extensions: Cline, DotEnv | 10 min |
| 4 | Clone / init repo `kimi-assistant` | 5 min |
| 5 | Add `.env` with `KIMI_API_KEY` & optional `KIMI_API_BASE` | 5 min |
| 6 | Create `src/index.ts` verification script (see README) | 15 min |
| 7 | Add `package.json`, `tsconfig.json`, run `pnpm install` | 10 min |
| 8 | Run `pnpm dev` – ensure greeting appears | 5 min |
| 9 | Use Cline chat sidebar – confirm code suggestions | 10 min |
|10 | Write brief README Quick-Start | 20 min |

_Total time: ~2 hrs_

## Acceptance Criteria
- `pnpm dev` prints a valid Kimi response.
- Cline shows "Connected to kimi-k2" in VS Code status bar.
- README contains setup, run, and basic troubleshooting.

> Once this MVP is stable, proceed to the comprehensive plan (`docs/bigger.plan.md`) for advanced functionality.

---

## Why Kimi K2?
- **Exceptional Code Generation** across multiple languages thanks to a trillion-parameter MoE architecture.
- **Advanced Reasoning** abilities useful for debugging and architectural decisions.
- **128 K-token Context Window** to handle very large repositories.
- **Agentic Workflows**: can break complex tasks into smaller autonomous steps.

## Prerequisites (from Hugging Face guide)
- OpenRouter (or Moonshot) API key.
- Node.js ≥ 18 and a package manager (`pnpm` recommended).
- Git.
- Visual Studio Code (with Cline extension).

## Quick Environment Setup
1. Sign up at [OpenRouter](https://openrouter.ai/) → create API key.
2. Save it in `.env` as `OPENROUTER_API_KEY`.
3. `brew install pnpm` (or `npm i -g pnpm`).
4. `pnpm install` in repo root.
5. VS Code → Cline settings:
   - API Base: `https://openrouter.ai/api/v1`
   - Default Model: `kimi-k2-0711-preview`

## Advanced Usage Tips
- Use Claude Code Router locally to route short prompts to a local Kimi checkpoint and long prompts to cloud.
- Enable **agent mode** in Cline to allow automatic multi-step refactors.
- Monitor token usage in the Cline status bar to keep costs low.
