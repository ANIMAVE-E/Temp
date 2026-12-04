# Seasonality Visualization

*AI Engineer › Data Cleaning & Data Visualization › Time Series Visualization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/seasonality-visualization

The previous lesson covered trend analysis fitting a line through noise. This lesson covers seasonality visualization that overlays repeating cycles like each week or month on one view showing a recurring pattern separately from the overall trend.

![Time series with a repeating weekly or monthly pattern seasonality visualization overlaying each cycle on one view resulting in recurring pattern visible separately from the overall trend](../images/seasonality-visualization/1785930450531-51345936.png)

*This is exactly what seasonality visualization does: pulling out a repeating cycle so it can be seen clearly on its own.*

---

## 1. Introduction

### 1.1 What is it?

Seasonality visualization shows a pattern that repeats on a fixed calendar cycle such as every week month or year. The simplest form splits a time series into equal cycles and overlays them on one chart. Other forms are a profile of the average for each weekday or month and a decomposition that splits the series into trend seasonal and leftover parts.

### 1.2 Why does it exist?

Seasonality visualization exists because many real metrics follow a predictable repeating rhythm like higher sales on weekends. Overlaying cycles reveals that rhythm clearly instead of leaving it mixed into the raw time series.

### 1.3 Why should you learn it?

This builds directly on trend analysis covered in the previous lesson. A trend line fitted to data with a strong weekly cycle can look badly wrong at the edges and its residuals keep the cycle. Knowing the seasonal shape lets you plan staffing and stock around predictable peaks such as Fridays or the Diwali season. It also lets you judge a week fairly against the same days in earlier weeks. The forecast visualization lesson that ends this module projects both the trend and the seasonal pattern forward.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A store owner knows weekends are always busier than weekdays a predictable weekly rhythm they plan staffing around. Seasonality visualization gives that same predictable rhythm a clear visual form for any repeating dataset.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An operations team's daily order volume looked erratic on a plain line chart making staffing hard to plan. Overlaying each week on top of the others revealed a clear consistent weekly pattern with orders always peaking on Fridays making staffing decisions far easier.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Trend analysis covered in the previous lesson shows the long-term overall direction. Seasonality visualization instead shows the short-term pattern that repeats regularly useful whenever a metric has a predictable rhythm worth planning around.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Seasonality | A pattern in data that repeats on a regular predictable schedule |
| Cycle | One full repeat of the pattern like one week or one month |
| Seasonal decomposition | Splitting a time series into trend seasonal and remaining noise components |

### 3.2 Fundamental principles

Trend analysis covered earlier shows the long term direction. Seasonality visualization instead shows the short term pattern that repeats regularly. In an additive model the series is trend plus seasonal plus remainder. A Friday effect of plus 50 orders means Fridays sit about 50 above the trend whatever the trend level is. In a multiplicative model the effect is a percentage. Use it when the swings grow as the series grows as retail sales often do around festivals.

![Trend analysis covered earlier showing the long-term overall direction compared with seasonality visualization showing the short-term pattern that repeats regularly](../images/seasonality-visualization/1785930452403-316402375.png)

*This comparison shows exactly what seasonality visualization focuses on: the repeating rhythm not the overall long-term direction.*

### 3.3 Important components

- The cycle length like one week or one month defining how the series gets split.
- Overlaid cycles plotted on top of each other to reveal a consistent shape.
- Deviation from the pattern showing when a specific cycle breaks from the usual seasonal shape.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take a time series suspected to repeat on a fixed schedule.
> - Split the series into equal-length cycles like each week.
> - Overlay every cycle on the same chart or axis.
> - The recurring shape becomes visible separately from overall trend.

### 4.2 Internal processing

You take a suspected seasonal series split it into equal cycles overlay every cycle on one chart and the recurring shape then becomes visible separately from the overall trend.

![Taking a time series suspected to repeat on a fixed schedule splitting the series into equal-length cycles like each week overlaying every cycle on the same chart or axis recurring shape visible separately from overall trend](../images/seasonality-visualization/1785930454061-163718278.png)

*This flow is exactly the practical process behind visualizing seasonality in a time series.*

### 4.3 Data flow

Reasons to visualize seasonality instead of reading the raw time series alone include separating predictable recurring pattern from genuine trend supporting planning around a known repeating cycle and helping spot a break from the usual seasonal pattern.

