#!/bin/bash
# Upgrade script to upgrade AssetToken from V1 to V2
# Requires PROXY_ADDRESS environment variable

set -e

# Configuration
RPC_URL=${RPC_URL:-"http://127.0.0.1:8545"}
PRIVATE_KEY=${PRIVATE_KEY:-""}
PROXY_ADDRESS=${PROXY_ADDRESS:-""}

echo "⬆️  Upgrading AssetToken to V2..."
echo ""

# Validate inputs
if [ -z "$PROXY_ADDRESS" ]; then
    echo "❌ Error: PROXY_ADDRESS is required"
    echo ""
    echo "Usage:"
    echo "   export PROXY_ADDRESS=<your_proxy_address>"
    echo "   ./scripts/upgrade.sh"
    echo ""
    echo "Or with private key:"
    echo "   export PROXY_ADDRESS=<your_proxy_address>"
    echo "   export PRIVATE_KEY=<your_private_key>"
    echo "   ./scripts/upgrade.sh"
    exit 1
fi

# Check if proxy address is valid
if [[ ! "$PROXY_ADDRESS" =~ ^0x[a-fA-F0-9]{40}$ ]]; then
    echo "❌ Error: Invalid proxy address format"
    exit 1
fi

# Build first
echo "🔨 Building contracts..."
forge build --force > /dev/null 2>&1
echo "✅ Build complete"
echo ""

# Prepare upgrade command
UPGRADE_CMD="forge script script/Deploy.s.sol:UpgradeToV2 --sig 'run(address)' $PROXY_ADDRESS --rpc-url $RPC_URL"

if [ -n "$PRIVATE_KEY" ]; then
    UPGRADE_CMD="$UPGRADE_CMD --private-key $PRIVATE_KEY"
fi

UPGRADE_CMD="$UPGRADE_CMD --broadcast"

# Upgrade
echo "📤 Upgrading proxy at: $PROXY_ADDRESS"
echo "   RPC URL: $RPC_URL"
echo ""

eval $UPGRADE_CMD

echo ""
echo "✅ Upgrade complete!"
echo ""
echo "💡 Verify the upgrade:"
echo "   cast call $PROXY_ADDRESS 'version()' --rpc-url $RPC_URL"
echo ""
echo "   Should return: 2.0.0"
