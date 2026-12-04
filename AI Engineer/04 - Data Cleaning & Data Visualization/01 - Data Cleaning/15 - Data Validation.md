# Data Validation

*AI Engineer › Data Cleaning & Data Visualization › Data Cleaning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/data-validation

The previous lesson covered feature standardization putting numeric features on one comparable scale. This lesson covers data validation. It is the step where you check every column and every row against written rules before the data is used for analysis or training.

![A prepared dataset checked against a set of correctness rules confirmed genuinely ready for training](../images/data-validation/1785860091373-428079953.png)

*This is what data validation does: it checks the data against explicit rules before anything downstream is allowed to use it.*

---

## 1. Introduction

### 1.1 What is it?

Data validation is the process of checking a dataset against a set of rules that describe what correct data looks like. Rules cover the schema such as which columns must exist and what type each one has. They also cover the values such as required fields and allowed ranges and allowed categories and text patterns. The result is a pass or a clear list of every row that broke a rule.

### 1.2 Why does it exist?

It exists because cleaning code can only fix the problems you already know about. A new export can add a column or rename one or change a unit. Without validation those changes flow quietly into reports and models. Validation turns "I think the data is fine" into "these rules passed on this file".

### 1.3 Why should you learn it?

Validation sits after the cleaning steps you have learned so far in this module. It checks that missing markers were unified and types were converted and values were standardized. If something slipped through it stops the data before it reaches a dashboard or a model.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A pilot runs through a pre-flight checklist even after the ground crew has prepared the plane. The checklist does not fix anything. It confirms that every item is in the state it should be. Data validation is that checklist for a dataset.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An online store in Bengaluru retrained its delivery time model every week. One week the logistics team changed the distance column from kilometres to metres. Every value was now 1000 times bigger. The model trained without errors and its predictions became useless. A simple range rule saying distance must be between 0 and 100 would have stopped that file on day one.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Each earlier lesson in this module fixes one kind of problem. Validation is the explicit check that all of those fixes actually worked on this particular file. It also catches new problems that no cleaning step was written for.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Schema | The expected columns and their data types |
| Validation rule | One specific check such as amount must be greater than 0 |
| Validation gate | The point where data only moves on if the rules pass |
| Violation report | The list of rows and rules that failed so someone can fix the source |

### 3.2 Fundamental principles

Assuming data is ready is a guess. Validating it gives a recorded result. Validation also works at two levels. Schema checks look at the table as a whole such as missing columns or a wrong dtype. Value checks look at each row such as a negative price or an unknown city code.

![Assuming data is ready being risky and unverified compared with validating data is ready being confirmed and verified](../images/data-validation/1785860093493-786913055.png)

*This comparison is exactly why validation matters: it replaces a hopeful assumption with an actual checked confirmation.*

### 3.3 Important components

- Schema checks confirming that every expected column exists with the expected type.
- Value checks confirming required fields are filled and values fall in allowed ranges or categories or patterns.
- A gate and a report that block bad data and say exactly which rows failed which rule.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write down the rules the data must follow.
> - Run schema checks on the whole table.
> - Run value checks on every row.
> - Pass the data on if all rules hold or stop and report the failing rows.

### 4.2 Internal processing

The rules are written once in code or config. Each new file runs through schema checks first because value checks make no sense if a column is missing. Value checks then mark each failing row. The gate looks at the result and either lets the data continue or stops the job with a report.

![A fully prepared dataset running through schema and content checks confirmed clean ready to proceed to training](../images/data-validation/1785860095058-829193764.png)

*This flow is exactly the standard validation pattern providing an explicit final confirmation before committing to training.*

### 4.3 Data flow

Common validation checks include required columns being present and having the right type. Required fields must not be empty. Numbers must fall in a sensible range. Categories must come from an allowed set. Text such as an Indian PIN code must match a pattern of exactly six digits. Keys such as order_id must be unique.

![Common validation checks including schema conformance no missing required fields and label values within an expected range](../images/data-validation/1785860096746-766539794.png)

*These are exactly the kinds of checks a real validation step typically applies before training is allowed to proceed.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Cleaned data passes through a validation gate. If every rule passes the data moves on to analysis or training. If any rule fails the data is held back and a report goes to the owner of the source so it can be fixed.

![A prepared dataset passing through a validation gate proceeding if checks pass or sent back for correction if they fail](../images/data-validation/1785860099312-328332098.png)

*This end-to-end view shows where data validation sits: between the cleaning steps and every consumer of the data.*

### 5.2 Component interaction

- The next lesson covers data integrity checks which look at relationships between fields and tables such as an order pointing to a customer that exists.
- This builds on handling invalid values and data type conversion covered earlier in this module since validation confirms those fixes held.
- It connects to Pydantic in the FastAPI course later where the same kind of rules validate each incoming API request.

### 5.3 Scalability considerations

Write checks as vectorised pandas operations so they run on the whole column at once. For datasets too large for one machine the same rules can run on Spark with tools such as Deequ.

### 5.4 Where it fits in production

In production the gate runs automatically right after ingestion. A failed check stops the job and the downstream tables keep the last good version.

