# Expanding Window

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Time Series with Pandas* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/expanding-window

You already know the mechanics of `.expanding()` from the Window Functions lesson back in Data Manipulation. It starts at the very first row grows by one row every step and never drops anything once that row has entered the window. That part will not get re explained here.

What this lesson does instead is go deep on why an ever growing window actually matters in a real time series not as a six row toy example but as a genuine decision you make when a metric has to hold up over the entire lifetime of a dataset not just a recent slice of it.

![Expanding Window](../images/expanding-window/1785442562459-69449892.png)

*Expanding never drops a row once it has entered the window. Rolling always keeps the same width.*

---

## 1. Introduction

Quick refresher on the one distinction that everything below builds on. A **rolling window** is a fixed size box that slides forward forgetting its oldest row every time it picks up a new one. An **expanding window** never forgets a single row. It starts at row one and keeps stacking every new row on top of everything that came before it never shrinking and never resetting.

- Why lifetime metrics like a customer's total spend or a company's cumulative revenue only make sense as an expanding calculation never a rolling one.
- The actual decision point for choosing expanding over rolling in a real project lifetime versus recent.
- Why min_periods still matters for an expanding window even though the window is technically full from row one.
- Using an expanding statistic's stabilization over time as a diagnostic for whether you actually have enough data.
- Writing a custom aggregation function for a growing window and a full worked example comparing lifetime spend against rolling recent spend on the same data.

---

## 2. Lifetime Metrics: The Real Reason Expanding Windows Exist

Every real use of `.expanding()` in a production time series traces back to the same underlying idea: some metrics are only meaningful when they are measured from the true beginning of the data not from any recent window no matter how generous that window is.

---

### 2.1 Metrics That Only Make Sense From the Beginning

Think about the metrics that businesses actually report on. Plenty of them are explicitly lifetime numbers and computing them any other way would just be wrong. A rolling version of these metrics would not be an approximation of the real thing it would be answering a completely different question.

- A customer's lifetime total spend counted from their very first purchase not their most recent thirty days.
- A company's cumulative revenue since the day it was founded.
- The total distance a vehicle has driven since it left the factory.
- The total number of commits a repository has received since its very first commit.

```python
import pandas as pd

yearly_revenue = pd.Series([180000, 240000, 310000, 275000, 390000], name="revenue")
cumulative_since_founding = yearly_revenue.expanding().sum()
print(cumulative_since_founding)
# 0     180000.0
# 1     420000.0
# 2     730000.0
# 3    1005000.0
# 4    1395000.0
# Name: revenue, dtype: float64
```

> **expanding().sum() and cumsum() give the same answer**
> 
> For a plain running total pandas also has `cumsum()` and it returns the same numbers as `expanding().sum()` here. The same is true for `cummax()` and `cummin()`. The cum methods are a little faster. The expanding version earns its place when you need min_periods or a statistic with no cum shortcut such as mean std or a custom function.

![Metrics That Only Make Sense From the Beginning](../images/expanding-window/1785442562459-861229929.png)

*Cumulative revenue since founding only makes sense as a running total never a recent slice.*

---

### 2.2 Lifetime Versus Recent: The Actual Decision Point

This is the one question that actually decides whether you reach for expanding or rolling in a real project. Are you trying to describe everything that has ever happened or are you trying to describe what has been happening lately? Those are two genuinely different questions and no window size tweak turns one into the other.

| Question you are asking | Window type | Real example |
|---|---|---|
| How much in total ever | Expanding | A customer's lifetime total spend since their first purchase |
| How much just lately | Rolling | A customer's rolling 30 day spend |
| How has this grown since day one | Expanding | A company's cumulative revenue since founding |
| Is this still trending the same way right now | Rolling | A 7 day trailing average of daily active users |

![Lifetime Versus Recent: The Actual Decision Point](../images/expanding-window/1785442562460-613547482.png)

*Lifetime total answers since the beginning. Rolling recent spend answers lately.*

> **Recent is a deliberate choice not a limitation**
> 
> A rolling 30 day average is not missing data by accident. It is designed to forget anything older than 30 days on purpose because the whole point is answering how is this customer behaving lately not how much have they ever spent in total.

---

## 3. min_periods in an Expanding Context

