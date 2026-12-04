# Datetime

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Time Series with Pandas* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/datetime

## 1. Introduction

Every DataFrame you have built so far in this course could be shuffled row by row and lose nothing. Sort a table of customers by name instead of by signup date and every row still means exactly what it meant before. Time series data does not work that way. A stock price or a sensor reading or a server's CPU usage logged every minute depends on its neighbours. Yesterday's closing price is not just another data point sitting somewhere in the table. It is direct context for understanding today's price. Move it or drop it or process it out of order and you have quietly broken the meaning of the data. That is why time series gets its own module in this course instead of a few extra methods bolted onto the DataFrame skills you already have.

![Introduction](../images/datetime/1785442560612-37462102.png)

*In a time series position in time is the context. In a normal table row order rarely matters at all.*

Order and continuity are the two things that change everything. A gap in a table of customers is just a missing customer. A gap in a time series a day where no reading was recorded can quietly break every rolling average every trend calculation and every model built on top of it later in this module. pandas has an entire dtype and an entire index type built specifically to respect this and that is what this lesson is about.

- Order matters: a time series has a natural before and after that a normal table does not.
- Continuity matters: gaps and irregular spacing change what calculations like rolling averages actually mean.
- Position carries meaning: a row's neighbors are part of its context not just other unrelated rows in the same table.

| Normal tabular row | Time series row |
|---|---|
| Order can be shuffled without changing meaning | Order encodes real information before and after matters |
| Each row usually stands alone | Each row is context for its neighbors |
| A missing row is just a missing record | A missing row can break rolling calculations and trends downstream |

You already met pd.to_datetime() and the dt accessor earlier in this course when converting a messy text column into a real date and when pulling features like day of week out of it. Both of those lessons deliberately stopped at the surface level. This lesson goes underneath: what a datetime64 value actually is how to make a datetime column the backbone of your DataFrame instead of just another column and how to handle the timezone traps that catch almost everyone at least once.

---

## 2. The datetime64 Dtype Under the Hood

Recall from the NumPy Fundamentals module that every NumPy array has a dtype a fixed uniform type that describes how each element is stored in memory things like int64 or float64. pandas' datetime64 is really just another one of those fixed width NumPy dtypes and understanding what it stores underneath changes how you think about every date in your DataFrame.

```python
import pandas as pd

ts = pd.Timestamp("2024-01-15")
print(ts.value)
# 1705276800000000000
```

That giant number is not a coincidence or a formatting quirk. Under the hood a datetime64 value is a single 64 bit integer that counts fixed units of time since a reference point: midnight January 1st 1970 also known as the Unix epoch. The unit is called the resolution and it can be seconds milliseconds microseconds or nanoseconds. The value attribute always reports the count in nanoseconds so January 15th 2024 shows up as 1705276800000000000 nanoseconds after that starting line. Every date and time your DataFrame stores no matter how it looks when you print it is really just one integer relative to the epoch.

![The datetime64 Dtype Under the Hood](../images/datetime/1785442560612-888098197.png)

*Every datetime64 value is really this single integer wearing a human readable disguise.*

> **Why January 1970 specifically**
> 
> There is no deep reason beyond convention. Unix systems picked that moment as their reference point decades ago and nearly every modern data tool pandas included inherited it. You never need to think about the epoch directly. Just know it is there underneath every timestamp you work with.

> **pandas 3 stores microseconds by default**
> 
> In pandas 3 dates parsed from strings with pd.Timestamp pd.to_datetime or pd.date_range get the resolution datetime64[us] which means microseconds. Older pandas versions always used datetime64[ns]. You will see both in tutorials and Stack Overflow answers. The behaviour you use day to day is the same. Only the dtype name in printed output changes and you can switch with .as_unit("ns") when another library needs nanoseconds.

---

### 2.1 Why This Makes Datetime Arithmetic So Fast

This is exactly why datetime arithmetic in pandas is so fast. Subtracting one Timestamp from another does not involve parsing calendars counting days in each month or worrying about leap years at the moment of calculation. It reduces to plain integer subtraction on two 64 bit numbers the same kind of vectorized integer math NumPy already does extremely well.

```python
a = pd.Timestamp("2024-02-01")
b = pd.Timestamp("2024-01-15")
diff = a - b
print(diff)
# 17 days 00:00:00

print((a.value - b.value) / 1e9 / 86400)
# 17.0, the same answer computed from raw integers
```

