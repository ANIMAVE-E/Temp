# Reading Data (CSV, Excel, JSON, SQL)

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Pandas Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/reading-data-csv-excel-json-sql

Every data project you will ever work on starts the same way: some data sits somewhere on your laptop in a shared drive in a company database and you need it inside a pandas DataFrame before you can do anything useful with it. That first step getting data in is where this lesson lives. It sounds like a small thing. It is not. Getting the read wrong missing a weird separator letting pandas guess types badly loading a file that is too big to fit in memory causes more real world bugs than almost anything downstream.

![Reading Data CSV Excel JSON SQL](../images/reading-data-csv-excel-json-sql/1785441975212-615293605.png)

*The most common pipeline in all of pandas: a file becomes a DataFrame in one line.*

---

## 1. Introduction

Pandas gives you a dedicated reader function for basically every common data format: `read_csv` `read_excel` `read_json` and `read_sql` plus others like `read_parquet` and `read_html` that work the same way. They all follow the same basic shape: point the function at a source get a DataFrame back. The differences show up in the details the parameters each one accepts the assumptions each one makes about your data and the mistakes each one lets you make if you are not paying attention.

This lesson walks through the four readers you will use the most: CSV Excel JSON and SQL. By the end you will know which parameters actually matter day to day what tends to go wrong with real world messy data and how to read a genuinely messy file correctly in a single call instead of cleaning it up after the fact.

> **Why this matters more than it sounds like it should**
> 
> A huge share of "my model is broken" or "my numbers look wrong" bugs trace back to the very first line of the notebook the read. A column that silently became text instead of numbers a date that got read as a string an index that got duplicated because index_col was left out. Fixing the read is almost always cheaper than debugging everything downstream of it.

---

## 2. Reading CSV Files with read_csv

CSV short for comma separated values is the plainest most common format you will run into. It is just text: rows are lines columns are separated by commas. No formatting no formulas no multiple sheets nothing fancy. That plainness is exactly why it is everywhere. Almost every tool on earth from Excel to a random API to a database export can produce or consume a CSV.

Reading one into pandas is about as simple as it gets.

```python
import pandas as pd

df = pd.read_csv("sales.csv")
print(df.head())
```

That single line opens the file figures out the columns from the first row guesses a data type for each column by looking at the values and hands you back a DataFrame. For a clean well behaved file this is genuinely all you need. Real files are rarely that well behaved that is why `read_csv` ships with dozens of parameters. You will not need most of them. You will need a handful of them constantly.

---

### 2.1 The Parameters You Will Actually Use

![The Parameters You Will Actually Use](../images/reading-data-csv-excel-json-sql/1785441975212-333902524.png)

*Five parameters that cover almost every real world CSV situation.*

`sep` sometimes written `delimiter` tells pandas what character separates your columns. Not every "comma separated" file actually uses a comma. European exports often use a semicolon because the comma is already taken for decimal numbers. Tab separated files are extremely common too.

```python
# Semicolon separated file, common in European exports
df = pd.read_csv("europe_sales.csv", sep=";")

# Tab separated file
df = pd.read_csv("data.tsv", sep="\t")
```

`header` tells pandas which row holds your column names. By default pandas assumes row 0 the very first line. Sometimes a file has a couple of junk lines at the top before the real header row maybe a title or an export timestamp someone left in.

```python
# The real column names are on the third line (index 2), not the first
df = pd.read_csv("export.csv", header=2)

# No header row at all, pandas should not treat row 1 as column names
df = pd.read_csv("raw_data.csv", header=None)
```

`index_col` tells pandas to use one of the columns as the row index instead of generating a default 0 1 2 3 `RangeIndex`. This matters a lot when your file already has a natural identifier a customer id a timestamp an order number that you want to look rows up by later.

```python
# Use the order_id column as the row index instead of a plain 0,1,2,...
df = pd.read_csv("orders.csv", index_col="order_id")
print(df.loc[10432])   # look a row up directly by its order id
```

