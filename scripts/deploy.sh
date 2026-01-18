#!/bin/bash
# Deployment script for AssetToken V1
# Deploys to local Anvil testnet or specified network

set -e

# Configuration
RPC_URL=${RPC_URL:-"http://127.0.0.1:8545"}
PRIVATE_KEY=${PRIVATE_KEY:-""}
ADMIN_ADDRESS=${ADMIN_ADDRESS:-""}
NETWORK=${NETWORK:-"local"}

echo "🚀 Deploying AssetToken V1..."
echo ""

# Check if Anvil is running (for local deployment)
if [ "$NETWORK" = "local" ]; then
    if ! curl -s "$RPC_URL" > /dev/null 2>&1; then
        echo "⚠️  Warning: Cannot connect to $RPC_URL"
        echo "   Make sure Anvil is running: anvil"
        echo ""
        read -p "Continue anyway? (y/n) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    fi
fi

# Build first
echo "🔨 Building contracts..."
forge build --force > /dev/null 2>&1
echo "✅ Build complete"
echo ""

# Prepare deployment command
DEPLOY_CMD="forge script script/Deploy.s.sol:DeployAssetToken --rpc-url $RPC_URL"

if [ -n "$PRIVATE_KEY" ]; then
    DEPLOY_CMD="$DEPLOY_CMD --private-key $PRIVATE_KEY"
fi

if [ -n "$ADMIN_ADDRESS" ]; then
    export ADMIN_ADDRESS
    DEPLOY_CMD="$DEPLOY_CMD --broadcast"
else
    echo "⚠️  ADMIN_ADDRESS not set, using msg.sender as admin"
    DEPLOY_CMD="$DEPLOY_CMD --broadcast"
fi

# Deploy
echo "📤 Deploying to $NETWORK network..."
echo "   RPC URL: $RPC_URL"
echo ""

eval $DEPLOY_CMD

echo ""
echo "✅ Deployment complete!"
echo ""
echo "💡 Next steps:"
echo "   1. Save the proxy address from the output above"
echo "   2. Use ./scripts/interact.sh to interact with the contract"
echo "   3. Use ./scripts/upgrade.sh to upgrade to V2"
echo ""
echo "Example:"
echo "   export PROXY_ADDRESS=<proxy_address_from_output>"
echo "   ./scripts/interact.sh"
