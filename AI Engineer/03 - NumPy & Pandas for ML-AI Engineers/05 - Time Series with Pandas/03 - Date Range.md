# Date Range

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Time Series with Pandas* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/date-range

Picture this: you are building a habit tracker and you want to show a full calendar grid for the current month every single day already laid out even before the user has logged anything. Or maybe you are pulling stock prices and you need a complete list of every trading day in the last quarter so you can line your real data up against it and instantly see which days you are missing. Both of these are the same underlying problem. You need a clean complete evenly spaced sequence of dates to work against and pandas hands you exactly that with one function `pd.date_range()`.

This lesson walks through `pd.date_range()` end to end: how to tell it where to start and stop how to control the spacing between the dates it generates and the one use case that comes up again and again in real data work using a complete date range to catch a time series that is quietly missing rows without you ever noticing.

![Date Range](../images/date-range/1785442561292-782949867.png)

*The whole function in one picture: two boundaries in a complete sequence out.*

---

## 1. Introduction

`pd.date_range()` is pandas' tool for generating a complete evenly spaced sequence of dates or times. You give it a bit of information about where the sequence should start and stop and how far apart each date should be and it hands back a **DatetimeIndex** full of **Timestamp** objects the exact same building blocks covered in the Timestamp lesson earlier in this module. If that lesson is fresh in your mind this will feel familiar immediately: every date that comes out of `date_range` is a real Timestamp not a plain string so the whole pandas datetime toolkit weekday names month arithmetic timezone handling works on each one automatically.

This one function ends up doing three different jobs depending on what you need at the moment.

- Generating a synthetic time series from scratch useful for testing prototyping or building demo data before real data exists.
- Building a complete date index that you can attach to a dataset or hand to a chart as its x axis.
- Reindexing an existing dataset onto that complete index that is the single most practical use case in this entire lesson covered in depth later on.

```python
import pandas as pd

pd.date_range(start='2024-01-01', end='2024-01-05')
```

Run that and pandas gives you back a DatetimeIndex holding five dates January 1st through January 5th one for every day in between. No loops no manual date math no off by one errors to worry about.

---

## 2. The Core Parameters: Start End and Periods

`date_range` is built around three ideas: `start` `end` and `periods`. `start` and `end` are the two boundary dates you want the sequence to span. `periods` is a specific count of dates you want counted forward from a starting point used instead of a fixed end date. The genuinely useful thing to understand up front is that you almost never need to specify all three at once.

---

### 2.1 Start and End

The most natural way to think about `date_range` is a window with two edges. You tell pandas where the window opens and where it closes and it fills in everything in between at whatever spacing you ask for.

```python
import pandas as pd

dates = pd.date_range(start='2024-01-01', end='2024-01-05')
print(dates)

# DatetimeIndex(['2024-01-01', '2024-01-02', '2024-01-03', '2024-01-04',
#                '2024-01-05'],
#               dtype='datetime64[us]', freq='D')
```

![Start and End](../images/date-range/1785442561666-524357075.png)

*start equals Jan 1 end equals Jan 5 default daily spacing produces exactly these five dates.*

---

### 2.2 Start and Periods

Sometimes you do not have a natural end date in mind you just know how many dates you want. That is exactly what `periods` is for. Give `date_range` a `start` and a count and it walks forward that many steps and stops no `end` required at all.

```python
import pandas as pd

dates = pd.date_range(start='2024-01-01', periods=5)
print(dates)

# DatetimeIndex(['2024-01-01', '2024-01-02', '2024-01-03', '2024-01-04',
#                '2024-01-05'],
#               dtype='datetime64[us]', freq='D')
```

Notice this produces the exact same five dates as the start and end example above. `start='2024-01-01' end='2024-01-05'` and `start='2024-01-01' periods=5` describe the same sequence in two different vocabularies one anchored on a boundary date the other anchored on a count.

![Start and Periods](../images/date-range/1785442561668-127119354.png)

*start equals Jan 1 periods equals 3 walks forward exactly three steps no end date needed.*

---

### 2.3 Why You Only Need Two of Three

