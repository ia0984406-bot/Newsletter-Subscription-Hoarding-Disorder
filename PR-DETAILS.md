## Overview

This pull request introduces two smart contracts that bring blockchain accountability to newsletter subscription habits. These contracts provide transparent, immutable tracking of subscription behaviors and reading patterns.

## Changes

### New Smart Contracts

#### 1. `inbox-zero-fantasy-simulator.clar` (283 lines)

A smart contract that simulates the harsh reality of achieving inbox zero. Key features include:

- **Backlog Management**: Track unread newsletter counts per user
- **Reading Rate Analytics**: Monitor historical reading velocity (newsletters per day)
- **Time-to-Zero Calculations**: Compute realistic timelines for reaching inbox zero
- **Daily Statistics**: Track reading patterns and newsletter accumulation over time
- **Historical Snapshots**: Store backlog states for trend analysis
- **Shame Score Metrics**: Calculate accountability scores based on backlog-to-rate ratios

**Public Functions:**
- `initialize-account`: Set up user profile with starting backlog
- `add-newsletters`: Record new newsletters entering the backlog
- `record-reading`: Track newsletters that were actually read
- `set-reading-rate`: Update reading velocity based on behavior
- `snapshot-backlog`: Save current state to history

**Read-Only Functions:**
- `get-time-to-zero`: Calculate days needed to reach inbox zero
- `get-years-to-zero`: Calculate years needed to reach inbox zero
- `get-user-data`: Retrieve complete user backlog information
- `get-efficiency-rate`: Calculate read-vs-added percentage
- `get-global-stats`: View aggregated platform statistics
- `get-shame-score`: Calculate accountability metric

#### 2. `subscribe-vs-unsubscribe-ratio-shame-metric.clar` (370 lines)

A smart contract that tracks the disparity between subscription and unsubscription actions. Key features include:

- **Subscription Tracking**: Record every newsletter subscription event
- **Unsubscription Monitoring**: Track rare unsubscribe actions
- **Ratio Calculations**: Compute subscribe-to-unsubscribe ratios
- **Event History**: Maintain complete timeline of subscription actions
- **Monthly Analytics**: Track subscription patterns over time
- **Shame Level System**: Categorize behavior from "Responsible" to "Critical"

**Public Functions:**
- `initialize-user`: Create new user account
- `record-subscription`: Log a new newsletter subscription
- `record-unsubscription`: Log an unsubscription event
- `batch-subscribe`: Record multiple subscriptions at once

**Read-Only Functions:**
- `get-shame-ratio`: Calculate subscribe-to-unsubscribe ratio
- `get-user-data`: Retrieve complete subscription data
- `get-event`: Look up specific subscription events
- `get-monthly-stats`: View monthly subscription patterns
- `get-shame-score`: Calculate normalized shame metric (0-100)
- `get-shame-description`: Get textual description of shame level
- `get-net-subscriptions`: Calculate active subscription count
- `is-serial-subscriber`: Check if user exceeds shame threshold
- `get-unsubscribe-rate`: Calculate unsubscribe percentage

### Technical Details

**Data Structures:**
- Maps for user-specific data storage
- Historical tracking with timestamp-based keys
- Daily and monthly statistical aggregation
- Event logging with sequential IDs

**Constants & Configuration:**
- Error codes for all failure scenarios
- Configurable thresholds for shame levels
- Maximum limits to prevent overflow
- Block-based time calculations

**Security Features:**
- Caller-only data modification
- Input validation on all public functions
- Overflow protection
- No admin privileges or centralized control

## Testing

Both contracts pass `clarinet check` with only minor warnings about untrusted input (expected for user-provided newsletter names).

```
✔ 2 contracts checked
! 2 warnings detected (non-critical)
```

## Impact

### User Benefits
- Self-awareness of newsletter habits
- Quantifiable metrics for improvement
- Historical tracking for accountability
- Gamification elements for engagement

### Technical Benefits
- No cross-contract dependencies
- Modular and maintainable design
- Clean separation of concerns
- Comprehensive read-only functions for analytics

## Contract Specifications

| Contract | Lines of Code | Public Functions | Read-Only Functions | Maps | Data Variables |
|----------|---------------|------------------|---------------------|------|----------------|
| inbox-zero-fantasy-simulator | 283 | 5 | 7 | 3 | 3 |
| subscribe-vs-unsubscribe-ratio-shame-metric | 370 | 4 | 9 | 4 | 4 |

## Code Quality

- ✅ Clean Clarity syntax
- ✅ Comprehensive documentation
- ✅ Consistent naming conventions
- ✅ Error handling on all public functions
- ✅ No external dependencies
- ✅ Deterministic calculations
- ✅ Gas-efficient operations

## Next Steps

After merge:
1. Deploy contracts to testnet
2. Develop frontend interface
3. Create comprehensive test suite
4. Write integration documentation
5. Add monitoring and analytics

## Notes

These contracts are designed for educational and entertainment purposes. The "shame metric" is a playful accountability mechanism, not a serious judgment system. All calculations are transparent and verifiable on the blockchain.

---

**Review Checklist:**
- [ ] Contract syntax validated with `clarinet check`
- [ ] All functions properly documented
- [ ] Error handling implemented
- [ ] No security vulnerabilities identified
- [ ] Code follows Clarity best practices
