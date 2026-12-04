# Date & Time Operations

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Data Cleaning & Feature Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/date-time-operations

Say you have a column full of timestamps order_date signup_date event_time whatever it is. It is already proper datetime64 dtype you converted it with pd.to_datetime() back in the changing data types lesson. Now what? Handing that raw column straight to a model does almost nothing useful. This lesson is about the dt accessor the tool that lets you crack a datetime column open and pull out the pieces a model can actually learn from.

![Date & Time Operations](../images/date-time-operations/1785442417493-493976998.png)

*The whole lesson in one picture: raw timestamps in useful features out.*

---

## 1. Introduction

Think about what a raw datetime value actually is. pd.to_datetime() gives you real Timestamp objects but pandas stores them as plain 64 bit integers that count time units since midnight on 1 January 1970. In pandas 3 a column parsed from text uses microseconds as its unit by default so a date in 2025 becomes a 16 digit number. If you hand that integer straight to a model as a single feature you are asking it to find a relationship between a huge ever increasing count and whatever you are trying to predict. That basically never works well.

Every code block in this lesson continues from the small orders table below. Run this setup first. It builds four orders with an order time and a delivery time and converts both columns to datetime.

```python
import numpy as np
import pandas as pd

df = pd.DataFrame({
    "order_date": ["2025-07-03 09:15", "2025-07-05 18:40", "2025-12-28 11:05", "2026-01-02 20:30"],
    "delivered_date": ["2025-07-08 12:27", "2025-07-07 19:21", "2026-01-01 10:00", "2026-01-04 08:10"],
})
df["order_date"] = pd.to_datetime(df["order_date"])
df["delivered_date"] = pd.to_datetime(df["delivered_date"])

print(df.dtypes)
print(df["order_date"].astype("int64"))

# order_date        datetime64[us]
# delivered_date    datetime64[us]
# dtype: object
# 0    1751534100000000
# 1    1751740800000000
# 2    1766919900000000
# 3    1767385800000000
# Name: order_date, dtype: int64
# huge counts of microseconds that mean very little to a model
```

But the individual pieces that timestamp is made of the day of the week the month whether it falls on a weekend are a completely different story. A model can absolutely learn that weekend orders behave differently from weekday orders or that December looks nothing like a normal month for a retail business. Turning one raw timestamp into several separate meaningful features is the entire point of this lesson. That reframing from a single number the model cannot use to several numbers it very much can is what feature engineering on a datetime column really means.

---

## 2. The dt Accessor

If a column has already been converted to datetime64 dtype pandas gives you a special namespace attached to it called dt. You have already met its cousin. The str accessor from the string operations lesson let you run one vectorized operation like str.lower() or str.contains() across an entire column of text at once no loop required. dt works exactly the same way except every operation it exposes is about extracting or manipulating a piece of a date instead of a piece of text.

![The dt Accessor](../images/date-time-operations/1785442417493-615671836.png)

*Same vectorized elementwise idea applied to dates instead of text.*

The syntax is always the same shape: df[column].dt.attribute for a plain read on the value or df[column].dt.method() when it needs parentheses because it is a method rather than a property. Both return a new Series the same length as the original column computed elementwise across every row in one vectorized pass.

Treat dt exactly the way you already treat str: reach for it instead of writing a python loop or an apply with a lambda. df["order_date"].dt.year runs across the whole column in one vectorized pass and will be dramatically faster than looping row by row once your DataFrame has any real size to it.

> **dt Needs a Real Datetime64 Column First**
> 
> If the column is still plain text that merely looks like a date calling dt on it raises AttributeError: Can only use .dt accessor with datetimelike values. Convert it first with pd.to_datetime() covered in the changing data types lesson before reaching for anything in this lesson.

```python
print(df["order_date"].dt.year)

# 0    2025
# 1    2025
# 2    2025
# 3    2026
# Name: order_date, dtype: int32
```

---

## 3. Extracting Basic Date Components

Once a column is datetime64 dt exposes a whole set of components you can pull straight out of it. These are the building blocks almost every datetime feature engineering pipeline starts with.

- dt.year the four digit year
- dt.month 1 through 12
- dt.day the day of the month 1 through 31
- dt.hour 0 through 23 only meaningful if the column actually carries a time component
- dt.minute and dt.second finer grained time components

---

### 3.1 Year Month and Day

These three are the ones you will reach for constantly. Each call returns an integer Series same length as the original column.