![Why This Makes Datetime Arithmetic So Fast](../images/datetime/1785442560613-119797344.png)

*Timestamp subtraction is integer subtraction wearing a Timedelta costume.*

This is also why a whole column of datetime64 values behaves like any other NumPy array under the hood an array of int64 numbers that pandas knows how to format as readable dates. Comparing sorting and subtracting an entire column of dates is just as vectorized and just as fast as any other NumPy operation you learned in the earlier module.

> **The nanosecond range limit**
> 
> Because the value is a 64 bit integer the resolution decides how far it can reach. datetime64[ns] counts nanoseconds so it can only represent dates from roughly the year 1677 to the year 2262. Anything outside that range raises an OutOfBoundsDatetime error. The microsecond resolution that pandas 3 uses by default reaches about 290,000 years either side of 1970 so old historical dates now parse fine. This limit only bites when you force a column to nanoseconds with .as_unit("ns").

---

## 3. Setting a Datetime Column as the Index

So far in this course a DataFrame's index has mostly been an afterthought the default 0 1 2 row numbers pandas assigns automatically. For time series work the index becomes the single most important structural decision you make. Once a column holds proper datetime64 values set_index() promotes that column into the DataFrame's index turning it from just another column into the thing every row is organized by.

```python
import pandas as pd

df = pd.DataFrame({
    "date": ["2024-01-15", "2024-01-16", "2024-01-17"],
    "sales": [120, 135, 128],
})
df["date"] = pd.to_datetime(df["date"])
df = df.set_index("date")
print(df.index)
# DatetimeIndex(['2024-01-15', '2024-01-16', '2024-01-17'],
#               dtype='datetime64[us]', name='date', freq=None)
```

![Setting a Datetime Column as the Index](../images/datetime/1785442560613-661639134.png)

*set_index turns a datetime column into the structural backbone of the DataFrame.*

Notice the type of that index in the output: DatetimeIndex not the plain RangeIndex a fresh DataFrame gets by default. That specific index type is what unlocks everything else in this lesson.

---

### 3.1 Why the Index Not Just a Column

You could in principle leave the date as an ordinary column and never touch the index at all. Nothing stops you. But a plain integer index treats row 47 as just row 47 it has no idea that row 47 happens to represent March 3rd. A DatetimeIndex by contrast knows it is holding dates and pandas gives it date aware powers that a regular column and a regular index simply do not have. The next section is exactly that payoff.

---

## 4. Date Based Slicing With a DatetimeIndex

This is the single biggest reason to bother setting a datetime column as the index at all. Once your index is a proper DatetimeIndex you can slice straight into it using nothing but a date string and pandas understands exactly what you mean.

```python
df.loc["2024-01"]
```

That one line pulls out every row whose index falls anywhere in January 2024. An entire month is selected with a plain string. No boolean mask no comparing year and month columns by hand and no condition on df.index.year and df.index.month together. pandas parses "2024-01" as a partial date figures out the full range it covers and slices directly. Always go through .loc for this. Older code wrote df["2024-01"] without .loc but that shortcut was deprecated in pandas 2 and in pandas 3 it raises a KeyError.

![Date Based Slicing With a DatetimeIndex](../images/datetime/1785442561051-674110545.png)

*One partial date string an entire month of rows no boolean mask required.*

> **Keep it sorted**
> 
> Date based slicing works best and is fastest when the DatetimeIndex is already sorted in order. Most real data arrives sorted already but if you are ever unsure df.sort_index() fixes it in one call before you start slicing.

---

### 4.1 Slicing a Range of Dates

The same trick extends to a range. Give pandas a start date and an end date separated by a colon just like a normal Python slice and it returns every row whose index falls between them.

```python
df.loc["2024-01-15":"2024-02-01"]
```

![Slicing a Range of Dates](../images/datetime/1785442561053-548098390.png)

*A date range slice pulls out exactly the window you name both ends included.*

> **Both ends are included**
> 
> Unlike a normal Python list slice where the end index is excluded a DatetimeIndex range slice like this one includes both endpoints. df.loc["2024-01-15":"2024-02-01"] includes February 1st itself not just the days before it.

| Index type | Slice by month string | Slice by date range |
|---|---|---|
| Plain RangeIndex (0 1 2...) | Not supported | Not supported |
| DatetimeIndex | Supported e.g. df.loc["2024-01"] | Supported e.g. df.loc["2024-01-15":"2024-02-01"] |

