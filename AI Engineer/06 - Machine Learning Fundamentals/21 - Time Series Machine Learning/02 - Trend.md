# Trend

*AI Engineer › Machine Learning Fundamentals › Time Series Machine Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/trend

The previous lesson covered stationarity checking whether a series' statistical properties stay stable. Trend examines one of the most common causes of that instability: the long-term direction a series moves in over time.

![A series moving from low to higher to higher still showing a clear upward trend](../images/trend/1785842473560-837930752.png)

*This is exactly what a trend is: a consistent long-term direction of movement in a time series.*

---

## 1. Introduction

### 1.1 What is it?

Trend is the long-term direction of a time series. Over many periods the values may keep rising. They may keep falling. Or they may stay roughly flat. Trend ignores the small bumps from one day or month to the next and describes only the slow underlying movement. A useful mental model is to write a series as y(t) = trend(t) + seasonality(t) + noise(t). This lesson is about the first part of that sum.

Trends come in two broad kinds. A deterministic trend follows a fixed function of time such as a straight line where sales grow by roughly the same amount every month. A stochastic trend wanders because each value builds on the previous one plus a random shock. A random walk with drift is the classic example and share prices often behave this way. The kind of trend decides how you remove it. You subtract a fitted line from a deterministic trend. You difference a stochastic trend.

### 1.2 Why does it exist?

Many real processes accumulate. A company adds customers every month. A city keeps growing. Prices rise with inflation. Each period starts from where the last one ended so the level drifts in one direction over years. Trend is the name for that slow accumulated movement. It is also the most common reason a series fails the stationarity checks from the previous lesson because its mean keeps changing over time.

### 1.3 Why should you learn it?

Most machine learning models assume the future looks like the training data. A trending series breaks that assumption because tomorrow's values sit outside the range the model has seen. Tree based models such as random forests and gradient boosting cannot predict values beyond their training range at all. So if you ignore the trend your forecasts become systematically biased. They are too low for a growing metric and too high for a shrinking one. Handling trend correctly is one of the first decisions in any forecasting project.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of the monthly UPI transaction count in India. It has climbed steeply year after year since 2016. Within each year there are dips and spikes around festivals and month ends. But zoom out and the series climbs steadily. That steady climb is the trend. The festival spikes are seasonality and the random wiggles are noise.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A forecasting team wants to separate the steady predictable growth direction of their sales from the noisier harder-to-predict month-to-month fluctuations so each can be modeled appropriately.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without accounting for trend a forecasting model might systematically underpredict a steadily growing metric or overpredict a steadily declining one.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Upward trend | A long-term tendency for values to increase over time |
| Downward trend | A long-term tendency for values to decrease over time |
| Deterministic trend | A trend that follows a fixed function of time such as a straight line or a curve |
| Stochastic trend | A trend that wanders because each value is the previous value plus a random shock (for example a random walk with drift) |
| Moving average | The average of a sliding window of consecutive values used to smooth out noise |
| Differencing | Replacing each value with its change from the previous value: y(t) minus y(t-1) |
| Detrending | Removing the trend component to study the remaining fluctuations |

### 3.2 Fundamental principles

A time series can show an upward trend or a downward trend or no clear trend at all. Recognising which one applies shapes the rest of the modelling process. A trend can also be linear (the same change every period) or non-linear (growth that speeds up or slows down). Percentage growth such as 2 percent per month looks like an upward curve on a normal chart but becomes a straight line after taking the logarithm. That is why analysts often log transform a growing series before fitting a trend.

![An upward trend with values rising steadily a downward trend with values falling steadily no trend with values hovering around a flat average and understanding the trend shape guiding modeling choices](../images/trend/1785753129115-367063049.png)

*Correctly identifying the trend shape is often the very first diagnostic step in any time series analysis.*

### 3.3 Important components

- The trend direction: upward or downward or flat.
- The trend shape: linear or exponential or one that changes slope at certain points (changepoints).
- The trend's smoothness which separates it from the short-term noise sitting on top.
- Detrending techniques used to isolate and remove the trend: subtracting a fitted line or differencing or a moving average.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Plot the time series and visually inspect its long-term direction.
> - Apply a moving average to smooth out short-term noise.
> - Examine the smoothed line to identify the underlying trend shape.
> - Remove the trend if needed before further analysis or modeling.

### 4.2 Internal processing

A moving average replaces each point with the mean of a window of nearby points. With a centred window of 3 the smoothed value at time t is (y(t-1) + y(t) + y(t+1)) / 3. With a trailing window of 3 it is (y(t-2) + y(t-1) + y(t)) / 3 which only uses the past. Random noise is equally likely to push a value up or down so averaging cancels much of it while the slow trend survives. A wider window removes more noise but reacts more slowly. A trailing window of size w lags the true trend by about (w - 1) / 2 periods.

