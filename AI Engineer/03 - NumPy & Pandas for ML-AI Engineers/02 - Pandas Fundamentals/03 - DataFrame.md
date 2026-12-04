# DataFrame

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Pandas Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/dataframe

In the last lesson you met the **Series** a single labeled column of data one index paired with one array of values. A **DataFrame** is the natural next step: it is what you get when you line up several Series side by side all sharing that same row index. Think of a spreadsheet with named columns and numbered rows except every column individually behaves exactly like the Series you already know. If Series felt familiar DataFrame should feel like a small comfortable jump rather than a brand new concept.

![DataFrame](../images/dataframe/1785442118516-232838644.png)

*A DataFrame is several Series glued together along a shared row index.*

---

## 1. Introduction

Pandas is built almost entirely on two structures: the Series you already know and the DataFrame you are about to learn. A DataFrame is a **2D labeled table**. It has rows and it has columns and both of those get labels not just plain numeric positions. That is the biggest practical difference from a raw NumPy array that only understands positions never names.

- A CSV file loaded into pandas becomes a DataFrame one row per record one column per field.
- A SQL query result becomes a DataFrame ready for filtering grouping and joining in Python.
- A batch of training examples with several feature columns is usually a DataFrame before it ever becomes a NumPy array for a model.

Most tabular datasets you touch as an ML or AI engineer pass through a DataFrame at some point. Cleaning it exploring it and reshaping it is most of what pandas is for and this lesson gives you the mental model that makes all of that work click into place.

---

## 2. A DataFrame Is a Dict of Aligned Series

Here is the single most useful mental model for a DataFrame so useful that it is worth memorizing word for word: **a DataFrame is a dict of Series that all share the same index**. The dict keys are the column names. Each value in that dict is a full Series. And crucially every one of those Series is lined up against the exact same row labels.

---

### 2.1 Every Column Is Literally a Series

This is more than an analogy. Pull any single column out of a DataFrame and you get back a real Series object with its own index and its own values exactly the object type you studied in the previous lesson.

```python
import pandas as pd

df = pd.DataFrame({
    "name": ["Asha", "Rohit", "Meera"],
    "salary": [72000, 65000, 81000],
})

salary_column = df["salary"]
print(type(salary_column))   # <class 'pandas.Series'>
print(salary_column)
```

Nothing new is invented at the level you work with. Internally pandas packs columns of the same dtype together into blocks for speed and builds the Series when you ask for a column. You never have to think about those blocks. Every column you pull out behaves as a Series and reuses everything you already learned: the index the dtype the vectorized operations all of it.

---

### 2.2 They All Share One Common Row Index

The second half of the mental model is just as important. All those Series inside a DataFrame are not independent they are aligned to one shared row index. Row 0 in the name column row 0 in the department column and row 0 in the salary column all describe the same employee. Change the shared index and every column moves together.

> **Why this matters later**
> 
> Once you get to merging joining and grouping DataFrames in the Data Manipulation module almost every operation is really about aligning indexes. The habit of thinking "columns are Series glued to one shared index" starts paying off immediately and keeps paying off for the rest of the course.

You can inspect that shared index directly and it looks exactly like the index you saw on a plain Series.

```python
print(df.index)
# RangeIndex(start=0, stop=3, step=1)

print(df["salary"].index)
print(df["name"].index)
# both identical to df.index
```

---

## 3. Creating a DataFrame

There are three ways to build a DataFrame that you will run into constantly: from a dict of lists from a list of dicts and from a 2D NumPy array plus a list of column names. Each one fits a different situation and it helps to recognize all three on sight.

---

### 3.1 From a Dict of Lists

This is the most common way to hand write a small DataFrame. Each dict key becomes a column name and each dict value a plain Python list becomes that column full of values. Every list needs to be the same length since they all have to line up against one shared row index.

![From a Dict of Lists](../images/dataframe/1785442118517-920101771.png)

*Dict keys become column names dict values become column values.*

