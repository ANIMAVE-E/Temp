# Concat

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Data Manipulation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/concat

You just learned merge and join pandas tools for combining DataFrames based on matching keys the same way a SQL join looks up a customer id in one table and finds their orders in another. Concat works nothing like that. It does not look at any key column at all. It just glues DataFrames together end to end the same way you would tape two spreadsheets one after another or side by side. If merge and join are about relationships between tables concat is about assembly.

- Combining January February and March sales exports into one full quarter of data.
- Stacking prediction batches that came back from a model in separate chunks.
- Appending freshly scraped rows onto a dataset you already collected yesterday.
- Putting a training split and a validation split back together after you are done inspecting them separately.

> **The core difference from merge and join**
> 
> Merge and join ask a question first: which rows in DataFrame A match which rows in DataFrame B. Concat does not ask anything. You hand it a list of DataFrames and it stacks them in exactly the order you gave it. No matching no lookup just assembly.

![Concat](../images/concat/1785442269794-238421469.png)

*Concat glues DataFrames together. Merge and join match rows on a key. Very different jobs.*

---

## 1. What Concat Actually Does

pd.concat() takes a list of DataFrames and glues them into one. The most common shape you will use looks like pd.concat([df1, df2, df3]). By default it stacks rows on top of each other treating every DataFrame in the list as another chunk of the same table.

| Parameter | Default | What it controls |
|---|---|---|
| objs | required | The list of DataFrames or Series to glue together |
| axis | 0 | Stack rows on top of each other or place columns side by side |
| join | outer | Keep every column from every DataFrame or only the ones they share |
| ignore_index | False | Whether to build a fresh continuous row index or keep the original ones |
| keys | None | Tag every row with a label so you can trace it back to its source DataFrame |

Every one of those parameters matters more than it looks at first glance and getting the defaults wrong is exactly how quiet bugs sneak into a pipeline. The rest of this lesson works through each one with a real example.

```python
import pandas as pd

df1 = pd.DataFrame({'product': ['A', 'B'], 'units_sold': [10, 15]})
df2 = pd.DataFrame({'product': ['C', 'D'], 'units_sold': [8, 20]})

combined = pd.concat([df1, df2])
print(combined)

#   product  units_sold
# 0       A          10
# 1       B          15
# 0       C           8
# 1       D          20
```

> **Order matters matching does not**
> 
> Concat has no idea what your columns mean. It just lines things up by column name or by index depending on the axis. Feed it DataFrames in the wrong order and it will happily glue them together wrong without a single warning.

---

## 2. Two Directions to Glue: Axis 0 and Axis 1

Concat can glue DataFrames in two directions. Axis 0 the default stacks rows on top of each other. Axis 1 places DataFrames side by side lining them up by their shared index instead of stacking rows.

---

### 2.1 Axis 0: Stacking Rows on Top of Each Other

This is the version you will use constantly. Axis 0 treats every DataFrame you pass in as more rows for the same table as long as they share the same columns. Think of taking one spreadsheet then literally continuing to type more rows underneath the last one except the new rows came from a second file.

![Axis 0: Stacking Rows on Top of Each Other](../images/concat/1785442269794-111825533.png)

*Axis 0 the default stacks rows on top of each other.*

```python
import pandas as pd

week1 = pd.DataFrame({'day': ['Mon', 'Tue'], 'visitors': [230, 190]})
week2 = pd.DataFrame({'day': ['Mon', 'Tue'], 'visitors': [255, 210]})

stacked = pd.concat([week1, week2])
print(stacked)
print(stacked.shape)   # 4 rows, 2 columns
```

Four rows came out of two DataFrames that had two rows each because axis 0 is the default and pandas just stacked one on top of the other.

---

### 2.2 Axis 1: Placing DataFrames Side by Side

Axis 1 is a different job entirely. Instead of stacking rows it glues columns together matching them up using the row index each DataFrame already has. This only makes sense when the DataFrames you are combining share the same index meaning row 0 in one really does correspond to row 0 in the other.

![Axis 1: Placing DataFrames Side by Side](../images/concat/1785442269794-868310571.png)

*Axis 1 places DataFrames side by side lining columns up by index.*