![Why visualize seasonality instead of reading the raw time series alone including separating predictable recurring pattern from genuine trend supporting planning around a known repeating cycle and helping spot a break from the usual seasonal pattern](../images/seasonality-visualization/1785930455630-518419741.png)

*Recognizing these benefits together is exactly what a developer needs to see why seasonality deserves its own dedicated visualization.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A time series suspected of following a repeating schedule gets split into equal cycles and overlaid on one chart. The recurring shape is compared across cycles for consistency separating the seasonal pattern from trend for clearer planning.

![A time series suspected of following a repeating schedule series split into equal cycles and overlaid on one chart recurring shape compared across cycles for consistency seasonal pattern separated from trend for clearer planning](../images/seasonality-visualization/1785930457192-570907026.png)

*This end-to-end view is exactly how seasonality visualization fits into a real planning workflow needing a clear seasonal read.*

### 5.2 Component interaction

- The next lesson covers forecast visualization projecting a fitted trend and pattern into the future.
- This builds directly on trend analysis covered in the previous lesson.
- It also connects to rolling statistics covered earlier in this category that sometimes gets used together with seasonal decomposition to isolate a clean trend.

### 5.3 Scalability considerations

Seasonality visualization scales well when a series has several full cycles though a series with only one or two cycles may not have enough data to confirm a genuine repeating pattern.

### 5.4 Where it fits in production

Operations and staffing planning use seasonality visualization to anticipate predictable busy and quiet periods like weekly or seasonal demand cycles.

---

## 6. Examples

### 6.1 Beginner example

A weekday profile averages every Monday every Tuesday and so on across many weeks. Eight weeks of noisy orders give a clear shape. Friday is about 50 above the weekday norm and the weekend is about 30 below it. The standard deviation column shows how consistent each day is.

```python
import numpy as np
import pandas as pd

rng = np.random.default_rng(7)
dates = pd.date_range("2024-01-01", periods=56, freq="D")
weekly_shape = np.array([0, 5, 8, 12, 55, -22, -28])
orders = 100 + np.tile(weekly_shape, 8) + rng.normal(0, 6, 56).round()

df = pd.DataFrame({"orders": orders}, index=dates)
profile = df.groupby(df.index.day_name())["orders"].agg(["mean", "std"]).round(1)
order = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
print(profile.loc[order])

```

Output:

```text
            mean  std
Monday     100.9  6.3
Tuesday    105.1  4.1
Wednesday  106.1  6.3
Thursday   109.5  3.8
Friday     153.5  5.2
Saturday    74.0  5.7
Sunday      70.2  5.5

```

### 6.2 Intermediate example

seasonal_decompose from statsmodels splits a series into trend seasonal and residual parts. You pass period=7 for a weekly cycle in daily data. The trend part is a centered moving average so it is missing for the first and last 3 days. The seasonal part repeats the same 7 values every week. Here it recovers the Friday peak and the weekend dip even though the series also has a rising trend.

```python
import numpy as np
import pandas as pd
from statsmodels.tsa.seasonal import seasonal_decompose

rng = np.random.default_rng(7)
dates = pd.date_range("2024-01-01", periods=56, freq="D")
trend = np.linspace(100, 156, 56)
weekly_shape = np.array([0, 5, 8, 12, 55, -22, -28])
orders = pd.Series(trend + np.tile(weekly_shape, 8) + rng.normal(0, 6, 56), index=dates)

result = seasonal_decompose(orders, model="additive", period=7)
print("Seasonal effect by weekday:")
print(result.seasonal.iloc[:7].round(1).set_axis(dates[:7].day_name()))
print("Trend at start and end:", round(result.trend.dropna().iloc[0], 1), round(result.trend.dropna().iloc[-1], 1))
fig = result.plot()
fig.savefig("decomposition.png")

```

Output:

```text
Seasonal effect by weekday:
Monday       -1.6
Tuesday       2.3
Wednesday     3.5
Thursday      6.9
Friday       50.6
Saturday    -29.0
Sunday      -32.7
Name: seasonal, dtype: float64
Trend at start and end: 105.4 159.6

```

