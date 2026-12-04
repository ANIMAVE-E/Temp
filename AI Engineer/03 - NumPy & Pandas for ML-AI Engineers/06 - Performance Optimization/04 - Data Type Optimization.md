# Data Type Optimization

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Performance Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/data-type-optimization

The previous lessons in this module made your pandas code faster by changing how you write it: vectorized operations instead of loops and smarter filters instead of full scans. This lesson changes something underneath the code instead. Every column has a dtype and choosing the right one shrinks the DataFrame in RAM and changes how fast your CPU can crunch through the data. Both effects come straight from how computer hardware stores and processes numbers.

![Data Type Optimization](../images/data-type-optimization/1785442705033-484463010.png)

*The same amount of physical cache space holds more small values than large ones and that directly affects speed.*

---

## 1. Introduction

pandas picks a dtype for every column when it reads your data and its defaults are safe rather than efficient. Integers become int64 even when every value fits between 0 and 100. Repeated labels such as city names become full strings in every row. A numeric column with one stray value such as "n/a" comes in as text. This lesson shows how to measure what each column costs how to pick a smaller or more specific dtype and why that choice makes the computation itself faster and not just smaller.

---

## 2. Measuring and Shrinking Memory with Dtypes

Before changing anything measure it. df.info(memory_usage="deep") prints the dtype and true memory of every column and df.memory_usage(deep=True) returns the bytes per column. The deep option matters for text columns because without it pandas only counts the pointers and not the strings themselves.

```python
import numpy as np
import pandas as pd

rng = np.random.default_rng(0)
n = 1_000_000
df = pd.DataFrame({
    "age": rng.integers(18, 90, n),
    "city": rng.choice(["Pune", "Delhi", "Chennai", "Kolkata"], n),
})
print(df.dtypes.to_dict())
# {'age': dtype('int64'), 'city': <StringDtype(na_value=nan)>}

before = df.memory_usage(deep=True, index=False)
df["age"] = pd.to_numeric(df["age"], downcast="integer")
df["city"] = df["city"].astype("category")
after = df.memory_usage(deep=True, index=False)

print((before / 1e6).round(1).to_dict())
# {'age': 8.0, 'city': 13.7}
print((after / 1e6).round(1).to_dict())
# {'age': 1.0, 'city': 1.0}
```

pd.to_numeric with downcast="integer" picks the smallest integer type that holds every value. Ages between 18 and 90 fit in int8 which uses 1 byte per value instead of 8. Converting city to category stores the four city names once and keeps a 1 byte code per row. Together the two columns shrink from about 22 MB to about 2 MB.

> **Smaller dtypes have limits**
> 
> int8 holds only -128 to 127 so adding 100 to an int8 column holding 100 silently wraps around to a negative number. float32 keeps only about 7 significant digits so 16777217 stored as float32 becomes 16777216. Downcast only when you know the range of the data and keep float64 for money totals or values that need full precision.

---

## 3. Why a Smaller Dtype Computes Faster Not Just Smaller

This is a hardware level reason and not a storage convenience. A CPU pulls data from main memory into small and extremely fast caches in fixed size chunks called cache lines before it can operate on it. More small values fit into one cache line than large values so a smaller dtype means fewer slow trips to main memory. Modern CPUs also use SIMD instructions which are single instructions that operate on several values at once and more small values fit into one SIMD register. For a plain sum on a laptop float32 is only a little faster than float64 because the work is already cheap. The really big speed differences come from the next two sections where the wrong dtype forces pandas off the fast path entirely.

![Why a Smaller Dtype Computes Faster Not Just Smaller](../images/data-type-optimization/1785442705033-200870453.png)

*The CPU literally processes more of your actual data per instruction cycle when the dtype is smaller and more specific.*

> **This is genuinely different from the memory lesson's point**
> 
> Section 2 cared about how much RAM a column occupies at rest. This section is about how fast the CPU can crunch through that column's values once you start doing math on it. The two are related but the mechanism is different.

---

## 4. Object Dtype: The Worst Dtype for Computation

An object dtype column holds a pointer to a separate Python object for every value. Even when those objects are plain numbers NumPy's fast vectorized C level math cannot work on them directly. pandas has to fall back to slow one at a time Python level operations for every single value. In pandas 3 text columns default to the new str dtype rather than object but a numeric column read with stray text in it is still stored as text and cannot be used for arithmetic until you convert it.

![Object Dtype: The Worst Dtype for Computation](../images/data-type-optimization/1785442705034-640520087.png)

*Object dtype completely blocks the fast vectorized path no matter how numeric the values look.*

![Object Dtype: The Worst Dtype for Computation](../images/data-type-optimization/1785442705034-158754792.png)

*Same math same values dramatically different execution path underneath.*

This is exactly the same root performance problem the Vectorized Operations lesson covered with row wise apply and iterrows one Python level operation per value instead of one fast batched operation. The difference here is the root cause: it is the dtype itself that is wrong not the code pattern used to access it.

![Object Dtype: The Worst Dtype for Computation](../images/data-type-optimization/1785442705035-823298854.png)

*A very common real world cause: a stray non numeric value in a CSV column forces the whole column to object dtype on read.*

---

### 4.1 A Measurable Speed Difference

The same sum on the same three million numbers runs hundreds of times faster once the values are stored as int64 instead of Python objects. pd.to_numeric is the right tool for converting text columns because errors="coerce" turns stray values such as "n/a" into NaN instead of failing.

