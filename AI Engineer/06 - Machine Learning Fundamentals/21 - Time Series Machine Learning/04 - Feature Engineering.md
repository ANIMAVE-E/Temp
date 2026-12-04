# Feature Engineering

*AI Engineer › Machine Learning Fundamentals › Time Series Machine Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/feature-engineering

The previous two lessons covered trend and seasonality conceptually. This lesson turns that understanding into practice covering the general toolbox of feature engineering techniques used to prepare time series data for standard machine learning models.

![A raw time series derived into lag rolling and date based features ready for a model](../images/feature-engineering/1785842476545-208973811.png)

*This is exactly what feature engineering for time series looks like: turning a raw sequence into features a model can actually use.*

---

## 1. Introduction

### 1.1 What is it?

Time series feature engineering turns a date column and a history of past values into ordinary numeric columns. Once that is done any tabular model such as linear regression or gradient boosting can forecast the series. Each row becomes one point in time. Its features describe what was known before that moment. Its target is the value you want to predict.

### 1.2 Why does it exist?

Most machine learning models treat rows as independent and unordered. They have no idea that Tuesday comes after Monday or that yesterday's sales say a lot about today's. Feature engineering puts that information into the columns. The trend and seasonality from the previous two lessons become lag values and rolling averages and calendar flags that the model can read directly.

### 1.3 Why should you learn it?

In forecasting competitions and in industry gradient boosting on well designed lag and calendar features is one of the strongest general approaches. The M5 retail forecasting competition in 2020 was won by LightGBM models built on exactly these kinds of features. Good features often matter more than the choice of model. Bad features can also silently leak the future and make a useless model look excellent.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Knowing that today is a Monday or the first day of the month or a public holiday can change sales a lot. Salary day lifts spending. Festivals lift it even more. A raw date column does not tell a model any of this. Feature engineering translates that timestamp into flags and numbers the model can actually use.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A forecasting team wants to use a standard well-understood regression model on their time series data rather than a specialized time series algorithm but needs the right features to make that work well.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without proper time series feature engineering a standard machine learning model would have no way to recognize patterns tied to the calendar past values or recent trends.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Calendar features | Features read directly from the date such as day of week or month or a holiday flag |
| Lag features | Past values of the target such as sales 7 days ago used as inputs |
| Rolling features | Statistics over a recent window of past values such as the mean or standard deviation of the last 7 days |
| Cyclical encoding | Turning a repeating number such as day of week into sine and cosine values so that Sunday sits next to Monday |
| Forecast horizon | How far ahead you predict. A 7 day ahead forecast cannot use any value from the next 6 days |
| Leakage | A feature that uses information that would not be available at prediction time |

### 3.2 Fundamental principles

Every feature must be computable at the moment the forecast is made. This one rule drives everything else. If you forecast tomorrow then yesterday's sales (lag 1) is allowed. If you forecast 7 days ahead then the most recent value you will actually have is 7 days old. So the smallest usable lag is 7 and every rolling window must also end at least 7 days back. Calendar features are always safe because the future calendar is known.

![Calendar features like day of week month and holiday lag features using past values as inputs rolling features using recent averages and trends and turning raw timestamps into something a model can use](../images/feature-engineering/1785753293023-302633233.png)

*These three broad categories cover most of what is needed to make time series data usable by standard models.*

### 3.3 Important components

- Calendar features such as day of week and month and holiday or salary day flags.
- Lag features at the seasonal periods found in the previous lesson such as lag 7 and lag 364 for daily data.
- Rolling features such as the mean and standard deviation and min and max over past windows.
- Trend features such as a time index or a long rolling mean used as a baseline level.
- External features known in advance such as planned promotions or prices.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Fix the forecast horizon first. It decides which lags are allowed.
> - Extract calendar features like day of week and month and holiday flags from the timestamp.
> - Create lag features at the seasonal periods and at the horizon.
> - Create rolling features from values shifted by at least the horizon.
> - Drop or fill the rows with missing values at the start of the series.
> - Train a tabular model and validate it with a time based split.

### 4.2 Internal processing

Each feature is just a new column. shift(k) moves the series down by k rows so each row sees the value from k steps earlier. rolling(w) then summarises w consecutive rows. The order matters. series.rolling(3).mean() includes the current row which is the value you are trying to predict. series.shift(1).rolling(3).mean() uses only the three previous rows and is safe.

### 4.3 Data flow

Raw timestamps and past target values flow through calendar extraction and shifting and windowing. The output is a wide table with one row per time step. The first few rows have missing values because there is no history yet. Those rows are dropped and the rest go to the model.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The overall pipeline starts with a raw timestamp column extracts and engineers time-aware features from it and feeds the result into a standard regression model just like any other tabular machine learning problem.

