# Medical Records Manager Smart Contract

A secure blockchain-based smart contract for managing medical records with controlled access permissions and comprehensive audit trails.

## Overview

This Clarity smart contract enables patients to securely store encrypted medical records on the blockchain while maintaining full control over who can access their data. The contract implements a permission-based system where patients can grant temporary or permanent access to healthcare providers and revoke it at any time.

## Features

- **Secure Medical Record Storage**: Store encrypted medical data (up to 1000 bytes) with unique identifiers
- **Patient-Controlled Access**: Only record owners can grant or revoke access permissions
- **Time-Based Permissions**: Set expiration dates for healthcare provider access
- **Comprehensive Audit Trail**: All operations are logged with timestamps for compliance
- **Access Validation**: Automatic verification of permissions and expiration dates

## Data Structures

### Medical Records Database
- **record-identifier**: Unique identifier for each medical record
- **owner**: Principal address of the patient who owns the record
- **medical-data**: Encrypted medical data (buffer up to 1000 bytes)

### Physician Permissions Database
- **record-identifier**: Reference to the medical record
- **medical-provider**: Principal address of the authorized healthcare provider
- **permission-status**: Boolean indicating if access is granted
- **permission-deadline**: Optional expiration block height for access

### Audit Trail Database
- **audit-identifier**: Unique identifier for each audit log entry
- **record-identifier**: Reference to the affected medical record
- **user**: Principal address of the user who performed the action
- **action-type**: Description of the operation performed
- **timestamp**: Block height when the operation occurred

## Public Functions

### `store-medical-record`
Creates a new medical record entry.

**Parameters:**
- `record-identifier` (uint): Unique identifier for the record (must be > 0)
- `encrypted-medical-data` (buff 1000): Encrypted medical data (must not be empty)

**Returns:** `(ok true)` on success

**Errors:**
- `u15`: Invalid record identifier
- `u24`: Empty medical data
- `u2`: Failed to create record
- `u20`: Audit logging failed

### `authorize-physician-access`
Grants a healthcare provider access to a medical record.

**Parameters:**
- `record-identifier` (uint): Target medical record ID
- `physician` (principal): Healthcare provider's address
- `deadline` (optional uint): Optional expiration block height

**Returns:** `(ok true)` on success

**Errors:**
- `u16`: Invalid record identifier
- `u26`: Cannot grant access to self
- `u17`: Invalid expiration date
- `u5`: Not authorized (not record owner)
- `u6`: Record not found
- `u4`: Failed to grant access
- `u21`: Audit logging failed

### `revoke-physician-access`
Revokes a healthcare provider's access to a medical record.

**Parameters:**
- `record-identifier` (uint): Target medical record ID
- `physician` (principal): Healthcare provider's address to revoke

**Returns:** `(ok true)` on success

**Errors:**
- `u18`: Invalid record identifier
- `u27`: Cannot revoke access from self
- `u9`: Not authorized (not record owner)
- `u10`: Record not found
- `u8`: Failed to revoke access
- `u22`: Audit logging failed

### `fetch-medical-record`
Retrieves medical record data (only accessible by authorized providers).

**Parameters:**
- `record-identifier` (uint): Target medical record ID

**Returns:** `(ok medical-data)` containing the encrypted medical data

**Errors:**
- `u19`: Invalid record identifier
- `u14`: No permission granted
- `u13`: Access denied or expired
- `u12`: Record not found
- `u23`: Audit logging failed

## Security Features

- **Patient Ownership**: Only record owners can grant or revoke access
- **Self-Access Prevention**: Users cannot grant access to themselves
- **Time-Based Expiration**: Automatic access revocation after deadline
- **Immutable Audit Trail**: All operations are permanently logged
- **Input Validation**: Comprehensive validation of all parameters

## Usage Example

```clarity
;; Store a new medical record
(store-medical-record u1 0x48656c6c6f20576f726c64) ;; "Hello World" in hex

;; Grant temporary access to a physician (expires at block 1000)
(authorize-physician-access u1 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 (some u1000))

;; Physician retrieves the medical data
(fetch-medical-record u1)

;; Revoke physician access
(revoke-physician-access u1 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Compliance & Privacy

This contract is designed with healthcare privacy regulations in mind:
- Data is stored encrypted on-chain
- Patients maintain full control over access permissions
- Complete audit trails support regulatory compliance
- Access can be time-limited for enhanced security

