# Map

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Data Manipulation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/dataframe-map

You already met `apply()` the do anything hammer for running a function across a Series or a whole DataFrame. `map()` looks similar at first glance same dot syntax same idea of running something across every value and that similarity is exactly what causes confusion. `map()` is narrower than `apply()` on purpose and that narrowness is the whole point. It does fewer things but it does one of them translating values through a lookup better than anything else in pandas. This lesson pins down exactly what `map()` can and cannot do and gives you a clear rule for when to reach for it instead of `apply()`.

- Series.map() takes a function or a dict or another Series. DataFrame.map() also exists (pandas 2.1 and later) but it only takes a function and runs it on every single cell.
- map() can take a plain function exactly like apply() does for simple elementwise work.
- map() can also take a dict or another Series turning it into a lookup and translate tool that apply() has no direct equivalent for.

---

## 1. Series.map Versus DataFrame.map

Start with the structural point because it is the thing most people get wrong first. map() lives in two places and the two versions are not equally powerful. `Series.map()` is the full version. It accepts a function or a dict or another Series. `DataFrame.map()` was added in pandas 2.1 as the new name for the old `applymap()` method. applymap() was deprecated at that point and pandas 3 has removed it. DataFrame.map() accepts only a function and runs that function on every single cell of the table one value at a time. Hand it a dict and you get a TypeError instead of a lookup.

| Structure | map() | apply() |
|---|---|---|
| Series | Yes with a function or a dict or a Series lookup | Yes value by value |
| DataFrame | Yes but only with a function that runs on every cell (pandas 2.1 and later) | Yes row wise or column wise |

```python
import pandas as pd

s = pd.Series(['A', 'P', 'C'])
print(s.map(str.lower).tolist())   # Series.map with a function
# ['a', 'p', 'c']

df = pd.DataFrame({'status': ['A', 'P', 'C'], 'city': ['Pune', 'Delhi', 'Goa']})
print(df.map(str.lower))           # DataFrame.map runs str.lower on every cell
#   status   city
# 0      a   pune
# 1      p  delhi
# 2      c    goa

try:
    df.map({'A': 'Active'})        # a dict is not allowed on DataFrame.map
except TypeError as e:
    print("TypeError:", e)
# TypeError: the first argument must be callable
```

So the dict and Series lookup tricks in the rest of this lesson belong to `Series.map()` only. When you need a lookup on one column pick that column out first with `df['status'].map(...)` since a single column is just a Series. When you need the same substitution across many columns at once use `replace()` which section 5 introduces. Also remember that DataFrame.map() runs your function on every cell of every column. A string method like str.lower will fail the moment it meets a numeric column so select the right columns first.

In practice that column selection step is by far the most common way map() actually shows up in real code. Nobody builds a bare Series just to call map() on it they pull one column out of a DataFrame first then map that.

```python
print(df['status'].map(str.lower).tolist())   # one column is a Series so the full Series.map works
# ['a', 'p', 'c']
```

---

## 2. Map With A Function

The simplest form of `map()` takes a function and runs it once per value in the Series the exact same shape of work `Series.apply()` does. Each call gets one value plain and simple and whatever that call returns becomes the corresponding value in the new Series.

![Map With A Function](../images/dataframe-map/1785442268978-864083366.png)

*Nothing fancy here one value goes in one value comes back for every row.*

```python
prices = pd.Series([120, 145, 98, 210])

with_tax = prices.map(lambda x: round(x * 1.18, 2))
print(with_tax)
# 0    141.60
# 1    171.10
# 2    115.64
# 3    247.80
# dtype: float64
```

A named function works exactly the same way as a lambda pandas does not care which one you hand it only that it accepts one value and returns one value.

```python
def tag_price(x):
    return 'expensive' if x > 150 else 'cheap'

prices.map(tag_price)
# 0        cheap
# 1        cheap
# 2        cheap
# 3    expensive
# dtype: str
```

> **This part overlaps with apply on purpose**
> 
> For this narrow one Series one function case map(func) and apply(func) genuinely produce the same result. If this were all map() could do there would be little reason to learn it separately from apply(). The next section is where the two methods actually pull apart.

One more small but genuinely useful detail: map() takes an optional `na_action` argument. Set it to 'ignore' and any value that is already NaN gets passed straight through untouched skipping your function entirely instead of feeding NaN into it and possibly blowing up.

```python
values = pd.Series([1.0, None, 3.0])

values.map(lambda x: x * 10, na_action='ignore')
# 0    10.0
# 1     NaN
# 2    30.0
# dtype: float64
```

---

## 3. Map With A Dictionary

Here is the part that makes `map()` worth knowing on its own. Hand it a dict instead of a function and pandas treats every value in the Series as a key looks that key up in the dict and replaces it with the matching value. It is a translation table applied to an entire column in one line and it is one of the most common patterns you will write against real world data.

