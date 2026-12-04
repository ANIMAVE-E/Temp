# Import Newsletter Subscribers

*SQL Lab › Data Modification* · Difficulty: **Medium** · Full Access · Problem #316

Source: https://algorithmxlr8.io/solve-sql/import-newsletter-subscribers

## Task

The `Imports` table holds emails from a sign-up sheet. Add them to `Subscribers`, where every email is stored in lowercase and is unique.

Compare emails in lowercase. An email that is already subscribed, or appears more than once in Imports, is added only once. Let SQLite choose the id of new rows.

After your statement runs, we read the table with the check query shown below and compare it with the expected table.

## Tables

**Subscribers**

| Column | Type |
|---|---|
| id (PK) | int |
| email | varchar |

- email is UNIQUE.

**Imports**

| Column | Type |
|---|---|
| email | varchar |

## Example 1

**Input**

**Subscribers**

| id | email |
|---|---|
| 1 | asha@mail.in |
| 2 | bilal@mail.in |

**Imports**

| email |
|---|
| Asha@Mail.in |
| charu@mail.in |
| CHARU@mail.in |
| dev@mail.in |

**Expected output**

**Result**

| email |
|---|
| asha@mail.in |
| bilal@mail.in |
| charu@mail.in |
| dev@mail.in |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

INSERT OR IGNORE skips rows that would break the UNIQUE constraint.

</details>

<details><summary>Hint 2</summary>

Lowercase the emails before inserting.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT email FROM Subscribers ORDER BY email;

