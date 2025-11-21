# wancoin

A Clarinet-based Clarity smart contract project implementing the **WANCOIN** fungible token on the Stacks blockchain.

## Overview

WANCOIN is a simple fungible token with:

- Fixed total supply of `1_000_000` WAN (with 6 decimal places)
- Standard balance and total-supply queries
- Authorized transfers
- All initial supply assigned to the contract deployer on first initialization

The project is scaffolded and managed using [Clarinet](https://docs.hiro.so/clarinet).

## Project structure

- `Clarinet.toml` – Clarinet project configuration
- `contracts/wancoin.clar` – WANCOIN Clarity smart contract
- `tests/wancoin.test.ts` – Contract tests (TypeScript, Clarinet JS SDK)
- `settings/` – Network configuration (Devnet/Testnet/Mainnet)
- `.vscode/` – VS Code tasks and settings for Clarinet

## Requirements

- Node.js and npm (for running tests)
- [Clarinet](https://docs.hiro.so/clarinet) installed and available on your `PATH`

You can verify Clarinet with:

```bash path=null start=null
clarinet --version
```

## Usage

All commands below should be run from the project root (this directory).

### 1. Check the contract

```bash path=null start=null
clarinet check
```

This validates the syntax and performs static analysis on the contracts in `contracts/`.

### 2. Initialize token balances

The contract exposes an `initialize` function that mints the full initial supply to the **caller** (`tx-sender`) the first time it is called (typically the deployer address).

Example (using Clarinet console):

```bash path=null start=null
clarinet console
```

Inside the REPL:

```clarity path=null start=null
(contract-call? .wancoin initialize)
```

Calling `initialize` again will be a no-op and return `(ok false)` once the balances are already set.

### 3. Query balances and totals

Use read-only functions to inspect state:

```clarity path=null start=null
;; token metadata
(get-name)
(get-symbol)
(get-decimals)

;; total supply
(get-total-supply)

;; balance of a principal
(get-balance 'ST123...ABCDE)
```

### 4. Transfer tokens

Transfers must be initiated by the token owner (the `sender` argument must equal `tx-sender`).

```clarity path=null start=null
(contract-call? .wancoin transfer u100 'ST123...SENDER 'ST123...RECIPIENT (some 0x01))
```

- `amount` – number of smallest units (respecting 6 decimals)
- `sender` – principal whose balance is debited (must be `tx-sender`)
- `recipient` – principal whose balance is credited
- `memo` – optional memo buffer up to 34 bytes

The function returns:

- `(ok true)` on success
- Error codes:
  - `u100` – not authorized (sender != `tx-sender`)
  - `u101` – insufficient balance
  - `u102` – zero / invalid recipient (logic-enforced)
  - `u103` – zero amount

## Development

### Install JS dependencies (optional, for tests)

```bash path=null start=null
npm install
```

### Run tests

```bash path=null start=null
npm test
```

This will run all tests in `tests/` using the Clarinet JS SDK and Vitest.

## Deployment

Deployment is handled using the standard Stacks tooling (e.g. `stx`, `stacks.js`, or the Hiro Web Wallet UI). The important artifact is the `contracts/wancoin.clar` file.

At a high level, deployment involves:

1. Choosing or creating a Stacks address for deployment.
2. Broadcasting a transaction with the contract source.
3. Verifying the deployed contract and its functions using the Stacks Explorer or your own scripts.

Consult the Stacks and Clarinet documentation for end-to-end deployment steps.
