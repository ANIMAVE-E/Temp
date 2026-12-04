# Transform

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Data Manipulation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/transform

Picture a leaderboard app for a running club. It does not just show you the average finish time for your age group somewhere off in a settings page. It prints your own time right next to your age group's average on your own personal results screen every single time you finish a race. Getting that average onto your row without losing your row without turning the whole leaderboard into a two line summary table is exactly the job transform does in pandas.

![Transform](../images/transform/1785442415544-555993993.png)

*The whole lesson in one picture and the whole point of transform.*

---

## 1. Introduction

Back in the Aggregation lesson right after you saw `groupby().agg()` there was a promise left hanging: transform gets a whole lesson to itself later in this module. This is that lesson and the core idea is worth stating plainly before anything else. An aggregation collapses each group down to one value. A transform returns a value for every single original row. That means the output of transform is always the exact same shape as the input you started with never a smaller summarized table. Say that rule to yourself a few times because it is the one thing this entire lesson keeps coming back to.

You already know the split apply combine pattern from the GroupBy lesson: split the DataFrame into groups apply a function to each group combine the results back together. Transform uses that exact same split and apply step. The only thing that changes is how the combine step works and that difference is genuinely useful once you see what it unlocks.

- The one rule that separates transform from agg and why the output shape is the whole story.
- The single most common transform pattern: broadcasting a group statistic back onto every row of that group.
- Why transform beats the manual alternative of aggregating and then merging the result back onto the original DataFrame.
- Built in transform functions versus writing your own including group level z score normalization.
- Filling a missing value with a group specific statistic instead of one global number for the whole dataset.
- A worked example computing each order's percentage of its own region's total sales.

---

## 2. Aggregate Collapses Transform Broadcasts

Every example in this lesson uses one small orders table: six orders split across an east region and a west region. It is the same table the Aggregation lesson used for its worked example so you can compare results directly. Take the call you already know from that lesson and just swap the method name. Nothing else about the setup changes and the difference in what comes back is dramatic.

```python
import pandas as pd

df = pd.DataFrame({
    'region': ['east', 'west', 'east', 'west', 'east', 'west'],
    'quantity': [10, 25, 15, 40, 20, 30],
    'amount': [599.0, 1450.0, 850.0, 2100.0, 1120.0, 1780.0],
})
```

```python
df.groupby('region')['amount'].sum()
# region
# east    2569.0
# west    5330.0
# Name: amount, dtype: float64      -> two rows, one per region

df.groupby('region')['amount'].transform('sum')
# 0    2569.0
# 1    5330.0
# 2    2569.0
# 3    5330.0
# 4    2569.0
# 5    5330.0
# Name: amount, dtype: float64      -> six rows, one per ORIGINAL row
```

![Aggregate Collapses Transform Broadcasts](../images/transform/1785442415545-623637208.png)

*Same call same grouping completely different output length.*

> **The one line test**
> 
> If you are ever unsure whether you need agg or transform ask one question. Should my output have fewer rows than my input or exactly the same number of rows as my input. Fewer rows means agg. The exact same number of rows means transform. That is the entire decision every single time.

---

### 2.1 One row per group vs one row per original row

Look closely at that transform output above. The east total 2569.0 does not show up once. It shows up three times once for every row in the original DataFrame that happened to be an east row. The west total shows up three times too for the same reason. Transform is not inventing new rows or shrinking anything it is computing one number per group and then repeating that number down every row that belongs to that group.

```python
len(df)
# 6

len(df.groupby('region')['amount'].transform('sum'))
# 6, always, no matter what function you pass in
```

---

### 2.2 Same shape in same shape out

This is the property that makes transform so useful in practice. Because the result always matches your original DataFrame row for row you can assign it straight into a brand new column with a plain equals sign. No merging no joining no worrying about whether the row order matches up. It already does because transform builds its result using your original index the entire time.

![Same shape in same shape out](../images/transform/1785442415546-750729659.png)

*Same shape in same shape out every time no exceptions.*

---

## 3. The Most Common Transform Pattern: Broadcasting a Group Stat onto Every Row

