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

## Release cycle

Releases are local builds; nothing runs in CI. A release is a tag plus the packaged artifact, and the tag equals the `version` key in `info.plist` exactly (no `v` prefix). `CHANGELOG.md` gets an entry for every release.

```bash
just ci                                        # 1. gate green on a clean tree
# 2. update CHANGELOG.md for X.Y.Z
# 3. bump the version key in info.plist (single source)
git commit -m "chore(release): X.Y.Z"          # 4. changelog + version bump, one commit
just package                                   # 5. rebuild dist/grammar-fix.alfredworkflow
sha256sum dist/grammar-fix.alfredworkflow > dist/checksums.txt
git tag -a X.Y.Z -m "X.Y.Z"                    # 6. tag after the release commit
git push origin main --tags
gh release create X.Y.Z dist/grammar-fix.alfredworkflow dist/checksums.txt --generate-notes --title "X.Y.Z"
```

- Prove the artifact before announcing: `./package.sh` prints `Version: X.Y.Z` (it reads the plist), and `unzip -p dist/grammar-fix.alfredworkflow info.plist | grep -A1 '<key>version</key>'` shows what is inside the zip.
- Re-release at the same version is legitimate: move the tag, force-push it, re-upload with `gh release upload X.Y.Z dist/grammar-fix.alfredworkflow dist/checksums.txt --clobber`. Never bump the plist to fake a re-release.
- Build output is gitignored: `dist/` never gets committed; it only travels inside the GitHub Release.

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
package.sh          build: validates, zips info.plist + scripts/ (+ icon.png if present) → dist/grammar-fix.alfredworkflow
dist/               build output: grammar-fix.alfredworkflow + checksums.txt at release time; gitignored, never committed
```

- Debug artifacts land in `${alfred_workflow_data:-$HOME/Library/Caches/com.runningwithcrayons.Alfred/Workflow Data/xyz.actitud.alfred.grammar-fix}`: `debug.log`, `last-response.json`, `curl-stderr.log`. Ask users to send these when triaging.
- Provider table exists in two places that must stay in sync: the case arms in `scripts/check.sh` and the table in `README.md`. Changing a default model or endpoint means editing both.

## Conventions & gotchas

- **bash 3.2 compatibility is a hard constraint** — Alfred runs `/bin/bash` on macOS. No `${var,,}`/`${var^^}`, no associative arrays, no `mapfile`. Lowercase via `tr '[:upper:]' '[:lower:]'`. Dev bash 5 hides violations; only shellcheck catches them.
- `pbpaste` is macOS-only. On Linux the clipboard fallback silently returns empty (guarded with `|| true`) — expected, not a bug.
- Version lives in one place only: the `version` key in `info.plist`. `package.sh` reads it (plutil, python3 plistlib fallback). Bump the plist only; never re-add a pinned `VERSION=`.
- Docs live in three places: `README.md`, the readme embedded in `info.plist`, and the Alfred UI notes. Keep user-facing changes in sync.
- Script filter output must always be valid Alfred JSON: every failure path goes through `emit_error` (`valid: false`) and `exit 0` — never let an error print raw text into Alfred.
- Key handling: `API_KEY` workflow variable first, then per-provider env vars (`GLM_ENVVARS` list in check.sh). `prefs.plist` (user values, incl. key) is gitignored; `API_KEY` is in `variablesdontexport` so Alfred never exports it.
- The `grammar` keyword stays a single token by constraint: Alfred keywords cannot contain spaces, so the product is `Grammar Fix` but the command is `grammar`.
- The bundleid is identity, not branding: Alfred keys prefs (API key), the data folder, and install matching on it. Changing it makes Alfred treat the next install as a new workflow (re-enter key, delete the old entry). Current: `xyz.actitud.alfred.grammar-fix`.
- `check.sh` top-of-file comment block is the authoritative env-var reference; update it when variables change.
- No CI workflows. `just ci` is the quality gate; releases are local builds per the Release cycle section. Users install by double-clicking the released `.alfredworkflow`.

## Commits

Conventional Commits, imperative, no trailing period: `feat:`, `fix:`, `docs:`, `ci:`. History uses no scopes. No CONTRIBUTING.md, PR template, or branch conventions — single-developer repo, main-only.
