# Efficient Filtering

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Performance Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/efficient-filtering

Everything you learned in the filtering lesson still applies here. Boolean masks `.query()` `.isin()` all of that syntax stays exactly the same. What changes now is the DataFrame under your feet. A filter that returns in a blink on a thousand row DataFrame does not automatically return in a blink on a DataFrame with ten million rows and if that filter sits inside a pipeline that runs every few minutes or every time a user loads a dashboard the slow version does not just cost you once. It costs you every single run forever until someone notices and fixes it.

![Efficient Filtering](../images/efficient-filtering/1785442563221-155757694.png)

*The same filter two very different scales and a cost that compounds every time the pipeline runs.*

---

## 1. Introduction

This lesson is not about learning new filtering syntax. You already have all of that from the earlier filtering lesson. This lesson is about understanding what actually happens underneath `df[mask]` `df.query(...)` and `df.loc[...]` once the DataFrame gets big so you can make an informed choice instead of a default one.

Scale changes the calculus in a very physical way. Filtering a thousand rows means checking a thousand values something a modern CPU does before you can blink. Filtering ten million rows means checking ten million values and if that happens inside a loop a scheduled job or an API endpoint that gets hit thousands of times a day those milliseconds add up into real minutes and real infrastructure cost.

> **This builds directly on the filtering lesson**
> 
> If any of `df[mask]` `.query()` or `.isin()` feels unfamiliar go back to the filtering lesson first. Here we assume you can already write all three correctly and we are only asking a different question: which one is fastest at scale and why.

---

## 2. Boolean Masking vs query Performance

You already know that `df[(df.a > 5) & (df.b == "west")]` and `df.query("a > 5 and b == 'west'")` return identical results. What most people never learn is that on a genuinely large DataFrame these two lines are not doing the same amount of work under the hood and the gap between them is real and measurable not just a matter of taste.

---

### 2.1 What a Chained Boolean Mask Creates Along the Way

Every time you write `(df.a > 5) & (df.b == "west")` pandas evaluates it in stages exactly like Python evaluates any expression left to right. `df.a > 5` runs first and produces a brand new boolean Series sitting in memory. `df.b == "west"` runs next and produces a second brand new boolean Series sitting in memory. Only then does `&` combine those two temporary Series into a third boolean Series that finally gets used to index the DataFrame.

```python
import pandas as pd

df = pd.DataFrame({
    "price": [250, 80, 1200, 40],
    "category": ["electronics", "books", "electronics", "toys"],
    "in_stock": [True, True, False, True],
})

mask = (df["price"] > 100) & (df["category"] == "electronics") & (df["in_stock"])
result = df[mask]
print(result.index.tolist())
# [0]
```

Three conditions here means at least three intermediate boolean arrays get built and thrown away one per condition plus the combined result. On a ten million row DataFrame each one of those intermediate arrays holds ten million booleans however briefly. None of this shows up in your code but it all shows up in your runtime.

![What a Chained Boolean Mask Creates Along the Way](../images/efficient-filtering/1785442563221-417815487.png)

*A chained mask does not evaluate as one step it builds several throwaway arrays on the way there.*

---

### 2.2 How query Avoids Those Intermediates

`df.query()` takes a different path. Instead of building the expression up piece by piece in Python it parses your condition string. When the optional **numexpr** library is installed pandas hands the numeric parts of that expression to numexpr. numexpr is a C level expression evaluator that works through the arrays in small cache sized blocks so it does not need a full size temporary array for every intermediate step. String comparisons are not something numexpr handles so pandas evaluates those parts itself.

```python
result = df.query("price > 100 and category == 'electronics' and in_stock")
print(result.index.tolist())
# [0]
```

![How query Avoids Those Intermediates](../images/efficient-filtering/1785442563221-353842746.png)

*One parse one evaluation pass no throwaway arrays along the way.*

> **numexpr is optional and not installed by pip install pandas**
> 
> pandas falls back to its own Python evaluator if numexpr is not installed and query() still returns correct results either way. The performance advantage comes only from numexpr. It ships with Anaconda but a plain pip install pandas does not include it so run pip install numexpr if you want it. Run import numexpr to confirm it is present in your environment. Without numexpr query() is usually a little slower than the equivalent boolean mask because it adds parsing overhead.