```python
df["order_year"] = df["order_date"].dt.year
df["order_month"] = df["order_date"].dt.month
df["order_day"] = df["order_date"].dt.day
print(df[["order_date", "order_year", "order_month", "order_day"]])

#            order_date  order_year  order_month  order_day
# 0 2025-07-03 09:15:00        2025            7          3
# 1 2025-07-05 18:40:00        2025            7          5
# 2 2025-12-28 11:05:00        2025           12         28
# 3 2026-01-02 20:30:00        2026            1          2
```

![Year Month and Day](../images/date-time-operations/1785442417494-466420958.png)

*Four separate features pulled out of one column no loop involved.*

---

### 3.2 Hour and Minute

If the original column has a real time component attached and not just midnight for every row then dt.hour is genuinely useful. Website traffic support ticket volume food delivery orders and app usage all vary enormously by hour of day and that is a strong feature for plenty of models.

```python
df["order_hour"] = df["order_date"].dt.hour
print(df["order_hour"].tolist())

# [9, 18, 11, 20]
```

Watch out for one thing here. If your source data was only ever a date with no time attached pandas fills in midnight 00:00:00 as the time for every row when it parses it. dt.hour will then return 0 for every single row that is not useful information it is just a side effect of how the column was created.

> **Check What Time Resolution Your Column Actually Has**
> 
> Before you build features off dt.hour or dt.minute check whether the source data genuinely varies at that resolution. A column parsed from a plain date column will report hour 0 for every row and a feature that is the same value for every row is worthless to a model.

---

## 4. Day of Week as an Integer and as a Name

dt.day_of_week is one of the single most useful datetime features you can engineer and pandas gives you two ways to get at it.

```python
print(df["order_date"].dt.day_of_week.tolist())

# [3, 5, 6, 4]
```

This returns a plain integer 0 through 6 where Monday is 0 and Sunday is 6. It is compact it sorts predictably and most models are perfectly happy consuming it directly as a number. Older code often writes dt.dayofweek or dt.weekday. Both still work in pandas 3 but they are deprecated and raise a warning so use dt.day_of_week in new code.

```python
print(df["order_date"].dt.day_name().tolist())

# ['Thursday', 'Saturday', 'Sunday', 'Friday']
```

dt.day_name() gives you the same information as an actual readable string Monday Tuesday and so on. It is not something you feed to most models directly but it is exactly what you want for a chart label a print statement while you are debugging or a groupby result you want to read at a glance.

![Day of Week as an Integer and as a Name](../images/date-time-operations/1785442417494-375740712.png)

*Same information two different shapes for two different jobs.*

| dt.day_of_week value | Weekday |
|---|---|
| 0 | Monday |
| 1 | Tuesday |
| 2 | Wednesday |
| 3 | Thursday |
| 4 | Friday |
| 5 | Saturday |
| 6 | Sunday |

---

## 5. Engineering the is_weekend Feature

dt.day_of_week is genuinely important on its own but one specific feature built from it comes up constantly in real projects: is_weekend. Since Saturday is 5 and Sunday is 6 checking whether day_of_week is 5 or 6 tells you whether a given row fell on a weekend.

```python
df["is_weekend"] = df["order_date"].dt.day_of_week >= 5
print(df[["order_date", "is_weekend"]])

#            order_date  is_weekend
# 0 2025-07-03 09:15:00       False
# 1 2025-07-05 18:40:00        True
# 2 2025-12-28 11:05:00        True
# 3 2026-01-02 20:30:00       False
```

![Engineering the is_weekend Feature](../images/date-time-operations/1785442417494-228693387.png)

*One comparison turns a weekly cycle into a clean yes or no feature.*

This single boolean feature often carries more predictive power than you would expect. Retail sales restaurant traffic ride share demand gym check ins all of them shift meaningfully between weekday and weekend behavior and a model that can see is_weekend directly does not have to reconstruct that pattern indirectly from the raw date.

| Feature given to the model | What the model can learn |
|---|---|
| Raw order_date timestamp | Almost nothing directly the number itself carries no learnable weekly pattern |
| day_of_week integer | Which of the seven weekly patterns a row belongs to |
| is_weekend boolean | The single sharpest weekday versus weekend split often the strongest signal of the three |

> **Day of Week Frequently Beats the Raw Date**
> 
> For problems like sales forecasting or traffic prediction day_of_week and is_weekend are often far more predictive than the literal calendar date. The date tells the model almost nothing about repeating weekly behavior on its own the day of week tells it exactly that.

---

