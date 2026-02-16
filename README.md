# DigiRx

Digital therapeutics and software-as-medicine protocol on the Stacks blockchain.

## Overview

DigiRx is a smart contract platform designed to manage digital therapeutic treatments, enabling healthcare providers to register treatment programs, enroll patients, track adherence, and record treatment outcomes in a transparent and decentralized manner. The protocol provides a complete solution for software-as-medicine applications on the blockchain.

## Features

- **Treatment Program Management**: Healthcare providers can register and manage digital therapeutic programs with customizable durations and descriptions
- **Patient Enrollment**: Secure enrollment system linking patients to specific treatment programs
- **Adherence Tracking**: Daily adherence logging system allowing both patients and providers to record treatment compliance
- **Outcome Recording**: Comprehensive outcome tracking with scoring and provider notes
- **Provider Authorization**: Role-based access control system for healthcare providers
- **Treatment Status Management**: Enable or disable treatment programs as needed
- **Transparent Record Keeping**: All treatment data stored immutably on the blockchain

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Epoch**: Latest
- **Contract Name**: DigiRx

### Data Structures

The contract implements five primary data maps:

1. **Treatments**: Treatment program definitions including name, description, provider, duration, and active status
2. **Enrollments**: Patient enrollment records with treatment assignment, completion status, and adherence scores
3. **Patient Enrollments**: Mapping between patients and their enrollments for quick lookup
4. **Adherence Logs**: Daily adherence records with completion status, timestamps, and notes
5. **Treatment Outcomes**: Final outcome records with scores and provider notes

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime for development and testing
- Node.js (v14 or higher)
- Stacks Wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd DigiRx
```

2. Navigate to the contract directory:
```bash
cd DigiRx_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
clarinet test
```

5. Check the contract:
```bash
clarinet check
```

## Usage Examples

### Initialize the Contract

The contract owner must initialize the contract first:

```clarity
(contract-call? .DigiRx initialize)
```

### Authorize a Healthcare Provider

Only the contract owner can authorize providers:

```clarity
(contract-call? .DigiRx authorize-provider 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Register a Treatment Program

Authorized providers can register new treatment programs:

```clarity
(contract-call? .DigiRx register-treatment
    "Cognitive Behavioral Therapy App"
    "Digital CBT program for anxiety management with daily exercises and mood tracking"
    u90)  ;; 90 days duration
```

### Enroll a Patient

Authorized providers enroll patients in treatment programs:

```clarity
(contract-call? .DigiRx enroll-patient
    u1  ;; treatment-id
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)  ;; patient address
```

### Log Daily Adherence

Patients or providers can log daily adherence:

```clarity
(contract-call? .DigiRx log-adherence
    u1  ;; enrollment-id
    u5  ;; day number
    true  ;; completed
    "Completed all exercises")
```

### Update Adherence Score

Providers can calculate and update adherence scores:

```clarity
(contract-call? .DigiRx update-adherence-score
    u1  ;; enrollment-id
    u85)  ;; adherence score (0-100)
```

### Complete Enrollment

Mark a treatment enrollment as completed:

```clarity
(contract-call? .DigiRx complete-enrollment u1)
```

### Record Treatment Outcome

Record final outcome after treatment completion:

```clarity
(contract-call? .DigiRx record-outcome
    u1  ;; enrollment-id
    u78  ;; outcome score
    "Patient showed significant improvement in anxiety symptoms")
```

### Query Treatment Information

Read-only function to get treatment details:

```clarity
(contract-call? .DigiRx get-treatment u1)
```

### Query Patient Enrollment

Get enrollment information:

```clarity
(contract-call? .DigiRx get-enrollment u1)
```

### Check Provider Authorization

Verify if an address is an authorized provider:

```clarity
(contract-call? .DigiRx is-authorized-provider 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Contract Functions Documentation

### Public Functions

#### initialize
Initializes the contract and sets the owner as an authorized provider.
- **Access**: Contract owner only
- **Returns**: `(response bool uint)`

#### register-treatment
Registers a new digital therapeutic treatment program.
- **Parameters**:
  - `name` (string-ascii 100): Treatment program name
  - `description` (string-ascii 500): Detailed description
  - `duration-days` (uint): Treatment duration in days
- **Access**: Authorized providers only
- **Returns**: `(response uint uint)` - Treatment ID on success

#### update-treatment-status
Updates the active status of a treatment program.
- **Parameters**:
  - `treatment-id` (uint): ID of the treatment to update
  - `active` (bool): New active status
- **Access**: Treatment provider only
- **Returns**: `(response bool uint)`

#### enroll-patient
Enrolls a patient in a specific treatment program.
- **Parameters**:
  - `treatment-id` (uint): ID of the treatment program
  - `patient` (principal): Patient's blockchain address
- **Access**: Authorized providers only
- **Returns**: `(response uint uint)` - Enrollment ID on success
- **Constraints**: Treatment must be active, patient cannot be already enrolled

#### log-adherence
Logs daily adherence for a patient enrollment.
- **Parameters**:
  - `enrollment-id` (uint): Enrollment identifier
  - `day` (uint): Day number in treatment
  - `completed` (bool): Whether day's requirements were completed
  - `notes` (string-ascii 200): Additional notes
- **Access**: Patient or authorized provider
- **Returns**: `(response bool uint)`

#### update-adherence-score
Updates the overall adherence score for an enrollment.
- **Parameters**:
  - `enrollment-id` (uint): Enrollment identifier
  - `score` (uint): Adherence score (typically 0-100)
- **Access**: Authorized providers only
- **Returns**: `(response bool uint)`

#### complete-enrollment
Marks an enrollment as completed.
- **Parameters**:
  - `enrollment-id` (uint): Enrollment identifier
- **Access**: Authorized providers only
- **Returns**: `(response bool uint)`

#### record-outcome
Records the final treatment outcome for a completed enrollment.
- **Parameters**:
  - `enrollment-id` (uint): Enrollment identifier
  - `outcome-score` (uint): Treatment outcome score
  - `provider-notes` (string-ascii 500): Provider's outcome notes
- **Access**: Authorized providers only
- **Returns**: `(response bool uint)`
- **Constraints**: Enrollment must be completed first

#### authorize-provider
Authorizes a new healthcare provider.
- **Parameters**:
  - `provider` (principal): Provider's blockchain address
- **Access**: Contract owner only
- **Returns**: `(response bool uint)`

#### revoke-provider
Revokes provider authorization.
- **Parameters**:
  - `provider` (principal): Provider's blockchain address
- **Access**: Contract owner only
- **Returns**: `(response bool uint)`

### Read-Only Functions

#### get-treatment
Retrieves treatment program details.
- **Parameters**: `treatment-id` (uint)
- **Returns**: `(response (optional treatment-data) uint)`

#### get-enrollment
Retrieves enrollment details.
- **Parameters**: `enrollment-id` (uint)
- **Returns**: `(response (optional enrollment-data) uint)`

#### get-patient-enrollment
Gets the enrollment ID for a specific patient and treatment.
- **Parameters**:
  - `patient` (principal)
  - `treatment-id` (uint)
- **Returns**: `(response (optional uint) uint)`

#### get-adherence-log
Retrieves adherence log for a specific day.
- **Parameters**:
  - `enrollment-id` (uint)
  - `day` (uint)
- **Returns**: `(response (optional adherence-data) uint)`

#### get-treatment-outcome
Retrieves treatment outcome record.
- **Parameters**: `enrollment-id` (uint)
- **Returns**: `(response (optional outcome-data) uint)`

#### is-authorized-provider
Checks if an address is an authorized provider.
- **Parameters**: `provider` (principal)
- **Returns**: `bool`

#### get-next-treatment-id
Gets the next available treatment ID.
- **Returns**: `(response uint uint)`

#### get-next-enrollment-id
Gets the next available enrollment ID.
- **Returns**: `(response uint uint)`

### Error Codes

- `u100`: Owner-only operation
- `u101`: Resource not found
- `u102`: Unauthorized access
- `u103`: Resource already exists
- `u104`: Invalid status for operation
- `u105`: Patient not enrolled
- `u106`: Treatment inactive

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `DigiRx_contract/settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Initialize the contract after deployment:
```bash
clarinet console --testnet
>> (contract-call? .DigiRx initialize)
```

### Mainnet Deployment

1. Review and configure mainnet settings in `DigiRx_contract/settings/Mainnet.toml`

2. Ensure thorough testing on testnet before mainnet deployment

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Initialize the contract:
```bash
clarinet console --mainnet
>> (contract-call? .DigiRx initialize)
```

5. Authorize initial healthcare providers:
```bash
>> (contract-call? .DigiRx authorize-provider '<provider-address>)
```

## Security Notes

### Access Control

- **Contract Owner**: Has exclusive rights to initialize the contract and manage provider authorizations
- **Authorized Providers**: Can register treatments, enroll patients, log adherence, update scores, and record outcomes
- **Patients**: Can log their own adherence but cannot modify other enrollment data

### Important Security Considerations

1. **Provider Authorization**: Only the contract owner can authorize providers. This creates a centralized point of control that should be managed carefully
2. **Immutable Records**: All treatment data is stored on-chain and cannot be deleted, only updated where explicitly allowed
3. **Privacy**: Patient addresses are publicly visible on-chain. Consider implementing off-chain privacy solutions for sensitive medical data
4. **Data Integrity**: Adherence scores and outcomes can only be modified by authorized providers, ensuring data integrity
5. **Treatment Status**: Providers can only modify treatments they created, preventing unauthorized changes
6. **Enrollment Uniqueness**: Patients cannot enroll in the same treatment program multiple times concurrently

### Best Practices

- Store detailed medical information off-chain with only hashes or references on-chain
- Implement additional consent mechanisms off-chain before enrollment
- Use multi-signature wallets for contract owner operations in production
- Regularly audit provider authorizations
- Consider implementing time-locks for critical operations
- Maintain backup private keys in secure, offline storage
- Implement monitoring for unauthorized access attempts

### Audit Recommendations

Before production deployment:
- Conduct a professional security audit
- Perform comprehensive integration testing
- Review compliance with healthcare data regulations (HIPAA, GDPR, etc.)
- Implement off-chain privacy layer for sensitive patient information
- Test all edge cases and error conditions
- Verify gas costs for all operations

## License

Specify your license here.

## Contributing

Contributions are welcome. Please submit pull requests or open issues for bugs and feature requests.

## Support

For questions and support, please open an issue in the repository.
