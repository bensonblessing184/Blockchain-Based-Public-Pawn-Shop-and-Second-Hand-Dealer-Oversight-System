# Blockchain-Based Public Pawn Shop and Second-Hand Dealer Oversight System

## Overview

This system provides a comprehensive blockchain-based solution for regulating and monitoring pawn shops, second-hand dealers, and precious metals businesses. Built on the Stacks blockchain using Clarity smart contracts, it ensures transparency, compliance, and facilitates law enforcement investigations.

## System Components

### 1. Pawn Shop Licensing Contract (`pawn-shop-licensing.clar`)
- Issues and manages permits for pawnbrokers and second-hand dealers
- Tracks compliance status and renewal requirements
- Maintains business registration information
- Handles license suspension and revocation

### 2. Stolen Goods Reporting Contract (`stolen-goods-reporting.clar`)
- Requires pawn shops to report all purchases
- Maintains a searchable database of reported items
- Facilitates recovery of stolen property
- Tracks reporting compliance

### 3. Transaction Record Keeping Contract (`transaction-records.clar`)
- Maintains secure records of all pawn shop transactions
- Stores customer information and item details
- Ensures data integrity and immutability
- Provides audit trails for investigations

### 4. Precious Metals Dealer Tracking Contract (`precious-metals-tracking.clar`)
- Monitors businesses dealing in gold, silver, and jewelry
- Tracks precious metal transactions and pricing
- Maintains dealer certification records
- Ensures compliance with precious metals regulations

### 5. Police Investigation Coordination Contract (`police-coordination.clar`)
- Facilitates law enforcement access to records
- Manages investigation requests and approvals
- Provides secure data sharing mechanisms
- Maintains investigation audit logs

## Key Features

- **Decentralized Compliance**: All compliance data stored on blockchain
- **Immutable Records**: Transaction history cannot be altered
- **Real-time Reporting**: Instant reporting of purchases and sales
- **Investigation Support**: Streamlined access for law enforcement
- **Multi-stakeholder Access**: Different permission levels for various users

## Data Types

### Business Registration
- Business ID, name, address, contact information
- License type, issue date, expiration date
- Compliance status and violation history

### Transaction Records
- Transaction ID, timestamp, business ID
- Customer information (name, ID, address)
- Item details (description, serial numbers, photos)
- Transaction type (pawn, sale, redemption)

### Investigation Requests
- Request ID, requesting officer, case number
- Search criteria and date range
- Approval status and access logs

## Security Features

- Role-based access control
- Multi-signature requirements for sensitive operations
- Encrypted sensitive data storage
- Audit logging for all system interactions

## Compliance Benefits

- Automated compliance monitoring
- Real-time violation detection
- Streamlined regulatory reporting
- Enhanced stolen property recovery
- Improved law enforcement coordination

## Getting Started

1. Deploy contracts to Stacks blockchain
2. Register regulatory authorities
3. Onboard pawn shops and dealers
4. Configure law enforcement access
5. Begin transaction reporting

## Testing

Run the test suite with:
\`\`\`bash
npm test
\`\`\`

## License

This project is licensed under the MIT License.