---

### 3.1 Translating Codes Into Labels

Say you are working with order data straight out of a database and the status column only stores short codes 'A' for active 'P' for pending 'C' for cancelled. Codes like that are great for storage and terrible for a report someone actually has to read. A dict passed to map() fixes that in one line.

```python
status = pd.Series(['A', 'P', 'C', 'A'])
label_map = {'A': 'Active', 'P': 'Pending', 'C': 'Cancelled'}

status.map(label_map)
# 0       Active
# 1      Pending
# 2    Cancelled
# 3       Active
# dtype: str
```

![Translating Codes Into Labels](../images/dataframe-map/1785442268979-262569562.png)

*Each short code walks straight to its readable label one dict entry per code.*

| Raw code | Mapped label |
|---|---|
| A | Active |
| P | Pending |
| C | Cancelled |

Notice the dtype on that result: str. pandas 3 stores text in its own string dtype by default so a Series of labels shows dtype str (older pandas versions showed object here). If your codes and the dict values were both numbers map() would give a numeric result instead. One catch is worth knowing now and the next section explains it fully. A key that is missing from the dict produces NaN and NaN is a float so a column of whole numbers quietly turns into float64.

```python
nums = pd.Series([1, 2, 3])
print(nums.map({1: 10, 2: 20}))   # 3 has no entry in the dict
# 0    10.0
# 1    20.0
# 2     NaN
# dtype: float64
```

---

### 3.2 What Happens When A Key Is Missing

Real data is never as clean as the example above. Sooner or later a status code shows up that your dict was never told about maybe a new code someone added upstream maybe a typo. When that happens map() does not raise a KeyError and does not stop the whole operation. It quietly drops in a NaN for that one value and keeps going.

```python
status = pd.Series(['A', 'P', 'X', 'C'])
label_map = {'A': 'Active', 'P': 'Pending', 'C': 'Cancelled'}

status.map(label_map)
# 0       Active
# 1      Pending
# 2          NaN
# 3    Cancelled
# dtype: str
```

![What Happens When A Key Is Missing](../images/dataframe-map/1785442269790-857471379.png)

*No key no error just a silent NaN sitting in the result.*

Notice there was no crash no warning printed nothing. The result Series still has four entries it just has a hole where 'X' used to be. If you were expecting every row to translate cleanly and you do not go looking for this that NaN can ride quietly through the rest of a pipeline into a report or a chart before anyone notices something is off.

> **The gotcha worth remembering**
> 
> A dict passed to map() only covers the keys you actually wrote into it. Any value in the Series that is not one of those keys becomes NaN silently every single time. Treat map() with a dict as translating known values not as a safety net that guarantees every row gets handled.

---

## 4. Map With Another Series As A Lookup

map() accepts one more kind of argument a Series used as a lookup table instead of a plain dict. The idea is identical to the dict case only the source of the lookup changes. Pandas treats the lookup Series' index as the set of keys and its values as what gets substituted in then aligns every value in your original Series against that index.

```python
codes = pd.Series(['A', 'P', 'C'])
lookup = pd.Series({'A': 'Active', 'P': 'Pending', 'C': 'Cancelled'})

codes.map(lookup)
# 0       Active
# 1      Pending
# 2    Cancelled
# dtype: str
```

![Map With Another Series As A Lookup](../images/dataframe-map/1785442269791-153131574.png)

*Same spirit as a dict the lookup Series' index does the work a dict's keys would.*

| Lookup source | Keys come from | Values come from |
|---|---|---|
| A dict | The dict's keys | The dict's values |
| A Series | The lookup Series' index | The lookup Series' values |

Because the lookup is a real Series the same alignment by index rules from earlier lessons apply here too. If a value in your original Series has no matching label in the lookup Series' index you get exactly the same NaN behavior you just saw with a dict.

```python
codes = pd.Series(['A', 'P', 'H'])
lookup = pd.Series({'A': 'Active', 'P': 'Pending', 'C': 'Cancelled'})

codes.map(lookup)
# 0     Active
# 1    Pending
# 2        NaN
# dtype: str
```

![Map With Another Series As A Lookup](../images/dataframe-map/1785442269792-184842089.png)

*The lookup Series simply has no H in its index so the result is NaN same rule as the dict case.*

A lookup Series is genuinely useful when the translation table itself is something you already have as a Series maybe it came from a groupby result or from reading a small reference table off disk. Building a dict out of it first would just be an extra unnecessary step.

Say you separately built a Series of friendly region names keyed by region code. Mapping a raw region column straight through that Series reuses it as is no dict rebuilding required.

```python
region_names = pd.Series({'north': 'North Region', 'south': 'South Region'})
raw_regions = pd.Series(['north', 'south', 'north'])

raw_regions.map(region_names)
# 0    North Region
# 1    South Region
# 2    North Region
# dtype: str
```

