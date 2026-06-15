---
name: hledger
description: Help the user learn and manage their local hledger plain-text accounting journal. Use when the user invokes /hledger, asks about their finances, wants to add transactions, view balances or reports, or work with their journal file.
---

# hledger Journal Assistant

Plain-text double-entry accounting via the `hledger` CLI. Always use `Bash` to run hledger commands and `Read`/`Edit` to work with journal files.

## User's Setup

- **Journal file:** `/Users/mitchellgritts/Documents/prsn/finance/2026.journal`
- **hledger version:** 1.42+ at `/opt/homebrew/bin/hledger`
- **Default file flag:** `-f ~/Documents/prsn/finance/2026.journal`

Shorthand for commands below: use `-f ~/Documents/prsn/finance/2026.journal` (or set `LEDGER_FILE` env var to skip `-f`).

## Account Structure

```
assets
  liquid
    checking        — day-to-day spending account
    hysa            — high-yield savings
  invested
    401k
    brokerage       — taxable brokerage
      cash
      fskax         — Fidelity Total Market Index (shares)
    roth-ira
      cash
      fzrox         — Fidelity Zero Total Market (shares)
  other
    toyota-tundra   — vehicle value

liabilities
  cc-capital-one
  cc-sofi
  toyota-tundra     — auto loan

income
  salary
  investments

expenses
  dining
  food
  interest
  misc
  phone
    mint
    visible
  subscriptions
  transport
    fuel
    insurance

equity
  opening-balances
```

## Core Query Commands

```bash
# Net worth (assets minus liabilities)
hledger bal assets liabilities -f ~/Documents/prsn/finance/2026.journal

# All account balances, tree view
hledger bal --tree -f ~/Documents/prsn/finance/2026.journal

# Liquid assets only
hledger bal assets:liquid -f ~/Documents/prsn/finance/2026.journal

# Investments with current market value (uses P price directives)
hledger bal assets:invested -V -f ~/Documents/prsn/finance/2026.journal

# Transaction history for an account
hledger reg assets:liquid:checking -f ~/Documents/prsn/finance/2026.journal

# Recent transactions (last 30 days)
hledger reg -b -30d -f ~/Documents/prsn/finance/2026.journal

# Expenses by category this month
hledger bal expenses -M -f ~/Documents/prsn/finance/2026.journal

# List all accounts
hledger accounts -f ~/Documents/prsn/finance/2026.journal

# Journal stats
hledger stats -f ~/Documents/prsn/finance/2026.journal
```

## Financial Reports

```bash
# Balance sheet (assets & liabilities snapshot)
hledger balancesheet -f ~/Documents/prsn/finance/2026.journal

# Income statement (income vs expenses)
hledger incomestatement -f ~/Documents/prsn/finance/2026.journal

# Cash flow report
hledger cashflow -f ~/Documents/prsn/finance/2026.journal

# Monthly expense breakdown
hledger bal expenses -M --tree -f ~/Documents/prsn/finance/2026.journal

# All transactions in journal format
hledger print -f ~/Documents/prsn/finance/2026.journal
```

## Common Flags

| Flag | Meaning |
|---|---|
| `-b DATE` / `-e DATE` | Begin / end date (e.g. `-b 2026-01-01`) |
| `-p PERIOD` | Period shorthand: `today`, `thismonth`, `lastmonth`, `2026-04` |
| `-M` / `-Q` / `-Y` | Group by month / quarter / year |
| `--tree` | Hierarchical account display |
| `-V` | Convert to market value using P price directives |
| `-B` | Show cost basis |
| `-O csv` | Output as CSV |
| `-o FILE` | Write output to file |
| `--depth N` | Limit account depth (e.g. `--depth 2` for top-level only) |
| `-R` | Exclude virtual postings |

## Journal Entry Format

Transactions go at the **bottom** of the journal file, after existing entries.

```
YYYY-MM-DD [*|!] Description
    account:name          $AMOUNT
    account:name         $-AMOUNT
```

- `*` = cleared, `!` = pending, no flag = uncleared
- Amounts must balance to zero (one posting may be omitted for auto-calculation)
- Account names use colons for hierarchy; two or more spaces before amount
- Negative amounts on the source account (where money leaves)

### Common Transaction Patterns

```
; Everyday expense on credit card
2026-04-25 Whole Foods
    expenses:food                  $87.50
    liabilities:cc-sofi           $-87.50

; Credit card payment from HYSA
2026-04-30 SoFi CC Payment
    liabilities:cc-sofi          $242.65
    assets:liquid:hysa           $-242.65

; Paycheck deposit
2026-05-01 Paycheck
    income:salary               $-5000.00
    assets:invested:401k          $500.00
    assets:liquid:checking       $4500.00

; Transfer HYSA → Brokerage
2026-05-02 Brokerage Funding
    assets:liquid:hysa          $-5000.00
    assets:invested:brokerage:cash $5000.00

; Buy shares (unit price)
2026-05-02 * Buy FSKAX
    assets:invested:brokerage:fskax   25.431 FSKAX @ $196.80
    assets:invested:brokerage:cash   $-5000.00

; Update market price (for -V valuation)
P 2026-05-01 FSKAX $198.50
P 2026-05-01 FZROX $25.10
```

## Adding Transactions

When the user wants to add a transaction:

1. Read the journal file to see the current last entry and formatting style
2. Append the new transaction(s) after the last entry using `Edit`
3. Verify with `hledger print -f ... | tail -20` or `hledger bal` to confirm it balanced

When adding multiple transactions at once, add them all in a single `Edit` call.

**Never** use `hledger add` (interactive CLI — doesn't work in this context).

## Updating Market Prices

Price directives (`P`) let `-V` convert shares to dollars. They live near the top of the journal or inline. Format:

```
P YYYY-MM-DD COMMODITY $PRICE
```

Example for current session prices:
```
P 2026-04-25 FSKAX $196.80
P 2026-04-25 FZROX $24.91
```

Add new price directives before the accounts section when updating valuations.

## Validation

After any journal edit, always run:

```bash
hledger check -f ~/Documents/prsn/finance/2026.journal
```

This catches unbalanced transactions and other errors. If it outputs nothing, the journal is valid.

## Learning hledger

When teaching concepts, use this user's actual accounts as examples. Key concepts to cover when asked:

- **Double-entry:** every transaction has equal debits and credits (amounts sum to zero)
- **Account types:** assets and expenses are positive; liabilities, income, equity are negative
- **Commodities:** non-$ amounts (shares like FSKAX) tracked with unit prices via `@` or `@@`
- **Virtual postings:** `(account)` brackets — excluded from balance checks, useful for budgets
- **Balance assertions:** `account  = $EXPECTED` — hledger verifies this at that point in the journal
- **Period expressions:** `thismonth`, `lastweek`, `2026-04`, `2026-Q1`

Official docs: https://hledger.org/hledger.html
