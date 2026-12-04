# Date Features

*AI Engineer › Machine Learning Fundamentals › Feature Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/date-features

The previous lesson covered polynomial features which create squares and products of numeric columns. This lesson moves to a very common column type that needs its own treatment. Dates and timestamps.

![A single date value broken into day of week month and is weekend features](../images/date-features/1785841529203-822161933.png)

*This is exactly what date features are: useful pieces extracted out of a single date value.*

---

## 1. Introduction

### 1.1 What is it?

Date features are numeric columns built from a raw date or timestamp. Typical ones are the day of the week and the month and the hour and flags such as is_weekend or is_holiday. Another important family measures elapsed time such as days since signup or days since the last order.

### 1.2 Why does it exist?

Most models cannot use a raw date. A string like 2026-03-07 means nothing to a linear model or a tree. Even converted to a single number it hides the patterns that matter such as Saturdays being busy or sales rising before Diwali. Date features expose those patterns as separate columns a model can split on or weigh.

### 1.3 Why should you learn it?

Dates appear in almost every business dataset from orders and payments to app logs and sensor readings. Good date features often add more accuracy than a fancier algorithm. Bad ones cause some of the most common bugs in production such as time zone mistakes and data leakage.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A biryani restaurant in Hyderabad gets far more orders on Friday and Saturday nights than on a Tuesday afternoon. Orders also jump in the evenings around festivals and on cricket match days. A raw order timestamp does not show any of this. Day of week and hour and a festival flag show it clearly.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An online retailer wants to forecast daily orders. Sales rise sharply during festive sales around Diwali and dip in the middle of the month before salaries arrive. A model that only sees the date as one number cannot learn these effects. Features such as month and day of month and a festive season flag let it learn them directly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without date features a model misses weekday effects and seasonality and holiday spikes. With careless date features it can also learn from the future by mistake. This lesson covers both the useful features and the traps.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Datetime type | A proper date column type in pandas called datetime64 that supports the .dt accessor |
| Date part | A piece extracted from a date such as day of week or month or hour |
| Day of week | In pandas Monday is 0 and Sunday is 6 |
| Seasonality | A pattern that repeats at regular intervals such as every week or every year |
| Cyclical feature | A feature that wraps around such as hour 23 being next to hour 0 |
| Elapsed time feature | A gap between two dates such as days since signup |
| Time zone | The local clock a timestamp refers to such as UTC or Asia/Kolkata for IST |

### 3.2 Fundamental principles

One timestamp holds several independent signals. The hour captures daily rhythm. The day of week captures weekly rhythm. The month captures yearly seasonality. Holidays and festivals capture special days. The gap from another date captures age or recency. Each should become its own feature only if it plausibly affects the target.

![Day of week month and season and is weekend or holiday as common date features](../images/date-features/1785741400973-717975650.png)

*These three categories cover most of the useful information hidden inside a typical date column.*

### 3.3 Important components

- Simple date parts such as year and quarter and month and day of month and day of week and hour.
- Flags such as is_weekend and is_month_end and is_holiday.
- Cyclical encodings with sine and cosine for parts that wrap around.
- Elapsed time features such as tenure_days or days_since_last_order.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Convert the raw column with pd.to_datetime and check for values that failed to parse.
> - Convert time zones so every timestamp is in the local time that matters for the business.
> - Extract date parts with the .dt accessor.
> - Add flags such as weekend and holiday and month end where there is a business reason.
> - Encode wrap around parts with sine and cosine for models that use distances or linear weights.
> - Create elapsed time features using only dates known at prediction time.
> - Drop the raw timestamp before training unless the model is a time series model.

### 4.2 Internal processing

![December treated as 12 and January treated as 1 with the model seeing them as far apart rather than adjacent](../images/date-features/1785741402583-915498757.png)

*This is a subtle but important problem. Plain month numbers do not capture that December and January are actually right next to each other in the calendar.*

### 4.3 Data flow

A raw string is parsed into a datetime. It is converted to the right time zone. Date parts and flags and elapsed times are extracted into new numeric columns. The raw timestamp is then dropped or kept only for splitting the data by time.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Date features sit in the feature engineering step between cleaning and model training. They usually live in one shared function that both the training pipeline and the prediction service call so a date is always turned into the same features.

![This lesson covering features built from dates with the next lesson covering features built from raw text](../images/date-features/1785741403934-744928943.png)

*Dates and text both need their own feature engineering before a model can use them. Dates are broken into parts while text is turned into counts or vectors.*

### 5.2 Component interaction

