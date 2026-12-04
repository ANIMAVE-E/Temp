# Changing Data Types

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Pandas Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/changing-data-types

You already understand NumPy dtypes deeply int8 through int64 float32 versus float64 and why picking the right one matters. Pandas columns are backed by exactly the same dtype system but real world data adds a wrinkle NumPy alone never has to deal with: columns that SHOULD be numbers or dates but arrive as messy text instead. This lesson is about getting those columns into the type you actually want safely.

![Changing Data Types](../images/changing-data-types/1785442266507-899118178.png)

*When your data is already clean astype is a one line fix.*

Every example in this lesson uses the small orders table below. It is exactly what a CSV export often looks like: four columns that should be a number a whole number a date and a label but all four arrive as text. Each block after this one runs on this df.

```python
import pandas as pd

df = pd.DataFrame({
    "price": ["$1,299.00", "$42.50", "N/A", "$8.99"],
    "quantity": ["2", "5", "1", "3"],
    "order_date": ["15/01/2026", "03/02/2026", "28/02/2026", "not recorded"],
    "status": ["active", "pending", "active", "cancelled"],
})
print(df.dtypes)
# price         str
# quantity      str
# order_date    str
# status        str
# dtype: object
```

---

## 1. astype as the Main Conversion Tool

astype() converts a column to a specified dtype. Pass a dict to convert several columns at once. It returns a new object so assign the result back. The quantity column is clean text so astype works on it straight away.

```python
qty = df["quantity"].astype("int64")
print(qty.tolist(), qty.dtype)
# [2, 5, 1, 3] int64

converted = df.astype({"quantity": "int32"})
print(converted["quantity"].dtype)
# int32
```

Always check df.dtypes before and after a conversion. It takes one line and tells you immediately whether a column is really what you think it is.

---

## 2. When a Numeric Column Is Not Actually Numeric

This is one of the most common gotchas in real pandas work and you already met it in the data inspection lesson. A column that looks like it holds numbers such as ages prices or quantities can silently be stored as text because of a single stray value. A rupee or dollar sign a comma thousands separator or a note like 'N/A' mixed into an otherwise clean column is enough.

```python
print(df["price"].dtype)
# str  even though it looks numeric
```

> **str in pandas 3 object in older versions**
> 
> Pandas 3 gives text columns the dedicated str dtype so that is what you see here. On pandas 2 and older the same column shows up as object. Both mean the same thing for this lesson: the values are text and you cannot do maths on them yet.

---

## 3. Why astype Alone Often Fails on Messy Data

astype() is strict. The moment it hits a value it cannot parse as the target type it raises an error and the whole conversion fails even if every other value in the column was perfectly fine.

![Why astype Alone Often Fails on Messy Data](../images/changing-data-types/1785442266508-177650013.png)

*One bad value ruins the whole conversion when you use astype directly on messy data.*

```python
try:
    df["price"].astype(float)
except ValueError as e:
    print("ValueError:", e)
# ValueError: could not convert string to float: '$1,299.00'
```

---

### 3.1 pd.to_numeric With errors=coerce

pd.to_numeric() is the safer more commonly used real world tool. With errors='coerce' anything it cannot parse becomes NaN instead of blowing up the whole conversion. The rest of the column converts normally.

![pd.to_numeric With errors=coerce](../images/changing-data-types/1785442266508-47477338.png)

*The conversion survives and now you have NaN marking exactly the values that need attention.*

Be careful though. On our raw price column every single value has a dollar sign so every single value fails to parse. Coercion does not crash but it quietly turns the whole column into NaN.

```python
raw_attempt = pd.to_numeric(df["price"], errors="coerce")
print(raw_attempt.tolist())
# [nan, nan, nan, nan]  every value had a $ so every value failed
```

![pd.to_numeric With errors=coerce](../images/changing-data-types/1785442266508-515028791.png)

*This is exactly why the Handling Missing Values lesson comes before this one in the module.*

> **Coercion turns a crash into a decision**
> 
> errors='coerce' does not fix bad data. It converts the problem into missing values you can then handle deliberately with dropna fillna or whatever strategy fits. Always count the NaN values before and after coercing. If the count jumps far beyond the obviously bad entries you need to clean the text first as the worked example in section 7 does.

---

## 4. Converting Text to Dates

pd.to_datetime() converts a text column into a proper datetime64 dtype unlocking date based operations you cannot do on plain strings such as pulling out the month subtracting two dates or filtering a date range.

![Converting Text to Dates](../images/changing-data-types/1785442266508-604389677.png)

*Text that looks like a date becomes a date pandas actually understands.*

Without a format pandas looks at the first value works out a format from it and applies that format to the whole column. Our column has the text 'not recorded' in the last row so a plain call fails with a ValueError and pandas also warns that it guessed a day first format.

---

### 4.1 The format Parameter

If you already know the exact format your dates are in pass format explicitly. The main win is correctness. A date like 01/02/2026 could mean 1 February in India or 2 January in the United States and pandas defaults to month first. Naming the format removes that ambiguity. It also skips the format guessing step which helps a little on large columns.

```python
print(pd.to_datetime(pd.Series(["01/02/2026"])).iloc[0])
# 2026-01-02 00:00:00  read as 2 January

print(pd.to_datetime(pd.Series(["01/02/2026"]), format="%d/%m/%Y").iloc[0])
# 2026-02-01 00:00:00  read as 1 February
```

![The format Parameter](../images/changing-data-types/1785442266508-648782342.png)

*Removes guesswork and speeds up parsing on large columns.*

errors='coerce' works here too turning genuinely unparseable date strings into NaT which is the datetime equivalent of NaN rather than crashing the whole conversion. Combine it with format and our order_date column converts cleanly.