In a rolling window `min_periods` decides whether the very start of the series can produce a result before the window is technically full. An expanding window does not have that problem in the same way since it is always technically full from row one onward there is always at least one value sitting in it. That does not mean min_periods stops mattering it just means it matters for a different reason.

---

### 3.1 Full From Row One But Not Necessarily Meaningful

Take a server's response time readings and watch an expanding standard deviation the moment an unusually slow request shows up early in the series.

```python
response_times = pd.Series([72, 68, 95, 70, 71, 69, 73, 70], name="response_time_ms")
response_times.expanding().std()
# 0          NaN
# 1     2.828427
# 2    14.571662
# 3    12.606215
# 4    11.166915
# 5    10.303721
# 6     9.416298
# 7     8.831761
# Name: response_time_ms, dtype: float64
```

| Row | Response time ms | Expanding std |
|---|---|---|
| Row 1 | 72 | NaN only one value so far |
| Row 2 | 68 | 2.83 |
| Row 3 | 95 | 14.57 |
| Row 4 | 70 | 12.61 |
| Row 5 | 71 | 11.17 |
| Row 6 | 69 | 10.30 |
| Row 7 | 73 | 9.42 |
| Row 8 | 70 | 8.83 |

Row 2 hands back a std of 2.83 from just two points that looks perfectly reasonable sitting in a table. It is not a meaningful measure of anything yet it is just the distance between two arbitrary numbers. Row 3 jumps to 14.57 the instant the one slow 95ms request enters the window and from there the std steadily settles back down as more ordinary readings dilute that single outlier's influence.

![Full From Row One But Not Necessarily Meaningful](../images/expanding-window/1785442562460-758231820.png)

*Pandas will compute a number from two points without complaint. That does not make the number trustworthy.*

> **Pandas will not stop you**
> 
> Nothing about expanding forces you to think about whether two or three points are enough to trust a standard deviation. It will compute the number and hand it back looking exactly as valid as the one computed from two hundred points. That judgment call is entirely on you.

---

### 3.2 Setting a Sensible min_periods

Setting min_periods on an expanding window does not change when the window starts it still starts at row one. What it changes is when the window is allowed to start reporting results at all suppressing the earliest handful of statistically shaky values.

```python
response_times.expanding(min_periods=4).std()
# 0          NaN
# 1          NaN
# 2          NaN
# 3    12.606215
# 4    11.166915
# 5    10.303721
# 6     9.416298
# 7     8.831761
# Name: response_time_ms, dtype: float64
```

With min_periods=4 rows one through three all come back as NaN instead of the misleading 2.83 and 14.57 you saw above. The first real number you get is the row 4 value 12.61 that is already a meaningfully better estimate than anything computed from fewer points.

---

## 4. Watching a Metric Stabilize

There is a genuinely useful diagnostic technique hiding inside the response time table above and it is worth calling out on its own. Watch how the expanding std moves as more rows accumulate and you get a live read on whether you have collected enough data to actually trust the number.

---

### 4.1 A Running Average Settling Down as Data Accumulates

Look at that std sequence again: 2.83 then a spike to 14.57 then 12.61 11.17 10.30 9.42 8.83. Early on a single unusual reading can swing the statistic wildly because it is a huge fraction of everything the window has seen so far. As the row count grows that same one outlier becomes a smaller and smaller fraction of the total and the statistic calms down. Extend this same series out to five hundred readings and by the time you are a hundred rows in one more ordinary reading barely moves the needle at all.

![A Running Average Settling Down as Data Accumulates](../images/expanding-window/1785442562460-942768536.png)

*The same statistic gets calmer as more data piles into the window.*

---

### 4.2 Using Stabilization as a Diagnostic for Enough Data

This turns into a practical technique any time you are unsure whether you have enough data to trust a computed statistic whether that is a conversion rate an average session length or a model evaluation metric. Plot the expanding value over time. If it is still jumping around noticeably with each new row you do not have enough data yet. Once the line goes flat and a new row barely nudges it you have crossed into territory where the number actually means something stable.

![Using Stabilization as a Diagnostic for Enough Data](../images/expanding-window/1785442562461-245291001.png)

*Still jumping around means keep collecting data. Flat means you likely have enough.*

