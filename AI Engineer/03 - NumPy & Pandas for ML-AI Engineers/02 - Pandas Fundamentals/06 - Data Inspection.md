# Data Inspection

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Pandas Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/data-inspection

## 1. Introduction

You just learned how to load data into a DataFrame from a CSV a spreadsheet a database query wherever it came from. Now that DataFrame is sitting in memory and you have absolutely no idea what is actually in it. Is it 50 rows or 5 million? Does every column hold the type of value you expect? Are there gaps where data should be but is not? You do not find any of that out by staring at the variable name. You find it out by running a small repeatable routine of inspection commands every single time before you write a single line of analysis.

This lesson is that routine. Think of it as the equivalent of glancing at the dashboard before you drive a car you just rented. You do not need to understand every wire under the hood but you do want to know the fuel gauge is not sitting on empty before you pull onto the highway. Pandas gives you a handful of methods mostly one line each that together tell you the shape of your data what is inside it and where it might already be broken.

![Introduction](../images/data-inspection/1785442113290-601778247.png)

*The first look toolkit: five quick checks before you do anything else.*

None of these methods change your data. They only look at it and report back. That makes them completely safe to run as many times as you want on any DataFrame at any point. Get comfortable running all of them out of habit the same way you would check your mirrors before changing lanes.

---

## 2. Peeking at Your Data with head and tail

The very first thing to do with any new DataFrame is look at it. Not the whole thing just a slice. `df.head()` shows you the first five rows by default and `df.tail()` shows you the last five. Pass a number in if you want more or fewer like `df.head(10)`.

```python
import pandas as pd

df = pd.read_csv("customers.csv", dtype={"phone_number": str})

print(df.head())    # first 5 rows
print(df.tail(3))   # last 3 rows
```

Two small details in that code. First this lesson uses one running example a file of 1,000 customers with an id a signup date a phone number a plan type and a monthly spend. Phone numbers are read with `dtype` set to `str` as the last two lessons recommended. Without it pandas would treat digit only phone numbers as numbers and the missing ones would turn the whole column into float64 values like 9876543210.0. Second inside a notebook the last expression in a cell is displayed automatically but in a plain script you need `print()` to see anything.

![Peeking at Your Data with head and tail](../images/data-inspection/1785442113290-832810994.png)

*head shows you the top of the table tail shows you the bottom.*

Why bother with both ends instead of just the top? Because a lot of real problems only show up at the boundaries. A file that was supposed to have clean daily records for a full year might have its last few rows cut off mid write or padded with a trailing summary row that is not actual data at all. Looking only at the top would never catch that.

- head confirms the columns loaded with the names and order you expected.
- head lets you eyeball whether values look reasonable like ages that are actually between 0 and 120.
- tail catches broken or incomplete rows near the end of a file.
- tail is useful for time series data where the last rows are usually the most recent and most relevant.

> **A habit worth building**
> 
> Run head right after every read_csv read_excel or database query before you do anything else. It takes one second and it catches an enormous number of silly mistakes early like loading the wrong file or a delimiter that split columns incorrectly.

---

## 3. Shape: How Many Rows and Columns

If you have worked through the NumPy material already `.shape` should feel familiar. On a DataFrame it works the same way it does on an array: it returns a tuple of two numbers the row count first and the column count second.

```python
df.shape
# (48213, 11)  meaning 48,213 rows and 11 columns
```

![Shape: How Many Rows and Columns](../images/data-inspection/1785442113290-949940173.png)

*shape hands you two numbers rows then columns in a single glance.*

This one number pair answers a surprising number of questions instantly. Did the join you just ran actually add rows or did it silently drop half of them? Does this dataset even have enough rows to be useful for training a model? Did a filter you applied earlier remove more than you meant it to? Checking shape before and after any operation that reshapes your data is one of the cheapest sanity checks you can run.

- df.shape[0] gives you just the row count.
- df.shape[1] gives you just the column count.
- len(df) is a shorter way to get the row count on its own.

---

## 4. Info: The Dense Summary

head shows you a slice shape shows you a size. `df.info()` shows you the structure. It is the single most information dense command in this entire lesson printing every column name how many non null values it has and its dtype all in one shot.

```python
df.info()

# <class 'pandas.DataFrame'>
# RangeIndex: 1000 entries, 0 to 999
# Data columns (total 5 columns):
#  #   Column         Non-Null Count  Dtype
# ---  ------         --------------  -----
#  0   customer_id    1000 non-null   int64
#  1   signup_date    1000 non-null   str
#  2   phone_number   812 non-null    str
#  3   plan_type      1000 non-null   str
#  4   monthly_spend  1000 non-null   float64
# dtypes: float64(1), int64(1), str(3)
# memory usage: 61.6 KB
```

