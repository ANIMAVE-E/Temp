# Books with Author Names

*SQL Lab › Joins* · Difficulty: **Easy** · Full Access · Problem #66

Source: https://algorithmxlr8.io/solve-sql/books-with-author-names

## Task

The `Books` table stores books with the id of their author. The author id can be NULL, or it can point to an author that is not in the `Authors` table.

List every book with its author's name. When the author is missing or unknown, show the text `Unknown`.

Return `title` and `author`. The rows can be in any order.

## Tables

**Authors**

| Column | Type |
|---|---|
| author_id (PK) | int |
| name | varchar |

**Books**

| Column | Type |
|---|---|
| book_id (PK) | int |
| title | varchar |
| author_id | int |

- author_id can be NULL.

## Example 1

**Input**

**Authors**

| author_id | name |
|---|---|
| 1 | R K Narayan |
| 2 | Ruskin Bond |

**Books**

| book_id | title | author_id |
|---|---|---|
| 1 | Malgudi Days | 1 |
| 2 | The Blue Umbrella | 2 |
| 3 | Lost Notes | NULL |
| 4 | Old Letters | 9 |

**Expected output**

**Result**

| title | author |
|---|---|
| Malgudi Days | R K Narayan |
| The Blue Umbrella | Ruskin Bond |
| Lost Notes | Unknown |
| Old Letters | Unknown |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

LEFT JOIN keeps every book.

</details>

<details><summary>Hint 2</summary>

COALESCE replaces the missing name.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

