# Data Quality

*AI Engineer › Machine Learning Fundamentals › Data Collection & Understanding* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/data-quality

The previous lesson covered knowing where your data comes from. This lesson covers the natural next question: is that data actually good enough to use?

![Clean accurate data compared with missing or incorrect data both feeding into data quality](../images/data-quality/1785841415564-419317426.png)

*This comparison is exactly what data quality is about: how clean accurate and reliable the underlying data actually is.*

---

## 1. Introduction

### 1.1 What is it?

Data quality describes how accurate complete consistent and valid your data is. You measure it before you use the data to train a model so that problems are found early.

### 1.2 Why does it exist?

Real-world data is rarely perfect. Data quality checks exist to catch problems like missing or wrong values before they quietly damage a model.

### 1.3 Why should you learn it?

A model trained on poor quality data will make poor predictions no matter how good the algorithm is. People sum this up as garbage in garbage out. On real projects a large share of the work goes into finding and fixing data problems rather than into choosing an algorithm.

> 💡 **A quick picture**
> 
> Imagine an online store in Pune with 10,000 customer rows. 800 rows have no age. 150 rows are the same customer typed twice. 12 rows say the customer is minus 5 years old. City is written as Mumbai mumbai and Bombay. Every one of these is a data quality problem and this lesson shows how to find each one with a few lines of pandas.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Baking a cake with expired ingredients ruins the result no matter how carefully you follow the recipe. Training a model on poor-quality data works the same way. No algorithm can fix bad data on its own.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A company's customer database has many rows with missing ages and a few rows with impossible values like a negative age. These issues need to be caught before the data ever reaches a model.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without checking data quality a team might spend significant time tuning a model only to discover the real problem was messy data all along.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Missing value | A cell with no recorded value. pandas shows it as NaN or None |
| Duplicate row | The same example recorded more than once |
| Inconsistent value | The same thing written in different ways such as Mumbai and mumbai |
| Invalid value | A value that is impossible or clearly wrong like a negative age |
| Wrong data type | A number stored as text such as 1,200 with a comma so maths on it fails |

### 3.2 Fundamental principles

A model can only learn as well as the data it is given. Checking data quality early catches problems before they quietly spread through every later step.

Teams usually judge data quality along a few standard dimensions. Each dimension answers one simple question and has a matching check you can write in code.

| Dimension | Question it answers | Example check |
|---|---|---|
| Completeness | Is every expected value present? | Percentage of missing values per column |
| Uniqueness | Is each real world thing recorded once? | Count of duplicate customer IDs |
| Validity | Does each value follow the rules? | Age between 0 and 120 |
| Consistency | Is the same fact written the same way everywhere? | City names in one spelling and one case |
| Accuracy | Does the value match reality? | Spot check a sample against the source system |
| Timeliness | Is the data recent enough? | Latest order date is from today |

![Missing values duplicate rows and inconsistent or wrong values common data quality issues](../images/data-quality/1785739494025-755137342.png)

*These three issues are the ones you will meet most often in real projects. Checking for them should become a habit.*

### 3.3 Important components

- Missing values that need to be found and handled.
- Duplicate rows that need to be identified and removed.
- Invalid or inconsistent values that need to be caught and corrected.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Check for missing values across every column in your data.
> - Check for duplicate rows that might have been recorded by mistake.
> - Check for impossible or clearly wrong values like a negative price.
> - Decide how to handle each issue found whether by fixing removing or flagging it.

### 4.2 Internal processing

![Bad data going into training the model learning bad patterns and predictions coming out unreliable](../images/data-quality/1785739495817-220645006.png)

*This is exactly why data quality checks matter so much. A model faithfully learns whatever pattern its data actually shows it good or bad.*

In pandas a missing number is stored as NaN which stands for not a number. Any maths with NaN gives NaN so one missing value can silently spread through a sum or an average. Functions such as isna() return True or False for every cell so you can count the problems. duplicated() compares each row with the rows above it and marks repeats as True. By default the first copy is kept and later copies are flagged.

### 4.3 Data flow

Raw data should pass through quality checks before it ever reaches model training catching problems as early as possible in the pipeline.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers catching obviously bad or messy values. The next lesson covers a subtler related problem: data leakage.

![This lesson covering catching bad or messy values with the next lesson covering a subtler problem data leakage](../images/data-quality/1785739497330-353314714.png)

*Data quality and data leakage are closely related concerns both covered back to back in this module.*

### 5.2 Component interaction

- Raw data from the sources covered in the previous lesson feeds directly into these quality checks.
- Clean data resulting from these checks feeds into the feature engineering steps covered in Module 4.
- Quality issues found here often need to be fixed at the original data source not just patched later.

