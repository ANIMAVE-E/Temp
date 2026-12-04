# Selecting Columns

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Pandas Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/selecting-columns

You already got a quick taste of single bracket versus double bracket column selection back in the DataFrame lesson. That was enough to get you moving but selecting columns has a lot more depth once your DataFrames get wider and messier as real ones almost always do. A raw export from an app or a feature table for a model can easily have fifty or more columns and you rarely want all of them at once. This lesson goes deep on every practical way to grab the columns you actually want.

![Selecting Columns](../images/selecting-columns/1785442120148-875633920.png)

*The most common early confusion in pandas worth locking in for good.*

Every example below uses the same small orders table. It has ten columns: a numeric customer_id a few text columns a total and a count two numeric feature columns one text feature column and two internal columns you would normally throw away. Run this block first and keep df around for the rest of the lesson.

```python
import pandas as pd

df = pd.DataFrame({
    "customer_id": [101, 102, 103],
    "customer": ["Asha", "Ravi", "Meena"],
    "region": ["North", "South", "West"],
    "total": [1200.0, 850.5, 430.0],
    "count": [3, 2, 1],
    "feature_1": [0.5, 0.1, 0.9],
    "feature_2": [12, 7, 3],
    "feature_note": ["new", "repeat", "new"],
    "internal_id": ["x1", "x2", "x3"],
    "notes": ["", "call back", ""],
})
print(df.shape)
# (3, 10)
```

---

## 1. Single Bracket Versus Double Bracket One More Time

df['total'] with a single column name inside single brackets gives you back a Series which is one dimensional. df[['total']] or df[['total', 'region']] with a list inside the brackets even a list of one gives you back a DataFrame which is two dimensional. The double brackets are really a single set of brackets doing the indexing wrapped around a Python list.

```python
s = df["total"]                      # Series
one_col_df = df[["total"]]           # DataFrame with one column
two_cols = df[["total", "region"]]   # DataFrame with two columns

print(type(s).__name__, s.shape)                    # Series (3,)
print(type(one_col_df).__name__, one_col_df.shape)  # DataFrame (3, 1)
print(type(two_cols).__name__, two_cols.shape)      # DataFrame (3, 2)
```

> **Watch which one you actually need downstream**
> 
> A lot of confusing bugs come from expecting a DataFrame and getting a Series or the other way around. If a later line calls .columns or expects to select further columns you wanted the double bracket form. If a later line does maths on one column like df['total'] * 1.18 for GST the single bracket Series is the natural fit.

### 1.1 Two Mistakes That Raise KeyError

Column names are case sensitive and must match exactly. df['Total'] raises KeyError because the column is called total. The second mistake is forgetting the inner list. df['total', 'region'] without the extra brackets makes Python pass the tuple ('total', 'region') as one single label and pandas looks for one column with that tuple as its name.

```python
try:
    df["Total"]
except KeyError as e:
    print("KeyError", e)
# KeyError 'Total'

try:
    df["total", "region"]
except KeyError as e:
    print("KeyError", e)
# KeyError ('total', 'region')
```

---

## 2. Dot Notation as a Shortcut

For a single column df.total is shorthand for df['total']. It reads nicely and a lot of people default to it in notebooks.

```python
print(df.total.equals(df["total"]))
# True
```

![Dot Notation as a Shortcut](../images/selecting-columns/1785442120149-195826554.png)

*Convenient but with real limits worth knowing before you rely on it everywhere.*

---

### 2.1 Where Dot Notation Breaks

Dot notation only works when the column name is a valid Python identifier and does not collide with something else on the DataFrame object. Three real situations where it fails:

- A column name with a space or special character like 'Order Total' that is not valid Python syntax after a dot.
- A column name that matches an existing DataFrame method or attribute like 'count' or 'sum' where df.count gives you the method instead of your column.
- Creating a brand new column. df.new_col = values does not create a column the way df['new_col'] = values does. It just sets a regular Python attribute on the object. Pandas prints a UserWarning about it and the column never appears in df.columns.

![Where Dot Notation Breaks](../images/selecting-columns/1785442120149-470762690.png)

*This is a syntax error not a runtime surprise so at least it fails loudly.*

![Where Dot Notation Breaks](../images/selecting-columns/1785442120150-911588984.png)

*This one fails silently and confusingly since df.count is valid syntax it just does not mean what you think.*

```python
print(type(df.count).__name__)   # method, not your column
print(df["count"].tolist())      # [3, 2, 1]

df.order_flag = [1, 0, 1]        # UserWarning: Pandas doesn't allow columns to be created via a new attribute name
print("order_flag" in df.columns)
# False
```

> **Use brackets when in doubt**
> 
> Bracket access always works regardless of the column name and never collides with a DataFrame method. Treat dot notation as a nicety for quick interactive work not something to rely on in real code.

---

## 3. Selecting by Data Type

select_dtypes() grabs every column matching a given type. It is genuinely one of the most useful column selection tools once you are prepping data for a model or a statistical function that only accepts numbers. include keeps the matching columns and exclude drops them.

```python
numeric_only = df.select_dtypes(include="number")
print(numeric_only.columns.tolist())
# ['customer_id', 'total', 'count', 'feature_1', 'feature_2']

text_only = df.select_dtypes(include="str")
print(text_only.columns.tolist())
# ['customer', 'region', 'feature_note', 'internal_id', 'notes']
```

![Selecting by Data Type](../images/selecting-columns/1785442120150-379492157.png)

*One call to strip out everything that is not a number.*

