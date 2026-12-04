# Time Series Data

*AI Engineer › Machine Learning Fundamentals › Data Collection & Understanding* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/time-series-data

The previous lesson covered tabular data where every row is treated as an independent example. Time series data breaks that assumption. Its rows are ordered by time and a value usually depends on the values that came just before it.

![Data points ordered sequentially across time from time one through time N](../images/time-series-data/1785841412382-184711375.png)

*This is what time series data is: a sequence of observations where the order in time matters.*

---

## 1. Introduction

### 1.1 What is it?

Time series data is a sequence of measurements of the same thing recorded at successive points in time. Every row has a timestamp and the rows only make sense in time order. Daily Nifty closing prices and hourly electricity demand and the monthly count of UPI transactions are all time series.

### 1.2 Why does it exist?

Many real business measurements like daily sales or hourly temperature are naturally tied to when they happened. Time series data keeps that ordering explicit so that patterns over time can be studied and future values can be forecast.

### 1.3 Why should you learn it?

Recognizing time series data early prevents a serious mistake covered later in this course: accidentally shuffling data in a way that destroys its most important signal the time order itself.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A diary written one entry per day tells a very different story if you read it in order versus if the pages get shuffled randomly. Time series data works the same way. Its order carries real meaning.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A retailer tracking daily sales knows that today's sales are related to yesterday's not just to some random unrelated day. This connection between consecutive time points is exactly what time series data captures.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without recognizing time series data specifically a team might treat it like ordinary tabular data and accidentally break its time order during standard preparation steps.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Timestamp | The specific point in time an observation was recorded |
| Chronological order | Data arranged in the exact sequence it actually happened |
| Temporal dependency | When one observation's value is connected to earlier observations |
| Time series | A sequence of observations recorded in order over time |
| Frequency | How often observations are recorded such as every hour or every day or every month |
| Trend | A long term upward or downward movement such as revenue growing year after year |
| Seasonality | A pattern that repeats on a fixed calendar cycle such as higher sales every Diwali |
| Lag | An earlier value of the same series such as yesterday's sales placed next to today's |

### 3.2 Fundamental principles

In time series data an observation is usually connected to the ones just before it. Today's sales tend to be close to yesterday's. This connection is called temporal dependency (statisticians call it autocorrelation) and it is what makes time series data different from the tabular data in the previous lesson. Some series such as pure random noise have almost no dependency. Assume it exists until you have checked.

![Monday sales leading to Tuesday sales which depends on Monday leading to Wednesday sales which depends on Tuesday](../images/time-series-data/1785737557101-696768630.png)

*This chain of dependency between consecutive time points is the defining feature of time series data.*

### 3.3 Important components

- A timestamp marking exactly when each observation occurred.
- A value which is the actual measurement recorded at that time. A multivariate series records several values per timestamp such as temperature and humidity together.
- A regular frequency such as one row per day. It makes missing or duplicate timestamps easy to spot.
- The chronological order itself which must always be preserved.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Check whether your data has a timestamp and whether that order actually matters for your problem.
> - Convert the timestamp column to a real datetime type and sort every row by it.
> - Look for duplicate timestamps and missing periods before any analysis.
> - Never randomly shuffle rows the way you might with ordinary tabular data.
> - Use time aware techniques covered in Modules 18 and 21 for splitting and modelling this kind of data.

### 4.2 Internal processing

![Shuffling rows randomly destroying the time order completely and the data losing its most important signal](../images/time-series-data/1785737558483-228199241.png)

*Random shuffling a normal step for ordinary tabular data is a serious mistake for time series data.*

### 4.3 Data flow

Time series data must flow through every step of a pipeline in its original order never randomly reordered unlike the ordinary tabular data covered in the previous lesson.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson teaches you to recognize time series data. The specialized techniques for actually working with it come later in this course.

![This lesson covering recognizing time series data Module 18 covering time-aware validation splits and Module 21 covering full time series techniques](../images/time-series-data/1785737559814-147319278.png)

*This roadmap shows exactly where time series techniques get covered in depth later in this course.*

### 5.2 Component interaction

- A timestamp column identifies the chronological order in the raw data.
- Module 18's time-aware validation splits respect this order during model evaluation.
- Module 21 covers building features and models specifically for time-ordered data.

### 5.3 Scalability considerations

Time series data can grow very fast. A sensor sending one reading per second produces 86400 rows a day (60 x 60 x 24). Teams often store such data in time series databases such as TimescaleDB or InfluxDB. They also roll old data up into hourly or daily summaries so that queries stay fast as history grows.

### 5.4 Where it fits in production

Forecasting systems in production like demand or traffic prediction rely entirely on correctly handling time series data.

---

## 6. Examples

### 6.1 Beginner example

Daily temperature readings for Delhi ordered by date are a simple time series. The code below takes a small daily series and applies a random shuffle. That is a normal step for tabular data but here it scrambles the days.

