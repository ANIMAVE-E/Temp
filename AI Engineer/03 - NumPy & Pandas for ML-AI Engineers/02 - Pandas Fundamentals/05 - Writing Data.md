# Writing Data

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Pandas Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/writing-data

You just spent the last lesson learning how to get data into pandas from CSV Excel JSON and SQL. Writing data back out is the mirror image of that and it comes up just as often. Maybe you cleaned a messy dataset and need to hand it to a teammate. Maybe a script needs to save its output for a web API to serve later. Maybe you are pushing results into a shared database table. Pandas gives you a matching writer for every reader you already know and just like the readers the writers have a few parameters and gotchas that genuinely matter.

![Writing Data](../images/writing-data/1785442118840-26649859.png)

*The mirror image of read_csv: a DataFrame becomes a file in one line.*

---

## 1. Introduction

This lesson covers the four writer functions that mirror the four readers from the last lesson: to_csv to_excel to_json and to_sql. Each one has its own quirks and a couple of them have genuinely common mistakes that trip up beginners and experienced developers alike. By the end you will know how to write clean correct output for whoever or whatever consumes it next.

---

## 2. Writing CSV Files

df.to_csv() is the one you will reach for the most. Point it at a filename and pandas writes your DataFrame out as comma separated text.

```python
import pandas as pd

df = pd.DataFrame({
    "order_id": [1, 2],
    "customer": ["Asha", "Ravi"],
    "total": [42.5, 18.0],
    "order_date": pd.to_datetime(["2026-01-14", "2026-01-15"]),
})

df.to_csv("sales.csv")

print(df.to_csv())   # with no path to_csv returns the text so you can see it
# ,order_id,customer,total,order_date
# 0,1,Asha,42.5,2026-01-14
# 1,2,Ravi,18.0,2026-01-15
```

Look at the first line of that output. It starts with a lone comma and every data line starts with 0 or 1. That leading column is the row index and it is the subject of the very next section. Calling `to_csv()` without a file path is a handy trick while learning because it hands back the exact text that would have gone into the file.

---

### 2.1 The index=False Mistake

Here is the single most common mistake beginners make with to_csv. By default pandas writes your DataFrame's row index as an extra column in the output file usually labeled Unnamed: 0 when you read it back. Nobody wants that column. It was never data it was just pandas' internal row labeling and now it is permanently baked into your CSV.

![The index=False Mistake](../images/writing-data/1785442118840-55533024.png)

*Nobody asked for this column. It is the row index written out by accident.*

```python
df.to_csv("sales.csv")
print(pd.read_csv("sales.csv").columns.tolist())
# ['Unnamed: 0', 'order_id', 'customer', 'total', 'order_date']
```

The fix is one keyword argument and you should treat it as the default you always reach for unless you have a specific reason to keep the index.

```python
df.to_csv("sales.csv", index=False)
print(pd.read_csv("sales.csv").columns.tolist())
# ['order_id', 'customer', 'total', 'order_date']
```

![The index=False Mistake](../images/writing-data/1785442119052-569492173.png)

*This is what you actually want almost every time.*

> **Make index=False a habit**
> 
> Ask yourself before every to_csv call: does the row index actually mean something I need to keep like a date or an ID? If not always pass index=False. It will save you a cleanup step every single time you read the file back.

---

### 2.2 Encoding for Non ASCII Text

Good news first. `to_csv` already writes UTF-8 by default on every operating system so names in Hindi Tamil or Bengali and symbols like ₹ are saved correctly without any extra argument. The real trouble starts when someone opens that file by double clicking it in Excel on Windows. Excel often guesses an older encoding for plain UTF-8 files and the Devanagari names and rupee symbols turn into junk like à¤….

```python
hindi = pd.DataFrame({"city": ["मुंबई", "दिल्ली"], "price": ["₹499", "₹799"]})

hindi.to_csv("cities.csv", index=False)                         # UTF-8 by default
hindi.to_csv("cities_excel.csv", index=False, encoding="utf-8-sig")  # UTF-8 plus a marker Excel looks for

print(open("cities_excel.csv", "rb").read()[:3])   # b'\xef\xbb\xbf'
print(pd.read_csv("cities_excel.csv"))
#      city price
# 0   मुंबई  ₹499
# 1  दिल्ली  ₹799
```

The `utf-8-sig` encoding is still UTF-8. It only adds three invisible bytes called a byte order mark at the very start of the file. Excel sees that marker and reads the text correctly. pandas strips the marker when it reads the file back so your Python code is not affected. Use plain UTF-8 for files that other programs read and `utf-8-sig` when you know a person will open the CSV in Excel.

---

## 3. Writing Excel Files

df.to_excel() writes a DataFrame out as an Excel workbook. It needs an extra engine package installed alongside pandas usually `openpyxl` (run `pip install openpyxl` once) and `xlsxwriter` works too. pandas itself does not know how to speak the xlsx format.

```python
df.to_excel("report.xlsx", sheet_name="Sales", index=False)
```

