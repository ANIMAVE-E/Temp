# Rolling Statistics

*AI Engineer › Data Cleaning & Data Visualization › Time Series Visualization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/rolling-statistics

The previous lesson covered line charts that connect time ordered values into one continuous line. Daily data is often too jagged to read on such a chart. Rolling statistics fix that by summarizing a moving window of recent values into one smoother value at every point in time.

![A sliding window of recent values with an average or standard deviation computed over it](../images/rolling-statistics/1785842479941-789094364.png)

*This is exactly what rolling statistics are: a summary computed over a moving window of recent values.*

---

## 1. Introduction

### 1.1 What is it?

A rolling statistic is a summary such as a mean median or standard deviation computed over a fixed window of recent values. The window slides forward one step at a time and the statistic is recomputed at every step. Plotted on top of the raw line a rolling mean shows the underlying level and a band built from the rolling standard deviation shows how much the values usually swing around it.

### 1.2 Why does it exist?

Daily values bounce around because of random noise weekday effects and one off events. A line chart of the raw values makes it hard to tell whether the metric is really moving. Rolling statistics exist to average out that noise so the real direction shows while still following changes over time.

### 1.3 Why should you learn it?

Almost every metric dashboard you will see shows a smoothed line somewhere. The 7 day average of cases on COVID-19 dashboards and the 50 day moving average on stock charts are both rolling means. Rolling statistics are also used as model features. When you use them that way you must shift them so they only use past values. This lesson focuses on reading and drawing them on charts and covers that feature rule in section 13.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A single unusually busy day at a restaurant does not tell the owner much about demand. The average of the last 7 days gives a much steadier sense of how busy the place usually is. A rolling average line on a chart gives every noisy metric that same steady read.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An operations team's chart of daily orders zigzagged so much that a review meeting could not agree whether demand had grown over the month. Adding a 7 day rolling average on top of the raw line showed a steady climb from about 130 to about 160 orders a day. The raw values were kept faint in the background so nobody had to trust the smoothing blindly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without smoothing a viewer reacts to every bump in a noisy line. With too much smoothing a real change gets hidden. Rolling statistics give you a window size that you can tune between these two extremes.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Rolling window | A fixed size sliding span of recent time steps used for each calculation |
| Rolling mean | The average value over the window also called a moving average |
| Rolling standard deviation | A measure of how much values swing within the window |
| Trailing window | A window that ends at the current point and uses only past values. This is the pandas default |
| Centered window | A window with the current point in the middle that uses values on both sides |
| min_periods | The smallest number of values a window needs before pandas returns a result instead of NaN |

### 3.2 Fundamental principles

A rolling statistic recalculates its summary over a sliding window as that window moves forward through time. The window size controls the trade off. A 3 day window follows the data closely but stays bumpy. A 30 day window is very smooth but reacts to a real change several weeks late. A trailing window always lags behind the data by about half its length. A centered window lines up with the data but needs future values so it only works for looking back at history.

![A window covering days 1 through 7 calculating an average for that window and the window sliding forward one day at a time](../images/rolling-statistics/1785753442530-905456872.png)

*This sliding recalculation is the whole mechanism behind every rolling statistic.*

### 3.3 Important components

- The window size which sets how many recent time steps go into each calculation.
- The statistic such as mean median standard deviation minimum or maximum.
- The window alignment which is trailing by default or centered with center=True.
- The way the result is drawn which is usually a bold smoothed line over a faint raw line with an optional shaded band.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Plot the raw time series as a faint line.
> - Choose a window size such as 7 days for daily data with a weekly rhythm.
> - Compute the rolling mean and optionally the rolling standard deviation over that window.
> - Draw the rolling mean as a bold line on top of the raw values.
> - Optionally shade a band of the mean plus or minus 2 standard deviations to show normal variation.
> - Remember that the first window minus one points have no value yet.

### 4.2 Internal processing

Internally pandas does not add up the whole window again at every step. For a rolling sum or mean it adds the value entering the window and subtracts the one leaving it. That is why rolling statistics are fast even on long series. Until a window has min_periods values the result is NaN. For a fixed count window min_periods defaults to the window size. For a time based window such as "7D" it defaults to 1.