That difference is the entire practical argument for setting a datetime column as the index in the first place. A regular column supports none of this. An index does.

---

## 5. Timezone Awareness

Every Timestamp you have used so far in this lesson has been naive: a date and a time with no information about which timezone that time is actually in. 9:30 AM on its own does not say 9:30 AM where. Naive timestamps work fine right up until you need to compare data collected in different timezones or hand data off to a system that expects timezone aware values at which point the missing information becomes a real problem.

```python
ts = pd.Timestamp("2024-01-15 09:30:00")
print(ts.tz)
# None
```

![Timezone Awareness](../images/datetime/1785442561053-275625157.png)

*A naive timestamp knows the clock time but has no idea which timezone that clock belongs to.*

---

### 5.1 tz_localize: Attaching a Timezone to Naive Data

tz_localize() takes a naive datetime and attaches a timezone label to it without changing the underlying clock time at all. You are telling pandas what timezone this naive data was always in not converting it to a different one.

```python
idx = pd.DatetimeIndex(["2024-01-15 09:30:00", "2024-01-16 09:30:00"])
df = pd.DataFrame({"price": [101.5, 102.0]}, index=idx)

df.index = df.index.tz_localize("America/New_York")
print(df.index[0])
# 2024-01-15 09:30:00-05:00
```

![tz_localize: Attaching a Timezone to Naive Data](../images/datetime/1785442561054-198810097.png)

*tz_localize labels naive data with a timezone it does not shift the clock time.*

---

### 5.2 tz_convert: Switching an Already Aware Timestamp to a Different Timezone

tz_convert() is the other half of the pair and it only works on data that is already timezone aware. Where tz_localize attaches a label without moving the clock tz_convert actually shifts the wall clock time so it displays correctly in a new timezone while still pointing at the exact same instant.

```python
df_utc_index = df.index.tz_convert("UTC")
print(df_utc_index[0])
# 2024-01-15 14:30:00+00:00

print(df.index.tz_convert("Asia/Kolkata")[0])
# 2024-01-15 20:00:00+05:30
```

![tz_convert: Switching an Already Aware Timestamp to a Different Timezone](../images/datetime/1785442561054-357058785.png)

*tz_convert moves the same instant onto a different timezone's clock.*

| Method | Starting point | What it does |
|---|---|---|
| tz_localize | Naive no timezone attached | Attaches a timezone label clock time stays the same |
| tz_convert | Aware already has a timezone | Shifts the clock time to a different timezone same instant |

---

### 5.3 The Naive Versus Aware Mixing Bug

Here is the genuinely common real world bug: mixing a naive datetime with a timezone aware one in the same operation. It happens more often than you would expect one column gets localized and another does not or you join two DataFrames built at different points in a pipeline one timezone aware and one not. pandas refuses to guess which timezone the naive side belongs to and raises an error instead.

```python
naive = pd.Timestamp("2024-01-15 09:30:00")
aware = pd.Timestamp("2024-01-15 09:30:00", tz="UTC")

naive < aware
# TypeError: Cannot compare tz-naive and tz-aware timestamps
```

![The Naive Versus Aware Mixing Bug](../images/datetime/1785442561054-313231018.png)

*pandas will not guess a timezone for you mixing naive and aware data fails loudly instead of silently.*

> **How to actually fix it**
> 
> There is no shortcut around this. You have to make both sides agree. Either localize the naive side with tz_localize so it becomes aware or strip the timezone off the aware side with tz_localize(None). Pick whichever matches what the rest of your pipeline expects. The fix is simple. The hard part is noticing the mismatch before pandas throws the error at you.

```python
print(naive.tz_localize("UTC") < aware)
# False, both sides are now aware and equal

print(naive < aware.tz_localize(None))
# False, both sides are now naive and equal
```

---

## 6. DatetimeIndex Attributes

You already know the dt accessor from earlier in this course the way df["date"].dt.year pulls the year out of an ordinary datetime64 column. Once that same information lives in the index instead of a column you do not need the dt accessor at all. A DatetimeIndex exposes the exact same set of date components directly as attributes. One naming detail: use day_of_week. The older spellings dayofweek and weekday still run in pandas 3.1 but print a deprecation warning and are due to be removed.

