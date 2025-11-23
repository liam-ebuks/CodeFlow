# CodeFlow

A Clarity smart contract for the Stacks blockchain that mints safety and competence tokens for contract upgrade managers, providing on-chain transparency for protocol evolution.

## Overview

CodeFlow implements a SIP-009 compliant NFT system that tracks and verifies the credentials of contract upgrade managers. Each credential represents a manager's competence level, safety score, and upgrade history, creating an immutable record of their qualifications and performance on the blockchain.

## Features

- **SIP-009 NFT Compliance**: Full implementation of the Stacks NFT standard
- **Credential Management**: Mint and manage upgrade manager credentials with competence levels and safety scores
- **Competence Levels**: Four-tier competency system (Trainee, Intermediate, Advanced, Expert)
- **Safety Tracking**: 0-100 safety score system for evaluating manager reliability
- **Upgrade History**: Immutable record of all upgrades performed by each manager
- **Active Status Management**: Ability to activate and deactivate manager credentials
- **Transfer Capability**: Transfer credentials between principals with full credential migration
- **Query Functions**: Comprehensive read-only functions for credential verification and auditing

## Technical Specifications

### Blockchain Platform
- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Version**: 1.0.0
- **Clarity Version**: 3
- **Standard**: SIP-009 NFT

### Competence Levels
- **Level 1 (Trainee)**: Entry-level upgrade manager
- **Level 2 (Intermediate)**: Intermediate upgrade manager
- **Level 3 (Advanced)**: Advanced upgrade manager
- **Level 4 (Expert)**: Expert upgrade manager

### Safety Score
- Range: 0-100
- Higher scores indicate better safety records

### Data Structure

#### Manager Credentials
```clarity
{
  token-id: uint,
  competence-level: uint,
  safety-score: uint,
  upgrades-performed: uint,
  last-review: uint,
  is-active: bool
}
```

#### Token Metadata
```clarity
{
  manager: principal,
  issue-date: uint,
  credential-type: (string-ascii 50)
}
```

