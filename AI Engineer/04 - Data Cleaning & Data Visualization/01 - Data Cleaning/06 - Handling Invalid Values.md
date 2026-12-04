# Handling Invalid Values

*AI Engineer › Data Cleaning & Data Visualization › Data Cleaning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/handling-invalid-values

The previous lesson covered fixing inconsistent data: standardizing values recorded in different formats. This lesson covers handling invalid values. That is a different problem: values that were recorded but simply don't make logical sense like a negative age.

![A value that does not make logical sense like a negative age caught and corrected by handling invalid values resulting in every value falling within a logically possible range](../images/handling-invalid-values/1785920421098-485348875.png)

*This is exactly what handling invalid values does: catching and correcting values that were recorded but don't make logical sense.*

---

## 1. Introduction

### 1.1 What is it?

Handling invalid values means finding values that were recorded but don't make logical sense for their field like a negative age and correcting or removing them.

### 1.2 Why does it exist?

Handling invalid values exists because a value can be present and even the right data type while still being logically impossible and that kind of error would slip past a simple missing-value check.

### 1.3 Why should you learn it?

Invalid values do not crash your code. A negative quantity or a discount of 140 percent flows straight into averages and model training and quietly shifts the result. Checks for missing values and duplicates will not catch them. Learning to write clear validity rules is also the first step toward the data validation and data quality rules lessons later in this module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A form listing someone's age as negative two hundred is clearly a data entry mistake not a real age. Handling invalid values catches exactly this kind of logically impossible entry in a dataset.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's average order value was thrown off because a small number of orders had a negative price due to a data entry bug. Catching and correcting those invalid values fixed the average.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Fixing inconsistent data covered in the previous lesson standardizes format. Handling invalid values instead catches a value that's properly formatted but still logically wrong like a percentage above 100.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Invalid value | A recorded value that doesn't make logical sense for its field |
| Valid range | The set of values that are logically possible for a given field |
| Validation rule | A specific check defining what counts as valid for a field |

### 3.2 Fundamental principles

A missing value covered earlier is a gap where nothing was recorded. An invalid value instead has something recorded but it doesn't make logical sense.

![Missing value covered earlier being a gap where nothing was recorded compared with invalid value having something recorded but it does not make logical sense](../images/handling-invalid-values/1785920423170-338862415.png)

*This comparison shows exactly what makes an invalid value different from a missing one: it is present but wrong.*

### 3.3 Important components

- A valid range or rule defining what counts as a logically possible value.
- A checking step comparing every value against that valid range.
- A correction step fixing or removing the values found to be invalid.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define what a logically valid value looks like for a field.
> - Check every value against that valid range.
> - Flag values that fall outside it as invalid.
> - Correct or remove the invalid values found.

### 4.2 Internal processing

You define what a logically valid value looks like for a field check every value against that range flag anything falling outside it as invalid and then correct or remove the invalid values found.

![Defining what a logically valid value looks like for a field checking every value against that valid range flagging values that fall outside it as invalid correcting or removing the invalid values found](../images/handling-invalid-values/1785920424969-659556926.png)

*This flow is exactly the practical process behind catching and fixing logically impossible values.*

### 4.3 Data flow

Examples of invalid values include a negative age or price a percentage value above 100 and a future date recorded for a past event.

![Examples of invalid values including a negative age or price a percentage value above 100 and a future date recorded for a past event](../images/handling-invalid-values/1785920426870-893217934.png)

*Recognizing these examples together is exactly what a developer needs to define meaningful validity checks for a real dataset.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A dataset where a recorded value could be logically impossible or wrong has a valid range defined and every value checked against it. Invalid values are flagged and corrected or removed leaving every remaining value within a logically possible range.

![A dataset where a recorded value could be logically impossible or wrong valid range defined and every value checked against it invalid values flagged and corrected or removed every remaining value falling within a logically possible range](../images/handling-invalid-values/1785920428775-406716721.png)

*This end-to-end view is exactly how handling invalid values fits into a real dataset at risk of logically impossible entries.*

### 5.2 Component interaction

- The next lesson covers handling outliers dealing with values that are technically valid but extreme.
- This builds directly on fixing inconsistent data covered in the previous lesson.
- It also connects to data validation and data quality rules covered later in this module that formalize this same kind of rule-based checking.

### 5.3 Scalability considerations

Automated validation rules scale to check every value in a large dataset far more reliably than manual review ever could.

### 5.4 Where it fits in production

Production data pipelines run validity checks automatically rejecting or flagging invalid values before they ever reach downstream analysis.