```python
data = {
    "name": ["Asha", "Rohit", "Meera"],
    "department": ["Engineering", "Sales", "Engineering"],
    "salary": [72000, 65000, 81000],
}
df = pd.DataFrame(data)
print(df)
#     name   department  salary
# 0   Asha  Engineering   72000
# 1  Rohit        Sales   65000
# 2  Meera  Engineering   81000
```

---

### 3.2 From a List of Dicts

This shape shows up naturally whenever your data arrives one record at a time for example rows read out of a JSON API one dict per response. Here each dict becomes one row and the dict keys across all the rows become the column names.

![From a List of Dicts](../images/dataframe/1785442118517-354234998.png)

*Each dict in the list becomes exactly one row.*

```python
records = [
    {"name": "Asha", "department": "Engineering", "salary": 72000},
    {"name": "Rohit", "department": "Sales", "salary": 65000},
    {"name": "Meera", "department": "Engineering", "salary": 81000},
]
df = pd.DataFrame(records)
print(df.shape)   # (3, 3), 3 rows, 3 columns
```

> **If a key is missing from one dict**
> 
> Pandas does not throw an error it just fills that cell in with NaN for the row where the key was missing. Every column still ends up the same length that row simply gets a missing value in that one spot.

---

### 3.3 From a 2D NumPy Array Plus Column Names

Remember from the NumPy module that a 2D array is just rows and columns of raw numbers with no names attached to either axis. A DataFrame is what you get once you hand that raw array some labels. Pass the array as the data and a plain list of strings as the columns argument and pandas wraps the whole thing with names.

![From a 2D NumPy Array Plus Column Names](../images/dataframe/1785442118836-906413835.png)

*A NumPy array has no names attached. Column names are what turn it into a DataFrame.*

```python
import numpy as np

arr = np.array([
    [72000, 5],
    [65000, 3],
    [81000, 7],
])
df = pd.DataFrame(arr, columns=["salary", "years_experience"])
print(df)
#    salary  years_experience
# 0   72000                 5
# 1   65000                 3
# 2   81000                 7
```

This path is extremely common at the boundary between NumPy heavy code like a model output or a matrix of computed features and pandas heavy code where you want readable column names for inspection and reporting.

---

## 4. Two Separate Label Axes

A Series has exactly one axis of labels its index. A DataFrame has two and keeping them straight matters a lot once you start doing real work. There is the **row index** labeling each row and there is the **column index** labeling each column. Pandas usually just calls the column index the "columns".

![Two Separate Label Axes](../images/dataframe/1785442118837-972636734.png)

*A DataFrame carries two label axes not one a row index and a column index.*

```python
print(df.index)     # the row axis, RangeIndex(start=0, stop=3, step=1)
print(df.columns)   # the column axis, Index(['salary', 'years_experience'], dtype='str')
```

> **The upgrade from Series to DataFrame in one sentence**
> 
> A Series has one labeled axis. A DataFrame has two. Almost every DataFrame method you learn from here on takes an axis argument precisely because there are now two directions to choose between.

---

## 5. Selecting Columns

Pulling data out of a DataFrame by column name is something you will do dozens of times a day. The exact syntax you use single brackets or double brackets changes what type of object you get back and mixing this up is one of the most common early pandas mistakes.

---

### 5.1 A Single Column Returns a Series

Index a DataFrame with one column name in single brackets and you get back a Series. This is the same idea as pulling one Series out of the dict of Series mental model from earlier in this lesson.

```python
salary = df["salary"]
print(type(salary))   # <class 'pandas.Series'>
print(salary)
```

---

### 5.2 Multiple Columns Return a DataFrame

Pass a list of column names instead of a single name that means an extra pair of brackets and you get back a DataFrame not a Series even if that list only has one name in it.

![Multiple Columns Return a DataFrame](../images/dataframe/1785442118837-363997496.png)

*One bracket gets you a Series. Two brackets get you a DataFrame even a one column one.*

```python
subset = df[["salary", "years_experience"]]
print(type(subset))   # <class 'pandas.DataFrame'>
print(subset)
```

