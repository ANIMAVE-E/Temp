# Time-Based Validation

*AI Engineer › Machine Learning Fundamentals › Time Series Machine Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/time-based-validation

The previous lesson covered feature engineering which turns calendar data and past values into lag and rolling features. This final lesson of the module shows how to validate a time series model honestly once those features are built.

![Past data used to train and future data used to validate](../images/time-based-validation/1785842482249-818506677.png)

*This is exactly what time based validation does: it always trains on the past and validates on the future never the reverse.*

---

## 1. Introduction

### 1.1 What is it?

Time-based validation means testing a model the way it will be used. You train only on data from before a cut-off date and test on data after it. Then you move the cut-off forward and repeat. Every step of the pipeline must respect the same rule. Scalers and encoders and feature selectors and rolling features may only learn from data that existed before the cut-off.

### 1.2 Why does it exist?

In normal tabular problems rows are independent so shuffling them before a split is harmless. In a time series neighbouring rows are strongly related. If you shuffle then the model trains on Wednesday and Friday and is tested on Thursday. It just interpolates between days it has already seen. In production it never gets Friday before predicting Thursday. Time-based validation removes that unfair advantage.

### 1.3 Why should you learn it?

A validation score is only useful if it predicts production performance. In forecasting the gap between a careless score and the real one can be huge as the example later in this lesson shows. Proper time-based validation is what separates a forecasting system that holds up from one that only looks good in a notebook.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A stock trading strategy that looks fantastic in a backtest but loses money in live trading has often used information that was not available on the trading day. Examples are a closing price used to decide a trade placed in the morning or a stock list that only includes companies that survived until today. Time-based validation is designed to catch this before real money is at risk.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A forecasting team wants full confidence that their model's impressive test results will actually hold up once deployed on genuinely new future data. Rigorous time-based validation across the entire pipeline gives them this confidence.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without disciplined time-based validation across every pipeline step even a single subtle leakage point like scaling on the full dataset before splitting can quietly invalidate an entire evaluation.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Cut-off (origin) | The point in time that separates training data from test data in one fold |
| Walk-forward validation | Repeatedly training on history up to a cut-off and testing on the period right after it |
| Expanding window | Each fold trains on all history from the start up to the cut-off |
| Sliding window | Each fold trains only on a fixed length of recent history |
| Gap | Rows skipped between train and test so that the test starts at the real forecast horizon |
| Backtesting | Simulating how a model would have performed using only data available at each past point |
| Pipeline leakage | Any step like scaling or feature selection that is fitted on data from after the cut-off |

### 3.2 Fundamental principles

Time-based validation takes the time series split idea from Module 18 and applies it to the whole pipeline and not only the final split. Three choices define a scheme. First choose expanding or sliding windows. Expanding uses all history. Sliding forgets old data when behaviour changes over time. Second choose the size of each test window. It should match how often you retrain such as one week or one month. Third choose the gap. If forecasts are made 7 days ahead the test should start 7 days after the last training row.

![Training on months 1 through 6 testing on month 7 then retraining through 7 and testing on month 8 and so on](../images/time-based-validation/1785753539472-240555612.png)

*This walk-forward pattern realistically simulates how a model would actually be retrained and used over time in production.*

### 3.3 Important components

- Walk-forward folds that move the cut-off forward through time.
- A gap that matches the forecast horizon.
- A pipeline object so that every preprocessing step is refitted inside each fold.
- Per fold scores so you can see which periods the model struggles with.
- A final untouched holdout period checked only once at the end.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Sort the data by time and decide the forecast horizon.
> - Set up walk-forward folds with TimeSeriesSplit using test_size and gap.
> - Put scaling and encoding and the model inside one Pipeline so each fold refits them on its own training rows.
> - Build lag and rolling features only from past values as shown in the previous lesson.
> - Score each fold and compare against a seasonal naive baseline.
> - Check the final holdout period once before deployment.

### 4.2 Internal processing