---

## 6. Examples

### 6.1 Beginner example

Flagging a handful of negative age values in a small customer dataset.

A safe first step is to flag invalid rows in a new column instead of overwriting them. You can then look at them before deciding what to do.

```python
import pandas as pd

customers = pd.DataFrame({"name": ["Asha", "Ravi", "Meena", "John"], "age": [29, -3, 41, 250]})
customers["age_invalid"] = (customers["age"] < 0) | (customers["age"] > 120)
print(customers)
print(customers[customers["age_invalid"]])
```

```text
    name  age  age_invalid
0   Asha   29        False
1   Ravi   -3         True
2  Meena   41        False
3   John  250         True
   name  age  age_invalid
1  Ravi   -3         True
3  John  250         True
```

### 6.2 Intermediate example

Defining valid ranges for several different fields and checking a larger dataset against all of them at once.

Each rule below is one boolean check. Together they say which row broke which rule. Indian PIN codes have exactly six digits and never start with 0 so a regular expression can check them. The date of today is fixed in the code so the output stays the same every time you run it.

```python
import pandas as pd

orders = pd.DataFrame({
    "order_id": [1, 2, 3, 4],
    "quantity": [2, -1, 5, 3],
    "discount_pct": [10, 15, 140, 0],
    "pincode": ["560001", "40001", "110001", "012345"],
    "order_date": pd.to_datetime(["2026-03-02", "2026-03-05", "2031-01-01", "2026-03-07"]),
})
today = pd.Timestamp("2026-03-10")

rules = {
    "quantity_positive": orders["quantity"] > 0,
    "discount_0_to_100": orders["discount_pct"].between(0, 100),
    "pincode_6_digits": orders["pincode"].str.fullmatch(r"[1-9][0-9]{5}"),
    "date_not_in_future": orders["order_date"] <= today,
}
report = pd.DataFrame(rules)
report["order_id"] = orders["order_id"]
print(report.to_string(index=False))
print("Failures per rule:")
print((~report.drop(columns="order_id")).sum())
```

```text
 quantity_positive  discount_0_to_100  pincode_6_digits  date_not_in_future  order_id
              True               True              True                True         1
             False               True             False                True         2
              True              False              True               False         3
              True               True             False                True         4
Failures per rule:
quantity_positive     1
discount_0_to_100     1
pincode_6_digits      2
date_not_in_future    1
dtype: int64
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A healthcare data platform automatically flags any recorded lab value falling outside a physiologically possible range catching likely data entry errors before they reach a patient record.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a simplified illustration of checking and correcting invalid values.

```python
import pandas as pd

# A simplified illustration of handling invalid values

def flag_invalid_ages(df):
    df = df.copy()
    invalid_mask = (df["age"] < 0) | (df["age"] > 120)
    df.loc[invalid_mask, "age"] = None
    return df, invalid_mask.sum()

if __name__ == "__main__":
    data = pd.DataFrame({"age": [25, -5, 40, 200, 35]})
    print("Before handling invalid values:")
    print(data)

    cleaned, invalid_count = flag_invalid_ages(data)
    print(f"\nInvalid values found: {invalid_count}")
    print(cleaned)
```

```text
Before handling invalid values:
   age
0   25
1   -5
2   40
3  200
4   35

Invalid values found: 2
    age
