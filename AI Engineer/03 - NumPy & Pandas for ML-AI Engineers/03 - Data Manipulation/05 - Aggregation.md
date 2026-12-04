# Aggregation

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Data Manipulation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/aggregation

Think about your bank app for a second. It does not show you every single transaction from the last year the moment you open it. It shows you one number at the top: your current balance. That number is the end result of thousands of individual deposits and withdrawals all collapsed down into a single value you can actually use. That collapsing taking a pile of numbers and boiling them down to one representative value is exactly what aggregation means in pandas.

![Aggregation](../images/aggregation/1785442270734-114721327.png)

*This is the entire idea behind every aggregation function.*

---

## 1. Introduction

An aggregation function takes many values and returns one value. sum adds everything up. mean finds the average. count tells you how many values there are. min and max grab the extremes. std tells you how spread out the numbers are. You have probably already used a basic aggregation without even thinking about it calling something like df.groupby('region')['sales'].sum() to get a quick per group total. This lesson goes much deeper than that one line.

- Aggregating an entire DataFrame with no grouping at all for a fast overall summary.
- Running several aggregations at once with a list.
- Applying different aggregations to different columns with a dict.
- Naming your result columns clearly instead of living with pandas messy defaults.
- Writing your own aggregation function when the built in options are not enough.
- The real difference between aggregation and transform.

---

## 2. Aggregating a Whole DataFrame Without Grouping

Aggregation does not require a groupby at all. Sometimes you just want a quick overall summary of an entire DataFrame before you even think about splitting it into groups. How many rows total. What is the average price across everything. What is the maximum quantity ever ordered. For that you call the aggregation directly on the whole DataFrame. Every example in this lesson uses the same small orders table below so you can run each block and compare your output. price is the price per unit and amount is quantity times price for that order.

```python
import pandas as pd

df = pd.DataFrame({
    'region': ['east', 'west', 'east', 'west', 'east', 'west'],
    'quantity': [10, 25, 15, 40, 20, 30],
    'price': [60.0, 58.0, 56.0, 52.5, 56.0, 59.0],
})
df['amount'] = df['quantity'] * df['price']
print(df)
#   region  quantity  price  amount
# 0   east        10   60.0   600.0
# 1   west        25   58.0  1450.0
# 2   east        15   56.0   840.0
# 3   west        40   52.5  2100.0
# 4   east        20   56.0  1120.0
# 5   west        30   59.0  1770.0

numbers = df[['quantity', 'price', 'amount']]
print(numbers.sum())
# quantity     140.0
# price        341.5
# amount      7880.0
# dtype: float64

print(numbers.agg('sum'))
# identical result, same values
```

Pandas applies the function to every column separately and hands you back a Series one entry per column. It does not add quantity and price together into one grand total. It treats every column on its own. That is why the example selects the three number columns first. The next note shows what happens to the text column region if you do not.

![Aggregating a Whole DataFrame Without Grouping](../images/aggregation/1785442270735-134316915.png)

*A fast overall summary before you even think about grouping anything.*

---

### 2.1 The Dedicated Method and agg Do the Same Thing

df.sum() and df.agg('sum') give you the exact same output. When you pass a string name like 'sum' to .agg() pandas simply calls the matching method for you. So the dedicated methods like .sum() .mean() and .count() are the quick shortcuts and .agg() is the general purpose entry point. It is the one that unlocks everything else in this lesson: multiple functions at once per column functions and custom functions all through that same single method.

```python
print(numbers.mean())
print(numbers.agg('mean'))
# quantity      23.333333
# price         56.916667
# amount      1313.333333
# dtype: float64
# same output both times, mean is just a string name agg understands
```

> **Non numeric columns get skipped or complained about**
> 
> Call df.sum() on the whole table including the text column region and pandas 3 glues the strings together so you get eastwesteastwesteastwest in the result. Call df.mean() on it and you get a TypeError because text cannot be averaged. When you are aggregating a mixed DataFrame select the numeric columns you actually want first or pass numeric_only=True.