> **Use min_periods and the stabilization curve together**
> 
> min_periods only hides the earliest handful of rows from showing up at all. Watching where the curve actually flattens out tells you when the rest of the values became trustworthy too that is usually well after min_periods stops returning NaN.

---

## 5. Custom Aggregation Functions on a Growing Window

Back in the Aggregation lesson you wrote a plain Python function handed it a Series and got exactly one value back. That same idea works identically here the only thing that changes is what the function receives on each call: instead of one fixed group it gets whatever rows the expanding window has accumulated so far.

---

### 5.1 Writing a Function for a Growing Window

Call `.apply()` on the result of `.expanding()` and hand it your own function. Pandas runs that function once per row each time passing in every row from the start of the series up through the current one. Passing `raw=True` hands your function a plain NumPy array instead of a Series which is noticeably faster on long series. Use it whenever your function only needs the values and not the index.

```python
def expanding_range(window):
    return window.max() - window.min()

response_times.expanding().apply(expanding_range, raw=True)
# 0     0.0
# 1     4.0
# 2    27.0
# 3    27.0
# 4    27.0
# 5    27.0
# 6    27.0
# 7    27.0
# Name: response_time_ms, dtype: float64
```

The range jumps to 27 on row 3 because 95 minus 68 is 27 and it never comes back down. An expanding max and min can only widen. That is the same never forget behaviour as the running total just applied to a spread.

![Writing a Function for a Growing Window](../images/expanding-window/1785442562690-638247064.png)

*Custom aggregation logic works on expanding windows exactly like it works on groups.*

---

### 5.2 A Practical Custom Expanding Metric

A genuinely useful one to know is the coefficient of variation the standard deviation divided by the mean. It tells you how noisy a series is relative to its own scale that is a more honest read on volatility than the raw standard deviation alone especially when you are watching that volatility shrink as more data comes in.

```python
def expanding_cv(window):
    return window.std(ddof=1) / window.mean()

response_times.expanding(min_periods=4).apply(expanding_cv)
# 0         NaN
# 1         NaN
# 2         NaN
# 3    0.165327
# 4    0.148496
# 5    0.138927
# 6    0.127247
# 7    0.120160
# Name: response_time_ms, dtype: float64
```

> **The same validity gotcha applies to custom functions**
> 
> A custom expanding function will happily return a ratio built from just two or three rows and it will look exactly as trustworthy as one built from two hundred. If the mean is close to zero that ratio can explode. Set min_periods deliberately whenever your custom function involves a ratio or a spread calculation. In the block above min_periods=4 is what keeps rows one to three as NaN.

---

## 6. Worked Example: Lifetime Spend Versus Rolling Recent Spend

Time to put the lifetime versus recent decision from section 2 side by side on one actual dataset so the contrast stops being theoretical.

---

### 6.1 The Dataset

Ten purchases from a single customer across about six months with one noticeably large purchase in the middle of May.

```python
purchases = pd.DataFrame({
    "date": pd.to_datetime([
        "2024-01-03", "2024-01-20", "2024-02-15", "2024-03-01", "2024-03-25",
        "2024-04-10", "2024-04-28", "2024-05-15", "2024-06-02", "2024-06-20",
    ]),
    "amount": [220, 60, 45, 300, 25, 40, 15, 500, 30, 20],
})
```

| Date | Amount |
|---|---|
| Jan 3 2024 | 220 |
| Jan 20 2024 | 60 |
| Feb 15 2024 | 45 |
| Mar 1 2024 | 300 |
| Mar 25 2024 | 25 |
| Apr 10 2024 | 40 |
| Apr 28 2024 | 15 |
| May 15 2024 | 500 |
| Jun 2 2024 | 30 |
| Jun 20 2024 | 20 |

---

### 6.2 Computing Both Side by Side

The rolling side of this uses the same time based window syntax from the Rolling Window lesson right before this one in the module a real 30D window anchored to the date column instead of a plain row count. Right next to it the expanding side just accumulates everything from the start.

