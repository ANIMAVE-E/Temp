# Sorting

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Pandas Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/sorting

Once you can filter a DataFrame down to the rows you care about the next natural question is what order to look at them in. Maybe you want the highest spending customers first or a leaderboard ranked by score or your rows back in their original chronological order after some earlier operation scrambled everything. Sorting is how you answer all of that and pandas gives you a genuinely small toolkit that covers almost every real situation.

![Sorting](../images/sorting/1785442119874-319436671.png)

*The single most common sorting call you will write in both directions.*

This lesson uses small DataFrames built right in the code so every example runs on its own and every printed output you see is the real output. Watch the index labels on the left of each result. Sorting moves whole rows so each row keeps its original label and that tells you exactly where it came from.

---

## 1. Sorting by One Column

`sort_values()` sorts your DataFrame's rows by the values in one column. Ascending order is the default. Pass `ascending=False` to flip it.

```python
import pandas as pd

df = pd.DataFrame({
    "order_id": [101, 102, 103, 104, 105],
    "customer": ["Asha", "Ravi", "Meera", "Kunal", "Divya"],
    "total": [1250.0, 499.0, 3200.0, 899.0, 2100.0],
})

print(df.sort_values("total"))
#    order_id customer   total
# 1       102     Ravi   499.0
# 3       104    Kunal   899.0
# 0       101     Asha  1250.0
# 4       105    Divya  2100.0
# 2       103    Meera  3200.0
print(df.sort_values("total", ascending=False))
#    order_id customer   total
# 2       103    Meera  3200.0
# 4       105    Divya  2100.0
# 0       101     Asha  1250.0
# 3       104    Kunal   899.0
# 1       102     Ravi   499.0
```

Look at the index column on the left. After sorting it reads 1 3 0 4 2 because every row carried its original label along with it. That is useful when you want to trace a row back to the original data. It is annoying when you want a clean 0 1 2 numbering for display or for saving to a file. Pass `ignore_index=True` to get a fresh index in one step.

```python
print(df.sort_values("total", ascending=False, ignore_index=True))
#    order_id customer   total
# 0       103    Meera  3200.0
# 1       105    Divya  2100.0
# 2       101     Asha  1250.0
# 3       104    Kunal   899.0
# 4       102     Ravi   499.0
```

Like almost every pandas method `sort_values()` returns a new DataFrame. The original `df` is unchanged until you assign the result back to a variable.

---

## 2. Sorting by Multiple Columns

Pass a list of column names instead of a single one and the first column becomes the primary sort key. Any ties in the first column get broken by the second column and so on down the list.

```python
staff = pd.DataFrame({
    "name": ["Asha", "Rohit", "Meera", "Karan", "Divya", "Imran"],
    "department": ["Sales", "Engineering", "Engineering", "Sales", "Engineering", "Sales"],
    "salary": [68000, 81000, 72000, 65000, 77000, 68000],
})

print(staff.sort_values(["department", "salary"]))
#     name   department  salary
# 2  Meera  Engineering   72000
# 4  Divya  Engineering   77000
# 1  Rohit  Engineering   81000
# 3  Karan        Sales   65000
# 0   Asha        Sales   68000
# 5  Imran        Sales   68000
```

![Sorting by Multiple Columns](../images/sorting/1785442119875-18336046.png)

*Rows land grouped by department first then ordered by salary inside each group.*

All three Engineering rows come first because E comes before S. Inside each department the salaries climb from lowest to highest. The department column decides the groups and the salary column decides the order inside each group.

---

### 2.1 A Different Direction Per Column

You are not stuck with the same ascending or descending direction for every column in a multi column sort. Pass a matching list of booleans to `ascending` one entry per sort column.

```python
print(staff.sort_values(["department", "salary"], ascending=[True, False]))
#     name   department  salary
# 1  Rohit  Engineering   81000
# 4  Divya  Engineering   77000
# 2  Meera  Engineering   72000
# 0   Asha        Sales   68000
# 5  Imran        Sales   68000
# 3  Karan        Sales   65000
```

![A Different Direction Per Column](../images/sorting/1785442119876-927334275.png)

*Alphabetical departments but highest earners first within each one.*

---

### 2.2 Ties and Stable Sorting

Asha and Imran both earn 68000 in Sales. In both results above Asha stays ahead of Imran because she came first in the original data. A sort that keeps tied rows in their original order is called **stable**. Multi column sorts in pandas are stable. A single column sort uses quicksort by default which is not guaranteed to be stable. If the original order of tied rows matters to you pass `kind="stable"` or add a tie breaking column to the sort list.

> **Why stability matters in practice**
> 
> Say your data is already in time order and you sort by city. With a stable sort each city's rows stay in time order. With an unstable sort they can come out shuffled and a report that looked right yesterday can look different today for no visible reason.

---

## 3. Sorting by the Index Instead