---

## 5. Choosing Between Map Apply And Replace

At this point you have three tools that all sound like they do the same thing. Here is the practical way to decide between them based on what your actual data problem looks like.

| Method | Reach for it when | Works on |
|---|---|---|
| map() | A clean elementwise transform or translating values through a dict or Series lookup | Mainly a single Series (DataFrame.map only runs a function on every cell) |
| apply() | Row level or column level logic or anything too complex for a plain lookup | A Series or a whole DataFrame |
| replace() | Straightforward value substitution where unknown values should stay as they are | A Series or a whole DataFrame |

![Choosing Between Map Apply And Replace](../images/dataframe-map/1785442269792-166562335.png)

*Three close relatives three different jobs pick based on what the task actually needs.*

apply() earns its keep the moment you need access to more than one value at a time comparing two columns in the same row running a rolling calculation or any logic that a flat dict just cannot express. map() is not built for that and trying to force it there usually means you actually wanted apply().

replace() deserves a quick mention since it sits right next to map() in spirit. It also substitutes values based on a mapping you provide and for simple cases it can look almost identical to `series.map(some_dict)`. The difference that matters most in practice is what happens to values the mapping does not mention. replace() leaves them exactly as they were. map() turns them into NaN. replace() also works on a whole DataFrame with a dict which DataFrame.map() cannot do.

```python
status = pd.Series(['A', 'P', 'X', 'C'])
codes_to_labels = {'A': 'Active', 'P': 'Pending', 'C': 'Cancelled'}

print(status.replace(codes_to_labels).tolist())   # unknown 'X' is kept
# ['Active', 'Pending', 'X', 'Cancelled']
print(status.map(codes_to_labels).tolist())       # unknown 'X' becomes NaN
# ['Active', 'Pending', nan, 'Cancelled']
```

![Choosing Between Map Apply And Replace](../images/dataframe-map/1785442269792-652774291.png)

*The whole lesson boiled down to one comparison: map is narrower apply is broader.*

None of this is about one method being better than the others. map() being narrow is exactly what makes it fast to reach for and easy to reason about one Series one lookup done. Save apply() for when the job genuinely needs its extra reach.

---

## 6. Worked Example: Translating Status Codes Into Labels

Pull the whole lesson together with one small realistic scenario. You have an orders table straight from a database and the status column is full of short codes that make sense to a backend system and nothing to a human reading a report. One of the codes 'H' for a manually placed hold was added by another team last month and your lookup dict was never updated to include it.

```python
orders = pd.DataFrame({
    'order_id': [101, 102, 103, 104, 105],
    'status': ['A', 'P', 'C', 'H', 'A'],
})

label_map = {'A': 'Active', 'P': 'Pending', 'C': 'Cancelled'}
orders['status_label'] = orders['status'].map(label_map)
print(orders)
#    order_id status status_label
# 0       101      A       Active
# 1       102      P      Pending
# 2       103      C    Cancelled
# 3       104      H          NaN
# 4       105      A       Active
```

![Worked Example: Translating Status Codes Into Labels](../images/dataframe-map/1785442269793-696629435.png)

*One line adds a whole readable column built straight off the codes already sitting in the table.*

Order 104 is exactly the case from earlier in this lesson its code 'H' has no entry in `label_map` so `status_label` comes back as NaN for that single row. Everything else translated cleanly and nothing crashed that is precisely what makes this easy to miss if you are not specifically looking for it.

---

### 6.1 Catching Unmapped Codes With isna

The fix is one extra line run right after the map checking the new column for NaN with `isna()`. Any row that comes back True there is a row your dict did not account for and you can pull those rows out to look at exactly which raw codes are slipping through.

```python
unmapped = orders[orders['status_label'].isna()]
print(unmapped[['order_id', 'status']])
#    order_id status
# 3       104      H
```

![Catching Unmapped Codes With isna](../images/dataframe-map/1785442269793-694558339.png)

*isna turns a silent gap into a visible list of exactly which rows need attention.*

From here you have a real list to act on add 'H' to `label_map` if it is a legitimate status or flag those rows for someone to look at if it is not. Either way you found it deliberately instead of it surfacing later as a mysterious blank cell in a dashboard.

```python
# a common next step: fill the gap with an explicit fallback instead of leaving NaN
orders['status_label'] = orders['status_label'].fillna('Unknown')
```

> **Make this check a habit**
> 
> Any time you build a dict from a fixed known set of codes and map it against real data run an isna check right afterward. Real data almost always produces a surprise value eventually and catching it at the map step is far cheaper than debugging it three steps later in a report.

That is the full shape of map() a function for simple elementwise work a dict or a Series for lookup and translation and one sharp edge unmapped values turning into NaN that a quick isna check keeps from ever catching you off guard.

