# Renaming Columns

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Pandas Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/renaming-columns

Real data almost never arrives with column names you want to type again and again. You get 'Order Total' and 'Cust Name ' with a stray space or a CSV with no header row at all. Fixing names at the start saves you from fighting awkward column names for the rest of your analysis. Pandas makes it quick.

Clean names matter more than they look. A name with spaces cannot be used with dot access (df.order_total). A trailing space turns df['region'] into a KeyError that is hard to spot. Libraries further down the line such as scikit-learn pipelines and SQL exports also expect simple and consistent names. Most teams settle on one convention and snake_case (lowercase words joined by underscores) is the usual choice in Python.

![Renaming Columns](../images/renaming-columns/1785442121236-98273054.png)

*The most direct way to fix a handful of specific column names.*

---

## 1. Renaming Specific Columns

rename() takes a dict that maps old column names to new ones. Only the columns you mention get renamed. Everything else stays as it is.

```python
import pandas as pd

df = pd.DataFrame({"Order Total": [499, 1250], "Cust Name": ["Meera", "Faizan"], "region": ["West", "North"]})

renamed = df.rename(columns={"Order Total": "total", "Cust Name": "customer"})
print(renamed.columns.tolist())
print(df.columns.tolist())
```

```text
['total', 'customer', 'region']
['Order Total', 'Cust Name', 'region']
```

![Renaming Specific Columns](../images/renaming-columns/1785442121237-295152042.png)

*Like most pandas methods this does not touch the original DataFrame unless you tell it to.*

> **rename does not change the original by default**
> 
> rename() returns a new DataFrame. The second print shows that df still has its old names. This follows the general pandas habit of preferring operations that return a new object. rename() also accepts inplace=True but reassigning the result with df = df.rename(...) is the common and recommended style. It works in method chains and makes it obvious where the change happened.

![Renaming Specific Columns](../images/renaming-columns/1785442121237-206406522.png)

*The reassignment style keeps your code easier to trace that is why it is the more common convention.*

### 1.1 Typos Fail Silently

If a key in your dict does not match any column rename() quietly ignores it. A typo such as 'Cust_Name' instead of 'Cust Name' leaves the column unchanged and raises no error. Pass errors='raise' when you want pandas to complain about missing keys.

```python
import pandas as pd

df = pd.DataFrame({"Order Total": [499, 1250], "Cust Name": ["Meera", "Faizan"]})

print(df.rename(columns={"Cust_Name": "customer"}).columns.tolist())

try:
    df.rename(columns={"Cust_Name": "customer"}, errors="raise")
except KeyError as e:
    print("KeyError:", e)
```

```text
['Order Total', 'Cust Name']
KeyError: "['Cust_Name'] not found in axis"
```

### 1.2 Renaming With a Function

Instead of a dict you can pass a function. pandas calls it once for every column name and uses the return value as the new name.

```python
import pandas as pd

df = pd.DataFrame({"Order Total": [499], "Cust Name": ["Meera"]})
print(df.rename(columns=str.upper).columns.tolist())
```

```text
['ORDER TOTAL', 'CUST NAME']
```

---

## 2. Renaming Every Column At Once

When you want to replace every column name it is simpler to assign a new list to df.columns than to build a rename dict. This comes up often after reading a CSV that has no header row. With header=None pandas names the columns 0 1 2 and so on.

```python
import io

import pandas as pd

raw = io.StringIO("5001,Meera,499,West\n5002,Faizan,1250,North\n")
df = pd.read_csv(raw, header=None)
print(df.columns.tolist())

df.columns = ["order_id", "customer", "total", "region"]
print(df)
```

```text
[0, 1, 2, 3]
   order_id customer  total region
0      5001    Meera    499   West
1      5002   Faizan   1250  North
```

![Renaming Every Column At Once](../images/renaming-columns/1785442121237-269460944.png)

*Fast when you are renaming everything not just a couple of columns.*

For a headerless file you can also pass the names straight to the reader. That does the same job in one step.

```python
df = pd.read_csv("orders.csv", header=None, names=["order_id", "customer", "total", "region"])
```

> **The new list must match the existing column count exactly**
> 
> If your new list has a different length from the number of existing columns pandas raises a ValueError instead of guessing what you meant. Assigning a list also depends on order. Put names in the wrong order and pandas will happily label the total column as region. Use rename() with a dict whenever you are not replacing every column.

```python
import pandas as pd

df = pd.DataFrame({"a": [1], "b": [2], "c": [3]})
try:
    df.columns = ["x", "y"]
except ValueError as e:
    print("ValueError:", e)
```

```text
ValueError: Length mismatch: Expected axis has 3 elements, new values have 2 elements
```

![Renaming Every Column At Once](../images/renaming-columns/1785442121237-581414210.png)

*Always double check df.shape[1] matches the length of your new list first.*

---

## 3. Cleaning Up Messy Column Names Programmatically

A very common real world pattern is to clean every column name in one pass. df.columns is a pandas Index of strings and it has a .str accessor just like a text column. The accessor gives you vectorised string methods such as lower() strip() and replace() that run on every name at once. You will meet the full set of these methods in the String Operations lesson of Module 4.

```python
df.columns = df.columns.str.lower().str.strip().str.replace(" ", "_")
```

![Cleaning Up Messy Column Names Programmatically](../images/renaming-columns/1785442121237-679470836.png)

