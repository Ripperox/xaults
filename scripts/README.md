# Xaults Scripts

This directory contains automation scripts for common development tasks.

## Available Scripts

### Setup & Build

- **`setup.sh`** - Complete project setup
  ```bash
  ./scripts/setup.sh
  ```
  Installs dependencies, builds contracts, and runs tests.

- **`build.sh`** - Build contracts
  ```bash
  ./scripts/build.sh
  ```

### Testing

- **`test.sh`** - Run test suite with various options
  ```bash
  ./scripts/test.sh              # Standard tests
  ./scripts/test.sh -vv           # Verbose output
  ./scripts/test.sh --gas         # With gas report
  ./scripts/test.sh --match test_CompleteUpgradeLifecycle  # Specific test
  ./scripts/test.sh --coverage    # Coverage report
  ```

### Deployment

- **`start-anvil.sh`** - Start local Anvil testnet
  ```bash
  ./scripts/start-anvil.sh
  ```

- **`deploy.sh`** - Deploy V1 to network
  ```bash
  # Local (default)
  ./scripts/deploy.sh

  # With custom settings
  export PRIVATE_KEY=0x...
  export ADMIN_ADDRESS=0x...
  export RPC_URL=http://127.0.0.1:8545
  ./scripts/deploy.sh
  ```

- **`upgrade.sh`** - Upgrade to V2
  ```bash
  export PROXY_ADDRESS=0x...
  export PRIVATE_KEY=0x...
  ./scripts/upgrade.sh
  ```

### Interaction

- **`interact.sh`** - Show CLI interaction examples
  ```bash
  export PROXY_ADDRESS=0x...
  ./scripts/interact.sh
  ```
  Displays example `cast` commands for interacting with the contract.

### Verification

- **`verify-storage.sh`** - Verify storage layout safety
  ```bash
  ./scripts/verify-storage.sh
  ```
  Analyzes storage layouts to ensure upgrade safety.

## Quick Start Workflow

```bash
# 1. Setup project
./scripts/setup.sh

# 2. Start local testnet (in separate terminal)
./scripts/start-anvil.sh

# 3. Deploy V1
export PRIVATE_KEY=0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
export ADMIN_ADDRESS=0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266
./scripts/deploy.sh

# 4. Save proxy address and interact
export PROXY_ADDRESS=<from_deployment_output>
./scripts/interact.sh

# 5. Upgrade to V2
./scripts/upgrade.sh
```

## Environment Variables

Common environment variables used across scripts:

- `RPC_URL` - RPC endpoint (default: http://127.0.0.1:8545)
- `PRIVATE_KEY` - Private key for transactions
- `ADMIN_ADDRESS` - Address to grant admin role
- `PROXY_ADDRESS` - Deployed proxy contract address
- `USER_ADDRESS` - User address for testing
- `ADMIN_PK` - Admin private key for CLI interactions

## Making Scripts Executable

If scripts are not executable, run:

```bash
chmod +x scripts/*.sh
```
