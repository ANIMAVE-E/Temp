# GroupBy

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Data Manipulation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/groupby

## 1. Introduction

Picture a spreadsheet of orders with a thousand rows one column for region one for the amount spent. Someone asks you: "what is the average order size in each region?" You could write a for loop that checks every row buckets it by region and keeps a running total. It would work. It would also be slow clunky and about ten lines longer than it needs to be. This is exactly the problem `groupby()` was built to solve and it does it in one line.

`df.groupby()` is one of the single most powerful and most used tools in all of pandas. Once it clicks you will reach for it constantly: total sales per product average rating per user count of errors per day max temperature per city. Almost any question that starts with "for each X what is..." is a groupby question.

- A teacher averaging test scores for each class instead of each student.
- A spreadsheet pivot table that totals expenses by category.
- An inbox that groups emails by sender so you see one thread per person not one row per email.
- A sports league table that sums wins and losses for each team across a whole season.

Every one of those examples follows the exact same three step pattern and that pattern is the key to understanding literally everything groupby does. It is called **split-apply-combine** and the whole rest of this lesson is really just that one idea applied over and over in different shapes.

![Introduction](../images/groupby/1785442267410-758526371.png)

*The whole lesson in one picture: split apply combine.*

There is also a real performance reason to prefer groupby over a manual loop. Pandas pushes the grouping and aggregation work down into fast vectorized compiled code instead of looping through rows one at a time in plain Python. On anything beyond a tiny toy dataset that difference is not subtle.

---

## 2. The Split-Apply-Combine Mental Model

Every single groupby call no matter how simple or how complicated it looks breaks down into exactly three steps. Once you can name the three steps for a piece of code you understand what that code does even if you have never seen that exact combination of methods before.

---

### 2.1 Split: Breaking the DataFrame into Groups

The **split** step takes your DataFrame and divides it into smaller pieces one piece per unique value in the column you grouped by. If you group orders by region and there are three regions in the data North South and East pandas quietly builds three separate mini DataFrames behind the scenes one holding every North row one holding every South row one holding every East row.

![Split: Breaking the DataFrame into Groups](../images/groupby/1785442267411-423229073.png)

*Split divides one DataFrame into several smaller ones grouped by region.*

---

### 2.2 Apply: Running a Function on Each Group

The **apply** step runs some function independently on each of those smaller pieces. That function has no idea the other groups even exist. It just sees the rows for North does its job for example computing a mean and hands back one answer for North. Then the exact same function runs again on South completely separately and again on East.

![Apply: Running a Function on Each Group](../images/groupby/1785442267411-80189792.png)

*Apply runs the same function on each group in isolation one group at a time.*

---

### 2.3 Combine: Merging Results Back Together

The **combine** step glues all those separate little answers back into a single object you can actually work with usually a Series or a DataFrame indexed by the group keys. North's mean South's mean and East's mean stop being three isolated numbers floating around and become one tidy result you can print plot or save.

![Combine: Merging Results Back Together](../images/groupby/1785442267411-648853048.png)

*Combine stitches the per group answers back into a single output.*

> **The three steps always happen**
> 
> You almost never see split apply and combine spelled out as three separate lines of code. Pandas hides them behind one chained call like `df.groupby("region")["total"].mean()`. But all three steps are still happening under the hood every single time. When a groupby line confuses you slow down and ask what got split what function got applied and what shape the combined result should be.

---

## 3. Your First GroupBy: Orders by Region

Let's make this concrete with a small orders DataFrame. Seven orders each one tagged with a region a product category a total amount spent and a quantity of items.

```python
import pandas as pd

orders = pd.DataFrame({
    "region":   ["North", "South", "North", "East", "South", "East", "North"],
    "category": ["Electronics", "Clothing", "Clothing", "Electronics", "Electronics", "Clothing", "Electronics"],
    "total":    [250, 80, 120, 300, 150, 60, 400],
    "quantity": [2, 1, 3, 1, 2, 1, 4],
})
print(orders)

#   region     category  total  quantity
# 0  North  Electronics    250         2
# 1  South     Clothing     80         1
# 2  North     Clothing    120         3
# 3   East  Electronics    300         1
# 4  South  Electronics    150         2
# 5   East     Clothing     60         1
# 6  North  Electronics    400         4
```

Now the question: what is the average order total in each region? In plain pandas selecting the column you care about and calling `.mean()` after grouping gets you there in one line.

```python
print(orders.groupby("region")["total"].mean())

# region
# East     180.000000
# North    256.666667
# South    115.000000
# Name: total, dtype: float64
```

Walk through that line using split-apply-combine and it stops feeling like magic. `groupby("region")` splits the seven rows into three groups: East North South. `["total"]` narrows each group down to just the total column. `.mean()` applies the average to each of those three groups independently. Pandas then combines the three averages into the single Series you see printed above with the region names as the index.

