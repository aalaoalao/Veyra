# DruidVault: Mystical Essence Cultivation Protocol

A mystical-themed DeFi protocol on Stacks that allows users to stake STX tokens ("essence") to earn yields through a fantasy-inspired cultivation system.

## Overview

DruidVault is a smart contract that gamifies yield farming through mystical terminology and mechanics. Users become "druids" who cultivate "mystical seeds" in "sacred groves" by infusing them with "essence" (STX tokens). The protocol includes governance mechanisms, oracle price feeds, and risk management features.

## Core Concepts

### 🌲 Sacred Groves
- **Purpose**: Staking pools where users can cultivate seeds
- **Properties**: Each grove has blessing status and essence potency
- **Management**: Only the forest guardian can consecrate new groves

### 🌙 Moonlight Divination
- **Purpose**: Price oracle system for calculating yields
- **Function**: Authorized sages provide essence power readings
- **Freshness**: Divinations expire after 144 blocks (~24 hours)

### 🌱 Mystical Seeds
- **Purpose**: Yield-bearing positions backed by staked STX
- **Requirements**: Minimum 1 STX, maximum 100,000 STX per cultivation
- **Harmony Balance**: Must maintain 150% collateralization ratio

### ⚡ Essence
- **Purpose**: The underlying STX tokens that back the system
- **Usage**: Staked to create seed positions, withdrawn on harvest

## Key Features

### Staking Mechanism
- **Cultivation**: Stake STX to mint yield-bearing seed positions
- **Infusion**: Add more STX to existing positions
- **Harvest**: Withdraw STX plus earned yields after meditation period

### Governance Roles

#### Forest Guardian (Contract Owner)
- Consecrate new sacred groves
- Appoint/remove elders and sages
- Withdraw protocol fees
- Emergency controls

#### Elder Circle
- Update protocol parameters (fees, meditation periods)
- Cast storm protection (pause/unpause operations)
- Governance oversight

#### Forest Sages
- Perform moonlight divinations (oracle price feeds)
- Provide essence power readings for yield calculations

### Risk Management
- **Mystical Storms**: Emergency pause mechanism
- **Meditation Periods**: Cooldowns between actions (default 10 blocks)
- **Harmony Balance**: Minimum 150% collateralization requirement
- **Fee Structure**: Built-in protocol sustainability

## Protocol Parameters

### Fees (Basis Points)
- **Cultivation Offering**: 0.5% on new stakes
- **Harvest Offering**: 0.25% on withdrawals  
- **Blight Cleansing**: 5% on emergency operations

### Limits
- **Minimum Seed Growth**: 1 STX (100,000,000 µSTX)
- **Maximum Seed Growth**: 100,000 STX per position
- **Minimum Harmony Balance**: 150%
- **Oracle Freshness**: 144 blocks (~24 hours)

### Timeouts
- **Harvest Meditation**: 10 blocks default
- **Divination Cycles**: 144 blocks validity

## Smart Contract Functions

### Public Functions

#### Governance Functions
```clarity
;; Forest Guardian Only
(consecrate-grove (grove-id (string-ascii 10)) (essence-potency uint))
(withdraw-sacred-treasury (beneficiary principal))
(initiate-elder (elder principal))
(banish-elder (elder principal))
(bless-sage (sage principal))
(unbless-sage (sage principal))

;; Elder Circle Functions
(cast-storm-protection (storms-present bool))
(update-sacred-offerings (new-cultivation-offering uint) (new-harvest-offering uint) (new-cleansing-cost uint))
(update-meditation-period (new-meditation-cycles uint))

;; Sage Functions
(divine-moonlight (grove-id (string-ascii 10)) (essence-power uint))
```

#### Core Protocol Functions
```clarity
;; Druid Functions
(cultivate-mystical-seeds (grove-id (string-ascii 10)) (essence-amount uint) (seed-amount uint))
(infuse-more-essence (grove-id (string-ascii 10)) (amount uint))
(harvest-essence (grove-id (string-ascii 10)) (seed-amount uint))
(check-harmony-balance-ratio (druid principal) (grove-id (string-ascii 10)))
```

