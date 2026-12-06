# Changelog

All notable changes to the swift-development skill are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [1.3.0] - 2026-12-06

### Added
- `swift-development.skill` at the repository root for installing without cloning. The
  archive's top-level `swift-development/` folder matches the skill's `name` field, so it
  extracts straight into `~/.claude/skills/`
- `.githooks/pre-commit`, which keeps `swift-development.skill` in sync with its sources.
  The archive is a committed binary, so it goes stale whenever a skill file is committed
  without a manual repack. The hook removes that step:
  - Repacks and stages the archive whenever anything under `swift-development/` is staged
  - Packs from the git index rather than the working tree, so the archive matches the
    commit being made even under partial staging (`git add -p`)
  - Skips commits that stage no skill files, so README or changelog edits leave the
    archive untouched
  - Drops the archive from the commit if the skill folder is deleted
  - Blocks the commit when a symlink is staged under `swift-development/`, because `zip`
    follows links and could pack a file from outside the repository into the published
    archive
  - Warns and lets the commit proceed when `zip` is not installed
  - Locates the skill folder through `*/SKILL.md`, so it is identical to the hook in the
    sibling skill repositories
- `.githooks/install.sh`, which points `core.hooksPath` at the tracked `.githooks/`
  directory. Git does not clone `.git/hooks`, so the hook only survives a fresh clone if it
  is committed and enabled explicitly. Run it once per clone
- This changelog, with earlier entries reconstructed from the git history

### Changed
- README recommends installing from `swift-development.skill`; folder copy moved under
  "From source"
- README and CLAUDE.md document the pre-commit hook and packaging workflow

### Fixed
- CLAUDE.md showed the flat layout from before 1.2.0 and omitted `best-practices.md`,
  `swiftui-patterns.md`, and `testing-patterns.md`

## [1.2.1] - 2026-04-12

### Changed
- Swift Testing documentation table expanded to map each topic to its DocC page

### Fixed
- WebFetch URLs switched from `github.com` to `raw.githubusercontent.com`. Rendered GitHub
  pages return HTML/JSON that WebFetch cannot reliably parse

## [1.2.0] - 2026-01-03

### Added
- `references/swiftui-patterns.md`, `references/testing-patterns.md`, and
  `references/best-practices.md`, extracted from SKILL.md
- Colored output and styled success summaries in all helper scripts
- `new_package.sh` warnings for Swift/Xcode version mismatches, non-PascalCase package
  names, nested git repositories, and missing SwiftFormat/SwiftLint

### Changed
- Skill files moved into a `swift-development/` subdirectory, so installing copies only
  that folder and leaves repository files behind
- SKILL.md reduced from 538 to 222 lines through progressive disclosure, with detailed
  patterns moved to references
- WebFetch targets moved from Apple's documentation sites, which are JavaScript SPAs that
  return empty shells, to GitHub sources such as `swift-testing` and `swift-evolution`

### Fixed
- `new_package.sh` version extraction handles patch versions, and the PascalCase check
  catches all-caps names

## [1.1.0] - 2025-12-27

### Added
- Official Documentation section linking Apple's Swift, SwiftUI, concurrency, and testing
  docs, with WebFetch instructions for when API accuracy matters
- NavigationStack (iOS 16+) and NavigationView (iOS 13–15) patterns, plus a navigation
  coordinator in `references/architecture.md`
- Swift Testing examples for async, throwing, and custom expectations
- Prerequisite checks and clearer error messages in all scripts. `xcpretty` is optional in
  `run_tests.sh`, and `new_package.sh` uses the bundled asset files when present

### Fixed
- Swift Testing examples: missing service declarations, `#expect` syntax, `#require` usage
- Contradictory `line_length` entry in the SwiftLint `disabled_rules`
- Binding mismatch in the HomeView navigation example
- Missing `URLRequest.addAuthHeader()` extension
- Obsolete Swift 6 `StrictConcurrency` experimental flag
- simctl prerequisite check now uses the `help` subcommand

## [1.0.0] - 2025-12-26

### Added
- Initial skill with SKILL.md quick patterns for SwiftUI, concurrency, and testing
- References for SPM, xcodebuild, simctl, code signing, concurrency, architecture, CI/CD,
  and troubleshooting
- Helper scripts: `new_package.sh`, `run_tests.sh`, `format_and_lint.sh`, `simulator.sh`
- Asset templates: `Package.swift.template`, `.swiftformat`, `.swiftlint.yml`, and
  ExportOptions plists for App Store, Ad Hoc, and Development
- Acknowledgment crediting the original ios-swift-development skill
