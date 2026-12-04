# Initials

*SQL Lab › Strings* · Difficulty: **Medium** · Full Access · Problem #228

Source: https://algorithmxlr8.io/solve-sql/initials

## Task

The `People` table stores full names made of a first name and a last name separated by one space. Names can be in any case.

Show each person's initials as two capital letters, each followed by a dot, for example `asha rao` becomes `A.R.`.

Return `person_id` and `initials`, sorted by person_id.

## Tables

**People**

| Column | Type |
|---|---|
| person_id (PK) | int |
| full_name | varchar |

## Example 1

**Input**

**People**

| person_id | full_name |
|---|---|
| 1 | asha rao |
| 2 | Bilal Khan |
| 3 | charu Sharma |

**Expected output**

**Result**

| person_id | initials |
|---|---|
| 1 | A.R. |
| 2 | B.K. |
| 3 | C.S. |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

The second initial is the character right after the space.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

