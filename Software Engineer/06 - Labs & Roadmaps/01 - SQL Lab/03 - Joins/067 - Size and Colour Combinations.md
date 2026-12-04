# Size and Colour Combinations

*SQL Lab › Joins* · Difficulty: **Easy** · Full Access · Problem #67

Source: https://algorithmxlr8.io/solve-sql/size-and-colour-combinations

## Task

A T-shirt brand stores its sizes in `Sizes` and its colours in `Colours`.

List every possible size and colour combination.

Return `size` and `colour`, sorted by size and then by colour.

## Tables

**Sizes**

| Column | Type |
|---|---|
| size (PK) | varchar |

**Colours**

| Column | Type |
|---|---|
| colour (PK) | varchar |

## Example 1

**Input**

**Sizes**

| size |
|---|
| M |
| L |
| S |

**Colours**

| colour |
|---|
| Red |
| Black |

**Expected output**

**Result**

| size | colour |
|---|---|
| L | Black |
| L | Red |
| M | Black |
| M | Red |
| S | Black |
| S | Red |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

CROSS JOIN pairs every row of one table with every row of the other.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

