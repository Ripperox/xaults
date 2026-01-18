#!/bin/bash
# Build script for Xaults contracts
# Compiles all contracts and generates artifacts

set -e

echo "🔨 Building Xaults contracts..."
echo ""

# Build with force to ensure clean build
forge build --force

echo ""
echo "✅ Build complete!"
echo ""
echo "📁 Artifacts available in: out/"
echo ""

# Show contract sizes
echo "📊 Contract sizes:"
forge build --sizes 2>/dev/null | grep -E "(Contract|AssetToken)" || echo "   (Run 'forge build --sizes' for detailed sizes)"