Inside each fold the pipeline is fitted from scratch on the training rows only. A StandardScaler learns its mean and standard deviation from those rows. A feature selector picks features using only those rows. The fitted pipeline then transforms and predicts the test rows. Nothing computed from the test period ever flows back into training. scikit-learn's cross_val_score and GridSearchCV do this automatically when you pass a Pipeline and a TimeSeriesSplit.

### 4.3 Data flow

Data flows through the folds in time order. Fold 1 trains on the oldest block and tests on the next block. Fold 2 adds that block to training and tests on the one after. The folds together give a series of scores that show how the model would have performed if it had been retrained at each point in the past.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A trustworthy time series pipeline checks every single step for leakage: feature engineering must only use past data scaling and encoding must be fit only on the current training window and the target variable must never touch future rows.

![Feature engineering only using past data scaling and encoding fit only on the training window the target variable never touching future rows and every step rechecked for future information leakage](../images/time-based-validation/1785753541023-863555410.png)

*This full-pipeline checklist is what separates genuinely trustworthy time-based validation from a validation process with hidden leaks.*

### 5.2 Component interaction

- Time-based validation builds directly on time series split from Module 18 and extends it to the entire pipeline.
- It is the check for the lag and rolling features from the previous lesson. A leaky feature shows up as a validation score that is too good to be true.
- This closes the Time Series Machine Learning module. The next module covers explainable AI which explains what a validated model has learned.

### 5.3 Scalability considerations

Walk-forward validation retrains the model once per fold. Five to ten folds is usually enough. For large models use a sliding window to cap training size or retrain only every few folds.

### 5.4 Where it fits in production

The walk-forward setup should mirror the real retraining schedule. If production retrains every Monday on all history then each fold should train on all history up to a Monday and test on the following week.

---

## 6. Examples

### 6.1 Beginner example

Look at the folds that TimeSeriesSplit produces for 20 time steps. The gap of 2 leaves two rows between train and test. max_train_size turns the expanding window into a sliding one.

```python
import numpy as np
from sklearn.model_selection import TimeSeriesSplit

X = np.arange(20).reshape(-1, 1)

expanding = TimeSeriesSplit(n_splits=3, test_size=3, gap=2)
for i, (tr, te) in enumerate(expanding.split(X)):
    print(f"expanding fold {i}: train {tr.min()}-{tr.max()}  test {te.min()}-{te.max()}")

sliding = TimeSeriesSplit(n_splits=3, test_size=3, gap=2, max_train_size=8)
for i, (tr, te) in enumerate(sliding.split(X)):
    print(f"sliding   fold {i}: train {tr.min()}-{tr.max()}  test {te.min()}-{te.max()}")
```

```text
expanding fold 0: train 0-8  test 11-13
expanding fold 1: train 0-11  test 14-16
expanding fold 2: train 0-14  test 17-19
sliding   fold 0: train 1-8  test 11-13
sliding   fold 1: train 4-11  test 14-16
sliding   fold 2: train 7-14  test 17-19
```

Every test block comes after its training block and the test blocks do not overlap. In the sliding version each fold trains on only the 8 most recent rows.

### 6.2 Intermediate example

Compare shuffled k-fold with TimeSeriesSplit on a random walk. A random forest that only knows the time index can never forecast a random walk. Watch how shuffled k-fold hides that.

```python
import numpy as np
from sklearn.ensemble import RandomForestRegressor
from sklearn.model_selection import KFold, TimeSeriesSplit, cross_val_score

rng = np.random.default_rng(3)
n = 400
t = np.arange(n).reshape(-1, 1)
y = 100 + np.cumsum(rng.normal(0, 1, n))

model = RandomForestRegressor(n_estimators=100, random_state=0)

shuffled = KFold(n_splits=5, shuffle=True, random_state=0)
ordered = TimeSeriesSplit(n_splits=5)

mae_shuffled = -cross_val_score(model, t, y, cv=shuffled, scoring="neg_mean_absolute_error").mean()
mae_ordered = -cross_val_score(model, t, y, cv=ordered, scoring="neg_mean_absolute_error").mean()

print(f"Shuffled KFold MAE:  {mae_shuffled:.2f}")
print(f"TimeSeriesSplit MAE: {mae_ordered:.2f}")
```