---

### 2.3 When This Difference Actually Shows Up

On a DataFrame with a few thousand rows you will not feel any of this. The overhead of parsing a query string can even make query() slower than a simple mask on small data. The pandas documentation itself says the numexpr engine only starts to pay off once a frame has a few lakh rows. The gap opens up with large row counts and several numeric conditions combined because that is where full size intermediate arrays start costing real time and memory. Even then the gain is usually modest rather than dramatic so treat query() as a readability tool first and a speed tool second.

---

## 3. Why the Index Matters for Filtering

Every filter technique covered so far scans data to find matching rows in some form. There is one filtering approach that can skip almost all of that scanning entirely and it depends on something you might not think of as a filtering tool at all: the DataFrame's index.

---

### 3.1 Filtering a Regular Column Is a Full Scan

When you filter on a regular column with a boolean mask pandas has no shortcut available. It has to check every single row's value against your condition one by one because as far as pandas knows the values could be in any order at all. This is called a full scan and its cost grows in a straight line with the number of rows. Ten times the rows means roughly ten times the work.

![Filtering a Regular Column Is a Full Scan](../images/efficient-filtering/1785442563222-22356893.png)

*Same question two very different amounts of work to answer it.*

---

### 3.2 Setting the Filter Column as the Index

If you find yourself repeatedly filtering on the same column for example looking up rows by `user_id` or by date setting that column as the DataFrame's index and filtering with `.loc` instead of a boolean mask changes the game entirely.

```python
df_indexed = df.set_index("user_id")
rows = df_indexed.loc[482913]
```

This alone helps because `.loc` on an index uses pandas' internal index engine rather than comparing every value in a plain column. For a unique index pandas builds a hash table the first time you look something up. That first lookup pays a one time cost but every lookup after it jumps almost straight to the row. Sorting the index adds a second benefit covered next.

---

### 3.3 A Sorted Index Lets Pandas Binary Search

If you know how a database index works this next part will feel familiar. A database index keeps values in sorted order so lookups can jump straight to the relevant rows instead of reading the entire table. A sorted pandas index gives you the same ability. Once `df_indexed.index` is sorted pandas can binary search it: check the middle decide which half contains your target check the middle of that half and keep narrowing in. That matters most for range slices such as `.loc[1000:2000]` and for indexes with repeated values where a hash lookup is not enough. Either way you reach matching rows in a handful of steps instead of scanning millions of them one at a time.

```python
df = pd.DataFrame({"user_id": [482913, 1007, 55120, 300], "spend": [1200, 450, 990, 75]})
df_indexed = df.set_index("user_id")
df_sorted = df_indexed.sort_index()

print(df_sorted.index.is_monotonic_increasing)
# True
print(df_sorted.loc[482913, "spend"])     # index lookup, not a full scan
# 1200
print(df_sorted.loc[1000:60000].index.tolist())   # range slice uses binary search
# [1007, 55120]
```

![A Sorted Index Lets Pandas Binary Search](../images/efficient-filtering/1785442563222-499974028.png)

*The same idea you already trust in a database just applied inside a DataFrame.*

> **An unsorted index does not get the full benefit**
> 
> df_indexed.index.is_monotonic_increasing tells you whether your index is actually sorted. An unsorted unique index still gives fast single key lookups through .loc but range slices and indexes with repeated values only get the binary search benefit once the index is sorted. On an unsorted index with repeated values a range slice can even raise a KeyError. Call sort_index() once up front if you are going to do repeated lookups.

---

## 4. Category Dtype and Filtering Speed

You met category dtype in the Changing Data Types and Encoding Categories lessons and the next two lessons in this module cover its memory savings in detail. It stores each unique value once and keeps a small integer code per row instead of repeating full strings. That memory saving is real but there is a separate and equally real benefit for filtering that is worth understanding on its own terms.

---

### 4.1 Comparing Integer Codes Instead of Full Strings

