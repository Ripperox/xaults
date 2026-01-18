# Xaults Upgradeable Asset Tokenizer

A UUPS-upgradeable ERC-20 smart contract system for tokenized financial assets.

## Features

- **UUPS Upgradeability**: Safely upgrade contract logic while preserving state
- **Role-Based Access Control**: `DEFAULT_ADMIN_ROLE` for upgrades, `MINTER_ROLE` for minting
- **Max Supply Cap**: Prevents minting beyond the configured maximum
- **Pausable (V2)**: Emergency pause functionality for transfers

## Project Structure

```
xaults/
├── src/
│   ├── AssetToken.sol      # V1 implementation
│   └── AssetTokenV2.sol    # V2 with pause functionality
├── test/
│   └── AssetToken.t.sol    # Comprehensive test suite
├── script/
│   └── Deploy.s.sol        # Deployment scripts
├── foundry.toml            # Foundry configuration
└── README.md
```

## Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- Git

## Setup

```bash
# Clone or navigate to project directory
cd xaults

# Install dependencies
forge install OpenZeppelin/openzeppelin-contracts --no-commit
forge install OpenZeppelin/openzeppelin-contracts-upgradeable --no-commit
forge install foundry-rs/forge-std --no-commit

# Build contracts
forge build
```

## Run Tests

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

## Deploy to Local Testnet

### Start Anvil (Local Node)

```bash
anvil
```

### Deploy V1

```bash
# Using default Anvil account
forge script script/Deploy.s.sol:DeployAssetToken \
    --rpc-url http://127.0.0.1:8545 \
    --broadcast

# With custom private key and admin
PRIVATE_KEY=0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 \
ADMIN_ADDRESS=0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 \
forge script script/Deploy.s.sol:DeployAssetToken \
    --rpc-url http://127.0.0.1:8545 \
    --broadcast
```

### Upgrade to V2

After deploying V1, you can upgrade to V2:

```bash
# Set the proxy address from V1 deployment
PROXY_ADDRESS=<your_proxy_address>

# Upgrade to V2 (requires admin private key)
PRIVATE_KEY=0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 \
forge script script/Deploy.s.sol:UpgradeToV2 \
    --sig "run(address)" $PROXY_ADDRESS \
    --rpc-url http://127.0.0.1:8545 \
    --broadcast
```

## CLI Interaction Examples

After deploying to a local Anvil testnet:

```bash
# Set proxy address from deployment output
PROXY=<deployed_proxy_address>
ADMIN_PK=0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
USER=0x70997970C51812dc3A010C7d01b50e0d17dc79C8

# Check token info
cast call $PROXY "name()" --rpc-url http://127.0.0.1:8545
cast call $PROXY "symbol()" --rpc-url http://127.0.0.1:8545
cast call $PROXY "maxSupply()" --rpc-url http://127.0.0.1:8545
cast call $PROXY "version()" --rpc-url http://127.0.0.1:8545

# Mint 100 tokens to user (as admin)
cast send $PROXY "mint(address,uint256)" $USER 100000000000000000000 \
    --rpc-url http://127.0.0.1:8545 \
    --private-key $ADMIN_PK

# Check balance
cast call $PROXY "balanceOf(address)" $USER --rpc-url http://127.0.0.1:8545

# After upgrading to V2, pause the contract
cast send $PROXY "pause()" \
    --rpc-url http://127.0.0.1:8545 \
    --private-key $ADMIN_PK

# Unpause the contract
cast send $PROXY "unpause()" \
    --rpc-url http://127.0.0.1:8545 \
    --private-key $ADMIN_PK
```

## Storage Layout Safety Verification

The upgrade from V1 to V2 is storage-safe because:

### 1. Inheritance Chain Analysis

**V1 (AssetToken)** inherits:
- `Initializable` (storage gap)
- `ERC20Upgradeable` (storage gap)
- `AccessControlUpgradeable` (storage gap)
- `UUPSUpgradeable` (no storage)
- Custom: `maxSupply` (uint256)

**V2 (AssetTokenV2)** extends V1 and adds:
- `PausableUpgradeable` (storage gap)
- Custom: `PAUSER_ROLE` constant (no storage)

### 2. Verification Commands

```bash
# Inspect V1 storage layout
forge inspect AssetToken storage-layout

# Inspect V2 storage layout
forge inspect AssetTokenV2 storage-layout
```

### 3. Safety Guarantees

- **No slot reordering**: V2 inherits from V1, preserving all existing slots
- **Storage gaps**: OpenZeppelin contracts use `__gap` arrays for future-proof upgrades
- **Append-only**: New storage in V2 (Pausable state) is added at the end
- **Constants don't use storage**: `PAUSER_ROLE` is a constant, not a state variable

### 4. Test Verification

The `test_Upgrade_StatePersistence` test validates:
- User balances persist after upgrade
- Total supply is unchanged
- Token metadata (name, symbol) preserved
- Max supply configuration intact
- Role assignments maintained

## Contract Addresses (Example - Anvil)

| Contract | Address |
|----------|---------|
| V1 Implementation | `<from deployment>` |
| ERC1967Proxy | `<from deployment>` |
| V2 Implementation | `<from upgrade>` |

## License

MIT