![A raw timestamp column being extracted and engineered into time-aware features then fed into a standard regression model](../images/feature-engineering/1785753294560-768264096.png)

*This pipeline is exactly what lets ordinary machine learning models tackle what looks like a specialized time series problem.*

### 5.2 Component interaction

- The trend lesson explains why a tree model needs a level feature or a detrended target. The seasonality lesson tells you which lags to create.
- It builds on the general feature engineering and date features lessons in Module 4 but adds the strict rule about using only past data.
- The next lesson on time based validation shows how to test these features honestly so that leakage shows up before production.

### 5.3 Scalability considerations

Lag and rolling features are cheap for one series. For thousands of series (one per product per store) compute them with groupby("item_id") so that one item's history never leaks into another item's lags. Many lags and windows can make the table very wide so start with a small set at the known periods.

### 5.4 Where it fits in production

In production the same feature code must run in two places. It runs once on history to build training data and again every day on the latest data to build the row for the next prediction. Any difference between the two paths causes training and serving skew.

---

## 6. Examples

### 6.1 Beginner example

Build calendar features for one week. The sine and cosine pair places Sunday (6) right next to Monday (0) which a plain number cannot do. The holiday list stands for your own festival calendar.

```python
import numpy as np
import pandas as pd

dates = pd.date_range("2026-10-15", periods=7, freq="D")
df = pd.DataFrame({"date": dates})

holidays = pd.to_datetime(["2026-10-20"])

df["day_of_week"] = df["date"].dt.day_of_week
df["is_weekend"] = (df["day_of_week"] >= 5).astype(int)
df["is_holiday"] = df["date"].isin(holidays).astype(int)
df["dow_sin"] = np.sin(2 * np.pi * df["day_of_week"] / 7).round(2)
df["dow_cos"] = np.cos(2 * np.pi * df["day_of_week"] / 7).round(2)

print(df)
```

```text
        date  day_of_week  is_weekend  is_holiday  dow_sin  dow_cos
0 2026-10-15            3           0           0     0.43    -0.90
1 2026-10-16            4           0           0    -0.43    -0.90
2 2026-10-17            5           1           0    -0.97    -0.22
3 2026-10-18            6           1           0    -0.78     0.62
4 2026-10-19            0           0           0     0.00     1.00
5 2026-10-20            1           0           1     0.78     0.62
6 2026-10-21            2           0           0     0.97    -0.22
```

Tree models handle day_of_week as a plain number well. Linear models and neural networks benefit more from the sine and cosine form.

### 6.2 Intermediate example

Forecast daily sales 7 days ahead. Every lag and rolling window starts at least 7 days back. The model predicts the gap between sales and a 28 day rolling level so that the trend lesson's extrapolation problem does not bite. It is compared with the seasonal naive baseline from the previous lesson.

```python
import numpy as np
import pandas as pd
from sklearn.ensemble import HistGradientBoostingRegressor
from sklearn.metrics import mean_absolute_error

rng = np.random.default_rng(0)
dates = pd.date_range("2024-01-01", periods=730, freq="D")
t = np.arange(730)
weekly = np.array([0, -10, -12, -8, 5, 30, 35])[dates.day_of_week]
yearly = 20 * np.sin(2 * np.pi * dates.day_of_year / 365.25)
sales = 300 + 0.1 * t + weekly + yearly + rng.normal(0, 10, 730)
df = pd.DataFrame({"sales": sales}, index=dates)

df["day_of_week"] = df.index.day_of_week
df["month"] = df.index.month
df["lag_7"] = df["sales"].shift(7)
df["lag_14"] = df["sales"].shift(14)
df["roll_mean_7"] = df["sales"].shift(7).rolling(7).mean()
df["roll_mean_28"] = df["sales"].shift(7).rolling(28).mean()
df = df.dropna()

features = ["day_of_week", "month", "lag_7", "lag_14", "roll_mean_7", "roll_mean_28"]
train = df[df.index < "2025-10-01"]
test = df[df.index >= "2025-10-01"]

model = HistGradientBoostingRegressor(random_state=0)
model.fit(train[features], train["sales"] - train["roll_mean_28"])
pred = model.predict(test[features]) + test["roll_mean_28"]

print(f"Rows train/test: {len(train)}/{len(test)}")
print(f"MAE seasonal naive (lag_7): {mean_absolute_error(test['sales'], test['lag_7']):.1f}")
print(f"MAE gradient boosting:      {mean_absolute_error(test['sales'], pred):.1f}")
```

