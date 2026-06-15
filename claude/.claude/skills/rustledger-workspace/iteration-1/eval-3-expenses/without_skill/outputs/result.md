# Expense Category Spending Report

## Task
Determine spending per expense category and total spending from the beancount ledger at `/Users/mitchellgritts/Documents/prsn/finance/rustledger/2026.beancount`.

## Steps Taken

1. Read the beancount file to understand the ledger structure and accounts.
2. Ran `rledger --help` to understand available subcommands.
3. Ran `rledger report --help` to discover the `balances` subcommand.
4. Ran `rledger report /Users/mitchellgritts/Documents/prsn/finance/rustledger/2026.beancount balances --account Expenses --no-pager` to get expense balances.

## Command Output

```
Account Balances
============================================================

Expenses:Cash
           202.50 USD
Expenses:Dining
            42.65 USD
Expenses:Food
            97.00 USD
Expenses:Phone:Mint
           200.09 USD
Expenses:Subscriptions
            17.00 USD
Expenses:Transport:Fuel
           133.16 USD
```

## Final Result

| Category                | Amount (USD) |
|-------------------------|-------------|
| Expenses:Cash           |      202.50 |
| Expenses:Dining         |       42.65 |
| Expenses:Food           |       97.00 |
| Expenses:Phone:Mint     |      200.09 |
| Expenses:Subscriptions  |       17.00 |
| Expenses:Transport:Fuel |      133.16 |
| **TOTAL**               |  **692.40** |

Total spending so far in 2026: **$692.40 USD**

## Notes

- No spending was recorded in: Expenses:Interest, Expenses:Misc, Expenses:Phone:Visible, Expenses:Transport:Insurance
- All transactions are from 2026-04-25 through 2026-04-27
