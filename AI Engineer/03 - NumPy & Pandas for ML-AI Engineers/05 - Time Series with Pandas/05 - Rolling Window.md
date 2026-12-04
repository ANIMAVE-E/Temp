# Rolling Window

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Time Series with Pandas* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/rolling-window

You already know how `rolling(window=3)` works from the Window Functions lesson. Pandas builds a fixed size window covering exactly 3 rows slides it forward one row at a time and `min_periods` decides how strict it is about a window being completely full before it produces a result. None of that mechanic changes here. What changes is the question you are actually asking pandas to answer.

So far window equal to 3 has meant exactly 3 rows full stop regardless of what dates those 3 rows actually landed on. But a huge amount of real world time series data does not arrive as one clean row per day. Sensors go offline for a while. Markets close on weekends and holidays. Logs get dropped. The moment your data has gaps or uneven spacing counting rows and counting real calendar time stop meaning the same thing. That gap between the two is exactly what this lesson is about.

![Rolling Window](../images/rolling-window/1785442562157-724948616.png)

*A time based window is anchored to real calendar time not to a fixed count of rows.*

---

## 1. Introduction

This lesson assumes you already have the rolling window mental model down: what a window is how it slides and what `min_periods` does. None of that gets repeated here. Instead this lesson jumps straight into the one thing that changes once your index is made of real timestamps instead of plain row numbers and it turns out to be a genuinely important change once your data has any gaps in it at all.

- A temperature sensor that occasionally loses power for a few days and reports nothing during that stretch.
- Stock prices that only exist on trading days so weekends and holidays simply are not there.
- Server logs where an outage means an entire block of expected entries never got written.
- An app usage log where a user might open the app daily for a week then not touch it again for ten days.

> **What this lesson is not re-covering**
> 
> The sliding window idea min_periods and chaining aggregations like mean sum and std onto rolling are all covered in the Window Functions lesson earlier in this course. If any of that feels shaky that is the lesson to revisit first. This one builds directly on top of it.

---

### 1.1 Why Row Count and Calendar Time Are Not the Same Thing

Picture a rolling window of 3 rows sitting on data that is not evenly spaced. If your readings happen to land on three consecutive days a 3 row window and a 3 day window describe the exact same thing. But that is a coincidence of your data being dense right there not a guarantee `window=3` gives you.

![Why Row Count and Calendar Time Are Not the Same Thing](../images/rolling-window/1785442562157-720688544.png)

*Three rows is always three rows but the real time those three rows span depends entirely on what happened to be recorded.*

If your third row happens to be recorded 19 days after the first one because nothing got logged in between your window of 3 rows for statistical purposes is now averaging together values that are 19 real days apart. Pandas has no idea that happened. It just sees 3 rows and does exactly what you told it to do: average the 3 rows. Whether those 3 rows represent 3 days or 3 weeks of real time is entirely invisible to a row based window.

---

### 1.2 The Fix: Pass a Time String Instead of an Integer

The fix is smaller than it sounds. Instead of passing an integer to `window` you pass a time string called an offset alias in pandas. Everything else about calling `.rolling()` stays exactly the same you still chain an aggregation like `.mean()` or `.std()` onto it afterward.

```python
import pandas as pd

sensor = pd.Series(
    [21.2, 21.5, 22.4],
    index=pd.to_datetime(["2024-01-01", "2024-01-02", "2024-01-20"]),
)

print(sensor.rolling(window=2).mean())
# 2024-01-01      NaN
# 2024-01-02    21.35
# 2024-01-20    21.95
# dtype: float64

print(sensor.rolling("7D").mean())
# 2024-01-01    21.20
# 2024-01-02    21.35
# 2024-01-20    22.40
# dtype: float64
```

![The Fix: Pass a Time String Instead of an Integer](../images/rolling-window/1785442562157-177218363.png)

*A time based window is defined by a real span of calendar time first. How many rows fall inside it is whatever your data happens to provide.*

