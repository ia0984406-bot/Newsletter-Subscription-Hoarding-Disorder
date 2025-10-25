# Newsletter Subscription Hoarding Disorder

A blockchain-based system for tracking and analyzing the overwhelming reality of newsletter subscription habits. This project provides smart contracts to manage and quantify the perpetual state of information overload caused by subscribing to countless newsletters you'll never read.

## Overview

Newsletter Subscription Hoarding Disorder is a decentralized application built on the Stacks blockchain using Clarity smart contracts. It helps users confront their newsletter accumulation habits through transparent, immutable tracking of subscription behaviors and reading patterns.

## Problem Statement

In the modern digital age, we're all guilty of:
- Subscribing to newsletters with good intentions
- Letting unread counts accumulate into the hundreds
- Never actually reading most subscriptions
- Continuing to subscribe to new ones despite the backlog

This project brings accountability and visibility to these habits through blockchain technology.

## Smart Contracts

### 1. inbox-zero-fantasy-simulator

This contract simulates and calculates the harsh reality of your inbox backlog. It provides:

- **Backlog Tracking**: Records the number of unread newsletters per user
- **Reading Rate Analysis**: Tracks historical reading speed (newsletters per day)
- **Time-to-Zero Calculation**: Computes how many years it would take to reach inbox zero
- **Reality Check Metrics**: Provides sobering statistics about your reading habits
- **Newsletter Addition**: Tracks new newsletters entering your backlog
- **Reading Events**: Records when newsletters are actually read

### 2. subscribe-vs-unsubscribe-ratio-shame-metric

This contract tracks the ratio between subscription and unsubscription actions, revealing the truth about newsletter accumulation habits:

- **Subscription Tracking**: Records every newsletter subscription event
- **Unsubscription Tracking**: Records when users actually unsubscribe
- **Ratio Calculation**: Computes the subscribe-to-unsubscribe ratio
- **Shame Score**: Calculates a "shame metric" based on the disparity
- **Historical Data**: Maintains a complete history of all subscription actions
- **Behavioral Insights**: Provides analytics on subscription patterns over time

## Features

- **Transparent Tracking**: All data stored on the blockchain for immutable record-keeping
- **Privacy-Focused**: No actual newsletter content is stored, only metadata
- **Self-Sovereignty**: Users control their own data and metrics
- **Gamification Elements**: Shame metrics and time calculations add accountability
- **Read-Only Analytics**: Public read functions for viewing aggregated statistics

## Technology Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet
- **Testing Framework**: Clarinet Test Suite

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for additional tooling)
- Basic understanding of Clarity and Stacks blockchain

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd Newsletter-Subscription-Hoarding-Disorder
```

2. Verify contract syntax:
```bash
clarinet check
```

3. Run tests:
```bash
clarinet test
```

### Contract Deployment

Deploy contracts to Stacks testnet or mainnet using Clarinet:

```bash
clarinet deploy --testnet
```

## Usage

### Inbox Zero Fantasy Simulator

Track your newsletter backlog and calculate the time needed to reach inbox zero:

```clarity
;; Add unread newsletters to your backlog
(contract-call? .inbox-zero-fantasy-simulator add-newsletters u50)

;; Record reading some newsletters
(contract-call? .inbox-zero-fantasy-simulator record-reading u5)

;; Check your time-to-zero estimate
(contract-call? .inbox-zero-fantasy-simulator get-time-to-zero tx-sender)
```

### Subscribe vs Unsubscribe Ratio Tracker

Monitor your subscription habits:

```clarity
;; Record a new subscription
(contract-call? .subscribe-vs-unsubscribe-ratio-shame-metric record-subscription)

;; Record an unsubscription (rare!)
(contract-call? .subscribe-vs-unsubscribe-ratio-shame-metric record-unsubscription)

;; Check your shame metric
(contract-call? .subscribe-vs-unsubscribe-ratio-shame-metric get-shame-ratio tx-sender)
```

## Architecture

The system consists of two independent smart contracts:

1. **inbox-zero-fantasy-simulator.clar**: Focuses on backlog accumulation and reading velocity
2. **subscribe-vs-unsubscribe-ratio-shame-metric.clar**: Focuses on subscription behavior patterns

Both contracts maintain separate state and do not make cross-contract calls, ensuring modularity and simplicity.

## Data Structures

### Maps and Variables

- User backlog data (unread count, reading rate)
- Subscription/unsubscription counters per user
- Historical timestamp tracking
- Calculated metrics (ratios, time estimates)

## Security Considerations

- Only the contract caller can modify their own data
- No admin privileges or centralized control
- All calculations are deterministic and verifiable
- No external dependencies or oracle calls

## Testing

Comprehensive test coverage includes:

- Basic functionality tests
- Edge case handling
- Mathematical accuracy of calculations
- State consistency verification

Run tests with:
```bash
clarinet test
```

## Contributing

This project is maintained as a demonstration of Clarity smart contract development. Contributions, suggestions, and improvements are welcome.

## License

MIT License - Feel free to use, modify, and distribute this code.

## Acknowledgments

Built with Clarinet and the Stacks blockchain ecosystem. Special thanks to the Clarity language designers for making smart contract development accessible and secure.

## Disclaimer

This project is intended for educational and entertainment purposes. While it may provide real insights into newsletter habits, it should be used with humor and self-awareness. The "shame metric" is a playful concept, not a serious judgment.

---

**Remember**: The first step to recovery is admitting you have a problem. The second step is tracking it on the blockchain.
