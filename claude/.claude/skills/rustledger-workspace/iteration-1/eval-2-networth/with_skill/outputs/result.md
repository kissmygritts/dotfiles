# Net Worth Report — 2026-04-29

## Commands Run

```
FILE=/Users/mitchellgritts/Documents/prsn/finance/rustledger/2026.beancount

rledger report $FILE networth
rledger report $FILE balances -a Assets
rledger report $FILE balances -a Liabilities
rledger report $FILE holdings
rledger report $FILE prices
rledger report $FILE balsheet
rledger query $FILE "SELECT account, sum(position) WHERE account ~ 'Liabilities' GROUP BY account"
```

---

## Raw CLI Output

### networth
```
Net Worth Over Time (monthly)
============================================================

2026-04          127.03252 FSKAX       301.084 FZROX      64808.43 USD
```

Note: The networth command shows $64,808.43 USD + shares at cost basis (not market value).

### balsheet (summarized)
```
Assets
  Assets:Invested:Brokerage:Cash    10,000.00 USD
  Assets:Invested:Brokerage:Fskax   127.03252 FSKAX
  Assets:Invested:Roth-Ira:Fzrox    301.084 FZROX
  Assets:Liquid:Checking              1,475.94 USD
  Assets:Liquid:Hysa                 28,779.10 USD
  Assets:Other:Toyota-Tundra         50,000.00 USD
Total Assets: 90,255.04 USD + 127.03252 FSKAX + 301.084 FZROX

Liabilities
  Liabilities:Cc-Sofi                  -307.90 USD
  Liabilities:Toyota-Tundra         -25,191.11 USD
Total Liabilities: -25,499.01 USD

Net Worth (book value): 64,756.03 USD + 127.03252 FSKAX + 301.084 FZROX
```

### holdings (cost basis)
```
Account                              Units      Curr    Cost Basis    Curr
Assets:Invested:Brokerage:Cash    10,000.00      USD     10,000.00    USD
Assets:Invested:Brokerage:Fskax   127.03252    FSKAX     24,999.99    USD
Assets:Invested:Roth-Ira:Fzrox      301.084    FZROX      7,500.00    USD
Assets:Liquid:Checking              1,475.94      USD      1,475.94    USD
Assets:Liquid:Hysa                 28,779.10      USD     28,779.10    USD
Assets:Other:Toyota-Tundra         50,000.00      USD     50,000.00    USD
```

### prices (most recent)
```
FSKAX: 196.80 USD  (as of 2026-04-24)
FZROX:  24.91 USD  (as of 2026-04-24)
```

---

## Net Worth Breakdown

### Liquid Assets
| Account                    | Balance       |
|----------------------------|---------------|
| Checking                   |  $1,475.94    |
| HYSA                       | $28,779.10    |
| **Liquid Total**           | **$30,255.04**|

### Investments
| Account                              | Units         | Market Price | Market Value  | Cost Basis    |
|--------------------------------------|---------------|--------------|---------------|---------------|
| Brokerage: Cash                      | $10,000.00    | —            | $10,000.00    | $10,000.00    |
| Brokerage: FSKAX (Fidelity Total Mkt)| 127.03252 sh  | $196.80      | ~$25,000.00   | $25,000.00    |
| Roth IRA: FZROX (Fidelity ZERO Total)| 301.084 sh    | $24.91       | ~$7,499.00    | $7,500.00     |
| **Invested Total**                   |               |              | **~$42,499.00**| **$42,500.00** |

*Prices as of 2026-04-24. FSKAX and FZROX are approximately at cost basis (minimal unrealized gain/loss).*

### Other Assets
| Account           | Value       |
|-------------------|-------------|
| Toyota Tundra     | $50,000.00  |

### Liabilities
| Account               | Balance       |
|-----------------------|---------------|
| SoFi Credit Card      | -$307.90      |
| Toyota Tundra Loan    | -$25,191.11   |
| **Total Liabilities** | **-$25,499.01**|

---

## Summary

| Category              | Value           |
|-----------------------|-----------------|
| Liquid Assets         |  $30,255.04     |
| Investments (market)  | ~$42,499.00     |
| Other Assets          |  $50,000.00     |
| **Total Assets**      | **~$122,754.04**|
| Liabilities           | -$25,499.01     |
| **NET WORTH**         | **~$97,255.03** |

Net worth is approximately **$97,255** USD as of 2026-04-29.
(The ledger's book-value figure is $64,756.03 USD + unvalued shares; adding shares at most recent market prices yields ~$97,255.)