```python
import pandas as pd

# numbers stored as Python objects
messy = pd.Series([1, 2, 3] * 1_000_000, dtype="object")
# the same numbers as a proper numeric dtype
clean = messy.astype("int64")

%timeit messy.sum()   # tens of milliseconds
%timeit clean.sum()   # a fraction of a millisecond

raw = pd.Series(["120", "85", "n/a", "42"])
print(pd.to_numeric(raw, errors="coerce").tolist())
# [120.0, 85.0, nan, 42.0]
```

![A Measurable Speed Difference](../images/data-type-optimization/1785442705035-713747895.png)

*The exact numbers depend on your machine but the object dtype version is consistently dramatically slower.*

> **Convert before you compute not after**
> 
> If you know a column will be used in arithmetic convert it to a proper numeric dtype once right after reading it in rather than letting it sit as object dtype through several operations.

---

## 5. Category Dtype's Speed Benefit for GroupBy

Section 2 showed that category dtype saves memory. There is also a separate speed benefit for groupby operations. Grouping by a category column lets pandas work with small integer codes it already has instead of hashing every string to discover the groups. One behaviour to know: in pandas 3 groupby on a category column uses observed=True by default so categories with no rows are left out of the result. Older versions defaulted to observed=False and showed every category even with zero rows.

![Category Dtype's Speed Benefit for GroupBy](../images/data-type-optimization/1785442705035-242613358.png)

*Grouping by integer codes is simply cheaper than grouping by hashing and comparing full strings over and over.*

```python
import pandas as pd

df = pd.DataFrame({
    "region": ["west", "east", "west", "south"] * 250_000,
    "amount": [120.0, 80.0, 45.5, 300.0] * 250_000,
})
df["region_cat"] = df["region"].astype("category")

%timeit df.groupby("region")["amount"].sum()       # str column
%timeit df.groupby("region_cat")["amount"].sum()   # category column
```

![Category Dtype's Speed Benefit for GroupBy](../images/data-type-optimization/1785442705318-205633370.png)

*Same grouping logic same result real speed difference underneath.*

---

## 6. Bool Dtype for Flag Columns

bool is a deliberately tiny and deliberately fast dtype worth using on purpose. A bool column takes 1 byte per value and boolean operations on it run extremely fast. If you find yourself storing a flag as an int64 column with just 0s and 1s in it converting it to bool makes it 8 times smaller and lets you use it directly as a filter mask.

```python
import numpy as np
import pandas as pd

flags = pd.Series([0, 1, np.nan, 1])
print(flags.astype(bool).tolist())
# [False, True, True, True]   NaN silently became True
print(flags.astype("boolean").tolist())
# [False, True, <NA>, True]   nullable boolean keeps the missing value
```

> **Watch out for missing values in flags**
> 
> astype(bool) treats NaN as True because NaN is not zero. If a flag column can have missing values convert it to the nullable "boolean" dtype instead which keeps missing values as .

![Bool Dtype for Flag Columns](../images/data-type-optimization/1785442705320-455238759.png)

*A small deliberate choice that pays off every time that flag column gets used.*

---

## 7. Worked Example: Category GroupBy Comparison

Running the exact same groupby aggregation on a str column an object column and a category column makes the win concrete rather than theoretical.

```python
import numpy as np
import pandas as pd

rng = np.random.default_rng(0)
n = 5_000_000
regions = rng.choice(["west", "east", "north", "south"], n)

df_str = pd.DataFrame({"region": regions, "amount": rng.random(n)})
df_obj = df_str.astype({"region": object})
df_cat = df_str.astype({"region": "category"})

for name, frame in [("str", df_str), ("object", df_obj), ("category", df_cat)]:
    mb = frame["region"].memory_usage(deep=True, index=False) / 1e6
    print(f"{name:9s} {mb:6.1f} MB")
# str         62.5 MB
# object     267.5 MB
# category     5.0 MB

%timeit df_str.groupby("region")["amount"].sum()
%timeit df_obj.groupby("region")["amount"].sum()
%timeit df_cat.groupby("region")["amount"].sum()
```

On a laptop with pandas 3 the category groupby took about 30 ms against about 65 ms for str and 75 ms for object. The reason is the one from section 5: grouping on category means pandas works with small integer codes it already has while grouping on text means hashing and comparing strings for every one of five million rows. The memory numbers are even more striking. The category column is over 50 times smaller than the object column and over 10 times smaller than the str column.

![Worked Example: Category GroupBy Comparison](../images/data-type-optimization/1785442705321-597444516.png)

*Three separate genuinely real speed wins all coming from choosing the right dtype rather than the default one.*

---

## 8. Recap

- Measure first with df.info(memory_usage="deep") or df.memory_usage(deep=True) because text columns hide most of their cost otherwise.
- pd.to_numeric with downcast picks the smallest safe numeric type but small types can overflow and float32 loses precision.
- A smaller dtype computes faster because more values fit into a cache line and a SIMD register though the gain for plain numeric math is modest.
- Object dtype is the worst choice for computation even on columns that look numeric. Convert with pd.to_numeric(errors="coerce") right after reading.
- Category dtype shrinks repeated labels dramatically and speeds up groupby because pandas works with small integer codes. In pandas 3 groupby on a category uses observed=True by default.
- bool is the right dtype for flags. Use the nullable boolean dtype when the flag can be missing because astype(bool) turns NaN into True.

