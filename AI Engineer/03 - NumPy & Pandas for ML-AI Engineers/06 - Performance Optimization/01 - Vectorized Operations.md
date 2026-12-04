# Vectorized Operations

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Performance Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/vectorized-operations

You have learned an enormous amount of pandas across the earlier modules in this course. Filtering grouping merging cleaning and feature engineering are all in your toolkit now. This new module is about a different kind of skill: making all of that genuinely fast once your data actually gets big. This first lesson starts with the single most important performance habit in all of pandas. You will learn to think in vectorized operations instead of row by row loops.

![Vectorized Operations](../images/vectorized-operations/1785442703633-885476301.png)

*The exact same reason NumPy is fast is the reason a vectorized pandas Series operation is fast too.*

---

## 1. Introduction

Back in the NumPy Fundamentals module you learned why vectorization is fast. A vectorized call runs in compiled C code instead of paying Python's per iteration overhead for every single element. A pandas Series is backed by an array (a NumPy array for numeric columns) so every reason NumPy vectorization is fast applies directly to pandas too. This lesson does not re-explain that mechanism. It applies it to the everyday pandas patterns people reach for out of habit and shows the genuinely vectorized alternative for each one.

You also already know from the Apply lesson that .apply() still loops in Python under the hood. That is why it is usually slower than it looks. This lesson goes one level further past just avoiding apply into the specific pandas tools that replace it entirely.

---

## 2. np.where as a Vectorized if/else

A huge share of row wise apply calls exist purely to implement simple if/else logic. np.where() does exactly that fully vectorized with no loop at all.

```python
import numpy as np
import pandas as pd

df = pd.DataFrame({"age": [15, 22, 17, 40], "score": [95, 72, 48, 88]})
df["status"] = np.where(df["age"] >= 18, "adult", "minor")
print(df["status"].tolist())
# ['minor', 'adult', 'minor', 'adult']
```

np.where takes three arguments. The first is a boolean mask. The second is the value to use where the mask is True and the third is the value to use where it is False. The mask is built in one vectorized comparison and the choice is made for every row in one more vectorized pass. Watch out for missing values though. Any comparison with NaN is False so a row with a missing age silently lands in the else branch. If missing values are possible handle them first or add a separate condition for them.

pandas also has its own versions of this idea. Series.where(cond, other) keeps values where the condition is True and replaces the rest. Series.mask(cond, other) does the opposite. They are handy when you want to keep the original value instead of choosing between two fixed labels. A common example is replacing negative amounts with zero using s.where(s >= 0, 0) or simply s.clip(lower=0).

![np.where as a Vectorized if/else](../images/vectorized-operations/1785442703633-760619006.png)

*One line no loop the entire column decided in a single vectorized pass.*

---

## 3. np.select for Multiple Conditional Branches

np.where only handles two outcomes. When you have several conditions the kind of logic you would normally write as if/elif/elif/else inside an apply call np.select() handles all of those branches at once still fully vectorized.

```python
conditions = [
    df["score"] >= 90,
    df["score"] >= 70,
    df["score"] >= 50,
]
choices = ["A", "B", "C"]
df["grade"] = np.select(conditions, choices, default="F")
print(df[["score", "grade"]])
#    score grade
# 0     95     A
# 1     72     B
# 2     48     F
# 3     88     B
```

np.select checks the conditions in order and the first True condition wins for each row. That is exactly how an if/elif chain behaves. A score of 95 satisfies all three conditions here but it gets "A" because the first condition is checked first. If you list the conditions in the wrong order (50 first then 70 then 90) every passing student would get "C". Rows that match no condition get the default value.

![np.select for Multiple Conditional Branches](../images/vectorized-operations/1785442703633-996728763.png)

*This replaces an entire if/elif chain inside an apply call with one vectorized call.*

> **pd.cut and pd.qcut are also vectorized binning tools**
> 
> You already covered pd.cut() and pd.qcut() in the Feature Creation lesson. Worth remembering here specifically as a performance point: they are vectorized alternatives to writing your own manual binning function inside an apply call.

---

## 4. String Operations Are Already Vectorized

You already learned the .str accessor in the String Operations lesson. Worth calling out here: .str methods are the right tool for text columns and they beat a hand written loop or apply. In pandas 3 text columns use the new default string dtype (shown as str) which is backed by PyArrow when it is installed. With that backend most .str methods such as lower strip contains and len run in compiled code. On an old style object column pandas still loops internally but it does so with less overhead than your own Python loop and it handles missing values for you.

```python
names = pd.Series(["  Asha Rao", "ravi KUMAR ", None, "Meena"])
print(names.dtype)
# str

clean = names.str.strip().str.title()
print(clean.tolist())
# ['Asha Rao', 'Ravi Kumar', nan, 'Meena']
```

![String Operations Are Already Vectorized](../images/vectorized-operations/1785442703633-745637836.png)

*This is the same general performance principle you already know from string operations just named explicitly here.*

---

## 5. Vectorized Boolean Logic on Full Columns

This is a genuinely common performance mistake that beginners make without realizing a fully vectorized equivalent already exists. Combining multiple conditions with & and | directly on whole columns is completely vectorized. Writing a custom function that compares values one row at a time and passing it to apply is not even though it produces the same result.

![Vectorized Boolean Logic on Full Columns](../images/vectorized-operations/1785442703634-656173694.png)

*You already write this correctly from the Filtering lesson. This is the exact same pattern just named as a performance win here.*

