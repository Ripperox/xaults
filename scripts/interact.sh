#!/bin/bash
# CLI interaction script for AssetToken
# Provides examples of how to interact with the contract

set -e

# Configuration
RPC_URL=${RPC_URL:-"http://127.0.0.1:8545"}
PROXY_ADDRESS=${PROXY_ADDRESS:-""}
ADMIN_PK=${ADMIN_PK:-"0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80"}
USER_ADDRESS=${USER_ADDRESS:-"0x70997970C51812dc3A010C7d01b50e0d17dc79C8"}

echo "🔗 AssetToken CLI Interaction Examples"
echo ""

if [ -z "$PROXY_ADDRESS" ]; then
    echo "⚠️  PROXY_ADDRESS not set. Using example commands."
    echo ""
    echo "To use with your deployed contract:"
    echo "   export PROXY_ADDRESS=<your_proxy_address>"
    echo "   ./scripts/interact.sh"
    echo ""
    PROXY_ADDRESS="<YOUR_PROXY_ADDRESS>"
fi

echo "Configuration:"
echo "   RPC URL: $RPC_URL"
echo "   Proxy: $PROXY_ADDRESS"
echo "   Admin PK: ${ADMIN_PK:0:10}..."
echo "   User Address: $USER_ADDRESS"
echo ""

# Function to display command
show_cmd() {
    echo "📝 $1"
    echo "   $2"
    echo ""
}

echo "=== READ OPERATIONS ==="
echo ""

show_cmd "Get token name" \
    "cast call $PROXY_ADDRESS 'name()' --rpc-url $RPC_URL"

show_cmd "Get token symbol" \
    "cast call $PROXY_ADDRESS 'symbol()' --rpc-url $RPC_URL"

show_cmd "Get max supply" \
    "cast call $PROXY_ADDRESS 'maxSupply()' --rpc-url $RPC_URL"

show_cmd "Get version" \
    "cast call $PROXY_ADDRESS 'version()' --rpc-url $RPC_URL"

show_cmd "Get total supply" \
    "cast call $PROXY_ADDRESS 'totalSupply()' --rpc-url $RPC_URL"

show_cmd "Get user balance" \
    "cast call $PROXY_ADDRESS 'balanceOf(address)' $USER_ADDRESS --rpc-url $RPC_URL"

echo "=== WRITE OPERATIONS ==="
echo ""

show_cmd "Mint 100 tokens to user" \
    "cast send $PROXY_ADDRESS 'mint(address,uint256)' $USER_ADDRESS 100000000000000000000 --rpc-url $RPC_URL --private-key $ADMIN_PK"

show_cmd "Transfer 50 tokens" \
    "cast send $PROXY_ADDRESS 'transfer(address,uint256)' $USER_ADDRESS 50000000000000000000 --rpc-url $RPC_URL --private-key $ADMIN_PK"

if [ "$PROXY_ADDRESS" != "<YOUR_PROXY_ADDRESS>" ]; then
    echo "=== V2 OPERATIONS (if upgraded) ==="
    echo ""
    
    show_cmd "Pause contract" \
        "cast send $PROXY_ADDRESS 'pause()' --rpc-url $RPC_URL --private-key $ADMIN_PK"
    
    show_cmd "Unpause contract" \
        "cast send $PROXY_ADDRESS 'unpause()' --rpc-url $RPC_URL --private-key $ADMIN_PK"
    
    show_cmd "Check if paused" \
        "cast call $PROXY_ADDRESS 'paused()' --rpc-url $RPC_URL"
fi

echo "💡 Tip: Copy and paste the commands above to execute them!"
echo ""
echo "Example usage:"
echo "   export PROXY_ADDRESS=0x5FbDB2315678afecb367f032d93F642f64180aa3"
echo "   cast call \$PROXY_ADDRESS 'name()' --rpc-url $RPC_URL"
