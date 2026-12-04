# Delete a Category Tree

*SQL Lab › Data Modification* · Difficulty: **Hard** · Full Access · Problem #329

Source: https://algorithmxlr8.io/solve-sql/delete-a-category-tree

## Task

Categories form a tree through `parent_id`.

Delete the category named `Electronics`, every category below it at any depth, and every product in those categories. If there is no such category, nothing changes.

After your statements run, we read the tables with the check query shown below and compare the result with the expected table.

## Tables

**Categories**

| Column | Type |
|---|---|
| category_id (PK) | int |
| name | varchar |
| parent_id | int |

- parent_id is NULL for top level categories.
- Category names are unique.

**Products**

| Column | Type |
|---|---|
| product_id (PK) | int |
| name | varchar |
| category_id | int |

## Example 1

**Input**

**Categories**

| category_id | name | parent_id |
|---|---|---|
| 1 | Electronics | NULL |
| 2 | Phones | 1 |
| 3 | Laptops | 1 |
| 4 | Gaming Laptops | 3 |
| 5 | Books | NULL |
| 6 | Comics | 5 |

**Products**

| product_id | name | category_id |
|---|---|---|
| 1 | Phone X | 2 |
| 2 | Laptop A | 3 |
| 3 | Laptop G | 4 |
| 4 | Novel | 5 |
| 5 | Comic | 6 |
| 6 | USB Cable | 1 |

**Expected output**

**Result**

| kind | id | name |
|---|---|---|
| category | 5 | Books |
| category | 6 | Comics |
| product | 4 | Novel |
| product | 5 | Comic |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

A recursive CTE collects the category and all of its descendants.

</details>

<details><summary>Hint 2</summary>

Delete the products first, while the categories still exist.

</details>

## Starter query

```sql
-- Write your SQLite statements below
```

### checkQuery

SELECT 'category' AS kind, category_id AS id, name FROM Categories UNION ALL SELECT 'product', product_id, name FROM Products ORDER BY kind, id;