- Date features are a specific case of the feature extraction techniques covered earlier in this module.
- Seasonality patterns discovered here connect closely to the time series modeling covered in Module 21.
- Cyclical sine and cosine encodings are a feature transformation. Plain date parts such as day name can instead be one-hot encoded as shown in Module 6.
- Elapsed time features must be built carefully to avoid data leakage which you met in Module 2.

### 5.3 Scalability considerations

Extracting date parts is vectorised in pandas and costs little even for millions of rows. Parsing strings is the slow part. Passing an explicit format to pd.to_datetime avoids slow format guessing and inconsistent results.

### 5.4 Where it fits in production

In production the same function must turn each incoming timestamp into features. Two things often differ between training and serving. The time zone of incoming timestamps and the holiday list for the new year. Both should be checked whenever the model is deployed or retrained.

---

## 6. Examples

### 6.1 Beginner example

Extract simple date parts from order timestamps. Note that 26 January 2026 falls on a Monday and 31 August 2026 is a month end.

```python
import pandas as pd

orders = pd.DataFrame({
    "order_time": pd.to_datetime([
        "2026-01-26 13:10", "2026-03-06 20:45", "2026-03-07 09:05", "2026-08-31 23:30"
    ])
})

orders["day_of_week"] = orders["order_time"].dt.day_of_week
orders["day_name"] = orders["order_time"].dt.day_name()
orders["hour"] = orders["order_time"].dt.hour
orders["is_weekend"] = (orders["day_of_week"] >= 5).astype(int)
orders["is_month_end"] = orders["order_time"].dt.is_month_end.astype(int)
print(orders.to_string(index=False))
```

```text
         order_time  day_of_week day_name  hour  is_weekend  is_month_end
2026-01-26 13:10:00            0   Monday    13           0             0
2026-03-06 20:45:00            4   Friday    20           0             0
2026-03-07 09:05:00            5 Saturday     9           1             0
2026-08-31 23:30:00            0   Monday    23           0             1
```

### 6.2 Intermediate example

Plain hour numbers say that 23 and 0 are 23 apart although they are only one hour apart. Sine and cosine place hours on a circle so both gaps become equal.

```python
import numpy as np
import pandas as pd

hours = pd.Series([0, 6, 12, 18, 23])
hour_sin = np.sin(2 * np.pi * hours / 24)
hour_cos = np.cos(2 * np.pi * hours / 24)
table = pd.DataFrame({"hour": hours, "sin": hour_sin.round(3) + 0.0, "cos": hour_cos.round(3) + 0.0})
print(table.to_string(index=False))

def circle_distance(h1, h2):
    a = np.array([np.sin(2 * np.pi * h1 / 24), np.cos(2 * np.pi * h1 / 24)])
    b = np.array([np.sin(2 * np.pi * h2 / 24), np.cos(2 * np.pi * h2 / 24)])
    return round(float(np.linalg.norm(a - b)), 3)

print("Plain gap 23 to 0:", 23 - 0, "| circle gap:", circle_distance(23, 0))
print("Plain gap 11 to 12:", 12 - 11, "| circle gap:", circle_distance(11, 12))
```

```text
 hour    sin    cos
    0  0.000  1.000
    6  1.000  0.000
   12  0.000 -1.000
   18 -1.000  0.000
   23 -0.259  0.966
Plain gap 23 to 0: 23 | circle gap: 0.261
Plain gap 11 to 12: 1 | circle gap: 0.261
```

With sine and cosine the gap from 23 to 0 is exactly the same as the gap from 11 to 12. A model that uses distances such as k nearest neighbours now treats late night and midnight as neighbours.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Uber's engineering blog on forecasting describes how ride demand depends strongly on time of day and day of week and holidays and special events. Ride hailing and food delivery companies therefore build features such as hour of day and weekday and holiday and event flags for demand and surge models. The same features matter for delivery time estimation since traffic follows the same daily rhythm.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that builds a full set of date features for orders. Timestamps arrive in UTC and are converted to IST before any feature is extracted. A small list of national holidays creates the holiday flag.