`usecols` tells pandas to only read specific columns and skip the rest entirely. If your file has forty columns and you only need three of them this saves real memory and real time because pandas never even parses the columns you did not ask for.

```python
# Only read three of the many columns in the file
df = pd.read_csv("wide_export.csv", usecols=["user_id", "signup_date", "plan"])
```

`dtype` lets you tell pandas exactly what type each column should be instead of letting it guess. Guessing is convenient but not free: pandas has to scan values to decide and it sometimes guesses wrong especially for columns that look numeric but should stay as text like zip codes or account numbers where a leading zero matters.

```python
# Force user_id to stay a string, force is_active to be a proper boolean
df = pd.read_csv(
    "users.csv",
    dtype={"user_id": str, "is_active": bool, "age": "int32"}
)
```

> **Why dtype up front beats fixing it after**
> 
> If pandas guesses a numeric column as text because of one stray non numeric value every downstream calculation silently breaks or throws an error far from the actual cause. Setting dtype at read time catches that problem on line one instead of twenty cells later.

`parse_dates` tells pandas which columns hold dates so it converts them into real `datetime` values instead of leaving them as plain text. Without this a column full of dates is just a column full of strings that happen to look like dates and you cannot do date math on strings.

```python
# Convert the order_date column into an actual datetime column
df = pd.read_csv("orders.csv", parse_dates=["order_date"])
print(df["order_date"].dt.year)   # only works because it is a real datetime now
```

---

## 3. Reading Excel Files with read_excel

Excel files show up everywhere in the real world especially outside pure engineering teams. Finance sales and operations tend to live in spreadsheets and sooner or later that spreadsheet lands in your lap and needs to become a DataFrame.

> **One setup step CSV does not need**
> 
> Reading Excel files requires an extra library installed alongside pandas usually `openpyxl`. pandas does not bundle it by default because not every project touches Excel. If you get an import error mentioning openpyxl that is the fix: `pip install openpyxl`.

```python
# pip install openpyxl   (one time setup)
import pandas as pd

df = pd.read_excel("quarterly_report.xlsx")
print(df.head())
```

---

### 3.1 Picking a Sheet with sheet_name

![Picking a Sheet with sheet_name](../images/reading-data-csv-excel-json-sql/1785441975212-263413733.png)

*Real workbooks usually have more than one sheet and sheet_name is how you pick the one you need.*

An Excel workbook is not always one flat table it can hold many sheets one per month one per region one per whatever the spreadsheet author decided made sense. By default `read_excel` reads the first sheet only. Use `sheet_name` to point at a different one either by its name or by its position.

```python
# By sheet name
df_march = pd.read_excel("quarterly_report.xlsx", sheet_name="March")

# By position, 0 is the first sheet, 1 is the second
df_second_sheet = pd.read_excel("quarterly_report.xlsx", sheet_name=1)

# Read every sheet at once, get back a dict of DataFrames keyed by sheet name
all_sheets = pd.read_excel("quarterly_report.xlsx", sheet_name=None)
print(all_sheets.keys())
```

That last version passing `sheet_name=None` is genuinely useful when you need to stitch several months or regions together into one combined DataFrame later with `pd.concat`.

---

## 4. Reading JSON with read_json

![Reading JSON with read_json](../images/reading-data-csv-excel-json-sql/1785441975212-565580788.png)

*JSON is nested by nature so read_json has to flatten it into rows and columns.*

JSON is the default language of APIs. Web services mobile apps and most modern data pipelines pass data around as JSON so sooner or later you will need to pull it straight into pandas. `read_json` takes a path to a file or a URL. If you already have the JSON as a Python string wrap it in `io.StringIO` first. Passing raw JSON text straight in was deprecated in pandas 2.1 and in pandas 3 the string is treated as a file name so you get a `FileNotFoundError`.

