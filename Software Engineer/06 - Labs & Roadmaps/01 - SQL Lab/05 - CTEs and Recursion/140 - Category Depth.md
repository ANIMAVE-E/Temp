# Category Depth

*SQL Lab › CTEs and Recursion* · Difficulty: **Medium** · Full Access · Problem #140

Source: https://algorithmxlr8.io/solve-sql/category-depth

## Task

The `Categories` table stores a category tree. Top categories have no parent and are at depth 0. A category directly under a top category is at depth 1, and so on.

Report the depth of every category.

Return `name` and `depth`, sorted by depth and then by name.

## Tables

**Categories**

| Column | Type |
|---|---|
| category_id (PK) | int |
| name | varchar |
| parent_id | int |

- parent_id is NULL for top categories. There are no cycles.

## Example 1

**Input**

**Categories**

| category_id | name | parent_id |
|---|---|---|
| 1 | Electronics | NULL |
| 2 | Phones | 1 |
| 3 | Android | 2 |
| 4 | Laptops | 1 |
| 5 | Books | NULL |
| 6 | Fiction | 5 |
| 7 | Gaming Laptops | 4 |

**Expected output**

**Result**

| name | depth |
|---|---|
| Books | 0 |
| Electronics | 0 |
| Fiction | 1 |
| Laptops | 1 |
| Phones | 1 |
| Android | 2 |
| Gaming Laptops | 2 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Start with the categories that have no parent.

</details>

<details><summary>Hint 2</summary>

Each step adds the children of the rows already found.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

