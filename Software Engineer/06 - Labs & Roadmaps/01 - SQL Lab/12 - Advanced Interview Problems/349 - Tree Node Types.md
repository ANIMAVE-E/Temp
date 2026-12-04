# Tree Node Types

*SQL Lab › Advanced Interview Problems* · Difficulty: **Medium** · Full Access · Problem #349

Source: https://algorithmxlr8.io/solve-sql/tree-node-types

## Task

Each row of `Tree` is a node with its parent `p_id`. Label every node:

- `Root` when it has no parent
- `Inner` when it has a parent and at least one child
- `Leaf` when it has a parent and no children

Return `id` and `type`, sorted by id.

## Tables

**Tree**

| Column | Type |
|---|---|
| id (PK) | int |
| p_id | int |

- p_id is NULL for the root.

## Example 1

**Input**

**Tree**

| id | p_id |
|---|---|
| 1 | NULL |
| 2 | 1 |
| 3 | 1 |
| 4 | 2 |
| 5 | 2 |

**Expected output**

**Result**

| id | type |
|---|---|
| 1 | Root |
| 2 | Inner |
| 3 | Leaf |
| 4 | Leaf |
| 5 | Leaf |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

A node has a child when its id appears as some row's p_id.

</details>

<details><summary>Hint 2</summary>

Check Root first, because the root also has children.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