### 5.3 Scalability considerations

Quality checks need to run efficiently even on very large datasets since manually inspecting every row is not realistic at scale. On a few million rows pandas is fine. For billions of rows teams run the same checks inside Spark or the data warehouse using SQL or a library like Deequ.

### 5.4 Where it fits in production

Production pipelines commonly run automated data quality checks continuously catching new issues as fresh data arrives.

---

## 6. Examples

### 6.1 Beginner example

The first check on any new dataset is how much is missing in each column. Looking at the percentage instead of the raw count tells you whether a column is usable at all.

```python
import pandas as pd
import numpy as np

students = pd.DataFrame({
    "name": ["Asha", "Ravi", "Meera", "Kabir", "Isha"],
    "marks": [78, np.nan, 91, 64, np.nan],
    "city": ["Pune", "Delhi", None, "Delhi", "Pune"]
})

missing_percent = students.isna().mean() * 100
print(missing_percent)
```

Running this prints:

```text
name      0.0
marks    40.0
city     20.0
dtype: float64
```

Here marks is 40 percent missing because 2 of the 5 values are empty. A column that is 90 percent empty is usually dropped while a column that is 5 percent empty is usually filled in. Filling in missing values is covered in detail in the data cleaning lessons.

### 6.2 Intermediate example

Exact duplicates are easy to find. Real duplicates are harder because the same customer is often typed twice with different case or extra spaces. Normalising the text first and then checking a key column catches them.

```python
import pandas as pd

customers = pd.DataFrame({
    "email": ["asha@mail.com", "ASHA@mail.com ", "ravi@mail.com", "meera@mail.com"],
    "city": ["Mumbai", "mumbai", "Bombay", "Chennai"],
    "spend": ["1,200", "1,200", "850", "abc"]
})

print("Exact duplicate rows:", customers.duplicated().sum())

customers["email"] = customers["email"].str.strip().str.lower()
customers["city"] = customers["city"].str.strip().str.title().replace({"Bombay": "Mumbai"})
customers["spend"] = pd.to_numeric(customers["spend"].str.replace(",", ""), errors="coerce")

print("Duplicate emails after cleaning:", customers.duplicated(subset="email").sum())
print(customers.drop_duplicates(subset="email"))
```

Running this prints:

```text
Exact duplicate rows: 0
Duplicate emails after cleaning: 1
            email     city   spend
0   asha@mail.com   Mumbai  1200.0
2   ravi@mail.com   Mumbai   850.0
3  meera@mail.com  Chennai     NaN
```

The exact check finds nothing because the two Asha rows differ in case and spacing. After cleaning the email column the duplicate shows up. The value abc could not be turned into a number so to_numeric with errors set to coerce turned it into NaN. That row now shows up in the missing value check instead of breaking your maths later.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> UPI and card payment systems retry a request when the network is slow. If the retry is not handled carefully the same transaction can land in the data twice. A fraud model trained on such data would learn that some customers pay twice in a second which is not real behaviour. Payment teams therefore check transaction IDs for duplicates and amounts for impossible values before the data is used for training.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example checking a small dataset for common quality issues.

```python
import pandas as pd
import numpy as np

data = pd.DataFrame({
    "customer_id": [1, 2, 2, 3, 4],
    "age": [25, 34, 34, -5, np.nan],
    "purchase_amount": [1200, 3400, 3400, 890, 2100]
})

print("Missing values per column:")
print(data.isnull().sum())

print("Number of duplicate rows:", data.duplicated().sum())

invalid_ages = data[data["age"] < 0]
print("Rows with invalid age:")
print(invalid_ages)
```

Running this prints:

```text
Missing values per column:
customer_id        0
age                1
purchase_amount    0
dtype: int64
Number of duplicate rows: 1
Rows with invalid age:
   customer_id  age  purchase_amount
3            3 -5.0              890
```

### 7.2 Code explanation

- isnull().sum() counts missing values in every column at once. isnull() and isna() are the same function with two names.
- duplicated().sum() counts rows that exactly repeat an earlier row. Here customer 2 appears twice so the count is 1.
- Filtering for age less than zero catches an obviously invalid value. The missing age of customer 4 is not caught by this filter because NaN compared with 0 is always False. That is why the missing value check and the invalid value check are separate steps.

### 7.3 Best coding practices

- Run these three checks missing values duplicates and invalid values on every new dataset before using it.
- Decide on a clear documented plan for handling each issue you find.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas gives built in tools such as isna() duplicated() describe() and value_counts() for quick checks.
- Great Expectations lets you write checks such as this column must not be null and run them on every new batch of data.
- pandera lets you declare a schema for a DataFrame with types and allowed ranges and raises an error when data breaks it.
- ydata-profiling (earlier called pandas-profiling) builds a full HTML report of missing values duplicates and distributions in one call.
- Deequ from AWS Labs runs data quality checks on Spark for very large datasets.

