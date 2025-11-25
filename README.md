# artVault

A Clarity smart contract for the Stacks blockchain that provides an immutable, on-chain registry for design assets. artVault stores cryptographic hashes of creative works, establishing verifiable proofs of creation and facilitating intellectual property claims.

## Overview

artVault enables creators to register cryptographic hashes of their design assets on the Stacks blockchain, creating permanent, tamper-proof records of ownership and creation time. This on-chain registry serves as a foundation for intellectual property claims, dispute resolution, and provenance tracking.

## Features

- **Immutable Hash Registration**: Store SHA-256 hashes of design assets permanently on-chain
- **Duplicate Prevention**: Automatic detection and rejection of previously registered hashes
- **Ownership Verification**: Built-in functions to verify asset creators and ownership claims
- **Timestamping**: Automatic recording of creation time using block height
- **Metadata Support**: Optional metadata URIs and descriptions for additional asset information
- **Creator Portfolio Tracking**: Query all assets registered by a specific creator
- **Updatable Metadata**: Creators can update metadata URIs and descriptions while preserving immutable hash records
- **Gas Efficient**: Optimized data structures for minimal transaction costs

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity 3
- **Maximum Assets per Creator**: 200
- **Hash Format**: 32-byte buffer (SHA-256 compatible)
- **Metadata URI Length**: Up to 256 ASCII characters
- **Description Length**: Up to 500 UTF-8 characters

### Data Structures

The contract uses three primary data maps:

1. **asset-registry**: Maps asset IDs to complete asset details
2. **hash-to-asset-id**: Reverse lookup preventing duplicate hash registration
3. **creator-assets**: Tracks all assets registered by each creator

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- Node.js and npm (for testing and development)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd artVault
```

2. Navigate to the contract directory:
```bash
cd artVault_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Registering an Asset

Register a design asset with its cryptographic hash:

```clarity
;; Register with hash only
(contract-call? .artVault register-asset
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
  none
  none)

;; Register with metadata URI
(contract-call? .artVault register-asset
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
  (some "https://example.com/metadata/asset1.json")
  (some u"My original design created on 2024"))

;; Returns: (ok u1) - the asset ID
```

### Querying Asset Information

```clarity
;; Get asset details by ID
(contract-call? .artVault get-asset u1)

;; Check if a hash is already registered
(contract-call? .artVault is-hash-registered
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)

;; Find asset ID by hash
(contract-call? .artVault get-asset-id-by-hash
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)

;; Get all assets by a creator
(contract-call? .artVault get-assets-by-creator 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)

;; Verify creator ownership
(contract-call? .artVault verify-creator u1 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)

;; Get creation timestamp
(contract-call? .artVault get-asset-timestamp u1)

;; Get total registered assets
(contract-call? .artVault get-total-assets)
```

### Updating Asset Metadata

Only the original creator can update metadata:

```clarity
;; Update metadata URI
(contract-call? .artVault update-metadata-uri u1
  "https://example.com/updated-metadata.json")

;; Update description
(contract-call? .artVault update-description u1
  u"Updated description with additional context")
```

## Contract Functions Documentation

### Public Functions

#### register-asset
```clarity
(define-public (register-asset
  (asset-hash (buff 32))
  (metadata-uri (optional (string-ascii 256)))
  (description (optional (string-utf8 500))))
```
Registers a new design asset with its cryptographic hash.

**Parameters:**
- `asset-hash`: 32-byte cryptographic hash of the asset
- `metadata-uri`: Optional URI pointing to off-chain metadata
- `description`: Optional UTF-8 description of the asset

**Returns:** `(ok asset-id)` on success

**Error Codes:**
- `u101`: Asset hash already registered
- `u104`: Invalid hash (empty)

#### update-metadata-uri
```clarity
(define-public (update-metadata-uri
  (asset-id uint)
  (new-uri (string-ascii 256))))
```
Updates the metadata URI for an existing asset. Only callable by the asset creator.

**Parameters:**
- `asset-id`: ID of the asset to update
- `new-uri`: New metadata URI

**Returns:** `(ok true)` on success

**Error Codes:**
- `u102`: Asset not found
- `u103`: Unauthorized (caller is not the creator)

#### update-description
```clarity
(define-public (update-description
  (asset-id uint)
  (new-description (string-utf8 500))))
```
Updates the description for an existing asset. Only callable by the asset creator.

**Parameters:**
- `asset-id`: ID of the asset to update
- `new-description`: New description text

**Returns:** `(ok true)` on success

**Error Codes:**
- `u102`: Asset not found
- `u103`: Unauthorized (caller is not the creator)

### Read-Only Functions

#### get-asset
```clarity
(define-read-only (get-asset (asset-id uint)))
```
Retrieves complete details for an asset by ID.

**Returns:** Asset details or none if not found

