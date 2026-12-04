# Normalize Phone Numbers

*SQL Lab › Strings* · Difficulty: **Hard** · Full Access · Problem #238

Source: https://algorithmxlr8.io/solve-sql/normalize-phone-numbers

## Task

The `Contacts` table stores phone numbers typed in many formats, with spaces, hyphens, brackets and a plus sign.

Remove those characters. A number is valid when what is left has only digits and at least 10 of them. For valid numbers keep only the last 10 digits.

Return `contact_id` and `phone` for the valid numbers, sorted by contact_id.

## Tables

**Contacts**

| Column | Type |
|---|---|
| contact_id (PK) | int |
| phone | varchar |

## Example 1

**Input**

**Contacts**

| contact_id | phone |
|---|---|
| 1 | +91 98765-43210 |
| 2 | 098765 43210 |
| 3 | 98765 4321 |
| 4 | (022) 2345-6789 |
| 5 | 98765abc10 |
| 6 | 9876543210 |

**Expected output**

**Result**

| contact_id | phone |
|---|---|
| 1 | 9876543210 |
| 2 | 9876543210 |
| 4 | 2223456789 |
| 6 | 9876543210 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Nested REPLACE calls remove the formatting characters.

</details>

<details><summary>Hint 2</summary>

GLOB '*[^0-9]*' finds any character that is not a digit.

</details>

<details><summary>Hint 3</summary>

SUBSTR(d, -10) keeps the last 10 characters.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