Here is the pattern you will reach for constantly once transform clicks. Compute some statistic for each group a mean a total a standard deviation whatever fits your question and then broadcast that statistic back onto every row of that group. Once it is sitting right there on every row you can compare each individual row against its own group's number directly that is a genuinely common piece of feature engineering.

```python
df['pct_of_region_avg'] = df['amount'] / df.groupby('region')['amount'].transform('mean')
print(df['pct_of_region_avg'].round(2).tolist())
# [0.7, 0.82, 0.99, 1.18, 1.31, 1.0]

# every row now carries its own amount divided by its region's average amount,
# computed in a single assignment
```

Read that line slowly. `df.groupby('region')['amount'].transform('mean')` gives you a column the same length as `df` holding each row's region average. Dividing `df['amount']` by that column row by row tells you instantly whether a given order was above or below its own region's typical order. A value of 1.18 means that order was eighteen percent above its region's average. A value of 0.7 means it was thirty percent below. You get that answer for every single row in one line with no separate summary table involved at all.

![The Most Common Transform Pattern: Broadcasting a Group Stat onto Every Row](../images/transform/1785442415546-724650967.png)

*Compute once per group then copy the result onto every row in that group.*

> **Transform keeps your original row order intact**
> 
> You never need to worry about rows getting shuffled or realigned. transform returns its result using the exact same index as your original DataFrame in the exact same row order that is exactly why you can assign it straight into a new column with nothing extra in between.

---

## 4. Transform vs the Aggregate Then Merge Alternative

Before transform existed in your toolkit broadcasting a group stat back onto every row meant a two step dance: aggregate the group stat into its own small table then merge that small table back onto the original DataFrame using the group column as the join key. It works. It is also more code and it opens the door to a handful of mistakes that transform simply cannot make.

---

### 4.1 The manual two step version

Here is that manual approach written out in full computing the same region average sales as above.

```python
region_means = df.groupby('region')['amount'].agg('mean').reset_index()
region_means = region_means.rename(columns={'amount': 'region_avg'})

df = df.merge(region_means, on='region', how='left')
# now df has a new region_avg column, but it took a groupby, an agg,
# a reset_index, a rename, and a merge to get there
```

Every one of those steps is a place a small mistake can creep in. Forget the rename and you end up with two columns both called amount that pandas will rename to amount_x and amount_y behind your back. Spell the key column differently on the two sides (region versus Region) and the merge stops with a KeyError. The nastiest mistake is the quiet one. If the key values themselves differ (say 'east' in one table and 'East' in the other) the merge raises nothing and simply fills region_avg with NaN for every unmatched row. And if the right side ever has the same key twice the merge duplicates your rows.

![The manual two step version](../images/transform/1785442415547-594244466.png)

*More steps more places for something to quietly go wrong.*

---

### 4.2 What transform buys you

Now compare that entire block above to the transform version that does the identical job in a single line.

```python
df['region_avg'] = df.groupby('region')['amount'].transform('mean')
# one line, no reset_index, no rename, no merge, no join key to get wrong
```

Transform does the broadcast for you internally. It never leaves your original index so there is no join key to mismatch and no risk of accidentally duplicating rows the way an unclean merge sometimes can. It is less code to write less code to read later and less code that can break.

| Aspect | Aggregate then merge | transform |
|---|---|---|
| Steps required | groupby agg reset_index rename merge | groupby transform |
| Join key needed | Yes must match exactly on both sides | No uses the original index automatically |
| Risk of duplicate rows | Possible if the join key is not unique | Not possible row count never changes |
| Lines of code | Four to five lines typically | One line |

> **The merge alternative has a trap transform does not**
> 
> If the key column on either side of a merge is not unique or you forget reset_index on the aggregated side merge can silently duplicate rows or throw a confusing length mismatch. transform can never do that because it never leaves the original index in the first place there is nothing to join.

---

## 5. Built in Transform Functions vs a Custom Function

Just like `agg` transform accepts a plain string name for the common statistics and it also accepts any function you write yourself including a lambda. The string path is fast and vectorized. The custom function path is what you reach for once a plain built in name cannot express what you are computing.