## 6. Extracting Quarter for Business Data

Plenty of business and financial data is organized around quarters rather than months. dt.quarter gives you that grouping directly an integer from 1 to 4.

```python
print(df["order_date"].dt.quarter.tolist())

# [3, 3, 4, 1]
```

![Extracting Quarter for Business Data](../images/date-time-operations/1785442417495-395065337.png)

*A coarser calendar aware grouping business and finance data is usually organized around anyway.*

This is a natural feature whenever you are working with revenue earnings budget cycles or anything else a business actually plans around a quarterly rhythm. It is a coarser sometimes more stable signal than month when a full twelve way split would be too granular for how much data you have.

| Quarter | Months |
|---|---|
| Q1 | January February March |
| Q2 | April May June |
| Q3 | July August September |
| Q4 | October November December |

---

## 7. Computing Durations Between Two Dates

A single datetime column gets you components. Two datetime columns get you something arguably even more useful: a duration between them. Customer tenure delivery time time to resolution all of these are duration features built by subtracting one datetime column from another.

---

### 7.1 Subtracting Datetime Columns

Subtract one datetime Series from another and pandas does not give you back a plain number. It gives you back a Series of Timedeltas which are proper representations of elapsed spans of time.

```python
delivery_time = df["delivered_date"] - df["order_date"]
print(delivery_time)

# 0   5 days 03:12:00
# 1   2 days 00:41:00
# 2   3 days 22:55:00
# 3   1 days 11:40:00
# dtype: timedelta64[us]
```

![Subtracting Datetime Columns](../images/date-time-operations/1785442417495-279165756.png)

*Subtracting two datetimes never gives you a plain number it gives you a Timedelta.*

That Timedelta carries days hours minutes and seconds all bundled together that is exact and correct but it is not yet the kind of plain numeric feature most models want to consume.

---

### 7.2 Pulling a Plain Integer With dt.days

This is where dt shows up again this time on a Timedelta Series rather than a datetime Series. dt.days extracts just the whole number of days out of that duration discarding the leftover hours and minutes and hands you back a plain integer. When the leftover hours matter use dt.total_seconds() and divide by 3600 to get the duration in hours as a decimal number.

```python
df["delivery_days"] = delivery_time.dt.days
df["delivery_hours"] = delivery_time.dt.total_seconds() / 3600
print(df[["delivery_days", "delivery_hours"]].round(2))

#    delivery_days  delivery_hours
# 0              5          123.20
# 1              2           48.68
# 2              3           94.92
# 3              1           35.67
```

![Pulling a Plain Integer With dt.days](../images/date-time-operations/1785442417496-418688331.png)

*The Timedelta collapses down to one clean integer column.*

This exact pattern subtract two datetime columns then call dt.days on the result is one of the most common feature engineering moves you will make. Customer tenure is today minus signup_date. Delivery time is delivered_date minus order_date. Time to resolution is closed_at minus opened_at. Same two lines different column names every time.

---

## 8. The Cyclical Feature Gotcha

Here is a genuinely important trap that catches people who are new to this. Month and day of week look like ordinary integers but they are not ordinary integers they are cyclical. December is month 12 and January is month 1. Numerically those two values are about as far apart as they can possibly be. In real calendar time they are neighbors December 31st is followed immediately by January 1st.

![The Cyclical Feature Gotcha](../images/date-time-operations/1785442417685-270727564.png)

*The gap between 12 and 1 is huge on a number line and nonexistent on a calendar.*

> **A Plain Integer Does Not Know About the Wraparound**
> 
> If you feed month straight into a model as the integer 1 through 12 the model has no way to know that 12 and 1 are actually next to each other. It will treat December and January as maximally different when in reality they are adjacent. The exact same problem hits day_of_week Sunday 6 and Monday 0 are adjacent days in reality but sit at opposite ends of the integer range.

For plenty of models this does not matter much tree based models like random forests and gradient boosting can often work around it by splitting on the value directly. But for models that are sensitive to numeric distance like linear models k nearest neighbors or neural networks the gap can genuinely hurt.

---

### 8.1 Sine and Cosine Encoding as the Fix

The standard fix is to encode the cyclical value as a point on a circle instead of a straight line using sine and cosine together. December and January end up close together on that circle exactly the way they are close together in real time. This lesson will not go deep into the math behind it just flag that it is the standard well known technique to reach for whenever a cyclical feature like month day of week or hour genuinely needs to respect its own wraparound.

