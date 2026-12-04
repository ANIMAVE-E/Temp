# Data Quality Assessment

*AI Engineer › Data Cleaning & Data Visualization › Data Cleaning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/data-quality-assessment

The previous lesson gave you the big picture of data cleaning and its three steps of inspection correction and verification. This lesson zooms into the first of those steps. Data quality assessment is how you measure how clean or messy a dataset really is before deciding what to fix.

![A dataset of unknown quality measured by data quality assessment to see how clean it actually is resulting in a clear picture of what needs fixing before cleaning starts](../images/data-quality-assessment/1785920012624-745909841.png)

*This is exactly what data quality assessment does: measuring a dataset's actual condition before any cleaning effort begins.*

---

## 1. Introduction

### 1.1 What is it?

Data quality assessment measures how clean a dataset actually is by checking it against a few standard dimensions such as completeness uniqueness validity consistency and accuracy. Each dimension becomes a number like 88 percent of emails present or 2 ages out of 7 impossible. Together those numbers tell you where the data is weak before any cleaning begins.

### 1.2 Why does it exist?

Data quality assessment exists because cleaning a dataset blindly wastes effort and can even make things worse. Measuring what is actually wrong first lets cleaning focus on the problems that genuinely matter and gives you a before number to compare against once the cleaning is done.

### 1.3 Why should you learn it?

Every cleaning lesson that follows in this module fixes one kind of problem. This lesson teaches you how to find out which of those problems your dataset actually has and how bad each one is. That turns cleaning from guesswork into a short prioritised list.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A doctor running tests before deciding on treatment rather than guessing at what's wrong gets a far better outcome. Data quality assessment gives a dataset that same diagnostic step before cleaning begins.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team spent days cleaning a dataset's formatting issues only to later discover the real problem was a large percentage of missing values they never measured upfront. A proper quality assessment would have caught this immediately.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Data cleaning covered in the previous lesson fixes known problems. Data quality assessment is what actually identifies those problems in the first place with real measurements instead of guesses.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Quality dimension | A specific aspect of data quality like completeness or accuracy |
| Completeness | How much of the expected data is actually present. Measured as the share of non missing values |
| Uniqueness | Whether each real world entity appears only once. Measured with the duplicate rate |
| Validity | Whether values follow the allowed rules such as an age between 0 and 120 or an email with an @ and a domain |
| Consistency | Whether the same fact is written the same way everywhere such as one spelling for a city |
| Accuracy | Whether a value matches reality. Usually checked against a trusted source |
| Quality report | A summary of measured quality issues found in a dataset |

### 3.2 Fundamental principles

Guessing means cleaning data without really knowing what is wrong with it. Data quality assessment instead measures exactly what is wrong before fixing it. A good assessment is also repeatable. You write the checks once as code and run them again after cleaning and on every new batch of data so you can see whether quality is improving or slipping.

![Guessing cleaning data without really knowing what is wrong with it compared with data quality assessment measuring exactly what is wrong before fixing it](../images/data-quality-assessment/1785920015577-286444658.png)

*This comparison shows exactly why data quality assessment matters: it replaces guessing with real measurement.*

### 3.3 Important components

- Quality dimensions the specific aspects of quality being measured.
- Rules the concrete tests for each dimension such as age must be between 0 and 120.
- Measurement calculating how well the data performs on each rule usually as a percentage or a count.
- A quality report summarizing what was found and what needs attention.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load the dataset for inspection.
> - Check it against a set of quality dimensions.
> - Measure how well the data performs on each dimension.
> - Produce a clear report of what needs fixing.

### 4.2 Internal processing

In pandas most quality measurements come from a handful of methods. isna().mean() gives the missing share per column because True counts as 1 and False as 0. duplicated() marks rows that repeat an earlier row. between() and str.contains() turn a validity rule into a True or False column and value_counts() shows every spelling of a category so inconsistencies jump out. Each measurement is just a column of True and False values that you average or count.

![Loading the dataset for inspection checking it against a set of quality dimensions measuring how well the data performs on each dimension producing a clear report of what needs fixing](../images/data-quality-assessment/1785920017288-73872554.png)

*This flow is exactly the practical process behind measuring a dataset's actual quality before cleaning it.*

### 4.3 Data flow

