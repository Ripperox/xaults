# Xaults Upgradeable Asset Tokenizer

A UUPS-upgradeable ERC-20 smart contract system for tokenized financial assets.

## Features

- **UUPS Upgradeability**: Safely upgrade contract logic while preserving state
- **Role-Based Access Control**: `DEFAULT_ADMIN_ROLE` for upgrades, `MINTER_ROLE` for minting
- **Max Supply Cap**: Prevents minting beyond the configured maximum
- **Pausable (V2)**: Emergency pause functionality for transfers
- **Automation Scripts**: Complete set of shell scripts for all common operations

## Quick Start with Scripts

This project includes **8 automation scripts** for all common tasks. **Scripts are the recommended and easiest way to interact with this project.**

### Essential Scripts

```bash
# 1. Complete setup (one command does it all)
./scripts/setup.sh

# 2. Run all tests
./scripts/test.sh

# 3. Build contracts
./scripts/build.sh
```

### Deployment Scripts

```bash
# 1. Start local testnet (run in separate terminal)
./scripts/start-anvil.sh

# 2. Deploy V1 contract
export PRIVATE_KEY=0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
export ADMIN_ADDRESS=0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266
./scripts/deploy.sh

# 3. Upgrade to V2
export PROXY_ADDRESS=<from_deployment_output>
./scripts/upgrade.sh
```

### Utility Scripts

```bash
# View all CLI interaction examples
export PROXY_ADDRESS=<your_proxy_address>
./scripts/interact.sh

# Verify storage layout safety
./scripts/verify-storage.sh
```