![Your First GroupBy: Orders by Region](../images/groupby/1785442267412-224722331.png)

*The exact same three steps applied to a real example.*

---

## 4. What a GroupBy Object Actually Is

Here is something that trips up almost everyone the first time: calling `.groupby()` by itself does not actually compute anything. It hands you back a special somewhat lazy intermediate object not a table of numbers.

```python
grouped = orders.groupby("region")
print(grouped)

# <pandas.api.typing.DataFrameGroupBy object at 0x10acf1490>
```

That printed line is not a bug and it is not useful on its own. It is just Python telling you a `DataFrameGroupBy` object exists somewhere in memory. Pandas has done the **split** step remembered which rows belong to which region and then simply waited. Nothing has been applied or combined yet. The memory address at the end changes every time you run it so yours will look different.

![What a GroupBy Object Actually Is](../images/groupby/1785442267412-892953572.png)

*A GroupBy object sits there split but not yet aggregated until you chain a function onto it.*

> **Printing a raw GroupBy object is a dead end**
> 
> If your groupby code prints something like `<pandas.api.typing.DataFrameGroupBy object at...>` instead of numbers that just means you forgot to chain an aggregation onto it. You need to call something like `.mean()` `.sum()` or `.agg()` on the grouped object to trigger the apply and combine steps and actually get a result back.

You can reuse that same lazy `grouped` object for several different aggregations without repeating the groupby call since the expensive split step already happened once.

```python
print(grouped["total"].sum())

# region
# East     360
# North    770
# South    230
# Name: total, dtype: int64
```

> **A gotcha with non-numeric columns**
> 
> If you call an aggregation on the whole grouped DataFrame instead of picking a column first like `orders.groupby("region").mean()` pandas tries to average every remaining column including text columns such as category. Since pandas 2.0 that raises a TypeError. Very old pandas versions silently dropped the text columns instead which is why older tutorials show it working. Select the column you actually care about first the way the examples above do or pass `numeric_only=True` to keep the result predictable.

---

## 5. Grouping by Multiple Columns

Real questions are often more specific than "per region." What about the average order total for each region and product category combination? Pass a list of column names to `groupby()` instead of a single string and pandas groups by the combination of all of them.

```python
print(orders.groupby(["region", "category"])["total"].mean())

# region  category
# East    Clothing        60.0
#         Electronics    300.0
# North   Clothing       120.0
#         Electronics    325.0
# South   Clothing        80.0
#         Electronics    150.0
# Name: total, dtype: float64
```

The split step now carves the data into one group per unique region and category pair instead of one group per region. The result comes back with a **hierarchical index** sometimes called a MultiIndex: region on the outer level category nested underneath it. Reading it top to bottom every region gets its own block and inside that block every category that appears for that region gets its own row.

![Grouping by Multiple Columns](../images/groupby/1785442267412-566887414.png)

*Grouping by multiple columns produces one group per unique combination shown as a hierarchical result.*

> **Group order is sorted by default**
> 
> groupby sorts the group keys alphabetically or numerically by default that is why East appears before North and South above even though North was the first region in the raw data. Pass `sort=False` if you want pandas to leave the group order alone and use the order each group first appears in the data instead.

---

## 6. Common Built-in Aggregations

Once you have a grouped column pandas gives you a whole set of ready made aggregation methods. They all follow the same shape: split by the group apply this specific function to each group combine into a result.

---

### 6.1 The Common Ones: Mean Sum Count Min Max Std

| Method | What it computes |
|---|---|
| .mean() | The average value in each group. |
| .sum() | The total of all values in each group. |
| .count() | How many non-null values are in each group per column. |
| .min() | The smallest value in each group. |
| .max() | The largest value in each group. |
| .std() | How spread out the values in each group are around the mean. |

`.std()` deserves a plain language explanation since it is less obvious than the rest. A small standard deviation means the values in that group are all bunched close together near the average. A large one means the values are scattered far apart some way above the mean and some way below it.

```python
by_region = orders.groupby("region")["total"]

print(by_region.mean().round(2).tolist())   # [180.0, 256.67, 115.0]
print(by_region.sum().tolist())             # [360, 770, 230]
print(by_region.count().tolist())           # [2, 3, 2]
print(by_region.min().tolist())             # [60, 120, 80]
print(by_region.max().tolist())             # [300, 400, 150]
print(by_region.std().round(2).tolist())    # [169.71, 140.12, 49.5]
```

---

### 6.2 Count vs Size: A Common Point of Confusion

`.count()` and `.size()` sound like they should do the same thing. They do not and mixing them up is one of the most common groupby mistakes.

