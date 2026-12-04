# Introduction to Data Cleaning

*AI Engineer › Data Cleaning & Data Visualization › Data Cleaning* · Free

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/introduction-to-data-cleaning

This part of the course covers data cleaning and data visualization two closely related skills every data driven project depends on. This first lesson gives you the big picture of data cleaning: what kinds of problems raw data carries why they matter and the basic workflow you will follow every time. The lessons after it take each problem one at a time.

![A raw messy dataset fixed by data cleaning to remove errors gaps and inconsistencies resulting in a clean trustworthy dataset ready to work with](../images/introduction-to-data-cleaning/1785919911403-121659360.png)

*This is exactly what data cleaning does: turning a raw messy dataset into one genuinely ready to analyze or model.*

---

## 1. Introduction

### 1.1 What is it?

Data cleaning is the process of finding and fixing errors gaps and inconsistencies in raw data so that it becomes reliable enough to analyse or to train a model on. It covers removing repeated rows filling or dropping missing values making the same fact look the same everywhere such as one spelling for a city fixing wrong data types and catching values that are simply impossible such as an age of 250.

### 1.2 Why does it exist?

Data cleaning exists because real world data is almost never perfect. People type the same city three different ways forms get submitted twice sensors drop readings and two systems store dates in different formats. None of these problems announce themselves. A duplicate order quietly doubles revenue in a report and a missing value quietly turns an average into nonsense.

### 1.3 Why should you learn it?

Every other skill in this part of the course and in machine learning generally assumes a reasonably clean dataset to start from. The old saying garbage in garbage out is very literal here. A model trained on messy data learns the mess. Surveys of working data scientists such as Anaconda's yearly State of Data Science report keep finding that loading and cleaning data takes a large share of their time so this is a skill you will use every week.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Sorting through a messy stack of paperwork throwing out duplicates and fixing obviously wrong entries before filing it away is exactly what data cleaning does for a dataset before it gets used.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team built a sales report from raw customer data only to find the numbers were wrong because of duplicate customer records and inconsistent date formats. Cleaning the data first would have caught this before it reached decision-makers.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Every visualization every statistic and every trained model in this category depends entirely on the quality of the underlying data. Data cleaning is what makes that foundation trustworthy.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Raw data | Data in its original unprocessed form often messy |
| Missing value | A gap where a piece of data should exist but does not. pandas shows it as NaN None or NaT for dates |
| Duplicate record | The same entry appearing more than once in a dataset |
| Inconsistent formatting | The same fact written different ways such as Bangalore and Bengaluru or 03/01/2024 and 2024-01-03 |
| Invalid value | A value that cannot be true such as a negative quantity or an age of 250 |
| Wrong data type | Numbers or dates stored as text so maths and sorting do not work properly |

### 3.2 Fundamental principles

Raw data is full of missing values duplicates and inconsistencies. Cleaned data is consistent complete enough for the task and stored in the right types. Two principles guide every cleaning step. First never edit the original raw data in place. Keep it and produce a cleaned copy so you can always start again. Second every change should be a deliberate decision you can explain. Dropping a row filling a gap and renaming a category all change what your analysis will say.

![Raw data being full of missing values duplicates and inconsistencies compared with cleaned data being consistent complete and ready for analysis or modeling](../images/introduction-to-data-cleaning/1785919913353-779001906.png)

*This comparison shows exactly what data cleaning changes: turning unreliable raw data into something genuinely usable.*

### 3.3 Important components

- Inspection examining the data to find where it is messy or incomplete using tools like info isna duplicated and value_counts.
- Correction actually fixing the specific problems found during inspection by dropping filling converting or standardising values.
- Verification confirming the cleaned data is genuinely ready to use by checking row counts types and value ranges again after the fixes.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect raw data from one or more sources.
> - Inspect the data for errors gaps and inconsistencies.
> - Apply cleaning steps to fix what was found.
> - Verify the cleaned data is genuinely ready to use.

### 4.2 Internal processing

Inside pandas almost every cleaning method returns a new DataFrame rather than changing the old one. That is why cleaning code is written as df = df.drop_duplicates() and why it is easy to keep the raw table around next to the cleaned one. Each step takes a table in and hands a slightly cleaner table out so the whole process is a chain of small steps you can run again on tomorrow's data.

![Collecting raw data from one or more sources inspecting the data for errors gaps and inconsistencies applying cleaning steps to fix what was found verifying the cleaned data is genuinely ready to use](../images/introduction-to-data-cleaning/1785919915101-207810751.png)

