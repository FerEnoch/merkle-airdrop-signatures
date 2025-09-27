# Merkle Airdrop with Signatures

A secure ERC20 token airdrop system using Merkle proofs and EIP-712 signatures, built with Foundry and compatible with zkSync.

## Overview

This project implements a gas-efficient airdrop mechanism that combines:
- **Merkle Tree Verification**: Ensures only eligible addresses can claim tokens
- **EIP-712 Signatures**: Prevents unauthorized claims through cryptographic signatures
- **zkSync Compatibility**: Deployable on zkSync Era for reduced costs

## Smart Contracts

- **`BagelToken.sol`**: ERC20 token with minting capabilities
- **`MerkleAirdrop.sol`**: Core airdrop contract with signature verification

## Features

✅ Merkle proof-based eligibility verification  
✅ EIP-712 signature protection against unauthorized claims  
✅ Gas-efficient batch claim prevention  
✅ zkSync Era compatibility  
✅ Comprehensive test coverage  

## Quick Start

### Prerequisites
- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- Docker (for zkSync local node)
- Node.js (for zkSync CLI)

### Build & Test
```bash
forge build
forge test
```

### Deploy on zkSync Local
```bash
# Make the script executable
chmod +x interactZK.sh

# Run the full deployment and interaction flow
./interactZK.sh
```

This script will:
1. Start a zkSync local node
2. Deploy BagelToken and MerkleAirdrop contracts
3. Generate and verify signatures
4. Execute a complete airdrop claim

## Project Structure

```
├── src/
│   ├── BagelToken.sol         # ERC20 token contract
│   └── MerkleAirdrop.sol      # Main airdrop contract
├── script/
│   ├── MakeMerkle.s.sol       # Merkle tree generation
│   └── GenerateInput.s.sol    # Input data generation
├── test/
│   └── MerkleAirdrop.t.sol    # Comprehensive tests
└── interactZK.sh              # zkSync deployment script
```

## Security Features

- **Merkle Proof Validation**: Prevents unauthorized address claims
- **EIP-712 Signatures**: Cryptographic protection against replay attacks
- **Single Claim Prevention**: Each address can only claim once
- **OpenZeppelin Integration**: Battle-tested security primitives
