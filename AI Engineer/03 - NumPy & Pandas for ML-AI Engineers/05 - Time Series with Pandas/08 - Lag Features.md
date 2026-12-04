# Lag Features

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Time Series with Pandas* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/lag-features

The previous lesson Shifting showed the mechanic: `shift(1)` slides every value down one row so each row can see the value before it. This lesson turns that mechanic into one of the most useful habits in time series machine learning. A lag feature is a shifted column that you hand to a model as an input. Using a series' own past to predict its future sounds obvious but doing it without leaking the future into training is where most beginners slip. That is what this lesson is really about.

![Values from earlier time steps used as input features to predict the current value](../images/lag-features/1785842478074-701104525.png)

*This is exactly what lag features are: past values reused as inputs for predicting what comes next.*

---

## 1. Introduction

### 1.1 What is it?

A lag feature is the value of a column from an earlier time step placed on the current row. lag_1 of sales on 5 March is the sales figure from 4 March. lag_7 on 5 March is the figure from 26 February. Most often you lag the target itself but you can lag any column that you will know in advance such as last week's price or yesterday's website visits.

### 1.2 Why does it exist?

Standard models like linear regression random forests and gradient boosting look at one row at a time. They have no idea that row 50 comes after row 49. A lag feature copies the relevant history into the row itself so a model that only sees rows can still learn from the past. It turns a forecasting problem into an ordinary table of features and a target.

### 1.3 Why should you learn it?

For many business series such as daily orders footfall or electricity load the last few values and the value from the same day last week carry most of the predictive signal. Getting lags right often matters more than choosing the model. Getting them wrong by peeking at the future gives a model that looks brilliant in testing and fails on day one in production.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A chai stall near an office park in Pune sells roughly the same number of cups each weekday and far fewer on Sunday. If you want to guess tomorrow's sales you would not look at yesterday alone. If tomorrow is Monday yesterday was Sunday which tells you little. You would look at last Monday. That is a lag of 7 days and it is exactly the instinct lag features encode.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A grocery delivery team in Bengaluru must decide each night how much stock to send to each dark store for the next day. Over ordering wastes perishables and under ordering loses sales. Their model needs yesterday's orders last week's orders on the same weekday and a recent average as inputs. Each of those is a lag based feature built with shift.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without lag features a tabular model only sees today's calendar and any other columns you give it. It cannot know that sales have been climbing all week or that last Saturday was huge. Lags give the model memory in a form it can use.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Lag 1 | The value from exactly one time step in the past |
| Lag N | The value from N time steps in the past |
| Seasonal lag | A lag equal to the length of a cycle such as 7 for daily data with a weekly pattern or 12 for monthly data with a yearly pattern |
| Autocorrelation | The correlation between a series and a lagged copy of itself. A value near 1 at lag 7 means this week looks like last week |
| Leakage | Any feature that uses information that would not be available at the moment you make the prediction |
| Forecast horizon | How far ahead you predict. To predict 3 days ahead the smallest usable lag is 3 |

### 3.2 Fundamental principles

Creating a lag feature means calling shift with a positive number of periods on a column that is sorted by time. Positive periods push values down so each row receives an older value. That is the only safe direction for an input feature. shift(-1) pulls tomorrow's value onto today's row which is useful for building a target but leaks the future if you use it as an input.

![The value at today shifting back one step to become lag 1 and shifting back two steps to become lag 2](../images/lag-features/1785753366904-612892718.png)

*This simple shifting operation is the entire mechanism behind creating a lag feature.*

### 3.3 Important components

- The lag amount. It decides how far back the feature looks and it must be at least as large as your forecast horizon.
- The sort order. shift works on row position so the data must be sorted by time and by entity such as store or user before you lag it.
- The entity grouping. With many stores or users in one table use groupby then shift so one store's history never spills into another's.
- The missing values at the start. The first N rows of a lag N column are NaN and need a deliberate decision.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Sort the data by entity and time.
> - Look at the autocorrelation of the target to see which lags carry signal.
> - Create each chosen lag with shift or with groupby then shift for many entities.
> - Build any rolling statistics from the shifted series so they only use past values.
> - Drop or fill the NaN rows created at the start.
> - Split train and test by time never at random.