*This flow is exactly the practical process behind turning raw data into something reliable.*

### 4.3 Data flow

Common problems data cleaning fixes include missing values where data should exist duplicate records where the same entry appears more than once and inconsistent formatting where the same fact is written different ways. A typical Indian customer table shows all three at once: a phone number written as +91 98765 43210 in one row and 9876543210 in another the same customer signed up twice and the city typed as Mumbai mumbai and Bombay.

![Common problems data cleaning fixes including missing values gaps left where data should exist duplicate records the same entry appearing more than once and inconsistent formatting the same fact written different ways](../images/introduction-to-data-cleaning/1785919916898-667586129.png)

*Recognizing these problems together is exactly what a developer needs to know what data cleaning is actually solving.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A project needing reliable trustworthy data inspects and cleans raw data before any analysis or modeling. The cleaned data is stored and used as the foundation for later work and analysis and models are built on genuinely trustworthy data.

![A project needing reliable trustworthy data raw data inspected and cleaned before any analysis or modeling cleaned data stored and used as the foundation for later work analysis and models built on genuinely trustworthy data](../images/introduction-to-data-cleaning/1785919918473-76117104.png)

*This end-to-end view is exactly how data cleaning fits into a real project needing reliable trustworthy data.*

### 5.2 Component interaction

- The next lesson covers data quality assessment measuring how clean a dataset actually is.
- Later lessons in this module take each problem on its own: duplicates inconsistent data invalid values outliers data types strings dates and nulls.
- Every visualization technique later in this part of the course depends on it since a chart is only as trustworthy as the data behind it.
- Feature engineering and model training later in the course also depend on clean input data.

### 5.3 Scalability considerations

Cleaning a small dataset by hand is manageable but a large or frequently updated dataset needs automated repeatable cleaning steps to stay reliable over time. Writing the steps as a Python function means the same rules run on ten rows or ten million rows and on every new file that arrives.

### 5.4 Where it fits in production

Production data pipelines run cleaning steps automatically on every new batch of data ensuring downstream analysis and models always work with trustworthy input.

---

## 6. Examples

### 6.1 Beginner example

Removing a handful of duplicate rows from a small table of customer records. duplicated tells you how many rows repeat an earlier row and drop_duplicates removes them.

```python
import pandas as pd

customers = pd.DataFrame({
    "name": ["Asha", "Ravi", "Asha", "Meena"],
    "city": ["Pune", "Delhi", "Pune", "Chennai"],
})

print(customers.duplicated().sum())
print(customers.drop_duplicates())

# 1
#     name     city
# 0   Asha     Pune
# 1   Ravi    Delhi
# 3  Meena  Chennai
```

Row 2 was an exact copy of row 0 so it is gone. Notice that the index keeps its original labels 0 1 and 3. That is normal and handy because you can see which row was removed.

### 6.2 Intermediate example

Fixing inconsistent city names and filling one missing order amount in a small orders table. The city column has stray spaces mixed case and an old city name.

```python
import pandas as pd

orders = pd.DataFrame({
    "city": [" Mumbai", "mumbai", "Bengaluru", "Bangalore", None],
    "amount": [499, None, 1299, 899, 250],
})

orders["city"] = orders["city"].str.strip().str.title().replace({"Bangalore": "Bengaluru"})
orders["amount"] = orders["amount"].fillna(orders["amount"].median())

print(orders)
print(orders["city"].value_counts(dropna=False))

#         city  amount
# 0     Mumbai   499.0
# 1     Mumbai   699.0
# 2  Bengaluru  1299.0
# 3  Bengaluru   899.0
# 4        NaN   250.0
# city
# Mumbai       2
# Bengaluru    2
# NaN          1
# Name: count, dtype: int64
```

strip removes the leading space title makes the case consistent and replace maps the old name to the new one so four messy values collapse into two clean cities. The missing amount is filled with the median of the other four amounts which is 699. The missing city is left as NaN on purpose since guessing a city would be inventing data. Later lessons cover when to fill and when to leave a gap.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An online store loads every night's order export into its warehouse. Before the data reaches the sales dashboards an automated job removes duplicate orders created by payment retries standardises date and currency formats and rejects rows with no customer id. The job also records how many rows each rule touched so a sudden jump is noticed the next morning.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example of the basic cleaning steps using pandas. The dates come in two formats an ISO date like 2024-01-01 and a day first Indian style date like 03/01/2024 which means 3 January.

