---
name: rustledger
description: Manage Mitch's beancount ledger with rustledger (rledger CLI). Use whenever the user asks about their finances, wants to add transactions, check balances or net worth, query expenses or income, validate or format the ledger, view investment holdings, or run any financial report. Trigger on phrases like "add a transaction", "what's my balance", "how much did I spend", "net worth", "check the ledger", "format the file", or any mention of accounts, amounts, or beancount entries.
---

# rustledger Journal Assistant

Plain-text double-entry accounting via the `rledger` CLI (Rust-native beancount). Use `Bash` for CLI commands and `Read`/`Edit` to work with the journal directly.

**Tooling rule:** Only `rledger`. Never `hledger`, `hledger-web`, `bean-check`, `bean-report`, or any other beancount/hledger CLI — even though the file is in beancount syntax. If a script or doc references those tools, treat it as stale.

## Setup

- **Ledger file:** `/Users/mitchellgritts/Documents/prsn/finance/2026.beancount`
- **CLI:** `rledger`
- **Project CLAUDE.md** at the repo root has additional conventions; consult it when in doubt.

## Account Structure

```
Assets:Liquid:SoFi-Checking            — day-to-day spending
Assets:Liquid:SoFi-Savings             — high-yield savings

Assets:Invested:Plan401K               — 401(k)
Assets:Invested:Brokerage              — taxable brokerage (parent)
  Assets:Invested:Brokerage:Cash       — USD cash in brokerage
  Assets:Invested:Brokerage:Fskax      — FSKAX (Fidelity Total Market)
  Assets:Invested:Brokerage:Voo        — VOO (Vanguard S&P 500 ETF)
Assets:Invested:Roth-Ira               — Roth IRA (parent)
  Assets:Invested:Roth-Ira:Cash        — USD cash in Roth IRA
  Assets:Invested:Roth-Ira:Fzrox       — FZROX (Fidelity ZERO Total Market)

Assets:Other:Toyota-Tundra             — vehicle value

Liabilities:Credit:Capital-One         — credit card
Liabilities:Credit:SoFi                — credit card
Liabilities:Credit:Costco              — credit card
Liabilities:Loans:Toyota-Tundra        — auto loan

Income:Salary
Income:Interest
Income:Investments
Income:Reimbursements

Expenses:Cash
Expenses:Dining
Expenses:Food
Expenses:Interest
Expenses:Misc
Expenses:Entertainment:Books
Expenses:Health:Dental | :Insurance | :Medical
Expenses:Hobbies:Fishing | :Guns
Expenses:Housing:Storage
Expenses:Phone:Mint | :Visible
Expenses:Subscriptions
Expenses:Taxes:Federal | :Medicare | :SocSec
Expenses:Transport:Fuel | :Insurance
Expenses:Travel

Equity:Opening-Balances
```

Commodities currently in use: `USD`, `FSKAX`, `FZROX`, `VOO`.

New accounts must be `open`'d in the ACCOUNT DECLARATIONS section before use. Account names use `TitleCase` with hyphens for proper nouns (e.g. `SoFi-Checking`, `Capital-One`).

## File Layout

The journal is organized top-to-bottom: `option` / `plugin` → `commodity` declarations → `open` directives → `price` directives (MARKET PRICES section) → opening balances → transactions. Keep new entries in the matching section and within each section in chronological order.

## Core CLI Commands

```bash
FILE=/Users/mitchellgritts/Documents/prsn/finance/2026.beancount

# Validate the ledger (run after every edit)
rledger check $FILE

# Reports
rledger report $FILE balances [-a <prefix>]   # Account balances, filterable
rledger report $FILE balsheet                 # Assets / Liabilities / Equity
rledger report $FILE income                   # Income statement
rledger report $FILE journal                  # Full transaction register
rledger report $FILE holdings                 # Investment holdings w/ cost basis
rledger report $FILE networth                 # Net worth over time
rledger report $FILE accounts                 # List all accounts
rledger report $FILE commodities              # List all commodities
rledger report $FILE prices                   # Price entries
rledger report $FILE stats                    # Ledger statistics

# Formatting
rledger format $FILE --check                  # Dry-run
rledger format $FILE -i                       # Format in place (--in-place)

# Output format flag works on report/query
rledger report $FILE balances --format csv
```