That single change a string like `'7D'` instead of an integer like `3` tells pandas to stop counting rows entirely and instead build a window that always spans exactly 7 real calendar days ending at the current row's timestamp. However many rows happen to fall inside that 7 day span whether that is 1 row or 20 all of them get included. That is the entire idea this lesson is built around. You can see it in the tiny example above. The row based window happily averages January 2nd with January 20th into 21.95. The 7D window on January 20th finds nothing else in the previous 7 days so it reports 22.40 on its own.

---

## 2. Time Based Windows Require a Real DatetimeIndex

A time based window only means something if pandas knows what time each row actually happened at. That is not optional here. Having a date column sitting in your DataFrame is not enough the dates need to actually be the index and that index needs to genuinely be a datetime type not text that merely looks like a date.

```python
import pandas as pd

df = pd.DataFrame({
    "date": ["2024-01-01", "2024-01-02", "2024-01-03"],
    "reading": [21.2, 21.5, 20.9],
})

df["date"] = pd.to_datetime(df["date"])
df = df.set_index("date").sort_index()

df["reading"].rolling("7D").mean()

# date
# 2024-01-01    21.20
# 2024-01-02    21.35
# 2024-01-03    21.20
# Name: reading, dtype: float64
```

![Time Based Windows Require a Real DatetimeIndex](../images/rolling-window/1785442562157-128476228.png)

*Time based windows need a genuine DatetimeIndex. A date shaped column is not the same thing as a datetime shaped index.*

> **Two gotchas pandas will actually tell you about**
> 
> Try `rolling('7D')` on a plain integer index and pandas raises ValueError: window must be an integer 0 or greater because it has no notion of time to anchor a 7 day span to. Try it on a DatetimeIndex that is not sorted oldest to newest and pandas raises ValueError: index values must be monotonic. Both fail loudly rather than silently giving you a wrong answer and that is exactly what you want.

---

### 2.1 Setting It Up in Practice

```python
import io

csv_text = """date,reading
2024-01-03,20.9
2024-01-01,21.2
2024-01-02,21.5
"""

df = pd.read_csv(io.StringIO(csv_text), parse_dates=["date"])
df = df.set_index("date").sort_index()

print(df["reading"].rolling("7D").mean())
# date
# 2024-01-01    21.20
# 2024-01-02    21.35
# 2024-01-03    21.20
# Name: reading, dtype: float64

print(df["reading"].rolling("7D").std().round(2))
# date
# 2024-01-01     NaN
# 2024-01-02    0.21
# 2024-01-03    0.30
# Name: reading, dtype: float64
```

`parse_dates` handles the conversion to a real datetime type at load time and `sort_index()` right after `set_index()` is worth making a habit of. The rows in this small CSV arrive out of order on purpose. Without sort_index the rolling call would raise the monotonic error above. In a real project you would pass a file path such as "sensor_log.csv" instead of io.StringIO. Out of order timestamps are an easy mistake to make especially after a merge or a concat from multiple sources.

---

### 2.2 Row Based Versus Time Based At a Glance

Put side by side the two flavors of `.rolling()` answer genuinely different questions even though the code looks almost identical.

| Aspect | rolling(window=3) | rolling('7D') |
|---|---|---|
| What it counts | Exactly 3 rows every single time | Every row whose timestamp falls within the trailing 7 calendar days |
| Span on evenly spaced daily data | Always exactly 3 days | Always exactly 7 days |
| Span on irregular data with gaps | Can stretch across anywhere from a couple of days to several weeks purely by accident of where the gaps land | Always exactly 7 calendar days no matter how many rows land inside it |
| Number of rows inside the window | Always exactly 3 | Varies. Could be 1 row could be 20 depending on how densely packed your data is |
| What you pass to window | An integer | A time string like 7D 30D or 24h |

> **The default min_periods quietly changes too**
> 
> Row based rolling defaults to requiring a completely full window before producing a result that is why the first couple of rows come back as NaN. Time based rolling defaults to min_periods=1 instead so it will happily give you an answer from just one row if that is all that has happened in the last 7 days so far. That is convenient but it also means an early or sparse rolling value might be based on far less data than the window size suggests so do not assume every value in a time based rolling column carries equal statistical weight.

---

## 3. Common Time Window Strings

