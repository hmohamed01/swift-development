# Changelog

All notable changes to the swift-development skill are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added
- SKILL.md "Keep xcodebuild Output Small" section. A raw `xcodebuild test` run prints
  ~60 KB for a two-test package, more than the whole skill costs to load; `-quiet` for
  builds and a `✘|error:` filter for tests cut it to a few hundred bytes. The filter keeps
  failure details because `-quiet` alone hides which tests failed
- Swift 6.2 isolation settings in `concurrency.md`: default MainActor isolation and
  approachable concurrency, which new Xcode 26 app projects enable

### Changed
- SKILL.md body reduced by ~30% (~2,450 to ~1,735 estimated tokens per trigger). Measured
  across eight typical iOS scenarios, average context per scenario falls from ~4,740 to
  ~3,810 tokens:
  - Swift Testing doc URL table moved to `testing-patterns.md`, the only scenario that
    uses it; it was 48% of SKILL.md
  - Build, test, and simulator commands repeated across Quick Start, Core Workflows, and
    Quick Reference merged into one copy each
  - "Reference Links (for humans)" table removed; WebFetch cannot read those pages
  - Reference table gains a "Covers" column so Claude loads only the relevant file
- `swiftui-patterns.md` now holds all view model and navigation patterns, and
  `architecture.md` holds networking, Keychain, persistence, and Combine. The two files
  previously duplicated the Observable, ObservableObject, and navigation examples
- `troubleshooting.md` points to `concurrency.md` and `code-signing.md` instead of
  repeating their content
- `run_tests.sh` filters xcodebuild output with the same pattern as SKILL.md instead of
  xcpretty, which does not understand Swift Testing output
- `run_tests.sh --xcode` defaults to the booted iOS simulator, then to the first iPhone on
  the newest installed iOS runtime, and targets it by UDID. It fails with install
  instructions when no iOS runtime exists
- CI examples move from `macos-14` with Xcode 15.4 to the `xcode-27` runner with Xcode
  27.2, the latest production release:
  - Xcode 27.2 is selected explicitly because the image defaults to 27.1
  - `xcpretty` replaced with `xcbeautify`; the `xcode-27` image ships only the latter, so
    the old steps would fail with `command not found`
  - The matrix pairs each Xcode version with its runner label (`macos-26` for 26.6,
    `xcode-27` for 27.2), since each image carries a single Xcode major
  - Simulator destinations pin `iPhone 18 Pro` on iOS 27.2, which the image installs
  - `actions/checkout` and `actions/upload-artifact` move from v4 to v7. The majors in
    between change the Node runtime, add opt-in unzipped uploads, and restrict fork
    checkouts on `pull_request_target`; none affect these examples

### Fixed
- Simulator examples no longer use `iPhone 15`, which fails wherever that device does not
  exist. SKILL.md lists available devices first, and the references use `iPhone 17`, which
  the iOS 26 and 27 runtimes on GitHub's runner images include, with a note to take names
  from `xcrun simctl list`
- `run_tests.sh --xcode` exited silently on test failures: `set -e` aborted on
  `OUTPUT=$(xcodebuild ...)` before the output was printed
- `simctl.md` had `pbcopy` and `pbpaste` reversed
- `code-signing.md` used `xcodebuild -downloadAllPlatforms` to "download fresh profiles";
  it downloads simulator runtimes. Replaced with `-allowProvisioningUpdates`
- `cicd.md` piped `xcodebuild` into `xcpretty` under GitHub Actions' default shell, which
  lacks `pipefail`, so failing tests passed CI
- `concurrency.md` said Swift 6.2 runs `nonisolated async` functions on the caller's actor
  by default; it is opt-in
- `testing-patterns.md` said suite properties are shared across tests; each test gets a
  fresh suite instance
- Examples that failed to compile in Swift 6 mode: async `@Observable` view model without
  `@MainActor`, non-Hashable `User` in a `Hashable` route enum, nonisolated view model
  calling a `@MainActor` coordinator, non-Sendable `shared` singletons, the
  `NSMergeByPropertyObjectTrumpMergePolicy` global, and a Combine example missing
  `import Foundation`. All Swift blocks in `swiftui-patterns.md` and `architecture.md` now
  compile in Swift 6 language mode
- `troubleshooting.md` passed an `.app` path to `xctrace --attach`, which takes a process
  name or pid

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
