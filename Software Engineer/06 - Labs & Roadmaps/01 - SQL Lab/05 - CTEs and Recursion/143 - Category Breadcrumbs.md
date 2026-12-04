# Category Breadcrumbs

*SQL Lab › CTEs and Recursion* · Difficulty: **Hard** · Full Access · Problem #143

Source: https://algorithmxlr8.io/solve-sql/category-breadcrumbs

## Task

The `Categories` table stores a category tree. Top categories have a NULL parent.

Build the breadcrumb of every category: the names from its top category down to itself, joined with ` > ` (a space, a greater than sign and a space).

Return `category_id` and `path`, sorted by path.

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

| category_id | path |
|---|---|
| 5 | Books |
| 6 | Books > Fiction |
| 1 | Electronics |
| 4 | Electronics > Laptops |
| 7 | Electronics > Laptops > Gaming Laptops |
| 2 | Electronics > Phones |
| 3 | Electronics > Phones > Android |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Carry the path built so far in the recursive rows.

</details>

<details><summary>Hint 2</summary>

|| joins text in SQLite.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

