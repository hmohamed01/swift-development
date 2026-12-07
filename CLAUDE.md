# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Is

This is a **Claude Code skill** (`swift-development`) that provides comprehensive Swift/iOS/macOS development expertise. It gets loaded into Claude's context when the user invokes the skill for Swift-related tasks.

## Structure

```
├── .githooks/                # Versioned git hooks (install.sh, pre-commit)
├── swift-development/        # The skill folder (users copy this to their skills directory)
│   ├── SKILL.md              # Main skill definition (quick patterns, workflows)
│   ├── references/           # Deep-dive documentation
│   │   ├── architecture.md   # Networking, Keychain, Core Data, SwiftData, Combine
│   │   ├── spm.md            # Swift Package Manager
│   │   ├── xcodebuild.md     # Build commands
│   │   ├── simctl.md         # Simulator control
│   │   ├── code-signing.md   # Provisioning and signing
│   │   ├── concurrency.md    # Swift 6 async/await, actors, Sendable
│   │   ├── cicd.md           # CI/CD setup
│   │   ├── troubleshooting.md
│   │   ├── swiftui-patterns.md   # View models (Observable, ObservableObject), MVVM, navigation
│   │   ├── testing-patterns.md   # XCTest, Swift Testing
│   │   └── best-practices.md     # DO/DON'T guidelines
│   ├── scripts/              # Helper shell scripts
│   │   ├── new_package.sh    # Create new Swift package with config
│   │   ├── run_tests.sh      # Run tests with common options
│   │   ├── format_and_lint.sh
│   │   └── simulator.sh      # Quick simulator management
│   └── assets/               # Templates and config files
│       ├── Package.swift.template
│       ├── .swiftformat
│       ├── .swiftlint.yml
│       └── ExportOptions/    # Export plist templates for archives
├── swift-development.skill   # Generated zip of swift-development/ for direct install
├── CHANGELOG.md
└── README.md                 # Installation instructions for users
```

## Packaging

`swift-development.skill` is a committed binary that must stay in sync with `swift-development/`. The `.githooks/pre-commit` hook repacks it automatically when skill sources are staged, and packs from the git index so the archive matches the commit even under partial staging.

Do not repack manually in a commit the hook will also touch, and do not edit the archive directly—it is generated. If the hook is not installed in this clone (`git config core.hooksPath` is empty), run `./.githooks/install.sh`.

## Editing Guidelines

- **SKILL.md** contains the most commonly needed patterns - keep it concise and scannable
- **references/** are for detailed documentation on specific topics - include full examples
- **scripts/** should remain portable shell scripts that work without dependencies
- Maintain the table format for quick reference sections in SKILL.md
- Code examples should target iOS 15+/macOS 13+ minimum (Swift 5.10), with iOS 17+ noted for Observable/SwiftData

## Testing Changes

Since this is documentation, test by invoking `/swift-development` in Claude Code and verifying the skill loads correctly with expected content.