```python
purchases["lifetime_total"] = purchases["amount"].expanding().sum()
purchases["rolling_30day_total"] = purchases.rolling("30D", on="date")["amount"].sum()
print(purchases)

#         date  amount  lifetime_total  rolling_30day_total
# 0 2024-01-03     220           220.0                220.0
# 1 2024-01-20      60           280.0                280.0
# 2 2024-02-15      45           325.0                105.0
# 3 2024-03-01     300           625.0                345.0
# 4 2024-03-25      25           650.0                325.0
# 5 2024-04-10      40           690.0                 65.0
# 6 2024-04-28      15           705.0                 55.0
# 7 2024-05-15     500          1205.0                515.0
# 8 2024-06-02      30          1235.0                530.0
# 9 2024-06-20      20          1255.0                 50.0
```

| Date | Amount | Lifetime total | Rolling 30 day total |
|---|---|---|---|
| Jan 3 2024 | 220 | 220 | 220 |
| Jan 20 2024 | 60 | 280 | 280 |
| Feb 15 2024 | 45 | 325 | 105 |
| Mar 1 2024 | 300 | 625 | 345 |
| Mar 25 2024 | 25 | 650 | 325 |
| Apr 10 2024 | 40 | 690 | 65 |
| Apr 28 2024 | 15 | 705 | 55 |
| May 15 2024 | 500 | 1205 | 515 |
| Jun 2 2024 | 30 | 1235 | 530 |
| Jun 20 2024 | 20 | 1255 | 50 |

![Computing Both Side by Side](../images/expanding-window/1785442562690-469801295.png)

*Every new purchase lands on top of the running total nothing ever falls off.*

![Computing Both Side by Side](../images/expanding-window/1785442562691-569092785.png)

*One dataset two completely different questions answered at once.*

---

### 6.3 Reading the Result

The lifetime total column only ever climbs from 220 all the way up to 1255 and it climbs by exactly the same amount no matter when a purchase happened. The rolling 30 day column tells a much choppier story. It spikes to 515 and 530 right after the big 500 purchase on May 15 then collapses back down to 50 once that purchase ages out past the 30 day mark even though the lifetime total never lets go of that same 500.

> **A high lifetime total with a near zero recent total is itself a signal**
> 
> A customer who spent a lot early and nothing since will show a large lifetime total next to a rolling recent total that has dropped to almost nothing. That combination alone tells you this used to be a great customer who has since gone quiet that is exactly the kind of thing a single metric could never tell you on its own.

---

## 7. Choosing Between Expanding and Rolling in Practice

Boiled down to one table here is the same decision from section 2.2 applied to the kinds of questions you will actually run into.

| Question you are answering | Reach for | Why |
|---|---|---|
| How much has this customer ever spent | expanding().sum() | Lifetime value only makes sense counted from the first purchase |
| How is this customer behaving lately | rolling("30D").sum() | Recent behavior should forget anything old on purpose |
| Has my running average stopped swinging | expanding().mean() plotted over time | Watching it flatten tells you when you have enough data |
| I need logic pandas does not ship built in | expanding().apply(custom_func) | Same idea as a custom aggregation just on a growing window |

![Choosing Between Expanding and Rolling in Practice](../images/expanding-window/1785442562691-765925667.png)

*The whole decision usually comes down to this one question.*

---

## 8. Wrapping Up

An expanding window is the right tool the moment your question is about everything that has ever happened rather than what has been happening lately. That single distinction lifetime versus recent is really the whole lesson.

- An expanding window grows from the first row and never drops a row while a rolling window stays a fixed size and slides.
- Lifetime metrics like total spend since the first purchase or cumulative revenue since founding only make sense as an expanding calculation.
- min_periods still matters for expanding not because the window is not full but because a statistic computed on one or two points is not statistically meaningful yet.
- Watching an expanding statistic flatten out over time is a genuine diagnostic for whether you have collected enough data to trust it.
- expanding().apply() takes a custom function exactly like a plain aggregation does just applied to a growing window instead of a group.

| Task | Code |
|---|---|
| Lifetime running total | df["col"].expanding().sum() |
| Expanding standard deviation with a validity floor | df["col"].expanding(min_periods=5).std() |
| Custom function on a growing window | df["col"].expanding().apply(custom_func) |
| Time based rolling total for comparison | df.rolling("30D", on="date")["col"].sum() |

> **Where this goes next**
> 
> The next two lessons in this module Shifting and Lag Features build directly on the idea of a value's history comparing a row against an earlier point in the same series instead of accumulating everything that came before it.