`sort_index()` sorts rows by their index labels rather than by any column's values. This comes up after operations that leave your rows in a scrambled order or when you specifically want a date indexed DataFrame back in chronological order. With `axis=1` it sorts the column labels instead which is a quick way to put columns in alphabetical order.

```python
sales = pd.DataFrame(
    {"units": [175, 120, 210, 98]},
    index=pd.to_datetime(["2026-01-04", "2026-01-01", "2026-01-03", "2026-01-02"]),
)

print(sales.sort_index())
#             units
# 2026-01-01    120
# 2026-01-02     98
# 2026-01-03    210
# 2026-01-04    175
print(staff[["salary", "name", "department"]].sort_index(axis=1).columns.tolist())
# ['department', 'name', 'salary']
```

![Sorting by the Index Instead](../images/sorting/1785442119876-811367833.png)

*Useful after a groupby or a filter leaves your index in a different order than you expect.*

Time series work depends on this. Rolling averages and shifting values by one day both assume rows are in time order so `sort_index()` is often the first line after loading dated data. You will see this again in the Time Series module.

---

## 4. Where Missing Values Land

NaN does not sort the way you might expect from a normal comparison since it is not really comparable to anything. pandas puts missing values at the end by default and here is the part that surprises people: they stay at the end even when you sort in descending order. The `na_position` parameter lets you move them to the start instead.

```python
import numpy as np

orders = pd.DataFrame({
    "customer": ["Asha", "Ravi", "Meera", "Kunal"],
    "total": [1250.0, np.nan, 3200.0, 899.0],
})

print(orders.sort_values("total", ascending=False))
#   customer   total
# 2    Meera  3200.0
# 0     Asha  1250.0
# 3    Kunal   899.0
# 1     Ravi     NaN
print(orders.sort_values("total", na_position="first"))
#   customer   total
# 1     Ravi     NaN
# 3    Kunal   899.0
# 0     Asha  1250.0
# 2    Meera  3200.0
```

![Where Missing Values Land](../images/sorting/1785442119877-219334301.png)

*Without setting this explicitly NaN placement can surprise you.*

> **NaN position does not follow the sort direction**
> 
> `na_position` defaults to `"last"` for both `sort_values()` and `sort_index()` and flipping `ascending` does not move the NaN rows. If a report must show missing values first for review set `na_position="first"` explicitly.

---

## 5. Custom Order with the key Parameter

Text sorts by character codes and every uppercase letter comes before every lowercase letter. So a column of city names typed with mixed case sorts in an order no person would choose. The `key` parameter fixes this. It takes a function that receives the column as a Series and returns the values pandas should sort by while the displayed values stay unchanged.

```python
cities = pd.DataFrame({"city": ["pune", "Delhi", "agra", "Mumbai"], "orders": [40, 75, 12, 90]})

print(cities.sort_values("city")["city"].tolist())
# ['Delhi', 'Mumbai', 'agra', 'pune']
print(cities.sort_values("city", key=lambda s: s.str.lower())["city"].tolist())
# ['agra', 'Delhi', 'Mumbai', 'pune']

size_order = {"S": 0, "M": 1, "L": 2, "XL": 3}
shirts = pd.DataFrame({"size": ["L", "S", "XL", "M", "S"], "stock": [12, 30, 4, 25, 18]})
print(shirts.sort_values("size", key=lambda s: s.map(size_order)))
#   size  stock
# 1    S     30
# 4    S     18
# 3    M     25
# 0    L     12
# 2   XL      4
```

The second example is a pattern you will use a lot. Clothing sizes priority levels and weekday names have a natural order that is neither alphabetical nor numeric. Map each value to a number inside `key` and pandas sorts by that number. Notice the two S rows also kept their original order which is the stable tie behaviour from section 2.2. Another way to get the same result is to convert the column to an ordered categorical type which you will meet in the Encoding Categories lesson.

---

## 6. inplace Is Generally Discouraged

Like most pandas methods `sort_values()` and `sort_index()` accept an `inplace=True` option that mutates the DataFrame directly instead of returning a new one. Modern pandas usage prefers reassigning the result. It keeps your code easier to trace and lets you chain several steps together. `inplace=True` also does not save memory in most cases because pandas usually builds a new sorted copy behind the scenes anyway.

```python
df = df.sort_values("total")
print(df["order_id"].tolist())
# [102, 104, 101, 105, 103]
```

---

## 7. Top N and Bottom N with nlargest and nsmallest

If all you actually want is the top or bottom few rows by some column sorting the entire DataFrame just to slice off the first few rows wastes work. `nlargest()` and `nsmallest()` get you there directly.

```python
print(df.nlargest(2, "total"))
#    order_id customer   total
# 2       103    Meera  3200.0
# 4       105    Divya  2100.0
print(df.nsmallest(2, "total"))
#    order_id customer  total
# 1       102     Ravi  499.0
# 3       104    Kunal  899.0
```

