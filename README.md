# Code Authorship Smart Contract

A comprehensive IP registry smart contract for software code authorship verification and license management on the Stacks blockchain. This contract enables developers to register code ownership, manage licensing terms, and verify intellectual property rights in a decentralized manner.

## Features

- **Code Registration**: Register software code with cryptographic hash verification
- **Authorship Verification**: Verify code ownership using blockchain records
- **License Management**: Support for multiple license types (MIT, Apache 2.0, GPL, BSD, Proprietary)
- **Ownership Transfer**: Secure two-party ownership transfer process
- **Access Control**: Grant and revoke access permissions to specific users
- **Hash-based Lookup**: Efficient code identification using cryptographic hashes
- **Active/Inactive Status**: Enable or disable code entries
- **Commercial Usage Rights**: Define commercial use, modification, and distribution permissions

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Clarity Version**: 2
- **Epoch**: 2.5

### Supported License Types

1. MIT (ID: 1)
2. Apache 2.0 (ID: 2)
3. GPL (ID: 3)
4. BSD (ID: 4)
5. Proprietary (ID: 5)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) CLI tool
- Node.js (for optional tooling)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd code-authorship
```

2. Navigate to the contract directory:
```bash
cd code-authorship_contract
```

3. Install Clarinet if not already installed:
```bash
curl -L https://github.com/hirosystems/clarinet/releases/latest/download/clarinet-linux-x64.tar.gz | tar xz
```

4. Check the contract:
```bash
clarinet check
```

## Usage Examples

### Register Code

```clarity
(contract-call? .code-authorship register-code
    "My Awesome Library"
    "A utility library for data processing"
    0x1234567890abcdef1234567890abcdef12345678  ;; code hash
    u1  ;; MIT license
    "Permission is hereby granted, free of charge..."  ;; license text
    true   ;; commercial use allowed
    true   ;; modification allowed
    true   ;; distribution allowed
    true   ;; attribution required
)
```

### Verify Authorship

```clarity
(contract-call? .code-authorship verify-authorship
    0x1234567890abcdef1234567890abcdef12345678  ;; code hash
    'SP1234567890ABCDEF  ;; claimed author principal
)
```

### Get Code Information

```clarity
(contract-call? .code-authorship get-code-info u1)  ;; code ID
```

### Transfer Ownership

```clarity
;; Step 1: Current owner initiates transfer
(contract-call? .code-authorship initiate-ownership-transfer
    u1  ;; code ID
    'SP9876543210FEDCBA  ;; new owner principal
)

;; Step 2: New owner accepts transfer
(contract-call? .code-authorship accept-ownership-transfer
    u1  ;; code ID
    'SP1234567890ABCDEF  ;; previous owner principal
)
```

### Grant Access Permissions

```clarity
(contract-call? .code-authorship grant-access
    u1  ;; code ID
    'SP1111111111111111  ;; grantee principal
    true   ;; can read
    false  ;; cannot modify
)
```

## Contract Functions Documentation

### Public Functions

#### `register-code`
Register new code with authorship and licensing information.

**Parameters:**
- `title` (string-ascii 100): Code title
- `description` (string-ascii 500): Code description
- `code-hash` (buff 32): Cryptographic hash of the code
- `license-type` (uint): License type ID (1-5)
- `license-text` (string-ascii 1000): Full license text
- `commercial-use` (bool): Commercial usage permission
- `modification-allowed` (bool): Modification permission
- `distribution-allowed` (bool): Distribution permission
- `attribution-required` (bool): Attribution requirement

**Returns:** `(ok code-id)` on success

#### `update-code`
Update code information (author only).

**Parameters:**
- `code-id` (uint): Code identifier
- `title` (string-ascii 100): New title
- `description` (string-ascii 500): New description
- `is-active` (bool): Active status

#### `initiate-ownership-transfer`
Begin ownership transfer process.

**Parameters:**
- `code-id` (uint): Code identifier
- `new-owner` (principal): New owner address

#### `accept-ownership-transfer`
Accept pending ownership transfer.

**Parameters:**
- `code-id` (uint): Code identifier
- `from` (principal): Previous owner address

#### `grant-access` / `revoke-access`
Manage access permissions for other users.

### Read-Only Functions

#### `get-code-info`
Retrieve complete code registration information.

#### `get-code-id-by-hash`
Find code ID using cryptographic hash.

#### `get-license-details`
Get detailed license information.

#### `check-access`
Verify user access permissions.

#### `verify-authorship`
Verify code ownership claims.

#### `get-total-codes`
Get total number of registered codes.

## Deployment Guide

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
::deploy_contracts
```

3. Test functions:
```clarity
::get_contracts
(contract-call? .code-authorship get-total-codes)
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deployments apply --devnet
```

### Mainnet Deployment

1. Update `settings/Mainnet.toml` with production configuration
2. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

## Security Notes

### Access Control
- Only code authors can update their registered code
- Ownership transfers require approval from both parties
- Access permissions can only be granted by code authors

### Data Integrity
- Code hashes must be unique across the registry
- All inputs are validated for proper format and constraints
- License types are restricted to predefined values

### Best Practices
- Always verify code hashes before registration
- Use strong cryptographic hashes (SHA-256 recommended)
- Regularly audit access permissions
- Keep license texts accurate and up-to-date
- Test ownership transfers on testnet first

### Error Codes
- `u100`: Owner only operation
- `u101`: Code not found
- `u102`: Code already exists
- `u103`: Unauthorized access
- `u104`: Invalid license type
- `u105`: Invalid input parameters

## Project Structure

```
code-authorship_contract/
├── contracts/
│   └── code-authorship.clar    # Main contract
├── settings/
│   ├── Devnet.toml            # Development settings
│   ├── Testnet.toml           # Testnet configuration
│   └── Mainnet.toml           # Mainnet configuration
├── Clarinet.toml              # Project configuration
└── package.json               # Node.js dependencies
```

## License

This smart contract project is available under standard open source licensing terms. Individual code registered through the contract maintains its own specified license terms.