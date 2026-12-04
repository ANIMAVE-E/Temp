# Stationarity

*AI Engineer › Machine Learning Fundamentals › Time Series Machine Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/stationarity

The previous module covered probability-based models. This module turns to time-ordered data and how to use machine learning on it. It starts with Stationarity a property that classical forecasting models depend on and that also affects how ML models generalise to the future.

![A series with stable mean and variance called stationary compared with one whose mean or variance drifts over time](../images/stationarity/1785842471677-326788875.png)

*This is exactly what stationarity means: a series whose statistical properties stay consistent over time rather than drifting.*

---

## 1. Introduction

### 1.1 What is it?

Stationarity describes a time series whose statistical properties like its average value and spread stay roughly stable over time rather than drifting.

In practice people mean weak stationarity. It has three conditions. The mean is constant over time. The variance is constant over time. The covariance between two values depends only on how far apart they are (the lag) and not on when they occur. So the relationship between this week and last week looks the same in 2023 as in 2026.

### 1.2 Why does it exist?

Many time series models assume the patterns they learn from the past will hold in the future. That is only safe when the series is stationary. Stationarity gives a precise way to check that assumption and differencing and log transforms give ways to fix it when it fails.

### 1.3 Why should you learn it?

Checking stationarity is one of the first steps in a time series project. It decides whether ARIMA style models need differencing and whether an ML model should predict the raw value or the change from the last value. Tree based models such as Random Forest and gradient boosting cannot predict values outside the range they saw in training so a series that keeps growing hurts them badly.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A river's water level that fluctuates around a stable average all year is roughly stationary. A company's revenue growing year after year is not stationary because its average keeps shifting upward. The month on month growth rate of that revenue might be stationary though.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A forecasting team wants to know whether their sales data behaves consistently over time or is steadily drifting since this directly determines which modeling techniques will actually work reliably.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without checking stationarity first a team might apply a model that assumes stable behavior to genuinely drifting data producing unreliable or misleading forecasts.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Stationary series | A time series whose mean variance and lag relationships stay stable over time |
| Lag | How many time steps apart two values are |
| Differencing | Replacing each value with its change from the previous value: y(t) − y(t − 1) |
| Seasonal differencing | Subtracting the value one season ago such as y(t) − y(t − 12) for monthly data |
| Unit root | The property of a random walk that makes shocks permanent. It is what the ADF test looks for |
| ADF test | Augmented Dickey-Fuller test. Null hypothesis: the series has a unit root (not stationary) |
| KPSS test | Kwiatkowski Phillips Schmidt Shin test. Null hypothesis: the series is stationary |

### 3.2 Fundamental principles

A stationary series keeps returning to the same average with the same spread. Non-stationarity comes in a few common forms: a trend (the mean drifts) seasonality (the mean depends on the time of year) changing variance (swings grow as the level grows) and random walks (each value is the previous value plus a random step so shocks never fade).

![A stationary series with mean and spread staying stable over time a non-stationary series with mean or spread drifting over time and most time series models assuming stationarity](../images/stationarity/1785753048533-616925211.png)

*This distinction between stable and drifting behavior determines which modeling techniques will actually work reliably.*

### 3.3 Important components

- Stable mean with no trend or seasonal pattern.
- Stable variance so the size of swings does not grow or shrink over time.
- Stable autocorrelation meaning the link between values a given lag apart does not change over time.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Plot the series and its rolling mean and rolling standard deviation and look for drift or growing swings.
> - Run the ADF test and the KPSS test.
> - If the variance grows with the level take logs. If the mean drifts apply differencing. If there is a yearly pattern apply seasonal differencing.
> - Re-test the transformed series and stop at the smallest transformation that works.

### 4.2 Internal processing

The ADF test fits a regression of the change Δy(t) on the previous level y(t − 1) plus a few lagged changes. If the coefficient on y(t − 1) is clearly negative the series is pulled back toward its mean and the test rejects the unit root. So a small ADF p-value (below 0.05) suggests stationarity. KPSS works the other way round. A small KPSS p-value suggests non-stationarity. Using both gives a more reliable answer than either one alone.