### 4.2 Internal processing

shift does not look at dates. It moves values by row position exactly as you saw in the Shifting lesson. If a day is missing from your data lag_1 on the next day silently holds the value from two days ago. When gaps are possible either reindex onto a complete date_range first or use shift with freq as shown in that lesson.

### 4.3 Data flow

Raw rows sorted by time go through shift to produce lag columns. Those lag columns optionally feed rolling means built on the shifted series. Rows with NaN are dropped. The remaining table splits by date into a training part and a later test part. At prediction time the same code runs on the latest history to build the feature row for tomorrow.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The diagram below shows the idea in one picture. If yesterday's sales were high today's sales are often high too. Autocorrelation measures how strong that link is at each lag so you can pick lags with evidence rather than by guessing.

![Yesterday sales being high today sales likely being high too and autocorrelation confirming this pattern](../images/lag-features/1785753368303-656516148.png)

*This predictive relationship confirmed statistically through autocorrelation is exactly why lag features tend to be so powerful.*

### 5.2 Component interaction

- Shifting from the previous lesson provides the mechanic. Every lag feature is a shift(n) with n greater than zero.
- Rolling Window and Expanding Window from earlier in this module give summary features. Apply them to series.shift(1) so the current value never sits inside its own feature.
- Date Range and Resampling help you build a complete evenly spaced index first so that lag 1 really means one day.
- groupby from the Data Manipulation module lets you lag each store or user separately in one call.

### 5.3 Scalability considerations

A single shift is a cheap vectorised copy. The cost grows with the number of lags times the number of rows. Ten lags on ten million rows of float64 add about 800 MB of memory. Keep only lags that earn their place and cast lag columns to float32 when precision allows. The next module Performance Optimization goes deeper into keeping operations like this fast.

### 5.4 Where it fits in production

Lag features live in the feature engineering step of a forecasting pipeline. The important production rule is that the code that builds lags for training must be the same code that builds them at prediction time. At prediction time you need enough recent history stored to compute the largest lag. A lag_28 feature means you must keep at least 28 days of data ready for every entity.

---

## 6. Examples

### 6.1 Beginner example

Start with six days of sales and one lag column. Each row now carries yesterday's value next to today's.

```python
import pandas as pd

sales = pd.DataFrame(
    {"sales": [100, 105, 108, 112, 115, 120]},
    index=pd.date_range("2024-03-01", periods=6, freq="D"),
)
sales["lag_1"] = sales["sales"].shift(1)
print(sales)
#             sales  lag_1
# 2024-03-01    100    NaN
# 2024-03-02    105  100.0
# 2024-03-03    108  105.0
# 2024-03-04    112  108.0
# 2024-03-05    115  112.0
# 2024-03-06    120  115.0
```

The first row has no yesterday so lag_1 is NaN. Every other row pairs a value with the one before it which is exactly the table a model needs to learn today from yesterday.

### 6.2 Intermediate example

Which lags should you use? Build a synthetic daily series with a weekly pattern and a slow upward trend then measure autocorrelation at a few lags with Series.autocorr.

```python
import numpy as np
import pandas as pd

rng = np.random.default_rng(42)
days = pd.date_range("2024-01-01", periods=140, freq="D")
weekly_pattern = np.tile([90, 95, 100, 105, 120, 150, 140], 20)
trend = np.linspace(0, 20, 140)
sales = pd.Series(weekly_pattern + trend + rng.normal(0, 5, 140), index=days, name="sales")

for lag in [1, 2, 3, 7, 14]:
    print(lag, round(sales.autocorr(lag=lag), 2))
# 1 0.46
# 2 -0.23
# 3 -0.45
# 7 0.97
# 14 0.97
```