A second approach fits a line y = a + b·t with least squares. The slope b is the average change per period and gives you a single number to report: for example sales grow by about 3.3 units per month. Differencing takes a third route. It does not estimate the trend at all. It looks only at the change between consecutive values. For a linear trend those changes hover around the slope. So the differenced series has a stable mean.

### 4.3 Data flow

Raw time series values flow through a smoothing calculation like a moving average producing a cleaner line that reveals the underlying trend direction.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Extracting a trend starts with the full noisy time series applies a moving average to smooth out short-term fluctuations and what remains after that smoothing is the underlying trend.

![A full time series being smoothed out with a moving average to remove short-term noise and what remains being the underlying trend](../images/trend/1785753130675-821970665.png)

*This smoothing process is the standard technique for extracting a clean trend line from noisy real-world data.*

### 5.2 Component interaction

- Trend is one of the most common causes of the non-stationarity covered in the previous lesson.
- It is one of the core components alongside seasonality covered next that classical time series decomposition separates out.
- Understanding trend directly informs the lag and rolling statistics feature engineering techniques covered later in this module.

### 5.3 Scalability considerations

Calculating a moving average to reveal trend is computationally cheap even for very long time series.

### 5.4 Where it fits in production

Trend extraction is a standard component of production forecasting pipelines often used both for modeling and for reporting long-term direction to stakeholders.

---

## 6. Examples

### 6.1 Beginner example

Smooth a noisy sales series with a moving average and compare a centred window with a trailing window. The centred version lines up with the data but needs one future value. The trailing version only uses the past so it lags behind by about one step.

```python
import pandas as pd

sales = pd.Series([100, 98, 105, 110, 108, 115, 120, 118, 125, 130, 128, 135])

df = pd.DataFrame({"sales": sales})
df["centered_ma3"] = sales.rolling(window=3, center=True).mean()
df["trailing_ma3"] = sales.rolling(window=3).mean()

print(df.round(1))
```

```text
    sales  centered_ma3  trailing_ma3
0     100           NaN           NaN
1      98         101.0           NaN
2     105         104.3         101.0
3     110         107.7         104.3
4     108         111.0         107.7
5     115         114.3         111.0
6     120         117.7         114.3
7     118         121.0         117.7
8     125         124.3         121.0
9     130         127.7         124.3
10    128         131.0         127.7
11    135           NaN         131.0
```

Notice that the trailing column is the centred column shifted down by one row. That one row is the lag you pay for using only past data.

### 6.2 Intermediate example

Estimate a linear trend with least squares and subtract it to get a detrended series. Then compare that with simple differencing.

```python
import numpy as np
import pandas as pd

sales = pd.Series([100, 98, 105, 110, 108, 115, 120, 118, 125, 130, 128, 135])
t = np.arange(len(sales))

slope, intercept = np.polyfit(t, sales, deg=1)
linear_trend = intercept + slope * t
detrended = sales - linear_trend
differenced = sales.diff()

print(f"Slope per month: {slope:.2f}")
print(f"Intercept: {intercept:.2f}")
print("Detrended (first 5):", detrended.round(1).tolist()[:5])
print("Differenced (first 5):", differenced.tolist()[:5])
print(f"Mean of differences: {differenced.mean():.2f}")
```

```text
Slope per month: 3.29
Intercept: 97.92
Detrended (first 5): [2.1, -3.2, 0.5, 2.2, -3.1]
Differenced (first 5): [nan, -2.0, 7.0, 5.0, -2.0]
Mean of differences: 3.18
```

Both methods agree that sales grow by a little over 3 units per month. The detrended values swing around zero and the differences swing around 3.2. Either series now has a stable mean which is what the stationarity checks from the previous lesson look for. Use subtraction when the trend is a steady line. Use differencing when the series behaves like a random walk.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A common forecasting setup models the trend with a simple line and lets a tree model learn everything else from the residuals. The code below shows why. A random forest trained on a growing series cannot forecast beyond the highest value it has seen. Adding back a fitted trend fixes this.