## BQL Queries

```bash
# Expenses by account
rledger query $FILE "SELECT account, sum(position) WHERE account ~ 'Expenses' GROUP BY account"

# Transactions by payee
rledger query $FILE "SELECT * FROM transactions WHERE payee = 'Costco'"

# Date-ranged expenses
rledger query $FILE "SELECT account, sum(position) WHERE account ~ 'Expenses' AND date >= 2026-04-01"
```

## Adding Transactions

Prefer `Edit` to append directly to the ledger, then run `rledger check`.

**Format conventions (follow these exactly — they match the existing file):**

- **Narration is two strings:** `"Payee" "Description"`. Do NOT collapse to one string.
- `*` = cleared, `!` = pending.
- Postings are indented **two spaces** (not four).
- Metadata (`location:`, `vehicle:`, etc.) goes on lines after the flag and before postings.
- Tags use `#tag` at the end of the narration line (e.g. `#recurring`, `#UT-fishing-2026`).
- Amounts must sum to zero. One posting may omit its amount — rledger auto-balances it.
- Share purchases use per-unit cost: `127.03252 FSKAX {196.80 USD}`. Calculate share qty so `qty * price` is within 0.005 USD of the cash leg (beancount's tolerance) — round rather than floor.
- Price entries live in MARKET PRICES, 2 decimals (matches `fetch-prices.ts` output); per-share buy costs may use more precision.

**Common patterns (copy these verbatim and adjust):**

```beancount
; Expense on credit card
2026-05-01 * "Whole Foods" "Groceries"
  Expenses:Food                                  87.50 USD
  Liabilities:Credit:SoFi                       -87.50 USD

; Expense on debit / from checking
2026-05-01 * "Costco #1709" "Groceries"
  location: "Las Vegas, NV"
  Expenses:Food                                  97.00 USD
  Assets:Liquid:SoFi-Checking                   -97.00 USD

; Credit card payment
2026-05-01 * "SoFi" "Credit card payment"
  Liabilities:Credit:SoFi                       242.65 USD
  Assets:Liquid:SoFi-Savings                   -242.65 USD

; Paycheck (splits go gross-of-taxes; net to checking)
2026-04-30 * "Vibrant Planet" "Bi-weekly paycheck 04/16–04/30"
  Assets:Liquid:SoFi-Checking                  4127.84 USD
  Expenses:Taxes:Federal                       1245.00 USD
  Income:Salary                               -5372.84 USD

; Buy shares (per-unit cost)
2026-05-02 * "Fidelity" "Buy FSKAX - Brokerage"
  Assets:Invested:Brokerage:Fskax            25.40609 FSKAX {196.80 USD}
  Assets:Invested:Brokerage:Cash              -5000.00 USD

; Price update (in MARKET PRICES section, before transactions)
2026-05-01 price FSKAX 198.50 USD
2026-05-01 price VOO   665.30 USD
```

## Workflow: Adding a Transaction

1. `Read` the tail of the ledger to confirm the most recent date and style.
2. Append the entry (or batch of entries) with `Edit`. Add multiple entries in a single `Edit` call when possible.
3. Run `rledger check $FILE` to confirm it balances.
4. Optionally show the updated balance: `rledger report $FILE balances -a <relevant-account>`.

## Validation Errors

| Code  | Meaning |
|-------|---------|
| E1001 | Invalid date or syntax |
| E3001 | Transaction doesn't balance (residual > 0.005 USD tolerance) |
| E3002 | Posting to an unopened account |
| E3003 | Duplicate transaction |

## Related Scripts (in repo `scripts/`)

- `bun scripts/fetch-prices.ts` — appends `price` directives from Yahoo Finance. CLAUDE.md notes this script has a stale hardcoded path and commodity list — check before running.
- `bun scripts/generate-dashboard.ts` — currently broken (written against hledger-web). Don't start hledger-web to "fix" it; per the tooling rule, it must be rewritten against rledger.