```python
import pandas as pd

product_names = pd.DataFrame({'product': ['Widget A', 'Widget B', 'Widget C']})
unit_prices = pd.DataFrame({'unit_price': [10.0, 12.5, 9.0]})

side_by_side = pd.concat([product_names, unit_prices], axis=1)
print(side_by_side)
```

> **Axis 1 trusts the index completely**
> 
> If the two DataFrames do not share the same index axis 1 will still run but it lines rows up by index label not by position and any index that only exists in one DataFrame ends up with NaN in the columns from the other. Reset or align the index first if you are not sure they match.

---

## 3. Worked Example: Stacking Three Months of Sales

Here is the version of concat you will reach for the most: taking several monthly exports that all share the exact same columns and gluing them into one continuous dataset.

![Worked Example: Stacking Three Months of Sales](../images/concat/1785442270132-71405985.png)

*Three monthly DataFrames with identical columns stacked into one.*

```python
import pandas as pd

jan_sales = pd.DataFrame({
    'product': ['Widget A', 'Widget B', 'Widget C'],
    'units_sold': [120, 85, 60],
    'revenue': [1200, 850, 600]
})

feb_sales = pd.DataFrame({
    'product': ['Widget A', 'Widget B', 'Widget C'],
    'units_sold': [140, 90, 75],
    'revenue': [1400, 900, 750]
})

mar_sales = pd.DataFrame({
    'product': ['Widget A', 'Widget B', 'Widget C'],
    'units_sold': [130, 95, 80],
    'revenue': [1300, 950, 800]
})

q1_sales = pd.concat([jan_sales, feb_sales, mar_sales])
print(q1_sales)
```

| product | units_sold | revenue | source month |
|---|---|---|---|
| Widget A | 120 | 1200 | January |
| Widget B | 85 | 850 | January |
| Widget C | 60 | 600 | January |
| Widget A | 140 | 1400 | February |
| Widget B | 90 | 900 | February |
| Widget C | 75 | 750 | February |
| Widget A | 130 | 1300 | March |
| Widget B | 95 | 950 | March |
| Widget C | 80 | 800 | March |

Nine rows three from each month all with the same three columns. That is the whole job concat does here: no lookups no matching just three tables laid end to end into one.

---

## 4. The ignore_index Parameter

There is a catch hiding in that last example and it is one of the most common concat mistakes beginners make.

---

### 4.1 The Repeated Index Gotcha

Look closely at the row index of q1_sales from the example above. jan_sales had rows labeled 0 1 2. feb_sales also had rows labeled 0 1 2. mar_sales too. Concat does not renumber anything by default so the combined DataFrame ends up with the index 0 1 2 0 1 2 0 1 2 three separate rows all sharing the label 0 three more all sharing the label 1 and so on.

![The Repeated Index Gotcha](../images/concat/1785442270134-977517868.png)

*Without ignore_index the row index repeats from each source DataFrame.*

```python
print(q1_sales.index.tolist())
# [0, 1, 2, 0, 1, 2, 0, 1, 2]

print(q1_sales.loc[0])
# returns THREE rows, not one, because the label 0 appears three times
```

> **Why this actually bites people**
> 
> Anything that relies on the index being unique breaks quietly here. q1_sales.loc[0] returns three rows instead of one. Merging this DataFrame with another one on its index can multiply rows in ways you did not expect. The index still works it is just no longer a reliable way to point at a single row.

---

### 4.2 Fixing It with ignore_index True

The fix is one keyword argument. ignore_index=True tells concat to throw away the original index from every source DataFrame and build one fresh continuous index for the combined result.

![Fixing It with ignore_index True](../images/concat/1785442270134-176847669.png)

*With ignore_index True pandas builds one fresh continuous index.*

```python
q1_sales = pd.concat([jan_sales, feb_sales, mar_sales], ignore_index=True)
print(q1_sales.index.tolist())
# [0, 1, 2, 3, 4, 5, 6, 7, 8]
```

This is why you will almost always want ignore_index=True when you are stacking rows with concat. There are rare cases where you want to keep the original index on purpose usually when you plan to use keys instead to track where each row came from that is exactly what section 6 covers. But as a default habit set it to True.