```python
import numpy as np
import pandas as pd

orders = pd.DataFrame({
    "customer_id": [1, 2, 3, 4],
    "signup_date": ["2025-11-02", "2026-06-15", "2024-03-20", "2026-08-01"],
    "order_time_utc": ["2026-01-25 20:00", "2026-08-14 19:30", "2026-10-05 03:15", "2026-08-16 05:00"],
})

orders["signup_date"] = pd.to_datetime(orders["signup_date"])
orders["order_time"] = (
    pd.to_datetime(orders["order_time_utc"])
    .dt.tz_localize("UTC")
    .dt.tz_convert("Asia/Kolkata")
)
local = orders["order_time"].dt.tz_localize(None)

orders["hour_ist"] = local.dt.hour
orders["month"] = local.dt.month
orders["day_of_week"] = local.dt.day_of_week
orders["is_weekend"] = (orders["day_of_week"] >= 5).astype(int)
orders["month_sin"] = np.sin(2 * np.pi * orders["month"] / 12).round(3)
orders["month_cos"] = np.cos(2 * np.pi * orders["month"] / 12).round(3)
orders["tenure_days"] = (local.dt.normalize() - orders["signup_date"]).dt.days

national_holidays = pd.to_datetime(["2026-01-26", "2026-08-15", "2026-10-02"])
orders["is_national_holiday"] = local.dt.normalize().isin(national_holidays).astype(int)

features = ["customer_id", "hour_ist", "day_of_week", "is_weekend",
            "month_sin", "month_cos", "tenure_days", "is_national_holiday"]
print(orders[features].to_string(index=False))
```

```text
 customer_id  hour_ist  day_of_week  is_weekend  month_sin  month_cos  tenure_days  is_national_holiday
           1         1            0           0      0.500      0.866           85                    1
           2         1            5           1     -0.866     -0.500           61                    1
           3         8            0           0     -0.866      0.500          929                    0
           4        10            6           1     -0.866     -0.500           15                    0
```

### 7.2 Code explanation

- tz_localize marks the raw times as UTC and tz_convert turns them into Asia/Kolkata time. Customer 1 ordered at 20:00 UTC on 25 January which is 01:30 IST on 26 January. Without conversion the order would miss the Republic Day flag.
- dt.tz_localize(None) drops the time zone label after conversion so the local date parts are easy to compare with plain dates.
- dt.day_of_week gives Monday as 0. The older name dt.dayofweek still works in pandas 2 but is deprecated in pandas 3.
- month_sin and month_cos place the month on a circle so December and January end up close together.
- tenure_days subtracts the signup date from the order date. It uses only information available when the order is placed.
- isin checks each normalised date against the holiday list and astype(int) turns the result into 0 or 1.

### 7.3 Best coding practices

- Always parse with pd.to_datetime and pass format when you know it. Use errors set to coerce and count the NaT values that result.
- Store timestamps in UTC and convert to local time only when building features.
- Use cyclical encoding for hour and month and day of week when the model uses distances or linear weights. Tree models can often use the plain numbers.
- Keep the holiday calendar in data not in code so it can be updated every year.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas for to_datetime and the .dt accessor and time zone conversion.
- NumPy for the sine and cosine used in cyclical encoding.
- The holidays Python package for country specific public holiday calendars including India.
- feature-engine which includes DatetimeFeatures and CyclicalFeatures transformers for scikit-learn pipelines.

### 8.2 Frameworks

Forecasting libraries such as Prophet model weekly and yearly seasonality directly and accept a table of holidays and events. Darts and sktime provide date based covariates for time series models in Module 21.

### 8.3 Tools

Indian festivals such as Diwali and Holi and Eid follow lunar calendars so their dates change every year. A fixed month and day rule will be wrong. Use a maintained calendar such as the holidays package or the official government holiday list for each year.

### 8.4 When to use each

| Situation | Good choice |
|---|---|
| Tree based model such as random forest | Plain date parts and flags usually enough |
| Linear model or neural network | Cyclical sine and cosine for hour and month |
| Festivals and sales events | Holiday and event flags from a maintained calendar |
| Customer age or recency | Elapsed time features in days |
| Strong seasonality in a series | Time series models covered in Module 21 |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Unlocks powerful common patterns like weekly cycles and seasonality.
- Simple and fast to compute even for very large datasets.

### 9.2 Drawbacks

- Plain numeric encodings like month as one through twelve do not capture cyclical patterns correctly on their own.
- Holiday flags need to be maintained and updated for different regions and years.

### 9.3 Trade-offs

More date features can capture richer patterns but each adds a column that must be computed identically in production. Fine grained features such as minute of hour rarely help and can let a model memorise noise. Start with day of week and month and hour and add others only when validation results improve.

### 9.4 Common mistakes

- Treating month or hour as a plain number in a linear model which hides the wrap around.
- Extracting hour from UTC timestamps when customer behaviour follows IST.
- Building features from dates that are only known after the prediction such as delivery date when predicting delivery time.
- Hard coding festival dates that change every year.
- Feeding the raw timestamp as a number to a model which then learns the training period instead of a pattern.

