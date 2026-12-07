#!/bin/bash
# Run Swift tests with common options
# Usage: run_tests.sh [options]
#   --coverage    Enable code coverage
#   --parallel    Run tests in parallel
#   --filter      Run specific test (e.g., MyTests.testFoo)
#   --verbose     Verbose output
#   --xcode       Use xcodebuild instead of swift test
#   --destination xcodebuild destination (default: booted iOS simulator, else an
#                 iPhone on the newest iOS runtime)

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo_step() {
    echo -e "${GREEN}==>${NC} $1"
}

echo_warning() {
    echo -e "${YELLOW}Warning:${NC} $1"
}

echo_error() {
    echo -e "${RED}Error:${NC} $1" >&2
}

# Check prerequisites
check_command() {
    if ! command -v "$1" &> /dev/null; then
        echo_error "$1 is not installed."
        echo "         Install with: $2" >&2
        return 1
    fi
}

# Prints an xcodebuild -destination for an iOS simulator that exists on this
# machine, or prints an error to stderr and returns 1. Device names vary by Xcode
# version and installed runtimes, so never hardcode one.
# simctl prints devices as "    iPhone 17 Pro (UDID) (Booted)" under "-- iOS 26.0 --"
# headers; id=<UDID> is unambiguous where a name can match several runtimes.
default_simulator_destination() {
    local udid
    # A booted iOS simulator first: tests run where the user is already looking
    udid=$(xcrun simctl list devices booted | awk '
        /^-- iOS / { in_ios = 1; next }
        /^--/      { in_ios = 0; next }
        in_ios && match($0, /\([0-9A-F]+-[0-9A-F]+-[0-9A-F]+-[0-9A-F]+-[0-9A-F]+\)/) {
            print substr($0, RSTART + 1, RLENGTH - 2); exit
        }')

    # Otherwise the first iPhone on the newest installed iOS runtime; xcodebuild boots it
    if [[ -z "$udid" ]]; then
        udid=$(xcrun simctl list devices available | awk '
            /^-- iOS / { split($3, version, "."); runtime = version[1] * 10000 + version[2] * 100 + version[3]; in_ios = 1; next }
            /^--/      { in_ios = 0; next }
            in_ios && /iPhone/ && runtime > newest_runtime && match($0, /\([0-9A-F]+-[0-9A-F]+-[0-9A-F]+-[0-9A-F]+-[0-9A-F]+\)/) {
                newest_runtime = runtime; newest_udid = substr($0, RSTART + 1, RLENGTH - 2)
            }
            END { print newest_udid }')
    fi

    if [[ -z "$udid" ]]; then
        echo_error "No iOS simulator found. Install one with 'xcodebuild -downloadPlatform iOS', or pass --destination."
        return 1
    fi
    echo "platform=iOS Simulator,id=$udid"
}

COVERAGE=""
PARALLEL=""
FILTER=""
VERBOSE=""
USE_XCODE=false
WORKSPACE=""
SCHEME=""
DESTINATION=""

while [[ $# -gt 0 ]]; do
    case $1 in
        --coverage) COVERAGE="--enable-code-coverage"; shift ;;
        --parallel) PARALLEL="--parallel"; shift ;;
        --filter) FILTER="--filter $2"; shift 2 ;;
        --verbose) VERBOSE="-v"; shift ;;
        --xcode) USE_XCODE=true; shift ;;
        --workspace) WORKSPACE="$2"; shift 2 ;;
        --scheme) SCHEME="$2"; shift 2 ;;
        --destination) DESTINATION="$2"; shift 2 ;;
        *) echo_error "Unknown option: $1"; echo "Usage: run_tests.sh [--coverage] [--parallel] [--filter <test>] [--verbose] [--xcode] [--workspace <path>] [--scheme <name>] [--destination <dest>]" >&2; exit 1 ;;
    esac
done

if $USE_XCODE; then
    # Check xcodebuild is available
    if ! check_command xcodebuild "xcode-select --install"; then
        exit 1
    fi

    # xcodebuild mode
    if [[ -z "$WORKSPACE" ]]; then
        WORKSPACE=$(find . -maxdepth 1 -name "*.xcworkspace" 2>/dev/null | head -1)
    fi

    if [[ -n "$WORKSPACE" ]]; then
        echo_step "Using workspace: $WORKSPACE"
        CONTAINER_ARGS=(-workspace "$WORKSPACE")
        SCHEME="${SCHEME:-$(basename "$WORKSPACE" .xcworkspace)}"
    else
        PROJECT=$(find . -maxdepth 1 -name "*.xcodeproj" 2>/dev/null | head -1)
        if [[ -z "$PROJECT" ]]; then
            echo_error "No workspace or project found."
            echo "         Use --workspace <path> or --scheme <name> to specify a project." >&2
            exit 1
        fi
        echo_step "Using project: $PROJECT"
        CONTAINER_ARGS=(-project "$PROJECT")
        SCHEME="${SCHEME:-$(basename "$PROJECT" .xcodeproj)}"
    fi

    DESTINATION="${DESTINATION:-$(default_simulator_destination)}"
    echo_step "Destination: $DESTINATION"

    # Raw output is mostly compiler invocations (~60 KB for two tests). Keep Swift
    # Testing issues (✘), XCTest/compiler errors, and the final result line.
    set -o pipefail
    if ! xcodebuild test "${CONTAINER_ARGS[@]}" \
        -scheme "$SCHEME" \
        -destination "$DESTINATION" \
        ${COVERAGE:+-enableCodeCoverage YES} 2>&1 \
        | grep -E '✘|error:|\*\* (TEST|BUILD) '; then
        echo_error "Tests failed"
        exit 1
    fi
else
    # Check swift is available
    if ! check_command swift "Install Xcode Command Line Tools: xcode-select --install"; then
        exit 1
    fi

    # swift test mode
    echo_step "Running: swift test $VERBOSE $PARALLEL $COVERAGE $FILTER"
    if ! swift test $VERBOSE $PARALLEL $COVERAGE $FILTER; then
        echo_error "Tests failed"
        exit 1
    fi

    # Show coverage report if enabled
    if [[ -n "$COVERAGE" ]]; then
        echo ""
        echo "Coverage report:"
        swift test --show-codecov-path 2>/dev/null || echo "Coverage data available in .build/coverage"
    fi
fi

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  Tests completed!${NC}"
echo -e "${GREEN}========================================${NC}"
