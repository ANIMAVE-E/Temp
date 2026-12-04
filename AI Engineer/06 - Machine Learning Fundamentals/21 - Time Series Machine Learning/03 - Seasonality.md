# Seasonality

*AI Engineer › Machine Learning Fundamentals › Time Series Machine Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/seasonality

The previous lesson covered trend the smooth long-term direction of a time series. Seasonality covers the repeating short-term pattern that often sits right on top of that trend.

![A series showing peaks and dips repeating at fixed intervals](../images/seasonality/1785842475076-505490305.png)

*This is exactly what seasonality is: a pattern that repeats predictably at regular intervals over time.*

---

## 1. Introduction

### 1.1 What is it?

Seasonality is a pattern that repeats at a fixed and known interval. Food delivery orders rise every weekend. Electricity demand peaks every afternoon. Retail sales jump every festive season. The length of one cycle is called the seasonal period. For daily data with a weekly pattern the period is 7. For monthly data with a yearly pattern the period is 12.

Seasonality is different from a cycle. A seasonal pattern always has the same length because it is tied to the calendar or the clock. A business cycle such as a boom and a slowdown also rises and falls but its length varies and cannot be read off a calendar. Forecasting tools handle seasonality well. Irregular cycles are much harder.

### 1.2 Why does it exist?

Human life runs on calendars. People work on weekdays and relax on weekends. They shop more around Diwali and travel more in summer holidays. Weather follows the seasons. Any metric driven by people or weather picks up these rhythms. Because the calendar is known in advance the pattern can be predicted in advance too.

### 1.3 Why should you learn it?

Seasonality is often the largest predictable part of a series. A model that ignores it treats every Saturday spike as a surprise and its errors repeat on the same days every week. Seasonality also hides other signals. A 20 percent jump in sales in October may be good news or may just be the normal festive bump. You can only tell after removing the seasonal part.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Ice cream sales spike every summer and drop every winter year after year. In India the peak comes around April to June and falls away with the monsoon. This is a textbook example of yearly seasonality that any sales forecast needs to account for.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An e-commerce retailer wants its sales forecast to anticipate the jump in the festive season every October and November. If the forecast does not know about this recurring pattern the warehouses run short exactly when demand is highest.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without accounting for seasonality a forecasting model would treat predictable recurring spikes and dips as unexplained noise wasting entirely predictable information.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Seasonal period | The fixed number of steps after which the pattern repeats such as 7 for daily data or 12 for monthly data |
| Seasonal component | The repeating part of the series for each position in the cycle (for example how much higher a typical Saturday is) |
| Additive seasonality | The seasonal swing is a fixed amount such as plus 30 orders every Saturday regardless of the level |
| Multiplicative seasonality | The seasonal swing is a fixed percentage such as 20 percent higher every December so it grows as the series grows |
| Seasonal decomposition | Splitting a series into trend and seasonal and residual components |
| Residual | What remains in the data after trend and seasonality have been removed |
| Autocorrelation | The correlation of a series with a lagged copy of itself. A high value at lag 7 or 12 points to a seasonal period |

### 3.2 Fundamental principles

Seasonal decomposition splits a raw series into three parts. They are the long-term trend and the repeating seasonal pattern and the residual noise. In an additive model y = trend + seasonal + residual. In a multiplicative model y = trend × seasonal × residual. Use additive when the size of the seasonal swing stays the same over time. Use multiplicative when the swing grows with the level of the series. Taking the logarithm turns a multiplicative series into an additive one.

![A raw time series splitting into trend as the long-term direction seasonality as the repeating short-term pattern and residual as what is left over](../images/seasonality/1785753213845-555762208.png)

*This three-way split is the standard framework for understanding the structure inside any real-world time series.*

### 3.3 Important components

- The seasonal period which says how often the pattern repeats.
- The seasonal shape which says how high or low each position in the cycle sits.
- The type of seasonality: additive or multiplicative.
- Multiple seasonalities. Hourly data can have a daily cycle of 24 and a weekly cycle of 168 at the same time.
- The residual which holds whatever trend and seasonality do not explain.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Plot the time series and look for a visually repeating pattern.
> - Confirm the period with domain knowledge and with the autocorrelation at candidate lags such as 7 or 12.
> - Decide between additive and multiplicative by checking whether the swings grow with the level.
> - Run a seasonal decomposition to separate trend and seasonality and residual.
> - Use the seasonal pattern in forecasting or turn it into features.

### 4.2 Internal processing

