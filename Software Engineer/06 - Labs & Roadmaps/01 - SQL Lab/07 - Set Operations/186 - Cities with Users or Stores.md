# Cities with Users or Stores

*SQL Lab › Set Operations* · Difficulty: **Easy** · Full Access · Problem #186

Source: https://algorithmxlr8.io/solve-sql/cities-with-users-or-stores

## Task

The `Users` table stores the city of each user and the `Stores` table stores the city of each store.

List every city that has a user or a store, each city once.

Return `city`, sorted alphabetically.

## Tables

**Users**

| Column | Type |
|---|---|
| user_id (PK) | int |
| city | varchar |

**Stores**

| Column | Type |
|---|---|
| store_id (PK) | int |
| city | varchar |

## Example 1

**Input**

**Users**

| user_id | city |
|---|---|
| 1 | Pune |
| 2 | Delhi |
| 3 | Pune |

**Stores**

| store_id | city |
|---|---|
| 1 | Mumbai |
| 2 | Delhi |

**Expected output**

**Result**

| city |
|---|
| Delhi |
| Mumbai |
| Pune |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

UNION combines two results and removes duplicates.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

