# AGENTS.md — alfred-grammar-fix

## Overview

Alfred 5/6 workflow that fixes English grammar/orthography via an LLM: multi-provider (14 providers + custom URL), one bash pipeline. Ships as a `.alfredworkflow` zip (info.plist + script); developed on Linux, runs on macOS.

## Setup

Prerequisites: `bash`, `jq`, `curl`, `zip`, `shellcheck`, `just`. `python3` (plist fallback where `plutil` is missing, i.e. Linux). Nothing to install; no dependencies or lockfile.

## Commands

```bash
just check     # bash -n + shellcheck on package.sh and scripts/check.sh
just package   # ./package.sh: lint, plist validate, zip, smoke test
just ci        # check + package — the gate; run before declaring done
```

- No unit test suite exists. The only automated test is the no-key smoke test inside `package.sh` (empty input must produce valid Alfred JSON with `valid: false`).
- Manual run: `./scripts/check.sh "text to check"` — set `API_KEY` (or the provider's standard env var, e.g. `OPENAI_API_KEY`) first. Without a key it still emits a valid Alfred error item, so it is safe to run anywhere. No-key run of `check.sh ""` is the quick sanity check.

## Architecture

```
info.plist          workflow definition: 2 hotkeys (⌃⌘G clipboard, ⌃⌥⌘G selection) + keyword `grammar`
                    → script filter → 2 clipboard actions. Embeds its own readme shown in Alfred's UI.
scripts/check.sh    the entire logic, single file:
                    input ($1, strips "grammar " prefix, falls back to pbpaste)
                    → resolve_provider (PROVIDER alias → endpoint/wire-format/default-model/keyless/env-var names)
                    → provider call (3 wire formats: openai | anthropic | gemini; custom URL auto-detected from path)
                    → prompt (corrected text + change list + explanation in EXPLAIN_LANG)
                    → Alfred Script Filter JSON via jq
package.sh          build: validates, zips info.plist + scripts/ (+ icon.png if present) → grammar.alfredworkflow
grammar.alfredworkflow  build artifact; gitignored and untracked. Never commit it.
```

- Debug artifacts land in `${alfred_workflow_data:-$HOME/Library/Caches/com.runningwithcrayons.Alfred/Workflow Data/com.estebanforge.alfred.grammar}`: `debug.log`, `last-response.json`, `curl-stderr.log`. Ask users to send these when triaging.
- Provider table exists in two places that must stay in sync: the case arms in `scripts/check.sh` and the table in `README.md`. Changing a default model or endpoint means editing both.

## Conventions & gotchas

- **bash 3.2 compatibility is a hard constraint** — Alfred runs `/bin/bash` on macOS. No `${var,,}`/`${var^^}`, no associative arrays, no `mapfile`. Lowercase via `tr '[:upper:]' '[:lower:]'`. Dev bash 5 hides violations; only shellcheck catches them.
- `pbpaste` is macOS-only. On Linux the clipboard fallback silently returns empty (guarded with `|| true`) — expected, not a bug.
- Version lives in one place only: the `version` key in `info.plist`. `package.sh` reads it (plutil, python3 plistlib fallback). Bump the plist only; never re-add a pinned `VERSION=`.
- Docs live in three places: `README.md`, the readme embedded in `info.plist`, and the Alfred UI notes. Keep user-facing changes in sync.
- Script filter output must always be valid Alfred JSON: every failure path goes through `emit_error` (`valid: false`) and `exit 0` — never let an error print raw text into Alfred.
- Key handling: `API_KEY` workflow variable first, then per-provider env vars (`GLM_ENVVARS` list in check.sh). `prefs.plist` (user values, incl. key) is gitignored; `API_KEY` is in `variablesdontexport` so Alfred never exports it.
- `check.sh` top-of-file comment block is the authoritative env-var reference; update it when variables change.
- No CI workflows, no releases. Packaging (`just package`) is the distribution step; install is double-click.

## Commits

Conventional Commits, imperative, no trailing period: `feat:`, `fix:`, `docs:`, `ci:`. History uses no scopes. No CONTRIBUTING.md, PR template, or branch conventions — single-developer repo, main-only.