---

## 10. Best Practices

### 10.1 Industry standards

A common baseline for any table with a timestamp is hour and day of week and month plus a weekend flag. Teams then add holiday flags and elapsed time features based on domain knowledge.

### 10.2 Optimization techniques

Check each new date feature against the target with a groupby. If the average target barely changes across days of the week then day of week may not be worth keeping.

### 10.3 Performance recommendations

Parse dates once and cache the datetime column. Repeated string parsing in each step of a pipeline wastes time on large data.

---

## 11. Real Company Usage

### 11.1 Uber

Uber's engineering blog on forecasting explains that demand at a given time depends on time of day and day of week and holidays and special events. These calendar signals feed its demand forecasting models.

### 11.2 Prophet

Prophet is an open source forecasting library first released by Facebook now Meta. It models daily and weekly and yearly seasonality and accepts custom holiday lists which shows how central calendar features are to forecasting.

### 11.3 Rossmann store sales

In the Kaggle Rossmann Store Sales competition the data includes day of week and state holiday and school holiday and promotion flags. Top solutions spent much of their effort on calendar features such as days before and after holidays.

### 11.4 Walmart forecasting

Walmart's public Kaggle competitions on store sales and the M5 forecasting challenge provide calendar files with weekday and event and SNAP benefit day columns. Participants use them as date features for demand forecasting.

### 11.5 Indian e-commerce

Indian e-commerce sees large spikes around festive sale events before Diwali. Demand forecasting for these periods relies on festival and sale event flags since the dates move from year to year.

### 11.6 feature-engine

The open source feature-engine library provides DatetimeFeatures to extract parts like month and day of week and CyclicalFeatures to add sine and cosine columns inside scikit-learn pipelines.

### 11.7 Production architecture

Production pipelines commonly include a dedicated date feature step that converts time zones and extracts parts and joins a holiday calendar table. The same step runs for training and for live predictions.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build date features for the UCI Bike Sharing dataset or any orders dataset with timestamps and check which features change the target the most.

### 12.2 Step-by-step implementation

1. Load a dataset with a date or timestamp column and parse it with pd.to_datetime.
2. Convert time zones if the data is stored in UTC.
3. Extract hour and day of week and month and a weekend flag.
4. Add sine and cosine encodings for hour and month.
5. Add a holiday flag from a holiday list for the right country and years.
6. Group the target by each new feature and keep the ones that show clear differences.

### 12.3 Production-ready approach

A production-ready approach wraps all date logic in one function or a scikit-learn transformer. The holiday calendar lives in a versioned file or table and is updated every year before the new year starts.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is mixing date formats. 03/04/2026 means 3 April in India but 4 March in the US. pd.to_datetime may guess wrongly so pass format or dayfirst. Another common bug is comparing a time zone aware column with a naive one which raises a TypeError in pandas.

### 13.2 Debugging techniques

If date features look wrong print the dtype and a few raw values next to the parsed values. Check df[col].dt.tz to see whether the column carries a time zone. Look at the minimum and maximum dates for impossible values such as 1970-01-01 which often means a missing value stored as zero.

### 13.3 Monitoring

Monitor the share of rows that fail to parse and the range of incoming dates. A sudden rise in NaT values usually means an upstream system changed its date format.

### 13.4 Logging

Log rows where parsing fails together with the raw string so the upstream team can fix the source.

### 13.5 Security

Exact timestamps can reveal personal routines such as when someone leaves home. If fine detail is not needed round timestamps to the hour or day before storing features.

### 13.6 Cost optimization

Date feature extraction is cheap. The main cost is string parsing so convert dates once early in the pipeline and store them in a datetime or Parquet column.

---

## 14. Summary

### 14.1 Key takeaways

- Date features turn a raw timestamp into useful parts such as hour and day of week and month.
- Flags and elapsed time features capture holidays and customer age.
- Cyclical sine and cosine encoding keeps wrap around values close together.
- Time zones and leakage are the two biggest traps.

### 14.2 Important points to remember

- Always convert raw dates to a proper datetime type before extraction.
- Convert to the local time zone that matches user behaviour.
- Use only dates known at prediction time.
- Validate date derived features against the target before keeping them.

### 14.3 Quick revision

Date features unlock weekday effects and seasonality and holiday spikes from a single timestamp column. Convert time zones first and use cyclical encoding where values wrap around. The next lesson covers text features which turn raw text into numbers a model can use.