```text
Shuffled KFold MAE:  0.65
TimeSeriesSplit MAE: 3.57
```

Shuffled k-fold reports an error more than five times smaller. Each test row has training neighbours on both sides so the forest just copies them. TimeSeriesSplit gives the honest answer: the model has learned almost nothing useful for the future.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Quantitative finance teams go further than a gap. Labels in finance often span several days such as a 5 day return. Marcos López de Prado's book Advances in Financial Machine Learning (2018) describes purging training rows whose labels overlap the test period and adding an embargo after each test block. Both remove leakage that a plain time split still lets through.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete walk-forward loop written by hand. It retrains a lag 1 regression at every step and tests on the next point. The loop now runs up to the last row. The output below is exactly what it prints.

```python
import pandas as pd
from sklearn.linear_model import LinearRegression
from sklearn.metrics import mean_absolute_error

sales = pd.Series([100, 105, 108, 112, 115, 120, 125, 130, 128, 135, 140, 138])
data = pd.DataFrame({"sales": sales})
data["lag_1"] = data["sales"].shift(1)
data = data.dropna().reset_index(drop=True)

min_train = 6
errors = []

for start in range(min_train, len(data)):
    train = data.iloc[:start]
    test = data.iloc[start:start + 1]

    model = LinearRegression().fit(train[["lag_1"]], train["sales"])
    prediction = model.predict(test[["lag_1"]])
    error = mean_absolute_error(test["sales"], prediction)
    errors.append(error)
    print(f"train rows 0-{start - 1}  test row {start}  abs error {error:.2f}")

print(f"Average walk-forward MAE: {sum(errors) / len(errors):.2f}")
```

```text
train rows 0-5  test row 6  abs error 0.37
train rows 0-6  test row 7  abs error 7.03
train rows 0-7  test row 8  abs error 4.98
train rows 0-8  test row 9  abs error 1.90
train rows 0-9  test row 10  abs error 5.67
Average walk-forward MAE: 3.99
```

### 7.2 Code explanation

- shift(1) creates lag_1 and dropna removes the first row which has no history. That leaves 11 rows numbered 0 to 10.
- Each loop step trains on rows 0 to start minus 1 and tests on row start. Nothing after the test row is ever used.
- range(min_train, len(data)) tests every row from 6 to 10. Writing len(data) - 1 here is a common slip that silently skips the final row.
- Per step errors vary from 0.37 to 7.03. A single average would hide that the dip at row 7 (sales falling from 130 to 128) was hard to predict.

### 7.3 Best coding practices

- Wrap preprocessing and the model in a Pipeline so it is refitted inside every fold.
- Set gap equal to the forecast horizon minus one step when features end at the cut-off.
- Keep the per fold scores and plot them over time.
- Hold back a final period that no tuning decision ever looks at.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn: TimeSeriesSplit with the n_splits and test_size and gap and max_train_size arguments.
- statsforecast and mlforecast from Nixtla: cross_validation methods that run walk-forward backtests across many series.
- sktime: splitters such as ExpandingWindowSplitter and SlidingWindowSplitter.
- Prophet: a cross_validation helper with the initial and period and horizon arguments.

### 8.2 Frameworks

Forecasting frameworks treat walk-forward backtesting as the default evaluation. Most expose the same three settings. They are the initial training length and how far the cut-off moves each fold and the forecast horizon.

### 8.3 Tools

Experiment trackers such as MLflow can log one score per fold so that you can compare models fold by fold rather than only on the average.

### 8.4 When to use each

Use a single chronological train and test split for a first quick check. Use TimeSeriesSplit with a Pipeline for model selection and tuning. Use a library backtest such as statsforecast or Prophet cross_validation when you have many series or need multi step horizons.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives a realistic estimate of production performance.
- Shows how performance changes across different periods such as festive seasons.
- Catches leakage bugs that a shuffled split hides.

### 9.2 Drawbacks

- Costs more compute than a single split because the model is retrained per fold.
- Early folds have little training data so their scores can be noisy.
- Fewer test points than k-fold since each row is tested at most once.

### 9.3 Trade-offs

