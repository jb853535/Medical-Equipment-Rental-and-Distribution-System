# Medical Equipment Rental and Distribution System

A comprehensive Clarity smart contract system for managing medical equipment rentals, delivery scheduling, and compliance tracking.

## System Overview

This system provides a complete solution for medical equipment rental and distribution with the following core capabilities:

### Core Features

- **Equipment Management**: Track availability, specifications, and maintenance schedules
- **Delivery Scheduling**: Coordinate equipment delivery and pickup logistics
- **Pricing & Insurance**: Transparent pricing with insurance coverage verification
- **Patient Training**: Schedule and track training sessions for equipment usage
- **Compliance Tracking**: Monitor sanitization, safety compliance, and regulatory requirements

### Smart Contracts

1. **equipment-registry.clar** - Core equipment catalog and availability management
2. **delivery-scheduler.clar** - Delivery coordination and logistics tracking
3. **pricing-insurance.clar** - Pricing calculations and insurance verification
4. **training-coordinator.clar** - Patient training and support scheduling
5. **compliance-tracker.clar** - Safety, sanitization, and regulatory compliance

## Architecture

The system uses a modular approach with five interconnected contracts:

\`\`\`
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│ Equipment       │    │ Delivery         │    │ Pricing &       │
│ Registry        │◄──►│ Scheduler        │◄──►│ Insurance       │
└─────────────────┘    └──────────────────┘    └─────────────────┘
▲                        ▲                        ▲
│                        │                        │
▼                        ▼                        ▼
┌─────────────────┐    ┌──────────────────┐
│ Training        │    │ Compliance       │
│ Coordinator     │◄──►│ Tracker          │
└─────────────────┘    └──────────────────┘
\`\`\`

## Data Models

### Equipment
- Equipment ID, type, model, specifications
- Availability status, location, condition
- Maintenance schedule and history
- Rental rates and insurance requirements

### Rental Orders
- Patient information and medical requirements
- Equipment selection and rental duration
- Delivery address and scheduling preferences
- Insurance coverage and payment details

### Delivery Tracking
- Scheduled delivery and pickup times
- Driver assignment and route optimization
- Equipment condition verification
- Patient signature and confirmation

### Training Sessions
- Equipment-specific training requirements
- Scheduled training appointments
- Completion certificates and assessments
- Technical support contact information

### Compliance Records
- Sanitization logs and procedures
- Safety inspection results
- Regulatory compliance status
- Incident reporting and resolution

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm for testing
- Basic understanding of Clarity smart contracts

### Installation
\`\`\`bash
# Clone the repository
git clone <repository-url>
cd medical-equipment-rental

# Install dependencies
npm install

# Run tests
npm test

# Deploy contracts (testnet)
clarinet deploy --testnet
\`\`\`

### Usage Examples

#### Register New Equipment
```clarity
(contract-call? .equipment-registry register-equipment
  "CPAP-001"
  "CPAP Machine"
  "ResMed AirSense 10"
  u50000  ;; Daily rate in micro-STX
  true    ;; Requires training
)
