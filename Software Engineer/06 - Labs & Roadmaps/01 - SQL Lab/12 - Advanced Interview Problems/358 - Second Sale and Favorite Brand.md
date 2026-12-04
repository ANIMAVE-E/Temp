# Second Sale and Favorite Brand

*SQL Lab › Advanced Interview Problems* · Difficulty: **Hard** · Full Access · Problem #358

Source: https://algorithmxlr8.io/solve-sql/second-sale-favorite-brand

## Task

Every user can also sell items. For each user, look at the second item they sold, by order date. Report `yes` if that item's brand is the user's favorite brand, and `no` otherwise, including users who sold fewer than two items.

Return `seller_id` and `second_item_fav_brand` for every user, sorted by seller_id.

## Tables

**Users**

| Column | Type |
|---|---|
| user_id (PK) | int |
| join_date | date |
| favorite_brand | varchar |

**Orders**

| Column | Type |
|---|---|
| order_id (PK) | int |
| order_date | date |
| item_id | int |
| buyer_id | int |
| seller_id | int |

- A seller never sells twice on the same date.

**Items**

| Column | Type |
|---|---|
| item_id (PK) | int |
| item_brand | varchar |

## Example 1

**Input**

**Users**

| user_id | join_date | favorite_brand |
|---|---|---|
| 1 | 2023-01-01 | Zen |
| 2 | 2023-02-09 | Nova |
| 3 | 2023-01-19 | Lumo |
| 4 | 2023-05-21 | Vexa |

**Orders**

| order_id | order_date | item_id | buyer_id | seller_id |
|---|---|---|---|---|
| 1 | 2024-08-01 | 4 | 1 | 2 |
| 2 | 2024-08-02 | 2 | 1 | 3 |
| 3 | 2024-08-03 | 3 | 2 | 3 |
| 4 | 2024-08-04 | 1 | 4 | 2 |
| 5 | 2024-08-04 | 1 | 3 | 4 |
| 6 | 2024-08-05 | 2 | 2 | 4 |

**Items**

| item_id | item_brand |
|---|---|
| 1 | Nova |
| 2 | Zen |
| 3 | Lumo |
| 4 | Vexa |

**Expected output**

**Result**

| seller_id | second_item_fav_brand |
|---|---|
| 1 | no |
| 2 | yes |
| 3 | yes |
| 4 | no |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Number each seller's sales by date with ROW_NUMBER().

</details>

<details><summary>Hint 2</summary>

LEFT JOIN the second sale and its item to every user, so users without one still appear with no.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