### 4.3 Data flow

Data flows from a sorted time series to a rolling window object to one new series per statistic. Each new series has the same index as the original so it can be drawn on the same axes.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A rolling average smooths out single point noise. One bad day can no longer drag the line far on its own. So a viewer sees a steadier and more reliable picture of the level.

![A single noisy point compared with a rolling average that smooths out single point noise and gives a more stable signal](../images/rolling-statistics/1785753445476-511002791.png)

*This noise smoothing property is exactly why a rolling average line is easier to read than the raw values.*

### 5.2 Component interaction

- This builds directly on the line charts covered in the previous lesson.
- The next lesson covers trend analysis which fits one line through the whole series instead of smoothing it locally.
- Rolling means also appear in seasonality visualization later in this module where a 7 day or 12 month window removes a repeating cycle to expose the trend.

### 5.3 Scalability considerations

Rolling statistics are cheap to compute even for millions of points and several window sizes. Drawing them is the slow part. Resample very long series before plotting.

### 5.4 Where it fits in production

Monitoring dashboards and business reports commonly draw a 7 day or 28 day rolling average next to the daily value so readers can separate noise from a real shift.

---

## 6. Examples

### 6.1 Beginner example

A trailing window only uses the past so it reacts late to a real change. Here signups jump from 100 to 200 on 7 January. The trailing 5 day average only reaches 200 on 11 January. The centered average climbs earlier because it can see values on both sides. It also has NaN at the end since it needs future values.

```python
import pandas as pd

signups = pd.Series([100] * 6 + [200] * 6, index=pd.date_range("2024-01-01", periods=12, freq="D"))

view = pd.DataFrame({
    "signups": signups,
    "trailing_5": signups.rolling(5).mean(),
    "centered_5": signups.rolling(5, center=True).mean(),
})
print(view.iloc[4:11])

```

Output:

```text
            signups  trailing_5  centered_5
2024-01-05      100       100.0       120.0
2024-01-06      100       100.0       140.0
2024-01-07      200       120.0       160.0
2024-01-08      200       140.0       180.0
2024-01-09      200       160.0       200.0
2024-01-10      200       180.0       200.0
2024-01-11      200       200.0         NaN

```

Use a centered window to describe history in a report. Use a trailing window on a live dashboard because tomorrow's values do not exist yet.

### 6.2 Intermediate example

Real data has gaps. A window of 3 rows and a window of 3 days are different things when dates are missing. Here there is a five day gap after 3 January. The row based window mixes values from different weeks while the "3D" window only uses values that are really within 3 days. Time based windows need a sorted DatetimeIndex.

```python
import pandas as pd

dates = pd.to_datetime(["2024-01-01", "2024-01-02", "2024-01-03", "2024-01-08", "2024-01-09", "2024-01-10"])
sales = pd.Series([10, 12, 11, 30, 32, 31], index=dates)

view = pd.DataFrame({
    "sales": sales,
    "last_3_rows": sales.rolling(3).mean().round(1),
    "last_3_days": sales.rolling("3D").mean().round(1),
})
print(view)

```

Output:

```text
            sales  last_3_rows  last_3_days
2024-01-01     10          NaN         10.0
2024-01-02     12          NaN         11.0
2024-01-03     11         11.0         11.0
2024-01-08     30         17.7         30.0
2024-01-09     32         24.3         31.0
2024-01-10     31         31.0         31.0

```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Public COVID-19 dashboards such as Our World in Data showed new cases as a 7 day rolling average. Daily counts dipped every weekend because fewer tests were reported. A 7 day window covers every weekday exactly once so that weekly reporting pattern cancels out and the real trend shows.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that draws daily orders with a 7 day rolling average and a band of 2 rolling standard deviations and prints the values around a one day spike.