When you filter `df[df["status"] == "cancelled"]` on a plain text column pandas compares the string "cancelled" against the string stored in every single row. When status is category dtype pandas does not compare strings at all during the filter. It looks up which small integer code corresponds to "cancelled" once and then compares that one integer against the integer code stored in every row. Comparing small integers is far cheaper than comparing strings. On a ten million row column with four regions the category comparison runs well over a hundred times faster than the same comparison on the default str column on a typical laptop and an old style object column is slower still.

![Comparing Integer Codes Instead of Full Strings](../images/efficient-filtering/1785442563222-325414438.png)

*Same comparison but one side is comparing whole words and the other is comparing small numbers.*

```python
df = pd.DataFrame({"status": ["placed", "cancelled", "shipped", "cancelled"]})
df["status"] = df["status"].astype("category")
print(df["status"].cat.codes.tolist())
# [1, 0, 2, 0]
result = df[df["status"] == "cancelled"]   # compares int codes internally, not strings
print(result.index.tolist())
# [1, 3]
```

> **The conversion itself is not free**
> 
> Converting a column to category dtype costs some work up front building that mapping from value to code. It pays off when you are going to filter group or compare that column many times afterward not for a column you touch once and discard.

---

## 5. Chaining Filters: Order Matters

When a real filter involves several conditions the way you combine them can change how much total work pandas does even though the final result is identical. One detail matters a lot here. Inside a single combined mask such as `(a) & (b)` both conditions are always evaluated on every row so swapping their order inside the mask changes nothing. Order only matters when you filter in steps and each step works on the rows the previous step left behind.

---

### 5.1 Apply the Cheapest Most Selective Filter First

Picture a ten million row orders table. You want orders where region equals "west" which matches maybe two million rows and status equals "refunded" which matches only about twenty thousand rows. If you filter in steps and apply the region filter first the second step still has to work through two million rows. If you apply the status filter first you shrink the working set to twenty thousand rows immediately and the second step only has twenty thousand rows to check. The first step still scans all ten million rows in both cases.

![Apply the Cheapest Most Selective Filter First](../images/efficient-filtering/1785442563222-257074645.png)

*Filtering broad first means the narrow filter still has to do the heavy lifting.*

![Apply the Cheapest Most Selective Filter First](../images/efficient-filtering/1785442563222-371880687.png)

*Filtering narrow first means every filter after it inherits a much smaller problem.*

This is not a pandas specific trick. It is the same intuition behind checking the cheapest and most likely to fail condition first in an if statement so you can skip expensive checks entirely. A database query planner does this reordering for you automatically but pandas runs your steps exactly in the order you write them. Shrink the data early and every later step inherits a smaller problem. The gain is biggest when the later conditions are expensive such as string matching with `.str.contains()` on a text column.

```python
# one combined mask: both conditions scan every row, order inside & does not matter
result = df[(df["region"] == "west") & (df["status"] == "refunded")]

# step by step: put the most selective condition first
narrow = df[df["status"] == "refunded"]
result = narrow[narrow["region"] == "west"]
```

> **How do you know which filter is more selective**
> 
> A quick df["status"].value_counts() or df["region"].value_counts() before you write the filter tells you roughly how many rows each condition will leave behind. The condition with the smallest matching count is your most selective one and it is usually worth applying first.

---

## 6. Worked Example: Three Ways to Filter a Large DataFrame

Let's put the boolean mask query() and an indexed `.loc` lookup side by side on the same large synthetic DataFrame and see how they actually compare.

---

### 6.1 Setting Up the Synthetic Data

Ten million rows is enough to make the differences between these approaches show up clearly without needing anything exotic. Here is a synthetic orders style DataFrame with a numeric column to filter on a category style column and an id column we will use as the index for the third approach.

```python
import numpy as np
import pandas as pd

n = 10_000_000
rng = np.random.default_rng(0)

df = pd.DataFrame({
    "order_id": np.arange(n),
    "amount": rng.uniform(1, 1000, n),
    "region": rng.choice(["west", "east", "north", "south"], n),
})
```

![Setting Up the Synthetic Data](../images/efficient-filtering/1785442703630-516217599.png)

*Three approaches one dataset so the comparison is fair.*

---