---

## 3. Multiple Aggregations at Once with a List

Calling .sum() gives you one number per column. But often you want several statistics side by side in one shot the mean the standard deviation the minimum and the maximum without writing four separate lines. Pass a list of aggregation names to .agg() and pandas builds you a small summary table in a single call.

```python
print(numbers.agg(['mean', 'std', 'min', 'max']))
#        quantity      price       amount
# mean  23.333333  56.916667  1313.333333
# std   10.801234   2.691034   568.565446
# min   10.000000  52.500000   600.000000
# max   40.000000  60.000000  2100.000000
```

Notice the shape here. Each aggregation name becomes a row each original column stays a column and every cell is that statistic computed on that column. It is basically describe() except you get to choose exactly which statistics show up instead of the fixed default set.

![Multiple Aggregations at Once with a List](../images/aggregation/1785442270735-944783307.png)

*One call several statistics one small table back.*

---

### 3.1 The Same List Trick on a Single Series

The exact same list syntax works on a single column too. Instead of a small table with columns down the side you get back a Series indexed by the aggregation name that is handy when you only care about one field.

```python
print(df['price'].agg(['mean', 'std', 'min', 'max']))
# mean    56.916667
# std      2.691034
# min     52.500000
# max     60.000000
# Name: price, dtype: float64
```

---

## 4. Different Aggregations for Different Columns Using a Dict

Here is the real power move. Most of the time you do not want the same statistic applied to every column you want quantity summed and price averaged in the same call because summing a price column does not mean anything useful. A dict lets you say exactly that: which column gets which function.

```python
print(df.agg({'quantity': 'sum', 'price': 'mean'}))
# quantity    140.000000
# price        56.916667
# dtype: float64
```

Each key in the dict is a column name each value is the aggregation you want applied to just that column. Pandas runs sum only on quantity and mean only on price then hands both results back together. This works exactly the same way after a groupby too that is where you will use it constantly.

```python
print(df.groupby('region').agg({'quantity': 'sum', 'price': 'mean'}))
#         quantity      price
# region
# east          45  57.333333
# west          95  56.500000
```

![Different Aggregations for Different Columns Using a Dict](../images/aggregation/1785442270735-894953276.png)

*Different columns different functions one dict one call.*

> **Every key needs to be a real column**
> 
> If you misspell a column name inside the dict or reference a column that was already dropped earlier in your pipeline agg raises a KeyError immediately. It will not silently ignore a typo for you.

---

### 4.1 Multiple Aggregations Per Column in the Same Dict

You are not limited to one function per column either. Make any dict value a list instead of a single string and that column gets every aggregation in the list.

```python
print(df.agg({
    'quantity': ['sum', 'mean'],
    'price': ['mean', 'max'],
}))
#         quantity      price
# sum   140.000000        NaN
# mean   23.333333  56.916667
# max          NaN  60.000000
```

![Multiple Aggregations Per Column in the Same Dict](../images/aggregation/1785442270736-128739501.png)

*One column several functions all listed together.*

Notice the NaN cells. Without a groupby each function becomes a row so quantity has no max value and price has no sum value because you never asked for them. This is genuinely useful but it is also exactly where the next problem shows up. After a groupby as soon as one column gets more than one function pandas has to invent some way to label all those results and its default choice is not pretty.

---

## 5. The Messy Default: Multi-Level Column Names

The moment you give a column more than one aggregation whether through a dict or after a groupby pandas cannot just call the result column price anymore since there are now two price results. Its solution is a MultiIndex column header a two level label like price mean stacked on top of price max.

```python
summary = df.groupby('region').agg({'price': ['mean', 'max']})
print(summary.columns)
# MultiIndex([('price', 'mean'),
#             ('price',  'max')],
#            )
```

![The Messy Default: Multi-Level Column Names](../images/aggregation/1785442270736-795217640.png)

*This two level header is the default pandas gives you and it trips up almost everyone at first.*