result.plot() draws the observed series and the three parts as four stacked panels. For data where the seasonal shape slowly changes over time STL in statsmodels.tsa.seasonal is a more robust choice.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An operations team overlays several weeks of order volume confirming a consistent Friday peak and uses that confirmed seasonal pattern to schedule extra staff every Friday going forward.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that overlays two weeks of daily orders on a Monday to Sunday axis and prints the table behind the chart.

```python
import matplotlib.pyplot as plt
import pandas as pd

DAY_NAMES = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]


def plot_seasonal_overlay(df, date_col, value_col):
    df = df.copy()
    df["day_of_week"] = df[date_col].dt.day_of_week
    df["week_start"] = df[date_col].dt.to_period("W-SUN").dt.start_time.dt.date
    wide = df.pivot(index="day_of_week", columns="week_start", values=value_col)

    fig, ax = plt.subplots()
    for week_start in wide.columns:
        ax.plot(wide.index, wide[week_start], marker="o", label=f"Week of {week_start}")
    ax.set_xticks(range(7))
    ax.set_xticklabels(DAY_NAMES)
    ax.legend()
    ax.set_title("Weekly seasonality overlay")
    return fig, wide


if __name__ == "__main__":
    dates = pd.date_range("2024-01-01", periods=14, freq="D")
    data = pd.DataFrame({
        "date": dates,
        "orders": [80, 85, 90, 95, 140, 60, 55, 82, 88, 92, 97, 145, 62, 58],
    })

    fig, wide = plot_seasonal_overlay(data, "date", "orders")
    fig.savefig("seasonality_overlay.png")
    wide.index = DAY_NAMES
    print(wide)

```

Output:

```text
week_start  2024-01-01  2024-01-08
Mon                 80          82
Tue                 85          88
Wed                 90          92
Thu                 95          97
Fri                140         145
Sat                 60          62
Sun                 55          58

```

### 7.2 Code explanation

- day_of_week gives 0 for Monday to 6 for Sunday so the x axis is always in weekday order.
- to_period("W-SUN") labels each row with the Monday that starts its week. Unlike an ISO week number this never mixes up weeks across a new year.
- pivot turns the long data into one column per week so each column can be drawn as one line.
- The printed table shows both weeks peaking on Friday at 140 and 145 and dipping on Sunday.

### 7.3 Best coding practices

- Confirm a seasonal pattern across several cycles before relying on it since one cycle alone could be coincidence.
- Choose the cycle length weekly monthly or yearly based on what the underlying business process actually follows.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Pandas providing day_of_week month and to_period for splitting a series into cycles and groupby for weekday or month profiles.
- Statsmodels providing seasonal_decompose and STL for separating trend seasonal and remainder parts and month_plot and quarter_plot in statsmodels.graphics.tsaplots for seasonal subseries charts.
- Statsmodels plot_acf whose autocorrelation spikes at lag 7 or lag 12 confirm a weekly or yearly cycle.

### 8.2 Frameworks

Prophet from Meta models yearly weekly and daily seasonality as separate components. Its plot_components function draws each pattern on its own chart which is a ready made seasonality view.

### 8.3 Tools

Plotly Express can draw an overlay with px.line using the weekday as x and the week as color. A heatmap of weekday against hour of day is another common seasonality view for traffic or app usage.

### 8.4 When to use each

Use seasonality visualization when a metric is suspected to follow a repeating schedule and trend analysis when the long-term overall direction matters more.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Seasonality visualization separates a predictable recurring pattern from genuine long-term trend.
- It supports planning around a known repeating cycle like weekly staffing needs.

### 9.2 Drawbacks

- A series with too few cycles may not have enough data to confirm a genuine reliable seasonal pattern.
- A real change in behavior can be mistaken for noise if it is assumed to still fit the old seasonal pattern.

### 9.3 Trade-offs

Seasonality visualization trades a single overall trend view for a more detailed cycle-by-cycle understanding of a repeating pattern.

### 9.4 Common mistakes

- Assuming a seasonal pattern from just one or two cycles before it has been confirmed across enough repeats.
- Choosing the wrong cycle length like checking for a weekly pattern when the real rhythm is monthly.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice confirms a seasonal pattern across several full cycles before relying on it for planning decisions.

### 10.2 Optimization techniques

Use formal seasonal decomposition when a precise separation of trend seasonal and noise components is genuinely needed.