`start` `end` and `periods` are three ways of describing the same shape a beginning an ending and a length. If you know any two of those basic arithmetic gives you the third and pandas does exactly that arithmetic for you once it knows the `freq` you want. That is why the normal habit is to supply exactly two of the three and let pandas figure out the rest.

| You provide | Pandas figures out | A good time to use it |
|---|---|---|
| start and end | How many dates fit at the given frequency | You already know the exact window you care about |
| start and periods | The end date | You know how many points you need but do not have a natural end date in mind |
| end and periods | The start date | You are counting backward from a known end date |

> **Just pick any two**
> 
> You will almost never hand pandas start end and periods all at once. If you do and you also pass freq pandas raises a ValueError saying exactly three of start end periods and freq must be specified. If you pass all three without freq pandas does not use daily steps at all. It spaces the dates evenly between start and end so pd.date_range('2024-01-01', '2024-01-05', periods=3) gives January 1st 3rd and 5th. That is occasionally handy but usually surprising so stick to two of the three.

---

## 3. The freq Parameter

`freq` is the single most important parameter on `date_range`. It controls the spacing between every generated date and changing it changes the entire character of the sequence you get back even if `start` and `end` stay exactly the same. Left unset `freq` defaults to `D` one date per calendar day.

---

### 3.1 Daily Frequency

`freq='D'` is the default and it is the one you will reach for most often. Every single calendar day between `start` and `end` gets its own entry in the resulting DatetimeIndex with nothing skipped.

```python
import pandas as pd

pd.date_range(start='2024-01-01', end='2024-01-05', freq='D')
# DatetimeIndex(['2024-01-01', '2024-01-02', '2024-01-03', '2024-01-04',
#                '2024-01-05'],
#               dtype='datetime64[us]', freq='D')
```

![Daily Frequency](../images/date-range/1785442561668-960742632.png)

*freq equals D ticks off every single calendar day in a row nothing skipped.*

---

### 3.2 Weekly Frequency

`freq='W'` keeps only one date per week instead of one per day. By default it anchors on Sundays so a full month gives you one date for every Sunday that falls inside the range. That is four or five dates instead of thirty one. Use `W-MON` or another weekday suffix when your weeks should end on a different day.

```python
import pandas as pd

pd.date_range(start='2024-01-01', end='2024-01-31', freq='W')

# DatetimeIndex(['2024-01-07', '2024-01-14', '2024-01-21', '2024-01-28'],
#               dtype='datetime64[us]', freq='W-SUN')
```

![Weekly Frequency](../images/date-range/1785442561669-671234428.png)

*freq equals W keeps only one date per week across the same span four points instead of thirty one.*

---

### 3.3 Month End Versus Month Start

`freq='ME'` and `freq='MS'` look almost identical at a glance and generate completely different dates. `ME` means month end. It anchors on the last calendar day of each month so it can land on the 28th 29th 30th or 31st depending on the month. `MS` means month start and always lands on the 1st. Older tutorials write month end as plain `M`. pandas 2.2 deprecated that alias and pandas 3 removed it so `freq='M'` now raises a ValueError telling you to use `ME`.

```python
import pandas as pd

pd.date_range(start='2024-01-01', end='2024-04-01', freq='ME')
# DatetimeIndex(['2024-01-31', '2024-02-29', '2024-03-31'], dtype='datetime64[us]', freq='ME')

pd.date_range(start='2024-01-01', end='2024-04-01', freq='MS')
# DatetimeIndex(['2024-01-01', '2024-02-01', '2024-03-01', '2024-04-01'], dtype='datetime64[us]', freq='MS')
```

![Month End Versus Month Start](../images/date-range/1785442561670-692363254.png)

*Month end and month start anchor on opposite edges of the same months a genuinely easy pair to mix up.*

> **ME and MS are not the same thing**
> 
> This is one of the most commonly confused pairs of frequency codes in pandas. Mixing ME and MS up quietly shifts every date in your range to the opposite edge of the month and the bug is easy to miss because both produce a perfectly reasonable looking monthly series.

---

### 3.4 Hourly Frequency