Try to grab one of those columns the normal way and you will hit a wall. summary['price'] gives you back a whole mini DataFrame with both mean and max still inside it not the single Series you probably expected. You need the full tuple summary[('price', 'mean')] or you need to flatten the columns yourself first.

```python
summary.columns = ['_'.join(col) for col in summary.columns]
print(summary.columns.tolist())
# ['price_mean', 'price_max']

print(summary['price_mean'])  # works as a normal Series lookup
# region
# east    57.333333
# west    56.500000
# Name: price_mean, dtype: float64
```

> **The multi level header is the single most common beginner trap here**
> 
> New pandas users almost always hit this the first time they combine a dict of aggregations with more than one function on the same column. The fix above works but there is a cleaner way to avoid the mess entirely from the start that is exactly what the next section covers.

---

## 6. Named Aggregation: Clean Readable Column Names

Named aggregation lets you decide the output column name yourself right there in the same call instead of accepting whatever pandas invents. After a groupby pass keyword arguments where the name you choose becomes the column and the value is a tuple of the source column plus the function to apply to it.

```python
report = df.groupby('region').agg(
    total_sales=('amount', 'sum'),
    avg_order=('amount', 'mean'),
)
print(report)
#         total_sales    avg_order
# region
# east         2560.0   853.333333
# west         5320.0  1773.333333
```

Read that syntax left to right. total_sales is the name you want in the output. The tuple amount sum tells pandas exactly which column to read from and which function to run on it. No MultiIndex no tuple lookups no renaming step afterward. The column is called total_sales because you said so.

![Named Aggregation: Clean Readable Column Names](../images/aggregation/1785442270736-52449214.png)

*Same idea as before just with column names you actually chose yourself.*

> **This is worth the extra typing**
> 
> Named aggregation takes a few more characters to write than the dict shortcut but the column names it produces are immediately readable by anyone who opens the result later including future you. In a report or a dashboard total_sales beats a MultiIndex tuple every single time.

---

### 6.1 Combining Several Named Aggregates Across Columns

Named aggregation really shines once you start pulling statistics from several different source columns into one clean result all in a single agg call.

```python
print(df.groupby('region').agg(
    total_sales=('amount', 'sum'),
    avg_order=('amount', 'mean'),
    order_count=('amount', 'count'),
    total_units=('quantity', 'sum'),
))
#         total_sales    avg_order  order_count  total_units
# region
# east         2560.0   853.333333            3           45
# west         5320.0  1773.333333            3           95
```

Four different results three of them pulled from amount and one from quantity and every single column in the output has a name that tells you exactly what it means without opening the documentation.

---

## 7. Writing a Custom Aggregation Function

Sometimes none of the built in options do what you actually need. Maybe you want the range of a column the biggest value minus the smallest one and pandas does not ship a function called range. In that case you just write a normal Python function and hand it straight to agg.

```python
def value_range(s):
    return s.max() - s.min()

print(df['price'].agg(value_range))
# 7.5
```

Your function receives the whole column as a Series and has to return exactly one value. It works everywhere the built in names work too inside a list inside a dict and inside named aggregation.

```python
print(df.groupby('region').agg(
    price_range=('price', value_range),
))
#         price_range
# region
# east            4.0
# west            6.5
```

For something this small you can also skip the def entirely and reach for a lambda.

```python
print(df['price'].agg(lambda s: s.max() - s.min()))
# 7.5
```

![Writing a Custom Aggregation Function](../images/aggregation/1785442270736-569331925.png)

*When none of the built in names do what you need you just write the function yourself.*

> **The function must return a single value**
> 
> If your custom function returns a Series or an array instead of one scalar agg either raises an error or gives you a confusing result. Sum average count whatever it is boil it down to one number. If you find yourself wanting to return one value for every row instead you are not writing an aggregation anymore you are writing a transform that is the topic of the next section.

---

## 8. Aggregation Versus Transform

This is worth calling out clearly because the two get mixed up constantly. An aggregation always collapses a group down to a single value. If you group ten rows and aggregate you get one row back. A transform does the opposite job it computes something using the whole group but hands you back a value for every original row so your output stays exactly the same length as your input.