```python
import pandas as pd


def clean_dataset(df):
    df = df.copy()
    df = df.drop_duplicates()
    df = df.dropna(subset=["customer_id"])
    df["customer_id"] = df["customer_id"].astype(int)

    iso = pd.to_datetime(df["signup_date"], format="%Y-%m-%d", errors="coerce")
    day_first = pd.to_datetime(df["signup_date"], format="%d/%m/%Y", errors="coerce")
    df["signup_date"] = iso.fillna(day_first)
    return df


if __name__ == "__main__":
    raw_data = pd.DataFrame({
        "customer_id": [1, 2, 2, 3, None],
        "signup_date": ["2024-01-01", "2024-01-02", "2024-01-02", "03/01/2024", "2024-01-05"],
    })
    print("Before cleaning:")
    print(raw_data)

    cleaned_data = clean_dataset(raw_data)
    print("\nAfter cleaning:")
    print(cleaned_data)
    print(len(raw_data), "rows before and", len(cleaned_data), "rows after")

# Before cleaning:
#    customer_id signup_date
# 0          1.0  2024-01-01
# 1          2.0  2024-01-02
# 2          2.0  2024-01-02
# 3          3.0  03/01/2024
# 4          NaN  2024-01-05
#
# After cleaning:
#    customer_id signup_date
# 0            1  2024-01-01
# 1            2  2024-01-02
# 3            3  2024-01-03
# 5 rows before and 3 rows after
```

### 7.2 Code explanation

- df.copy() makes sure the function never changes the caller's raw DataFrame.
- drop_duplicates removes rows that are exact repeats of an earlier row so the second customer 2 row disappears.
- dropna(subset=["customer_id"]) removes rows missing a required field. Once the NaN is gone the column can become a proper integer again.
- Each pd.to_datetime call parses one known format and turns anything that does not match into NaT. fillna then combines the two so every date ends up as a real datetime.
- A single pd.to_datetime call without a format would infer the format from the first value and silently turn 03/01/2024 into NaT. Telling pandas the formats you expect is safer than letting it guess.

### 7.3 Best coding practices

- Inspect a dataset before cleaning it understanding what problems actually exist rather than guessing.
- Keep a copy of the original raw data since cleaning steps should always be reproducible and reversible.
- Print or log row counts before and after every step that can drop rows.
- Be explicit about date formats. 03/01/2024 is 3 January in India and 1 March in the United States.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas the standard Python library for loading inspecting and cleaning tabular data.
- NumPy providing efficient numerical operations often used alongside pandas during cleaning.
- Polars a newer DataFrame library with a similar job that is popular for very large files.
- pandera and Great Expectations for writing rules that check data automatically which you will meet in the data validation lessons.

### 8.2 Frameworks

Data pipeline and orchestration tools such as Apache Airflow or dbt commonly run cleaning steps as an automated stage before data reaches analysis or modeling.

### 8.3 Tools

Spreadsheet tools such as Excel and Google Sheets and OpenRefine are commonly used for quick manual cleaning of small datasets before moving to a programmatic approach for larger ones.

### 8.4 When to use each

Use manual spreadsheet-based cleaning for small one-off datasets and programmatic cleaning with pandas for larger or recurring datasets.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Data cleaning makes every downstream analysis visualization and model meaningfully more trustworthy.
- It catches problems early before they quietly corrupt a report or a trained model.

### 9.2 Drawbacks

- Cleaning can be time-consuming especially for a large or particularly messy dataset.
- Overly aggressive cleaning can accidentally remove genuinely valid unusual data.

### 9.3 Trade-offs

Data cleaning trades some upfront time investment for significantly more trustworthy results in every step that follows.

### 9.4 Common mistakes

- Skipping inspection and cleaning blindly without understanding what problems actually exist.
- Removing unusual but genuinely valid data by mistaking it for an error.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice inspects data thoroughly before cleaning it and keeps cleaning steps reproducible and well-documented.

### 10.2 Optimization techniques

Automate repeatable cleaning steps into a pipeline rather than manually repeating the same fixes on every new batch of data.

### 10.3 Performance recommendations

Profile a large dataset's specific problems before choosing cleaning steps rather than applying a generic checklist blindly.

---

## 11. Where Data Cleaning Shows Up in Practice

### 11.1 E-commerce orders

Order exports often contain duplicate orders from payment retries and addresses typed in many styles. Cleaning them is a daily job before sales and delivery reports are built.

### 11.2 Banking and KYC records

