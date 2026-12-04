# Signups by Email Domain

*SQL Lab › Strings* · Difficulty: **Hard** · Full Access · Problem #231

Source: https://algorithmxlr8.io/solve-sql/email-domain-report

## Task

The `Signups` table stores emails that people typed by hand.

Clean every email first: remove spaces at both ends and make it lowercase. A cleaned email is valid when it contains exactly one `@`, has at least one character before the `@`, and has at least one dot after the `@`.

For every domain (the part after the `@`) of the valid emails, report the number of signups.

Return `domain` and `signups`, sorted by signups from highest to lowest and then by domain.

## Tables

**Signups**

| Column | Type |
|---|---|
| id (PK) | int |
| email | varchar |

## Example 1

**Input**

**Signups**

| id | email |
|---|---|
| 1 |  Asha@Gmail.com  |
| 2 | ravi@gmail.com |
| 3 | neha@@yahoo.com |
| 4 | @outlook.com |
| 5 | karan@outlook.com |
| 6 | tina@localhost |
| 7 | OM@YAHOO.COM |

**Expected output**

**Result**

| domain | signups |
|---|---|
| gmail.com | 2 |
| outlook.com | 1 |
| yahoo.com | 1 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

TRIM and LOWER clean the text.

</details>

<details><summary>Hint 2</summary>

LENGTH(e) - LENGTH(REPLACE(e, '@', '')) counts the @ signs.

</details>

<details><summary>Hint 3</summary>

INSTR finds the position of @ and SUBSTR cuts the domain.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