The strings you pass to a time based window are called offset aliases and in practice you will reach for a small handful of them over and over. Hours are written with a lowercase h in pandas 3. The old uppercase 24H now fails with ValueError: passed window 24H is not compatible with a datetimelike index.

| Window string | Meaning | Typical use |
|---|---|---|
| 7D | A trailing 7 calendar day window | A weekly rolling average or weekly rolling volatility |
| 30D | A trailing 30 day window roughly a month | A rough monthly trend line |
| 24h | A trailing 24 hour window | A daily rolling average computed on hourly or sub daily sensor data |
| 1h | A trailing 1 hour window | Smoothing very high frequency sensor or tick data |
| 90D | A trailing 90 day window roughly a quarter | A quarterly rolling trend for slower moving metrics |

![Common Time Window Strings](../images/rolling-window/1785442562158-493444497.png)

*The handful of time window strings you will actually reach for most often in practice.*

> **30D is not quite a calendar month**
> 
> 30D always means exactly 30 days. It is not the actual calendar month that might be 28 29 30 or 31 days long. Calendar based codes like ME are not allowed as rolling windows at all because their length is not fixed. For most rolling average purposes that difference does not matter much but it is worth knowing 30D is an approximation of a month.

---

### 3.1 Sub Daily Windows With Hours

When your data is more frequent than one row per day like a sensor reporting every few hours the same idea works with hours instead of days. `24h` gives you a genuine trailing 24 hour window computed on whatever timestamps you actually have even if readings arrive at irregular times through the day.

```python
log = pd.DataFrame({
    "timestamp": pd.to_datetime([
        "2024-03-01 00:10", "2024-03-01 07:45", "2024-03-01 18:20",
        "2024-03-02 06:05", "2024-03-02 09:30",
    ]),
    "temperature": [18.2, 21.4, 24.9, 17.6, 20.3],
})

hourly_readings = log.set_index("timestamp").sort_index()
print(hourly_readings["temperature"].rolling("24h").mean().round(2))
# timestamp
# 2024-03-01 00:10:00    18.20
# 2024-03-01 07:45:00    19.80
# 2024-03-01 18:20:00    21.50
# 2024-03-02 06:05:00    21.30
# 2024-03-02 09:30:00    20.93
# Name: temperature, dtype: float64
```

Follow the last two rows. At 06:05 on March 2nd the window reaches back to 06:05 on March 1st so it holds 21.4 24.9 and 17.6. The 00:10 reading is now more than 24 hours old and has dropped out. At 09:30 the 07:45 reading falls out too which leaves 24.9 17.6 and 20.3 with an average of 20.93.

---

## 4. Worked Example: Rolling Average and Rolling Standard Deviation on Irregular Sensor Data

Let's make all of this concrete with a real genuinely irregular dataset: a temperature sensor that goes offline for about a week comes back online and then reports one clearly anomalous reading a few days later.

---

### 4.1 Building the Irregular Dataset

```python
import pandas as pd

dates = pd.to_datetime([
    "2024-01-01", "2024-01-02", "2024-01-03",
    # sensor offline from Jan 4 through Jan 10, nothing recorded
    "2024-01-11", "2024-01-12", "2024-01-13", "2024-01-14",
    "2024-01-15", "2024-01-16", "2024-01-17", "2024-01-18",
    "2024-01-19", "2024-01-20", "2024-01-21",
])
readings = [21.2, 21.5, 20.9,
            22.1, 21.8, 22.4, 21.9, 22.0, 21.7, 22.3,
            21.6, 38.6, 22.4, 21.9]

sensor = pd.Series(readings, index=dates, name="temperature")
```

![Building the Irregular Dataset](../images/rolling-window/1785442562158-687305920.png)

*A one week outage sits right in the middle of this sensor log that is exactly the kind of irregularity a time based window needs to handle correctly.*

Three readings then a week long outage then readings resume and run daily for a while with one obviously odd value showing up on Jan 19. This is a small dataset on purpose small enough that you can trace every single window by eye.

---

### 4.2 The 7 Day Rolling Average