> **Text columns are str in pandas 3 not object**
> 
> In pandas 2 and older text columns had the object dtype so tutorials write select_dtypes(include='object'). Pandas 3 stores text in a dedicated str dtype. include='object' still picks those columns up for now but prints a deprecation warning. Write include='str' on pandas 3. If your code must also run on pandas 2 where include='str' is rejected use exclude='number' instead which works on both.

Notice customer_id landed in the numeric list. It is stored as a number but it is an identifier and averaging it means nothing. Type based selection only knows the dtype not the meaning so always look at the list it returns before you hand it to a model.

---

## 4. Selecting by Column Name Pattern

When you have many similarly named columns .filter() lets you select by pattern instead of listing every name by hand. like does a plain substring match. regex takes a regular expression so you can be stricter about the exact shape of the name.

```python
feature_cols = df.filter(like="feature_")
print(feature_cols.columns.tolist())
# ['feature_1', 'feature_2', 'feature_note']

matched_cols = df.filter(regex=r"^feature_\d+$")
print(matched_cols.columns.tolist())
# ['feature_1', 'feature_2']
```

![Selecting by Column Name Pattern](../images/selecting-columns/1785442120151-934987116.png)

*Grabs every feature_ column without typing each name out.*

![Selecting by Column Name Pattern](../images/selecting-columns/1785442120151-476183530.png)

*Regex gives you tighter control when a simple substring match is not specific enough.*

filter also has an items argument that takes an exact list of names. Unlike df[[...]] it silently skips names that do not exist instead of raising KeyError. That is handy when some columns are optional but it can also hide a typo so use it on purpose.

```python
print(df.filter(items=["customer", "total", "missing_col"]).columns.tolist())
# ['customer', 'total']
```

---

## 5. Dropping Columns

Sometimes it is easier to say what you do not want than to list everything you do. .drop(columns=[...]) removes specific columns and returns a new DataFrame with the rest. The original df is not changed unless you assign the result back.

```python
trimmed = df.drop(columns=["internal_id", "notes"])
print(trimmed.columns.tolist())
# ['customer_id', 'customer', 'region', 'total', 'count', 'feature_1', 'feature_2', 'feature_note']

print(df.shape)
# (3, 10)  the original still has all ten columns
```

![Dropping Columns](../images/selecting-columns/1785442120151-868873630.png)

*The inverse operation of selecting: say what to remove instead of what to keep.*

Dropping a column that does not exist raises KeyError. When you write a cleaning step that should work on files where a column may or may not be present pass errors='ignore'. You will also see inplace=True in older code. It usually saves no memory or time and under the copy on write model that pandas 3 uses plain assignment like df = df.drop(...) is the clearer habit.

```python
try:
    df.drop(columns=["not_there"])
except KeyError as e:
    print("KeyError", e)
# KeyError "['not_there'] not found in axis"

print(df.drop(columns=["not_there"], errors="ignore").shape)
# (3, 10)
```

---

## 6. Reordering Columns

Selecting columns with an explicit list also reorders them since the result follows the order you asked for not the original order in the DataFrame.

```python
reordered = df[["region", "total", "customer"]]
print(reordered)
#   region   total customer
# 0  North  1200.0     Asha
# 1  South   850.5     Ravi
# 2   West   430.0    Meena
```

![Reordering Columns](../images/selecting-columns/1785442120152-797418644.png)

*A useful side effect of list based selection: you control the final column order for free.*

To move just one column to the front without typing every other name build the list with a comprehension. For a run of neighbouring columns the label slice you learned in the loc and iloc lesson also works and includes both ends.

```python
cols = ["customer"] + [c for c in df.columns if c != "customer"]
print(df[cols].columns.tolist()[:3])
# ['customer', 'customer_id', 'region']

print(df.loc[:, "total":"feature_2"].columns.tolist())
# ['total', 'count', 'feature_1', 'feature_2']
```

---

## 7. Worked Example: Isolating Feature Columns

Say you have a wide DataFrame from a machine learning pipeline with dozens of feature_ columns alongside a few metadata columns like customer_id and signup_date. Before feeding this into a model you want just the numeric feature columns. Neither tool alone gets you there with our sample table.

```python
numeric_features = df.select_dtypes(include="number")
print(numeric_features.columns.tolist())
# ['customer_id', 'total', 'count', 'feature_1', 'feature_2']  customer_id sneaks in

feature_family = df.filter(like="feature_")
print(feature_family.columns.tolist())
# ['feature_1', 'feature_2', 'feature_note']  a text column sneaks in

model_ready = df.filter(like="feature_").select_dtypes(include="number")
print(model_ready)
#    feature_1  feature_2
# 0        0.5         12
# 1        0.1          7
# 2        0.9          3
```

![Worked Example: Isolating Feature Columns](../images/selecting-columns/1785442120152-555502011.png)

*Combining a type filter with a name pattern filter gets you exactly the model ready subset.*

The type filter alone lets the customer_id identifier through and the name filter alone lets the text column feature_note through. Chaining the two keeps only columns that pass both tests. In a real project you would then save model_ready.columns to a list so the exact same columns are selected again at prediction time.

---

## 8. Recap

- Single bracket returns a Series. A double bracket list returns a DataFrame even for one column.
- Column names are case sensitive and df['a', 'b'] without the inner list raises KeyError.
- Dot notation is convenient but breaks on spaces special characters and method name collisions and it cannot create columns.
- select_dtypes filters columns by type. Use include='str' for text on pandas 3 and check that numeric IDs did not sneak in.
- .filter(like=...) .filter(regex=...) and .filter(items=...) select columns by name.
- .drop(columns=[...]) is the inverse of selecting and an explicit selection list also reorders columns.
- The next lesson covers handling missing values which is the first real cleaning step once you have the columns you need.

