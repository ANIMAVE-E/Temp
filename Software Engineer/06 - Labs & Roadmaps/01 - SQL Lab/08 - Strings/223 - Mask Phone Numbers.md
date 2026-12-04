# Mask Phone Numbers

*SQL Lab › Strings* · Difficulty: **Medium** · Full Access · Problem #223

Source: https://algorithmxlr8.io/solve-sql/mask-phone-numbers

## Task

The `Customers` table stores 10 digit phone numbers as text.

Hide the first 6 digits of every number with the letter X and keep the last 4 digits, for example `9876543210` becomes `XXXXXX3210`.

Return `customer_id` and `masked`, sorted by customer_id.

## Tables

**Customers**

| Column | Type |
|---|---|
| customer_id (PK) | int |
| name | varchar |
| phone | varchar |

## Example 1

**Input**

**Customers**

| customer_id | name | phone |
|---|---|---|
| 1 | Asha | 9876543210 |
| 2 | Bilal | 9123400001 |
| 3 | Charu | 8000012345 |

**Expected output**

**Result**

| customer_id | masked |
|---|---|
| 1 | XXXXXX3210 |
| 2 | XXXXXX0001 |
| 3 | XXXXXX2345 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

SUBSTR(phone, 7) is everything from the 7th character.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

