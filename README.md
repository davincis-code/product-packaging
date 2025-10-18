# Product Packaging

An IP registry smart contract for product packaging design and trade dress protection on the Stacks blockchain.

## Overview

Product Packaging is a Clarity smart contract that enables creators to register and manage intellectual property rights for product packaging designs and trade dress. The contract provides on-chain proof of ownership with immutable registration timestamps, creating a permanent record of design ownership on the Stacks blockchain.

## Features

- **Design Registration**: Register product packaging designs with unique hash identifiers
- **Ownership Management**: Transfer ownership of registered designs to other principals
- **Design Protection**: Prevent duplicate registrations through design hash verification
- **Status Management**: Revoke registrations when needed while maintaining historical records
- **Owner Indexing**: Efficiently query all registrations by owner
- **Description Updates**: Update registration descriptions while maintaining design integrity
- **Verification System**: Verify ownership claims and registration status

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v2
- **Epoch**: 2.5
- **Contract Name**: product-packaging
- **Version**: 1.0.0

### Data Structures

#### Registrations Map
Stores complete registration details indexed by registry ID:
- `owner`: Principal address of the design owner
- `design-hash`: SHA-256 hash of the design (64-character ASCII string)
- `product-name`: Name of the product (up to 100 UTF-8 characters)
- `description`: Design description (up to 500 UTF-8 characters)
- `registration-height`: Block height at registration time
- `status`: Current status ("active" or "revoked")

#### Supporting Maps
- `owner-registrations`: Maps owner and index to registry IDs for efficient lookup
- `owner-registry-count`: Tracks total registrations per owner
- `design-hash-to-id`: Maps design hashes to registry IDs for duplicate prevention

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for deployment and interaction

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd product-packaging
```

2. Navigate to the contract directory:
```bash
cd product-packaging_contract
```

3. Verify the contract:
```bash
clarinet check
```

4. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Register a New Design

Register a product packaging design with its unique hash:

```clarity
(contract-call? .product-packaging register-design
    "a1b2c3d4e5f6g7h8i9j0k1l2m3n4o5p6q7r8s9t0u1v2w3x4y5z6a7b8c9d0e1f2"
    u"Eco-Friendly Coffee Bag"
    u"Sustainable kraft paper coffee bag with biodegradable valve and custom typography")
```

**Returns**: `(ok u1)` where `u1` is the registry ID

### Query a Registration

Retrieve registration details by ID:

```clarity
(contract-call? .product-packaging get-registration u1)
```

**Returns**:
```clarity
(ok (some {
    owner: ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM,
    design-hash: "a1b2c3d4e5f6g7h8i9j0k1l2m3n4o5p6q7r8s9t0u1v2w3x4y5z6a7b8c9d0e1f2",
    product-name: u"Eco-Friendly Coffee Bag",
    description: u"Sustainable kraft paper coffee bag with biodegradable valve and custom typography",
    registration-height: u1234,
    status: "active"
}))
```

### Check if Design is Already Registered

Before registering, verify if a design hash exists:

```clarity
(contract-call? .product-packaging is-design-registered
    "a1b2c3d4e5f6g7h8i9j0k1l2m3n4o5p6q7r8s9t0u1v2w3x4y5z6a7b8c9d0e1f2")
```

**Returns**: `(ok true)` or `(ok false)`

### Update Description

Owners can update their registration descriptions:

```clarity
(contract-call? .product-packaging update-description
    u1
    u"Updated: Sustainable kraft paper coffee bag with improved biodegradable valve")