- mean computes the group's average and broadcasts it onto every row in that group.
- sum computes the group's total and broadcasts it the same way.
- std computes the group's standard deviation.
- count counts the non missing values in the group.
- rank ranks each row within its own group instead of across the whole DataFrame.
- cumsum gives a running total within each group in row order.

![Built in Transform Functions vs a Custom Function](../images/transform/1785442415547-349010047.png)

*Two ways in the string path for common stats the function path for anything custom.*

---

### 5.1 Built in names passed as strings

For anything that already has a name pandas recognizes just pass the string. This is the fast path and it covers a surprising amount of real feature engineering work on its own.

```python
df['region_total'] = df.groupby('region')['amount'].transform('sum')
df['region_std'] = df.groupby('region')['amount'].transform('std')
df['region_rank'] = df.groupby('region')['amount'].transform('rank')
# three new columns, each one built in one short line, no lambda in sight
```

---

### 5.2 A custom function for group level z score normalization

Sometimes what you need is not a single named statistic it is a small formula. A common one is the z score subtract the mean and divide by the standard deviation except you want it computed separately within each group rather than across the whole dataset. A lambda handles that cleanly.

```python
df['amount_zscore'] = df.groupby('region')['amount'].transform(
    lambda x: (x - x.mean()) / x.std()
)
# each order's amount is now expressed in standard deviations away from
# its OWN region's mean, not the overall dataset mean
```

Pay attention to what that lambda receives and what it returns. It receives `x` the entire Series of amounts for one group at a time exactly like a custom aggregation function would. A custom aggregation function has to collapse that Series down to one number. A custom transform function like this one returns a Series of the same length as the group with one z score per row. pandas then lines those values up with the original rows by index. If your function returns a single number instead pandas broadcasts that number onto every row of the group just like transform('mean') does. What you must not do is return a Series of some other length (say only the first row) because the rows it leaves out end up as NaN.

![A custom function for group level z score normalization](../images/transform/1785442415548-187699073.png)

*Subtract the group mean divide by the group standard deviation one z score per row.*

> **You will see this exact pattern again**
> 
> This lambda subtract the mean divide by the standard deviation is the entire idea behind the z score (also called standardization). The Data Standardization lesson in the next module covers it in full including when you would normalize a column globally instead of per group. For now just notice that transform is what makes the per group version possible in the first place.

---

## 6. Filling Missing Values with a Group Specific Statistic

Back in the Handling Missing Values lesson you filled a missing age with `df['age'].fillna(df['age'].median())` one single number computed across the entire dataset and stuffed into every gap no matter which department that person actually worked in. It works but it throws away information you already have sitting right there in the data. If engineering skews younger than the company as a whole filling a missing engineering age with the company wide median quietly drags that estimate in the wrong direction.

Transform fixes this cleanly. Instead of one global fill value you compute the fill value separately within each group so a missing engineering age gets filled with engineering's own average age and a missing sales age gets filled with sales' own average age. The small staff table below has one missing age in each department so you can see the two fills land differently.

```python
staff = pd.DataFrame({
    'department': ['engineering', 'engineering', 'engineering', 'sales', 'sales', 'sales'],
    'age': [26, None, 30, 41, 45, None],
})

staff['age'] = staff.groupby('department')['age'].transform(lambda x: x.fillna(x.mean()))
print(staff)
#     department   age
# 0  engineering  26.0
# 1  engineering  28.0
# 2  engineering  30.0
# 3        sales  41.0
# 4        sales  45.0
# 5        sales  43.0

# the missing engineering age is filled with engineering's own mean (28)
# the missing sales age is filled with sales' own mean (43)
```

Walk through what that lambda actually does. For each department `x` is that department's age Series missing values included. `x.mean()` ignores those missing values automatically and computes that department's own average. `x.fillna(...)` then fills only the gaps inside that same department's Series with that department specific number. Every other department is completely untouched by what happens here because transform runs this function once per group independently.

![Filling Missing Values with a Group Specific Statistic](../images/transform/1785442415806-561432469.png)

*A smarter fill value computed from the same group the missing row actually belongs to.*

> **A group that is entirely missing stays missing**
> 
> If every single row in one department has a missing age that department's mean is also NaN so the transform fills the gap with NaN too nothing actually changes for that group. You would want a second more general fillna afterward as a fallback for that edge case.

