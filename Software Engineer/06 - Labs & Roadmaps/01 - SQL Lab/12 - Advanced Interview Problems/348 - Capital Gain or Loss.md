# Capital Gain or Loss

*SQL Lab › Advanced Interview Problems* · Difficulty: **Medium** · Full Access · Problem #348

Source: https://algorithmxlr8.io/solve-sql/capital-gain-or-loss

## Task

Each row of `Stocks` is a `Buy` or a `Sell` of one share. Every sell follows a buy of the same stock, and every buy is later sold.

The capital gain or loss of a stock is the total of its sell prices minus the total of its buy prices.

Return `stock_name` and `capital_gain_loss`, sorted by stock_name.

## Tables

**Stocks**

| Column | Type |
|---|---|
| stock_name (PK) | varchar |
| operation | varchar |
| operation_day (PK) | int |
| price | int |

## Example 1

**Input**

**Stocks**

| stock_name | operation | operation_day | price |
|---|---|---|---|
| Alpha | Buy | 1 | 1000 |
| Beta | Buy | 2 | 10 |
| Alpha | Sell | 5 | 9000 |
| Gamma | Buy | 17 | 30000 |
| Beta | Sell | 3 | 1010 |
| Beta | Buy | 4 | 1000 |
| Beta | Sell | 5 | 500 |
| Beta | Buy | 6 | 1000 |
| Gamma | Sell | 29 | 7000 |
| Beta | Sell | 10 | 10000 |

**Expected output**

**Result**

| stock_name | capital_gain_loss |
|---|---|
| Alpha | 8000 |
| Beta | 9500 |
| Gamma | -23000 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Give buys a negative sign and sells a positive sign, then SUM.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