#### Upgrade History
```clarity
{
  manager: principal,
  block-height: uint,
  success: bool
}
```

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) (latest version)
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Git](https://git-scm.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd CodeFlow
```

2. Navigate to the contract directory:
```bash
cd CodeFlow_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Minting a Credential

Only the contract owner can mint new credentials for upgrade managers.

```clarity
;; Mint a credential for a manager with intermediate competence and 85 safety score
(contract-call? .CodeFlow mint-credential 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u2 u85)
```

### Updating Competence Level

```clarity
;; Promote a manager to advanced level
(contract-call? .CodeFlow update-competence 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u3)
```

### Updating Safety Score

```clarity
;; Update manager's safety score to 92
(contract-call? .CodeFlow update-safety-score 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u92)
```

### Recording an Upgrade

```clarity
;; Record a successful upgrade performed by a manager
(contract-call? .CodeFlow record-upgrade 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM true)
```

### Querying Manager Credentials

```clarity
;; Get full credentials for a manager
(contract-call? .CodeFlow get-manager-credentials 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Check if manager is active
(contract-call? .CodeFlow is-manager-active 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get manager's competence level
(contract-call? .CodeFlow get-competence-level 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get manager's safety score
(contract-call? .CodeFlow get-safety-score 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Verifying Minimum Requirements

```clarity
;; Check if manager meets minimum requirements (level 2, safety score 80)
(contract-call? .CodeFlow meets-minimum-requirements 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u2 u80)
```

### Managing Active Status

```clarity
;; Deactivate a manager's credential
(contract-call? .CodeFlow deactivate-manager 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Reactivate a manager's credential
(contract-call? .CodeFlow reactivate-manager 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Transferring Credentials

```clarity
;; Transfer credential token from sender to recipient
(contract-call? .CodeFlow transfer u1 tx-sender 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

## Contract Functions Documentation

### Public Functions

#### mint-credential
```clarity
(mint-credential (manager principal) (competence-level uint) (safety-score uint))
```
Mints a new credential NFT for an upgrade manager.

**Parameters:**
- `manager`: Principal address of the upgrade manager
- `competence-level`: Competence level (1-4)
- `safety-score`: Safety score (0-100)

**Returns:** `(response uint uint)` - Token ID on success

**Access:** Contract owner only

**Validations:**
- Only contract owner can call
- Competence level must be between 1 and 4
- Safety score must be between 0 and 100
- Manager cannot already have a credential

#### update-competence
```clarity
(update-competence (manager principal) (new-level uint))
```
Updates a manager's competence level.

**Parameters:**
- `manager`: Principal address of the manager
- `new-level`: New competence level (1-4)

**Returns:** `(response bool uint)`

**Access:** Contract owner only

#### update-safety-score
```clarity
(update-safety-score (manager principal) (new-score uint))
```
Updates a manager's safety score.

**Parameters:**
- `manager`: Principal address of the manager
- `new-score`: New safety score (0-100)

**Returns:** `(response bool uint)`

**Access:** Contract owner only

#### record-upgrade
```clarity
(record-upgrade (manager principal) (success bool))
```
Records an upgrade performed by a manager.

**Parameters:**
- `manager`: Principal address of the manager
- `success`: Whether the upgrade was successful

**Returns:** `(response uint uint)` - Upgrade ID on success

**Access:** Contract owner only

**Requirements:**
- Manager must be active

#### deactivate-manager
```clarity
(deactivate-manager (manager principal))
```
Deactivates a manager's credential.

**Parameters:**
- `manager`: Principal address of the manager

**Returns:** `(response bool uint)`

**Access:** Contract owner only

#### reactivate-manager
```clarity
(reactivate-manager (manager principal))
```
Reactivates a previously deactivated manager's credential.

**Parameters:**
- `manager`: Principal address of the manager

**Returns:** `(response bool uint)`

**Access:** Contract owner only

#### transfer
```clarity
(transfer (token-id uint) (sender principal) (recipient principal))
```
Transfers a credential NFT from sender to recipient.

**Parameters:**
- `token-id`: ID of the token to transfer
- `sender`: Current owner (must be tx-sender)
- `recipient`: New owner

**Returns:** `(response bool uint)`

**Access:** Token owner only

**Note:** Transfers the entire credential record to the new principal

### Read-Only Functions

#### get-last-token-id
```clarity
(get-last-token-id)
```
Returns the ID of the last minted token.

**Returns:** `(response uint uint)`

#### get-total-managers
```clarity
(get-total-managers)
```
Returns the total number of credentialed managers.

**Returns:** `(response uint uint)`

#### get-owner
```clarity
(get-owner (token-id uint))
```
Returns the owner of a specific token.

**Parameters:**
- `token-id`: ID of the token

**Returns:** `(response (optional principal) uint)`

#### get-token-uri
```clarity
(get-token-uri (token-id uint))
```
Returns the token URI (SIP-009 requirement).

**Parameters:**
- `token-id`: ID of the token

**Returns:** `(response (optional (string-ascii 256)) uint)`

#### get-manager-credentials
```clarity
(get-manager-credentials (manager principal))
```
Returns full credential data for a manager.

**Parameters:**
- `manager`: Principal address of the manager

**Returns:** `(response (optional {...}) uint)`

#### get-token-metadata
```clarity
(get-token-metadata (token-id uint))
```
Returns metadata for a specific token.

**Parameters:**
- `token-id`: ID of the token

**Returns:** `(response (optional {...}) uint)`

#### get-upgrade-details
```clarity
(get-upgrade-details (upgrade-id uint))
```
Returns details of a specific upgrade.

**Parameters:**
- `upgrade-id`: ID of the upgrade

**Returns:** `(response (optional {...}) uint)`

#### is-manager-active
```clarity
(is-manager-active (manager principal))
```
Checks if a manager's credential is active.

**Parameters:**
- `manager`: Principal address of the manager

**Returns:** `(response bool uint)`

#### get-competence-level
```clarity
(get-competence-level (manager principal))
```
Returns a manager's competence level.

**Parameters:**
- `manager`: Principal address of the manager

**Returns:** `(response (optional uint) uint)`

#### get-safety-score
```clarity
(get-safety-score (manager principal))
```
Returns a manager's safety score.

**Parameters:**
- `manager`: Principal address of the manager

**Returns:** `(response (optional uint) uint)`

#### get-upgrade-count
```clarity
(get-upgrade-count (manager principal))
```
Returns the number of upgrades performed by a manager.

**Parameters:**
- `manager`: Principal address of the manager

**Returns:** `(response (optional uint) uint)`

#### meets-minimum-requirements
```clarity
(meets-minimum-requirements (manager principal) (min-level uint) (min-score uint))
```
Verifies if a manager meets specified minimum requirements.

**Parameters:**
- `manager`: Principal address of the manager
- `min-level`: Minimum required competence level
- `min-score`: Minimum required safety score

**Returns:** `(response bool uint)`

## Deployment Guide

### Local Development (Devnet)

1. Start the Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .CodeFlow mint-credential tx-sender u1 u75)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

3. Verify deployment on [Stacks Explorer (Testnet)](https://explorer.stacks.co/?chain=testnet)

### Mainnet Deployment

1. Update `settings/Mainnet.toml` with production configuration

2. Review and test thoroughly on testnet first

3. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

4. Review the generated plan carefully

5. Deploy to mainnet:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

6. Verify on [Stacks Explorer](https://explorer.stacks.co/)

### Post-Deployment

1. Verify contract deployment on block explorer
2. Test all public functions with small amounts first
3. Document the contract address for integration
4. Set up monitoring for contract interactions

## Security Notes

### Access Control
- **Owner-Only Functions**: Most state-changing functions are restricted to the contract owner
- **Transfer Restrictions**: Only the token owner can initiate transfers
- **Validation**: All inputs are validated before processing

### Best Practices
1. **Contract Owner Security**: The contract owner has significant privileges. Use a secure multi-sig wallet or hardware wallet for the owner address
2. **Credential Validation**: Always verify manager credentials and active status before allowing protocol upgrades
3. **Immutable History**: Upgrade history is immutable and provides an audit trail
4. **Score Validation**: Safety scores are capped at 100 to prevent overflow
5. **Level Validation**: Competence levels are restricted to valid ranges (1-4)

### Known Limitations
- Credentials are transferable, which could allow credential trading if not monitored
- Contract owner has complete control; consider implementing multi-sig or DAO governance
- No built-in credential expiration mechanism
- Token URI is static; consider implementing dynamic metadata

### Auditing
- All credential changes are recorded with block height timestamps
- Upgrade history provides complete tracking of manager activities
- Use read-only functions to audit manager qualifications before critical operations

### Recommended Integrations
1. Implement off-chain verification systems that check credentials before upgrades
2. Create monitoring systems that track credential changes
3. Establish governance processes for credential issuance and updates
4. Consider implementing time-based credential reviews

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action restricted to contract owner |
| u101 | err-not-token-owner | Caller is not the token owner |
| u102 | err-token-exists | Manager already has a credential |
| u103 | err-token-not-found | Token ID does not exist |
| u104 | err-invalid-level | Invalid competence level or safety score |
| u105 | err-manager-not-found | Manager credentials not found |

## Contributing

Contributions are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with a clear description

## License

This project is provided as-is for educational and development purposes.

## Support

For questions, issues, or feature requests, please open an issue in the project repository.

## Acknowledgments

Built with Clarity for the Stacks blockchain, leveraging the SIP-009 NFT standard for credential tokenization.