---

## 6. Examples

### 6.1 Beginner example

Checking that every row has a non empty customer name and a valid email address.

```python
import pandas as pd

customers = pd.DataFrame({
    "name": ["Asha", "", "Ravi"],
    "email": ["asha@example.com", "kiran@example.com", "ravi.example.com"],
})

name_ok = customers["name"].str.strip() != ""
email_ok = customers["email"].str.contains(r"^[^@\s]+@[^@\s]+\.[^@\s]+$", regex=True)

print(customers[~(name_ok & email_ok)])

```

Output:

```text
   name              email
1        kiran@example.com
2  Ravi   ravi.example.com
```

Each rule is one boolean Series. Combining them with & and printing the rows where the result is False gives a direct list of bad rows. The second row has a blank name and the third has no @ in the email.

### 6.2 Intermediate example

Validating each record with Pydantic. This is useful when data arrives as JSON rows from an API or a form.

```python
from typing import Literal

from pydantic import BaseModel, Field, ValidationError


class Order(BaseModel):
    order_id: int
    city: Literal["Mumbai", "Delhi", "Bengaluru"]
    amount: float = Field(gt=0)
    pincode: str = Field(pattern=r"^[1-9][0-9]{5}$")


rows = [
    {"order_id": 1, "city": "Mumbai", "amount": 499.0, "pincode": "400001"},
    {"order_id": 2, "city": "Chennai", "amount": -20, "pincode": "60001"},
]

for row in rows:
    try:
        Order(**row)
        print(row["order_id"], "valid")
    except ValidationError as error:
        for problem in error.errors():
            print(row["order_id"], problem["loc"][0], problem["type"])

```

Output:

```text
1 valid
2 city literal_error
2 amount greater_than
2 pincode string_pattern_mismatch
```

The model states the rules once. Pydantic then reports every broken field in the second row together. The city is not in the allowed set. The amount is not greater than 0. The PIN code has five digits instead of six.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A retail analytics team loads daily sales files from hundreds of stores. Before any file reaches the warehouse a validation job checks the schema and that quantity is a positive whole number and store_id is in the store master list and the date is not in the future. Files that fail go to a quarantine folder with a report and the store team gets an email. Dashboards keep showing yesterday's good data instead of today's broken data.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small validation function for a whole DataFrame. It checks the schema first and then value rules and returns a report of failures.

```python
import pandas as pd

SCHEMA = {"order_id": "int64", "city": "str", "amount": "float64"}
VALID_CITIES = {"Mumbai", "Delhi", "Bengaluru"}


def validate_schema(df):
    problems = []
    for column, dtype in SCHEMA.items():
        if column not in df.columns:
            problems.append(f"missing column {column}")
        elif str(df[column].dtype) != dtype:
            problems.append(f"{column} is {df[column].dtype} not {dtype}")
    return problems


def validate_values(df):
    rules = {
        "order_id is unique": ~df["order_id"].duplicated(keep=False),
        "city is allowed": df["city"].isin(VALID_CITIES),
        "amount is positive": df["amount"] > 0,
    }
    return {name: df.index[~ok].tolist() for name, ok in rules.items() if not ok.all()}


def validate(df):
    schema_problems = validate_schema(df)
    if schema_problems:
        return False, {"schema": schema_problems}
    value_problems = validate_values(df)
    return not value_problems, value_problems


if __name__ == "__main__":
    orders = pd.DataFrame({
        "order_id": [101, 102, 102, 104],
        "city": ["Mumbai", "Pune", "Delhi", "Delhi"],
        "amount": [499.0, 250.0, 120.0, -5.0],
    })
    passed, report = validate(orders)
    print("passed:", passed)
    for rule, rows in report.items():
        print(rule, "-> rows", rows)

    broken = orders.drop(columns="amount")
    print(validate(broken))
```

Output:

```text
passed: False
order_id is unique -> rows [1, 2]
city is allowed -> rows [1]
amount is positive -> rows [3]
(False, {'schema': ['missing column amount']})

```

### 7.2 Code explanation

- SCHEMA lists the expected columns and dtypes. In pandas 3 text columns have the dtype str.
- validate_schema runs first. If a column is missing there is no point running value rules on it so validate returns early.
- validate_values builds one boolean Series per rule and keeps only the rules that failed with the index of each failing row.
- The output shows rows 1 and 2 sharing order_id 102 and Pune not being an allowed city and row 3 having a negative amount. Dropping a column produces a schema failure instead.

### 7.3 Best coding practices

- Report every failing row and rule instead of stopping at the first problem. Fixing one error at a time wastes rounds.
- Keep rules in one place such as a dictionary or a config file so they are easy to review.
- Treat a failed check as a stop for automated jobs. Let a person decide whether to override it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Pydantic validating each record against a typed model. It is the standard choice for JSON and API data.
- Pandera declaring a DataFrameSchema with a type and checks for each column of a pandas or Polars DataFrame.
- Great Expectations defining expectations such as a column must not be null and producing readable validation reports.

### 8.2 Frameworks