### 8.2 Frameworks

pandas provides the core functions used throughout this course for basic data quality checking.

### 8.3 Tools

Data quality monitoring tools such as Great Expectations checkpoints and Soda can run checks on a schedule and alert the team when fresh data fails a rule.

### 8.4 When to use each

Use plain pandas checks when you are exploring a new dataset. Move to pandera or Great Expectations when the same checks must run again and again in a pipeline. Use Spark based tools like Deequ when the data no longer fits on one machine. The next lesson covers Data Leakage which is a subtler but equally serious problem.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches serious problems before they quietly damage a trained model.
- Builds real confidence in the data underlying your entire project.

### 9.2 Drawbacks

- Thorough quality checking takes real time and effort.
- Some quality issues are subtle and easy to miss even with careful checking.

### 9.3 Trade-offs

Time spent on data quality checks trades some upfront effort for a far more reliable model later a trade that almost always pays off.

### 9.4 Common mistakes

- Skipping quality checks because a dataset looks fine at a quick glance.
- Fixing a data quality issue without understanding why it happened in the first place.

---

## 10. Best Practices

### 10.1 Industry standards

Always run systematic quality checks on new data never relying on a quick visual glance alone.

### 10.2 Optimization techniques

Automate common quality checks so they run consistently every time new data arrives.

### 10.3 Performance recommendations

Fix data quality issues as close to their source as possible rather than repeatedly patching them downstream.

---

## 11. Real Company Usage

### 11.1 Google

Google built TensorFlow Data Validation as part of TFX. It computes statistics for each feature and compares new data against an expected schema to flag missing features and unexpected values. Google described this approach in its paper Data Validation for Machine Learning.

### 11.2 OpenAI

The GPT-3 paper explains that OpenAI filtered Common Crawl web data for quality and removed near duplicate documents before training. Duplicate and low quality text was found to hurt the model.

### 11.3 Meta

Meta's LLaMA paper describes a cleaning pipeline for web text that removes duplicate lines and documents and filters out low quality pages before training.

### 11.4 Netflix

Streaming services like Netflix depend on huge streams of playback events. Events that arrive twice or with missing fields are a common problem in such pipelines so they must be validated before they feed recommendation models.

### 11.5 Amazon

Amazon open sourced Deequ through AWS Labs. It lets teams write unit tests for data such as completeness and uniqueness checks and run them on Spark at very large scale.

### 11.6 Microsoft

Microsoft offers data quality rules and scoring in Microsoft Purview so teams can track the completeness and validity of their data assets over time.

### 11.7 Production architecture

Production pipelines commonly include automated data quality checks as a required gate before data can move to the next stage.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Check a real dataset for missing values duplicates and invalid entries then decide how to handle each issue. The Kaggle Titanic training file is a good start. Its Age Cabin and Embarked columns all have missing values and Cabin is mostly empty.

### 12.2 Step-by-step implementation

1. Load a real dataset and check for missing values in every column.
2. Check for duplicate rows and examine a few if any are found.
3. Look for any values that seem impossible or clearly wrong.
4. Write a short plan for how you would handle each issue you found.

### 12.3 Production-ready approach

A production-ready approach automates these quality checks alerting the team immediately whenever new data fails to meet expected standards.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is assuming a dataset is clean simply because it loaded without an error without actually checking its contents.

### 13.2 Debugging techniques

If a model behaves strangely revisit the original data quality checks to confirm nothing was missed.

### 13.3 Monitoring

Track data quality metrics over time watching for any sudden increase in missing values or invalid entries.

### 13.4 Logging

Log the results of every data quality check keeping a clear record of what was found and how it was handled.

### 13.5 Security

Be careful when correcting data quality issues involving sensitive information keeping proper access controls in place.

### 13.6 Cost optimization

Catching data quality issues early is far cheaper than discovering them after a model has already been deployed.

---

## 14. Summary

### 14.1 Key takeaways

- Data quality means checking whether your data is accurate complete and consistent.
- Missing values duplicates and invalid entries are the most common issues to check for.
- A model can only be as good as the data it was trained on.

### 14.2 Important points to remember

- Always run systematic quality checks before using new data.
- Fix issues as close to their source as possible.
- Data quality problems are often the real cause behind a poorly performing model.

### 14.3 Quick revision

Data quality means checking your data for missing values duplicates wrong types and invalid entries before ever training a model on it. The next lesson covers Data Leakage which is a subtler problem where information that should not be available sneaks into training.

