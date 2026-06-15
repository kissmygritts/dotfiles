# Net Worth Report — 2026-04-29

## Commands Run

```
rledger report 2026.beancount networth
rledger report 2026.beancount balsheet
rledger report 2026.beancount balances
rledger report 2026.beancount holdings
rledger report 2026.beancount prices
```

## Raw Output: Net Worth (rledger)

```
Net Worth Over Time (monthly)
============================================================

2026-04          127.03252 FSKAX       301.084 FZROX      64756.03 USD
```

Note: The rledger networth report shows 64,756.03 USD in cash/USD terms, plus shares not yet converted to USD.

## Raw Output: Balance Sheet

```
Assets
------------------------------------------------------------
      10000.00 USD  Assets:Invested:Brokerage:Cash
     127.03252 FSKAX  Assets:Invested:Brokerage:Fskax
       301.084 FZROX  Assets:Invested:Roth-Ira:Fzrox
       1475.94 USD  Assets:Liquid:Checking
      28779.10 USD  Assets:Liquid:Hysa
      50000.00 USD  Assets:Other:Toyota-Tundra

Liabilities
------------------------------------------------------------
       -307.90 USD  Liabilities:Cc-Sofi
     -25191.11 USD  Liabilities:Toyota-Tundra
```

## Prices (as of 2026-04-24)

- FSKAX: $196.80 USD/share
- FZROX: $24.91 USD/share

---

## Net Worth Breakdown

### Liquid Assets

| Account                  | Balance      |
|--------------------------|-------------|
| Checking                 | $1,475.94   |
| HYSA                     | $28,779.10  |
| **Total Liquid**         | **$30,255.04** |

### Investments (with Holdings)

**Fidelity Brokerage**

| Holding                           | Units       | Price     | Market Value  |
|-----------------------------------|-------------|-----------|--------------|
| Cash                              | —           | —         | $10,000.00   |
| FSKAX (Fidelity Total Market)     | 127.03252   | $196.80   | ~$25,000.00  |
| **Brokerage Subtotal**            |             |           | **~$35,000.00** |

**Fidelity Roth IRA**

| Holding                                | Units     | Price   | Market Value |
|----------------------------------------|-----------|---------|-------------|
| FZROX (Fidelity ZERO Total Market)     | 301.084   | $24.91  | ~$7,500.00  |
| **Roth IRA Subtotal**                  |           |         | **~$7,500.00** |

**Total Investments: ~$42,500.00**

### Other Assets

| Account         | Value       |
|-----------------|-------------|
| Toyota Tundra   | $50,000.00  |

### Liabilities

| Account                  | Balance       |
|--------------------------|--------------|
| SoFi Credit Card         | -$307.90     |
| Toyota Tundra Loan       | -$25,191.11  |
| **Total Liabilities**    | **-$25,499.01** |

---

## Net Worth Summary

| Category                  | Amount        |
|---------------------------|--------------|
| Liquid Assets             | $30,255.04   |
| Investments (market value)| ~$42,500.00  |
| Other Assets (Toyota)     | $50,000.00   |
| **Total Assets**          | **~$122,755.04** |
| Total Liabilities         | -$25,499.01  |
| **Net Worth**             | **~$97,256.03** |

---

## Notes

- Investment market values are based on prices dated 2026-04-24 (most recent in ledger).
  - FSKAX: 127.03252 shares × $196.80 = ~$25,000.00 (cost basis was $24,999.99)
  - FZROX: 301.084 shares × $24.91 = ~$7,500.00 (cost basis was $7,500.00)
- The Toyota Tundra is listed at its opening balance value of $50,000.00 — this is an estimated value, not a market appraisal.
- The 401K account (Assets:Invested:Plan401K) has no balance entries in the ledger; it was declared but not funded in this file.
- The rledger `networth` command reports $64,756.03 USD + the two stock positions, which represents only the cash/USD portion of net worth (excludes the Toyota Tundra and uses cost basis for investments instead of market value).