![Writing Excel Files](../images/writing-data/1785442119054-60888358.png)

*One DataFrame one sheet one call.*

---

### 3.1 Writing Multiple Sheets Correctly

Say you have two DataFrames one for sales and one for costs and you want both in the same workbook on separate sheets. Calling to_excel twice on the same filename does NOT do what you might expect.

![Writing Multiple Sheets Correctly](../images/writing-data/1785442119055-507850422.png)

*The second call replaces the whole file. The first sheet is gone.*

```python
df_sales = pd.DataFrame({"month": ["Jan", "Feb"], "sales": [52000, 61000]})
df_costs = pd.DataFrame({"month": ["Jan", "Feb"], "costs": [31000, 35000]})

df_sales.to_excel("report.xlsx", sheet_name="Sales")
df_costs.to_excel("report.xlsx", sheet_name="Costs")
# report.xlsx now only has the Costs sheet. Sales is gone.
```

> **Repeated to_excel calls overwrite the file**
> 
> Each call to to_excel opens a brand new file on that path by default. It does not know a previous call already put a sheet there. The second call replaces the entire file. If you really need to add a sheet to an existing workbook later open the writer with `pd.ExcelWriter("report.xlsx", mode="a", engine="openpyxl")` which appends instead of starting fresh.

The correct way to write multiple sheets to one file is a pd.ExcelWriter context manager that keeps the file open across multiple writes.

```python
with pd.ExcelWriter("report.xlsx") as writer:
    df_sales.to_excel(writer, sheet_name="Sales", index=False)
    df_costs.to_excel(writer, sheet_name="Costs", index=False)
```

![Writing Multiple Sheets Correctly](../images/writing-data/1785442119055-301143497.png)

*Both sheets survive because the writer stays open across both calls.*

---

## 4. Writing JSON Files

df.to_json() converts a DataFrame into JSON that matters constantly when your output needs to be consumed by a web API a JavaScript frontend or basically anything outside the Python ecosystem.

The orient parameter controls the shape of the output JSON. There are several options but records is by far the most common and the most interoperable since it produces a plain list of objects one per row that is exactly what most APIs expect.

```python
df.to_json("orders.json", orient="records", date_format="iso")
print(df[["order_id", "total"]].to_json(orient="records"))
# [{"order_id":1,"total":42.5},{"order_id":2,"total":18.0}]
```

![Writing JSON Files](../images/writing-data/1785442119056-721222933.png)

*One object per row. This is the shape almost every API expects.*

| Orient value | Output shape |
|---|---|
| records | A list of objects one per row (most common most portable) |
| columns | A dict of column name to a dict of index to value |
| index | A dict of index to a dict of column name to value |
| split | A dict with separate columns index and data arrays |

---

### 4.1 Dates in JSON Output

JSON has no date type so pandas has to turn every datetime into something else. By default it writes dates as numbers counting milliseconds since 1 January 1970. That is called epoch time and a frontend developer who receives `1768348800000` instead of a readable date will not be happy. Pass `date_format="iso"` to get proper ISO 8601 strings.

```python
print(df[["order_id", "order_date"]].to_json(orient="records"))
# [{"order_id":1,"order_date":1768348800000},{"order_id":2,"order_date":1768435200000}]

print(df[["order_id", "order_date"]].to_json(orient="records", date_format="iso"))
# [{"order_id":1,"order_date":"2026-01-14T00:00:00.000"},{"order_id":2,"order_date":"2026-01-15T00:00:00.000"}]
```

pandas 3 already prints a warning when you rely on the epoch default because a future version will switch the default to ISO strings. Setting `date_format="iso"` yourself silences the warning and keeps your output stable across versions.

---

## 5. Writing to a SQL Database

df.to_sql() writes a DataFrame back into a database table using the same kind of SQLAlchemy connection or engine object you would use with read_sql.

```python
# pip install sqlalchemy "psycopg[binary]"   (one time setup)
from sqlalchemy import create_engine

engine = create_engine("postgresql+psycopg://user:pass@localhost/mydb")
df.to_sql("orders", engine, if_exists="append", index=False)
```

![Writing to a SQL Database](../images/writing-data/1785442119057-238935683.png)

*The same connection machinery as read_sql just flowing the other direction.*

---

### 5.1 The if_exists Parameter

if_exists tells pandas what to do if the target table already exists and picking the wrong one can genuinely destroy data.

| if_exists value | Behavior |
|---|---|
| fail | Raises an error if the table already exists (the safe default) |
| replace | Drops the existing table entirely and recreates it from this DataFrame |
| append | Adds these rows onto the end of the existing table |
| delete_rows | Empties the existing table but keeps its columns types and indexes then inserts these rows (added in pandas 3) |

![The if_exists Parameter](../images/writing-data/1785442119057-672813554.png)

*Every row that was already in that table is gone the moment this runs.*

![The if_exists Parameter](../images/writing-data/1785442119058-665584950.png)

*This is almost always what you actually meant to do.*