> **The classic double bracket confusion**
> 
> df["salary"] and df[["salary"]] look nearly identical but return two different types of object. The first is a Series the second is a single column DataFrame. If you ever get a confusing error about a Series not having some DataFrame method or the reverse check whether you meant single brackets or double brackets. This single detail trips up almost every pandas beginner at least once.

---

## 6. Adding and Dropping Columns

Because a DataFrame is a dict of Series under the hood adding and removing columns feels a lot like adding and removing keys from a dict.

---

### 6.1 Adding a New Column

Assign to a new column name in bracket notation and pandas creates that column for you aligned automatically against the shared row index.

![Adding a New Column](../images/dataframe/1785442118838-554576654.png)

*Assigning to a new column name adds it aligned to the existing row index.*

```python
df["bonus"] = df["salary"] * 0.10
print(df)
#    salary  years_experience   bonus
# 0   72000                 5  7200.0
# 1   65000                 3  6500.0
# 2   81000                 7  8100.0
```

Notice that the new column was computed directly from an existing one using ordinary arithmetic. That works because `df["salary"]` is a Series and Series support fast vectorized math exactly like you learned with NumPy arrays.

---

### 6.2 Dropping a Column

Use `.drop()` with `columns=` to remove one or more columns. By default this returns a new DataFrame rather than changing the original in place so remember to reassign it or pass `inplace=True` if you really want to mutate the original.

![Dropping a Column](../images/dataframe/1785442118838-37918669.png)

*Dropping a column removes it from the column axis the row index is untouched.*

```python
df_trimmed = df.drop(columns=["years_experience"])
print(df_trimmed.columns)
# Index(['salary', 'bonus'], dtype='str')
```

---

## 7. A Quick Preview of Row Selection

You have only seen column selection so far but you will need to grab rows constantly too. A full lesson on this is coming later in the module so treat this as just enough to get you moving not the complete picture.

- `.loc[]` selects rows and columns by their labels the actual index values and column names.
- `.iloc[]` selects rows and columns by their plain integer position ignoring labels entirely.

```python
print(df.loc[0])          # the row labeled 0, by index label
print(df.iloc[0])         # the first row, by position, same result here
# salary              72000.0
# years_experience        5.0
# bonus                7200.0
# Name: 0, dtype: float64

print(df.loc[0, "salary"])   # single cell, by label
print(df.iloc[0, 0])         # single cell, by position
```

Look closely at that printed row. A single row comes back as a Series whose index is the column names. Because one Series can hold only one dtype pandas upcasts the integer salary and experience values to float64 so they can sit next to the float bonus. This is the dict of Series model seen from the other direction.

> **Why both exist**
> 
> When the row index is just the default 0 1 2 positions and labels line up so `.loc` and `.iloc` look interchangeable. Once a DataFrame has a custom index like employee IDs or dates they diverge fast. Keep the distinction filed away the dedicated lesson will drill into it properly.

---

## 8. The Axis Parameter on a DataFrame

You met the `axis` parameter back in the NumPy statistical operations lesson where axis 0 collapsed down the rows and axis 1 collapsed across the columns of a 2D array. That exact same rule carries over to a DataFrame unchanged because a DataFrame is laid out as a labeled 2D grid of rows and columns.

---

### 8.1 axis=0 Down the Rows Per Column

With `axis=0` pandas walks down each column one column at a time and gives you back one result per column. This is also the default for most aggregate methods so you often do not even need to type it.

![axis=0 Down the Rows Per Column](../images/dataframe/1785442118839-956950002.png)

*axis 0 walks down the rows so what survives is one number per column.*

```python
print(df[["salary", "bonus"]].mean(axis=0))
# salary    72666.666667
# bonus      7266.666667
# dtype: float64
```

---

### 8.2 axis=1 Across the Columns Per Row

With `axis=1` pandas instead walks across each row one row at a time and gives you back one result per row.

![axis=1 Across the Columns Per Row](../images/dataframe/1785442118839-951176293.png)

