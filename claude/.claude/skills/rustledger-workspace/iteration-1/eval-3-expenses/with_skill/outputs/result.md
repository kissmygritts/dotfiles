# Expense Category Spending Report

**Date run:** 2026-04-29  
**Ledger file:** /Users/mitchellgritts/Documents/prsn/finance/rustledger/2026.beancount

---

## Steps Taken

1. Read the skill at `/Users/mitchellgritts/.claude/skills/rustledger/SKILL.md` to understand the setup.
2. Ran `rledger report $FILE balances -a Expenses` to get per-category balances.
3. Confirmed with `rledger query $FILE "SELECT account, sum(position) WHERE account ~ 'Expenses' GROUP BY account"` for a structured view.
4. Summed all categories to get total spending.

---

## Commands Run

```bash
FILE=/Users/mitchellgritts/Documents/prsn/finance/rustledger/2026.beancount

rledger report $FILE balances -a Expenses
rledger query $FILE "SELECT account, sum(position) WHERE account ~ 'Expenses' GROUP BY account"
```

---

## Results

### Spending by Expense Category

| Account                  | Amount (USD) |
|--------------------------|-------------:|
| Expenses:Cash            |       202.50 |
| Expenses:Dining          |        42.65 |
| Expenses:Food            |        97.00 |
| Expenses:Phone:Mint      |       200.09 |
| Expenses:Subscriptions   |        17.00 |
| Expenses:Transport:Fuel  |        80.76 |

### Total Spending

**$640.00 USD**

(202.50 + 42.65 + 97.00 + 200.09 + 17.00 + 80.76 = 640.00)

---

## Raw CLI Output

### `rledger report balances -a Expenses`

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
            80.76 USD
```

### `rledger query ... GROUP BY account`

```
account                  sum       
-----------------------  ----------
Expenses:Cash            202.50 USD
Expenses:Dining          42.65 USD 
Expenses:Food            97.00 USD 
Expenses:Phone:Mint      200.09 USD
Expenses:Subscriptions   17.00 USD 
Expenses:Transport:Fuel  80.76 USD 

6 row(s)
```