```python
df["month_sin"] = np.sin(2 * np.pi * df["order_date"].dt.month / 12)
df["month_cos"] = np.cos(2 * np.pi * df["order_date"].dt.month / 12)
print(df[["order_month", "month_sin", "month_cos"]].round(3))

#    order_month  month_sin  month_cos
# 0            7       -0.5     -0.866
# 1            7       -0.5     -0.866
# 2           12       -0.0      1.000
# 3            1        0.5      0.866
```

![Sine and Cosine Encoding as the Fix](../images/date-time-operations/1785442417686-28853197.png)

*Two smooth columns replace one integer and together they preserve the wraparound.*

Two new columns replace the one raw month integer and together they preserve the wraparound a plain integer throws away. Look at the output. December lands at sin 0 and cos 1 (the -0.0 is just floating point rounding) while January lands at sin 0.5 and cos 0.866. Those two points sit right next to each other on the circle even though 12 and 1 are far apart as integers. Keep this technique in your back pocket. You will not need it for every project but when a cyclical feature is clearly hurting a model's accuracy this is where you reach.

---

## 9. Worked Example: Engineering Features From order_date

Put all of it together on a realistic table. Say you have an orders DataFrame with a raw order_date column and a delivered_date column that are still plain text as they would be straight after reading a CSV. Here is a full feature engineering pass across both starting from scratch.

```python
import pandas as pd

df = pd.DataFrame({
    "order_date": ["2025-07-03 09:15", "2025-07-05 18:40", "2025-12-28 11:05", "2026-01-02 20:30"],
    "delivered_date": ["2025-07-08 12:27", "2025-07-07 19:21", "2026-01-01 10:00", "2026-01-04 08:10"],
})

df["order_date"] = pd.to_datetime(df["order_date"])
df["delivered_date"] = pd.to_datetime(df["delivered_date"])

df["order_day_of_week"] = df["order_date"].dt.day_of_week
df["is_weekend"] = df["order_date"].dt.day_of_week >= 5
df["order_quarter"] = df["order_date"].dt.quarter

delivery_time = df["delivered_date"] - df["order_date"]
df["delivery_days"] = delivery_time.dt.days

print(df[["order_day_of_week", "is_weekend", "order_quarter", "delivery_days"]])

#    order_day_of_week  is_weekend  order_quarter  delivery_days
# 0                  3       False              3              5
# 1                  5        True              3              2
# 2                  6        True              4              3
# 3                  4       False              1              1
```

![Worked Example: Engineering Features From order_date](../images/date-time-operations/1785442417686-8836180.png)

*One raw column pair four engineered features zero loops.*

| New column | Built from | What it captures |
|---|---|---|
| order_day_of_week | order_date.dt.day_of_week | Which day of the week the order was placed |
| is_weekend | order_date.dt.day_of_week | Whether the order landed on a Saturday or Sunday |
| order_quarter | order_date.dt.quarter | Which business quarter the order falls in |
| delivery_days | delivered_date minus order_date then dt.days | How many days the delivery actually took |

One raw column plus one paired column just became four genuinely useful features none of which needed a single explicit loop. That is the whole value of the dt accessor: it takes something a model cannot use directly and turns it into several things it can.

---

## 10. Recap and What Is Next

- A raw datetime column is close to useless to a model on its own it is really just a large number under the hood.
- The dt accessor is the datetime equivalent of str one vectorized call extracts a component from every row at once.
- dt.year dt.month dt.day and dt.hour pull the basic building blocks out of a datetime column.
- dt.day_of_week returns an integer 0 through 6 for Monday through Sunday and dt.day_name() returns the same thing as a readable string.
- is_weekend built by checking whether day_of_week is 5 or 6 is one of the most consistently useful features you can derive from a date.
- dt.quarter groups dates into the four periods most business and financial reporting is organized around.
- Subtracting two datetime columns produces a Timedelta and calling dt.days on that Timedelta pulls out a plain integer duration the pattern behind features like tenure and delivery time.
- Month and day of week are cyclical not ordinary integers and sine and cosine encoding is the standard fix when that wraparound actually matters to your model.

This lesson deliberately stayed at the feature engineering level pulling useful signals out of a column that is already datetime64 dtype. There is a lot more to pandas datetime handling than this: the Timestamp object itself date_range for generating date sequences and resampling for aggregating time indexed data are all coming up in the dedicated Time Series with Pandas module later in this course that goes into that mechanics in real depth. For now you have what you need to turn any datetime column into features a model can actually learn from.