```python
import pandas as pd

sales = pd.DataFrame({
    "date": pd.date_range(start="2024-01-01", periods=7, freq="D"),
    "daily_sales": [100, 105, 98, 110, 115, 120, 118]
})

shuffled = sales.sample(frac=1, random_state=42)
print(shuffled)
print("Sorted after shuffle:", shuffled["date"].is_monotonic_increasing)

restored = shuffled.sort_values("date").reset_index(drop=True)
print("Sorted after sort_values:", restored["date"].is_monotonic_increasing)
```

```text
        date  daily_sales
0 2024-01-01          100
1 2024-01-02          105
5 2024-01-06          120
2 2024-01-03           98
4 2024-01-05          115
3 2024-01-04          110
6 2024-01-07          118
Sorted after shuffle: False
Sorted after sort_values: True
```

The index numbers on the left show the original positions. After the shuffle 6 January sits before 3 January. Sorting by the date column puts the series back in order. Real pipelines should never need this repair step.

### 6.2 Intermediate example

A company's monthly revenue over three years is time series data where the order of the months matters. The code below uses shift(1) to place yesterday's value next to today's. That makes the dependency between neighbouring days visible.

```python
import pandas as pd

sales = pd.DataFrame({
    "date": pd.date_range(start="2024-01-01", periods=7, freq="D"),
    "daily_sales": [100, 105, 98, 110, 115, 120, 118]
}).set_index("date")

sales["yesterday_sales"] = sales["daily_sales"].shift(1)
print(sales)

print(sales["daily_sales"].corr(sales["yesterday_sales"]).round(2))
```

```text
            daily_sales  yesterday_sales
date                                    
2024-01-01          100              NaN
2024-01-02          105            100.0
2024-01-03           98            105.0
2024-01-04          110             98.0
2024-01-05          115            110.0
2024-01-06          120            115.0
2024-01-07          118            120.0
0.7
```

The first day has no yesterday so its value is NaN (missing). The last line is the correlation between today and yesterday. It is a number between minus 1 and 1 and 0.7 means the two tend to rise and fall together. Correlation is covered properly in the EDA module. Shuffle the rows first and this neat relationship falls apart.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Share prices on the NSE are a classic time series. Today's closing price of a stock starts from yesterday's closing price and moves from there. A model trained on shuffled days could peek at future prices while learning which makes it look far better in testing than it will ever be in real trading.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example creating and correctly ordering a simple time series.

```python
import pandas as pd

sales_data = pd.DataFrame({
    "date": pd.date_range(start="2024-01-01", periods=7, freq="D"),
    "daily_sales": [100, 105, 98, 110, 115, 120, 118]
})

sales_data = sales_data.sort_values("date").reset_index(drop=True)
print(sales_data)
print("Is the data sorted by date:", sales_data["date"].is_monotonic_increasing)
```

```text
        date  daily_sales
0 2024-01-01          100
1 2024-01-02          105
2 2024-01-03           98
3 2024-01-04          110
4 2024-01-05          115
5 2024-01-06          120
6 2024-01-07          118
Is the data sorted by date: True
```

### 7.2 Code explanation

- pd.date_range creates a proper sequence of dates which gives the data a real chronological order.
- sort_values on date guarantees the rows stay in the correct time order and reset_index renumbers them from 0.
- is_monotonic_increasing confirms the dates only ever go forward with no accidental shuffling.

### 7.3 Best coding practices

- Convert timestamps with pd.to_datetime so pandas treats them as dates and not as plain text.
- Always sort time series data by its timestamp before doing anything else with it.
- Never use a random shuffle on time series data unlike the standard practice for ordinary tabular data.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas with strong built in support for dates and resampling and shifting time ordered data.
- statsmodels commonly used for classical time series analysis covered in Module 21.
- Prophet which Meta open sourced for forecasting business data with daily and weekly and yearly seasonality.
- scikit-learn whose TimeSeriesSplit gives time ordered validation splits as covered in Module 18.

### 8.2 Frameworks

pandas provides dedicated date and time tools that make working with time series data far easier than treating it as ordinary tabular data.

### 8.3 Tools

Plotting tools such as matplotlib draw a time series as a line chart with time on the x axis. One quick plot is often the fastest way to spot a trend or a seasonal pattern or a gap in the data.

### 8.4 When to use each

Recognize time series data whenever chronological order matters. The next lesson covers Data Sources and looks at where data like this actually comes from.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Captures real patterns tied to time like trends and seasonal effects.
- Enables forecasting future values based on past patterns.

### 9.2 Drawbacks

- Cannot be shuffled or split randomly like ordinary tabular data.
- Requires specialized techniques covered in Module 21 that do not apply to standard tabular data.

### 9.3 Trade-offs

Time series data trades the simplicity of independent rows for the ability to capture patterns that unfold specifically over time.