```python
sensor.rolling("7D").mean()

# 2024-01-15    22.040000
# 2024-01-16    21.983333
# 2024-01-17    22.028571
# 2024-01-18    21.957143
# 2024-01-19    24.357143
# 2024-01-20    24.357143
# 2024-01-21    24.357143
# Name: temperature, dtype: float64
```

Here is every row alongside how many actual readings fell inside that row's trailing 7 day window and what the resulting average was.

| Date | Reading | Readings in the 7D window | 7D rolling average |
|---|---|---|---|
| Jan 1 | 21.2 | 1 | 21.20 |
| Jan 2 | 21.5 | 2 | 21.35 |
| Jan 3 | 20.9 | 3 | 21.20 |
| Jan 11 | 22.1 | 1 | 22.10 |
| Jan 12 | 21.8 | 2 | 21.95 |
| Jan 13 | 22.4 | 3 | 22.10 |
| Jan 14 | 21.9 | 4 | 22.05 |
| Jan 15 | 22.0 | 5 | 22.04 |
| Jan 16 | 21.7 | 6 | 21.98 |
| Jan 17 | 22.3 | 7 | 22.03 |
| Jan 18 | 21.6 | 7 | 21.96 |
| Jan 19 | 38.6 | 7 | 24.36 |
| Jan 20 | 22.4 | 7 | 24.36 |
| Jan 21 | 21.9 | 7 | 24.36 |

![The 7 Day Rolling Average](../images/rolling-window/1785442562158-783216011.png)

*The 7D window always covers a real 7 day span but it correctly adapts to however many readings actually exist inside each span.*

Look at Jan 11 right after the outage ends. The window is still a genuine trailing 7 days but only 1 reading actually exists inside that span so the average is just that 1 reading. By Jan 17 a full week of dense daily data has accumulated inside the window so the count climbs back up to 7. The window size in real time never changed. What changed is how much actual data pandas found inside it and it handled that completely correctly without you doing anything special.

> **Confirmed here: min_periods defaults to 1 on time based windows**
> 
> Jan 1 returns 21.20 immediately using just that single reading not NaN. That is the min_periods=1 default for time based rolling in action and this dataset is a good concrete example of exactly when it matters: right after the outage the rolling average is quietly based on very little data even though it looks like a normal number in the table.

---

### 4.3 Row Based Versus Time Based Side by Side on the Same Gap

To see the actual practical damage a row based window can do here compare how many real days a plain `rolling(window=3)` spans right around that same outage.

| Date | Real days spanned by a row based window of 3 | Real days spanned by a time based window of 7D |
|---|---|---|
| Jan 3 | 2 days Jan 1 through Jan 3 | Always 7 days |
| Jan 11 | 9 days jumping straight across the outage from Jan 3 | Always 7 days |
| Jan 12 | 9 days still straddling the outage | Always 7 days |
| Jan 13 | Back down to 2 days once the gap has scrolled out | Always 7 days |

Right at the boundary of the outage the row based window of 3 silently stretches to cover 9 real days quietly averaging together values from before and after a week long gap as if nothing happened. A moment later once the gap has scrolled past the same window drops right back down to spanning just 2 days. Nothing about your window size changed only the accident of where the gap happened to fall. The time based window never has this problem. It stays anchored to a real 7 day span the entire time whether the outage happens to land inside it or not.

---

### 4.4 The 7 Day Rolling Standard Deviation

```python
sensor.rolling("7D").std()

# 2024-01-17    0.256348
# 2024-01-18    0.299205
# 2024-01-19    6.287251
# 2024-01-20    6.287251
# 2024-01-21    6.287251
# Name: temperature, dtype: float64
```

| Date | Reading | 7D rolling std |
|---|---|---|
| Jan 2 | 21.5 | 0.21 |
| Jan 3 | 20.9 | 0.30 |
| Jan 17 | 22.3 | 0.26 |
| Jan 18 | 21.6 | 0.30 |
| Jan 19 | 38.6 | 6.29 |
| Jan 20 | 22.4 | 6.29 |
| Jan 21 | 21.9 | 6.29 |

![The 7 Day Rolling Standard Deviation](../images/rolling-window/1785442562158-864203421.png)