> **💡 Tip**: All scripts are executable and include help text. See the [Available Scripts Reference](#available-scripts-reference) section below for complete documentation.

## Project Structure

```
xaults/
├── src/
│   ├── AssetToken.sol      # V1 implementation
│   └── AssetTokenV2.sol    # V2 with pause functionality
├── test/
│   └── AssetToken.t.sol    # Comprehensive test suite
├── script/
│   └── Deploy.s.sol        # Solidity deployment scripts
├── scripts/
│   ├── setup.sh            # Complete project setup
│   ├── build.sh            # Build contracts
│   ├── test.sh             # Run tests with options
│   ├── deploy.sh           # Deploy V1 to network
│   ├── upgrade.sh          # Upgrade to V2
│   ├── interact.sh         # CLI interaction examples
│   ├── start-anvil.sh      # Start local testnet
│   ├── verify-storage.sh    # Verify storage layout
│   └── README.md           # Scripts documentation
├── foundry.toml            # Foundry configuration
└── README.md
```

## Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- Git
- Bash (for running scripts)

## Setup

### Using Setup Script (Recommended)

```bash
# Clone or navigate to project directory
cd xaults

# Make scripts executable (if needed)
chmod +x scripts/*.sh

# Run setup script (installs dependencies, builds, and tests)
./scripts/setup.sh
```

The setup script will:
- ✅ Check if Foundry is installed
- ✅ Install all dependencies (OpenZeppelin contracts, forge-std)
- ✅ Build all contracts
- ✅ Run the test suite

### Manual Setup

If you prefer manual setup:

```bash
# Clone or navigate to project directory
cd xaults

# Install dependencies
forge install OpenZeppelin/openzeppelin-contracts --no-commit
forge install OpenZeppelin/openzeppelin-contracts-upgradeable --no-commit
forge install foundry-rs/forge-std --no-commit

# Build contracts
forge build
# Or use: ./scripts/build.sh
```

## Run Tests

### Using Test Script (Recommended)

The `test.sh` script provides a convenient interface for running tests with various options:

```bash
# Run all tests (standard output)
./scripts/test.sh

# Run with verbosity levels
./scripts/test.sh -v          # Level 2 verbosity
./scripts/test.sh -vv         # Level 3 verbosity  
./scripts/test.sh -vvv        # Level 4 verbosity

# Run specific test by name pattern
./scripts/test.sh --match test_CompleteUpgradeLifecycle

# Generate gas report
./scripts/test.sh --gas

# Generate coverage report
./scripts/test.sh --coverage
```

**Test Script Options:**
- `./scripts/test.sh` - Standard test run
- `./scripts/test.sh -v` or `-vv` or `-vvv` - Verbose output
- `./scripts/test.sh --gas` - Gas usage report
- `./scripts/test.sh --match <pattern>` - Run tests matching pattern
- `./scripts/test.sh --coverage` - Coverage report

### Manual Commands

If you prefer using Foundry directly:

```bash
# Run all tests
forge test

# Run with verbosity
forge test -vvv

# Run specific test
forge test --match-test test_CompleteUpgradeLifecycle -vvv

# Generate gas report
forge test --gas-report
```

## Deployment Workflow

### Complete Deployment Using Scripts

**Step 1: Start Local Testnet**

In a separate terminal, start Anvil:

```bash
./scripts/start-anvil.sh
```

This starts a local testnet on `http://127.0.0.1:8545` with 10 pre-funded accounts.

**Step 2: Deploy V1**

In another terminal, deploy the V1 contract:

```bash
# Set environment variables
export PRIVATE_KEY=0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
export ADMIN_ADDRESS=0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266

# Deploy
./scripts/deploy.sh
```

The script will:
- Build contracts
- Deploy V1 implementation
- Deploy ERC1967Proxy
- Initialize with admin and 1M max supply
- Display contract addresses

**Step 3: Upgrade to V2**

After deployment, save the proxy address and upgrade:

```bash
# Set proxy address from deployment output
export PROXY_ADDRESS=<proxy_address_from_step_2>
export PRIVATE_KEY=0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80

# Upgrade
./scripts/upgrade.sh
```

**Deployment Script Options:**

```bash
# Deploy with custom RPC URL
export RPC_URL=https://sepolia.infura.io/v3/YOUR_KEY
./scripts/deploy.sh

# Deploy with custom network
export NETWORK=sepolia
export RPC_URL=https://sepolia.infura.io/v3/YOUR_KEY
./scripts/deploy.sh
```

### Manual Deployment

If you prefer manual deployment:

```bash
# Start Anvil
anvil
# Or: ./scripts/start-anvil.sh

# Deploy V1
forge script script/Deploy.s.sol:DeployAssetToken \
    --rpc-url http://127.0.0.1:8545 \
    --broadcast

# Upgrade to V2
export PROXY_ADDRESS=<your_proxy_address>
forge script script/Deploy.s.sol:UpgradeToV2 \
    --sig "run(address)" $PROXY_ADDRESS \
    --rpc-url http://127.0.0.1:8545 \
    --broadcast
```

## Contract Interaction

### Using Interaction Script (Recommended)

The `interact.sh` script displays all available CLI commands for interacting with your deployed contract:

```bash
# Set your proxy address
export PROXY_ADDRESS=<deployed_proxy_address>

# Show all interaction examples
./scripts/interact.sh
```

The script will display ready-to-use `cast` commands for:
- Reading token information (name, symbol, supply, balance)
- Minting tokens
- Transferring tokens
- Pausing/unpausing (V2 only)

**Example Output:**
```
=== READ OPERATIONS ===

📝 Get token name
   cast call 0x... "name()" --rpc-url http://127.0.0.1:8545

📝 Get token symbol
   cast call 0x... "symbol()" --rpc-url http://127.0.0.1:8545
...
```

Simply copy and paste the commands to execute them!

### Manual CLI Commands

If you prefer manual commands:

```bash
# Set environment variables
export PROXY=<deployed_proxy_address>
export ADMIN_PK=0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
export USER=0x70997970C51812dc3A010C7d01b50e0d17dc79C8

# Read operations
cast call $PROXY "name()" --rpc-url http://127.0.0.1:8545
cast call $PROXY "symbol()" --rpc-url http://127.0.0.1:8545
cast call $PROXY "maxSupply()" --rpc-url http://127.0.0.1:8545
cast call $PROXY "version()" --rpc-url http://127.0.0.1:8545
cast call $PROXY "balanceOf(address)" $USER --rpc-url http://127.0.0.1:8545

# Write operations
cast send $PROXY "mint(address,uint256)" $USER 100000000000000000000 \
    --rpc-url http://127.0.0.1:8545 \
    --private-key $ADMIN_PK

# V2 operations (after upgrade)
cast send $PROXY "pause()" --rpc-url http://127.0.0.1:8545 --private-key $ADMIN_PK
cast send $PROXY "unpause()" --rpc-url http://127.0.0.1:8545 --private-key $ADMIN_PK
```

## Storage Layout Safety Verification

### Using Verification Script

Verify storage layout safety automatically:

```bash
./scripts/verify-storage.sh
```

This script:
- Inspects V1 and V2 storage layouts
- Explains safety guarantees
- Validates upgrade compatibility

### Manual Verification

The upgrade from V1 to V2 is storage-safe because:

**1. Inheritance Chain Analysis**

**V1 (AssetToken)** inherits:
- `Initializable` (storage gap)
- `ERC20Upgradeable` (storage gap)
- `AccessControlUpgradeable` (storage gap)
- `UUPSUpgradeable` (no storage)
- Custom: `maxSupply` (uint256)

**V2 (AssetTokenV2)** extends V1 and adds:
- `PausableUpgradeable` (storage gap)
- Custom: `PAUSER_ROLE` constant (no storage)

**2. Verification Commands**

```bash
# Inspect V1 storage layout
forge inspect AssetToken storage-layout

# Inspect V2 storage layout
forge inspect AssetTokenV2 storage-layout
```

**3. Safety Guarantees**

- ✅ **No slot reordering**: V2 inherits from V1, preserving all existing slots
- ✅ **Storage gaps**: OpenZeppelin contracts use `__gap` arrays for future-proof upgrades
- ✅ **Append-only**: New storage in V2 (Pausable state) is added at the end
- ✅ **Constants don't use storage**: `PAUSER_ROLE` is a constant, not a state variable

**4. Test Verification**

The `test_Upgrade_StatePersistence` test validates:
- User balances persist after upgrade
- Total supply is unchanged
- Token metadata (name, symbol) preserved
- Max supply configuration intact
- Role assignments maintained

Run the test:
```bash
./scripts/test.sh --match test_Upgrade_StatePersistence
```

## Available Scripts Reference

| Script | Purpose | Usage |
|--------|---------|-------|
| `setup.sh` | Complete project setup | `./scripts/setup.sh` |
| `build.sh` | Build contracts | `./scripts/build.sh` |
| `test.sh` | Run tests with options | `./scripts/test.sh [options]` |
| `start-anvil.sh` | Start local testnet | `./scripts/start-anvil.sh` |
| `deploy.sh` | Deploy V1 to network | `./scripts/deploy.sh` |
| `upgrade.sh` | Upgrade to V2 | `./scripts/upgrade.sh` |
| `interact.sh` | Show CLI examples | `./scripts/interact.sh` |
| `verify-storage.sh` | Verify storage safety | `./scripts/verify-storage.sh` |

For detailed script documentation, see [`scripts/README.md`](scripts/README.md).

## Environment Variables

Common environment variables used by scripts:

| Variable | Description | Default |
|----------|-------------|---------|
| `RPC_URL` | RPC endpoint | `http://127.0.0.1:8545` |
| `PRIVATE_KEY` | Private key for transactions | - |
| `ADMIN_ADDRESS` | Address to grant admin role | `msg.sender` |
| `PROXY_ADDRESS` | Deployed proxy contract address | - |
| `USER_ADDRESS` | User address for testing | `0x7099...` |
| `ADMIN_PK` | Admin private key for CLI | `0xac09...` (Anvil default) |
| `NETWORK` | Network name | `local` |

## Complete Workflow Example

Here's a complete workflow from setup to interaction:

```bash
# 1. Setup project
./scripts/setup.sh

# 2. Start local testnet (Terminal 1)
./scripts/start-anvil.sh

# 3. Deploy V1 (Terminal 2)
export PRIVATE_KEY=0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
export ADMIN_ADDRESS=0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266
./scripts/deploy.sh

# 4. Save proxy address from output
export PROXY_ADDRESS=0x5FbDB2315678afecb367f032d93F642f64180aa3

# 5. Upgrade to V2
./scripts/upgrade.sh

# 6. View interaction examples
./scripts/interact.sh

# 7. Verify storage layout
./scripts/verify-storage.sh
```

## Contract Addresses (Example - Anvil)

| Contract | Address |
|----------|---------|
| V1 Implementation | `<from deployment>` |
| ERC1967Proxy | `<from deployment>` |
| V2 Implementation | `<from upgrade>` |

## License

MIT