Common data quality dimensions include completeness or how much data is missing uniqueness or how many rows repeat validity or whether values follow the rules consistency or whether the same fact is recorded the same way and accuracy or whether values are actually correct. Accuracy is the hardest to measure from the data alone. An age of 34 passes every validity rule even if the customer is really 43. Checking accuracy usually needs a trusted reference such as a verified KYC record.

![Common data quality dimensions including completeness how much data is missing consistency whether the same fact is recorded the same way and accuracy whether values are actually correct](../images/data-quality-assessment/1785920019566-215337089.png)

*Recognizing these dimensions together is exactly what a developer needs to properly assess a dataset's quality.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A project needing to know how trustworthy its data actually is measures the dataset against defined quality dimensions. A quality report is produced showing specific problems found and cleaning effort is focused on the issues that actually matter.

![A project needing to know how trustworthy its data actually is dataset measured against defined quality dimensions quality report produced showing specific problems found cleaning effort focused on the issues that actually matter](../images/data-quality-assessment/1785920021215-908509112.png)

*This end-to-end view is exactly how data quality assessment fits into a real project needing to know how trustworthy its data actually is.*

### 5.2 Component interaction

- The next lesson covers handling missing values filling or removing gaps in the data.
- This builds directly on data cleaning covered in the previous lesson.
- It also connects to data integrity checks and data quality rules covered later in this module that build on the same quality-dimension thinking.

### 5.3 Scalability considerations

Automated quality checks scale far better than manual inspection especially for a large or frequently updated dataset. The same few lines of pandas that check eight rows also check eight million and libraries built for this can run hundreds of rules on every new file.

### 5.4 Where it fits in production

Production data pipelines run quality assessment automatically on incoming data flagging problems before they reach downstream analysis or models.

---

## 6. Examples

### 6.1 Beginner example

Counting the percentage of missing values in each column of a small customer table. This small table is used in every example below. It has a repeated row an impossible age of 250 a negative age a broken email and Delhi written three ways.

```python
import pandas as pd

customers = pd.DataFrame({
    "customer_id": [1, 2, 2, 4, 5, 6, None, 8],
    "email": ["asha@mail.com", "ravi@mail.com", "ravi@mail.com", "meena@mail",
              None, "arjun@mail.com", "kiran@mail.com", "neha@mail.com"],
    "age": [28, 34, 34, -3, 41, 250, 29, None],
    "city": ["Delhi", "Mumbai", "Mumbai", "delhi", "New Delhi", "Pune", "Pune", None],
})

missing_pct = (customers.isna().mean() * 100).round(1)
print(missing_pct)

# customer_id    12.5
# email          12.5
# age            12.5
# city           12.5
# dtype: float64
```

Each column is missing exactly one of its eight values so each shows 12.5 percent. On a real dataset these numbers vary a lot and the column with the highest share is usually the first thing to look at.

### 6.2 Intermediate example

Measuring uniqueness validity and consistency together to build a fuller quality picture.

```python
import pandas as pd

customers = pd.DataFrame({
    "customer_id": [1, 2, 2, 4, 5, 6, None, 8],
    "email": ["asha@mail.com", "ravi@mail.com", "ravi@mail.com", "meena@mail",
              None, "arjun@mail.com", "kiran@mail.com", "neha@mail.com"],
    "age": [28, 34, 34, -3, 41, 250, 29, None],
    "city": ["Delhi", "Mumbai", "Mumbai", "delhi", "New Delhi", "Pune", "Pune", None],
})

print("duplicate rows:", customers.duplicated().sum())
print("repeated customer_id values:", customers["customer_id"].dropna().duplicated().sum())

valid_age = customers["age"].between(0, 120)
print("invalid ages:", (customers["age"].notna() & ~valid_age).sum())

valid_email = customers["email"].str.contains(r"^[^@\s]+@[^@\s]+\.[a-z]+$", regex=True, na=False)
print("invalid emails:", (customers["email"].notna() & ~valid_email).sum())

print(customers["city"].value_counts(dropna=False))

# duplicate rows: 1
# repeated customer_id values: 1
# invalid ages: 2
# invalid emails: 1
# city
# Mumbai       2
# Pune         2
# Delhi        1
# delhi        1
# New Delhi    1
# NaN          1
# Name: count, dtype: int64
```

The report now says much more than missing counts. One row is a full duplicate. Two ages are impossible. One email has no domain ending. Delhi delhi and New Delhi are probably the same city written three ways which is a consistency problem for the Fixing Inconsistent Data lesson. None of these would have shown up if you only measured missing values.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A data team runs an automated quality assessment on every incoming data batch flagging any batch whose completeness or consistency falls below an acceptable threshold before it reaches production dashboards.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable function that builds a per column quality report and a short summary for the whole table.

