# lets

Locate · Edit · Transform · Show: a file-operations CLI for coding agents. One Bash call reads,
locates, edits or transforms several files and returns bounded, numbered output whose footer
names everything left out, so no follow-up call is needed. Rust, one static binary per OS and
arch, no index, no daemon, no config file.

## Commands
| Command | Does |
|---|---|
| `just build` | debug build |
| `just fmt` | `cargo +nightly fmt`: the formatter runs on the pinned nightly because `rustfmt.toml` uses nightly-only options; the code still builds on stable |
| `just test` | `cargo nextest run`: unit, property, trycmd, scenarios, hook corpus, bytes, snapshots |
| `just lint` | `cargo +nightly fmt --check`, `cargo clippy --all-targets -D warnings`, `cargo-deny`, `cargo-machete`, `scripts/deps-gate.sh` |
| `just check` | `lint` then `test`; the pre-commit and CI gate |
| `just docs` | regenerate `docs/examples/` from passing trycmd cases |
| `just site` | `bun install --frozen-lockfile` and build the website in `site/` to `site/dist/` |
| `just site-check` | `site`, then check the built site; not part of `check`; CI runs it in `ci.yml` and `site.yml` |
| `just bench-gate` | wall-clock and allocation gates against `bench/gates.rs` |
| `just bench-baseline` | regenerate `bench/baselines/`; the diff is reviewed |
| `just smoke-agent` | real `claude -p`, two arms, on demand; never CI |
| `just release-check` | musl static build, binary size, `dist plan` |
| `command claude plugin validate mod` / `command claude plugin test mod` | the mod's own checks; local, needs `claude` |
| `LETS_LIVE_SMOKE=1 cargo nextest run --test smoke_agent --test smoke --run-ignored only` | live Haiku smoke of the mod; on demand, never CI |

Harness detail and the sandbox contract: `CONTRIBUTING.md`.

## Rules: `.claude/rules/`, five global and four scoped
- **Comments**: why-not-what, default none. `comments.md`
- **Engineering**: YAGNI ladder, one `Error` enum, no one-impl trait, mechanical over prose. `engineering.md`
- **Stack**: the crate table, gate 18, ctx7 first. `stack.md`
- **Testing**: tiers, expected from the requirement, negative controls, sandbox. `testing.md`
- **Performance**: gates in `bench/gates.rs`, expected and forbidden optimizations. `performance.md`
- **Contract** (`src/output.rs`, `src/main.rs`, `tests/**`): footer names every omission, exit codes in one place, stream discipline. `contract.md`
- **Edit safety** (`edit`, `transform`, `write`, `fs`, `lock`, `matcher`, `check`, `normalize`): byte splices, sorted locks, validation-atomic, structure is not syntax. `edit-safety.md`
- **Hook** (`src/hook/**`, `tests/hook/**`): fail open, block only with a runnable replacement. `hook.md`
- **Layout** (`src/**`, `tests/**`, `bench/**`, `docs/**`): the decided tree, generated files never hand-edited. `structure.md`

## Dealbreakers (one confirmed instance in real use is stop-ship)
- The hook blocks when `lets` is missing, crashing or mid-update. Every error path degrades to
  allow.
- A footer omits a narrowing, skip or omission that happened.
- A revert or partial batch leaves a file in a state the output does not name.
- p50 over 50 ms for `show` or `edit` on a file under the default window, or `guide` over 5 ms.
- Non-deterministic stdout for identical input and file state.
- A block message with no runnable replacement command.
- A blocked heredoc-to-stdin, or an edit that changes bytes outside the matched span.

## Hard constraints
- Rust is the product language. The one TypeScript surface is the Claude Code mod under `mod/`.
  It is embedded in the binary, and `lets hooks install claude-code` writes it out, so its
  version always matches the binary. `lets hooks install claude-code` writes the mod, adds its
  directory to `CLAUDE_CODE_PLUGIN_DIRS` in `~/.claude/settings.json`, and keeps the PreToolUse
  hook as the fallback when mods are off. `lets hooks install codex` merges every tier Codex
  supports into its user-level hooks. Two built-in passages are replaced (the Bash tool's
  avoid-cat paragraph and the prefer-dedicated-tools line), nothing is appended to the system
  prompt, and no shell alias is needed. On the 5-minute prompt cache the mod also keeps the main
  conversation's cache warm during pauses; `LETS_KEEP_WARM=0` turns that off.
- Never published to crates.io. The installer refuses when a different `lets` is already on
  `PATH`, naming it.
- stdout is the answer, stderr is diagnostics plus `ERROR_CODE`, stdin is accepted wherever
  content goes in. No output assumes a terminal.
