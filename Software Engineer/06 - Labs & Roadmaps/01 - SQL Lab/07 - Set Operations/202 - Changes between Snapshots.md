# Changes between Snapshots

*SQL Lab › Set Operations* · Difficulty: **Hard** · Full Access · Problem #202

Source: https://algorithmxlr8.io/solve-sql/changes-between-snapshots

## Task

`Yesterday` and `Today` store a shop's price list on two days.

Compare them. A product is `added` when it is only in Today, `removed` when it is only in Yesterday, and `updated` when its price changed. Products with no change are not reported. old_price is NULL for added products and new_price is NULL for removed ones.

Return `product`, `change`, `old_price` and `new_price`, sorted by product.

## Tables

**Yesterday**

| Column | Type |
|---|---|
| product (PK) | varchar |
| price | int |

**Today**

| Column | Type |
|---|---|
| product (PK) | varchar |
| price | int |

## Example 1

**Input**

**Yesterday**

| product | price |
|---|---|
| Rice | 50 |
| Oil | 120 |
| Salt | 20 |
| Tea | 300 |

**Today**

| product | price |
|---|---|
| Rice | 50 |
| Oil | 130 |
| Tea | 280 |
| Ghee | 600 |

**Expected output**

**Result**

| product | change | old_price | new_price |
|---|---|---|---|
| Ghee | added | NULL | 600 |
| Oil | updated | 120 | 130 |
| Salt | removed | 20 | NULL |
| Tea | updated | 300 | 280 |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Build the three kinds of change as three separate queries.

</details>

<details><summary>Hint 2</summary>

Stack them with UNION ALL and sort once at the end.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

