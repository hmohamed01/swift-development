---
name: swift-development
description: >
  Comprehensive Swift development for building, testing, and deploying iOS/macOS applications.
  Use when Claude needs to: (1) Build Swift packages or Xcode projects from command line,
  (2) Run tests with XCTest or Swift Testing framework, (3) Manage iOS simulators with simctl,
  (4) Handle code signing, provisioning profiles, and app distribution, (5) Format or lint
  Swift code with SwiftFormat/SwiftLint, (6) Work with Swift Package Manager (SPM),
  (7) Implement Swift 6 concurrency patterns (async/await, actors, Sendable),
  (8) Create SwiftUI views with MVVM architecture, (9) Set up Core Data or SwiftData persistence,
  or any other Swift/iOS/macOS development tasks.
---

# Swift Development

## Prerequisites

- macOS with Xcode 15+ installed (Xcode 16+ for Swift 6)
- Xcode Command Line Tools: `xcode-select --install`
- Verify: `xcodebuild -version` and `swift --version`

## Keep xcodebuild Output Small

Raw `xcodebuild` output is mostly compiler invocations: one failing test in a two-test package prints ~60 KB. Filter it so errors stay visible without flooding context:

- **build / archive**: add `-quiet`. Warnings and errors still print with `file:line`.
- **test**: `-quiet` hides which tests failed, so filter instead:

```bash
set -o pipefail
xcodebuild test ... 2>&1 | grep -E '✘|error:|\*\* (TEST|BUILD) '
```

This keeps Swift Testing `✘` issues, XCTest and compiler `error:` lines, and the final result. If it reports `** TEST FAILED **` with no matching lines (e.g., a crash), rerun with `-resultBundlePath R.xcresult` and read `xcrun xcresulttool get test-results summary --path R.xcresult --compact`.

## Xcode Projects

Simulator names depend on the Xcode version and installed runtimes, so a hardcoded name like `iPhone 15` fails where that device doesn't exist. List devices first and use one that exists:

```bash
xcrun simctl list devices available | grep -E 'iPhone|iPad'
DEST='platform=iOS Simulator,name=<device from list>'
```

```bash
# Build (-project App.xcodeproj when there is no workspace)
xcodebuild -workspace App.xcworkspace -scheme App -destination "$DEST" \
    -derivedDataPath build -quiet build

# Test all, or one: -only-testing:AppTests/MyTestClass/testMethod
set -o pipefail
xcodebuild test -workspace App.xcworkspace -scheme App -destination "$DEST" \
    -enableCodeCoverage YES -resultBundlePath ./TestResults.xcresult 2>&1 \
    | grep -E '✘|error:|\*\* (TEST|BUILD) '

# Install and launch (path follows -derivedDataPath build)
xcrun simctl boot "<device>"
xcrun simctl install booted build/Build/Products/Debug-iphonesimulator/App.app
xcrun simctl launch booted com.company.app

# Archive and export (templates in assets/ExportOptions/)
xcodebuild archive -workspace App.xcworkspace -scheme App -configuration Release \
    -destination 'generic/platform=iOS' -archivePath ./build/App.xcarchive -quiet
xcodebuild -exportArchive -archivePath ./build/App.xcarchive \
    -exportPath ./build/export -exportOptionsPlist assets/ExportOptions/app-store.plist
```

## Quick Reference

| Task | Command |
|------|---------|
| Build package | `swift build` (`-c release` for release) |
| Run package tests | `swift test` (`--filter <pattern>`, `--parallel`) |
| Update deps | `swift package update` |
| List schemes | `xcodebuild -list` |
| List simulators | `xcrun simctl list devices available` |
| Boot simulator | `xcrun simctl boot "<device>"` |
| Install app | `xcrun simctl install booted ./App.app` |
| Format code | `swiftformat .` |
| Lint code | `swiftlint` |
| macOS destination | `-destination 'platform=macOS'` |
| Any iOS device (archives) | `-destination 'generic/platform=iOS'` |

## Bundled Resources

Paths are relative to this skill's base directory.

| Resource | Use |
|----------|-----|
| `scripts/new_package.sh <Name>` | New Swift package with config files. Flags: `--type` (library, executable, empty), `--ios`, `--macos`, `--swift-version` (5.10, 6.0) |
| `scripts/run_tests.sh` | SPM tests, or xcodebuild with `--xcode`. Flags: `--coverage`, `--parallel`, `--filter <test>`, `--scheme`, `--workspace`, `--destination` (default: booted iOS simulator, else an iPhone on the newest runtime) |
| `scripts/format_and_lint.sh [path]` | SwiftFormat + SwiftLint; `--check` for CI |
| `scripts/simulator.sh <command>` | Commands: `list`, `boot <name>`, `install <app>`, `launch <bundle-id>`, `screenshot`, `dark`, `light` |
| `assets/Package.swift.template` | Swift package template |
| `assets/.swiftformat`, `assets/.swiftlint.yml` | Formatter and linter config |
| `assets/ExportOptions/{app-store,ad-hoc,development}.plist` | Archive export options |

## Reference Files

Load only the file that covers the task:

| File | Covers |
|------|--------|
| [swiftui-patterns.md](references/swiftui-patterns.md) | `@Observable` and `ObservableObject` view models, MVVM, NavigationStack, coordinator |
| [architecture.md](references/architecture.md) | Networking, Keychain, Core Data, SwiftData, Combine, project layout |
| [concurrency.md](references/concurrency.md) | Swift 6 mode, Sendable, actors, `@MainActor`, Swift 6.2 isolation settings |
| [testing-patterns.md](references/testing-patterns.md) | XCTest, Swift Testing, Swift Testing doc URLs |
| [spm.md](references/spm.md) | Package.swift, dependencies, SPM commands |
| [xcodebuild.md](references/xcodebuild.md) | Destinations, test selection, archive, flags |
| [simctl.md](references/simctl.md) | Simulator lifecycle, apps, push, permissions, status bar |
| [code-signing.md](references/code-signing.md) | Identities, profiles, CI keychain, signing errors |
| [cicd.md](references/cicd.md) | GitHub Actions, coverage reports, Fastlane, pre-commit hooks |
| [troubleshooting.md](references/troubleshooting.md) | Build, package, simulator, Xcode, and performance problems |
| [best-practices.md](references/best-practices.md) | DO/DON'T checklist |

## Fetching Documentation

Fetch rather than guess when unsure of a current API (Swift Testing traits, recent Swift Evolution features).

- `developer.apple.com` pages are JavaScript SPAs that WebFetch cannot read. Fetch Apple's open-source sources instead.
- Always use `raw.githubusercontent.com`; `github.com` URLs return garbled HTML/JSON. Convert `github.com/{owner}/{repo}/blob/{branch}/` to `raw.githubusercontent.com/{owner}/{repo}/{branch}/`.
- Swift Evolution: `https://raw.githubusercontent.com/apple/swift-evolution/main/proposals/NNNN-proposal-name.md`
- Swift Testing doc paths: [testing-patterns.md](references/testing-patterns.md#documentation-sources)
- Other Apple packages: `https://raw.githubusercontent.com/apple/{repo}/main/README.md` (e.g., `swift-async-algorithms`, `swift-collections`)
- Unknown path, directory listing, or failed fetch: `WebSearch` for `site:github.com/apple {topic}`, then build the raw URL.