### 4.3 Data flow

Raw values flow through optional transformations (log then differencing) and into the tests. The chosen transformation is saved with the model. At prediction time the model forecasts in the transformed space and the forecast is converted back. For example add the predicted change to the last known value then exponentiate if logs were taken.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Checking stationarity starts with a visual look for obvious drift followed by a formal statistical test like the Augmented Dickey-Fuller test and finishes with differencing the data if it turns out not to be stationary.

![Plotting the series and looking for obvious drift running a statistical test like Augmented Dickey-Fuller and differencing the data if it is not stationary](../images/stationarity/1785753049889-655633320.png)

*This three-step process is the standard workflow for handling stationarity in any time series project.*

### 5.2 Component interaction

- Stationarity affects validation too. TimeSeriesSplit from Module 18 trains on the past and tests on the future so a drifting series shows up as poor scores on later folds.
- Trend covered next is one of the most common causes of non-stationarity. Seasonality follows it.
- Feature engineering later in this module builds lag and rolling features. They work best when the target is stationary or has been differenced.

### 5.3 Scalability considerations

Stationarity tests are cheap even on long series. With thousands of series (one per product or store) run the tests in a batch job and store the chosen transformation for each series.

### 5.4 Where it fits in production

Stationarity is commonly checked as an automated first step in production time series pipelines before selecting or retraining a forecasting model.

---

## 6. Examples

### 6.1 Beginner example

Generate a year of daily noise around a fixed mean and a random walk and test both. Then difference the random walk once.

```python
import warnings
import numpy as np
import pandas as pd
from statsmodels.tsa.stattools import adfuller, kpss
from statsmodels.tools.sm_exceptions import InterpolationWarning

warnings.simplefilter("ignore", InterpolationWarning)

rng = np.random.default_rng(42)
days = pd.date_range("2025-01-01", periods=365, freq="D")
noise = pd.Series(50 + rng.normal(0, 5, size=365), index=days)
random_walk = pd.Series(500 + rng.normal(0, 5, size=365).cumsum(), index=days)

def check(name, series):
    adf_p = adfuller(series, autolag="AIC", result_object=True).pvalue
    kpss_p = kpss(series, regression="c", nlags="auto", result_object=True).pvalue
    verdict = "stationary" if adf_p < 0.05 and kpss_p > 0.05 else "NOT stationary"
    print(f"{name:<20} ADF p = {adf_p:.3f}   KPSS p = {kpss_p:.3f}   -> {verdict}")

check("Daily noise", noise)
check("Random walk", random_walk)
check("Random walk diff(1)", random_walk.diff().dropna())
```

```text
Daily noise          ADF p = 0.000   KPSS p = 0.100   -> stationary
Random walk          ADF p = 0.966   KPSS p = 0.010   -> NOT stationary
Random walk diff(1)  ADF p = 0.000   KPSS p = 0.100   -> stationary
```

KPSS reports p-values from a lookup table so 0.100 means 0.1 or higher and 0.010 means 0.01 or lower. The InterpolationWarning it raises at these limits is silenced on purpose. One difference turns a random walk into plain noise because each step was random.

### 6.2 Intermediate example

When sales grow by a percentage each month the swings grow too. Differencing alone fixes the mean but not the variance. Taking logs first turns percentage growth into a constant step and then differencing removes it. The code compares the first two years with the last two.

```python
import numpy as np
import pandas as pd

rng = np.random.default_rng(7)
months = pd.date_range("2021-01-01", periods=48, freq="MS")
sales = pd.Series(100 * 1.04 ** np.arange(48) * rng.lognormal(0, 0.05, size=48), index=months)

def summary(name, series):
    first, second = series.iloc[:24], series.iloc[24:]
    print(f"{name:<18} mean {first.mean():8.2f} -> {second.mean():8.2f}   std {first.std():6.2f} -> {second.std():6.2f}")

summary("Raw sales", sales)
summary("diff(1)", sales.diff().dropna())
summary("log then diff(1)", np.log(sales).diff().dropna())
```

