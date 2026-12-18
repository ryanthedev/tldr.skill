# tldr

Action-first, plain-English output rules for coding agents — combining the structure of [`ayghri/i-have-adhd`](https://github.com/ayghri/i-have-adhd) with the structural writing rules of **ASD-STE100 (Simplified Technical English)**.

## Why

Coding agents bury answers under preamble, process narration, hedges, and closing fluff. A short always-on communication rule fixes reply structure without cutting engineering depth.

| Before | After (`tldr`) |
| --- | --- |
| "Great question! Let me think about this. Your auth flow has a few moving pieces: the middleware, token verification, and cookie handling. Looking at `src/auth.ts`, `verifyToken` around lines 42–58 seems to use an older `jsonwebtoken` API. One approach would be to update it and rerun tests. Hope this helps! Let me know if you want to dig deeper." | Edit `src/auth.ts:42-58` to update `verifyToken` for `jsonwebtoken` v9.<br><br>1. Open `src/auth.ts`.<br>2. Replace `verifyToken` (lines 42–58) with the snippet below.<br>3. Run `npm test -- auth.spec.ts`.<br><br>If any test fails, paste the first failing line. |

## What's Inside

- **`output-styles/tldr.md`** — Claude Code output style (`keep-coding-instructions: true`). Runs in Claude Code's system prompt, so it has higher priority than `CLAUDE.md` and does not fight built-in formatting defaults.
- **`RULE.md`** — Plain Markdown rule block for `~/.gemini/GEMINI.md`, `~/.codex/AGENTS.md`, or `~/.claude/CLAUDE.md`.
- **`skills/tldr/SKILL.md`** — On-demand skill for `/tldr` invocation.
- **`install.sh`** — Idempotent installer for Claude Code, Gemini (`agy`), and Codex.

## Install

### Option 1: One-command install (Claude Code, Gemini, Codex)

```bash
git clone https://github.com/ryanthedev/tldr.skill.git
cd tldr.skill
./install.sh          # auto-detects ~/.claude, ~/.gemini, ~/.codex
```

Pass explicit flags if needed: `./install.sh --claude`, `./install.sh --gemini`, `./install.sh --codex`, or `./install.sh --all`.

### Option 2: Claude Code Plugin Marketplace

```bash
/plugin marketplace add ryanthedev/rtd-claude-inn
/plugin install tldr@rtd
```

Then activate the bundled output style in Claude Code with `/output-style tldr`.

### Option 3: Manual copy

- **Claude Code:** Copy `output-styles/tldr.md` to `~/.claude/output-styles/tldr.md` and set `"outputStyle": "tldr"` in `~/.claude/settings.json`.
- **Gemini / Antigravity:** Append `RULE.md` to `~/.gemini/GEMINI.md`.
- **Codex:** Append `RULE.md` to `~/.codex/AGENTS.md`.

## Design Choices

- **Chat replies only:** Scoped so brevity never leaks into code, commits, docs, or structured output.
- **Communication only:** Explicitly separates reply length from investigation, testing, and verification depth.
- **Structural STE100, no 900-word dictionary:** Keeps the ~7 structural clarity rules (short sentences, active verbs, conditions before commands, consistent terms) without banning normal software idioms.
- **Soft targets, not brittle caps:** Uses ~20-word sentences and ~5-item groups as anchors; groups long lists instead of silently dropping findings.
- **No bad-news suppression:** Failures, skipped checks, uncertainty, and security or data-loss risks stay visible.

## Credits

Inspired by [`ayghri/i-have-adhd`](https://github.com/ayghri/i-have-adhd) and **ASD-STE100 Simplified Technical English**.

## License

MIT