```python
import matplotlib.pyplot as plt
import pandas as pd


def plot_rolling(series, window=7):
    rolling_mean = series.rolling(window=window, min_periods=window).mean()
    rolling_std = series.rolling(window=window, min_periods=window).std()

    fig, ax = plt.subplots()
    ax.plot(series.index, series, color="#9CA3AF", linewidth=1, label="Daily orders")
    ax.plot(rolling_mean.index, rolling_mean, color="#2563EB", linewidth=2, label=f"{window} day average")
    ax.fill_between(
        rolling_mean.index,
        rolling_mean - 2 * rolling_std,
        rolling_mean + 2 * rolling_std,
        color="#BFDBFE",
        label="Average plus or minus 2 std",
    )
    ax.legend()
    ax.set_title("Daily orders with a rolling average")
    return fig, pd.DataFrame({"orders": series, "mean_7": rolling_mean.round(1), "std_7": rolling_std.round(1)})


if __name__ == "__main__":
    dates = pd.date_range("2024-06-01", periods=21, freq="D")
    orders = pd.Series(
        [120, 135, 118, 160, 125, 140, 130, 128, 150, 122, 138, 260, 133, 145,
         150, 162, 148, 170, 155, 165, 172],
        index=dates,
    )

    fig, table = plot_rolling(orders)
    fig.savefig("rolling_statistics.png")
    print(table.iloc[5:14])

```

Output:

```text
            orders  mean_7  std_7
2024-06-06     140     NaN    NaN
2024-06-07     130   132.6   14.4
2024-06-08     128   133.7   13.5
2024-06-09     150   135.9   14.9
2024-06-10     122   136.4   14.2
2024-06-11     138   133.3    9.8
2024-06-12     260   152.6   48.2
2024-06-13     133   151.6   48.6
2024-06-14     145   153.7   47.8

```

### 7.2 Code explanation

- rolling(window=7, min_periods=7) gives NaN for the first 6 days because a full week is not yet available. That is why 6 June has no average.
- fill_between shades the area between the mean minus and plus 2 rolling standard deviations so normal daily variation is visible.
- The 260 order spike on 12 June pulls the 7 day average up by about 19 orders. The rolling standard deviation jumps from about 10 to about 48 and stays high for 7 days. A rolling median with rolling(7).median() only moves from 130 to 138 on that day.
- The raw line is drawn thin and grey so the smoothed line stands out without hiding the real data.

### 7.3 Best coding practices

- Choose the window to match the data's rhythm. Use 7 for daily data with a weekly pattern and 12 for monthly data with a yearly pattern.
- Always keep the raw values visible behind the smoothed line.
- Use a rolling median when the series has occasional spikes that should not drag the line.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas providing rolling for count and time based windows ewm for exponentially weighted averages and resample for changing frequency.
- Matplotlib providing plot and fill_between to draw the smoothed line and its band.

### 8.2 Frameworks

Plotly Express px.line can draw the raw and smoothed series together with hover values. Its scatter trendline option also offers a rolling average through trendline="rolling" with a window setting.

### 8.3 Tools

Spreadsheet tools such as Excel and Google Sheets offer a moving average trendline option on line charts. Stock charting platforms show 50 day and 200 day moving averages as standard overlays.

### 8.4 When to use each

Use a rolling mean for a simple smooth line. Use a rolling median when spikes should be ignored. Use ewm when recent days should count more than older ones so the line reacts faster without a tiny window.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Smooths out single point noise so the real level of the series is easy to read.
- A rolling standard deviation band shows how much variation is normal so unusual points stand out.

### 9.2 Drawbacks

- The first window minus one points have no value with a fixed count window.
- A trailing window lags behind real changes by about half its length.
- A large window can smooth away a genuinely important sudden change along with the noise.

### 9.3 Trade-offs

A small window keeps changes visible but stays noisy. A large window is smooth but slow to react. There is no perfect size so match it to the decision the chart supports.

### 9.4 Common mistakes

- Using a row based window on data with missing dates so the window silently spans more days than intended.
- Showing only the smoothed line and hiding the raw values that viewers need for context.
- Using a centered window on a live dashboard where it needs values from the future.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to match the window to the cycle in the data. A 7 day window removes a weekly pattern and a 12 month window removes a yearly one. Always state the window in the legend such as 7 day average.

