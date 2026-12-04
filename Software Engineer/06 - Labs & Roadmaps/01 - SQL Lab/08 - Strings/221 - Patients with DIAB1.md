# Patients with DIAB1

*SQL Lab › Strings* · Difficulty: **Medium** · Full Access · Problem #221

Source: https://algorithmxlr8.io/solve-sql/patients-with-diabetes-code

## Task

The `Patients` table stores each patient's conditions as codes separated by single spaces. The list can be empty.

The code for type 1 diabetes always starts with `DIAB1`. Find the patients who have it. A code only counts when `DIAB1` is at the start of one of the codes.

Return `patient_id`, `patient_name` and `conditions`. The rows can be in any order.

## Tables

**Patients**

| Column | Type |
|---|---|
| patient_id (PK) | int |
| patient_name | varchar |
| conditions | varchar |

## Example 1

**Input**

**Patients**

| patient_id | patient_name | conditions |
|---|---|---|
| 1 | Daniel | YFEV COUGH |
| 2 | Alka |  |
| 3 | Bhavin | DIAB100 MYOP |
| 4 | Gauri | ACNE DIAB100 |
| 5 | Amit | DIAB201 |

**Expected output**

**Result**

| patient_id | patient_name | conditions |
|---|---|---|
| 3 | Bhavin | DIAB100 MYOP |
| 4 | Gauri | ACNE DIAB100 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

The code is either the first one in the list or comes right after a space.

</details>

<details><summary>Hint 2</summary>

`LIKE '%DIAB1%'` alone also matches codes like XDIAB1.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