```text
Rows train/test: 605/91
MAE seasonal naive (lag_7): 10.5
MAE gradient boosting:      8.7
```

The model beats copying last week by about 17 percent. Training on raw sales instead of the gap to roll_mean_28 makes it worse than the baseline here because the trees cannot reach the higher sales levels of the test period.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Leakage is the most expensive mistake in time series features. The code below uses pure random noise which cannot be predicted at all. A rolling mean that includes today's value still looks useful because it contains part of the answer. The safe version shows the honest picture.

```python
import numpy as np
import pandas as pd
from sklearn.ensemble import HistGradientBoostingRegressor
from sklearn.metrics import mean_absolute_error

rng = np.random.default_rng(1)
sales = pd.Series(200 + rng.normal(0, 20, 600)).rename("sales")
df = sales.to_frame()

df["leaky_mean_3"] = df["sales"].rolling(3).mean()
df["safe_mean_3"] = df["sales"].shift(1).rolling(3).mean()
df = df.dropna()
train, test = df.iloc[:450], df.iloc[450:]

for col in ["leaky_mean_3", "safe_mean_3"]:
    model = HistGradientBoostingRegressor(random_state=0)
    model.fit(train[[col]], train["sales"])
    mae = mean_absolute_error(test["sales"], model.predict(test[[col]]))
    print(f"{col:<13} test MAE: {mae:.1f}")
```

```text
leaky_mean_3  test MAE: 13.8
safe_mean_3   test MAE: 18.6
```

The leaky feature cuts the error by about a quarter on data that has no signal at all. In production today's value is not known yet so that gain disappears. Many forecasting projects that look great in a notebook fail for exactly this reason.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that builds calendar and lag and rolling features for a short daily series. The rolling mean is shifted first so that it only uses past days.

```python
import pandas as pd

dates = pd.date_range(start="2024-01-01", periods=10, freq="D")
data = pd.DataFrame({"date": dates, "sales": [100, 110, 105, 120, 130, 128, 140, 150, 148, 160]})

data["day_of_week"] = data["date"].dt.day_of_week
data["month"] = data["date"].dt.month
data["lag_1"] = data["sales"].shift(1)
data["rolling_mean_3"] = data["sales"].shift(1).rolling(window=3).mean().round(2)

print(data)
```

```text
        date  sales  day_of_week  month  lag_1  rolling_mean_3
0 2024-01-01    100            0      1    NaN             NaN
1 2024-01-02    110            1      1  100.0             NaN
2 2024-01-03    105            2      1  110.0             NaN
3 2024-01-04    120            3      1  105.0          105.00
4 2024-01-05    130            4      1  120.0          111.67
5 2024-01-06    128            5      1  130.0          118.33
6 2024-01-07    140            6      1  128.0          126.00
7 2024-01-08    150            0      1  140.0          132.67
8 2024-01-09    148            1      1  150.0          139.33
9 2024-01-10    160            2      1  148.0          146.00
```

### 7.2 Code explanation

- dt.day_of_week (0 is Monday) and dt.month extract calendar features from the date column. pandas 3 deprecates the older dt.dayofweek name.
- shift(1) creates lag_1 so each row sees yesterday's sales.
- shift(1).rolling(window=3).mean() averages the three days before the current row. On 4 January it averages 100 and 110 and 105 to get 105.
- The first rows have NaN because there is not enough history yet. Drop them before training.

### 7.3 Best coding practices

- Always shift before you roll so that no rolling feature includes the current target.
- Match the smallest lag to the forecast horizon.
- Use groupby on the series id before shift and rolling when the data holds many series.
- Validate with the time series split from Module 18 or the time based validation in the next lesson. Never use shuffled k-fold.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas: shift and rolling and the dt accessor for nearly all hand built features.
- scikit-learn: HistGradientBoostingRegressor and TimeSeriesSplit.
- LightGBM and XGBoost: the usual models on top of these features.
- tsfresh: automatically generates hundreds of statistical features from windows of a series.
- Nixtla mlforecast and sktime: build lag and rolling features and handle recursive forecasting for many series.

### 8.2 Frameworks

Libraries such as mlforecast take a model and a list of lags and window functions and handle the shifting and the multi step forecasting loop for you. Classical statistical models such as ARIMA do not need these features because they model the lags internally.

### 8.3 Tools

Feature stores such as Feast can serve point in time correct features so that training rows only see values that existed at that timestamp. This is the production version of the shift before roll rule.

### 8.4 When to use each