```python
df = pd.DataFrame({"price": [150, 90, 300], "region": ["west", "west", "east"]})

# fully vectorized, fast
mask = (df["price"] > 100) & (df["region"] == "west")
print(mask.tolist())
# [True, False, False]

# do not do this instead
def check(row):
    return row["price"] > 100 and row["region"] == "west"
mask = df.apply(check, axis=1)  # slow, loops in Python row by row
```

![Vectorized Boolean Logic on Full Columns](../images/vectorized-operations/1785442703634-394874869.png)

*The exact same logical result computed the slow way instead of the fast way already available.*

---

## 6. iterrows and itertuples: The Slowest Options

iterrows() and itertuples() both let you loop over a DataFrame's rows in plain Python. They are named here because they are the slowest ways to touch a DataFrame's data in pandas. Every row goes through a real Python loop with none of the vectorized machinery involved. iterrows is worse still because it builds a brand new Series object for every row and that Series can even change your dtypes (an int column mixed with a float column comes back as float).

![iterrows and itertuples: The Slowest Options](../images/vectorized-operations/1785442703634-323797770.png)

*If you find yourself reaching for iterrows stop and ask whether a vectorized alternative exists first because it almost always does.*

```python
df = pd.DataFrame({"price": [120.0, 80.0, 45.5], "quantity": [2, 5, 10]})

# avoid this
for index, row in df.iterrows():
    df.loc[index, "total"] = row["price"] * row["quantity"]

# do this instead
df["total"] = df["price"] * df["quantity"]
print(df["total"].tolist())
# [240.0, 400.0, 455.0]
```

> **If a loop truly seems unavoidable use itertuples over iterrows**
> 
> itertuples() returns lightweight named tuples instead of full Series objects per row so it is meaningfully faster than iterrows(). But before reaching for either one spend a moment checking whether the operation can be expressed with np.where np.select boolean masking or the .str accessor instead. A genuinely vectorized rewrite is almost always available.

![iterrows and itertuples: The Slowest Options](../images/vectorized-operations/1785442704405-940523956.png)

*A real improvement over iterrows when a loop is truly unavoidable but still nowhere close to vectorized speed.*

![iterrows and itertuples: The Slowest Options](../images/vectorized-operations/1785442704407-700776585.png)

*A rough mental ladder worth keeping in mind whenever you write a new pandas operation.*

---

## 7. Worked Example: Customer Risk Tiers

Say you need to assign each customer a risk tier based on a few threshold conditions across a couple of columns. Here is the slow row wise version most people reach for first.

```python
import numpy as np
import pandas as pd

rng = np.random.default_rng(42)
n = 200_000
df = pd.DataFrame({
    "credit_score": rng.integers(300, 900, n),
    "late_payments": rng.integers(0, 8, n),
})

def risk_tier(row):
    if row["credit_score"] < 580 and row["late_payments"] > 3:
        return "high"
    elif row["credit_score"] < 670:
        return "medium"
    else:
        return "low"

slow = df.apply(risk_tier, axis=1)
```

Here is the exact same logic rewritten as a fully vectorized np.select call.

```python
conditions = [
    (df["credit_score"] < 580) & (df["late_payments"] > 3),
    df["credit_score"] < 670,
]
choices = ["high", "medium"]
fast = np.select(conditions, choices, default="low")

print((slow.to_numpy() == fast).all())
# True
df["risk"] = fast
```

![Worked Example: Customer Risk Tiers](../images/vectorized-operations/1785442704408-886338547.png)

*Same result same logic dramatically less work under the hood on a large DataFrame.*

Always confirm that the fast version gives the same answer as the slow one before you delete the slow one. The comparison above does exactly that. On a laptop this rewrite runs over a hundred times faster on 2 lakh rows. The exact multiplier depends on your data and machine but the direction holds up consistently: fully vectorized code beats row wise apply by a wide margin once the data gets big enough to matter.

---

## 8. Measuring the Speedup Yourself

Never trust a performance claim you have not measured on your own data. In a Jupyter notebook the %timeit magic runs a line many times and reports the average. In a plain script use time.perf_counter() around the code you want to measure. Measure both versions on realistic data sizes because a loop over 100 rows looks fine and only falls apart at 10 lakh rows.

```python
import time

t0 = time.perf_counter()
slow = df.apply(risk_tier, axis=1)
t1 = time.perf_counter()
fast = np.select(conditions, choices, default="low")
t2 = time.perf_counter()

print(f"apply: {t1 - t0:.3f}s  np.select: {t2 - t1:.4f}s")
# exact times depend on your machine; apply is typically 100x or more slower here
```

Two more vectorized tools save you from apply in everyday work. Series.map with a dictionary replaces a lookup function such as turning state codes into state names. Arithmetic and NumPy functions such as np.log1p np.sqrt and Series.clip work on whole columns at once. If you can describe your logic as a combination of column arithmetic comparisons lookups and np.where or np.select you almost never need a row wise function.

---

## 9. Recap

- pandas Series are backed by arrays so the same vectorization speedup you learned in the NumPy module applies directly here.
- np.where replaces a simple if/else apply and np.select replaces a whole if/elif chain. In np.select the first True condition wins so order matters.
- Comparisons with NaN are False so missing values fall into the else or default branch unless you handle them.
- The .str accessor is the right tool for text and in pandas 3 most of its methods run in compiled code on the default str dtype. Never loop over text with a plain Python string method.
- Combine conditions with & and | directly on columns instead of writing a custom row wise comparison function.
- iterrows is the slowest way to touch a DataFrame. itertuples is faster but still far behind vectorized code.
- The general hierarchy slowest to fastest: iterrows then itertuples then apply then fully vectorized.
- Measure before and after with %timeit or time.perf_counter and check that both versions give the same result.