```python
print(df.groupby('region')['amount'].sum())
# region
# east    2560.0
# west    5320.0
# Name: amount, dtype: float64

print(df.groupby('region')['amount'].transform('sum'))
# 0    2560.0
# 1    5320.0
# 2    2560.0
# 3    5320.0
# 4    2560.0
# 5    5320.0
# Name: amount, dtype: float64
# one row per ORIGINAL row, the group total repeated on each of them
```

![Aggregation Versus Transform](../images/aggregation/1785442270736-159526432.png)

*Same starting point two very different shaped results.*

| Aspect | Aggregation | Transform |
|---|---|---|
| Output length | One row per group | One row per original row |
| Typical use | Building a summary table | Attaching a group stat back onto every row |
| Example call | groupby.agg sum | groupby.transform sum |
| What it enables | Rank regions by total sales | Compute each row's percent of its group total |

You will get the full picture including exactly when to reach for transform instead of aggregation in its own dedicated lesson later in this module three lessons after this one. For now just remember the one line test: does your output need to be shorter than your input? That is aggregation. Does it need to stay the same length as your input? That is transform.

---

## 9. Worked Example: Building a Sales Summary Report

Put all of this together on something that looks like real data. Here is the same orders table as before written out again so this block runs on its own. You need a clean per region report for a Monday morning meeting.

```python
import pandas as pd

df = pd.DataFrame({
    'region': ['east', 'west', 'east', 'west', 'east', 'west'],
    'quantity': [10, 25, 15, 40, 20, 30],
    'price': [60.0, 58.0, 56.0, 52.5, 56.0, 59.0],
})
df['amount'] = df['quantity'] * df['price']
```

The goal is one readable row per region: total revenue the average order size how many orders came in the biggest and smallest single order and total units moved. Named aggregation handles the entire thing in one call.

```python
report = df.groupby('region').agg(
    total_sales=('amount', 'sum'),
    avg_order=('amount', 'mean'),
    order_count=('amount', 'count'),
    max_order=('amount', 'max'),
    min_order=('amount', 'min'),
    total_units=('quantity', 'sum'),
).round(2).reset_index()

print(report.to_string())
```

round(2) keeps the money columns from spilling into a dozen decimal places and reset_index() pulls region back out as a normal column instead of leaving it as the index that matters if you are about to export this straight to a CSV for someone else to open. to_string() prints every column even when the table is wider than your terminal. A plain print would hide the middle columns behind three dots.

![Worked Example: Building a Sales Summary Report](../images/aggregation/1785442270737-700689678.png)

*The full pipeline behind the worked example below.*

| region | total_sales | avg_order | order_count | max_order | min_order | total_units |
|---|---|---|---|---|---|---|
| east | 2560.0 | 853.33 | 3 | 1120.0 | 600.0 | 45 |
| west | 5320.0 | 1773.33 | 3 | 2100.0 | 1450.0 | 95 |

Every column name tells you exactly what it holds there is no MultiIndex to flatten and the whole report came from one agg call instead of six separate lines glued together afterward. That is the entire point of learning aggregation properly instead of just memorizing df.sum().

![Worked Example: Building a Sales Summary Report](../images/aggregation/1785442271191-357437581.png)

*Six clearly named statistics all produced from a single agg call.*

---

## 10. Recap

- An aggregation collapses many values down to one summary number: sum mean count min max and more.
- You do not need a groupby at all to aggregate. df.agg('sum') or df.sum() summarizes a whole DataFrame in one line.
- Pass a list to agg for several statistics at once producing a small summary table.
- Pass a dict to apply different aggregations to different columns in a single call the real power move.
- Combining multiple functions on one column produces messy multi level column names by default.
- Named aggregation name equals a tuple of column and function sidesteps that mess with clean readable output columns.
- Write your own function and hand it to agg whenever the built in options fall short as long as it returns a single value.
- Aggregation returns one row per group. Transform covered in its own lesson later returns one row per original row.