Data platforms such as dbt run tests like not_null and unique and accepted_values on warehouse tables after each load. Orchestrators such as Airflow can run a validation task and stop the pipeline when it fails.

### 8.3 Tools

Great Expectations can render its results as HTML Data Docs. A short report that lists the rule and the failing rows and a few sample values is usually enough for a small project.

### 8.4 When to use each

Use plain pandas checks for a small project or a notebook. Use Pydantic when data arrives one record at a time. Use Pandera or Great Expectations once you have many tables and many rules that a team must share.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Validation catches broken files before they reach reports or a training run.
- It documents what correct data means in a form that both people and code can read.
- It turns silent data changes from upstream teams into clear failures with a reason.

### 9.2 Drawbacks

- Writing and maintaining rules takes time and rules must change when the business changes.
- Overly strict rules can block a whole file over one harmless row.
- Validation only checks what you wrote down. A value can pass every rule and still be wrong.

### 9.3 Trade-offs

Data validation costs a few seconds per run and some effort to write rules. In return a bad file is stopped at the door instead of being found weeks later in a wrong report.

### 9.4 Common mistakes

- Writing rules loosely such as checking that amount is a number but not that it is positive.
- Running value checks before schema checks and getting a confusing KeyError instead of a clear missing column message.
- Silently dropping invalid rows without reporting how many were dropped.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to validate at the boundary. Data is checked when it enters your system and again before it is published to consumers.

### 10.2 Optimization techniques

Run validation automatically in the pipeline and in tests. Add a new rule every time a data bug reaches production so the same bug cannot return.

### 10.3 Performance recommendations

Make failure messages specific. A message such as "amount is positive failed on rows 3 and 17" can be fixed in minutes. A message such as "validation failed" cannot.

---

## 11. Real Company Usage

### 11.1 Google TensorFlow Data Validation

Google open sourced TensorFlow Data Validation as part of TFX. It computes statistics on training data and infers a schema. It then checks new data against that schema and flags anomalies and differences between training and serving data.

### 11.2 Amazon Deequ

Deequ is an open source library from AWS Labs that describes itself as unit tests for data. It runs checks such as completeness and uniqueness on Apache Spark. AWS Glue Data Quality is built on it.

### 11.3 Pydantic

Pydantic is the validation library behind FastAPI. It checks each request body against a typed model and returns a clear error that lists every broken field.

### 11.4 Pandera

Pandera is an open source library for validating pandas and Polars DataFrames with a schema that lists each column type and its checks.

### 11.5 Great Expectations

Great Expectations is a widely used open source data validation framework. Teams write expectations such as values must be between two numbers and run them against each new batch.

### 11.6 OpenAI fine tuning files

The OpenAI fine tuning service checks the format of an uploaded JSONL training file before it accepts a job. A file with a broken line or a missing messages field is rejected up front.

### 11.7 Production architecture

A typical production setup runs schema and value checks right after ingestion. Passing data is published. Failing data goes to a quarantine area with a report and an alert to the owner of the source.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a validation gate for a sample orders CSV that prints a clear report and exits with an error code when a rule fails.

### 12.2 Step-by-step implementation

1. Write a schema with the expected columns and dtypes and check it first.
2. Add value rules for required fields and ranges and allowed categories and a unique key.
3. Print each failed rule with its failing row numbers.
4. Call sys.exit(1) when any rule fails so a scheduler or CI job marks the run as failed.

### 12.3 Production-ready approach

A production-ready approach keeps rules in version control and runs them on every load. It quarantines failing files and alerts the source owner.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a rule that never fails because it was written against the wrong column name or because NaN slipped past a comparison. Comparisons such as amount > 0 return False for NaN so pair range rules with an explicit missing value rule.

### 13.2 Debugging techniques

Test each rule with a tiny DataFrame that should fail. If the rule does not fail on bad data it is not protecting you.

### 13.3 Monitoring

Track the pass rate of each rule over time. A rule that suddenly fails on many rows usually means an upstream change rather than random noise.

### 13.4 Logging

Log the rule name and the count of failing rows and a few row ids for every failure. That is enough to trace the problem back to its source.

### 13.5 Security

If validated data is later exported to CSV for Excel watch for text cells that start with = or + or - or @. Spreadsheet apps can run them as formulas. Validation is a good place to flag or escape such values.

### 13.6 Cost optimization

Catching a bad dataset at validation is far cheaper than discovering the same problem after a wasted training run.

---

## 14. Summary

### 14.1 Key takeaways

- Data validation checks data against explicit schema and value rules before it is used.
- Run schema checks first and then value checks and report every failing row.
- Validation should be an automatic gate in the pipeline not an occasional manual check.

### 14.2 Important points to remember

- Pair every range rule with a missing value rule because NaN fails comparisons quietly.
- Make failure messages specific so the source can be fixed fast.
- The next lesson covers data integrity checks which look at relationships between fields and tables.

### 14.3 Quick revision

Data validation checks a dataset against explicit schema and value rules and stops it before bad data reaches analysis or training. The next lesson covers data integrity checks which look at relationships between fields and tables.