```python
import numpy as np
from sklearn.ensemble import RandomForestRegressor
from sklearn.linear_model import LinearRegression

rng = np.random.default_rng(42)
t = np.arange(60).reshape(-1, 1)
y = 200 + 5 * t.ravel() + rng.normal(0, 8, 60)

train_t, test_t = t[:48], t[48:]
train_y, test_y = y[:48], y[48:]

forest = RandomForestRegressor(n_estimators=200, random_state=0)
forest.fit(train_t, train_y)

line = LinearRegression().fit(train_t, train_y)
residual = train_y - line.predict(train_t)
forest_resid = RandomForestRegressor(n_estimators=200, random_state=0)
forest_resid.fit(train_t, residual)
hybrid = line.predict(test_t) + forest_resid.predict(test_t)

def mae(pred):
    return np.mean(np.abs(test_y - pred))

print(f"Actual last value: {test_y[-1]:.0f}")
print(f"Forest on raw series, last forecast: {forest.predict(test_t)[-1]:.0f}")
print(f"Trend + forest on residual, last forecast: {hybrid[-1]:.0f}")
print(f"MAE forest only: {mae(forest.predict(test_t)):.1f}")
print(f"MAE trend + forest: {mae(hybrid):.1f}")
```

```text
Actual last value: 503
Forest on raw series, last forecast: 435
Trend + forest on residual, last forecast: 499
MAE forest only: 32.2
MAE trend + forest: 6.0
```

The forest alone flattens out near the top of its training data so its error grows every month. The hybrid keeps rising with the trend. In a real pipeline the residual model would use extra features such as day of week and holidays and promotions. The feature engineering lesson later in this module builds those features.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that extracts a trend with a centred moving average and prints it next to the raw values. The output below is exactly what it prints.

```python
import pandas as pd

sales = pd.Series([100, 98, 105, 110, 108, 115, 120, 118, 125, 130, 128, 135])

trend = sales.rolling(window=3, center=True).mean()

result = pd.DataFrame({"sales": sales, "trend": trend.round(2)})
print(result)
```

```text
    sales   trend
0     100     NaN
1      98  101.00
2     105  104.33
3     110  107.67
4     108  111.00
5     115  114.33
6     120  117.67
7     118  121.00
8     125  124.33
9     130  127.67
10    128  131.00
11    135     NaN
```

### 7.2 Code explanation

- rolling(window=3) groups every 3 consecutive points and .mean() averages each group.
- center=True places each average at the middle of its window so the trend line stays aligned in time.
- The first and last values are NaN because a centred window of 3 needs one point on each side. A window of size w leaves (w - 1) / 2 missing values at each end.
- The trend rises by about 3.3 per step even though the raw sales dip at points 1 4 7 and 10. The smoothing has removed those dips.

### 7.3 Best coding practices

- Choose a window that covers one full cycle of any repeating pattern. Use 7 for daily data with a weekly pattern and 12 for monthly data with a yearly pattern so the cycle averages out.
- Use a trailing window (center=False) in any feature that a live model will see. A centred window uses future values and is only fine for offline analysis.
- For data that grows by a percentage fit the trend on np.log(series) and convert back with np.exp.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas: rolling() and diff() for moving averages and differencing.
- NumPy: np.polyfit for fitting a straight line or a low degree polynomial trend.
- statsmodels: seasonal_decompose and STL for splitting a series into trend and seasonal and residual parts. It also has Holt's linear trend method in ExponentialSmoothing.
- Prophet: Meta's open source forecasting library that models trend as a piecewise linear or logistic curve with automatic changepoints.

### 8.2 Frameworks

Forecasting frameworks handle trend in different ways. Classical models such as ARIMA remove it by differencing (the d in ARIMA(p d q)). Exponential smoothing models track a level and a slope that update with every new point. Prophet fits trend changepoints directly. Machine learning pipelines usually detrend first or add a time index feature and pair it with a model that can extrapolate.

### 8.3 Tools

BI dashboards such as Power BI and Tableau can overlay a moving average or a linear trend line on a chart with a few clicks. This is handy for a quick visual check before you write any code.

### 8.4 When to use each

Use a moving average for a quick visual check. Use np.polyfit when you need a single slope number to report or the trend is clearly a straight line. Use differencing when the series behaves like a random walk or when you are preparing data for ARIMA. Use STL or seasonal_decompose when trend and seasonality are mixed together. The next lesson covers that.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reveals the long-term direction hidden in noisy data.
- Gives a simple number to report such as growth per month.
- Detrending makes a series stationary so that models and statistical tests behave well.
- Moving averages and line fits and differencing are cheap and easy to explain.

### 9.2 Drawbacks

- A moving average lags the true trend and loses points at the edges of the series.
- A window that is too large or too small distorts the extracted trend.
- A straight line extrapolated far into the future can be badly wrong when growth slows or a market saturates.
- Trend can change suddenly after events such as a price change or a lockdown. A single global line misses these breaks.

### 9.3 Trade-offs

A wide window or a simple straight line gives a smooth stable trend that reacts slowly to real changes. A narrow window or a flexible curve reacts quickly but also chases noise. Pick based on how far ahead you forecast. Long horizons favour simple stable trends. Short horizons can use more responsive ones.