```python
print(df.index.year)
# Index([2024, 2024], dtype='int32')

print(df.index.day_of_week)
# Index([0, 1], dtype='int32')
```

![DatetimeIndex Attributes](../images/datetime/1785442561055-245849277.png)

*The DatetimeIndex mirrors the dt accessor just without needing dt at all.*

| Index attribute | Returns |
|---|---|
| index.year | The year of every timestamp in the index |
| index.month | The month 1 through 12 of every timestamp |
| index.day | The day of the month of every timestamp |
| index.day_of_week | 0 through 6 for Monday through Sunday |
| index.quarter | Which calendar quarter 1 through 4 each timestamp falls in |

You can combine these attributes with boolean filtering exactly the way you would with the dt accessor. For example df[df.index.day_of_week >= 5] keeps only the Saturday and Sunday rows straight from the index with no separate column required. In the two row df above both dates are weekdays so the result is empty but the same line works on any DatetimeIndex.

```python
weekend_rows = df[df.index.day_of_week >= 5]
print(len(weekend_rows))
# 0
```

Everything you learned about extracting date components with dt still applies conceptually it has just moved from a column level operation to an index level attribute. The two are close enough that switching between them is mostly a matter of remembering whether your dates currently live in a column or in the index.

---

## 7. Worked Example: Daily Readings Sliced to One Month

Put the whole lesson together on a small realistic dataset: 90 days of daily temperature readings from a single sensor starting January 1st 2024.

```python
import pandas as pd

data = {
    "date": pd.date_range("2024-01-01", periods=90, freq="D"),
    "temperature": [round(5 + i * 0.15, 1) for i in range(90)],
}
readings = pd.DataFrame(data)
print(readings.head(3))
```

| date | temperature |
|---|---|
| 2024-01-01 | 5.0 |
| 2024-01-02 | 5.2 |
| 2024-01-03 | 5.3 |

Right now date is just an ordinary column and readings has the default integer index. The first step is converting date to datetime64 if it were not already and promoting it into the index.

```python
readings["date"] = pd.to_datetime(readings["date"])
readings = readings.set_index("date")
print(type(readings.index).__name__, readings.index.dtype)
# DatetimeIndex datetime64[us]

print(readings.index.min(), readings.index.max())
# 2024-01-01 00:00:00 2024-03-30 00:00:00
```

With a proper DatetimeIndex in place pulling out exactly one month of readings January is a single line.

```python
january_readings = readings.loc["2024-01"]
print(january_readings.shape)
# (31, 1)

print(january_readings.index.min(), january_readings.index.max())
# 2024-01-01 00:00:00 2024-01-31 00:00:00
```

![Worked Example: Daily Readings Sliced to One Month](../images/datetime/1785442561055-978481004.png)

*Same pattern as every example in this lesson: set the index then slice by date.*

31 rows out of the original 90 every single one of them from January pulled out without writing a single boolean condition. That is the entire payoff of treating your datetime column as the index instead of just another column sitting in the DataFrame.

---

## 8. Recap

- Time series data gets its own module because a row's meaning is tied to its position in time relative to its neighbors not just to the values inside that row.
- datetime64 is really a 64 bit integer counting fixed units since January 1st 1970. pandas 3 uses microseconds by default and older versions used nanoseconds. That is why datetime arithmetic reduces to fast integer math.
- set_index() promotes a datetime64 column into a DatetimeIndex turning dates from just another column into the DataFrame's organizing structure.
- A DatetimeIndex unlocks direct date based slicing with .loc: an entire month with a string like 2024-01 or a range between two dates. Neither works on a plain integer index.
- A naive timestamp has no timezone attached tz_localize attaches one to naive data and tz_convert shifts already aware data onto a different timezone's clock.
- Mixing naive and timezone aware datetimes in the same comparison raises a TypeError pandas will not silently guess which timezone the naive side belongs to.
- A DatetimeIndex exposes year month day day_of_week and more directly as attributes the same information the dt accessor gives you at the column level.

This lesson focused on the foundation: what a datetime64 value actually is and how to use a DatetimeIndex to slice and organize your data by date. The rest of this module builds directly on top of it. Timestamp goes deeper into the single datetime object itself Date Range covers generating sequences of dates from scratch and Resampling and Rolling Window coming up soon are where a properly set DatetimeIndex really starts to pay off.