![Info: The Dense Summary](../images/data-inspection/1785442113290-217112907.png)

*info gives you names non null counts and dtypes together in one call.*

Read that output like a table with three columns of its own: the column name how many non null entries it has out of the total row count and what type pandas decided the column is. That middle number is doing more work than it looks like it is.

---

### 4.1 Spotting Missing Values Early

Look again at the sample output above. The DataFrame has 1000 rows total and most columns say 1000 non null. But phone_number says 812 non null. That gap 188 rows is 188 missing phone numbers you did not know about a second ago.

![Spotting Missing Values Early](../images/data-inspection/1785442113291-797834758.png)

*A shorter non null count than the total row count is usually the first sign of missing data.*

This is genuinely one of the most common ways people first discover that a dataset has missing values. Not from a warning message not from a crash just from a number in an info summary that does not match the row count. Catching it here right at the start means you get to decide what to do about it deliberately instead of finding out three steps later when a calculation silently ignores those rows or a model training step throws an error.

> **This gets its own lesson later**
> 
> Deciding what to actually do about missing values drop the rows fill them with a default fill them with a computed value is a bigger topic with real tradeoffs. This lesson is only about noticing they exist. The dedicated missing values lesson covers the fixes.

---

## 5. Describe: Summary Statistics

info tells you the shape of your columns. `df.describe()` tells you the shape of the numbers inside them. Run it on a DataFrame and by default it summarizes every numeric column with count mean standard deviation minimum the three quartiles and maximum.

```python
df.describe()

#        customer_id  monthly_spend
# count   1000.000000    1000.000000
# mean     500.500000      42.318000
# std      288.819436      19.774200
# min        1.000000       0.000000
# 25%      250.750000      27.500000
# 50%      500.500000      41.900000
# 75%      750.250000      55.200000
# max     1000.000000     220.000000
```

![Describe: Summary Statistics](../images/data-inspection/1785442113291-744080218.png)

*describe compresses an entire numeric column into eight summary numbers.*

Skim these numbers before you trust anything else you do with the data. A max monthly_spend of 220 next to a mean of 42 is worth a second look is that a real high value customer or a data entry error where someone typed an extra digit? A min of 0 might be perfectly normal or it might mean some rows were never actually charged. describe will not answer those questions for you but it puts them in front of you immediately.

- count tells you how many non null values went into the statistics a second way to catch missing data.
- mean and std describe the center and spread of the column.
- min and max are your fastest way to catch outliers and obviously wrong values.
- the 25% 50% and 75% rows are the quartiles with 50% being the median.

---

### 5.1 Describing Non-Numeric Columns with include=all

By default describe quietly skips any column that is not numeric so text columns category columns and boolean columns all get left out. Pass `include="all"` and it summarizes every column instead numeric and non numeric together filling in whichever statistics make sense for each type.

```python
df.describe(include="all")

#        customer_id signup_date phone_number plan_type  monthly_spend
# count   1000.000000        1000          812      1000    1000.000000
# unique          NaN         365          801         3            NaN
# top             NaN  2025-01-14   9876543210     basic            NaN
# freq            NaN           7            2       540            NaN
# mean     500.500000         NaN          NaN       NaN      42.318000
# ...
```

![Describing Non-Numeric Columns with include=all](../images/data-inspection/1785442118097-720255111.png)

*include=all adds unique top and freq for text and object columns.*

For a non numeric column you get unique that is how many distinct values show up top that is the most frequent value and freq that is how many times that top value appears. Notice plan_type has only 3 unique values and basic shows up 540 times out of 1000 rows that alone tells you a lot about how customers are distributed across plans before you have written a single groupby.

---

## 6. Dtypes: A Focused Look at Column Types

info gives you dtypes as one column among several. Sometimes you just want that column on its own without everything else. `df.dtypes` gives you exactly that a clean list of every column name next to its type.

```python
print(df.dtypes)

# customer_id        int64
# signup_date          str
# phone_number         str
# plan_type            str
# monthly_spend    float64
# dtype: object
```

![Dtypes: A Focused Look at Column Types](../images/data-inspection/1785442118099-359228178.png)

*dtypes lists every column next to the type pandas actually assigned it.*

int64 and float64 are what you would expect for whole numbers and decimals. `str` is the text dtype that pandas 3 gives every column of strings. In pandas 2 and in a lot of older tutorials you will see `object` here instead. `object` still exists in pandas 3 as the catch all dtype for columns that hold a mix of Python objects such as numbers and lists together. Either way the lesson is the same: when a column you expected to be numeric shows up as `str` or `object` something is off.

---

### 6.1 When a Numeric Column Turns Into Text