The classical seasonal_decompose works in three steps. First it estimates the trend with a centred moving average whose window equals the period. For period 12 this is a 2 by 12 moving average so that each month gets equal weight. Second it subtracts the trend (or divides by it for a multiplicative model) and averages what is left for each position in the cycle. All Januaries are averaged together and all Februaries together. Those averages are centred so they sum to zero over one cycle and that gives the seasonal component. Third the residual is whatever remains after removing both. Because of the centred window the first and last period/2 trend values are missing.

### 4.3 Data flow

Raw values flow into the decomposition. Out come three series of the same length: trend and seasonal and residual. The seasonal series is a repeat of the same 7 or 12 numbers. Forecasting pipelines either model the deseasonalised series (raw minus seasonal) and add the pattern back at the end. Or they give the model calendar features so it can learn the pattern itself.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Ice cream sales peaking every summer and retail sales peaking every December are both examples of seasonality each repeating reliably on its own fixed schedule.

![Ice cream sales peaking every summer retail sales peaking every December and each repeating on its own fixed schedule](../images/seasonality/1785753215250-914322168.png)

*Recognizing the specific seasonal period at play is the key first step before any seasonal modeling can begin.*

### 5.2 Component interaction

- Trend from the previous lesson is estimated first inside a decomposition. Seasonality is what remains after removing it and averaging by position in the cycle.
- Seasonality makes a series non-stationary because the mean changes with the time of year. Seasonal differencing (y(t) minus y(t-12)) is the standard fix in models such as SARIMA.
- The next lesson on feature engineering turns the seasonal period into concrete inputs such as day of week and lag 7 and lag 12 features.

### 5.3 Scalability considerations

A single decomposition is cheap. The cost appears when you have thousands of series such as one per product per store. Run decompositions in parallel per series and cache the seasonal profiles because they change slowly.

### 5.4 Where it fits in production

Seasonality analysis sits at the start of a forecasting pipeline. It decides the period used for lag features and validation windows. Business teams also use seasonally adjusted numbers to compare one month with another fairly.

---

## 6. Examples

### 6.1 Beginner example

Find the seasonal period of daily food delivery orders using autocorrelation and then look at the average for each day of the week.

```python
import numpy as np
import pandas as pd

rng = np.random.default_rng(7)
days = pd.date_range("2026-01-05", periods=8 * 7, freq="D")
weekly = np.tile([0, -5, -8, -6, 4, 25, 30], 8)
orders = pd.Series(500 + weekly + rng.normal(0, 4, len(days)), index=days)

for lag in [1, 3, 6, 7, 14]:
    print(f"autocorrelation at lag {lag:>2}: {orders.autocorr(lag=lag):.2f}")

profile = orders.groupby(orders.index.day_name()).mean().round(1)
print(profile.reindex(["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]))
```

```text
autocorrelation at lag  1: 0.49
autocorrelation at lag  3: -0.66
autocorrelation at lag  6: 0.46
autocorrelation at lag  7: 0.94
autocorrelation at lag 14: 0.93
Monday       500.5
Tuesday      495.1
Wednesday    490.8
Thursday     492.4
Friday       503.1
Saturday     522.3
Sunday       529.0
dtype: float64
```

The autocorrelation jumps to 0.94 at lag 7 and stays high at lag 14. That confirms a weekly period. The day of week profile shows the shape: weekends are about 30 orders above midweek.

### 6.2 Intermediate example

Compare two simple forecasts for the next 12 months. One uses the overall mean. The other is the seasonal naive forecast which repeats last year's value for the same month. Any serious model should beat the seasonal naive baseline.

```python
import numpy as np
import pandas as pd

dates = pd.date_range(start="2021-01-01", periods=36, freq="MS")
pattern = [100, 90, 95, 110, 130, 150, 170, 165, 140, 120, 105, 200]
sales = pd.Series(pattern * 3, index=dates) + np.repeat([0, 10, 20], 12)

train, test = sales[:24], sales[24:]

mean_forecast = np.full(12, train.mean())
seasonal_naive = train[-12:].to_numpy()

def mae(pred):
    return np.mean(np.abs(test.to_numpy() - pred))

print(f"MAE mean forecast:     {mae(mean_forecast):.1f}")
print(f"MAE seasonal naive:    {mae(seasonal_naive):.1f}")
```

```text
MAE mean forecast:     28.5
MAE seasonal naive:    10.0
```