```

**Returns**: `(ok true)`

### Transfer Ownership

Transfer a registration to a new owner:

```clarity
(contract-call? .product-packaging transfer-ownership
    u1
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

**Returns**: `(ok true)`

### Revoke a Registration

Owners can revoke their registrations:

```clarity
(contract-call? .product-packaging revoke-registration u1)
```

**Returns**: `(ok true)`

### Query Owner's Registrations

Get the total count of registrations for an owner:

```clarity
(contract-call? .product-packaging get-owner-registration-count
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

**Returns**: `(ok u5)`

Get a specific registration by owner and index:

```clarity
(contract-call? .product-packaging get-owner-registration-at-index
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    u0)
```

**Returns**: `(ok (some u1))`

## Contract Functions

### Public Functions

#### `register-design`
Registers a new product packaging design.

**Parameters**:
- `design-hash` (string-ascii 64): Unique hash of the design
- `product-name` (string-utf8 100): Name of the product
- `description` (string-utf8 500): Description of the design

**Returns**: `(response uint uint)` - Registry ID on success

**Error Codes**:
- `u104`: Invalid input (empty design hash or product name)
- `u102`: Design hash already registered

#### `update-description`
Updates the description of an existing registration.

**Parameters**:
- `registry-id` (uint): ID of the registration
- `new-description` (string-utf8 500): Updated description

**Returns**: `(response bool uint)`

**Error Codes**:
- `u101`: Registration not found
- `u103`: Unauthorized (caller is not owner)

#### `transfer-ownership`
Transfers ownership of a registration to a new principal.

**Parameters**:
- `registry-id` (uint): ID of the registration
- `new-owner` (principal): Address of the new owner

**Returns**: `(response bool uint)`

**Error Codes**:
- `u101`: Registration not found
- `u103`: Unauthorized (caller is not owner)

#### `revoke-registration`
Revokes a registration by changing its status.

**Parameters**:
- `registry-id` (uint): ID of the registration

**Returns**: `(response bool uint)`

**Error Codes**:
- `u101`: Registration not found
- `u103`: Unauthorized (caller is not owner)

### Read-Only Functions

#### `get-registration`
Retrieves full registration details by ID.

**Parameters**: `registry-id` (uint)

**Returns**: `(response (optional {...}) uint)`

#### `get-registration-by-hash`
Retrieves registration details by design hash.

**Parameters**: `design-hash` (string-ascii 64)

**Returns**: `(response (optional {...}) uint)`

#### `get-owner-registration-at-index`
Gets a specific registration ID for an owner at a given index.

**Parameters**:
- `owner` (principal): Owner address
- `index` (uint): Index in owner's registration list

**Returns**: `(response (optional uint) uint)`

#### `get-owner-registration-count`
Returns the total number of registrations for an owner.

**Parameters**: `owner` (principal)

**Returns**: `(response uint uint)`

#### `get-total-registrations`
Returns the total number of registrations in the system.

**Returns**: `(response uint uint)`

#### `is-design-registered`
Checks if a design hash is already registered.

**Parameters**: `design-hash` (string-ascii 64)

**Returns**: `(response bool uint)`

#### `verify-ownership`
Verifies if a principal owns a specific registration.

**Parameters**:
- `registry-id` (uint): Registration ID
- `claimed-owner` (principal): Address to verify

**Returns**: `(response bool uint)`

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

3. Verify deployment:
```bash
clarinet deployments check --testnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`

2. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Review the deployment plan carefully

4. Deploy to mainnet:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

5. Verify the contract on the Stacks Explorer

### Manual Deployment via Stacks Wallet

1. Build the contract:
```bash
clarinet check
```

2. Copy the contract code from `contracts/product-packaging.clar`

3. Use the Stacks Wallet or CLI to deploy:
```bash
stx deploy_contract product-packaging contracts/product-packaging.clar --testnet
```

## Security Notes

### Best Practices

1. **Design Hash Generation**: Always use cryptographic hash functions (SHA-256 recommended) to generate design hashes. Include relevant design elements and metadata in the hash computation.

2. **Unique Hashes**: Ensure design hashes are unique and deterministically generated from design files. Consider including version information in the hash computation.

3. **Owner Verification**: Always verify ownership before transferring or revoking registrations. The contract enforces owner-only operations.

4. **Immutable Records**: Registration timestamps and design hashes cannot be modified after creation, ensuring permanent proof of registration.

5. **Status Checks**: Check registration status before relying on a registration for legal purposes. Revoked registrations remain in the system but with inactive status.

### Limitations

- **No Design Storage**: The contract only stores design hashes, not the actual design files. Store designs off-chain securely.

- **No Dispute Resolution**: The contract does not include built-in dispute resolution mechanisms. Consider implementing additional legal frameworks.

- **Owner Index Growth**: The owner index grows indefinitely. Very active users may experience increased gas costs for transfers.

- **No License Management**: The contract does not handle licensing or usage rights. Implement additional contracts for complex IP licensing scenarios.

### Error Codes Reference

- `u100`: Owner-only operation (reserved for future use)
- `u101`: Registration not found
- `u102`: Design hash already registered
- `u103`: Unauthorized operation
- `u104`: Invalid input parameters
- `u105`: Transfer failed (reserved for future use)

## License

This project is provided as-is for intellectual property protection purposes. Review and comply with applicable laws and regulations regarding intellectual property rights in your jurisdiction.

## Contributing

Contributions are welcome. Please ensure all contributions:
- Include appropriate tests
- Follow Clarity best practices
- Maintain backward compatibility
- Include documentation updates

## Support

For issues, questions, or contributions, please open an issue in the repository.