```python
import pandas as pd


def assess_quality(df):
    report = pd.DataFrame({
        "dtype": df.dtypes.astype(str),
        "missing": df.isna().sum(),
        "completeness": (1 - df.isna().mean()).round(2),
        "unique_values": df.nunique(),
    })
    summary = {
        "rows": len(df),
        "duplicate_rows": int(df.duplicated().sum()),
        "duplicate_rate": round(float(df.duplicated().mean()), 3),
    }
    return report, summary


if __name__ == "__main__":
    customers = pd.DataFrame({
        "customer_id": [1, 2, 2, 4, 5, 6, None, 8],
        "email": ["asha@mail.com", "ravi@mail.com", "ravi@mail.com", "meena@mail",
                  None, "arjun@mail.com", "kiran@mail.com", "neha@mail.com"],
        "age": [28, 34, 34, -3, 41, 250, 29, None],
        "city": ["Delhi", "Mumbai", "Mumbai", "delhi", "New Delhi", "Pune", "Pune", None],
    })

    report, summary = assess_quality(customers)
    print(report)
    print(summary)

#                dtype  missing  completeness  unique_values
# customer_id  float64        1          0.88              6
# email            str        1          0.88              6
# age          float64        1          0.88              6
# city             str        1          0.88              5
# {'rows': 8, 'duplicate_rows': 1, 'duplicate_rate': 0.125}
```

### 7.2 Code explanation

- completeness is 1 minus the missing share so 0.88 means 88 percent of the values are present.
- unique_values counts distinct non missing values which helps spot a key column that should be fully unique but is not.
- duplicate_rate measures the fraction of rows that are exact duplicates of an earlier row. One of eight rows gives 0.125.
- dtype shows how pandas stored each column. pandas 3 shows text columns as str. Older versions show object. An age column stored as text would be a quality problem of its own.

### 7.3 Best coding practices

- Measure quality across multiple dimensions since one metric alone rarely tells the full story.
- Write each rule as code so the same assessment can run again after cleaning and on new data.
- Re-run quality assessment after cleaning confirming the cleaning steps genuinely improved the measured quality.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas providing the core tools for measuring missingness duplicates and other quality signals.
- Great Expectations and pandera for writing data quality rules as code and running them automatically.
- ydata-profiling for generating a full profiling report of a DataFrame with a single call.

### 8.2 Frameworks

Data pipeline tools such as Apache Airflow and dbt commonly include a quality assessment stage before data reaches downstream consumers. dbt for example lets you declare tests like not null and unique on table columns.

### 8.3 Tools

Data profiling tools automatically generate quality reports summarizing a dataset's completeness uniqueness and value distributions. They are a quick first look but your own rules such as a valid age range still need to be written by you.

### 8.4 When to use each

Use a quick manual check for a small one-off dataset and an automated quality pipeline for larger or recurring data.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Data quality assessment focuses cleaning effort on the problems that actually matter most.
- It gives a measurable baseline to confirm cleaning genuinely improved the data.

### 9.2 Drawbacks

- Some quality dimensions like accuracy can be harder to measure automatically than others.
- A quality report can miss a problem that doesn't fit the specific dimensions being checked.

### 9.3 Trade-offs

Data quality assessment trades some upfront measurement effort for far more focused effective cleaning afterward.

### 9.4 Common mistakes

- Skipping assessment and cleaning based on assumptions instead of actual measurements.
- Measuring only one quality dimension like missingness and missing other real problems.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice measures multiple quality dimensions and re-checks quality after cleaning to confirm real improvement.

### 10.2 Optimization techniques

Automate quality checks to run on every new batch of data rather than performing them manually each time.

### 10.3 Performance recommendations

Set clear quality thresholds for key dimensions flagging any dataset that falls below an acceptable bar automatically.

---

## 11. Where Data Quality Assessment Is Used in Practice

### 11.1 Data warehouses and dbt tests

Analytics teams that use dbt add not null unique and accepted values tests to their tables. Every scheduled run reports which tests failed before dashboards refresh.

### 11.2 Banking and payments

Transaction feeds are checked for missing amounts duplicate transaction ids and impossible values such as negative fees before they reach reconciliation and regulatory reports.

