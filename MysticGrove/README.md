# MysticGrove - Enchanted Trading Sanctuary

A magical decentralized exchange built on Stacks blockchain using Clarity smart contracts. MysticGrove transforms traditional AMM concepts into an enchanted trading experience where users become alchemists trading mystical essences at sacred shrines.

## 🌟 Overview

MysticGrove is a fantasy-themed automated market maker (AMM) that allows users to:
- Create liquidity pools (mystical shrines) for token pairs
- Provide liquidity to earn trading fees
- Swap tokens through magical transmutation
- Participate in a gamified DeFi experience

## ✨ Core Concepts

### Mystical Terminology
- **Essences**: Tokens/cryptocurrencies
- **Shrines**: Liquidity pools for token pairs
- **Alchemists**: Liquidity providers and traders
- **Spirit Bonds/Crystals**: LP (Liquidity Provider) tokens
- **Transmutation**: Token swapping
- **Grove Guardian**: Contract owner/admin
- **Eclipse**: Emergency pause state

### Key Features
- **Automated Market Making**: Constant product formula for price discovery
- **Liquidity Provision**: Earn fees by providing liquidity to trading pairs
- **Dual Transmutation Types**: Perfect and reverse swapping mechanisms
- **Fee System**: 0.4% default trading fee (adjustable by guardian)
- **Emergency Controls**: Grove can be sealed during critical situations
- **Essence Blessing**: Administrative control over approved tokens

## 🏗️ Architecture

### Data Structures

#### Mystical Shrines (Liquidity Pools)
```clarity
{
  power-alpha: uint,        // Reserve of token A
  power-beta: uint,         // Reserve of token B
  spirit-bonds: uint,       // Total LP tokens issued
  tribute-alpha: uint,      // Accumulated fees for token A
  tribute-beta: uint,       // Accumulated fees for token B
  blessed-at: uint          // Block height of creation
}
```

#### Alchemist Bonds (LP Positions)
```clarity
{
  spirit-crystals: uint     // LP tokens owned by user
}
```

### Key Constants
- **Default Tribute Rate**: 40 basis points (0.4%)
- **Maximum Tribute Rate**: 900 basis points (9%)
- **Grove Guardian**: Contract deployer

## 🎮 Core Functions

### Grove Management (Admin Only)

#### `seal-grove(sealed: bool)`
- Emergency pause/unpause mechanism
- Only grove guardian can call
- Prevents all trading when sealed

#### `adjust-tribute(new-tribute: uint)`
- Modify trading fee percentage
- Maximum allowed: 9%
- Only grove guardian can call

#### `bless-essence(essence: principal)` / `curse-essence(essence: principal)`
- Administrative token approval system
- Control which tokens can be traded

### Liquidity Management

#### `consecrate-shrine(essence-alpha, essence-beta, power-alpha, power-beta)`
Creates a new liquidity pool:
- Establishes trading pair for two tokens
- Initial liquidity provider receives LP tokens
- Calculates initial spirit bonds using minimum of both reserves
- Records shrine in manifest

#### `channel-power(essence-alpha, essence-beta, power-alpha, power-beta, min-bonds)`
Add liquidity to existing pool:
- Proportionally increases reserves
- Mints new LP tokens based on contribution
- Maintains constant ratio between tokens
- Slippage protection via `min-bonds`

#### `drain-shrine(essence-alpha, essence-beta, bonds-to-dissolve, min-power-alpha, min-power-beta)`
Remove liquidity from pool:
- Burns LP tokens
- Returns proportional share of reserves
- Slippage protection via minimum amounts
- Reduces total pool liquidity

### Trading (Transmutation)

#### `perfect-transmutation(essence-in, essence-out, elixir-in, min-elixir-out)`
Standard token swap:
- Input exact amount of token A, receive token B
- Slippage protection via `min-elixir-out`
- Trading fee deducted from input amount
- Updates pool reserves automatically

#### `reverse-transmutation(essence-in, essence-out, elixir-out, max-elixir-in)`
Reverse token swap:
- Specify exact output amount desired
- Slippage protection via `max-elixir-in`
- Calculates required input including fees
- Updates pool reserves automatically