```python
import pandas as pd
from io import StringIO

# From a file on disk
df = pd.read_json("users.json")

# From a JSON string, useful right after an API call
# pandas 3 treats a plain string as a file path so wrap the text in StringIO
json_text = '[{"id": 1, "name": "Asha"}, {"id": 2, "name": "Ravi"}]'
df = pd.read_json(StringIO(json_text))
print(df)
#    id  name
# 0   1  Asha
# 1   2  Ravi
```

---

### 4.1 The orient Parameter

JSON does not have one single shape. A list of objects one per row is the most common layout but JSON can also be structured as columns mapping to lists of values or as a nested dictionary of dictionaries. The `orient` parameter tells pandas how to interpret the structure it is looking at.

| orient value | JSON shape it expects | when you will see it |
|---|---|---|
| records | a list of objects one object per row | the most common shape especially from APIs |
| columns | a dict of columns each mapping to a dict of row values | default for read_json common in exported data dumps |
| split | a dict with separate index columns and data keys | used when structure needs to be fully explicit |
| index | a dict of rows keyed by row index | less common sometimes seen in config style exports |

```python
# records orient: a plain list of row objects, very common from APIs
from io import StringIO

api_json = '[{"id": 1, "score": 91}, {"id": 2, "score": 78}]'
df = pd.read_json(StringIO(api_json), orient="records")
print(df)
#    id  score
# 0   1     91
# 1   2     78
```

> **You do not need to memorize every orient value**
> 
> In practice you will use records constantly and rarely need the others by name. If read_json gives you back a DataFrame that looks transposed or oddly shaped that is almost always an orient mismatch and it is worth checking the raw JSON structure before guessing at fixes.

---

## 5. Reading from a SQL Database with read_sql

![Reading from a SQL Database with read_sql](../images/reading-data-csv-excel-json-sql/1785441975212-52272185.png)

*read_sql needs two things: a query and a live connection to run it against.*

A lot of real company data does not live in a file at all it lives in a database. `pd.read_sql()` lets you run a query and get the results back directly as a DataFrame no manual cursor handling no looping over rows to build a table yourself. It takes two things: a SQL query string and a connection object usually a SQLAlchemy engine that knows how to talk to your database.

```python
# pip install sqlalchemy "psycopg[binary]"   (one time setup)
import pandas as pd
from sqlalchemy import create_engine

engine = create_engine("postgresql+psycopg://user:password@localhost:5432/salesdb")

query = "SELECT customer_id, order_total, order_date FROM orders WHERE order_total > 100"
df = pd.read_sql(query, engine)
print(df.head())
```

This is convenient in a way that is easy to undervalue until you have done it the manual way once. Without pandas pulling query results into Python normally means opening a cursor calling `fetchall()` and manually building rows and column names yourself. `read_sql` collapses all of that into one call and hands you back something you can immediately filter group and plot.

> **Filter in the query not after**
> 
> If you only need orders above ₹100 put that condition in the SQL WHERE clause like the example above rather than pulling every row into pandas and filtering afterward. The database is almost always faster at filtering than pandas is and you avoid dragging rows across the network that you were only going to throw away.

### 5.1 A Runnable Example with SQLite

You do not need a Postgres server to practise. Python ships with `sqlite3` and `read_sql` accepts a plain sqlite3 connection directly. The example below builds a tiny table in memory and then reads it back. Notice the `?` placeholder and the `params` argument. Never paste user input into a query string with f strings. Passing values through `params` lets the database driver escape them and protects you from SQL injection.

```python
import sqlite3
import pandas as pd

conn = sqlite3.connect(":memory:")
conn.execute("CREATE TABLE orders (customer_id INTEGER, order_total REAL, order_date TEXT)")
conn.executemany(
    "INSERT INTO orders VALUES (?, ?, ?)",
    [(1, 850.0, "2026-01-14"), (2, 2400.0, "2026-01-15"), (3, 1200.0, "2026-01-16")],
)

query = "SELECT customer_id, order_total, order_date FROM orders WHERE order_total > ?"
df = pd.read_sql(query, conn, params=(1000,), parse_dates=["order_date"])
print(df)
print(df.dtypes)
conn.close()
#    customer_id  order_total order_date
# 0            2       2400.0 2026-01-15
# 1            3       1200.0 2026-01-16
# customer_id             int64
# order_total           float64
# order_date     datetime64[us]
# dtype: object
```