*The same rolling mechanic just a different aggregation: standard deviation instead of average measuring how spread out the last 7 days actually were.*

Through most of this dataset the rolling standard deviation sits quietly around 0.2 to 0.3 that makes sense the sensor is reporting steady values in the low 20s day after day. Then Jan 19 comes in at 38.6 wildly out of line with everything around it and the rolling standard deviation jumps to 6.29 and stays there for the next two rows because that one anomalous reading is still sitting inside the trailing 7 day window each time.

![The 7 Day Rolling Standard Deviation](../images/rolling-window/1785442562457-739403684.png)

*A spike in rolling standard deviation is exactly the kind of signal worth watching for and worth investigating further.*

> **This connects directly to outlier detection**
> 
> A rolling standard deviation that suddenly spikes is a genuinely useful volatility or anomaly signal not just a statistics exercise. It tells you the last 7 real days looked far less steady than usual and that is often the first hint something unusual happened. This ties back to the Outlier Detection lesson in the previous module. There you scored values against the whole column. Here you can score each reading against only its own recent past as the block below shows.

```python
past = sensor.rolling("7D", closed="left")
z = (sensor - past.mean()) / past.std()
print(z.round(1).loc["2024-01-17":"2024-01-20"])
# 2024-01-17     1.3
# 2024-01-18    -1.7
# 2024-01-19    55.6
# 2024-01-20    -0.3
# Name: temperature, dtype: float64
```

closed="left" keeps the current reading out of its own window so the spike cannot hide itself by inflating the standard deviation it is measured against. Measured against the previous 7 days the 38.6 reading on January 19th sits more than 55 standard deviations above normal while every other day stays within about 2.

---

## 5. Rolling Correlation and Rolling Covariance Between Two Columns

Everything so far has been one column at a time. Rolling windows work just as well between two columns and this is where they become genuinely powerful for tracking a relationship not just a single trend. A single correlation number computed across an entire dataset tells you how two things related on average over the whole period and that single number can quietly hide a relationship that was strong for a while and then fell apart.

---

### 5.1 Rolling Correlation With rolling corr

Call `.rolling()` on one column as usual then chain `.corr()` onto it and pass in the other column. Pandas recomputes the correlation fresh inside every window as it slides forward instead of collapsing the whole dataset into one number.

The block below builds 80 days of prices for two made up stocks. Until 15 February both follow the same market move. After that stock B starts following its own path. The seed makes the numbers repeatable so you will get exactly the output shown.

```python
import numpy as np
import pandas as pd

rng = np.random.default_rng(7)
dates = pd.date_range("2024-01-01", "2024-03-20", freq="D")
n = len(dates)

market = rng.normal(0, 1, n).cumsum()
own_b = rng.normal(0, 1, n).cumsum()
split = 45

stock_a = 100 + market + rng.normal(0, 0.3, n)
linked = 0.5 * market
drifting = 0.5 * market[split] + own_b - own_b[split]
stock_b = 50 + np.where(np.arange(n) < split, linked, drifting) + rng.normal(0, 0.3, n)

df = pd.DataFrame({"stock_a": stock_a.round(2), "stock_b": stock_b.round(2)}, index=dates)
df["corr_30d"] = df["stock_a"].rolling("30D").corr(df["stock_b"])

print(df.loc[["2024-01-30", "2024-02-10", "2024-02-25", "2024-03-10", "2024-03-20"]].round(2))
#             stock_a  stock_b  corr_30d
# 2024-01-30    87.41    43.75      0.99
# 2024-02-10    83.93    42.18      0.99
# 2024-02-25    86.09    40.49      0.37
# 2024-03-10    85.00    38.54     -0.35
# 2024-03-20    85.45    35.69      0.53

print(round(df["stock_a"].corr(df["stock_b"]), 2))
# 0.89
```

![Rolling Correlation With rolling corr](../images/rolling-window/1785442562458-485284580.png)

*A single static correlation number averages away exactly the kind of shift a rolling correlation catches as it happens.*