### Pricing Formula

MysticGrove uses the constant product formula:
```
k = power-alpha × power-beta
```

For swaps, the price is calculated as:
```
elixir-out = (elixir-in-after-fees × power-out) / (power-in + elixir-in-after-fees)
```

## 📖 Read-Only Functions

### `divine-shrine(essence-alpha, essence-beta)`
- Returns complete shrine information for a token pair
- Shows reserves, LP tokens, fees, and creation block

### `check-alchemist-bonds(alchemist, essence-alpha, essence-beta)`
- Returns LP token balance for specific user and pool
- Used to track liquidity provider positions

### `prophecy-transmutation(essence-in, essence-out, elixir-in)`
- Calculates swap output without executing transaction
- Price preview functionality for frontends
- Returns expected output amount

### `grove-wisdom()`
- Returns global contract state
- Guardian address, seal status, fee rate, total shrines

### `shrine-exists(essence-alpha, essence-beta)`
- Checks if liquidity pool exists for token pair
- Boolean return for pool existence

### `is-essence-blessed(essence)`
- Returns blessing status of specific token
- Administrative approval check

## 🛡️ Security Features

### Access Controls
- **Grove Guardian**: Administrative functions restricted to contract owner
- **Eclipse Mode**: Emergency pause prevents all trading
- **Slippage Protection**: Minimum/maximum amount parameters on all trades

### Error Codes
- `u400`: Guardian-only function called by non-guardian
- `u401`: Forbidden magic (general authorization error)
- `u402`: Empty vial (zero amount provided)
- `u403`: Depleted essence (insufficient balance)
- `u404`: Shrine absent (pool doesn't exist)
- `u405`: Cursed essence (token not approved)
- `u406`: Ritual disrupted (slippage exceeded)
- `u407`: Shrine occupied (pool already exists)
- `u408`: Barren grove (insufficient liquidity)
- `u409`: Excessive tribute (fee too high)
- `u410`: Dark eclipse (contract paused)

### Economic Security
- **Fee Mechanism**: Prevents value extraction attacks
- **Minimum Liquidity**: Prevents division by zero scenarios
- **Balance Checks**: Ensures sufficient reserves for all operations

## 🚀 Usage Examples

### Creating a New Pool
```clarity
;; Create STX/USDC pool with 1000 STX and 2000 USDC
(consecrate-shrine 'SP1H1733V5MZ3SZ9XRW9FKYGEZT0JDGEB8Y634C7R.wstx 
                  'SP3FBR2AGK5H9QBDH3EEN6DF8EK8JY7RX8QJ5SVTE.sip-010-trait-ft-standard
                  u1000000000 u2000000000)
```

### Adding Liquidity
```clarity
;; Add proportional liquidity to existing pool
(channel-power 'SP1H1733V5MZ3SZ9XRW9FKYGEZT0JDGEB8Y634C7R.wstx
              'SP3FBR2AGK5H9QBDH3EEN6DF8EK8JY7RX8QJ5SVTE.sip-010-trait-ft-standard
              u500000000 u1000000000 u450000000)
```

### Token Swap
```clarity
;; Swap 100 STX for USDC with 1% slippage tolerance
(perfect-transmutation 'SP1H1733V5MZ3SZ9XRW9FKYGEZT0JDGEB8Y634C7R.wstx
                      'SP3FBR2AGK5H9QBDH3EEN6DF8EK8JY7RX8QJ5SVTE.sip-010-trait-ft-standard
                      u100000000 u190000000)
```

## 🔧 Integration Guide

### Frontend Integration
1. **Pool Discovery**: Use `shrine-exists` to find available trading pairs
2. **Price Quotes**: Use `prophecy-transmutation` for swap previews
3. **User Positions**: Use `check-alchemist-bonds` to show LP positions
4. **Pool Information**: Use `divine-shrine` for complete pool data

### Contract Interaction
- All amounts should be in the token's base units (considering decimals)
- Token pairs are automatically harmonized (sorted) by the contract
- Always check for eclipse state before trading
- Implement proper slippage protection in your frontend