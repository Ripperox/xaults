#!/bin/bash
# Setup script for Xaults Upgradeable Asset Tokenizer
# Installs all dependencies and builds the project

set -e

echo "🚀 Setting up Xaults Upgradeable Asset Tokenizer..."
echo ""

# Check if foundry is installed
if ! command -v forge &> /dev/null; then
    echo "❌ Foundry is not installed!"
    echo "Please install Foundry from: https://book.getfoundry.sh/getting-started/installation"
    exit 1
fi

echo "✅ Foundry is installed"
echo ""

# Install dependencies
echo "📦 Installing dependencies..."
forge install OpenZeppelin/openzeppelin-contracts --no-commit 2>/dev/null || echo "  openzeppelin-contracts already installed"
forge install OpenZeppelin/openzeppelin-contracts-upgradeable --no-commit 2>/dev/null || echo "  openzeppelin-contracts-upgradeable already installed"
forge install foundry-rs/forge-std --no-commit 2>/dev/null || echo "  forge-std already installed"
echo "✅ Dependencies installed"
echo ""

# Build contracts
echo "🔨 Building contracts..."
forge build
echo "✅ Build successful"
echo ""

# Run tests
echo "🧪 Running tests..."
forge test
echo ""

echo "✨ Setup complete! All dependencies installed and tests passing."
echo ""
echo "Available scripts:"
echo "  ./scripts/test.sh          - Run test suite"
echo "  ./scripts/deploy.sh        - Deploy V1 to local testnet"
echo "  ./scripts/upgrade.sh       - Upgrade to V2"
echo "  ./scripts/interact.sh       - CLI interaction examples"