### 10.3 Performance recommendations

On long series aggregate before plotting. Group years of hourly data into a weekday by hour table of averages and draw it as one heatmap. That beats drawing hundreds of overlaid lines. seasonal_decompose and STL are fast for a few thousand points.

---

## 11. Real Company Usage

### 11.1 The Keeling curve

The carbon dioxide record from Mauna Loa rises every year and also swings up and down within each year as northern hemisphere plants grow and decay. It is the textbook chart with both a clear trend and a clear yearly seasonal cycle.

### 11.2 X-13ARIMA-SEATS

The US Census Bureau publishes X-13ARIMA-SEATS which statistical agencies use to produce seasonally adjusted figures for employment and retail sales. statsmodels has a wrapper for it called x13_arima_analysis.

### 11.3 Prophet

Meta released Prophet as open source in 2017. Its component plots show the weekly and yearly seasonal patterns it learned as separate charts. That made seasonality charts a standard part of many forecasting reports.

### 11.4 Google Trends

Search interest for terms such as Diwali gifts or umbrella in Google Trends shows a strong yearly cycle. It is a quick public way to see real seasonality.

### 11.5 Electricity demand

Grid operators publish electricity demand data that shows a daily cycle with evening peaks and a yearly cycle driven by summer cooling load. Weekday by hour heatmaps of such data are a common seasonality view.

### 11.6 Indian retail

Indian retail and e-commerce sales peak in the festive season around Dussehra and Diwali every year. Comparing the same festive weeks year over year is how teams judge whether a season was strong.

### 11.7 Production architecture

A typical production architecture runs seasonal decomposition automatically on key metrics feeding a confirmed seasonal pattern into staffing or inventory planning tools.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool overlaying two weeks of a sample metric to check for a consistent weekly pattern.

### 12.2 Step-by-step implementation

1. Create a small sample dataset with a date column across two weeks and a numeric metric column with a deliberate weekly pattern.
2. Write a function splitting the data by week and overlaying both weeks on a day-of-week axis.
3. Confirm whether both weeks show the pattern consistently.
4. Discuss how this seasonal view would inform a staffing or planning decision.

### 12.3 Production-ready approach

A production-ready approach confirms a seasonal pattern across several cycles chooses the right cycle length and separates it clearly from the overall trend.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is assuming a seasonal pattern from too few cycles and treating a coincidence as a reliable rhythm. Another is passing the wrong period to seasonal_decompose such as period=12 for daily data. It then finds a fake 12 day pattern. A third is plotting weekday names as text so the axis order follows the data instead of Monday to Sunday.

### 13.2 Debugging techniques

When a seasonal pattern looks unclear first check that there are at least two full cycles. seasonal_decompose refuses to run with fewer. Then plot the autocorrelation with plot_acf. A clear spike at lag 7 for daily data confirms a weekly cycle. Finally check for moving holidays such as Diwali or Eid since they shift dates every year and blur a monthly view.

### 13.3 Monitoring

Monitor whether a confirmed seasonal pattern holds over time watching for a break that might signal a real change in behavior.

### 13.4 Logging

Log the cycle length and number of cycles used to confirm a seasonal pattern supporting reproducibility of the analysis.

### 13.5 Security

Weekday by hour charts of an individual's activity reveal their routine such as when they are home or away. Build such charts on aggregated data and keep per user views restricted.

### 13.6 Cost optimization

Planning around a confirmed seasonal pattern like weekly staffing needs avoids the cost of both overstaffing and understaffing.

---

## 14. Summary

### 14.1 Key takeaways

- Seasonality visualization shows a pattern that repeats on a fixed cycle through overlays profiles or decomposition.
- It supports planning around known predictable cycles like weekly or festive peaks.
- A pattern should be confirmed across several cycles before it is trusted for planning.

### 14.2 Important points to remember

- Confirm a seasonal pattern across enough cycles before relying on it.
- Choose the cycle length based on the actual underlying business rhythm.
- The next lesson covers forecast visualization projecting a fitted trend and pattern into the future.

### 14.3 Quick revision

Seasonality visualization overlays repeating cycles on one view revealing a recurring pattern separate from the overall trend. The next lesson covers forecast visualization projecting a fitted trend and pattern into the future.

