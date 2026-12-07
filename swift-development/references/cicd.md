# CI/CD for Swift Projects

## GitHub Actions

GitHub-hosted runners carry one Xcode major per image: `xcode-27` (macOS 27, Xcode 27.0–27.2, default 27.1) and `macos-26`/`macos-latest` (Xcode 26.x). Installed Xcode paths and simulator names are listed in `images/macos/<image>-Readme.md` of [actions/runner-images](https://github.com/actions/runner-images); check them before changing versions.

### Basic Build and Test

```yaml
name: Build and Test

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  build:
    runs-on: xcode-27
    defaults:
      run:
        # An explicit bash shell adds -o pipefail; the implicit default does not,
        # so a failing xcodebuild piped into xcbeautify would pass the step
        shell: bash

    steps:
      - uses: actions/checkout@v7

      - name: Select Xcode
        # Pin explicitly: the image default (27.1) lags the newest installed release
        run: sudo xcode-select -s /Applications/Xcode_27.2.app

      - name: Show versions
        run: |
          xcodebuild -version
          swift --version

      - name: Resolve packages
        run: |
          xcodebuild -resolvePackageDependencies \
            -workspace MyApp.xcworkspace \
            -scheme MyApp

      - name: Build
        run: |
          xcodebuild build \
            -workspace MyApp.xcworkspace \
            -scheme MyApp \
            -destination 'platform=iOS Simulator,name=iPhone 18 Pro,OS=27.2' \
            | xcbeautify

      - name: Test
        run: |
          xcodebuild test \
            -workspace MyApp.xcworkspace \
            -scheme MyApp \
            -destination 'platform=iOS Simulator,name=iPhone 18 Pro,OS=27.2' \
            -resultBundlePath TestResults.xcresult \
            | xcbeautify

      - name: Upload test results
        uses: actions/upload-artifact@v7
        if: failure()
        with:
          name: test-results
          path: TestResults.xcresult
```

### Swift Package Only

```yaml
name: Swift Package CI

on: [push, pull_request]

jobs:
  test:
    runs-on: xcode-27

    steps:
      - uses: actions/checkout@v7

      - name: Select Xcode
        run: sudo xcode-select -s /Applications/Xcode_27.2.app

      - name: Build
        run: swift build -v

      - name: Test
        run: swift test -v
```

### Matrix Build (Multiple Xcode Versions)

Each Xcode major needs its own runner image, so pair the runner label with the version:

```yaml
jobs:
  build:
    runs-on: ${{ matrix.runner }}
    strategy:
      matrix:
        include:
          - runner: macos-26
            xcode: '26.6'
          - runner: xcode-27
            xcode: '27.2'

    steps:
      - uses: actions/checkout@v7

      - name: Select Xcode ${{ matrix.xcode }}
        run: sudo xcode-select -s /Applications/Xcode_${{ matrix.xcode }}.app

      - name: Build and Test
        run: swift test
```

## Build Scripts

### Generic Build Script

```bash
#!/bin/bash
set -e

WORKSPACE="MyApp.xcworkspace"
SCHEME="MyApp"
CONFIGURATION="Release"
ARCHIVE_PATH="./build/MyApp.xcarchive"
EXPORT_PATH="./build/export"

echo "Cleaning..."
xcodebuild clean -workspace "$WORKSPACE" -scheme "$SCHEME"

echo "Archiving..."
xcodebuild archive \
    -workspace "$WORKSPACE" \
    -scheme "$SCHEME" \
    -configuration "$CONFIGURATION" \
    -archivePath "$ARCHIVE_PATH" \
    -allowProvisioningUpdates

echo "Exporting..."
xcodebuild -exportArchive \
    -archivePath "$ARCHIVE_PATH" \
    -exportPath "$EXPORT_PATH" \
    -exportOptionsPlist ExportOptions.plist

echo "Build complete: $EXPORT_PATH"
```

### SPM Build Script

```bash
#!/bin/bash
set -e

echo "Resolving dependencies..."
swift package resolve

echo "Building..."
swift build -c release

echo "Testing..."
swift test --parallel

echo "Build complete!"
```

## Code Coverage

Run tests with `-enableCodeCoverage YES -resultBundlePath TestResults.xcresult`, then:

```bash
xcrun xccov view --report TestResults.xcresult
xcrun xccov view --report --json TestResults.xcresult > coverage.json
```

## Fastlane (Optional)

### Fastfile Example

```ruby
default_platform(:ios)

platform :ios do
  desc "Run tests"
  lane :test do
    run_tests(
      workspace: "MyApp.xcworkspace",
      scheme: "MyApp",
      devices: ["iPhone 18 Pro"]
    )
  end

  desc "Build and upload to TestFlight"
  lane :beta do
    build_app(
      workspace: "MyApp.xcworkspace",
      scheme: "MyApp"
    )
    upload_to_testflight
  end
end
```

## Pre-commit Hooks

### SwiftFormat + SwiftLint Hook

```bash
#!/bin/sh
# .git/hooks/pre-commit

STAGED_FILES=$(git diff --cached --name-only --diff-filter=d | grep '\.swift$')

if [ -z "$STAGED_FILES" ]; then
    exit 0
fi

# Format
if command -v swiftformat &> /dev/null; then
    echo "Running SwiftFormat..."
    echo "$STAGED_FILES" | xargs swiftformat
    echo "$STAGED_FILES" | xargs git add
fi

# Lint
if command -v swiftlint &> /dev/null; then
    echo "Running SwiftLint..."
    echo "$STAGED_FILES" | xargs swiftlint --strict
    if [ $? -ne 0 ]; then
        echo "SwiftLint violations found. Fix before committing."
        exit 1
    fi
fi

exit 0
```

Make executable:
```bash
chmod +x .git/hooks/pre-commit
```