`.count()` counts **non-null values per column**. If a group has five rows but one of them has a missing value in the column you are counting `.count()` reports four for that group. `.size()` counts **total rows in the group** full stop regardless of whether any values are missing. A group with five rows always reports five for `.size()` nulls or not.

```python
orders_with_nulls = orders.copy()
orders_with_nulls.loc[2, "total"] = None

print(orders_with_nulls.groupby("region")["total"].count())
# region
# East     2
# North    2
# South    2
# Name: total, dtype: int64

print(orders_with_nulls.groupby("region").size())
# region
# East     2
# North    3
# South    2
# dtype: int64
```

Notice North: it still has three rows in the data so `.size()` reports 3. But one of those three rows now has a missing total so `.count()` on the total column reports only 2. East and South are unaffected since neither of them had a null introduced.

|  | count() | size() |
|---|---|---|
| What it counts | Non-null values in one specific column | Every row in the group nulls included |
| Works per column or per group | Per column | Per group as a whole |
| Effect of a missing value | That row is skipped for that column | That row is still counted |

![Count vs Size: A Common Point of Confusion](../images/groupby/1785442267412-664995774.png)

*The classic gotcha: count skips nulls in a column size counts every row in the group regardless.*

> **When to reach for which**
> 
> Use `.size()` when the question is "how many rows landed in this group." Use `.count()` when the question is "how many actual non-missing values does this specific column have in this group." They agree with each other only when there are no missing values at all.

---

## 7. The agg Method: Multiple Aggregations at Once

Calling `.mean()` then `.sum()` then `.count()` as three separate lines works but you end up with three separate results to juggle and if each line repeats the groupby call pandas also redoes the split step every time. `.agg()` lets you ask for several aggregations in a single call and get one combined table back.

---

### 7.1 Applying Several Aggregations to a Column

Pass a list of function names to `.agg()` and pandas applies every one of them to the same column then lines the results up side by side as columns in the output.

```python
print(orders.groupby("region")["total"].agg(["mean", "sum", "count"]))

#               mean  sum  count
# region
# East    180.000000  360      2
# North   256.666667  770      3
# South   115.000000  230      2
```

One split step three functions applied to each group one combined table. That saves you from calling `.mean()` `.sum()` and `.count()` separately and then stitching three Series back together yourself.

![Applying Several Aggregations to a Column](../images/groupby/1785442268180-23897438.png)

*agg with a list runs several functions on the same column in one pass.*

---

### 7.2 Different Aggregations for Different Columns with a Dict

Sometimes different columns need different treatment entirely. You might want the mean of the total column but the sum of the quantity column in the same call. Pass a dictionary to `.agg()` instead of a list mapping each column name to the function you want applied to it.

```python
print(orders.groupby("region").agg({
    "total": "mean",
    "quantity": "sum",
}))

#              total  quantity
# region
# East    180.000000         2
# North   256.666667         9
# South   115.000000         3
```

The split step is the same as always. The apply step is now different per column: the total column gets averaged the quantity column gets summed. Pandas combines both into one result table matched up by region.

![Different Aggregations for Different Columns with a Dict](../images/groupby/1785442268181-303775058.png)

*agg with a dict lets each column get its own aggregation function.*

> **Naming your output columns**
> 
> You can also pass keyword arguments to `.agg()` like `avg_total=("total", "mean")` to control exactly what the resulting columns get named instead of inheriting the raw function name. This is called named aggregation and it becomes especially handy once you are computing several statistics at once that the worked example later in this lesson uses.

---

## 8. Iterating Over Groups Directly

Every so often what you need to do to each group does not fit neatly into a single aggregation function. Maybe you need to print a custom report for every region or run several unrelated checks on each group's rows. For that you can loop over a GroupBy object directly. Each step of the loop hands you the group's key and that group's own little DataFrame.

```python
for region_name, group_df in orders.groupby("region"):
    print(region_name)
    print(group_df)
    print()
```

Inside the loop `group_df` is a completely normal DataFrame containing only the rows for that one region so you can do anything with it that you would do with any other DataFrame. If you just want one specific group without looping through all of them `.get_group()` gets you straight there.

```python
print(orders.groupby("region").get_group("North"))

#   region     category  total  quantity
# 0  North  Electronics    250         2
# 2  North     Clothing    120         3
# 6  North  Electronics    400         4
```

> **Treat the loop as an escape hatch not a default**
> 
> Looping over groups feels familiar if you are used to writing regular Python loops but it throws away most of the speed benefit that made groupby worth using in the first place. Built in aggregations through `.agg()` run in fast compiled code and are almost always the better fit. The `.apply()` method you will meet two lessons from now is more flexible but it also calls Python once per group so do not expect it to be much faster than a loop. Reach for a plain loop only when the logic genuinely does not reduce to an aggregation.

---

## 9. Keeping the Group Column with as_index=False

