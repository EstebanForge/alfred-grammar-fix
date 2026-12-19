# Changelog

Format follows Keep a Changelog; versioning follows SemVer. One version per `.alfredworkflow` release, matching the `version` key in `info.plist`, which is the single source read by `package.sh`.

## [Unreleased]

### Changed
- Workflow renamed to `Grammar Fix`: display name, README title, and the embedded readme now carry the new brand.
- Bundleid moved to `xyz.actitud.alfred.grammar-fix`. Alfred treats the next install as a new workflow: set PROVIDER/API_KEY again and delete the old `Grammar` entry; debug logs land in the new data folder.
- Packaged artifact renamed to `grammar-fix.alfredworkflow` (was `grammar.alfredworkflow`) and build output now lands in `dist/` (`dist/grammar-fix.alfredworkflow`, `dist/checksums.txt`). The `grammar` keyword is unchanged — Alfred keywords cannot contain spaces.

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