| Date | Stock A | Stock B | 30D rolling correlation |
|---|---|---|---|
| Jan 30 | 87.41 | 43.75 | 0.99 |
| Feb 10 | 83.93 | 42.18 | 0.99 |
| Feb 25 | 86.09 | 40.49 | 0.37 |
| Mar 10 | 85.00 | 38.54 | -0.35 |
| Mar 20 | 85.45 | 35.69 | 0.53 |

Across this whole period the static whole dataset correlation between these two stocks comes out to 0.89. That single number makes it sound like a strong steady relationship the entire time. The rolling view tells a very different story. Correlation was almost perfect at 0.99 for the first stretch then fell to 0.37 and even turned negative at -0.35 once stock B started drifting on its own. Two stocks that used to move nearly in lockstep decoupled and the static number completely buries that. Tracking rolling correlation like this is how you would actually notice two assets decoupling in practice.

---

### 5.2 Rolling Covariance With rolling cov

Covariance measures the same kind of relationship as correlation whether two columns tend to move together or move apart but without normalizing it onto a fixed scale. Where correlation is always bounded between negative 1 and positive 1 covariance carries the actual units and scale of your data so its raw magnitude is harder to compare across different pairs of columns.

```python
cov_30d = df["stock_a"].rolling("30D").cov(df["stock_b"])
print(cov_30d.loc[["2024-01-30", "2024-03-20"]].round(2))
# 2024-01-30    9.32
# 2024-03-20    0.99
# dtype: float64
```

![Rolling Covariance With rolling cov](../images/rolling-window/1785442562459-462384071.png)

*Rolling covariance answers the same directional question as rolling correlation just without the fixed scale.*

> **When to reach for corr instead of cov**
> 
> In practice correlation is usually the one you reach for first precisely because its bounded scale makes it easy to interpret and to compare across completely different pairs of columns. Covariance mainly earns its keep when you specifically need the unnormalized version for instance as a direct input into a downstream calculation like a covariance matrix in portfolio risk analysis.

---

## 6. Wrapping Up

Everything in this lesson comes down to one shift: letting a real span of calendar time define your window instead of a fixed count of rows. On clean evenly spaced daily data the two approaches barely differ. The moment your data has gaps that real world data almost always does eventually a row based window quietly stretches and shrinks in real time span by accident while a time based window stays anchored to exactly the span you asked for no matter how sparse or dense the data inside it turns out to be.

- Passing a time string like '7D' to rolling instead of an integer builds a window defined by real calendar time not by row count.
- Time based windows require a genuine DatetimeIndex sorted oldest to newest not just a date shaped column sitting somewhere in the DataFrame.
- On irregular data a row based window can silently stretch across far more real time than intended whenever it straddles a gap.
- 7D 30D and 24h cover a week roughly a month and a day of sub daily data and are the offset aliases you will reach for most often. Hours use a lowercase h in pandas 3.
- Time based rolling defaults to min_periods=1 so an early or sparse window can produce a real looking number from very little actual data.
- rolling().corr() and rolling().cov() track how a relationship between two columns changes over time instead of collapsing it into one static number for the whole dataset.
- A spike in rolling standard deviation is a practical volatility or anomaly signal. Scoring each value against only its own past window with closed="left" turns the Outlier Detection idea from the previous module into a time aware check.

![Wrapping Up](../images/rolling-window/1785442562459-546209396.png)

*The whole lesson compressed into one contrast: a fixed row count that drifts in real time span versus a fixed real time span that always stays exactly 7 days.*

| Task | Code |
|---|---|
| 7 day rolling average anchored to real calendar time | df["col"].rolling("7D").mean() |
| 7 day rolling standard deviation a volatility signal | df["col"].rolling("7D").std() |
| Rolling correlation between two columns over a 30 day window | df["a"].rolling("30D").corr(df["b"]) |
| Rolling covariance between two columns over a 30 day window | df["a"].rolling("30D").cov(df["b"]) |

> **Where this connects next**
> 
> The next lesson Expanding Window keeps the same .mean() and .std() calls but changes the window shape again. Instead of a fixed trailing span it grows from the first row to the current one so every value summarises everything seen so far. That is the tool for running totals all time highs and cumulative averages.

