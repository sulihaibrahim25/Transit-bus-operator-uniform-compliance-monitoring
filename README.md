# Transit Bus Operator Uniform Compliance Monitoring

A blockchain-based platform for transit agencies to verify dress code compliance, document violations, coordinate corrections, and maintain professional appearance standards for bus operators.

## Overview

This smart contract system provides a decentralized solution for managing uniform compliance across transit operations, ensuring operators maintain professional appearance standards and represent the agency appropriately in public-facing roles.

## Features

### Compliance Monitoring
- **Uniform Verification**: Daily compliance checks for all bus operators
- **Violation Documentation**: Comprehensive tracking of dress code infractions
- **Correction Coordination**: Systematic approach to addressing non-compliance
- **Standards Maintenance**: Ongoing enforcement of appearance requirements

### Violation Management
- **Real-time Tracking**: Monitor compliance status across all operators
- **Violation History**: Complete record of infractions and resolutions
- **Progressive Discipline**: Structured approach to repeat violations
- **Performance Metrics**: Compliance rates and operator statistics

### Operator Management
- **Profile Tracking**: Individual compliance records for each operator
- **Status Monitoring**: Real-time compliance status visibility
- **Correction Tracking**: Document improvements and resolutions
- **Performance Analytics**: Operator-level compliance metrics

## Contract Architecture

### Uniform Compliance Monitor Contract

The `uniform-compliance-monitor` contract manages the complete lifecycle of uniform compliance:

#### Core Functions
- `register-operator`: Register bus operators in the compliance system
- `record-inspection`: Document daily uniform inspections
- `document-violation`: Record dress code violations
- `coordinate-correction`: Track violation resolution efforts
- `update-compliance-status`: Maintain current compliance status

#### Data Structures
- **Operators**: ID, name, badge number, hire date, compliance status
- **Inspections**: Inspection ID, operator, inspector, date, results, passed status
- **Violations**: Violation ID, inspection reference, type, severity, description
- **Corrections**: Correction ID, violation reference, action taken, resolution date

## Use Cases

### Transit Agency Management
- Maintain professional image across all routes and services
- Enforce uniform standards consistently
- Track compliance trends and issues
- Generate reports for management review

### Operations Supervisors
- Conduct efficient daily inspections
- Document violations systematically
- Coordinate with operators on corrections
- Monitor compliance improvement

### Human Resources
- Track disciplinary history related to appearance
- Support progressive discipline processes
- Maintain compliance documentation
- Analyze compliance patterns

## Technical Specifications

### Built With
- **Clarity Smart Contracts**: Ensuring transparency and immutability
- **Stacks Blockchain**: Leveraging Bitcoin's security
- **Clarinet**: Development and testing framework

### Security Features
- Role-based access control for inspectors
- Immutable violation records
- Audit trail for all compliance actions
- Privacy protection for operator information

## Getting Started

### Prerequisites
- Clarinet installed on your system
- Basic understanding of Clarity smart contracts
- Stacks wallet for deployment

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd Transit-bus-operator-uniform-compliance-monitoring
```

2. Install dependencies:
```bash
npm install
```

3. Run tests:
```bash
clarinet test
```

4. Check contracts:
```bash
clarinet check
```

### Deployment

Deploy to testnet:
```bash
clarinet deploy --testnet
```

Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## Usage Examples

### Register Operator
```clarity
(contract-call? .uniform-compliance-monitor register-operator 
  u1001 
  "John Smith" 
  "OPR-12345"
  u1609459200
)
```

### Record Inspection
```clarity
(contract-call? .uniform-compliance-monitor record-inspection 
  u1001 
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
  true
  "Full compliance with uniform standards"
)
```

### Document Violation
```clarity
(contract-call? .uniform-compliance-monitor document-violation 
  u1 
  "missing-badge" 
  "minor"
  "Operator badge not visible on uniform"
)
```

## Benefits

### For Transit Agencies
- Professional public image maintained
- Consistent standards enforcement
- Reduced customer complaints
- Enhanced brand reputation

### For Operations Management
- Streamlined inspection process
- Clear documentation trail
- Efficient violation tracking
- Data-driven compliance insights

### For Operators
- Clear expectations and standards
- Fair and consistent enforcement
- Documented compliance history
- Opportunity for improvement

## Compliance Standards

This system supports enforcement of:
- Transit agency uniform policies
- Professional appearance standards
- Safety identification requirements
- Brand representation guidelines

## Roadmap

- [ ] Phase 1: Core compliance monitoring functionality
- [ ] Phase 2: Mobile inspection application
- [ ] Phase 3: Analytics and reporting dashboards
- [ ] Phase 4: Integration with HR systems
- [ ] Phase 5: Automated compliance scoring

## Contributing

Contributions are welcome! Please read our contributing guidelines before submitting pull requests.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support, please open an issue in the GitHub repository or contact the development team.

## Acknowledgments

- Transit industry professionals for compliance standards input
- Stacks Foundation for blockchain infrastructure
- Clarinet team for excellent development tools

---

**Disclaimer**: This smart contract system is designed to assist with uniform compliance monitoring but does not replace proper management oversight and labor relations compliance. Transit agencies should ensure all policies comply with applicable labor laws and collective bargaining agreements.