Here is a gotcha you will run into constantly with real world data. You load a file you check dtypes and a column you were completely sure should be numeric price quantity score whatever it is comes back as `str` (or `object` in pandas 2) instead of int64 or float64.

![When a Numeric Column Turns Into an Object](../images/data-inspection/1785442118100-709747235.png)

*An unexpectedly object typed numeric column almost always means a stray non numeric value is hiding in there.*

Almost every time the cause is the same: somewhere in that column buried among thousands of clean numbers there is at least one value that is not actually a number. Maybe someone typed "unknown" instead of leaving a cell blank. Maybe a currency symbol snuck into one row. Maybe a stray space or a typo like "1O" with a letter O instead of a zero got entered by hand. Pandas cannot call the whole column numeric if even one entry does not fit so it falls back to text and treats every value including the real numbers as strings. One useful exception: common placeholders like `N/A` `NA` `null` and empty cells are already in the default `na_values` list of `read_csv` so they become proper missing values and do not break the dtype. Words like "unknown" or "TBD" are not on that list.

> **Why this matters beyond just labeling**
> 
> A numeric column stored as text breaks math in quiet and loud ways. Sorting compares characters so "100" lands before "9". Adding a number raises a TypeError. Worse some operations do not fail at all. Multiplying a text column by 2 repeats each string and `.sum()` glues all the strings together into one long string. Catching this at the dtypes check before you compute anything saves you from both confusing errors and silently wrong results.

```python
prices = pd.Series(["9.99", "4.50", "unknown"])

print((prices * 2).tolist())   # ['9.999.99', '4.504.50', 'unknownunknown']
print(prices.sum())            # 9.994.50unknown
print(pd.Series(["10", "9", "100"]).sort_values().tolist())   # ['10', '100', '9']
```

The fix itself belongs to a later lesson on cleaning and type conversion but the discovery step belongs here. The moment dtypes surprises you you already know exactly where to go looking.

---

## 7. Columns and Index: The Axis Labels

A DataFrame has two sets of labels one for each side. `df.columns` gives you the labels running across the top the column names. `df.index` gives you the labels running down the side one per row.

```python
print(df.columns)
# Index(['customer_id', 'signup_date', 'phone_number', 'plan_type',
#        'monthly_spend'],
#       dtype='str')

print(df.index)
# RangeIndex(start=0, stop=1000, step=1)
```

![Columns and Index: The Axis Labels](../images/data-inspection/1785442118100-771401783.png)

*columns and index are the two label axes that frame every DataFrame.*

Most of the time index is just a plain range of numbers starting at 0 like the example above that is what pandas assigns automatically if you never told it otherwise. But it does not have to be. Dates customer IDs or any column you choose can become the index instead and when that happens checking df.index right away tells you whether that setup actually happened the way you expected.

- df.columns.tolist() turns the column labels into a plain Python list handy for looping or checking membership.
- A quick "expected_col" in df.columns check catches typos before they turn into a KeyError three lines later.
- df.index is worth checking after any merge groupby or reset_index call since all three can change it in ways you did not intend.

---

## 8. Checking for Duplicate Rows

One more quick check belongs in this first pass: are there rows that are exact copies of each other? `df.duplicated()` returns a True or False for every row True meaning that row is a repeat of an earlier one.

```python
df.duplicated().sum()
# 14   meaning 14 rows are exact duplicates of an earlier row
```

![Checking for Duplicate Rows](../images/data-inspection/1785442118101-70771859.png)

*duplicated flags repeat rows and summing it gives you a quick duplicate count.*

You do not need to act on this right now and you definitely do not need to decide the right way to remove duplicates in this lesson. All you are doing here is noticing. A count of 14 duplicate rows out of 1000 is a fact worth knowing the moment you load the data even if the actual cleanup happens later.

> **Coming up in a later lesson**
> 
> Dropping duplicates properly deciding which copy to keep and deciding what counts as a duplicate in the first place like matching on some columns but not others gets its own dedicated lesson. For now duplicated and sum are just one more line in your first look routine.

---

## 9. Worked Example: A First Look at a Messy DataFrame

Let us put the whole routine together on one dataset the way you actually would the moment a new file lands on your desk. Say you just received a small file of product listings. To keep the example runnable the file contents sit in a string and `StringIO` makes that string behave like a file. A real file would be read exactly the same way with its path.