Lag 7 and lag 14 are near 0.97 while lag 1 is only 0.46. Yesterday is a weak guide but the same weekday last week is a strong one. statsmodels gives the whole autocorrelation function in one call and its plot_acf and plot_pacf functions draw it. Its numbers differ a little from autocorr because acf uses the mean and variance of the full series while autocorr computes a fresh Pearson correlation for each pair of overlapping slices. Both tell the same story: lag 7 stands out.

```python
from statsmodels.tsa.stattools import acf

print(acf(sales, nlags=7).round(2))
# [ 1.    0.45 -0.22 -0.42 -0.44 -0.26  0.39  0.9 ]
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Real tables hold many series at once such as every store or every product. A plain shift on the whole table leaks the last day of store A into the first day of store B. Always lag inside groups.

```python
import pandas as pd

df = pd.DataFrame({
    "store": ["A", "A", "A", "B", "B", "B"],
    "date": pd.to_datetime(["2024-03-01", "2024-03-02", "2024-03-03"] * 2),
    "sales": [100, 110, 120, 40, 45, 50],
})
df = df.sort_values(["store", "date"])

df["wrong_lag_1"] = df["sales"].shift(1)
df["lag_1"] = df.groupby("store")["sales"].shift(1)
print(df)
#   store       date  sales  wrong_lag_1  lag_1
# 0     A 2024-03-01    100          NaN    NaN
# 1     A 2024-03-02    110        100.0  100.0
# 2     A 2024-03-03    120        110.0  110.0
# 3     B 2024-03-01     40        120.0    NaN
# 4     B 2024-03-02     45         40.0   40.0
# 5     B 2024-03-03     50         45.0   45.0
```

wrong_lag_1 gives store B's first day a value of 120 which is store A's last day. lag_1 built with groupby correctly leaves it as NaN. The same rule applies to rolling features. Shift first and then roll so the current value never feeds its own feature.

```python
import pandas as pd

df = pd.DataFrame({"sales": [100, 110, 120, 130, 140]},
                  index=pd.date_range("2024-03-01", periods=5, freq="D"))
df["leaky_mean_3"] = df["sales"].rolling(3).mean()
df["safe_mean_3"] = df["sales"].shift(1).rolling(3).mean()
print(df)
#             sales  leaky_mean_3  safe_mean_3
# 2024-03-01    100           NaN          NaN
# 2024-03-02    110           NaN          NaN
# 2024-03-03    120         110.0          NaN
# 2024-03-04    130         120.0        110.0
# 2024-03-05    140         130.0        120.0
```

On 3 March leaky_mean_3 already includes the 120 you are trying to predict. safe_mean_3 only averages 1 to 3 March when it sits on 4 March. Only the safe version can be computed at prediction time.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example. It builds 140 days of seeded synthetic sales with a weekly pattern adds three lags splits by date trains a linear regression and compares it with two simple baselines.

```python
import numpy as np
import pandas as pd
from sklearn.linear_model import LinearRegression
from sklearn.metrics import mean_absolute_error

rng = np.random.default_rng(42)
days = pd.date_range("2024-01-01", periods=140, freq="D")
weekly_pattern = np.tile([90, 95, 100, 105, 120, 150, 140], 20)
trend = np.linspace(0, 20, 140)
data = pd.DataFrame({"sales": weekly_pattern + trend + rng.normal(0, 5, 140)}, index=days)

for lag in [1, 7, 14]:
    data[f"lag_{lag}"] = data["sales"].shift(lag)
data = data.dropna()

train = data.loc[:"2024-04-30"]
test = data.loc["2024-05-01":]
print(len(train), len(test))
# 107 19

features = ["lag_1", "lag_7", "lag_14"]
model = LinearRegression().fit(train[features], train["sales"])
pred = model.predict(test[features])

