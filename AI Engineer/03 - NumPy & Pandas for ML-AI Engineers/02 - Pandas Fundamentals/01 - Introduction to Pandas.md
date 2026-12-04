# Introduction to Pandas

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Pandas Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/introduction-to-pandas

## 1. What Is Pandas

You already know NumPy. You know how to build arrays reshape them broadcast operations across them and get real speed out of them. Pandas is the library you reach for the moment that raw numeric array stops being enough which in real work happens almost immediately.

Pandas is built directly on top of NumPy and its whole job is to make messy labeled real world data feel as easy to work with as a spreadsheet except you can script it automate it and run it on ten million rows without breaking a sweat.

> **The one sentence version**
> 
> NumPy gives you fast arrays of numbers. Pandas gives you labeled tabular often messy real world data built on top of those same fast arrays.

---

### 1.1 The Spreadsheet You Can Script

Think about the last time you opened a spreadsheet of sales numbers customer records or survey responses. You had column headers like date product and amount. You had rows each one meaning something specific like one single sale. You filtered by clicking a dropdown and you summarized with a pivot table.

Pandas gives you that exact same mental model columns with real names rows that mean something filtering and summarizing that reads almost like plain English except now it lives in code you can rerun version control and hand off to a teammate.

- A column of ages should say age not just be the third position in an array.
- A row should be able to carry a real label like a customer id or a date not just an integer position.
- Some values in real data are simply missing and your tools should have a real built in way to represent that.
- Real datasets mix types numbers text and dates all sitting in the same table and your tools should handle that naturally.

---

### 1.2 Built On Top Of NumPy

Under the hood pandas does not reinvent number crunching. Numeric columns inside a pandas object are backed by NumPy arrays. Pandas wraps those arrays with labels type awareness and a huge library of convenience methods then leans on NumPy whenever it needs raw speed. Text is the one notable exception. Since pandas 3.0 text columns get a dedicated `str` dtype which is stored with PyArrow when it is installed instead of a NumPy array of Python objects.

![Built On Top Of NumPy](../images/introduction-to-pandas/1785441974668-615977337.png)

*Pandas is a labeled tabular layer built directly on top of NumPy’s fast array engine.*

This matters practically. Everything you already learned about NumPy dtypes vectorized operations broadcasting is still working underneath every pandas call you make. You are not throwing away that knowledge you are building a new layer on top of it.

---

## 2. Why Pandas Exists When NumPy Already Exists

This is the fair question to ask. NumPy is fast mature and everywhere. So why not just use NumPy arrays for everything including tabular data? The honest answer is that NumPy arrays were designed for one job holding a grid of numbers of the same type and real world data almost never comes that clean.

---

### 2.1 What NumPy Arrays Cannot Do

Open up a plain NumPy array of sales figures and there is nothing telling you which column is price and which one is quantity. You just have to remember or keep separate notes or hope your future self remembers what column 2 means six months from now.

![What NumPy Arrays Cannot Do](../images/introduction-to-pandas/1785441974668-617580077.png)

*A NumPy array only knows positions. A DataFrame knows names.*

NumPy arrays also expect every element to share one single dtype. That works fine for a matrix of pixel values or embeddings but it falls apart the moment your data naturally mixes an age column a name column and a signup date column that has a few missing entries scattered through it.

![What NumPy Arrays Cannot Do](../images/introduction-to-pandas/1785441974668-427807144.png)

*Real world tables mix types and have gaps. A single NumPy array cannot represent that naturally.*

| Capability | NumPy ndarray | Pandas DataFrame |
|---|---|---|
| Column names | No just integer positions | Yes real labels like price or region |
| Row labels | No just integer positions | Yes a custom index like dates or ids |
| Missing values | Only NaN and only in float arrays | Built in support in every column via NaN None and pd.NA |
| Mixed column types | Whole array shares one dtype | Each column can have its own dtype |
| Reading a CSV directly | Only simple all numeric files with np.loadtxt | One line with read_csv for almost any CSV |

> **This is not a knock on NumPy**
> 
> NumPy was never trying to solve this problem. It is a numerical computing library and it does that job brilliantly. Pandas exists specifically to add the missing pieces on top not to replace what NumPy already does well.

---

### 2.2 What Pandas Adds On Top

Pandas takes NumPy arrays as its foundation and layers on exactly the pieces real data work needs labels for rows and columns a real concept of a missing value per column typing and readers that pull data straight out of files like CSVs Excel sheets and databases.