#### get-asset-id-by-hash
```clarity
(define-read-only (get-asset-id-by-hash (asset-hash (buff 32))))
```
Finds the asset ID for a given hash.

**Returns:** Asset ID or none if hash not registered

#### is-hash-registered
```clarity
(define-read-only (is-hash-registered (asset-hash (buff 32))))
```
Checks whether a hash has been registered.

**Returns:** `(ok true)` or `(ok false)`

#### get-assets-by-creator
```clarity
(define-read-only (get-assets-by-creator (creator principal)))
```
Retrieves all asset IDs registered by a specific creator.

**Returns:** List of asset IDs or none

#### get-total-assets
```clarity
(define-read-only (get-total-assets))
```
Returns the total number of assets registered.

**Returns:** `(ok uint)` - total count

#### verify-creator
```clarity
(define-read-only (verify-creator
  (asset-id uint)
  (claimed-creator principal)))
```
Verifies if a principal is the creator of an asset.

**Returns:** `(ok true)` or `(ok false)`

#### get-asset-timestamp
```clarity
(define-read-only (get-asset-timestamp (asset-id uint)))
```
Retrieves the block height when an asset was registered.

**Returns:** `(ok (some timestamp))` or `(ok none)`

### Error Codes

- `u100`: Owner-only operation
- `u101`: Asset already registered (duplicate hash)
- `u102`: Asset not found
- `u103`: Unauthorized operation
- `u104`: Invalid hash provided

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `artVault_contract/settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

### Mainnet Deployment

1. Configure your mainnet settings in `artVault_contract/settings/Mainnet.toml`

2. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Review the generated plan carefully

4. Deploy to mainnet:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

### Using Stacks CLI

Alternatively, deploy using the Stacks CLI:

```bash
stx deploy_contract artVault artVault_contract/contracts/artVault.clar \
  --network mainnet \
  --fee 100000
```

## Security Notes

### Immutability Considerations

- **Hash permanence**: Once registered, asset hashes cannot be modified or deleted
- **Timestamp integrity**: Creation timestamps are based on block height and cannot be altered
- **Creator verification**: Only the original creator can update metadata and descriptions

### Best Practices

1. **Hash Generation**: Always use SHA-256 or equivalent cryptographic hash function for asset hashing
2. **Metadata Storage**: Store detailed metadata off-chain (IPFS, Arweave) and reference via URI
3. **Duplicate Checks**: Verify hash uniqueness before registration to avoid transaction failures
4. **Key Management**: Secure your private keys - creator authorization cannot be transferred
5. **Gas Estimation**: Test transactions on testnet first to estimate gas costs
6. **Metadata Backup**: Maintain backups of metadata URIs and descriptions

### Limitations

- **Creator limit**: Maximum 200 assets per creator address
- **No transfer mechanism**: Asset creator assignment is permanent and cannot be transferred
- **Metadata mutability**: While hashes are immutable, metadata URIs and descriptions can be updated by creators
- **No deletion**: Assets cannot be removed once registered

### Audit Recommendations

Before mainnet deployment, consider:
- Professional smart contract audit
- Comprehensive unit and integration testing
- Testnet validation with real-world scenarios
- Community review of contract logic

## Use Cases

- **Intellectual Property Protection**: Establish creation timestamps for patent and copyright claims
- **Design Provenance**: Create verifiable chains of custody for digital artwork
- **Dispute Resolution**: Provide blockchain-verified evidence of original creation
- **Portfolio Verification**: Allow creators to prove ownership of their body of work
- **Licensing Foundation**: Build licensing systems on top of verified asset ownership
- **Anti-Counterfeiting**: Verify authenticity of design assets against registered hashes

## Development

### Project Structure

```
artVault/
├── README.md
└── artVault_contract/
    ├── Clarinet.toml
    ├── contracts/
    │   └── artVault.clar
    ├── settings/
    │   ├── Devnet.toml
    │   ├── Testnet.toml
    │   └── Mainnet.toml
    └── package.json
```

### Testing

Create test files in `artVault_contract/tests/`:

```clarity
;; Example test
(define-public (test-register-asset)
  (let ((result (contract-call? .artVault register-asset
                  0xabcd...
                  none
                  none)))
    (asserts! (is-ok result) (err u1))
    (ok true)))
```

Run tests:
```bash
clarinet test
```

### Local Development

Start a local Clarinet console:
```bash
clarinet console
```

Interact with the contract in the REPL environment for rapid testing and development.

## Contributing

Contributions are welcome! Please ensure:
- Code follows Clarity best practices
- All tests pass
- Documentation is updated
- Security considerations are addressed

## License

[Specify your license here]

## Support

For issues, questions, or contributions, please [open an issue](link-to-issues) or contact the maintainers.

## Acknowledgments

Built with Clarity for the Stacks blockchain ecosystem.