print("coefficients:", model.coef_.round(2))
print("model MAE:", round(mean_absolute_error(test["sales"], pred), 2))
print("copy yesterday MAE:", round(mean_absolute_error(test["sales"], test["lag_1"]), 2))
print("copy last week MAE:", round(mean_absolute_error(test["sales"], test["lag_7"]), 2))
# coefficients: [0.01 0.46 0.53]
# model MAE: 4.7
# copy yesterday MAE: 16.73
# copy last week MAE: 6.01
```

### 7.2 Code explanation

- The loop creates lag_1 lag_7 and lag_14 with shift. The first 14 rows have at least one NaN so dropna leaves 126 rows.
- train holds every row up to 30 April and test holds 1 to 19 May. Splitting by date keeps the test period strictly in the future of the training period.
- The coefficients show what the model learned. lag_1 gets almost no weight while lag_7 and lag_14 share the load. That matches the autocorrelation in section 6.2.
- copy yesterday and copy last week are naive baselines. The model's MAE of 4.7 beats copying last week at 6.01 and is far better than copying yesterday at 16.73. Always report a baseline. A model that cannot beat copy last week is not adding value.

### 7.3 Best coding practices

- Sort by entity and time before any shift and lag inside groupby when the table holds more than one series.
- Name columns by their lag such as lag_7 so anyone reading the feature list knows exactly what each one is.
- Build rolling features on series.shift(1) not on the raw series.
- Split train and test by date and never with a random shuffle.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas: shift and groupby().shift() are all you need to build lag features by hand.
- statsmodels: acf pacf plot_acf and plot_pacf help you choose lags.
- scikit-learn: any regressor can consume lag columns and TimeSeriesSplit gives date ordered cross validation folds.
- mlforecast from Nixtla and Darts: forecasting libraries that take a lags argument and build the lag columns for you.

### 8.2 Frameworks

Gradient boosting libraries such as LightGBM and XGBoost are the usual partners for lag features in tabular forecasting. They handle many lag and rolling columns well and they tolerate NaN values natively. Deep learning forecasters like DeepAR also feed lagged values of the target into the network.

### 8.3 Tools

The autocorrelation function or ACF shows the correlation at every lag. The partial autocorrelation function or PACF shows the extra correlation at each lag after the shorter lags are accounted for. A sharp spike at lag 7 in the PACF is a strong hint to include lag_7.

### 8.4 When to use each

Use hand built pandas lags when you have one model and a few series and want full control. Reach for a library like mlforecast or Darts when you have thousands of series and want lags rolling features and date splits handled consistently.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Often the most predictive input in a time series problem especially the seasonal lag.
- Cheap to create with one vectorised shift per lag.
- Easy to explain. A business user understands same day last week.

### 9.2 Drawbacks

- Each lag N costs the first N rows of every series as NaN.
- Lags must be at least as long as the forecast horizon so long range forecasts lose the most useful short lags.
- Too many lags add noise and redundant columns that are highly correlated with each other.

### 9.3 Trade-offs

Longer lags capture seasonality but cost more starting rows and need more stored history at prediction time. Short lags react quickly but are useless when you forecast far ahead. Most good feature sets combine one or two short lags with one seasonal lag and a shifted rolling mean.

### 9.4 Common mistakes

- Using shift(-1) or an unshifted rolling mean as an input which puts the target inside its own features.
- Lagging a multi store table without groupby so one store's history bleeds into the next.
- Shuffling rows before the train test split which lets the model train on days that come after the test days.
- Forgetting that a missing date makes lag_1 point two days back.

---

## 10. Best Practices

### 10.1 Industry standards

Pick lags from the data's natural cycles and the ACF. For daily retail data that usually means lag 1 lag 7 and sometimes lag 14 or lag 28. For hourly data lag 24 and lag 168 cover the daily and weekly cycles.

### 10.2 Optimization techniques

Combine a small number of lags with one or two shifted rolling means instead of adding every lag from 1 to 30. A 7 day shifted mean often captures what lags 1 to 7 would add at a fraction of the column count.

### 10.3 Performance recommendations

Evaluate with date ordered folds such as scikit-learn's TimeSeriesSplit and drop any lag whose removal does not hurt the validation score. Fewer columns train faster and are easier to keep in sync between training and production.

---

## 11. Real Company Usage

### 11.1 Amazon DeepAR

Amazon's DeepAR forecasting model described in a 2017 research paper and offered as a built in algorithm in Amazon SageMaker feeds lagged values of the target into a recurrent network. The SageMaker documentation explains that it creates these lag features automatically and chooses the lags from the data's frequency such as values from previous weeks for daily data.

### 11.2 The M5 forecasting competition

The M5 competition hosted on Kaggle in 2020 asked teams to forecast daily unit sales for thousands of Walmart products. Many of the top published solutions used gradient boosted trees on lag features and shifted rolling means of past sales built per product and store which is the same groupby then shift pattern from section 6.3.

### 11.3 Microsoft Azure AutoML

Azure Machine Learning's automated forecasting exposes target lags and target rolling window size as settings. You tell it which lags to create and it builds the lag and rolling features for you before training.

### 11.4 NeuralProphet

NeuralProphet is an open source library inspired by Prophet from Meta. It adds an autoregression component controlled by an n_lags setting. Prophet itself does not use lags but NeuralProphet does because recent values help short range forecasts.

### 11.5 Open source forecasting libraries

Nixtla's mlforecast and the Darts library both take a lags argument in their machine learning model wrappers. They build exactly the columns you built by hand in this lesson across thousands of series at once.

### 11.6 Production architecture

A typical setup stores recent history per entity in a feature store or database. A nightly job reads enough history to cover the largest lag builds the feature row for each store or product and passes it to the trained model. The same feature code runs during training so that lag_7 means the same thing in both places.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a next day sales forecaster for several stores and show how much lag features add over a model that only knows the calendar.

### 12.2 Step-by-step implementation

- Create or load daily sales for at least three stores over six months and sort by store and date.
- Add calendar features such as day_of_week from the DatetimeIndex.
- Add lag_1 lag_7 and a shifted 7 day rolling mean with groupby then shift.
- Drop the NaN rows and split by date with the last four weeks as test.
- Train one model with only calendar features and one with calendar plus lags.
- Compare MAE against the copy last week baseline and explain which lag mattered most.

### 12.3 Production-ready approach

Wrap the feature code in one function that takes raw history and returns the feature table. Call the same function for training and for the nightly prediction run and add a test that checks no feature on a row uses data from that row's date or later.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most damaging bug is leakage through a lag or rolling feature that includes the current or a future value. The second is a lag that crosses entity boundaries because groupby was missing. Both make validation scores look far better than real performance.

### 13.2 Debugging techniques

If a model looks too good check each feature against the target on a few rows by hand. lag_1 on a given date must equal the target on the previous date for the same entity. Also retrain with one feature removed at a time. A single feature that drives almost all the accuracy deserves a careful look for leakage.

### 13.3 Monitoring

Track forecast error against the copy last week baseline over time. If the gap shrinks the patterns your lags captured may have changed for example after a festival season or a new competitor.

### 13.4 Logging

Log the list of lags and rolling windows used by every model version together with the date range of history read. That makes it possible to rebuild the exact feature row behind any past prediction.

### 13.5 Security

Lag features carry the same sensitivity as the raw data they come from. Per user lags of spending or activity are personal data so store and log them under the same access rules as the source table.

### 13.6 Cost optimization

Keep only lags that improve validation error and store only as much history as the largest lag needs. Dropping a lag_365 you do not need can cut the history you must keep online from a year to a month.

---

## 14. Summary

### 14.1 Key takeaways

- A lag feature is a positively shifted column used as a model input.
- Autocorrelation tells you which lags carry signal and seasonal lags such as 7 for daily data are often the strongest.
- Shift first and then roll so rolling features only use the past.

### 14.2 Important points to remember

- Never use shift(-1) or an unshifted rolling value as an input feature.
- Lag inside groupby when a table holds many stores products or users.
- Split train and test by date and always compare with a naive baseline.
- The smallest usable lag equals your forecast horizon.

### 14.3 Quick revision

Lag features give row based models a memory of the past. Choose them from the data's cycles and the ACF build them with shift or groupby then shift keep every feature strictly in the past and judge the model against copy last week. This closes the Time Series with Pandas module. The next lesson Vectorized Operations starts the Performance Optimization module where you will learn to keep feature code like this fast on large tables.