More folds give a more stable estimate but cost more training time. Expanding windows use all data but can be dragged down by old behaviour. Sliding windows adapt to change but train on less data. Match the choice to how fast the underlying process changes.

### 9.4 Common mistakes

- Fitting a scaler or encoder on the full dataset before splitting.
- Using shuffled k-fold or train_test_split with shuffle left on.
- Forgetting the gap when forecasts are made several days ahead.
- Tuning hyperparameters on the same folds that are then reported as the final score.

---

## 10. Best Practices

### 10.1 Industry standards

Use walk-forward validation for any forecasting system before it is trusted in production and always report a seasonal naive baseline alongside it.

### 10.2 Optimization techniques

Use nested time-based validation for tuning. Tune on inner time splits within the training part and report on later outer folds. This applies the nested cross validation idea from Module 18 to time series.

### 10.3 Performance recommendations

Look at each fold's score separately. A model that wins on average but fails badly in one festive season may be the wrong choice.

---

## 11. Real Company Usage

### 11.1 Forecasting competitions

The M4 and M5 forecasting competitions scored every entry on a final period that participants never saw. Kaggle time series competitions use the same idea with a private leaderboard on later dates. Many teams that ranked high on the public leaderboard dropped once later data was scored.

### 11.2 Prophet and Nixtla

Meta's Prophet ships a cross_validation function that runs a walk-forward backtest with a chosen horizon. Nixtla's statsforecast offers a similar cross_validation method designed for thousands of series.

### 11.3 Quantitative finance

Walk-forward backtesting with purging and embargo is a well documented practice in quantitative finance. It is covered in detail in López de Prado's Advances in Financial Machine Learning.

### 11.4 Production architecture

Production forecasting systems usually run a walk-forward backtest as part of every retraining job. The new model replaces the old one only if it wins on recent folds and beats the seasonal naive baseline.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a 7 day ahead sales forecasting pipeline with proper walk-forward validation and audit every step for leakage.

### 12.2 Step-by-step implementation

1. Load a daily sales dataset and build lag and rolling features shifted by 7 days.
2. Wrap a scaler and a model in a Pipeline.
3. Run TimeSeriesSplit with test_size=28 and a gap that matches the horizon.
4. Compare the scores with shuffled k-fold to see how much a careless split overstates accuracy.
5. Report each fold's score next to the seasonal naive baseline.

### 12.3 Production-ready approach

A production-ready approach makes the backtest part of the retraining job itself. It uses the same feature code as serving and blocks deployment if the new model does not beat both the current model and the seasonal naive baseline on recent folds.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common and serious bug is fitting a scaler or encoder or feature selector on the full dataset before splitting. Every fold then carries a little information from the future. Another is a global fillna with the mean of the whole series.

### 13.2 Debugging techniques

If production performance is much worse than validation then rerun validation with every preprocessing step inside a Pipeline and with shuffling off. Then drop features one at a time. The feature whose removal drops the validation score sharply is usually the leaky one.

### 13.3 Monitoring

Compare live error each week with the walk-forward estimate. A growing gap means either leakage in validation or a real change in the data.

### 13.4 Logging

Log the score of every fold with its date range and not just the average. This makes weak periods easy to find later.

### 13.5 Security

There are no special security concerns unique to time-based validation beyond standard data access controls.

### 13.6 Cost optimization

Use a moderate number of folds that cover recent history well. Old periods that no longer resemble the present add cost without adding useful signal.

---

## 14. Summary

### 14.1 Key takeaways

- Train only on the past and test on the future and repeat as the cut-off moves forward.
- Refit every preprocessing step inside each fold by using a Pipeline.
- Use a gap that matches the forecast horizon.
- Shuffled k-fold can make a useless time series model look excellent.

### 14.2 Important points to remember

- Audit the entire pipeline for leakage and not only the final split.
- Look at per fold scores and not just one average.
- Keep a final holdout period that no tuning decision touches.

### 14.3 Quick revision

Time-based validation tests a model the way it will be used: train on the past and test on the future with the whole pipeline refitted in each fold. This closes the Time Series Machine Learning module. The next module covers explainable AI which makes these models' decisions understandable.

