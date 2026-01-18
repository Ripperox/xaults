#!/bin/bash
# Test script for Xaults Upgradeable Asset Tokenizer
# Runs the test suite with various options

set -e

# Default verbosity
VERBOSITY=${1:-""}

echo "🧪 Running Xaults Asset Tokenizer Tests..."
echo ""

case "$VERBOSITY" in
    -v|--verbose|vv)
        echo "Running with verbosity level 2..."
        forge test -vv
        ;;
    -vv|vvv)
        echo "Running with verbosity level 3..."
        forge test -vvv
        ;;
    -vvv|vvvv)
        echo "Running with verbosity level 4..."
        forge test -vvvv
        ;;
    --gas)
        echo "Running with gas report..."
        forge test --gas-report
        ;;
    --match)
        if [ -z "$2" ]; then
            echo "❌ Error: --match requires a test name pattern"
            echo "Usage: ./scripts/test.sh --match <pattern>"
            exit 1
        fi
        echo "Running tests matching: $2"
        forge test --match-test "$2" -vv
        ;;
    --coverage)
        echo "Running with coverage report..."
        forge coverage
        ;;
    *)
        echo "Running standard test suite..."
        forge test
        ;;
esac

echo ""
echo "✅ Tests completed!"