> **replace is destructive**
> 
> if_exists="replace" does not merge or update it drops the whole table and rebuilds it from scratch using only the rows in your current DataFrame. If that table had other data you were not tracking in this script it is gone. Default to append or fail unless you are certain replace is what you want. Note that replace also rebuilds the table structure from the DataFrame dtypes so any primary key or index that a database admin created on that table is lost. When you want to refresh all the rows but keep the table definition use `delete_rows` instead.

---

### 5.2 Try It with SQLite

You can see every `if_exists` behaviour on your own laptop with Python's built in `sqlite3` module. `to_sql` accepts a sqlite3 connection directly and returns the number of rows it wrote.

```python
import sqlite3

conn = sqlite3.connect(":memory:")

print(df.to_sql("orders", conn, index=False))                     # 2
print(df.to_sql("orders", conn, if_exists="append", index=False)) # 2
print(pd.read_sql("SELECT COUNT(*) AS n FROM orders", conn))
#    n
# 0  4

try:
    df.to_sql("orders", conn, index=False)   # default if_exists="fail"
except ValueError as e:
    print(e)   # Table 'orders' already exists.

conn.close()
```

The first call created the table. The append call added the same two rows again so the count is now 4. Appending twice is the classic way duplicate rows sneak into a database table when a script is rerun. The last call hit the safe default and refused to touch the existing table.

---

## 6. Choosing the Right Output Format

The right format depends entirely on who or what reads the output next.

| Downstream consumer | Best format |
|---|---|
| A person opening it manually | Excel (to_excel) |
| Another Python script using pandas | Parquet (to_parquet) or CSV (to_csv) if it must be plain text |
| A web API or JavaScript frontend | JSON (to_json orient records) |
| A shared database other systems query | SQL (to_sql) |

---

### 6.1 Why Parquet Beats CSV Between Python Scripts

CSV is plain text so it forgets every dtype. A datetime column comes back as text and you must remember to pass `parse_dates` on every read. Parquet is a binary columnar format that stores the dtype of each column along with the data. It is also compressed and much faster to read for large files. It needs the `pyarrow` package.

```python
orders = pd.DataFrame({
    "order_id": [101, 102, 103],
    "customer": ["Asha", "Ravi", "Meera"],
    "total": [1250.5, 899.0, 2100.0],
    "order_date": pd.to_datetime(["2026-01-14", "2026-01-15", "2026-01-16"]),
})

orders.to_csv("orders.csv", index=False)
orders.to_parquet("orders.parquet", index=False)

print(pd.read_csv("orders.csv")["order_date"].dtype)          # str
print(pd.read_parquet("orders.parquet")["order_date"].dtype)  # datetime64[us]
```

The CSV round trip lost the date type while Parquet kept it. For files that only people open stick with CSV or Excel. For data that moves between your own pipelines and notebooks Parquet saves you a whole class of type bugs.

![Choosing the Right Output Format](../images/writing-data/1785442119058-559328739.png)

*Same DataFrame different exit depending on the audience.*

---

## 7. Worked Example: Writing for Two Different Consumers

Say you just finished cleaning an orders DataFrame. A teammate wants a CSV to poke around in manually and a separate internal API needs to serve the same data as JSON. You write it out correctly for both in a couple of lines.

```python
clean_orders = df[["order_id", "customer", "total", "order_date"]]

clean_orders.to_csv("orders_clean.csv", index=False)

clean_orders.to_json("orders_clean.json", orient="records", date_format="iso")

print(open("orders_clean.csv").read())
# order_id,customer,total,order_date
# 1,Asha,42.5,2026-01-14
# 2,Ravi,18.0,2026-01-15

print(open("orders_clean.json").read())
# [{"order_id":1,"customer":"Asha","total":42.5,"order_date":"2026-01-14T00:00:00.000"},{"order_id":2,"customer":"Ravi","total":18.0,"order_date":"2026-01-15T00:00:00.000"}]
```

![Worked Example: Writing for Two Different Consumers](../images/writing-data/1785442119059-190475593.png)

*Same data two correct outputs for two different audiences.*

Notice index=False on the CSV write keeping the output free of an unwanted extra column. On the JSON side orient="records" produces a plain list of row objects and date_format="iso" turns the order dates into readable strings instead of epoch numbers. Any API consumer can parse that without special handling.

---

## 8. Recap

- to_csv writes UTF-8 comma separated text. Always pass index=False unless the index genuinely means something and use utf-8-sig when the file will be opened in Excel.
- to_excel needs openpyxl or xlsxwriter. Use a pd.ExcelWriter context manager to write multiple sheets to one file never repeated to_excel calls.
- to_json with orient=records produces the most portable API friendly output shape. Add date_format=iso so dates come out as readable strings.
- to_sql writes into a database table through a SQLAlchemy engine or a sqlite3 connection. Choose if_exists carefully since replace deletes existing data and its table structure.
- to_parquet keeps dtypes and is the best choice for data passed between your own Python scripts.
- Pick the output format based on who reads it next not out of habit.