---

## 5. When Columns Do Not Match

So far every example has used DataFrames with identical columns. Real monthly exports are rarely that tidy. One file is missing a column another has an extra one somebody added halfway through the quarter. Concat still runs when this happens and understanding exactly what it does is important.

---

### 5.1 The Default Outer Join Fills Gaps With NaN

By default concat uses join='outer'. That means it keeps the union of every column across all the DataFrames you are combining. Any row that came from a DataFrame missing one of those columns gets NaN in that spot instead.

![The Default Outer Join Fills Gaps With NaN](../images/concat/1785442270135-173989813.png)

*The default outer join keeps every column and fills gaps with NaN.*

```python
import pandas as pd

df_a = pd.DataFrame({'product': ['A', 'B'], 'units_sold': [10, 15]})
df_b = pd.DataFrame({'product': ['C', 'D'], 'units_sold': [8, 20], 'promo_code': ['SPRING', 'SPRING']})

combined = pd.concat([df_a, df_b], ignore_index=True)
print(combined)
#   product  units_sold promo_code
# 0       A          10        NaN
# 1       B          15        NaN
# 2       C           8     SPRING
# 3       D          20     SPRING
```

> **Useful but easy to miss**
> 
> Filling gaps with NaN instead of raising an error is genuinely convenient when you expect the mismatch like a promo code that only applies to certain rows. The problem is when you did not expect it. A typo in a column name like Units_Sold instead of units_sold will not throw an error either. It just quietly creates a second column full of NaN. Always check df.columns after a concat if the source files were not guaranteed to be identical.

---

### 5.2 The join Parameter: Outer Versus Inner

join controls exactly how concat handles that mismatch. outer the default keeps every column from every DataFrame. inner keeps only the columns that are present in all of them dropping the rest entirely.

![The join Parameter: Outer Versus Inner](../images/concat/1785442270135-247012070.png)

*join equals inner drops any column that is not present in every DataFrame.*

| join value | What it keeps | What happens to unmatched columns |
|---|---|---|
| outer the default | The union of all columns from every DataFrame | Filled with NaN wherever a source DataFrame did not have that column |
| inner | Only columns present in every DataFrame being combined | Dropped completely they never appear in the result |

```python
inner_combined = pd.concat([df_a, df_b], join='inner', ignore_index=True)
print(inner_combined)
#   product  units_sold
# 0       A          10
# 1       B          15
# 2       C           8
# 3       D          20
```

Notice promo_code is gone entirely from the inner join result not filled with NaN just gone. Reach for inner when you specifically want a clean DataFrame with no gaps and you are fine losing any column that not every source shares.

---

## 6. Tagging Rows With the keys Parameter

Once you set ignore_index=True you lose any trace of which source DataFrame a given row came from. Most of the time that is fine. Sometimes you need to keep that information around for debugging or for reporting back which month a strange value showed up in. That is what keys is for.

![Tagging Rows With the keys Parameter](../images/concat/1785442270136-793814522.png)

*The keys parameter tags every row with its original DataFrame.*

```python
q1_tagged = pd.concat(
    [jan_sales, feb_sales, mar_sales],
    keys=['jan', 'feb', 'mar']
)
print(q1_tagged.loc['feb'])
#     product  units_sold  revenue
# 0  Widget A         140     1400
# 1  Widget B          90      900
# 2  Widget C          75      750
```

keys builds a hierarchical index sometimes called a MultiIndex where the outer level is whatever label you gave each DataFrame and the inner level is that DataFrame's original row index. You can slice straight into one source with q1_tagged.loc['feb'] or you can keep the whole combined DataFrame and still know exactly where every row came from.

> **You can drop the hierarchy later**
> 
> If you only needed keys temporarily for debugging or for a one time check call q1_tagged.reset_index(level=0).rename(columns={'level_0': 'source_month'}) to turn that outer label into a normal column instead of an index level. Pandas names it level_0 because the keys level has no name. You can skip the rename by naming the levels up front with pd.concat(frames, keys=['jan', 'feb', 'mar'], names=['source_month', 'row']).

---

## 7. Worked Example: Monthly Sales Files With a Missing promo_code Column