---

## 7. Worked Example: Percentage of Region Total Sales

Time to put this on real numbers using the same six orders from the start of this lesson (the Aggregation lesson's worked example used them too) so you can compare the two outputs directly and see the shape difference with your own eyes instead of just reading about it.

---

### 7.1 Setting up the data

```python
import pandas as pd

df = pd.DataFrame({
    'region': ['east', 'west', 'east', 'west', 'east', 'west'],
    'quantity': [10, 25, 15, 40, 20, 30],
    'amount': [599.0, 1450.0, 850.0, 2100.0, 1120.0, 1780.0],
})
```

First the plain aggregate version exactly the kind of summary the earlier lesson built. One row per region nothing more.

```python
df.groupby('region')['amount'].sum()
# region
# east    2569.0
# west    5330.0
# Name: amount, dtype: float64
```

---

### 7.2 Comparing the two outputs side by side

Now the transform version. Instead of collapsing down to two rows it stays at six rows and adds a new column showing what percentage of its own region's total each individual order represents.

```python
df['region_total'] = df.groupby('region')['amount'].transform('sum')
df['pct_of_region_total'] = (df['amount'] / df['region_total'] * 100).round(2)
print(df[['region', 'amount', 'region_total', 'pct_of_region_total']])
#   region  amount  region_total  pct_of_region_total
# 0   east   599.0        2569.0                23.32
# 1   west  1450.0        5330.0                27.20
# 2   east   850.0        2569.0                33.09
# 3   west  2100.0        5330.0                39.40
# 4   east  1120.0        2569.0                43.60
# 5   west  1780.0        5330.0                33.40
```

![Comparing the two outputs side by side](../images/transform/1785442415808-153641891.png)

*The exact same broadcasting pattern from earlier applied to a real worked example.*

Look at what actually landed in the DataFrame. The first row an east order worth 599.0 sits next to a region_total of 2569.0 and its pct_of_region_total works out to 23.32. That single east order made up just over twenty three percent of everything east sold across these six orders.

| region | amount | region_total | pct_of_region_total |
|---|---|---|---|
| east | 599.0 | 2569.0 | 23.32 |
| west | 1450.0 | 5330.0 | 27.20 |
| east | 850.0 | 2569.0 | 33.09 |
| west | 2100.0 | 5330.0 | 39.40 |
| east | 1120.0 | 2569.0 | 43.60 |
| west | 1780.0 | 5330.0 | 33.40 |

> **A good sanity check**
> 
> Group the finished column by region and sum it. Each region's percentages should add up to almost exactly 100 allowing for tiny rounding differences. If they do not something in your transform call is misaligned.

![Comparing the two outputs side by side](../images/transform/1785442415809-846421056.png)

*Same starting data same grouping column two completely different shaped results.*

That is the entire lesson sitting in one small example. `agg` took six rows down to two a clean summary table for a report. `transform` kept all six rows and handed every single one of them a number they did not have before ready to sort by filter on or feed straight into a model as a feature. Same data same groupby two very different jobs.

---

## 8. Recap

![Recap](../images/transform/1785442415809-207207417.png)

*The whole pattern in one small diagram: group transform broadcast.*

- Aggregation collapses each group down to one value. Transform returns a value for every original row so its output is always the same shape as its input.
- The single most useful transform pattern is computing a group level statistic and broadcasting it back onto every row of that group.
- That broadcast lets you compare each individual row against its own group's average total or standard deviation directly.
- The manual alternative agg followed by a merge back onto the original DataFrame takes more code and carries real risks like mismatched join keys or duplicated rows. Transform avoids all of that in one call.
- Transform accepts built in string names like mean sum std and rank for the fast common case.
- A custom function or lambda passed to transform should return either one value per row of the group (same length as the group) or a single number that pandas broadcasts onto every row of that group.
- Filling a missing value with a group specific statistic like a department's own average age is almost always smarter than filling every gap with one dataset wide number.
- When a whole group is missing entirely a group specific fill leaves that group's gaps as NaN so keep a global fallback fillna ready for that edge case.

