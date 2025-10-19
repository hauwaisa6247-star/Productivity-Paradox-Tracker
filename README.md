# Productivity Paradox Tracker

Chronicles the journey from 'I'll be so productive with this new system' to 'spending 3 hours customizing productivity app themes'.

## Overview

The Productivity Paradox Tracker is a blockchain-based system that humorously tracks the gap between productivity intentions and actual productive outcomes. Built on the Stacks blockchain using Clarity smart contracts, this project offers a transparent and immutable way to record and analyze productivity patterns.

## Features

### Smart Contracts

1. **Notion Template Hoarding Engine**
   - Tracks aesthetic productivity templates downloaded vs. actual tasks completed using said templates
   - Records template acquisition patterns
   - Measures template utilization rates
   - Provides analytics on template hoarding behavior

2. **Calendar Tetris Optimization Suite**
   - Measures time spent rearranging calendar blocks to look productive
   - Compares planning time versus execution time
   - Tracks calendar reorganization frequency
   - Analyzes productivity theater patterns

## Technical Architecture

### Blockchain Infrastructure
- Built on Stacks blockchain for transparency and immutability
- Utilizes Clarity smart contracts for secure data handling
- Implements decentralized tracking without central authority

### Core Components
- **Data Storage**: On-chain storage of productivity metrics
- **Analytics Engine**: Real-time calculation of paradox indicators
- **User Interface**: Simple interaction patterns for data input
- **Reporting**: Automated generation of productivity paradox reports

## Installation

### Prerequisites
- [Clarinet](https://docs.hiro.so/clarinet) - Stacks smart contract development tool
- [Stacks Wallet](https://www.hiro.so/wallet) - For interacting with deployed contracts
- Node.js (for testing environment)

### Setup
```bash
# Clone the repository
git clone https://github.com/hauwaisa6247-star/Productivity-Paradox-Tracker.git

# Navigate to project directory
cd Productivity-Paradox-Tracker

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

## Usage

### Deploying Contracts
```bash
# Deploy to devnet
clarinet deploy --network devnet

# Deploy to testnet
clarinet deploy --network testnet
```

### Interacting with Contracts

#### Notion Template Hoarding Engine
```clarity
;; Record template download
(contract-call? .notion-template-hoarding-engine record-template-download u1 "Aesthetic Weekly Planner")

;; Record task completion
(contract-call? .notion-template-hoarding-engine record-task-completion u1 u5)

;; Get productivity ratio
(contract-call? .notion-template-hoarding-engine get-productivity-ratio u1)
```

#### Calendar Tetris Optimization Suite
```clarity
;; Record calendar rearrangement
(contract-call? .calendar-tetris-optimization-suite record-calendar-activity u1 u120)

;; Record actual productive work
(contract-call? .calendar-tetris-optimization-suite record-productive-work u1 u30)

;; Get optimization ratio
(contract-call? .calendar-tetris-optimization-suite get-optimization-ratio u1)
```

## Development

### Project Structure
```
├── contracts/
│   ├── notion-template-hoarding-engine.clar
│   └── calendar-tetris-optimization-suite.clar
├── tests/
│   ├── notion-template-hoarding-engine_test.ts
│   └── calendar-tetris-optimization-suite_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
└── package.json
```

### Testing
```bash
# Run all tests
npm test

# Run specific test file
npx vitest run tests/notion-template-hoarding-engine_test.ts

# Watch mode for development
npx vitest --watch
```

### Code Quality
```bash
# Check contract syntax
clarinet check

# Format code
npm run format

# Lint code
npm run lint
```

## Smart Contract Details

### Data Types
- **User ID**: `uint` - Unique identifier for users
- **Template Count**: `uint` - Number of templates downloaded
- **Task Count**: `uint` - Number of tasks completed
- **Time Duration**: `uint` - Time spent in minutes
- **Productivity Ratio**: `uint` - Calculated efficiency percentage

### Key Functions
- `record-template-download`: Log new template acquisitions
- `record-task-completion`: Log completed tasks
- `record-calendar-activity`: Log time spent on calendar management
- `record-productive-work`: Log actual productive work time
- `get-productivity-ratio`: Calculate and return efficiency metrics

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Development Guidelines
- Follow Clarity best practices
- Write comprehensive tests for all functions
- Update documentation for new features
- Ensure all contracts pass `clarinet check`

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Stacks blockchain community
- Clarity language developers
- Productivity app theme designers everywhere
- Calendar enthusiasts who spend more time organizing than doing

## Support

If you encounter any issues or have questions:
- Create an issue on GitHub
- Check the [Clarinet documentation](https://docs.hiro.so/clarinet)
- Visit the [Stacks community forum](https://forum.stacks.org)

---

*"The best productivity system is the one you actually use... after spending 6 hours setting it up perfectly."*