Let's put outer join and a real gotcha together in one example. Say only the January sales file has a promo_code column because that is the only month a promotion ran. February and March never had one.

![Worked Example: Monthly Sales Files With a Missing promo_code Column](../images/concat/1785442270136-955539346.png)

*One month has an extra promo_code column so the other months end up with NaN in that column.*

```python
import pandas as pd

jan_sales = pd.DataFrame({
    'product': ['Widget A', 'Widget B', 'Widget C'],
    'units_sold': [120, 85, 60],
    'revenue': [1200, 850, 600],
    'promo_code': ['JAN10', None, 'JAN10']
})

feb_sales = pd.DataFrame({
    'product': ['Widget A', 'Widget B', 'Widget C'],
    'units_sold': [140, 90, 75],
    'revenue': [1400, 900, 750]
})

mar_sales = pd.DataFrame({
    'product': ['Widget A', 'Widget B', 'Widget C'],
    'units_sold': [130, 95, 80],
    'revenue': [1300, 950, 800]
})

q1_sales = pd.concat([jan_sales, feb_sales, mar_sales], ignore_index=True)
print(q1_sales)
```

The result has nine rows and a promo_code column because the default outer join kept it. But that column only has real values for the three January rows and even one of those was already empty. Every single row from February and March shows NaN in promo_code six rows worth plus the one Widget B row from January that never had a promo code either.

![Worked Example: Monthly Sales Files With a Missing promo_code Column](../images/concat/1785442270136-131962313.png)

*A quick isna sum check catches exactly which column and how many rows have the gap.*

```python
print(q1_sales['promo_code'].isna().sum())
# 7
```

> **Make isna a habit after every concat with uncertain columns**
> 
> Seven missing values out of nine rows is easy to miss just by eyeballing a printed DataFrame especially once it grows past a handful of rows. Running col.isna().sum() right after a concat on any column you are not sure every source DataFrame had takes one line and catches exactly this kind of silent gap before it reaches anything downstream.

---

## 8. Why You Will Not See append Any More

Older tutorials and Stack Overflow answers often add rows with df.append(other_df). That method was deprecated in pandas 1.4 and removed in pandas 2.0 so on current pandas it fails with an AttributeError. pd.concat is the replacement for every one of those cases.

```python
import pandas as pd

existing = pd.DataFrame({'product': ['A', 'B'], 'units_sold': [10, 15]})
new_rows = pd.DataFrame({'product': ['C'], 'units_sold': [8]})

print(hasattr(existing, 'append'))
# False

updated = pd.concat([existing, new_rows], ignore_index=True)
print(updated)
#   product  units_sold
# 0       A          10
# 1       B          15
# 2       C           8
```

> **Collect first then concat once**
> 
> If you are adding rows inside a loop do not call pd.concat on every pass. Each call copies the whole growing DataFrame again so the loop gets slower and slower. Append each new chunk to a plain Python list and call pd.concat on that list once after the loop. That one call is far faster than hundreds of small ones.

---

## 9. Quick Reference

| Tool | What it matches on | Typical use |
|---|---|---|
| concat | No key lookup. Rows line up by column name when stacking and by index when placed side by side | Stacking DataFrames with the same shape like monthly exports |
| merge | Values in a shared key column | Combining two tables based on a relationship like customers and orders |
| join | The DataFrame index | Combining two DataFrames that already share an index |

- Default to axis=0 for stacking rows and reach for axis=1 only when you truly need to glue columns together by index.
- Set ignore_index=True almost every time you stack rows unless you specifically need the original index preserved.
- Remember the default join is outer that fills gaps with NaN instead of raising an error so mismatched columns can slip through silently.
- Use join='inner' when you want a clean result with no NaN gaps and can afford to drop columns that are not shared.
- Reach for keys when you need to trace a row back to the DataFrame it came from.

Concat is the simplest of the three combining tools in pandas and that simplicity is exactly what makes it easy to misuse. It will not warn you about a typo in a column name or a forgotten ignore_index. Get in the habit of checking shape columns and isna sum right after every concat and it becomes one of the safest tools in your pandas toolkit instead of one of the sneakiest. Next up is groupby where you will start summarizing the rows you just combined.