```python
import pandas as pd
from io import StringIO

products_csv = """product_id,name,price,in_stock
1,Mug,9.99,True
2,Notebook,4.50,True
3,Backpack,unknown,False
4,Water Bottle,12.00,True
5,Pen,1.25,True
6,Lunch Box,N/A,True
"""

df = pd.read_csv(StringIO(products_csv))
print(df.head(6))

#    product_id          name    price  in_stock
# 0           1           Mug     9.99      True
# 1           2      Notebook     4.50      True
# 2           3      Backpack  unknown     False
# 3           4  Water Bottle    12.00      True
# 4           5           Pen     1.25      True
# 5           6     Lunch Box      NaN      True
```

Already head is doing its job. Row 2 has a price of "unknown" in a column that should otherwise be plain decimal numbers. Row 5 shows NaN because `N/A` is one of the placeholders read_csv converts to a missing value on its own. Keep going with the routine instead of jumping to conclusions yet.

```python
print(df.shape)
# (6, 4)

df.info()

# <class 'pandas.DataFrame'>
# RangeIndex: 6 entries, 0 to 5
# Data columns (total 4 columns):
#  #   Column      Non-Null Count  Dtype
# ---  ------      --------------  -----
#  0   product_id  6 non-null      int64
#  1   name        6 non-null      str
#  2   price       5 non-null      str
#  3   in_stock    6 non-null      bool
# dtypes: bool(1), int64(1), str(2)
# memory usage: 350.0 bytes
```

shape confirms 6 rows and 4 columns matching what you expected from the file. But info raises two flags right away. price shows up as `str` not float64 which is a typing problem. And price has only 5 non null values out of 6 which is a missing data problem. One column has both problems at once.

```python
print(df.dtypes)

# product_id    int64
# name            str
# price           str
# in_stock       bool
# dtype: object
```

dtypes confirms it a second way: price is `str`. Given what head already showed you the "unknown" text sitting in row 2 is almost certainly the reason. One stray non numeric value was enough to push the entire column out of float64 and into text.

```python
print(df[df["price"].apply(lambda v: not str(v).replace(".", "", 1).isdigit())])

#    product_id       name    price  in_stock
# 2           3   Backpack  unknown     False
# 5           6  Lunch Box      NaN      True
```

That line keeps only the rows whose price does not look like a plain number and two rows come back. Row 2 is the Backpack with the text "unknown" which is the value that broke the dtype. Row 5 is the Lunch Box whose missing value shows up because `str(NaN)` is the text "nan". This is exactly the kind of thing describe would have made harder to spot since describe by default silently skips text columns altogether.

```python
print(df.describe())

#        product_id
# count    6.000000
# mean     3.500000
# std      1.870829
# min      1.000000
# 25%      2.250000
# 50%      3.500000
# 75%      4.750000
# max      6.000000
```

Notice price is completely missing from that output no mean no max nothing because pandas cannot compute statistics on a text column. That absence is itself a clue pointing straight back to the dtypes problem you already found. Chase describe with include="all" instead and price would show up again but only with unique top and freq never with a mean.

![Worked Example: A First Look at a Messy DataFrame](../images/data-inspection/1785442118101-871720795.png)

*The same five checks run in order catch nearly every early problem in a new dataset.*

Five commands run in the same order every time just uncovered a real data quality issue before a single calculation was attempted. That is the entire point of this lesson. head and tail gave you a first look shape confirmed the size info flagged the text dtype and the missing value dtypes confirmed it and a quick filter pinned down exactly which row was responsible. Fixing it converting price back to numeric and deciding what "unknown" should actually become is a job for the Handling Missing Values and Changing Data Types lessons later in this module.

---

## 10. Wrap-Up

Every one of these methods is read only quick to run and safe to call as often as you like. Make running them a reflex not a task you remember to do only after something breaks.

| Method | What it tells you |
|---|---|
| df.head() / df.tail() | A quick visual peek at the first or last rows |
| df.shape | Row count and column count as a tuple |
| df.info() | Column names non null counts and dtypes together |
| df.describe() | count mean std min quartiles and max for numeric columns |
| df.describe(include="all") | Adds unique top and freq for non numeric columns |
| df.dtypes | Just the type of each column on its own |
| df.columns / df.index | The two label axes framing the DataFrame |
| df.duplicated().sum() | A quick count of exact duplicate rows |

1. Always look do not assume. A dataset never behaves exactly the way its filename or documentation promises.
2. A non null count lower than the row count in info is your earliest signal of missing data.
3. A `str` or `object` dtype on a column you expected to be numeric almost always means a stray non numeric value snuck in somewhere.
4. None of this fixes anything by itself. It only tells you where to look next.

With this routine in your hands you will never again run an analysis on a DataFrame you have not actually looked at first. The next lesson on indexing with loc and iloc teaches you how to pull out exactly the rows and columns you want to look at more closely. The fixes for the missing phone numbers and the "unknown" price come a little later in this module in Handling Missing Values Removing Duplicates and Changing Data Types.