The placeholder style depends on the driver. sqlite3 uses `?` while psycopg for Postgres uses `%s`. With a SQLAlchemy engine you can wrap the query in `sqlalchemy.text()` and use named placeholders like `:min_total` that work the same way on every database. Also note that `read_sql` accepts `parse_dates` just like `read_csv` because SQLite has no real date type and returns dates as text.

---

---

## 6. Comparing CSV Excel JSON and SQL

![Comparing CSV Excel JSON and SQL](../images/reading-data-csv-excel-json-sql/1785441975213-812828458.png)

*Four very different sources one common destination: a pandas DataFrame.*

Each format has a natural home. Knowing which one you are dealing with and what to expect from it saves you time before you even open the file.

| format | typical use case | read speed | common gotchas |
|---|---|---|---|
| CSV | flat exported data logs quick data sharing between tools | fast simple text parsing | wrong separator encoding errors numbers read as text |
| Excel | business and finance data multi sheet reports | slower than CSV extra parsing overhead | needs openpyxl installed picking the wrong sheet merged cells breaking structure |
| JSON | API responses nested or hierarchical data | moderate depends on nesting depth | wrong orient deeply nested fields need manual flattening |
| SQL | live production data large structured datasets behind a database | depends entirely on the query and the database itself | pulling too much data with no WHERE clause slow or unindexed queries |

---

## 7. Common Real World Gotchas

The functions themselves are simple. The files you point them at rarely are. A handful of problems show up over and over again across every format and they are worth knowing before you hit them at 2am debugging a broken pipeline.

---

### 7.1 Encoding Errors

![Encoding Errors](../images/reading-data-csv-excel-json-sql/1785442113287-962264947.png)

*A silent encoding mismatch is one of the single most common first errors beginners hit.*

pandas assumes UTF-8 encoding by default. Plenty of real files especially older exports or files created on Windows machines outside the US are saved in a different encoding like Latin-1 or Windows-1252. Read one of those with the default settings and you get a `UnicodeDecodeError` or worse silently mangled characters in names and addresses that do not throw an error at all.

```python
# If the default read fails with UnicodeDecodeError, try a different encoding
df = pd.read_csv("legacy_export.csv", encoding="latin1")
```

> **Encoding errors**
> 
> If read_csv throws a UnicodeDecodeError do not assume the file is corrupted. Try encoding="latin1" or encoding="cp1252" first those two cover the vast majority of real world non UTF-8 files you will encounter.

---

### 7.2 Thousands Separators in Numbers

Numbers formatted for human readability like `12,450` or `1,000,000` are extremely common in exported reports especially from Excel. pandas has no way to know that comma is a thousands separator rather than a literal part of the text so it reads the whole thing as a string instead of a number.

```python
# Without help, "12,450" gets read as the text string "12,450", not the number 12450
df = pd.read_csv("report.csv", thousands=",")
print(df["revenue"].sum())   # now works as an actual numeric sum
```

---

### 7.3 Memory Blowup from Huge Files

![Memory Blowup from Huge Files](../images/reading-data-csv-excel-json-sql/1785442113289-563767711.png)

*Reading a massive file in one shot can crash your process before it even finishes loading.*

Calling `read_csv` on a file loads the whole thing into memory at once. That is fine for a ten megabyte file. It is not fine for a forty gigabyte file your process will either crawl or crash outright before it finishes reading. Two options exist for this. `low_memory=False` makes pandas look at a whole column before choosing its dtype so you avoid mixed type warnings. It actually uses more memory not less so it does not solve the memory problem. The real fix is `chunksize` that tells pandas to hand you the file back in pieces one chunk at a time so you can process it piece by piece instead of all at once.