### 9.4 Common mistakes

- Using a centred moving average as a model feature. It leaks future values into training and the model fails in production.
- Feeding a trending series straight into a tree based model and expecting it to forecast new highs.
- Differencing a series that has a deterministic trend more times than needed. Over differencing adds extra noise.
- Fitting a linear trend to growth that is really exponential instead of fitting on the log scale.

---

## 10. Best Practices

### 10.1 Industry standards

Plot the series first and check for trend before choosing any model. Most forecasting workflows then either difference the series or detrend it or use a model that has an explicit trend term.

### 10.2 Optimization techniques

Compare a few window sizes and trend models on a held out final period rather than by eye. Pick the one whose forecasts have the lowest error on data the model has not seen. The time based validation lesson later in this module shows how to set up that split correctly.

### 10.3 Performance recommendations

Use STL (statsmodels.tsa.seasonal.STL) rather than seasonal_decompose when the data has outliers or the seasonal pattern changes slowly over time. It is more robust and still fast.

---

## 11. Real Company Usage

### 11.1 Meta Prophet

Meta open sourced Prophet in 2017. Its trend component is a piecewise linear or logistic growth curve that is allowed to change slope at automatically detected changepoints. This design came from forecasting business metrics where growth rates shift after launches or policy changes.

### 11.2 Twitter anomaly detection

Twitter open sourced its AnomalyDetection package in 2015. It removes the trend and seasonal parts of a metric such as tweets per second and then looks for unusual points in what remains. Without detrending a growing metric would raise false alarms as it reached new highs.

### 11.3 Official statistics

Statistics offices publish trend and seasonally adjusted series for indicators such as unemployment and industrial output. The US Census Bureau's X-13ARIMA-SEATS program is widely used for this and the same decomposition idea appears in statsmodels.

### 11.4 Production architecture

Production forecasting pipelines commonly estimate or remove trend as an early preprocessing step. The trend is then added back to the model's forecast before results reach dashboards or planning systems.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extract the trend from a real noisy dataset and visualise it alongside the original data. A good public choice is the classic monthly airline passengers dataset or any daily stock price series.

### 12.2 Step-by-step implementation

1. Load the series into a pandas Series with a date index.
2. Compute a 12 month centred moving average and plot it on top of the raw data.
3. Fit a straight line with np.polyfit on the raw values and again on np.log of the values. Decide which fits better.
4. Detrend the series and also difference it. Plot both and check which one looks stable around a constant mean.
5. Write one sentence describing the trend with a number such as average growth per month.

### 12.3 Production-ready approach

A production-ready approach computes trend features only from past data. It refits the trend on a schedule as new data arrives and adds the trend back to the model's residual forecast. It also alerts when recent values drift far from the fitted trend which often signals a real change in the business.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is using a centred moving average or a trend fitted on the full dataset as a feature. Both use future values. The model looks great in testing and then fails in production where the future is not available.

### 13.2 Debugging techniques

If a model's errors keep growing in one direction over the forecast horizon then plot the residuals against time. A sloping residual plot means the trend was not captured. A forecast that flattens out at the training maximum usually means a tree model is being asked to extrapolate.

### 13.3 Monitoring

Track the fitted slope over rolling windows in production. A sudden change in slope is a changepoint and is a signal to refit or investigate.

### 13.4 Logging

Log the fitted trend parameters (slope and intercept and window size) with each model version so that you can explain later why forecasts shifted.

### 13.5 Security

Trend extraction has no special security concerns. Treat the input data with the same access controls as any other business data.

### 13.6 Cost optimization

Moving averages and line fits cost almost nothing to compute. Spend the effort on choosing the right method rather than on compute.

---

## 14. Summary

### 14.1 Key takeaways

- Trend is the long-term direction of a time series and is the most common cause of non-stationarity.
- Moving averages smooth noise. Line fits give a slope. Differencing removes a trend without estimating it.
- Deterministic trends are removed by subtracting a fitted line. Stochastic trends are removed by differencing.
- Tree based models cannot extrapolate a trend so detrend first or pair them with a trend model.

### 14.2 Important points to remember

- Choose a moving average window that covers one full seasonal cycle.
- Never use a centred window or a full-data fit as a feature for live forecasting.
- Fit on the log scale when growth is a percentage rather than a fixed amount.

### 14.3 Quick revision

Trend is the slow long-term direction of a series. Find it with a moving average. Measure it with a line fit. Remove it by subtraction or differencing before modelling. The next lesson covers seasonality. That is the repeating pattern that often sits on top of a trend.