### 11.3 Machine learning training data

Before training a model teams measure missing rates label balance and duplicate rows. A spike in missing values in a new batch often explains a sudden drop in model accuracy.

### 11.4 Government and survey data

Survey and census teams publish response rates and missing value rates alongside their results so users know how complete each field is.

### 11.5 Healthcare records

Hospital data teams check that test results have valid units and ranges and that patient ids are unique before records are used for research.

### 11.6 Open source tools in industry

Tools such as Great Expectations and Amazon's open source Deequ library exist because checking quality rules on large tables is a common need across companies.

### 11.7 Production architecture

A typical production architecture runs automated quality assessment on every incoming data batch flagging issues before data reaches downstream cleaning analysis or modeling.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that measures completeness duplicate rate and age validity for a sample dataset and flags any measure that crosses a threshold.

### 12.2 Step-by-step implementation

1. Load a sample dataset with known missing values and duplicates.
2. Write a function measuring completeness for each column.
3. Write a function measuring the duplicate rate across rows.
4. Combine both measurements into one quality report.

```python
import pandas as pd

customers = pd.DataFrame({
    "customer_id": [1, 2, 2, 4, 5, 6, None, 8],
    "email": ["asha@mail.com", "ravi@mail.com", "ravi@mail.com", "meena@mail",
              None, "arjun@mail.com", "kiran@mail.com", "neha@mail.com"],
    "age": [28, 34, 34, -3, 41, 250, 29, None],
    "city": ["Delhi", "Mumbai", "Mumbai", "delhi", "New Delhi", "Pune", "Pune", None],
})

THRESHOLDS = {"completeness": 0.9, "duplicate_rate": 0.05, "validity": 0.95}


def quality_checks(df):
    results = {}
    results["completeness"] = round(float(1 - df.isna().mean().mean()), 3)
    results["duplicate_rate"] = round(float(df.duplicated().mean()), 3)
    age = df["age"].dropna()
    results["validity"] = round(float(age.between(0, 120).mean()), 3)
    return results


def flag(results):
    problems = []
    if results["completeness"] < THRESHOLDS["completeness"]:
        problems.append("completeness below 0.9")
    if results["duplicate_rate"] > THRESHOLDS["duplicate_rate"]:
        problems.append("duplicate rate above 0.05")
    if results["validity"] < THRESHOLDS["validity"]:
        problems.append("age validity below 0.95")
    return problems


results = quality_checks(customers)
print(results)
for problem in flag(results):
    print("FLAG:", problem)

# {'completeness': 0.875, 'duplicate_rate': 0.125, 'validity': 0.714}
# FLAG: completeness below 0.9
# FLAG: duplicate rate above 0.05
# FLAG: age validity below 0.95
```

Thresholds turn numbers into decisions. Here all three measures fail so this batch would be stopped and reported instead of flowing into a dashboard. The right thresholds depend on the data. A payments table might allow zero duplicates while a survey might accept 80 percent completeness on optional questions.

### 12.3 Production-ready approach

A production-ready approach automates quality checks on every new data batch sets clear thresholds and alerts when quality falls below an acceptable bar.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a quality report that looks fine because it only checked one dimension missing a real problem elsewhere.

### 13.2 Debugging techniques

When a downstream problem is traced back to bad data check whether the quality assessment actually covered the dimension that failed.

### 13.3 Monitoring

Monitor quality metrics over time watching for a gradual decline that a one-time check would miss.

### 13.4 Logging

Log quality assessment results for every data batch supporting trend analysis and debugging.

### 13.5 Security

Handle any personal information encountered during quality assessment with the same care applied elsewhere in the data pipeline.

### 13.6 Cost optimization

Catching quality problems early avoids the far larger cost of fixing bad data after it has already reached production systems.

---

## 14. Summary

### 14.1 Key takeaways

- Data quality assessment measures how clean a dataset actually is before cleaning begins.
- Completeness consistency and accuracy are common quality dimensions.
- A quality report focuses cleaning effort on the problems that genuinely matter.

### 14.2 Important points to remember

- Measure multiple quality dimensions not just one.
- Re-check quality after cleaning to confirm real improvement.
- The next lesson covers handling missing values filling or removing gaps in the data.

### 14.3 Quick revision

Data quality assessment measures a dataset against dimensions like completeness consistency and accuracy focusing cleaning effort where it matters most. The next lesson covers handling missing values filling or removing gaps in the data.