### Read-Only Functions
```clarity
;; Information Queries
(get-cultivation (druid principal) (grove-id (string-ascii 10)))
(get-cultivation-details (druid principal) (grove-id (string-ascii 10)))
(get-grove-info (grove-id (string-ascii 10)))
(get-grove-stats (grove-id (string-ascii 10)))
(get-moonlight-divination (grove-id (string-ascii 10)))
(get-essence-power (grove-id (string-ascii 10)))
(get-sacred-treasury)
(get-offering-rates)
(get-mystical-conditions)
```

## Usage Guide

### For Druids (Regular Users)

#### 1. Cultivating Seeds (Staking)
```clarity
;; Stake 10 STX to create 1000 seeds in grove "GROVE_A"
(contract-call? .druidvault cultivate-mystical-seeds "GROVE_A" u1000000000 u1000000000000)
```

#### 2. Adding More Essence (Increasing Stake)
```clarity
;; Add 5 more STX to existing position
(contract-call? .druidvault infuse-more-essence "GROVE_A" u500000000)
```

#### 3. Harvesting (Withdrawing)
```clarity
;; Harvest 500 seeds (partial withdrawal)
(contract-call? .druidvault harvest-essence "GROVE_A" u500000000000)
```

### For Forest Guardians (Admins)

#### Setting Up New Groves
```clarity
;; Create a new grove with essence potency of 1000
(contract-call? .druidvault consecrate-grove "NEWGROVE" u1000)
```

#### Managing Governance
```clarity
;; Appoint a new elder
(contract-call? .druidvault initiate-elder 'SP1234...ELDER)

;; Bless a new sage for oracle duties
(contract-call? .druidvault bless-sage 'SP5678...SAGE)
```

### For Sages (Oracle Operators)

#### Providing Price Updates
```clarity
;; Update essence power for grove (affects yield calculations)
(contract-call? .druidvault divine-moonlight "GROVE_A" u1200)
```

## Error Codes

| Code | Error | Description |
|------|-------|-------------|
| 400 | `err-guardian-only` | Only forest guardian can perform this action |
| 401 | `err-essence-withered` | Insufficient essence/balance |
| 402 | `err-seed-too-weak` | Below minimum seed cultivation amount |
| 403 | `err-grove-overflow` | Exceeds maximum seed cultivation limit |
| 404 | `err-unknown-grove` | Grove doesn't exist or isn't blessed |
| 405 | `err-unstable-harmony` | Below minimum collateralization ratio |
| 406 | `err-grove-barren` | No cultivation found for user/grove |
| 407 | `err-forbidden-ritual` | Action not allowed in current state |
| 408 | `err-moonlight-dimmed` | Oracle data too old |
| 409 | `err-ritual-failed` | Transaction failed |
| 410 | `err-sanctuary-sealed` | Grove is sealed/inactive |
| 411 | `err-invalid-offering` | Invalid fee parameters |
| 412 | `err-elder-circle-only` | Only elders can perform this action |
| 413 | `err-sage-only` | Only sages can perform this action |
| 414 | `err-storm-brewing` | Protocol is paused |
| 415 | `err-meditation-needed` | Must wait for meditation period |

## Security Considerations

### Access Controls
- **Forest Guardian**: Single point of control for critical functions
- **Elder Circle**: Multi-signature governance recommended
- **Sage Authorization**: Oracle manipulation risks

### Economic Risks
- **Collateralization**: 150% minimum ratio protects against price volatility
- **Oracle Dependencies**: Relies on sage-provided price feeds
- **Liquidity**: Large withdrawals may affect protocol stability

### Technical Risks
- **Storm Protection**: Emergency pause mechanism prevents operations during issues
- **Meditation Periods**: Cooldowns prevent rapid manipulation
- **Fee Structure**: Sustainable tokenomics through protocol fees

## Deployment Checklist

1. **Initial Setup**
   - [ ] Deploy contract with forest guardian address
   - [ ] Consecrate initial sacred groves
   - [ ] Set up elder circle for governance
   - [ ] Appoint authorized sages for oracles

2. **Parameter Configuration**
   - [ ] Set appropriate fee rates
   - [ ] Configure meditation periods
   - [ ] Establish grove essence potencies
   - [ ] Test storm protection mechanisms

3. **Oracle Setup**
   - [ ] Train sages on divination procedures
   - [ ] Establish price feed update schedules
   - [ ] Monitor divination freshness

4. **Governance**
   - [ ] Document elder responsibilities
   - [ ] Establish voting procedures
   - [ ] Set up treasury management
   - [ ] Plan parameter update processes