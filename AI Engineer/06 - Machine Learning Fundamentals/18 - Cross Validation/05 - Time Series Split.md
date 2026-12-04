# Time Series Split

*AI Engineer › Machine Learning Fundamentals › Cross Validation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/time-series-split

The previous lesson covered leave-one-out which treats every row as an independent sample that can be held out on its own. Time Series Split cannot make that assumption. When rows are ordered in time the model must only ever be tested on data that comes after the data it learned from.

![Past data always used to predict future data only so no future information leaks backward](../images/time-series-split/1785842343376-420838272.png)

*This is exactly what time series split does: it respects time order never letting future data influence predictions about the past.*

---

## 1. Introduction

### 1.1 What is it?

Time Series Split creates training and test sets that respect chronological order. In every round the test period comes after the training period. In scikit-learn it is the TimeSeriesSplit class and its default behaviour is an expanding window. Each round trains on everything up to a point and tests on the next block of time.

### 1.2 Why does it exist?

Shuffled k-fold cross validation mixes past and future rows. A model can then learn from March and be tested on February. In production it will never see the future so a shuffled score is too optimistic. Time series split exists to make validation look like real forecasting.

### 1.3 Why should you learn it?

Any problem where rows have a timestamp such as sales demand stock prices sensor readings or user activity needs time-aware validation. Using the wrong splitter here is one of the most common reasons a model looks great in a notebook and then fails after deployment.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Predicting tomorrow's stock price using information from next week would be cheating since that information would not actually be available at prediction time. Time series split makes sure this kind of cheating cannot happen during validation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A sales forecasting team wants an honest estimate of how their model will perform on genuinely future months not months mixed randomly with the past. Time series split gives them exactly this realistic evaluation.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without time series split a forecasting model's validation score could look excellent while being based on information the model would never actually have in real production use.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Chronological order | The actual sequence in which events happened over time |
| Look-ahead bias | The problem of a model accidentally learning from future information |
| Expanding window | A training set that grows each round and always ends before the test period begins |
| Rolling window | A training set of fixed length that slides forward. Set with max_train_size in scikit-learn |
| Gap | Rows skipped between the end of training and the start of testing to mimic a reporting delay |

### 3.2 Fundamental principles

Time series split always keeps training data earlier in time than test data never letting the model see anything from the future during training.

![Random shuffling putting future rows into training the model accidentally learning from the future and the test score looking fake and too optimistic](../images/time-series-split/1785752013746-244294401.png)

*This look-ahead problem is exactly what time series split is specifically designed to prevent.*

### 3.3 Important components

- Chronological ordering the strict rule that training always precedes testing in time.
- The expanding or rolling window defining how the training set grows across rounds.
- Look-ahead bias the specific danger this technique protects against.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Sort the data by time from earliest to latest.
> - Train on an early chunk of the data.
> - Test on the period immediately following that training chunk.
> - Expand the training window forward and repeat always testing on data that comes after.

### 4.2 Internal processing

TimeSeriesSplit does not sort anything. It assumes the rows are already in time order and equally spaced. With n_samples rows and n_splits rounds each test block has n_samples // (n_splits + 1) rows by default. The first training set is whatever is left before the first test block and every later round adds one more test block to training.

You can change this with three options. test_size fixes the size of each test block. max_train_size caps the training window so it rolls instead of expanding. gap drops a number of rows between training and testing.

### 4.3 Data flow

Time-ordered data flows through a series of expanding training windows with each round's test set drawn from the period immediately after that round's training data.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In the first round the model trains on early data and tests on what comes right after. In each following round the training window expands forward in time but every round still only tests on future unseen data.

![Round one training on early data and testing on what comes next round two expanding the training window forward in time and every round only testing on future unseen data](../images/time-series-split/1785752015336-961031312.png)

*This expanding window pattern is exactly how time series split honestly simulates real-world forecasting conditions.*

### 5.2 Component interaction

- Time series split replaces the k-fold cross validation covered earlier in this module whenever rows are ordered in time.
- Module 21 returns to this idea in its time-based validation lesson for full forecasting pipelines.
- Nested cross validation covered next addresses a different problem: tuning hyperparameters without leaking data into the final score.

### 5.3 Scalability considerations

Time series split trains one model per round just like k-fold. Early rounds use less data so the total cost is usually a little lower than k-fold with the same number of splits.

### 5.4 Where it fits in production

Time series split is the standard required validation technique for any production forecasting system dealing with time-ordered data.

---

## 6. Examples

### 6.1 Beginner example

Print which months land in training and testing for 12 months of data. The second splitter uses a rolling window of 4 months and leaves a gap of 1 month.

```python
import numpy as np
from sklearn.model_selection import TimeSeriesSplit

months = np.arange(1, 13).reshape(-1, 1)

print("Expanding window")
for train, test in TimeSeriesSplit(n_splits=4).split(months):
    print("  train months", months[train].ravel(), "test months", months[test].ravel())

print("Rolling window of 4 months with a 1 month gap")
for train, test in TimeSeriesSplit(n_splits=3, max_train_size=4, gap=1, test_size=2).split(months):
    print("  train months", months[train].ravel(), "test months", months[test].ravel())
```