Banks match customer records across branches and apps. Names spelt differently and PAN or phone numbers in different formats must be standardised before records can be matched.

### 11.3 Healthcare data

Hospital records mix units such as kilograms and pounds and leave many fields blank. Researchers clean them carefully because a wrong unit can change a diagnosis study.

### 11.4 Ride hailing and GPS traces

Location data has jumps where a phone briefly reported a point far away. These impossible points are removed before trips are measured or fares are analysed.

### 11.5 Streaming and app logs

Event logs from apps contain repeated events when a phone retries a request and timestamps in different time zones. Both must be fixed before counting daily active users.

### 11.6 Public and open datasets

Government open data portals and Kaggle datasets are a great place to practise. Almost every one of them needs some cleaning before it can be analysed.

### 11.7 Production architecture

A typical production architecture runs automated cleaning as an early pipeline stage storing verified cleaned data for every downstream analysis and modeling task to rely on.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small script that cleans a sample dataset containing duplicates missing values and inconsistent dates.

### 12.2 Step-by-step implementation

1. Load a sample dataset with known duplicates missing values and inconsistent dates.
2. Write a function removing duplicate rows.
3. Write a function handling missing values in a required field.
4. Write a function standardizing inconsistent date formats.

```python
import pandas as pd

raw = pd.DataFrame({
    "order_id": [101, 102, 102, 103, 104, 105],
    "customer_id": [1, 2, 2, None, 4, 5],
    "order_date": ["2024-03-01", "2024-03-02", "2024-03-02", "2024-03-02", "05/03/2024", "not known"],
    "amount": [450, 1200, 1200, 300, 999, 150],
})


def log_step(name, before, after):
    print(f"{name}: {len(before)} -> {len(after)} rows")


def clean_orders(raw):
    df = raw.copy()

    step = df.drop_duplicates()
    log_step("drop duplicates", df, step)
    df = step

    step = df.dropna(subset=["customer_id"])
    log_step("drop missing customer_id", df, step)
    df = step.copy()

    iso = pd.to_datetime(df["order_date"], format="%Y-%m-%d", errors="coerce")
    day_first = pd.to_datetime(df["order_date"], format="%d/%m/%Y", errors="coerce")
    df["order_date"] = iso.fillna(day_first)
    print("unparseable dates:", df["order_date"].isna().sum())

    df["customer_id"] = df["customer_id"].astype(int)
    return df


clean = clean_orders(raw)
print(clean)

# drop duplicates: 6 -> 5 rows
# drop missing customer_id: 5 -> 4 rows
# unparseable dates: 1
#    order_id  customer_id order_date  amount
# 0       101            1 2024-03-01     450
# 1       102            2 2024-03-02    1200
# 4       104            4 2024-03-05     999
# 5       105            5        NaT     150
```

The log lines tell the whole story. One duplicate order was dropped one order without a customer was dropped and one date could not be parsed. The unparseable date is kept as NaT and counted rather than silently thrown away so someone can decide what to do with it.

### 12.3 Production-ready approach

A production-ready approach automates cleaning steps into a repeatable pipeline keeps the original raw data and logs exactly what was changed.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is silently dropping far more rows than expected because a cleaning step was too aggressive. Calling dropna() with no subset drops a row if any column is missing which on a wide table can remove most of the data.

### 13.2 Debugging techniques

When cleaning removes more data than expected check exactly which rows were dropped and why comparing before and after row counts.

### 13.3 Monitoring

Monitor how many rows are removed or modified at each cleaning step watching for unexpected spikes over time.

### 13.4 Logging

Log the number of rows affected by each cleaning step supporting debugging of unexpected data loss.

### 13.5 Security

Handle raw data containing personal information carefully during cleaning since intermediate copies can also need the same privacy protections.

### 13.6 Cost optimization

Automate cleaning steps once rather than repeating manual cleaning work every time new data arrives.

---

## 14. Summary

### 14.1 Key takeaways

- Data cleaning fixes errors gaps and inconsistencies in raw data.
- Inspection correction and verification are its core steps.
- Clean data is the foundation every later analysis visualization and model depends on.

### 14.2 Important points to remember

- Inspect data before cleaning it rather than guessing at problems.
- Keep the original raw data and make cleaning steps reproducible.
- The next lesson covers data quality assessment measuring how clean a dataset actually is.

### 14.3 Quick revision

Data cleaning fixes errors gaps and inconsistencies in raw data turning it into a trustworthy foundation for analysis and modeling. The next lesson covers data quality assessment measuring how clean a dataset actually is.