### 9.4 Common mistakes

- Treating time series data like ordinary tabular data and shuffling it randomly.
- Splitting time series data randomly into training and test sets rather than by time a mistake covered further in Module 18.

---

## 10. Best Practices

### 10.1 Industry standards

Always sort time series data chronologically and never shuffle it randomly.

### 10.2 Optimization techniques

Check for a timestamp column early in any new dataset confirming whether time order is actually relevant.

### 10.3 Performance recommendations

For very long time series consider how much historical data is actually relevant before processing the full history.

---

## 11. Real Company Usage

### 11.1 Google

Google Research released TimesFM in 2024. It is a foundation model pretrained on a large collection of time series for forecasting. Google and DeepMind have also described using historical traffic data to improve arrival time predictions in Google Maps.

### 11.2 Meta

Meta (then Facebook) open sourced Prophet in 2017. It is a forecasting library designed for business time series with strong seasonal patterns and holiday effects.

### 11.3 Amazon

Amazon researchers published DeepAR for probabilistic demand forecasting and it is offered as a built in algorithm in Amazon SageMaker. In 2024 Amazon also released Chronos which is a family of pretrained time series forecasting models.

### 11.4 Uber

Uber has written on its engineering blog about forecasting rider demand. It also open sourced Orbit which is a Python library for Bayesian time series forecasting.

### 11.5 Public Indian data

NPCI publishes monthly UPI transaction volumes and the NSE publishes daily price data. Both are real Indian time series you can download and practise on.

### 11.6 Production architecture

Forecasting systems in production always treat time series data with special care respecting its chronological order at every stage.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Create a small time series dataset and confirm it stays properly ordered throughout basic processing.

### 12.2 Step-by-step implementation

1. Create a small dataset with a date column and a numeric value column.
2. Sort it by date and confirm the order with is_monotonic_increasing.
3. Check for duplicate timestamps and list any missing days.
4. Try shuffling it randomly and observe how this destroys the meaningful time order.
5. Split it by time so the earliest 80 percent of rows train and the latest 20 percent test.
6. Discuss why the shuffled version would be unsuitable for a forecasting problem.

### 12.3 Production-ready approach

A production-ready approach validates that time series data remains correctly sorted at every stage of a pipeline catching accidental reordering early.

```python
import pandas as pd

readings = pd.DataFrame({
    "timestamp": pd.to_datetime([
        "2024-03-01", "2024-03-02", "2024-03-02",
        "2024-03-05", "2024-03-03", "2024-03-06",
    ]),
    "value": [10, 12, 12, 15, 13, 16],
})

readings = readings.sort_values("timestamp")
print("Duplicate timestamps:", readings["timestamp"].duplicated().sum())

readings = readings.drop_duplicates(subset="timestamp").set_index("timestamp")
full_range = pd.date_range(readings.index.min(), readings.index.max(), freq="D")
missing = full_range.difference(readings.index)
print("Missing days:", [d.strftime("%Y-%m-%d") for d in missing])

split_point = int(len(readings) * 0.8)
train = readings.iloc[:split_point]
test = readings.iloc[split_point:]
print("Train ends:", train.index.max().date(), "| Test starts:", test.index.min().date())
```

```text
Duplicate timestamps: 1
Missing days: ['2024-03-04']
Train ends: 2024-03-05 | Test starts: 2024-03-06
```

This version adds the checks from the steps above. It finds one duplicated day and one missing day. Then it splits by time so every test row comes after every training row. The Train Validation Test Split lesson later in this module explains why this matters.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is accidentally shuffling time series data during a standard data preparation step designed for ordinary tabular data.

### 13.2 Debugging techniques

If a forecasting model performs strangely check whether the time order of the underlying data was accidentally disturbed somewhere in the pipeline.

### 13.3 Monitoring

Monitor for gaps or duplicates in timestamps that can quietly break the assumptions time series techniques depend on.

### 13.4 Logging

Log the date range and row count of time series data at every processing stage making it easy to catch accidental data loss.

### 13.5 Security

Time series data tied to individual customers can reveal sensitive behavioral patterns. Handle it carefully.

### 13.6 Cost optimization

Storing and processing very long time series histories can become costly. Consider how much history is really needed and summarise older data where fine detail no longer matters.

---

## 14. Summary

### 14.1 Key takeaways

- Time series data is ordered by time with each observation connected to the ones before it.
- It breaks the row-independence assumption behind ordinary tabular data.
- It must never be shuffled randomly.

### 14.2 Important points to remember

- Always sort time series data chronologically.
- Time series data needs specialized handling covered in Modules 18 and 21.
- Recognizing time series data early prevents serious downstream mistakes.

### 14.3 Quick revision

Time series data is ordered by time with each observation connected to the ones before it breaking the row-independence assumption of ordinary tabular data. The next lesson covers Data Sources examining exactly where data like this actually comes from.