0  25.0
1   NaN
2  40.0
3   NaN
4  35.0
```

### 7.2 Code explanation

- flag_invalid_ages works on a copy so the raw data is kept for review. It treats any age below 0 or above 120 as invalid.
- Invalid values are replaced with a missing marker so they can be handled with missing value strategies afterward.
- The age column turns from whole numbers into decimals like 25.0 in the output. That happens because NaN is a float value so pandas upcasts the column to float64.
- invalid_mask.sum() counts the True values in the mask which gives the number of invalid ages.

### 7.3 Best coding practices

- Define valid ranges based on genuine domain knowledge not arbitrary guesses.
- Treat corrected invalid values as missing afterward applying the missing value strategies covered earlier in this module.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas for boolean masks with between isin and str.fullmatch which cover most range and format checks.
- Pydantic for checking each record as it arrives. A field declared with Field(ge=0) raises a ValidationError when a negative value arrives.
- Pandera and Great Expectations for writing reusable rules for whole DataFrames and reporting which rows failed.

### 8.2 Frameworks

Data pipeline frameworks commonly include a validation stage that checks incoming data against defined valid ranges.

### 8.3 Tools

Data profiling tools help identify a field's realistic range before defining a formal validity check.

### 8.4 When to use each

Use simple range checks for straightforward fields like age or percentage and more complex domain-specific rules for specialized data like lab results.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Handling invalid values catches logically impossible errors that a simple missing-value check would miss.
- It prevents obviously wrong data from silently skewing statistics or breaking models.

### 9.2 Drawbacks

- An overly strict valid range can flag genuinely valid but unusual data as invalid.
- Defining a meaningful valid range requires real domain knowledge not just a guess.

### 9.3 Trade-offs

Handling invalid values trades some risk of flagging unusual but valid data for genuinely accurate logically sound data.

### 9.4 Common mistakes

- Defining a valid range too narrowly incorrectly flagging legitimate edge-case values.
- Not defining a valid range at all letting logically impossible values pass through unnoticed.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice defines valid ranges based on real domain knowledge and reviews flagged values before deciding how to correct them.

### 10.2 Optimization techniques

Automate validity checks as part of the ingestion pipeline catching invalid values as soon as they appear.

### 10.3 Performance recommendations

Write each rule as a vectorized boolean mask over the whole column instead of checking rows one by one in a loop. Masks on ten lakh rows finish in milliseconds. Keep the masks in one DataFrame like the intermediate example so a single pass tells you every failure.

---

## 11. Real Company Usage

### 11.1 Salesforce validation rules

Salesforce lets admins write validation rules. Each rule is a formula and if it is true for a record the save is blocked and an error message is shown to the user. This stops invalid values at entry time.

### 11.2 Great Expectations

Great Expectations is an open source data quality library. An expectation such as expect_column_values_to_be_between checks a range and reports which values failed.

### 11.3 Pandera

Pandera checks pandas DataFrames against a schema. Checks such as Check.in_range or Check.ge raise an error that lists the failing rows.

### 11.4 Pydantic in APIs

FastAPI uses Pydantic models to validate request data. A field declared with ge=0 makes the API reject a negative value with a clear error before it reaches the database.

### 11.5 PostgreSQL CHECK constraints

Databases can refuse invalid values themselves. A constraint like CHECK (quantity > 0) in PostgreSQL rejects any insert or update that breaks the rule.

### 11.6 Aadhaar and PAN formats

Indian ID numbers have published formats. A PAN has five letters then four digits then one letter. An Aadhaar number has twelve digits and its last digit is a Verhoeff checksum so a single mistyped digit can be caught.

### 11.7 Production architecture

A typical production architecture defines valid ranges per field checks every incoming value automatically and flags or corrects anything found to be invalid.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that checks a sample dataset for invalid values against defined valid ranges.

### 12.2 Step-by-step implementation

1. Load a sample dataset with a mix of valid and invalid numeric values.
2. Define a valid range for the field being checked.
3. Write a function flagging values outside that range.
4. Correct the flagged invalid values by treating them as missing.

### 12.3 Production-ready approach

A production-ready approach defines valid ranges from real domain knowledge automates checking during ingestion and logs flagged values for review.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a legitimate edge-case value being incorrectly flagged as invalid because the valid range was defined too narrowly.

### 13.2 Debugging techniques

When a flagged value seems suspicious verify against real domain knowledge whether it is actually invalid or just an unusual legitimate case.

### 13.3 Monitoring

Monitor how many values are flagged as invalid over time watching for a sudden spike that could indicate an upstream data problem.

### 13.4 Logging

Log every value flagged as invalid along with the rule that flagged it supporting review and refinement of valid ranges.

### 13.5 Security

Never rely only on validation in the browser or mobile app. A user can send any value straight to your API. Run the same rules on the server and in the pipeline. Also mask personal fields like phone numbers when you log failed rows.

### 13.6 Cost optimization

Catching invalid values early avoids the larger cost of a decision made on top of clearly wrong data reaching production.

---

## 14. Summary

### 14.1 Key takeaways

- Handling invalid values catches recorded values that don't make logical sense like a negative age.
- A defined valid range and checking step make this catch reliable and automatable.
- Invalid values differ from missing values since something was recorded just something wrong.

### 14.2 Important points to remember

- Define valid ranges from real domain knowledge.
- Treat corrected invalid values as missing afterward.
- The next lesson covers handling outliers dealing with values that are technically valid but extreme.

### 14.3 Quick revision

Handling invalid values catches recorded data that doesn't make logical sense checking every value against a defined valid range. The next lesson covers handling outliers dealing with values that are technically valid but extreme.

