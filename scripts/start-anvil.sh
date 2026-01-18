#!/bin/bash
# Start Anvil local testnet with predefined accounts
# Useful for local development and testing

set -e

PORT=${PORT:-8545}
CHAIN_ID=${CHAIN_ID:-31337}

echo "🔷 Starting Anvil local testnet..."
echo "   Port: $PORT"
echo "   Chain ID: $CHAIN_ID"
echo ""
echo "📋 Default Accounts (with 10000 ETH each):"
echo "   Account 0: 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266"
echo "   Private Key: 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80"
echo ""
echo "   Account 1: 0x70997970C51812dc3A010C7d01b50e0d17dc79C8"
echo "   Private Key: 0x59c6995e998f97a5a0044966f0945389dc9e86dae88c7a8412f4603b6b78690d"
echo ""
echo "Press Ctrl+C to stop Anvil"
echo ""

anvil --port $PORT --chain-id $CHAIN_ID
