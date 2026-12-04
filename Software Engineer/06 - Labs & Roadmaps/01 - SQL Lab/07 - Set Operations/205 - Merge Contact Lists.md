# Merge Contact Lists

*SQL Lab › Set Operations* · Difficulty: **Hard** · Full Access · Problem #205

Source: https://algorithmxlr8.io/solve-sql/merge-contact-lists

## Task

`CRM` and `Event` are two contact lists. Emails were typed differently, so compare them after removing spaces at both ends and making them lowercase. Emails in CRM are unique after cleaning.

Merge both lists so that each cleaned email appears once. Use the name from CRM when the email is in CRM. Otherwise use the name from Event, and if the email appears several times in Event, use the name of the smallest entry_id.

Return `email` (cleaned) and `name`, sorted by email.

## Tables

**CRM**

| Column | Type |
|---|---|
| contact_id (PK) | int |
| name | varchar |
| email | varchar |

**Event**

| Column | Type |
|---|---|
| entry_id (PK) | int |
| name | varchar |
| email | varchar |

## Example 1

**Input**

**CRM**

| contact_id | name | email |
|---|---|---|
| 1 | Asha Rao | asha@mail.in |
| 2 | Bilal Khan | Bilal@Mail.in |

**Event**

| entry_id | name | email |
|---|---|---|
| 1 | Asha R |  ASHA@mail.in |
| 2 | Charu | charu@mail.in |
| 3 | Charu S | CHARU@mail.in  |
| 4 | Dev | dev@mail.in |

**Expected output**

**Result**

| email | name |
|---|---|
| asha@mail.in | Asha Rao |
| bilal@mail.in | Bilal Khan |
| charu@mail.in | Charu |
| dev@mail.in | Dev |

Row order matters: **yes**

## Hints

<details><summary>Hint 1</summary>

Clean both lists first in CTEs.

</details>

<details><summary>Hint 2</summary>

Take all CRM contacts, then add the Event contacts whose email is not in CRM, one per email.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