```python
dates = pd.to_datetime(df["order_date"], format="%d/%m/%Y", errors="coerce")
print(dates)
# 0   2026-01-15
# 1   2026-02-03
# 2   2026-02-28
# 3          NaT
# Name: order_date, dtype: datetime64[us]
```

If one column genuinely mixes several formats for example 2026-01-15 in some rows and 15 Jan 2026 in others pass format='mixed' so pandas works out the format for each value separately. It is slower and it still has to guess on ambiguous dates so treat it as a last resort.

---

## 5. The category Dtype

For a column with a small fixed set of repeated values like a status column that only ever holds 'active' 'cancelled' or 'pending' converting to category dtype tells pandas to store each unique value once internally and reference it by a small integer code instead of repeating the full string for every row.

```python
status = df["status"].astype("category")
print(status.cat.categories.tolist())
# ['active', 'cancelled', 'pending']
print(status.cat.codes.tolist())
# [0, 2, 0, 1]
```

![The category Dtype](../images/changing-data-types/1785442266509-636131122.png)

*Perfect fit for any column with a small fixed set of possible values.*

On four rows the saving is invisible. On three lakh rows it is not. Here is the same three labels repeated 100000 times each measured with memory_usage(deep=True) which counts the real bytes used by the strings.

```python
big = pd.Series(["active", "pending", "cancelled"] * 100000)
print(big.memory_usage(deep=True))
# 4600132
print(big.astype("category").memory_usage(deep=True))
# 300179
```

![The category Dtype](../images/changing-data-types/1785442266509-193703199.png)

*On a large DataFrame this can be a genuinely dramatic memory saving.*

That is roughly fifteen times smaller. Exact byte counts vary a little between pandas versions but the size of the gap does not. Do not convert a column like customer name where almost every value is unique though. With that many categories you save nothing.

---

## 6. Nullable Int64 Versus Regular int64

Remember from the Handling Missing Values lesson that a regular NumPy int64 column has no way to represent a missing value. Pandas silently upcasts the whole column to float64 the moment even one NaN needs to fit in it and astype('int64') refuses to convert a column that already has a gap.

![Nullable Int64 Versus Regular int64](../images/changing-data-types/1785442266509-933934150.png)

*The same upcasting gotcha from the earlier lesson now with the fix.*

```python
s = pd.Series([1, None, 3])
print(s.dtype, s.tolist())
# float64 [1.0, nan, 3.0]

try:
    s.astype("int64")
except Exception as e:
    print(type(e).__name__)
# IntCastingNaNError
```

Pandas' nullable integer type written with a capital I as Int64 solves exactly this problem. It can hold a genuine missing value shown as  while staying an integer type and never silently becoming float.

```python
print(s.astype("Int64"))  # capital I, nullable
# 0       1
# 1    <NA>
# 2       3
# dtype: Int64
```

![Nullable Int64 Versus Regular int64](../images/changing-data-types/1785442267408-775783908.png)

*Capital I Int64 versus lowercase int64: one letter a real practical difference.*

| Type | Can hold NaN | Behavior when NaN appears |
|---|---|---|
| int64 (NumPy lowercase) | No | Silently upcasts the whole column to float64 |
| Int64 (pandas nullable capital I) | Yes | Stays an integer type with missing values shown as |

> **Int64 is not the default you opt into it**
> 
> Pandas still defaults to regular NumPy int64 for whole number columns. You have to explicitly convert to the nullable Int64 type when you specifically need to preserve missing integer values without an unwanted float upcast. The same family also has Float64 and boolean and df.convert_dtypes() converts every column to its nullable version in one call.

---

## 7. Worked Example: Cleaning a Messy Price Column

Our price column looks like this: '$1,299.00' '$42.50' 'N/A' '$8.99'. astype alone crashes on the dollar sign and to_numeric alone wipes out every value as section 3.1 showed. The real world fix strips the symbols first and only then coerces so that just the genuinely bad entry becomes NaN.

```python
cleaned = (
    df["price"]
    .str.replace("$", "", regex=False)
    .str.replace(",", "", regex=False)
)
df["price"] = pd.to_numeric(cleaned, errors="coerce")
print(df["price"].tolist(), df["price"].dtype)
# [1299.0, 42.5, nan, 8.99] float64

print(df["price"].isna().sum())
# 1  only the N/A entry, exactly what we expected
```

![Worked Example: Cleaning a Messy Price Column](../images/changing-data-types/1785442267410-401004232.png)

*String cleaning plus coercion together handle almost any messy numeric column you will run into.*

regex=False matters here. In a regular expression $ means end of string so with regex=True the dollar sign would not be removed at all. For rupee prices the same pattern works with .str.replace('₹', '', regex=False). Then finish the other columns the same way: astype('int64') for quantity to_datetime with format for order_date and astype('category') for status. Run df.dtypes once more at the end and you have a table that is ready for the merge and groupby work in the next module.

---

## 8. Recap

- astype() is the direct conversion tool but it crashes the moment it hits an unparseable value.
- pd.to_numeric() and pd.to_datetime() with errors='coerce' are the safer real world defaults turning bad values into NaN or NaT instead of failing the whole conversion. Count the NaN values afterwards so coercion does not hide a cleaning problem.
- The format parameter disambiguates date parsing such as day first Indian dates and skips the guessing step.
- category dtype saves real memory on columns with a small fixed set of repeated values.
- Nullable Int64 preserves missing integer values without the unwanted float upcast that regular NumPy int64 forces.
- Text columns are str in pandas 3 and object in older versions.
- The next module starts with merge where these cleaned columns become the keys you join tables on.