*One line fixes case whitespace and spacing across every column at once.*

The one liner above replaces each single space with an underscore. When a name has two spaces in a row ('Cust  Name') you get a double underscore. A regular expression that matches one or more whitespace characters handles that case.

```python
import pandas as pd

df = pd.DataFrame({" Order Total": [499], "Cust  Name": ["Meera"], "Region ": ["West"]})

df.columns = df.columns.str.strip().str.lower().str.replace(r"\s+", "_", regex=True)
print(df.columns.tolist())
```

```text
['order_total', 'cust_name', 'region']
```

![Cleaning Up Messy Column Names Programmatically](../images/renaming-columns/1785442121238-444764529.png)

*This is what most real world column cleanup actually looks like.*

> **Watch for name collisions**
> 
> Cleaning can turn two different names into the same one. pandas allows duplicate column names. df['first_name'] then returns a DataFrame with both columns instead of a Series and later code breaks in confusing ways. Check df.columns.duplicated().any() after any bulk rename.

```python
import pandas as pd

df = pd.DataFrame({"First Name": ["Meera"], "first name": ["Faizan"]})
df.columns = df.columns.str.lower().str.replace(" ", "_")
print(df.columns.tolist())
print(df.columns.duplicated().any())
print(type(df["first_name"]).__name__)
```

```text
['first_name', 'first_name']
True
DataFrame
```

---

## 4. Renaming the Index

rename_axis() sets the name of the index (the label printed above the row labels). It does not change the row labels themselves. To change individual row labels use rename(index={...}) instead. Naming the index is worth doing once it carries real meaning such as a customer_id. That name is kept when you call reset_index() and becomes the new column's name.

```python
import pandas as pd

df = pd.DataFrame(
    {"total": [499, 1250]},
    index=pd.Index(["C001", "C002"]),
)

df = df.rename_axis("customer_id")
print(df)
print(df.rename(index={"C001": "C101"}).index.tolist())
```

```text
             total
customer_id       
C001           499
C002          1250
['C101', 'C002']
```

![Renaming the Index](../images/renaming-columns/1785442121238-687235409.png)

*Useful once your index is a real identifier not just a default range.*

---

## 5. Adding a Prefix or Suffix

Sometimes you do not want new names. You want to tag every name so you know where a column came from. add_prefix() and add_suffix() do this for every column in one call. This is handy before joining two tables that share column names. Without the suffix a merge would produce orders_x and orders_y which tell you nothing about the month.

```python
import pandas as pd

march = pd.DataFrame({"customer_id": ["C001", "C002"], "orders": [3, 5], "spend": [1497, 2600]})
april = pd.DataFrame({"customer_id": ["C001", "C002"], "orders": [4, 1], "spend": [2100, 450]})

april = april.set_index("customer_id").add_suffix("_apr").reset_index()
march = march.set_index("customer_id").add_suffix("_mar").reset_index()
print(march.merge(april, on="customer_id"))
```

```text
  customer_id  orders_mar  spend_mar  orders_apr  spend_apr
0        C001           3       1497           4       2100
1        C002           5       2600           1        450
```

The customer_id column is moved into the index first so it does not get a suffix and can still be used as the join key. You will use merge properly in Module 3. For now notice how clear the suffixed names make the joined table. Feature tables for ML models are often built this way with one suffix per time window.

---

## 6. Worked Example: Cleaning a CSV's Column Names

Say you read a CSV and end up with columns like ' Order Total' and 'CustName' and 'Region '. A single cleanup pass handles the general mess. A targeted rename then fixes the one column that still needs a clearer name.

```python
import pandas as pd

df = pd.DataFrame({" Order Total": [499, 1250], "CustName": ["Meera", "Faizan"], "Region ": ["West", "North"]})

df.columns = df.columns.str.lower().str.strip().str.replace(" ", "_")
print(df.columns.tolist())

df = df.rename(columns={"custname": "customer_name"})
print(df.columns.tolist())
```

```text
['order_total', 'custname', 'region']
['order_total', 'customer_name', 'region']
```

![Worked Example: Cleaning a CSV's Column Names](../images/renaming-columns/1785442121238-626121580.png)

*A cleanup pass handles the bulk of the mess a targeted rename finishes the job.*

Lowercasing and stripping turn ' Order Total' into 'order total' and the replace call turns it into 'order_total'. 'CustName' has no space to replace so it becomes 'custname' which is hard to read. The explicit rename fixes that last one.

![Worked Example: Cleaning a CSV's Column Names](../images/renaming-columns/1785442266505-601361364.png)

*Both techniques together that is exactly how you would do this in a real script.*

---

## 7. Recap

- rename(columns={...}) renames specific columns and returns a new DataFrame by default.
- rename() ignores keys that do not match unless you pass errors='raise'. It also accepts a function such as str.upper.
- Assigning a list to df.columns replaces every name at once. The list length must match and the order must be right.
- df.columns.str gives you string methods for cleaning every name in one pass. A regex replace handles repeated spaces.
- Check df.columns.duplicated().any() after bulk cleaning so two columns do not end up with the same name.
- rename_axis() names the index. rename(index={...}) changes row labels.
- add_prefix() and add_suffix() tag every column name which keeps joined tables readable.
- Combine a programmatic cleanup pass with a targeted manual rename for the best of both.