### 10.2 Optimization techniques

Use time based windows such as "7D" when dates can be missing. Use a rolling median or ewm when spikes or slow reactions are a problem.

### 10.3 Performance recommendations

Rolling sums and means run in a single pass over the data so even millions of rows are fast. Avoid rolling apply with a Python function on large data since it calls Python once per window. Use the built in methods instead.

---

## 11. Real Company Usage

### 11.1 COVID-19 dashboards

Our World in Data and many government dashboards showed new cases and deaths as 7 day rolling averages during the pandemic to remove the weekend reporting dip.

### 11.2 Stock moving averages

Stock charts commonly overlay 50 day and 200 day moving averages on the price line. Traders call it a golden cross when the 50 day line crosses above the 200 day line.

### 11.3 Bollinger Bands

John Bollinger introduced Bollinger Bands in the 1980s. They are a 20 period moving average with bands 2 standard deviations above and below it. That is the same idea as the band in this lesson's code.

### 11.4 pandas

pandas has supported rolling windows for many years. Its documentation on windowing operations covers fixed and time based windows centered windows and exponentially weighted windows.

### 11.5 Plotly

Plotly Express documents a rolling trendline option for scatter charts. It draws a moving average over the points without any extra pandas code.

### 11.6 Weather and climate data

Climate charts often smooth yearly temperature records with multi year running averages so the long term warming trend is visible through year to year variation.

### 11.7 Production architecture

Production forecasting pipelines commonly generate multiple rolling statistic features automatically as part of their standard feature engineering stage.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that charts a noisy daily metric with rolling averages at two window sizes and a volatility band.

### 12.2 Step-by-step implementation

1. Create or load 60 days of daily data with a weekly pattern and one or two spikes.
2. Plot the raw values as a faint line.
3. Add 7 day and 28 day rolling means and compare how quickly each reacts to a change.
4. Add a band of the 7 day mean plus or minus 2 rolling standard deviations and mark points outside it.
5. Swap the 7 day mean for a 7 day median and note how the spikes affect each.

### 12.3 Production-ready approach

A production ready chart states the window in the legend keeps the raw line visible uses time based windows when dates can be missing and uses trailing windows for live data.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a row based window on a series with missing dates. A 7 row window can then span ten or more days without anyone noticing. Another is forgetting that the first values are NaN. A chart then starts the smoothed line late and some people read that as missing data.

### 13.2 Debugging techniques

If the smoothed line looks shifted against the raw data check whether the window is trailing or centered. If it jumps check for unsorted dates and duplicate timestamps with index.is_monotonic_increasing and index.duplicated.

### 13.3 Monitoring

Monitoring dashboards often alert when a value leaves the rolling mean plus or minus 3 standard deviation band. Check that the window still matches the data after big changes such as a new product launch.

### 13.4 Logging and use as features

When rolling values are also used as model features shift them first with series.shift(1).rolling(7).mean(). Without the shift the window includes the value the model is trying to predict and that leaks the answer into the feature. Log the window sizes used so training and live pipelines stay consistent.

### 13.5 Security

Rolling statistics add no special security risk. Smoothed charts of one person's activity can still reveal their routine. So the usual rules about sharing personal data apply.

### 13.6 Cost optimization

Rolling calculations are cheap. The real cost is a wrong decision made from an over smoothed or badly aligned chart. So spend time on choosing the window rather than on compute.

---

## 14. Summary

### 14.1 Key takeaways

- Rolling statistics summarize a sliding window of recent values so a noisy line chart becomes readable.
- Trailing windows lag behind real changes and centered windows need future values.
- A rolling standard deviation band shows normal variation around the smoothed line.

### 14.2 Important points to remember

- Match the window size to the data's cycle and state it in the legend.
- Use time based windows such as "7D" when dates can be missing.
- Shift before rolling only when the values will be used as model features.

### 14.3 Quick revision

Rolling statistics smooth a noisy time series by summarizing a moving window so its real level and variation are easy to see. The next lesson covers trend analysis which fits one line through the whole series to state its overall direction.

