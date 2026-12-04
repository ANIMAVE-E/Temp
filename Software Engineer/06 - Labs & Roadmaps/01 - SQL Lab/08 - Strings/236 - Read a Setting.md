# Read a Setting

*SQL Lab › Strings* · Difficulty: **Hard** · Full Access · Problem #236

Source: https://algorithmxlr8.io/solve-sql/read-a-setting

## Task

The `Settings` table stores each user's preferences as `key=value` pairs separated by semicolons, for example `theme=dark;lang=hi;font=14`. Keys can be in any order and a key can be missing. Some keys only end with lang, like `sublang`.

Find the value of the `lang` key for every user, or NULL when the user has no lang key.

Return `user_id` and `lang`, sorted by user_id.

## Tables

**Settings**

| Column | Type |
|---|---|
| user_id (PK) | int |
| prefs | varchar |

## Example 1

**Input**

**Settings**

| user_id | prefs |
|---|---|
| 1 | theme=dark;lang=hi;font=14 |
| 2 | lang=en |
| 3 | theme=light;font=12 |
| 4 | sublang=ta;lang=mr |
| 5 | font=10;lang=kn |

**Expected output**

**Result**

| user_id | lang |
|---|---|
| 1 | hi |
| 2 | en |
| 3 | NULL |
| 4 | mr |
| 5 | kn |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Wrap the text in semicolons so every key starts after ';' and every value ends before ';'.

</details>

<details><summary>Hint 2</summary>

Then search for ';lang=' so sublang does not match.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