By default groupby turns whatever column you grouped by into the **index** of the result not a regular column anymore.

```python
result = orders.groupby("region")["total"].mean()
print(result.index)
# Index(['East', 'North', 'South'], dtype='str', name='region')
# region is now the index of this Series, not a normal column
```

Most of the time that is fine. But sometimes you want the result to look and behave like an ordinary flat DataFrame afterward for example before merging it with another table or feeding it into a plotting function that expects a plain column. Pass `as_index=False` to `groupby()` and the group column stays a regular column instead with a fresh default integer index put in its place.

```python
print(orders.groupby("region", as_index=False)["total"].mean())

#    region       total
# 0    East  180.000000
# 1   North  256.666667
# 2   South  115.000000
```

![Keeping the Group Column with as_index=False](../images/groupby/1785442268182-843415571.png)

*as_index False keeps the grouping column as ordinary data instead of promoting it to the index.*

> **Why this actually matters**
> 
> A grouped column trapped in the index cannot be selected with `df["region"]` the normal way and it will not show up as a column if you try to merge filter or plot the result like a regular table. `as_index=False` sidesteps all of that by keeping everything as plain columns from the start. `.reset_index()` after the fact achieves the same thing if you forgot to pass it up front.

---

## 10. Worked Example: Region and Category Together

Let's put everything from this lesson together in one call: grouping by two columns at once computing several different statistics and keeping the result as a flat easy to read DataFrame.

```python
summary = orders.groupby(["region", "category"], as_index=False).agg(
    avg_total=("total", "mean"),
    total_revenue=("total", "sum"),
    order_count=("total", "count"),
    total_units=("quantity", "sum"),
)
print(summary)
```

Read that line the same way you have been reading every groupby call in this lesson. Split: one group per unique region and category combination. Apply: four different statistics computed independently for each of those groups the average and sum and count of total plus the sum of quantity. Combine: one flat table thanks to `as_index=False` with clearly named columns instead of a raw MultiIndex mess.

| region | category | avg_total | total_revenue | order_count | total_units |
|---|---|---|---|---|---|
| East | Clothing | 60.0 | 60 | 1 | 1 |
| East | Electronics | 300.0 | 300 | 1 | 1 |
| North | Clothing | 120.0 | 120 | 1 | 3 |
| North | Electronics | 325.0 | 650 | 2 | 6 |
| South | Clothing | 80.0 | 80 | 1 | 1 |
| South | Electronics | 150.0 | 150 | 1 | 2 |

Every one of those six rows answers a real business question in one glance: North Electronics is both the busiest combination with two separate orders and the biggest revenue driver with 650 in total sales. That kind of table is exactly what you would hand to someone building a dashboard and it came from a single chained groupby call.

If you skip named aggregation and use the dict form from earlier instead you get a result with multi level columns that you can flatten by joining the level names together yourself.

```python
grouped_stats = orders.groupby(["region", "category"]).agg({"total": ["mean", "sum"]})
grouped_stats.columns = ["_".join(col) for col in grouped_stats.columns]
grouped_stats = grouped_stats.reset_index()
print(grouped_stats.columns.tolist())
# ['region', 'category', 'total_mean', 'total_sum']
```

![Worked Example: Region and Category Together](../images/groupby/1785442268182-740437526.png)

*The full pipeline: split by two columns apply several aggregations combine into one flat table.*

---

## 11. Quick Recap

- Every groupby call is split apply combine whether you see those three words in the code or not.
- A GroupBy object by itself is lazy and uncomputed. Chain an aggregation like .mean() or .sum() onto it to actually get a result.
- Pass a list of columns to groupby() to group by a combination of values that produces a hierarchical result.
- count() counts non-null values per column. size() counts every row in the group nulls included. They only agree when there is no missing data.
- agg() lets you run several aggregations at once either a list applied to one column or a dict applied differently across several columns.
- A for loop over a GroupBy object is a real escape hatch for custom logic but built in aggregations through agg() are almost always the faster cleaner choice.
- as_index=False keeps the grouping columns as regular data instead of turning them into the index that matters when you want a flat DataFrame afterward.

| You want to... | Use this |
|---|---|
| Get one aggregation on one column | groupby(col)[value_col].mean() |
| Get several aggregations at once | groupby(col).agg(["mean", "sum", "count"]) |
| Apply different functions to different columns | groupby(col).agg({"a": "mean", "b": "sum"}) |
| Keep the grouping column as regular data | groupby(col, as_index=False) |
| Run fully custom logic per group | a for loop over groupby or .get_group() |

groupby is the tool you will use more than almost anything else in pandas once you start working with real messy multi column data. Get comfortable with split-apply-combine as your mental model and every variation you run into after this such as agg apply and transform will feel like a small twist on something you already understand rather than a brand new thing to memorize.