### 6.2 Chained Boolean Mask

The approach you already know best. A straightforward chained condition on the plain columns.

```python
# %timeit works in Jupyter or IPython; in a script use timeit.timeit
%timeit df[(df["amount"] > 900) & (df["region"] == "west")]
```

---

### 6.3 query with numexpr

The exact same logical filter expressed as a query string instead.

```python
%timeit df.query("amount > 900 and region == 'west'")
```

---

### 6.4 Indexed loc Lookup

For a fair look at the index approach imagine order_id is the value you look up by most often. Set it as a sorted index once then repeatedly look up by it.

```python
df_indexed = df.set_index("order_id").sort_index()
%timeit df_indexed.loc[482913]
```

This is not solving the exact same problem as the range condition above. It is a targeted lookup rather than a range filter and that is exactly the kind of access pattern where an index earns its keep the most.

---

### 6.5 What to Expect Order of Magnitude

Run this yourself and the exact numbers will depend on your machine your pandas version and whether numexpr is installed so treat any specific millisecond figure with suspicion including anyone else's. On a laptop with pandas 3 and no numexpr the chained mask took about 60 ms and query() took about 100 ms because it only added parsing work. With numexpr installed query() can pull ahead on large numeric conditions but expect a modest gain not a dramatic one. The indexed `.loc` lookup is in a different league entirely. A single key lookup on the sorted index took a few microseconds while the equivalent boolean mask `df[df["order_id"] == 482913]` took over a millisecond because it still scanned all ten million rows. That is the real lesson: the biggest wins come from not scanning at all.

![What to Expect Order of Magnitude](../images/efficient-filtering/1785442703632-972316507.png)

*The general ordering holds up across machines even when the exact numbers do not.*

| Approach | What it does under the hood | Best suited for |
|---|---|---|
| Chained boolean mask | Builds one temporary array per condition then combines them | Most filters on small to large data and quick one off filters |
| query with numexpr | Evaluates numeric parts of the expression in cache sized blocks with no full size temp arrays | Large data with several numeric conditions and readable filter strings |
| Indexed loc on a sorted index | Hash or binary search lookup straight to matching rows | Repeated lookups or range slices on the same column especially by key id or date |

> **Benchmark on your own data before trusting any of this**
> 
> These are honest general tendencies not guarantees. The size of the gap depends heavily on row count how many conditions you are chaining whether numexpr is installed and whether your index is actually sorted. %timeit on your real DataFrame with your real filter is worth more than any number in this lesson.

---

## 7. Decision Guide: Which Approach to Reach For

None of this means you should rewrite every filter in your codebase today. It means you now have a real basis for choosing instead of picking whichever syntax you remembered first.

![Decision Guide: Which Approach to Reach For](../images/efficient-filtering/1785442703632-556541317.png)

*When in doubt match the tool to the actual shape of the problem not habit.*

| Situation | Reach for |
|---|---|
| Small or medium DataFrame a filter you run once | A plain boolean mask it is simple and the overhead does not matter |
| Large DataFrame several chained numeric conditions | query with numexpr installed but measure it against a plain mask |
| Repeated lookups by the same column over and over | Set that column as a sorted index and use loc |
| A column with a small fixed set of repeated string values that you filter or group on often | Convert it to category dtype first |
| Filtering in several steps on large data | Put the most selective step first so later steps see fewer rows |

---

## 8. Recap

- Filtering performance barely matters on small DataFrames and matters a great deal on large ones especially inside a pipeline that runs repeatedly.
- A chained boolean mask builds a separate temporary array for every condition before combining them that costs real time and memory at scale.
- query() can hand numeric parts of the expression to numexpr which skips full size intermediate arrays. The gain is modest and appears only on large frames and without numexpr query() is usually slower than a mask.
- Looking up rows through an index with loc avoids scanning every row. A unique index uses a hash lookup and a sorted index adds binary search for range slices which is the same idea behind a database index.
- category dtype speeds up filtering itself not just memory because comparisons happen on small integer codes instead of full strings.
- Inside one combined mask every condition scans every row so order does not matter. When you filter in steps apply the most selective condition first so later steps have less data left to check.