Just copying last year's pattern cuts the error by about two thirds. The remaining error of 10 is exactly the yearly growth that the seasonal naive method ignores. Combining it with the trend from the previous lesson would remove that too.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Indian e-commerce and quick commerce teams plan staff and stock around a stack of seasonal patterns. There are hourly peaks at meal times and weekly peaks on weekends and yearly peaks around festivals and sale events. Their forecasts usually combine a daily and a weekly seasonal profile with special holiday features because a single period cannot capture all of these together.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that runs a classical additive decomposition with statsmodels on two years of monthly sales. The output below is exactly what it prints.

```python
import pandas as pd
from statsmodels.tsa.seasonal import seasonal_decompose

dates = pd.date_range(start="2021-01-01", periods=24, freq="MS")
sales = pd.Series(
    [100, 90, 95, 110, 130, 150, 170, 165, 140, 120, 105, 200,
     110, 100, 105, 120, 140, 160, 180, 175, 150, 130, 115, 220],
    index=dates
)

decomposition = seasonal_decompose(sales, model="additive", period=12)

print("Trend component:")
print(decomposition.trend.dropna().round(2))
print("\nSeasonal component:")
print(decomposition.seasonal.head(12).round(2))
```

```text
Trend component:
2021-07-01    131.67
2021-08-01    132.50
2021-09-01    133.33
2021-10-01    134.17
2021-11-01    135.00
2021-12-01    135.83
2022-01-01    136.67
2022-02-01    137.50
2022-03-01    138.33
2022-04-01    139.17
2022-05-01    140.00
2022-06-01    141.25
Freq: MS, Name: trend, dtype: float64

Seasonal component:
2021-01-01   -26.63
2021-02-01   -37.47
2021-03-01   -33.30
2021-04-01   -19.13
2021-05-01     0.03
2021-06-01    18.78
2021-07-01    38.37
2021-08-01    32.53
2021-09-01     6.70
2021-10-01   -14.13
2021-11-01   -29.97
2021-12-01    64.20
Freq: MS, Name: seasonal, dtype: float64
```

### 7.2 Code explanation

- freq="MS" builds month start dates so statsmodels can work with a proper DatetimeIndex.
- period=12 tells the function the data repeats every 12 months. seasonal_decompose needs at least two full cycles so 24 points is the minimum here.
- The trend only has values from July 2021 to June 2022. The first and last six months are lost to the centred 12 month moving average.
- The seasonal component says December sits about 64 units above the trend and February about 37 units below it. The 12 values sum to roughly zero.
- decomposition.resid holds the residual and decomposition.plot() draws all four panels.

### 7.3 Best coding practices

- Set period from the data frequency and domain knowledge. Use 7 for daily data with a weekly pattern and 12 for monthly data with a yearly pattern.
- Use model="multiplicative" or log transform the series when seasonal swings grow with the level.
- Prefer STL from statsmodels.tsa.seasonal for real data. It is robust to outliers and lets the seasonal shape change slowly over time.
- For data with several periods use MSTL which accepts a list such as periods=(24, 168).

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- statsmodels: seasonal_decompose for classical decomposition. STL and MSTL for robust and multi period decomposition. SARIMAX and ExponentialSmoothing for seasonal forecasting.
- Prophet: models yearly and weekly and daily seasonality with Fourier terms and supports a holiday calendar.
- pandas: groupby on index.dayofweek or index.month to build quick seasonal profiles.

### 8.2 Frameworks

Seasonal ARIMA (SARIMA) adds seasonal differencing and seasonal lags. Holt-Winters exponential smoothing tracks a level and a trend and a seasonal index that update as data arrives. Machine learning models such as gradient boosting learn seasonality from calendar and lag features which the next lesson builds.

### 8.3 Tools

Spreadsheet and BI tools can show a seasonal profile with a simple pivot by month or day of week. This is often the fastest way to explain a pattern to a business team.

### 8.4 When to use each

Use a groupby profile for a quick look. Use seasonal_decompose for teaching and simple clean data. Use STL or MSTL for real data with outliers or several periods. Use SARIMA or Holt-Winters for a classical forecast. Use calendar and lag features with a machine learning model when you also have other inputs such as price or promotions.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Captures highly predictable recurring patterns that would otherwise look like noise.
- Gives a strong baseline (seasonal naive) that is hard to beat and easy to explain.
- Lets you compare periods fairly using seasonally adjusted numbers.

### 9.2 Drawbacks

- Requires knowing or correctly estimating the seasonal period.
- Real data often has several overlapping periods that a single decomposition cannot capture.
- Moving holidays such as Diwali and Eid shift dates every year so a fixed 12 month pattern misplaces them.
- Classical decomposition assumes the seasonal shape never changes.

### 9.3 Trade-offs

