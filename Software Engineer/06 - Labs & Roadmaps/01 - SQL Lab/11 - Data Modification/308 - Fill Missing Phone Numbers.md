# Fill Missing Phone Numbers

*SQL Lab › Data Modification* · Difficulty: **Easy** · Full Access · Problem #308

Source: https://algorithmxlr8.io/solve-sql/fill-missing-phone-numbers

## Task

Some contacts have no phone number. The phone is either NULL or an empty string.

Set the phone of every such contact to `not given`.

After your statement runs, we read the table with the check query shown below and compare it with the expected table.

## Tables

**Contacts**

| Column | Type |
|---|---|
| contact_id (PK) | int |
| name | varchar |
| phone | varchar |

- phone can be NULL or ''.

## Example 1

**Input**

**Contacts**

| contact_id | name | phone |
|---|---|---|
| 1 | Asha | 9876543210 |
| 2 | Bilal | NULL |
| 3 | Charu |  |
| 4 | Dev | 080-2345 |

**Expected output**

**Result**

| contact_id | name | phone |
|---|---|---|
| 1 | Asha | 9876543210 |
| 2 | Bilal | not given |
| 3 | Charu | not given |
| 4 | Dev | 080-2345 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

phone = NULL is never true. Use phone IS NULL.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT contact_id, name, phone FROM Contacts ORDER BY contact_id;