```text
Expanding window
  train months [1 2 3 4] test months [5 6]
  train months [1 2 3 4 5 6] test months [7 8]
  train months [1 2 3 4 5 6 7 8] test months [ 9 10]
  train months [ 1  2  3  4  5  6  7  8  9 10] test months [11 12]
Rolling window of 4 months with a 1 month gap
  train months [2 3 4 5] test months [7 8]
  train months [4 5 6 7] test months [ 9 10]
  train months [6 7 8 9] test months [11 12]
```

In every round the test months come strictly after the training months. With 12 rows and 4 splits each test block is 12 // 5 = 2 months. In the rolling version month 6 is skipped as the gap. This mimics a business where last month's numbers are only final a month later.

### 6.2 Intermediate example

Here a year of daily orders grows steadily. A random forest is scored once with shuffled k-fold and once with TimeSeriesSplit.

```python
import numpy as np
from sklearn.ensemble import RandomForestRegressor
from sklearn.model_selection import KFold, TimeSeriesSplit, cross_val_score

rng = np.random.default_rng(0)
day = np.arange(365).reshape(-1, 1)
orders = 200 + 0.8 * day.ravel() + rng.normal(0, 15, size=365)

model = RandomForestRegressor(n_estimators=100, random_state=0)

shuffled = KFold(n_splits=5, shuffle=True, random_state=0)
ordered = TimeSeriesSplit(n_splits=5)

mae_shuffled = -cross_val_score(model, day, orders, cv=shuffled, scoring="neg_mean_absolute_error").mean()
mae_ordered = -cross_val_score(model, day, orders, cv=ordered, scoring="neg_mean_absolute_error").mean()

print("Shuffled KFold MAE:   ", round(mae_shuffled, 1))
print("TimeSeriesSplit MAE:  ", round(mae_ordered, 1))
```

```text
Shuffled KFold MAE:    14.7
TimeSeriesSplit MAE:   28.2
```

With shuffling every test day sits between training days so the forest only has to fill gaps. Forecasting is harder. A random forest cannot predict values above anything it saw in training so it falls behind the rising trend. The shuffled score hides this. The honest error is almost twice as large.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Forecasting competitions such as the M5 competition on Walmart sales and most retail demand teams validate with rolling origin backtests. The model is trained up to a cutoff date and scored on the following weeks. The cutoff is then moved forward and the process repeats. This is the same idea as TimeSeriesSplit applied at calendar boundaries.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of time series split using scikit-learn. It prints the months used in each round and the error per round.

```python
import pandas as pd
from sklearn.model_selection import TimeSeriesSplit, cross_val_score
from sklearn.linear_model import LinearRegression

data = pd.DataFrame({
    "month": range(1, 13),
    "sales": [100, 110, 105, 120, 130, 128, 140, 150, 148, 160, 170, 168]
})

X = data[["month"]]
y = data["sales"]

model = LinearRegression()
tscv = TimeSeriesSplit(n_splits=4)

scores = cross_val_score(model, X, y, cv=tscv, scoring="neg_mean_absolute_error")

for fold, (train_idx, test_idx) in enumerate(tscv.split(X), start=1):
    print(f"Fold {fold}: trained on {len(train_idx)} months tested on months {list(data['month'].iloc[test_idx])}")

print("Fold MAE:", (-scores).round(2))
print("Average MAE:", round(-scores.mean(), 2))
```

```text
Fold 1: trained on 4 months tested on months [5, 6]
Fold 2: trained on 6 months tested on months [7, 8]
Fold 3: trained on 8 months tested on months [9, 10]
Fold 4: trained on 10 months tested on months [11, 12]
Fold MAE: [3.75 4.93 3.34 4.3 ]
Average MAE: 4.08
```

### 7.2 Code explanation

- TimeSeriesSplit(n_splits=4) creates 4 expanding training windows and each test block is the 2 months that follow.
- The data is already sorted by month. TimeSeriesSplit would not fix the order if it were not.
- scikit-learn returns MAE as a negative number so that higher is always better for every scorer. The code flips the sign back for reading.
- An average error of about 4 units on sales around 100 to 170 shows the straight line trend fits this toy series well.

### 7.3 Best coding practices

- Sort by timestamp before splitting and never pass shuffle to a time-based splitter.
- Build lag and rolling features using only past values. A rolling mean that includes today leaks the target.
- Use gap when labels or features arrive with a delay so validation matches what will be available at prediction time.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing TimeSeriesSplit with n_splits test_size max_train_size and gap.
- sktime and Darts which provide expanding and sliding window splitters and backtesting for forecasting models.
- Prophet whose diagnostics module offers a cross_validation function based on cutoff dates.

### 8.2 Frameworks

Forecasting libraries usually call this backtesting or rolling origin evaluation. The terms differ but the rule is the same: train on the past and score on the future.

