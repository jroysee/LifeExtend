# LifeExtend

A Clarity smart contract providing synthetic exposure to the longevity research and anti-aging biotech sector through a fungible token with governance and research funding capabilities.

## Overview

LifeExtend (LEXT) is a blockchain-based platform built on the Stacks network that connects token holders with longevity research projects. The contract enables transparent funding allocation, project registration, and community-driven support for anti-aging and longevity research initiatives.

## Features

- **Fungible Token Standard**: ERC-20-like fungible token implementation with 6 decimal precision
- **Research Project Registry**: Decentralized registration system for longevity research projects
- **Transparent Funding**: On-chain tracking of all funding allocations and contributions
- **Project Management**: Researcher-controlled project activation/deactivation
- **Token Governance**: Infrastructure for community voting and governance participation
- **Burn Mechanism**: Deflationary token economics through voluntary burning
- **Supply Management**: Owner-controlled minting for strategic purposes

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Token Name**: LifeExtend Token
- **Token Symbol**: LEXT
- **Decimals**: 6
- **Initial Supply**: 1,000,000 LEXT (1,000,000,000,000 base units)
- **Contract Version**: 1.0.0

## Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development environment
- Node.js (v16 or higher)
- npm or yarn package manager

## Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd LifeExtend
```

2. Navigate to the contract directory:
```bash
cd LifeExtend_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the installation:
```bash
clarinet --version
```

## Project Structure

```
LifeExtend/
├── LifeExtend_contract/
│   ├── contracts/
│   │   └── LifeExtend.clar          # Main smart contract
│   ├── tests/                        # Contract test files
│   ├── settings/                     # Configuration files
│   ├── Clarinet.toml                 # Clarinet configuration
│   ├── package.json                  # Node dependencies
│   └── vitest.config.js              # Test configuration
└── README.md                         # This file
```

## Usage Examples

### Initialize Contract

The contract must be initialized before use. Only the contract owner can initialize:

```clarity
(contract-call? .LifeExtend initialize)
```

### Transfer Tokens

Transfer LEXT tokens between addresses:

```clarity
(contract-call? .LifeExtend transfer u1000000 tx-sender 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 none)
```

### Register Research Project

Researchers can register longevity research projects:

```clarity
(contract-call? .LifeExtend register-research-project
  "Senolytic Drug Development"
  "Research into compounds that selectively eliminate senescent cells to combat aging")
```

### Allocate Funding

Token holders can fund registered research projects:

```clarity
(contract-call? .LifeExtend allocate-funding u1 u5000000)
```

### Query Token Balance

Check LEXT balance for any address:

```clarity
(contract-call? .LifeExtend get-balance 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### View Research Project

Retrieve details of a specific research project:

```clarity
(contract-call? .LifeExtend get-research-project u1)
```

## Contract Functions Documentation

### Public Functions

#### `initialize`
Initializes the contract and mints the initial token supply to the contract owner.
- **Authorization**: Contract owner only
- **Returns**: `(response bool uint)`
- **Errors**: `err-already-initialized`, `err-owner-only`

#### `transfer`
Transfers tokens from sender to recipient.
- **Parameters**:
  - `amount (uint)`: Amount to transfer (in base units)
  - `sender (principal)`: Sender address
  - `recipient (principal)`: Recipient address
  - `memo (optional buff 34)`: Optional transfer memo
- **Returns**: `(response bool uint)`
- **Errors**: `err-not-authorized`, `err-invalid-amount`, `err-insufficient-balance`

#### `register-research-project`
Registers a new longevity research project.
- **Parameters**:
  - `name (string-ascii 100)`: Project name
  - `description (string-ascii 500)`: Project description
- **Returns**: `(response uint uint)` - Returns the new project ID
- **Errors**: `err-not-initialized`, `err-research-already-exists`

#### `allocate-funding`
Allocates funding to a registered research project.
- **Parameters**:
  - `project-id (uint)`: Target project ID
  - `amount (uint)`: Funding amount in LEXT tokens
- **Returns**: `(response bool uint)`
- **Errors**: `err-not-initialized`, `err-invalid-amount`, `err-invalid-research-id`, `err-insufficient-balance`

#### `deactivate-project`
Deactivates a research project (researcher or owner only).
- **Parameters**:
  - `project-id (uint)`: Project ID to deactivate
- **Returns**: `(response bool uint)`
- **Errors**: `err-not-authorized`, `err-invalid-research-id`

#### `mint`
Mints additional tokens (owner only).
- **Parameters**:
  - `amount (uint)`: Amount to mint
  - `recipient (principal)`: Recipient address
- **Returns**: `(response bool uint)`
- **Errors**: `err-owner-only`, `err-invalid-amount`

#### `burn`
Burns tokens from the sender's balance.
- **Parameters**:
  - `amount (uint)`: Amount to burn
- **Returns**: `(response bool uint)`
- **Errors**: `err-invalid-amount`, `err-insufficient-balance`

### Read-Only Functions

#### `get-balance`
Returns the token balance of an account.
- **Parameters**: `account (principal)`
- **Returns**: `(response uint uint)`

#### `get-total-supply`
Returns the current total token supply.
- **Returns**: `(response uint uint)`

#### `get-token-info`
Returns comprehensive token metadata.
- **Returns**: `(response {name, symbol, decimals, total-supply} uint)`

#### `get-research-project`
Returns details of a specific research project.
- **Parameters**: `project-id (uint)`
- **Returns**: `(response (optional project-data) uint)`

#### `get-total-projects`
Returns the total number of registered research projects.
- **Returns**: `(response uint uint)`

#### `get-total-funding`
Returns the total funding allocated across all projects.
- **Returns**: `(response uint uint)`

#### `get-contribution`
Returns the contribution amount for a specific contributor and project.
- **Parameters**:
  - `contributor (principal)`
  - `project-id (uint)`
- **Returns**: `(response (optional {amount: uint}) uint)`

#### `is-initialized`
Checks if the contract has been initialized.
- **Returns**: `(response bool uint)`

#### `get-contract-owner`
Returns the contract owner address.
- **Returns**: `(response principal uint)`

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-authorized | Caller not authorized for this operation |
| u102 | err-insufficient-balance | Insufficient token balance |
| u103 | err-invalid-amount | Invalid amount (must be > 0) |
| u104 | err-already-initialized | Contract already initialized |
| u105 | err-not-initialized | Contract not yet initialized |
| u106 | err-invalid-research-id | Invalid or inactive research project ID |
| u107 | err-research-already-exists | Research project already exists |

## Development

### Running Tests

Execute the test suite:

```bash
clarinet test
```

### Check Contract Syntax

Verify Clarity syntax:

```bash
clarinet check
```

### Interactive Console

Launch the Clarinet console for interactive testing:

```bash
clarinet console
```

### Generate Documentation

Generate contract documentation:

```bash
clarinet docs
```

## Deployment Guide

### Testnet Deployment

1. Configure your Stacks testnet account in Clarinet.toml

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Initialize the contract:
```bash
clarinet run --testnet initialize
```

### Mainnet Deployment

1. Review and audit all contract code thoroughly

2. Update Clarinet.toml with mainnet configuration

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Initialize the contract with the owner account

5. Verify contract deployment on Stacks Explorer

### Post-Deployment Checklist

- [ ] Verify contract initialization
- [ ] Confirm initial supply minted to correct address
- [ ] Test token transfers
- [ ] Validate research project registration
- [ ] Test funding allocation mechanism
- [ ] Document contract address for users
- [ ] Update frontend/integration endpoints

## Security Considerations

### Access Control
- **Owner Functions**: Initialize, mint, and administrative functions are restricted to the contract owner
- **Researcher Functions**: Project deactivation requires researcher or owner authorization
- **User Functions**: Transfer and funding functions validate caller authorization

### Best Practices
- Always initialize the contract before performing any operations
- Validate project IDs before allocating funding
- Research projects can only receive funding when active
- Token amounts are validated to prevent zero or negative transfers
- All state changes emit events for transparency

### Audit Recommendations
- Conduct comprehensive security audit before mainnet deployment
- Review all public functions for potential attack vectors
- Test edge cases with maximum and minimum values
- Verify arithmetic operations for overflow/underflow protection
- Review access control logic thoroughly

### Known Limitations
- Contract owner has minting privileges (centralization risk)
- No built-in mechanism to withdraw allocated funds from projects
- Research project deactivation does not return funds to contributors
- Governance voting infrastructure is present but not fully implemented

## Token Economics

### Supply Management
- **Initial Supply**: 1,000,000 LEXT tokens
- **Minting**: Owner-controlled for strategic purposes
- **Burning**: User-voluntary deflationary mechanism
- **Decimals**: 6 decimal places for precise transactions

### Utility
- **Research Funding**: Primary use case for token allocation
- **Governance**: Token holdings represent voting weight
- **Project Support**: Direct funding mechanism for longevity research
- **Community Building**: Aligns stakeholder incentives around anti-aging research

## Contributing

Contributions are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with detailed description

## License

This project is licensed under the terms specified in the repository license file.

## Disclaimer

This smart contract is provided as-is for research and development purposes. Users should conduct their own due diligence and security audits before deploying to production environments. The contract involves financial transactions and should be thoroughly tested and audited by security professionals.

## Support

For questions, issues, or contributions:
- Open an issue in the repository
- Review existing documentation
- Check Clarity language documentation at [clarity-lang.org](https://clarity-lang.org)
- Visit Stacks documentation at [docs.stacks.co](https://docs.stacks.co)

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language. Designed to support the longevity research and anti-aging biotech sector through decentralized funding mechanisms.