![Top N and Bottom N with nlargest and nsmallest](../images/sorting/1785442119877-467302621.png)

*Skips sorting the millions of rows you were never going to look at anyway.*

![Top N and Bottom N with nlargest and nsmallest](../images/sorting/1785442119878-970107760.png)

*Same idea opposite direction.*

When there are ties at the cut off `nlargest()` keeps the first one it saw by default. Pass `keep="all"` to keep every tied row even if that returns more than n rows. This matters for things like prize lists where two people with the same score should both make it.

```python
scores = pd.Series([90, 85, 90, 70], index=["Asha", "Ravi", "Meera", "Kunal"])
print(scores.nlargest(1).index.tolist())
# ['Asha']
print(scores.nlargest(1, keep="all").index.tolist())
# ['Asha', 'Meera']
```

![Top N and Bottom N with nlargest and nsmallest](../images/sorting/1785442119878-271244501.png)

*On a large DataFrame this difference is not just style it is real wasted work.*

> **Prefer nlargest/nsmallest for top N tasks**
> 
> `sort_values(...).head(5)` works but it sorts every single row first even though you only wanted 5. `nlargest()` and `nsmallest()` are built specifically for this and use a selection algorithm that avoids a full sort. They work only on numeric and datetime columns and they skip NaN values. For text columns use `sort_values().head()`.

---

## 8. Worked Example: Top Orders and a Leaderboard

Finding the five highest value orders is a one liner with nlargest.

```python
import pandas as pd

orders = pd.DataFrame({
    "order_id": [201, 202, 203, 204, 205, 206, 207],
    "customer": ["Asha", "Ravi", "Meera", "Kunal", "Divya", "Imran", "Sneha"],
    "total": [1250.0, 499.0, 3200.0, 899.0, 2100.0, 4100.0, 1750.0],
})

top_orders = orders.nlargest(5, "total")
print(top_orders)
#    order_id customer   total
# 5       206    Imran  4100.0
# 2       203    Meera  3200.0
# 4       205    Divya  2100.0
# 6       207    Sneha  1750.0
# 0       201     Asha  1250.0
```

![Worked Example: Top Orders and a Leaderboard](../images/sorting/1785442119878-717626100.png)

*One call no intermediate sort step.*

A leaderboard is a great example of multi column sorting with mixed directions. Sort by score descending as the primary key and break ties with an earlier submission timestamp ascending so whoever reached the same score first wins the tie. A leaderboard should start at rank 1 so the code resets the index and adds 1.

```python
submissions = pd.DataFrame({
    "user": ["asha", "ravi", "meera", "kunal", "divya"],
    "score": [950, 1200, 1200, 870, 950],
    "submitted_at": pd.to_datetime([
        "2026-03-01 10:05", "2026-03-01 10:20", "2026-03-01 09:58",
        "2026-03-01 10:01", "2026-03-01 09:40",
    ]),
})

leaderboard = submissions.sort_values(
    ["score", "submitted_at"],
    ascending=[False, True],
    ignore_index=True,
)
leaderboard.index = leaderboard.index + 1
print(leaderboard)
#     user  score        submitted_at
# 1  meera   1200 2026-03-01 09:58:00
# 2   ravi   1200 2026-03-01 10:20:00
# 3  divya    950 2026-03-01 09:40:00
# 4   asha    950 2026-03-01 10:05:00
# 5  kunal    870 2026-03-01 10:01:00
```

![Worked Example: Top Orders and a Leaderboard](../images/sorting/1785442119879-889606126.png)

*Highest score wins. If two people tie whoever submitted first wins the tiebreak.*

Meera and Ravi both scored 1200 but Meera submitted at 9:58 and Ravi at 10:20 so Meera takes rank 1. The same rule puts Divya ahead of Asha at 950. This is exactly how coding contest leaderboards break ties and the whole ranking took a single `sort_values()` call.

---

## 9. Recap

- `sort_values()` sorts by one or more column values ascending by default and returns a new DataFrame.
- Rows keep their index labels when sorted. Pass `ignore_index=True` for a fresh 0 to n numbering.
- A list of columns creates a primary key plus tiebreakers each with its own optional direction.
- Multi column sorts are stable. Use `kind="stable"` when tied rows must keep their original order in a single column sort.
- `sort_index()` sorts by row labels instead of column values and `axis=1` sorts the columns.
- NaN goes last by default even in a descending sort. Set `na_position` explicitly when placement matters.
- The `key` parameter gives case insensitive sorting and custom orders like S M L XL.
- Prefer reassigning the result over `inplace=True`.
- `nlargest()` and `nsmallest()` beat `sort_values().head()` for a top N task on numeric columns and `keep="all"` keeps ties.

The next lesson on selecting columns shows how to pick out just the columns you need so that a sorted result shows exactly the fields your report or model needs.