### 8.3 Tools

When data has many series such as one per store teams often split by calendar date instead of by row count. All stores share the same cutoff so no store leaks future information into another.

### 8.4 When to use each

Use time series split for any time-ordered data. Use standard k-fold cross validation only when row order genuinely does not matter.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives an honest realistic estimate of forecasting performance.
- Prevents the dangerous look-ahead bias that shuffled cross validation would introduce.

### 9.2 Drawbacks

- Early rounds have much less training data than later rounds so their scores are usually worse.
- The rows must be sorted and evenly spaced. Irregular timestamps need a date based split instead.
- Fewer rows are ever used for testing because the first block is only used for training.

### 9.3 Trade-offs

Time series split gives an honest estimate for forecasting. The trade-off is unequal training sizes across rounds and fewer test rows than k-fold. A rolling window makes rounds comparable but uses less history.

### 9.4 Common mistakes

- Accidentally shuffling time-ordered data before splitting introducing serious look-ahead bias.
- Using standard k-fold cross validation on a forecasting problem without realizing the mistake.

---

## 10. Best Practices

### 10.1 Industry standards

Always use time series split never standard k-fold for any problem involving time-ordered data.

### 10.2 Optimization techniques

Use a rolling window with max_train_size if older data becomes less relevant over time. Look at the score of each round separately as well as the average. A steady rise or fall across rounds tells you whether more history helps.

### 10.3 Performance recommendations

Choose a reasonable number of splits that balances having enough test rounds against leaving enough data for early training windows.

---

## 11. Real Company Usage

### 11.1 M5 forecasting competition

The M5 competition in 2020 asked teams to forecast Walmart unit sales for the next 28 days. Many published solutions validated on the last few 28 day windows before the cutoff which is a time series split on calendar periods.

### 11.2 scikit-learn TimeSeriesSplit

scikit-learn documents TimeSeriesSplit as a variation of k-fold for time ordered data. Its gap and test_size options were added in version 0.24 to support delayed labels and fixed forecast horizons.

### 11.3 Prophet

Prophet is an open source forecasting library released by Meta. Its cross_validation function takes an initial training period a step between cutoffs and a forecast horizon. This is a rolling origin backtest built into the library.

### 11.4 Finance backtesting

Trading strategies are tested with walk forward analysis. The model is fitted on past prices and evaluated on the next period then the window moves forward. Marcos Lopez de Prado also describes purging and an embargo gap to stop overlapping labels from leaking.

### 11.5 Retail demand planning

Retail and quick commerce demand models are retrained on a schedule and scored on the weeks that follow each cutoff. Teams track error per cutoff so a sudden jump after a festival season shows up clearly.

### 11.6 Darts and sktime

Open source forecasting libraries such as Darts and sktime provide historical forecasts and sliding window splitters that repeat train on the past and predict the future across many cutoffs.

### 11.7 Production architecture

Production forecasting pipelines universally rely on time series split as the required validation technique for time-ordered data.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple sales forecasting model and validate it correctly using time series split.

### 12.2 Step-by-step implementation

1. Load a time-ordered sales dataset.
2. Set up time series split with a reasonable number of rounds.
3. Train and evaluate a forecasting model across all rounds.
4. Compare the results against what an incorrectly shuffled split would have shown.

### 12.3 Production-ready approach

A production-ready approach always uses time series split for forecasting problems never standard k-fold cross validation.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common and serious bug is shuffling time-ordered data before splitting. Another is computing features like a 7 day rolling average on the full dataset with the current day included. That leaks the target even when the split itself is correct.

### 13.2 Debugging techniques

Print the first and last timestamp of every training and test block. If any test timestamp is earlier than the last training timestamp the split is wrong. If validation looks good but production is poor recheck feature code for values that use the future.

### 13.3 Monitoring

Monitor forecasting accuracy in production over time comparing it against the time series split validation estimates to check for consistency.

### 13.4 Logging

Log the exact date ranges used for training and testing in each round to make the validation process fully auditable.

### 13.5 Security

There are no special security concerns unique to time series split. Make sure logged date ranges and fold files follow the same access rules as the underlying data.

### 13.6 Cost optimization

Time series split usually costs a little less than k-fold because early rounds train on less data. Cap the history with max_train_size if very old data adds cost without improving scores.

---

## 14. Summary

### 14.1 Key takeaways

- Time series split always trains on earlier data and tests on later data.
- It prevents dangerous look-ahead bias in forecasting evaluation.
- It is required for any time-ordered data never standard k-fold.

### 14.2 Important points to remember

- Never shuffle time-ordered data before splitting.
- Always test on data that comes after the training period.
- Use time series split for every forecasting problem without exception.

### 14.3 Quick revision

Time series split always trains on earlier data and tests on later data. It supports expanding or rolling windows and a gap for delayed data. Shuffled k-fold on time-ordered data gives a falsely optimistic score. The next lesson covers nested cross validation which tunes hyperparameters without leaking data into the final evaluation.