Hand built pandas features are best for a clear and explainable model. Use tsfresh when you want to explore many candidate features quickly and then select a few. Use mlforecast or sktime when you have many series and need multi step forecasts without writing the loop yourself.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Lets well understood tabular models forecast time series.
- Turns trend and seasonality into concrete model inputs.
- Easy to add external drivers such as price or promotions or weather.
- Works across thousands of related series with one global model.

### 9.2 Drawbacks

- Lag and rolling features create missing values at the start of the series.
- Very easy to leak future information by mistake.
- Longer horizons force longer lags which carry less recent information.
- Tree models still cannot extrapolate so the trend needs separate handling.

### 9.3 Trade-offs

Short lags carry the most recent information but limit how far ahead you can forecast. Longer lags allow longer horizons but react slowly. One option is a separate model per horizon (direct strategy). Another is one model that feeds its own predictions back in as lags (recursive strategy) which is simpler but lets errors pile up.

### 9.4 Common mistakes

- Rolling windows that include the current row.
- Using lag 1 for a forecast that is made 7 days in advance.
- Computing lags across series without groupby so one product's history leaks into the next product.
- Filling missing values with the column mean computed on the full dataset including the test period.

---

## 10. Best Practices

### 10.1 Industry standards

Start with calendar features plus lags at the horizon and the seasonal period plus a few rolling means. Compare against the seasonal naive baseline before adding anything fancier.

### 10.2 Optimization techniques

Use the feature selection methods from Module 8 and the explainability tools from the next module (such as permutation importance) to drop features that do not help on the validation period.

### 10.3 Performance recommendations

Always validate with a time based split and never with shuffled k-fold. Shuffling lets the model train on rows from after the rows it is tested on.

---

## 11. Real Company Usage

### 11.1 Walmart M5 competition

The M5 competition in 2020 asked teams to forecast daily sales for 30490 Walmart product and store series. The winning solution and most of the top ones used LightGBM with lag and rolling and calendar and price features. It is the best public evidence for this approach on retail data.

### 11.2 Open source forecasting tools

Nixtla's mlforecast and sktime both wrap the lag and rolling feature pattern into reusable pipelines. Their documentation shows the same shift before roll logic used in this lesson.

### 11.3 Feature stores

Open source feature stores such as Feast support point in time joins. They exist largely because time based leakage is so easy to introduce by hand.

### 11.4 Production architecture

Production forecasting pipelines commonly include a feature stage that builds calendar and lag and rolling features from the same code for both training and daily prediction. The output goes to a gradient boosting model and is compared with a seasonal naive baseline.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Engineer a full set of calendar and lag and rolling features for a daily sales dataset and use them to train a gradient boosting model that forecasts 7 days ahead.

### 12.2 Step-by-step implementation

1. Load a daily sales dataset with a date column and set it as the index.
2. Add calendar features and a holiday flag.
3. Add lag 7 and lag 14 and rolling means of values shifted by 7.
4. Drop the rows with missing values created by these features.
5. Train on the earlier period and test on the final months. Report the error next to the seasonal naive baseline.

### 12.3 Production-ready approach

A production-ready approach keeps the feature code in one tested function that both training and serving call. It stores the history needed for the longest lag and checks that every feature at prediction time uses only data that has actually arrived.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common and serious bug is a feature that uses future information. The typical culprits are a rolling window without a shift. Others are a lag smaller than the horizon and a mean fill computed on the full dataset. Validation scores look great and production scores collapse.

### 13.2 Debugging techniques

If validation looks too good then recompute each feature for one row by hand and check that every input date is earlier than the forecast date. Dropping features one at a time and watching the score also exposes a leaky feature quickly.

### 13.3 Monitoring

Monitor feature distributions in production. A sudden jump in lag or rolling values often means a data pipeline problem such as late arriving data rather than a real change in demand.

### 13.4 Logging

Log the feature list and window sizes and horizon with every model version so that training and serving stay consistent.

### 13.5 Security

There are no special security concerns unique to time series features beyond standard data access controls.

### 13.6 Cost optimization

Keep only the features that improve the validation score. Every extra lag means more history to store and more columns to compute for each prediction.

---

## 14. Summary

### 14.1 Key takeaways

- Time series features turn dates and past values into columns a tabular model can use.
- Calendar and lag and rolling features are the core toolkit.
- Every feature must be computable at prediction time. Shift before you roll and match lags to the horizon.

### 14.2 Important points to remember

- Validate with a time based split and never shuffled k-fold.
- Use groupby when the data has many series.
- Always compare with the seasonal naive baseline.

### 14.3 Quick revision

Feature engineering turns a time series into calendar and lag and rolling columns that standard models can use. The golden rule is that every feature must use only data available at prediction time. The next lesson covers time based validation which is how you check that rule and measure forecasts honestly.

