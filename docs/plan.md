# Development Plan: VSCode Code Assistant Powered by Kimi K2

_Last updated: 2025-07-19_

## 1. Objective
Build an in-editor coding assistant that leverages Moonshot AI’s Kimi K2 model within Visual Studio Code, providing code generation, refactoring, and debugging support through the Cline extension plus optional custom plugins.

## 2. High-Level Milestones
| # | Milestone | Target Date |
|---|-----------|-------------|
| 1 | Background research on Kimi K2 capabilities & APIs | 19 Jul |
| 2 | Establish local development environment (Node, pnpm, VSCode setup) | 20 Jul |
| 3 | Prototype Kimi K2 API wrapper & quick verification script | 21 Jul |
| 4 | Integrate Cline & configure VSCode workspace settings | 22 Jul |
| 5 | Define project structure & commit skeleton repo | 23 Jul |
| 6 | Implement core assistant commands (explain, suggest, refactor) | 26 Jul |
| 7 | Write unit tests & cost-control utilities | 28 Jul |
| 8 | Beta test in real projects & gather feedback | 30 Jul |

## 3. Detailed Task List
- [ ] **Research**
  - [ ] Read Kimi K2 README & Tool-Calling guide on GitHub
  - [ ] Study benchmark analysis blog: <https://huggingface.co/blog/francesca-petracci/kimi-k2-claude-code>
  - [ ] Compare Cline vs. other extensions (Continue, CodeGPT)
- [ ] **Environment**
  - [ ] Install Node 20, pnpm, Python 3.11, Docker
  - [ ] Install VSCode extensions: Cline, REST Client, ESLint, Prettier, GitLens, DotEnv
  - [ ] Commit `.vscode/settings.json` & optional Dev Container
- [ ] **Prototype**
  - [ ] Create `src/index.ts` with basic chat completion
  - [ ] Validate API key & context window handling
- [ ] **Assistant Features**
  - [ ] Command: “Explain selection”
  - [ ] Command: “Generate tests”
  - [ ] Command: “Refactor to TypeScript”
- [ ] **Quality & Testing**
  - [ ] Add Jest unit tests
  - [ ] Add script to count tokens & estimate cost
- [ ] **Docs**
  - [ ] Update `README.md` with setup, usage, and pricing notes
  - [ ] Record prompting best practices

## 4. Environment Checklist
- [ ] `.env` with `KIMI_API_KEY`
- [ ] `package.json` & `tsconfig.json`
- [ ] VSCode presents “Cline connected to Kimi K2” in status bar
- [ ] `pnpm dev` prints greeting from Kimi

## 5. Useful References
- Moonshot AI Kimi K2 GitHub: <https://github.com/MoonshotAI/Kimi-K2>
- Cline: <https://cline.bot/> / <https://github.com/cline/cline>
- HuggingFace blog comparison w/ Claude: <https://huggingface.co/blog/francesca-petracci/kimi-k2-claude-code>
- Medium tutorial: <https://medium.com/@lmpo/kimi-k2-in-vs-code-with-cline-63fe63022f6f>

---

*Feel free to edit this plan directly or leave comments inline.*