A fixed seasonal profile is stable and easy to explain but misses slow changes in behaviour. A flexible method such as STL with a short seasonal window adapts quickly but can mistake noise for a change in the pattern. Choose based on how much history you have and how fast customer behaviour shifts.

### 9.4 Common mistakes

- Setting the wrong period such as 7 for monthly data instead of 12.
- Using additive decomposition when swings clearly grow with the level.
- Ignoring moving holidays and then blaming the model for missing the Diwali spike.
- Building seasonal profiles from the full dataset and then testing on part of it. The profile already saw the test period and the score looks better than it really is.

---

## 10. Best Practices

### 10.1 Industry standards

Always compare a forecasting model against the seasonal naive baseline. If a complex model cannot beat copying last week or last year it is not adding value.

### 10.2 Optimization techniques

Confirm the period with domain knowledge and the autocorrelation function rather than by guessing. For hourly or daily data check for more than one period.

### 10.3 Performance recommendations

Use MSTL or Prophet for series with several overlapping periods. Add explicit holiday features for festivals whose dates move each year.

---

## 11. Real Company Usage

### 11.1 Meta Prophet

Prophet was open sourced by Meta in 2017. It models yearly and weekly and daily seasonality as Fourier series and lets users pass a list of holidays with their own effects. It is widely used for business metrics with strong calendar patterns.

### 11.2 Official statistics

National statistics agencies publish seasonally adjusted series so that one month can be compared with the next. The US Census Bureau's X-13ARIMA-SEATS is a standard tool for this. In India the RBI publishes seasonal factors for key economic indicators.

### 11.3 Electricity load forecasting

Grid operators forecast demand with daily and weekly and yearly cycles plus holiday effects. Multiple seasonality methods such as MSTL are often shown on exactly this kind of data.

### 11.4 Production architecture

Production forecasting pipelines commonly estimate the seasonal period first. They then either deseasonalise the target and add the pattern back after modelling. Others feed calendar and lag features to the model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Decompose a real seasonal dataset and use the seasonal pattern to explain past spikes and dips. Good public choices are the monthly airline passengers dataset or daily bike sharing rentals.

### 12.2 Step-by-step implementation

1. Load a time series with a known seasonal pattern and set a DatetimeIndex.
2. Check autocorrelation at candidate lags to confirm the period.
3. Run seasonal_decompose with both additive and multiplicative models and compare the residuals.
4. Repeat with STL and see how the seasonal shape changes over time.
5. Build a seasonal naive forecast for the final period and record its error as the baseline for later lessons.

### 12.3 Production-ready approach

A production-ready approach computes seasonal profiles only from training data. It includes holiday features for moving festivals and re-estimates the seasonal pattern on a schedule. It always reports performance against a seasonal naive baseline.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a frequency mismatch. The data is daily but has missing dates so a period of 7 no longer lines up with weeks. Reindex to a complete date range with asfreq("D") and fill gaps before decomposing.

### 13.2 Debugging techniques

If forecast errors repeat on the same weekday or the same month then the model has not captured seasonality. Group residuals by day of week or by month and plot the averages. A flat profile near zero means the seasonality is handled.

### 13.3 Monitoring

Seasonal patterns change. Quick commerce shifted weekly shopping into daily top ups and remote work changed weekday traffic patterns. Compare the latest seasonal profile with the one the model was trained on and refit when they drift apart.

### 13.4 Logging

Log the seasonal period and decomposition method with each model version. Store the seasonal profile so analysts can explain a forecast later.

### 13.5 Security

There are no special security concerns unique to seasonality analysis beyond standard data access controls.

### 13.6 Cost optimization

Seasonal profiles change slowly so compute them once per retraining cycle rather than on every prediction request.

---

## 14. Summary

### 14.1 Key takeaways

- Seasonality is a pattern that repeats at a fixed and known period such as 7 days or 12 months.
- Decomposition splits a series into trend and seasonal and residual parts.
- Additive seasonality adds a fixed amount. Multiplicative seasonality adds a fixed percentage.
- The seasonal naive forecast is the baseline every model must beat.

### 14.2 Important points to remember

- Confirm the period with domain knowledge and autocorrelation.
- Use STL or MSTL for real data and holiday features for moving festivals.
- Build seasonal profiles only from training data to avoid leakage.

### 14.3 Quick revision

Seasonality is the repeating calendar pattern in a series. Find the period. Decide additive or multiplicative. Decompose or model it. Always compare against seasonal naive. The next lesson covers feature engineering which turns trend and seasonality into concrete model inputs.