`freq='h'` steps forward one hour at a time instead of one day at a time. It is what you reach for once your data gets more granular than a single day such as sensor readings server logs or anything else logged many times per day. Note the lowercase. The uppercase `H` from older code was deprecated in pandas 2.2 and raises an error in pandas 3. The same happened to `T` for minutes (now `min`) and `S` for seconds (now `s`).

```python
import pandas as pd

pd.date_range(start='2024-01-01 09:00', periods=6, freq='h')

# DatetimeIndex(['2024-01-01 09:00:00', '2024-01-01 10:00:00',
#                '2024-01-01 11:00:00', '2024-01-01 12:00:00',
#                '2024-01-01 13:00:00', '2024-01-01 14:00:00'],
#               dtype='datetime64[us]', freq='h')
```

---

### 3.5 A Quick Reference Table

Remembering every frequency code by heart is not realistic and nobody actually does it. Looking one up when you need it is the normal workflow so keep a table like this one within reach. The codes below are the pandas 3 spellings. If you copy older code that uses M Q Y A H or T you will get an Invalid frequency error and the fix is to swap in ME QE YE h or min.

| Code | Meaning | Typical use |
|---|---|---|
| D | Every calendar day | Daily logs daily sales the general purpose default |
| B | Every business day weekends skipped | Trading data business reporting |
| W | Once a week Sunday anchored by default | Weekly summaries weekly reports |
| ME | Last calendar day of each month | Month end financial close month end snapshots |
| MS | First calendar day of each month | Billing cycles subscription periods that start on the first |
| QE | Last calendar day of each quarter | Quarterly financials |
| h | Every hour | Hourly sensor readings hourly traffic |
| min | Every minute | High frequency application or server logs |
| YE | Last calendar day of each year | Annual summaries |

![A Quick Reference Table](../images/date-range/1785442561670-408441597.png)

*The handful of frequency codes you will reach for constantly worth keeping visible until they stick.*

---

## 4. Worked Example: Daily Weekly and Monthly Side by Side

To make the spacing difference completely concrete generate the exact same calendar month July 2024 at three different frequencies and compare what comes back.

```python
import pandas as pd

daily = pd.date_range(start='2024-07-01', end='2024-07-31', freq='D')
print(len(daily))
# 31
```

```python
weekly = pd.date_range(start='2024-07-01', end='2024-07-31', freq='W')
print(len(weekly))
print(weekly)

# 4
# DatetimeIndex(['2024-07-07', '2024-07-14', '2024-07-21', '2024-07-28'],
#               dtype='datetime64[us]', freq='W-SUN')
```

```python
monthly = pd.date_range(start='2024-07-01', end='2024-07-31', freq='ME')
print(monthly)

# DatetimeIndex(['2024-07-31'], dtype='datetime64[us]', freq='ME')
```

| Frequency | Code | Dates generated across July 2024 |
|---|---|---|
| Daily | D | 31 dates one for every single day in the month |
| Weekly | W | 4 dates one per week landing on the Sundays inside the month |
| Month end | ME | 1 date just July 31st the last day of the month |

Same `start` same `end` three completely different results. That is the entire point of `freq` it decides how densely pandas fills in the space you gave it.

---

## 5. Business Day Frequency

Financial and business data usually does not care about Saturday and Sunday the market is closed the office is empty and those two calendar dates are not real trading or business days at all. Rather than generating them and filtering them out yourself `freq='B'` skips weekends automatically while it builds the sequence.

```python
import pandas as pd

business_days = pd.date_range(start='2024-07-01', end='2024-07-10', freq='B')
print(business_days)

# DatetimeIndex(['2024-07-01', '2024-07-02', '2024-07-03', '2024-07-04',
#                '2024-07-05', '2024-07-08', '2024-07-09', '2024-07-10'],
#               dtype='datetime64[us]', freq='B')
```

Notice July 6th and July 7th a Saturday and Sunday never show up at all. The sequence jumps straight from Friday the 5th to Monday the 8th exactly how a trading calendar behaves.

![Business Day Frequency](../images/date-range/1785442561670-211769692.png)

*freq equals B walks Thu Fri then jumps straight to Mon Sat and Sun never appear in the sequence.*

