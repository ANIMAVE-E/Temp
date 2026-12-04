# Trip Cancellation Rate

*SQL Lab › Advanced Interview Problems* · Difficulty: **Hard** · Full Access · Problem #351

Source: https://algorithmxlr8.io/solve-sql/trip-cancellation-rate

## Task

The `Trips` table stores every ride request with its client, driver, status and request date. The `Users` table stores whether each client or driver is banned.

The cancellation rate of a day is the number of cancelled requests divided by the total number of requests on that day, counting only requests where both the client and the driver are not banned. A request is cancelled when its status is `cancelled_by_driver` or `cancelled_by_client`.

Report the cancellation rate, rounded to 2 decimal places, for each day from 2024-10-01 to 2024-10-03 that has at least one request with unbanned users.

Return `day` and `cancellation_rate`. The rows can be in any order.

## Tables

**Trips**

| Column | Type |
|---|---|
| id (PK) | int |
| client_id | int |
| driver_id | int |
| city_id | int |
| status | varchar |
| request_at | date |

- status is one of completed, cancelled_by_driver or cancelled_by_client.

**Users**

| Column | Type |
|---|---|
| users_id (PK) | int |
| banned | varchar |
| role | varchar |

- banned is Yes or No. role is client or driver.

## Example 1

**Input**

**Trips**

| id | client_id | driver_id | city_id | status | request_at |
|---|---|---|---|---|---|
| 1 | 1 | 10 | 1 | completed | 2024-10-01 |
| 2 | 2 | 11 | 1 | cancelled_by_driver | 2024-10-01 |
| 3 | 3 | 12 | 6 | completed | 2024-10-01 |
| 4 | 4 | 13 | 6 | cancelled_by_client | 2024-10-01 |
| 5 | 1 | 10 | 1 | completed | 2024-10-02 |
| 6 | 2 | 11 | 6 | completed | 2024-10-02 |
| 7 | 3 | 12 | 6 | completed | 2024-10-02 |
| 8 | 2 | 12 | 12 | completed | 2024-10-03 |
| 9 | 3 | 10 | 12 | completed | 2024-10-03 |
| 10 | 4 | 13 | 12 | cancelled_by_driver | 2024-10-03 |

**Users**

| users_id | banned | role |
|---|---|---|
| 1 | No | client |
| 2 | Yes | client |
| 3 | No | client |
| 4 | No | client |
| 10 | No | driver |
| 11 | No | driver |
| 12 | No | driver |
| 13 | No | driver |

**Expected output**

**Result**

| day | cancellation_rate |
|---|---|
| 2024-10-01 | 0.33 |
| 2024-10-02 | 0 |
| 2024-10-03 | 0.5 |

Row order matters: **no**

## Hints

<details><summary>Hint 1</summary>

Join Users twice, once for the client and once for the driver.

</details>

<details><summary>Hint 2</summary>

Multiply by 1.0 before dividing to avoid integer division.

</details>

## Starter query

```sql
-- Write your SQLite query below
```