![What Pandas Adds On Top](../images/introduction-to-pandas/1785441974669-570116447.png)

*Each layer pandas adds solves a specific gap that plain NumPy arrays leave open.*

None of these additions throw away NumPy’s speed. Pandas still vectorizes operations under the hood whenever it can so you keep the performance while gaining all of this extra structure and convenience.

---

## 3. The Two Core Objects: Series and DataFrame

Almost everything you do in pandas comes down to two objects. You will get a full dedicated lesson on each one right after this so this section is just here to give you the shape of both before you dive in.

---

### 3.1 Series: One Labeled Column

A Series is a single column of data with a label attached to every value. Picture a list of salaries but instead of just knowing salary number zero one and two every value also carries a name like alice bob and carol.

![Series: One Labeled Column](../images/introduction-to-pandas/1785441974669-429067083.png)

*A Series pairs every value with a label. It is one column fully labeled.*

```python
import pandas as pd

salaries = pd.Series([42000, 71000, 55000], index=["alice", "bob", "carol"])
print(salaries["bob"])   # 71000, looked up by label, not by position
```

That single change being able to look something up by a real label instead of a bare integer position is the seed that the entire rest of pandas grows from.

---

### 3.2 DataFrame: A Full Labeled Table

A DataFrame is what you get when you line up several Series side by side sharing the same row labels. It is a full table rows and columns both labeled both fully addressable by name.

![DataFrame: A Full Labeled Table](../images/introduction-to-pandas/1785441974669-985400438.png)

*A DataFrame is a full table where both the rows and the columns carry real labels.*

```python
df = pd.DataFrame({
    "name": ["Alice", "Bob", "Carol"],
    "salary": [42000, 71000, 55000],
    "department": ["Sales", "Engineering", "Sales"],
})

print(df["salary"])               # a Series, one column pulled straight out
# 0    42000
# 1    71000
# 2    55000
# Name: salary, dtype: int64

print(df[df["salary"] > 50000])   # every row where salary beats 50000
#     name  salary   department
# 1    Bob   71000  Engineering
# 2  Carol   55000        Sales
```

Notice the 0 1 2 on the left. That is the row index. You did not give one so pandas created a default integer index. The filtered table keeps the original labels 1 and 2 rather than renumbering the rows. That is a small first taste of how seriously pandas treats labels.

> **Keep this in your head going forward**
> 
> A DataFrame is basically a dictionary of Series that all share the same row index. Pull one column out and you get a Series back. That relationship comes up constantly.

---

## 4. Before and After: Loading Real Sales Data

Nothing makes the case for pandas faster than watching the same small task done both ways. Say you have a CSV file of sales records with columns for date product region and amount and you want the total amount sold in the west region.

---

### 4.1 The Raw NumPy Way

With plain NumPy you first have to load the file yourself decide how to represent mixed text and number columns and then remember by position which column is which every single time you write a line of filtering code.

![The Raw NumPy Way](../images/introduction-to-pandas/1785441974669-557369724.png)

*Filtering by raw NumPy position means carrying the column layout in your head every time forever.*

```python
import numpy as np

# same data, but as plain text rows. No column names anywhere.
data = np.array([
    ["2026-01-01", "Widget", "west", "120.50"],
    ["2026-01-02", "Gadget", "east", "89.00"],
    ["2026-01-03", "Widget", "west", "45.25"],
])

# you have to remember region is column index 2, amount is column index 3
west_rows = data[data[:, 2] == "west"]

# summing means manually casting strings to floats yourself
west_total = west_rows[:, 3].astype(float).sum()
print(west_total)   # 165.75, but you had to track two column positions by hand
```

---

### 4.2 The Pandas Way

With pandas the file loads straight into a labeled table in one line and every filter or summary reads using the actual column name not a position you have to remember.

![The Pandas Way](../images/introduction-to-pandas/1785441974670-163139267.png)

*Reading a CSV straight into a labeled DataFrame takes exactly one line.*

```python
import pandas as pd

# create the same three rows as a small CSV file so this example runs as is
csv_text = """date,product,region,amount
2026-01-01,Widget,west,120.50
2026-01-02,Gadget,east,89.00
2026-01-03,Widget,west,45.25
"""
with open("sales.csv", "w") as f:
    f.write(csv_text)

sales = pd.read_csv("sales.csv")   # the one line that matters

# filter by the actual column name
west_sales = sales[sales["region"] == "west"]

# sum the actual column name, dtype handling already done for you
west_total = west_sales["amount"].sum()
print(west_total)   # 165.75

# or group by region and total everything in one line
totals_by_region = sales.groupby("region")["amount"].sum()
print(totals_by_region)
# region
# east     89.00
# west    165.75
# Name: amount, dtype: float64
```