> **Business days are not the same as holidays**
> 
> freq='B' only knows about Saturday and Sunday. It has no idea that a given weekday might be a public holiday so if the NSE or your office is closed on 15 August that date still shows up in a freq='B' range. For that level of accuracy use pd.offsets.CustomBusinessDay and pass it the list of holidays as shown below.

```python
import pandas as pd

holidays = ['2024-08-15']
trading_days = pd.offsets.CustomBusinessDay(holidays=holidays)

print(pd.date_range(start='2024-08-12', end='2024-08-19', freq=trading_days))
# DatetimeIndex(['2024-08-12', '2024-08-13', '2024-08-14', '2024-08-16',
#                '2024-08-19'],
#               dtype='datetime64[us]', freq='C')
```

---

## 6. Revealing Gaps by Reindexing

Here is the single most practical real world use case for `date_range`: reindexing an incomplete time series onto a complete one to reveal gaps. A time series that is missing dates entirely not NaN values actually missing rows looks deceptively complete right up until you reindex it onto a proper complete `date_range`. Then suddenly NaN rows appear exactly where dates were missing and you can finally see what was hiding.

---

### 6.1 Why an Incomplete Time Series Looks Deceptively Complete

Imagine a small set of logged readings. Nothing about it looks broken the dates are sorted there is no NaN anywhere and if you were skimming it quickly you would probably assume every day got logged.

```python
import pandas as pd

logged_dates = pd.to_datetime(['2024-01-01', '2024-01-02', '2024-01-04', '2024-01-05'])
print(logged_dates)

# DatetimeIndex(['2024-01-01', '2024-01-02', '2024-01-04', '2024-01-05'], dtype='datetime64[us]', freq=None)
```

Look closely and January 3rd is nowhere in that list. It was simply never recorded there is no placeholder for it no NaN no empty string just a quiet absence that a quick glance will not catch.

![Why an Incomplete Time Series Looks Deceptively Complete](../images/date-range/1785442561671-951791844.png)

*Four rows sorted no NaN in sight but Jan 3 quietly never made it into this list at all.*

---

### 6.2 Reindexing onto a Complete Date Range

Build a complete `date_range` covering the same span and reindex the series onto it. Every date that used to be silently absent now becomes an explicit row holding a NaN because there is no value to fill it with.

```python
import pandas as pd

series = pd.Series([10, 12, 9, 14], index=logged_dates)
full_range = pd.date_range(start='2024-01-01', end='2024-01-05', freq='D')
print(series.reindex(full_range))

# 2024-01-01    10.0
# 2024-01-02    12.0
# 2024-01-03     NaN
# 2024-01-04     9.0
# 2024-01-05    14.0
# Freq: D, dtype: float64
```

![Reindexing onto a Complete Date Range](../images/date-range/1785442561671-738171992.png)

*Reindexing onto a complete date_range slots Jan 3 back in as an explicit NaN row you can finally see.*

> **Missing rows are not the same as NaN values**
> 
> Before you reindex a missing date does not exist anywhere in your data there is no row for it nothing to inspect nothing that visibly looks wrong. After you reindex onto a complete date_range that same missing date becomes an explicit row holding a NaN. Nothing about the underlying data changed only your ability to see the gap changed that is exactly why this is worth doing as a habit not just when you already suspect something is missing.

---

### 6.3 Handling the Gaps You Just Revealed

Once a gap is visible as a NaN row you get to make a deliberate decision about it instead of never knowing it existed in the first place. The right choice depends entirely on what the missing date actually means for your data.

```python
reindexed = series.reindex(full_range)

# option 1: treat the gap as genuinely zero
filled_zero = reindexed.fillna(0)

# option 2: carry the last known value forward
filled_forward = reindexed.ffill()

# option 3: estimate a smooth value between neighbors
filled_interp = reindexed.interpolate()
```

| Approach | What it does | When it fits |
|---|---|---|
| fillna with a fixed value | Replaces every NaN with the same value often 0 | The gap genuinely means zero activity like a store that was closed |
| ffill | Carries the last known value forward into the gap | The value probably did not change much like a slowly moving sensor reading |
| interpolate | Estimates a smooth value between the point before and after the gap | The underlying quantity trends smoothly like temperature or price |
| dropna | Removes the gap rows entirely | You just wanted to detect and discard incomplete rows not fill them |