```text
Raw sales          mean   159.22 ->   413.56   std  42.08 -> 120.62
diff(1)            mean     6.60 ->    16.40   std   9.54 ->  32.62
log then diff(1)   mean     0.04 ->     0.04   std   0.05 ->   0.07
```

After log and difference the mean is the same in both halves (about 4 percent growth per month) and the spread is much closer. A log difference is approximately the percentage change.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Stock prices are the textbook non-stationary series. They behave much like a random walk. Daily returns (log price differences) are much closer to stationary which is why financial models are built on returns rather than prices.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example on eight years of synthetic monthly sales with a random walk level a trend and a yearly cycle. It runs ADF and KPSS on the raw series after one difference and after a seasonal plus regular difference. It also measures how much the average differs between calendar months.

```python
import warnings
import numpy as np
import pandas as pd
from statsmodels.tsa.stattools import adfuller, kpss
from statsmodels.tools.sm_exceptions import InterpolationWarning

warnings.simplefilter("ignore", InterpolationWarning)

rng = np.random.default_rng(0)
months = pd.date_range("2018-01-01", periods=96, freq="MS")
t = np.arange(96)
level = 200 + rng.normal(0, 4, size=96).cumsum()
seasonal = 25 * np.sin(2 * np.pi * t / 12)
sales = pd.Series(level + 1.5 * t + seasonal + rng.normal(0, 5, size=96), index=months, name="sales")

def report(name, series):
    series = series.dropna()
    adf = adfuller(series, autolag="AIC", result_object=True)
    kp = kpss(series, regression="c", nlags="auto", result_object=True)
    by_month = series.groupby(series.index.month).mean()
    spread = by_month.max() - by_month.min()
    print(f"{name:<22} ADF p = {adf.pvalue:.3f}  KPSS p = {kp.pvalue:.3f}  spread of monthly means = {spread:6.1f}")

report("Monthly sales", sales)
report("diff(1)", sales.diff())
report("diff(12) then diff(1)", sales.diff(12).diff())
```

```text
Monthly sales          ADF p = 0.988  KPSS p = 0.010  spread of monthly means =   34.9
diff(1)                ADF p = 0.000  KPSS p = 0.100  spread of monthly means =   29.1
diff(12) then diff(1)  ADF p = 0.000  KPSS p = 0.100  spread of monthly means =    5.1
```

### 7.2 Code explanation

- adfuller and kpss come from statsmodels.tsa.stattools. result_object=True (statsmodels 0.15 and later) returns a result with .statistic and .pvalue. Older versions return a tuple where index 1 is the p-value.
- autolag="AIC" lets ADF choose how many lagged changes to include.
- kpss with regression="c" tests stationarity around a constant. Use regression="ct" to test stationarity around a straight line trend.
- diff() takes the regular difference and diff(12) the seasonal difference for monthly data.
- Both tests pass after one difference but the monthly means still differ by about 29. The yearly cycle is still there. Unit root tests do not detect deterministic seasonality so always look at plots or seasonal averages too.

### 7.3 Best coding practices

- Check stationarity before fitting models that assume it such as ARIMA.
- Run ADF and KPSS together and look at a plot because each test can miss what the other catches.
- Save the transformation with the model so forecasts can be converted back to the original scale.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- statsmodels providing adfuller kpss plot_acf and ARIMA models.
- pandas providing diff rolling and pct_change for transformations and rolling checks.
- pmdarima providing ndiffs and nsdiffs to estimate how many regular and seasonal differences are needed.

### 8.2 Frameworks

Classical forecasting libraries such as statsmodels ARIMA and pmdarima's auto_arima choose the amount of differencing from these tests. Libraries such as Prophet model trend and seasonality directly so they do not need a stationary input.

### 8.3 Tools

Autocorrelation (ACF) plots help as well. The ACF of a non-stationary series decays very slowly while the ACF of a stationary one drops off quickly.

### 8.4 When to use each

Check and fix stationarity before classical models such as ARIMA. For ML models such as gradient boosting you do not need a formally stationary series. You do need features and a target whose behaviour in the future resembles the training data. Predicting the change or the percentage change instead of the raw level is often enough.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Ensures the data meets the assumptions many time series models depend on.
- Straightforward to check using well-established statistical tests.