> **Same answer completely different amount of bookkeeping**
> 
> Both approaches land on the exact same 165.75 total. The NumPy version needed you to remember two column positions and cast types by hand. The pandas version just needed the column names and read_csv worked out on its own that amount is a float64 column while date product and region are text.

> **Watch out for the separator**
> 
> read_csv assumes a comma separated file by default. If your file uses semicolons or tabs pass sep to read_csv explicitly otherwise every row silently loads as one giant unsplit column.

---

## 5. Installing and Importing Pandas

Getting pandas onto your machine and into your script takes about ten seconds and the two lines involved are so standard that every pandas tutorial notebook and codebase you will ever see uses the exact same phrasing.

---

### 5.1 The pip install Step

If you already have Python set up pandas is one command away. It pulls in NumPy automatically as a dependency if it is not already installed since pandas cannot function without it.

```bash
pip install pandas
```

![The pip install Step](../images/introduction-to-pandas/1785441974670-287775032.png)

*Installing pandas is a single terminal command and importing it is one standard line.*

---

### 5.2 The import pandas as pd Convention

Every pandas script you will ever read starts the same way. This alias is so universal that using anything else just slows down everyone reading your code including future you.

```python
import pandas as pd

df = pd.read_csv("sales.csv")   # the file written in section 4.2
print(df.head())
#          date product region  amount
# 0  2026-01-01  Widget   west  120.50
# 1  2026-01-02  Gadget   east   89.00
# 2  2026-01-03  Widget   west   45.25
```

> **Stick to the convention**
> 
> Technically you could write `import pandas as` anything you like but every book course forum answer and coworker expects pd. Fighting that convention buys you nothing.

---

## 6. Where Pandas Fits In The Bigger ML Workflow

Pandas rarely shows up alone. In almost every real data science or machine learning project pandas is the layer that sits between raw messy files and the tools that actually train models or draw charts.

![Where Pandas Fits In The Bigger ML Workflow](../images/introduction-to-pandas/1785441974961-107001362.png)

*A cleaned up pandas DataFrame typically feeds scikit learn plotting libraries and deep learning pipelines alike.*

---

### 6.1 Feeding Scikit Learn and Visualization Libraries

Scikit learn models expect clean numeric input and pandas is usually the tool that gets your data there dropping missing rows encoding categories and selecting the exact columns you want to train on. Plotting libraries like matplotlib and seaborn plug directly into DataFrames too letting you plot a column by name without any extra conversion step.

---

### 6.2 Feeding Deep Learning Pipelines

Even deep learning frameworks that expect tensors rather than DataFrames still usually start life as a pandas DataFrame. You load and clean the data in pandas then convert the final numeric columns into a NumPy array or a tensor right before training starts. Pandas handles the messy part the framework handles the math part.

> **A very common real pipeline**
> 
> Read raw CSV into pandas clean and inspect it in pandas convert the final numeric columns to NumPy with `df.to_numpy()` (the older `.values` attribute still works but to_numpy is the recommended form) then feed that array into scikit learn or wrap it into a tensor for PyTorch or TensorFlow. Many scikit learn estimators also accept a DataFrame directly and remember its column names.

---

## 7. What Is Coming Next In This Module

This lesson was the overview. The rest of the Pandas Fundamentals module goes deep on each piece one at a time building on everything introduced here.

![What Is Coming Next In This Module](../images/introduction-to-pandas/1785441974961-517547707.png)

*The rest of this module walks through each pandas building block in order starting from Series and DataFrame.*

1. Series in depth: creation indexing and vectorized operations on one labeled column.
2. DataFrame in depth: building tables from dictionaries lists and arrays.
3. Reading data from CSV Excel JSON and SQL then writing it back out.
4. Inspecting data with head tail info describe and shape.
5. Indexing and selecting data with loc and iloc.
6. Filtering rows with boolean conditions the pattern you already saw in this lesson.
7. Sorting values and sorting by index.
8. Selecting columns by name and by type.
9. Handling missing values: detecting them dropping them and filling them in.
10. Removing duplicate rows renaming columns and changing data types.

By the end of that stretch of lessons you will be able to take a messy real world file load it clean it filter it and summarize it all using the same short readable style of code you saw in the before and after example above.