*axis 1 walks across the columns so what survives is one number per row.*

```python
print(df[["salary", "bonus"]].sum(axis=1))
# 0    79200.0
# 1    71500.0
# 2    89100.0
# dtype: float64
```

> **The one line memory trick**
> 
> The axis you name is the one that disappears. Name axis 0 and the rows disappear leaving one value per column. Name axis 1 and the columns disappear leaving one value per row. This is exactly the same rule you already learned for NumPy arrays nothing new to memorize here.

---

## 9. Worked Example: An Employees DataFrame

Time to put every piece from this lesson together on one small realistic table: a handful of employees with a name a department and a salary.

---

### 9.1 Building the DataFrame

```python
import pandas as pd

employees = pd.DataFrame({
    "name": ["Asha", "Rohit", "Meera", "Karan", "Divya"],
    "department": ["Engineering", "Sales", "Engineering", "Sales", "Engineering"],
    "salary": [72000, 65000, 81000, 68000, 77000],
})
print(employees)
#     name   department  salary
# 0   Asha  Engineering   72000
# 1  Rohit        Sales   65000
# 2  Meera  Engineering   81000
# 3  Karan        Sales   68000
# 4  Divya  Engineering   77000
```

![Building the DataFrame](../images/dataframe/1785442118839-803474044.png)

*The full worked example: build the table add a computed column then aggregate by department.*

---

### 9.2 Selecting and Computing a New Column

First grab just the salary column as a Series and separately grab name and salary together as a small DataFrame to see the single versus double bracket difference from earlier in action on real data.

```python
salary_series = employees["salary"]
print(type(salary_series))   # <class 'pandas.Series'>

name_salary_df = employees[["name", "salary"]]
print(type(name_salary_df))  # <class 'pandas.DataFrame'>
```

Now add a computed column a 10 percent bonus using ordinary vectorized arithmetic on the salary Series.

```python
employees["bonus"] = employees["salary"] * 0.10
print(employees[["name", "salary", "bonus"]])
#     name  salary   bonus
# 0   Asha   72000  7200.0
# 1  Rohit   65000  6500.0
# 2  Meera   81000  8100.0
# 3  Karan   68000  6800.0
# 4  Divya   77000  7700.0
```

---

### 9.3 A Simple Aggregate by Department

Finally a quick aggregate: the average salary for each department. This peeks slightly ahead at `groupby` that gets its own full lesson in the Data Manipulation module but it is a satisfying way to see the whole DataFrame come together.

```python
avg_by_dept = employees.groupby("department")["salary"].mean()
print(avg_by_dept)
# department
# Engineering    76666.666667
# Sales          66500.000000
# Name: salary, dtype: float64
```

| Department | Average Salary |
|---|---|
| Engineering | 76666.67 |
| Sales | 66500.00 |

Every idea from this lesson shows up in that one short block of code: a shared row index holding it all together single bracket column selection returning a Series a computed column added with plain arithmetic and an aggregate that collapses rows down into a per group summary the same axis 0 style collapsing you just studied just grouped first.

---

## 10. Recap

- A DataFrame is a dict of Series that all share one common row index each column is genuinely a Series.
- Build one from a dict of lists keys become columns or from a list of dicts each dict becomes a row or from a 2D NumPy array plus a list of column names.
- A DataFrame carries two label axes a row index and a column index unlike a Series which only has one.
- `df["col"]` with single brackets returns a Series. `df[["c1", "c2"]]` with double brackets returns a DataFrame even for one column.
- New columns are assigned directly and columns are removed with `.drop(columns=...)`.
- `.loc` and `.iloc` give you a first taste of row selection by label and by position with the full lesson still to come.
- axis=0 collapses down the rows for a per column result axis=1 collapses across the columns for a per row result exactly like the axis rule you learned in NumPy.

You now have the core mental model for the DataFrame the object you will spend the rest of this module reading data into filtering sorting cleaning and reshaping. Every upcoming lesson builds directly on top of what you just learned here.