```python
# Instead of loading everything, process the file 100,000 rows at a time
for chunk in pd.read_csv("huge_file.csv", chunksize=100_000):
    process(chunk)   # your own function, run once per chunk
```

> **More on this soon**
> 
> This lesson only introduces chunksize as a forward pointer. The Chunk Processing lesson in the Performance Optimization module covers it in full including how to combine partial results across chunks.

---

## 8. Worked Example: Reading a Messy CSV Correctly

![Worked Example: Reading a Messy CSV Correctly](../images/reading-data-csv-excel-json-sql/1785442113289-950232337.png)

*The goal is always the same: get a clean DataFrame in one call not a clean DataFrame after five cleanup steps.*

Here is a realistic messy file. It has mixed types in one column a natural id column that should become the index and a date column stored as plain text. The raw file looks like this.

```text
order_id,customer_name,amount,order_date
1001,Asha Verma,"1,250.50",2026-01-14
1002,Ravi Shah,899,2026-01-15
1003,Meera Iyer,"2,100.00",2026-01-16
1004,Kunal Bose,540,2026-01-18
```

Read naively with no parameters at all this file causes three separate problems. A plain `pd.read_csv("orders_messy.csv").dtypes` shows `amount` and `order_date` both as `str`: `amount` gets read as text because of the commas inside the quoted numbers `order_date` stays a plain string instead of a real date and you end up with a default 0 1 2 3 index instead of using the perfectly good `order_id` column that is already sitting right there. Here is the same read done properly in one call.

```python
import pandas as pd

df = pd.read_csv(
    "orders_messy.csv",
    index_col="order_id",       # use order_id as the row index
    thousands=",",               # treat commas inside numbers as thousands separators
    parse_dates=["order_date"],  # convert order_date into a real datetime column
    dtype={"customer_name": str},
)

print(df.dtypes)
# customer_name               str
# amount                  float64
# order_date       datetime64[us]
# dtype: object

print(df.loc[1003])
# customer_name             Meera Iyer
# amount                        2100.0
# order_date       2026-01-16 00:00:00
# Name: 1003, dtype: object

print(df["amount"].sum())   # 4789.5
```

One call four parameters and the result is a DataFrame with the right index real numeric amounts you can sum and average and real dates you can filter by month or compute time differences on. No follow up cleanup step needed. This is the habit worth building: look at your raw file for a minute before you read it and set the parameters that match what you see instead of reading blindly and patching problems after the fact.

---

## 9. Choosing the Right Reader

![Choosing the Right Reader](../images/reading-data-csv-excel-json-sql/1785442113289-720074398.png)

*When in doubt the source format tells you exactly which reader to reach for.*

Every reader in this lesson exists to solve the same problem: get data out of wherever it lives and into a DataFrame. The right choice almost always falls straight out of the source itself. A flat text file with rows and columns is CSV. A file someone built in Excel with multiple tabs is Excel. Data coming back from an API call is JSON. Data living in a company database behind a connection string is SQL. Once the data is in a DataFrame everything you do next cleaning filtering grouping joining works exactly the same regardless of where it came from. That is really the whole point of this first step: it makes the source disappear so you can focus on the data itself.

- Flat file plain rows and columns no multiple sheets: reach for read_csv.
- A workbook someone built by hand with several tabs: reach for read_excel and set sheet_name.
- Data straight from an API response: reach for read_json and check the orient if the shape looks off.
- Data that lives behind a live connection to a company database: reach for read_sql with a SQLAlchemy engine.

> **One habit to carry forward**
> 
> Before reaching for any reader open the raw file or peek at the raw response for a few seconds. Ninety percent of the parameters covered in this lesson exist because someone looked at their file first and noticed the separator the header row or the date column needed a little help.