### 9.2 Drawbacks

- Differencing makes predictions harder to interpret directly and errors accumulate when converting back to levels.
- Tests have low power on short series and can give borderline results.
- Unit root tests miss some kinds of non-stationarity such as deterministic seasonality or a sudden level shift.

### 9.3 Trade-offs

Ensuring stationarity makes many classical models more reliable. But it trades away some of the original data's direct interpretability once differencing is applied.

### 9.4 Common mistakes

- Skipping the stationarity check and applying a model that assumes it anyway.
- Over-differencing which adds extra noise and a strong negative correlation between neighbouring values.
- Misreading the tests: a small ADF p-value means stationary while a small KPSS p-value means not stationary.

---

## 10. Best Practices

### 10.1 Industry standards

Always check stationarity as one of the very first steps in any time series project.

### 10.2 Optimization techniques

Apply the minimum transformation needed. Usually that is at most one regular difference and one seasonal difference. Re-test after each step instead of differencing repeatedly.

### 10.3 Performance recommendations

Combine visual inspection with a formal statistical test since relying on either alone can be misleading.

---

## 11. Real Company Usage

### 11.1 Box-Jenkins ARIMA

Box and Jenkins' 1970 book Time Series Analysis: Forecasting and Control made differencing to stationarity the first step of ARIMA modelling. The d in ARIMA(p, d, q) is the number of differences.

### 11.2 Automatic ARIMA

Rob Hyndman's auto.arima in the R forecast package and its Python port pmdarima use unit root tests (KPSS by default) to choose the number of differences automatically for each series.

### 11.3 Meta Prophet

Meta's open source Prophet library takes a different route. It models trend seasonality and holidays as explicit components so the input does not need to be stationary.

### 11.4 Nobel Prize in Economics

Clive Granger shared the 2003 Nobel Prize in Economics for methods to analyse non-stationary economic time series with common trends (cointegration). Robert Engle the co-laureate was recognised for time varying volatility.

### 11.5 Production architecture

Production forecasting pipelines commonly run an automated stationarity check before selecting or retraining a time series model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Check a real sales dataset for stationarity and apply differencing if needed before further analysis.

### 12.2 Step-by-step implementation

1. Load a time series dataset like monthly sales figures.
2. Plot the series and visually check for obvious drift.
3. Run the Augmented Dickey-Fuller test to formally check stationarity.
4. Apply differencing if needed and confirm the result is now stationary.

### 12.3 Production-ready approach

A production-ready approach automates the stationarity check and differencing step as part of every time series pipeline run.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is reading the ADF p-value the wrong way round and calling a series with p = 0.9 stationary. Another is applying a classical time series model to a clearly trending series without differencing it.

### 13.2 Debugging techniques

If a forecasting model works well on early validation folds but badly on later ones check whether the series has drifted. Plot the rolling mean and standard deviation and compare the training and validation periods.

### 13.3 Monitoring

Periodically re-check stationarity in production since a series that was once stationary can start drifting as underlying conditions change.

### 13.4 Logging

Log stationarity test results alongside model performance metrics to help diagnose future issues.

### 13.5 Security

Stationarity checks add no security risk. Sales and financial series are commercially sensitive so keep the usual access controls on them.

### 13.6 Cost optimization

Stationarity tests are computationally cheap adding negligible cost to any time series pipeline.

---

## 14. Summary

### 14.1 Key takeaways

- A stationary series has a constant mean constant variance and lag relationships that do not change over time.
- ADF tests for a unit root (small p means stationary) and KPSS tests for stationarity (small p means not stationary).
- Logs fix growing variance. Differencing fixes trends and random walks. Seasonal differencing fixes yearly patterns.

### 14.2 Important points to remember

- Always check stationarity before applying classical time series models.
- Combine plots with both ADF and KPSS.
- Apply only as much transformation as is needed and save it with the model.

### 14.3 Quick revision

Stationarity checks whether a time series' statistical properties stay stable over time a foundational assumption behind many forecasting models. The next lesson covers trend one of the most common causes of non-stationarity in real-world data.

