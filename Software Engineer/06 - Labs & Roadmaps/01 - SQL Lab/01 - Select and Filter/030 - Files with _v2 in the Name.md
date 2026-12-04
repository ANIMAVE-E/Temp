# Files with _v2 in the Name

*SQL Lab › Select and Filter* · Difficulty: **Hard** · Full Access · Problem #30

Source: https://algorithmxlr8.io/solve-sql/files-with-v2-in-name

## Task

The `Files` table stores file names. All names are in lowercase.

Find the files whose name contains the exact text `_v2`, that is an underscore followed by v2.

Return `file_id` and `name`, sorted by file_id.

## Tables

**Files**

| Column | Type |
|---|---|
| file_id (PK) | int |
| name | varchar |

## Example 1

**Input**

**Files**

| file_id | name |
|---|---|
| 1 | report_v2.pdf |
| 2 | reportxv2.pdf |
| 3 | final_v20.pdf |
| 4 | v2.txt |
| 5 | notes-v2.doc |

**Expected output**

**Result**

| file_id | name |
|---|---|
| 1 | report_v2.pdf |
| 3 | final_v20.pdf |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

In LIKE, _ matches any single character, so '%_v2%' also matches xv2.

</details>

<details><summary>Hint 2</summary>

Use INSTR, or LIKE with an ESCAPE character.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

