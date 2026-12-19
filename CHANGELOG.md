# Changelog

Format follows Keep a Changelog; versioning follows SemVer. One version per `.alfredworkflow` release, matching the `version` key in `info.plist`, which is the single source read by `package.sh`.

## [1.2.1] - 2026-12-19

### Changed
- The `API Key` workflow config field is no longer required: leave it empty and the workflow falls back to the provider's standard environment variable (`GEMINI_API_KEY`, `OPENAI_API_KEY`, ...). The “No API key set” error now names the env vars it tried.

## [1.2.0] - 2026-12-19

### Changed
- Gemini default model is now `gemini-3.5-flash-lite` ($0.30/$2.50 per 1M tokens, same price tier as the previous `gemini-2.5-flash`); it is also the fallback default for custom Gemini URLs.
- Workflow renamed to `Grammar Fix`: display name, README title, and the embedded readme now carry the new brand.
- Bundleid moved to `xyz.actitud.alfred.grammar-fix`. Alfred treats the next install as a new workflow: set PROVIDER/API_KEY again and delete the old `Grammar` entry; debug logs land in the new data folder.
- Packaged artifact renamed to `grammar-fix.alfredworkflow` (was `grammar.alfredworkflow`) and build output now lands in `dist/` (`dist/grammar-fix.alfredworkflow`, `dist/checksums.txt`). The `grammar` keyword is unchanged — Alfred keywords cannot contain spaces.

### Fixed
- API key handling: the script never read `API_KEY` from the environment (a corrupted placeholder string stood in its place), so every keyed provider sent invalid auth and only keyless Ollama worked. Keys now come from `API_KEY` or the provider's standard env var (`GEMINI_API_KEY`, `OPENAI_API_KEY`, ...).

## [1.1.0] - 2026-12-19

### Added
- Second hotkey `⌃⌥⌘G`: reads the text selected in the frontmost app and feeds the same result list as the clipboard flow.
- `⌥↵` on the corrected-text item: copies and pastes in place, replacing the selection. Alfred asks for Accessibility permission on first use.

### Changed
- README and the embedded workflow readme state Alfred 5 and 6 support.
- `package.sh` validates `info.plist` with `python3 plistlib` when `plutil` is absent, so Linux dev machines run the same gate.
- `package.sh` reads the version from `info.plist` instead of pinning a second copy.

### Fixed
- Packaging output referenced a stale `⌃⌥G` hotkey; it now shows the real `⌃⌘G` / `⌃⌥⌘G` bindings.

## [1.0.0] - 2026-07-21

### Added
- Initial release: `grammar <text>` keyword and `⌃⌘G` hotkey on clipboard content.
- Correction with change list and an explanation note in the configured language (`EXPLAIN_LANG`, default Spanish).
- 14 LLM providers plus a custom URL (wire format auto-detected) and keyless local Ollama.