![Handling the Gaps You Just Revealed](../images/date-range/1785442561671-73905631.png)

*Once a gap is visible as NaN you get to decide how to handle it instead of never knowing it was there.*

---

## 7. Worked Example: A Sales Dataset With Missing Days

Put the whole technique together on something closer to a real dataset. Say you are tracking daily units sold for the first ten days of July 2024 but the logging pipeline dropped a couple of days along the way.

```python
import pandas as pd

sales = pd.DataFrame({
    'date': ['2024-07-01', '2024-07-02', '2024-07-03', '2024-07-05',
             '2024-07-06', '2024-07-07', '2024-07-09', '2024-07-10'],
    'units_sold': [120, 98, 143, 110, 132, 145, 99, 151]
})
sales['date'] = pd.to_datetime(sales['date'])
sales = sales.set_index('date')
print(sales)
```

Eight rows sorted by date every value present nothing about this table waves any kind of red flag. July 4th and July 8th are simply not there and unless you already knew to expect ten days of data there is nothing here that tells you two of them went missing.

![Worked Example: A Sales Dataset With Missing Days](../images/date-range/1785442562155-187636568.png)

*Eight rows of daily sales that look like a complete window at a glance no NaN nothing obviously broken.*

```python
complete_range = pd.date_range(start='2024-07-01', end='2024-07-10', freq='D')
sales_complete = sales.reindex(complete_range)
print(sales_complete)

#             units_sold
# 2024-07-01       120.0
# 2024-07-02        98.0
# 2024-07-03       143.0
# 2024-07-04         NaN
# 2024-07-05       110.0
# 2024-07-06       132.0
# 2024-07-07       145.0
# 2024-07-08         NaN
# 2024-07-09        99.0
# 2024-07-10       151.0
```

Reindexed onto a full ten day `date_range` July 4th and July 8th snap into view as explicit NaN rows. That is the gap made visible exactly where the original table hid it.

![Worked Example: A Sales Dataset With Missing Days](../images/date-range/1785442562156-295003582.png)

*The same window reindexed onto a full date_range one of the missing days shows up as an explicit NaN you can now act on.*

```python
# a missing sales record is not automatically the same as zero sales,
# it might just mean the pipeline failed to log that day
sales_complete['units_sold'] = sales_complete['units_sold'].interpolate()
print(sales_complete.loc['2024-07-03':'2024-07-05'])

#             units_sold
# 2024-07-03       143.0
# 2024-07-04       126.5
# 2024-07-05       110.0
```

Here `interpolate()` makes more sense than filling with zero a sales number of zero would claim the store sold nothing at all on those days when the far more likely explanation is a gap in the logging pipeline not a gap in actual sales. Reindexing did the hard part surfacing the gap in the first place. Choosing how to fill it is a judgment call you can now make on purpose.

---

## 8. Summary

- pd.date_range() generates a complete evenly spaced DatetimeIndex full of Timestamp objects.
- You only ever need to supply two of start end and periods pandas works out the third.
- freq controls the spacing: D for daily W for weekly ME for month end MS for month start h for hourly B for business days and plenty more worth looking up when you need them.
- ME anchors on the last day of the month and MS on the first. Mixing them up is a classic mistake and the old M alias no longer works in pandas 3.
- Reindexing an incomplete time series onto a complete date_range is the fastest way to catch dates that are silently missing rather than just holding a NaN.

| Parameter | What it controls |
|---|---|
| start | The first date in the sequence |
| end | The last date in the sequence |
| periods | A fixed count of dates instead of a fixed end |
| freq | The spacing between each generated date |

> **Keep the frequency table bookmarked**
> 
> Nobody keeps every frequency code memorized and you should not try to either. Looking up whether you need ME or MS or whether W anchors on Sunday is completely normal even for people who use pandas every day. What matters is knowing date_range exists and reaching for it the moment you suspect a time series might have silent gaps in it.

