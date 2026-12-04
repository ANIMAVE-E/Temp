# Data Quality Rules

*AI Engineer › Data Cleaning & Data Visualization › Data Cleaning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/data-quality-rules

The previous lesson covered data integrity checks confirming relationships between fields or tables actually hold. This lesson covers data quality rules formalizing all the checks covered so far in this module into named reusable definitions instead of one-off ad-hoc checks.

![Ad-hoc checks written by hand each time turned by data quality rules into reusable repeatable definitions resulting in the same checks running automatically every time new data arrives](../images/data-quality-rules/1785927251770-484259994.png)

*This is exactly what data quality rules do: turning ad-hoc checks into named reusable definitions that run automatically every time.*

---

## 1. Introduction

### 1.1 What is it?

Data quality rules turn quality checks into named reusable definitions. Each rule has a name and a check and usually a severity and an allowed failure threshold. The same rule set runs automatically on every new batch of data so a problem found once is checked for ever after.

### 1.2 Why does it exist?

They exist because one-off checks written in a notebook are forgotten. The same missing field or negative amount comes back a few months later and someone finds it again by hand. Writing the check as a rule that always runs stops that cycle.

### 1.3 Why should you learn it?

This pulls together the checks from earlier in this module. Missing values and invalid values and validation and integrity checks all become entries in one rule set that is easy to read and extend.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant kitchen with a written checklist for food safety checked the same way every single day catches problems far more reliably than relying on someone remembering to check informally. Data quality rules give a dataset that same reliable repeatable checklist.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team kept rediscovering the same missing-field problem every few months because no one had turned the original fix into a lasting automated check. Formalizing it as a data quality rule caught every future occurrence automatically.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Data integrity checks covered in the previous lesson verify relationships once. Data quality rules turn that verification and every other check from this module into something that keeps running automatically every time.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Data quality rule | A named reusable definition of one specific quality check |
| Rule violation | A record that fails to satisfy a rule |
| Severity | How serious a failure is. An error stops the pipeline while a warning only raises an alert |
| Threshold | How many failures are tolerated such as at most 1 percent of rows may have no phone number |
| Rule engine | Code or a tool that runs the whole rule set against data and reports the result |

### 3.2 Fundamental principles

Ad-hoc checking writes a new check every time a problem is found. Data quality rules keep each check as a named definition that runs every time. Rules are usually grouped by quality dimension. Completeness asks whether values are present. Validity asks whether values follow the allowed format or range. Uniqueness asks whether keys repeat. Consistency asks whether related values agree. Timeliness asks whether the data is fresh enough.

![Ad-hoc checking writing a new one-off check every time a problem is found compared with data quality rules having a defined reusable rule run automatically every time](../images/data-quality-rules/1785927254207-528679338.png)

*This comparison shows exactly what data quality rules add: consistency and automation instead of rewriting checks by hand each time.*

### 3.3 Important components

- A rule definition with a clear name and the check it performs.
- A severity and a threshold saying how bad a failure is and how many failures are acceptable.
- A rule engine that runs every rule on each batch and reports violations with the rule name.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify a quality requirement worth checking repeatedly.
> - Formalize it as a named reusable rule.
> - Run that rule automatically on every new batch of data.
> - Violations are flagged consistently without rewriting the check each time.

### 4.2 Internal processing

You identify a quality requirement worth checking repeatedly formalize it as a named reusable rule run it automatically on every new batch and violations are then flagged consistently every time.

![Identifying a quality requirement worth checking repeatedly formalizing it as a named reusable rule running that rule automatically on every new batch of data violations flagged consistently without rewriting the check each time](../images/data-quality-rules/1785927256293-530567584.png)

*This flow is exactly the practical process behind turning a one-off check into a lasting automated rule.*

### 4.3 Data flow

Examples of data quality rules are an email must contain one @ and a dot after it. An order total must be greater than 0. customer_id must never be empty. order_id must be unique. The newest row must be less than 24 hours old.

![Examples of data quality rules including an email field must always contain an at-symbol an order total must always be greater than zero and a required field must never be left empty](../images/data-quality-rules/1785927258222-164746662.png)

*Recognizing these examples together is exactly what a developer needs to write meaningful reusable data quality rules.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An organization needing consistent repeatable data quality checks formalizes its requirements as named reusable rules. Those rules run automatically on every new batch of data catching violations consistently without rewriting checks by hand each time.

![An organization needing consistent repeatable data quality checks quality requirements formalized as named reusable rules rules running automatically on every new batch of data violations caught consistently without rewriting checks by hand each time](../images/data-quality-rules/1785927260038-346578116.png)

*This end-to-end view is exactly how data quality rules fit into a real organization needing consistent repeatable checks.*

### 5.2 Component interaction

- The next lesson covers automated data cleaning running cleaning steps without manual effort.
- This pulls together handling missing values and handling invalid values and data validation and data integrity checks covered earlier in this module into one rule set.
- It also connects to data quality assessment covered earlier in this module since rules turn what that assessment measured into checks that run every time.

### 5.3 Scalability considerations

A well-organized set of data quality rules scales cleanly as an organization's data grows letting new rules be added without disturbing existing ones.

### 5.4 Where it fits in production

Production data pipelines run a defined set of data quality rules automatically on every ingestion blocking or flagging data that fails to meet them.

---

## 6. Examples

### 6.1 Beginner example

Defining a single rule that customer_id must never be missing and running it against a sample dataset.

```python
import pandas as pd

data = pd.DataFrame({"customer_id": [11, None, 13, None]})

rule_name = "customer_id_required"
passed = data["customer_id"].notna()

print(rule_name, "failed rows:", data.index[~passed].tolist())
print(rule_name, "pass rate:", passed.mean())

```

Output:

```text
customer_id_required failed rows: [1, 3]
customer_id_required pass rate: 0.5
```

The rule is one boolean Series. The failing row numbers tell you where to look and the pass rate of 0.5 tells you how widespread the problem is.

### 6.2 Intermediate example

Defining rules as plain data with a severity and a threshold. A warning rule tolerates a few failures while an error rule stops the pipeline.

```python
import pandas as pd

RULES = [
    {"name": "customer_id_required", "column": "customer_id", "check": "not_null", "severity": "error", "max_fail_rate": 0.0},
    {"name": "phone_present", "column": "phone", "check": "not_null", "severity": "warn", "max_fail_rate": 0.25},
    {"name": "amount_positive", "column": "amount", "check": "positive", "severity": "error", "max_fail_rate": 0.0},
]

CHECKS = {
    "not_null": lambda s: s.notna(),
    "positive": lambda s: s > 0,
}

data = pd.DataFrame({
    "customer_id": [1, 2, 3, 4],
    "phone": ["9876543210", None, "9123456780", "9988776655"],
    "amount": [120.0, 80.0, -45.0, 300.0],
})

stop = False
for rule in RULES:
    ok = CHECKS[rule["check"]](data[rule["column"]])
    fail_rate = 1 - ok.mean()
    status = "PASS" if fail_rate <= rule["max_fail_rate"] else rule["severity"].upper()
    print(f"{rule['name']}: fail rate {fail_rate:.2f} -> {status}")
    stop = stop or status == "ERROR"

print("stop pipeline:", stop)

```

Output:

```text
customer_id_required: fail rate 0.00 -> PASS
phone_present: fail rate 0.25 -> PASS
amount_positive: fail rate 0.25 -> ERROR
stop pipeline: True
```

One phone number in four is missing so phone_present has a fail rate of 0.25. That is within its threshold of 0.25 so it passes as a tolerated warning. One amount is negative and amount_positive allows no failures so it reports ERROR and the pipeline stops. Because the rules are plain data they could just as easily live in a YAML or JSON file that analysts can edit without touching the engine code.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A data platform keeps a library of named rules in a config file in Git. Each rule has an owner and a severity. Every incoming batch runs the full set. Error rules stop the load and warning rules post a message to the team channel with the rule name and the failing count.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small reusable rule engine. Each rule is a named function that returns a boolean Series and the engine returns the failing rows for each rule.

```python
import pandas as pd

RULES = {
    "customer_id_required": lambda df: df["customer_id"].notna(),
    "amount_positive": lambda df: df["amount"] > 0,
    "email_has_at": lambda df: df["email"].str.contains("@", regex=False),
}


def run_rules(df, rules):
    results = {}
    for rule_name, rule_fn in rules.items():
        passed = rule_fn(df).fillna(False).astype(bool)
        results[rule_name] = df[~passed]
    return results


if __name__ == "__main__":
    data = pd.DataFrame({
        "customer_id": [1, None, 3],
        "amount": [50, 30, -10],
        "email": ["a@x.in", "b@x.in", "c.x.in"],
    })
    violations = run_rules(data, RULES)
    for rule_name, failed_rows in violations.items():
        print(f"{rule_name}: {len(failed_rows)} violation(s) at rows {failed_rows.index.tolist()}")
```

Output:

```text
customer_id_required: 1 violation(s) at rows [1]
amount_positive: 1 violation(s) at rows [2]
email_has_at: 1 violation(s) at rows [2]

```

### 7.2 Code explanation

- RULES maps each rule name to a function that takes the DataFrame and returns True for rows that pass.
- run_rules applies every rule and keeps the rows where the rule returned False.
- fillna(False) makes sure a missing value counts as a failure instead of slipping through as NaN.
- The output shows one violation per rule. Row 1 has no customer_id. Row 2 has a negative amount and an email with no @.

### 7.3 Best coding practices

- Give every rule a clear descriptive name making violation reports easy to understand at a glance.
- Keep each rule focused on one specific requirement making the rule set easy to extend over time.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Great Expectations providing expectations such as expect_column_values_to_not_be_null grouped into suites with a mostly parameter for thresholds.
- Pandera providing column checks inside a schema for pandas and Polars.
- pandas providing the vectorised filtering that most custom rule engines are built on.

### 8.2 Frameworks

Warehouse tools such as dbt run tests after each model is built. Each test can be set to severity warn or error and can use warn_if and error_if thresholds. This is the same rule idea expressed in YAML next to the SQL.

### 8.3 Tools

Keep rule definitions in version control so every change has a reviewer and a history. A simple table of rule name and owner and severity and last failure date is often all the dashboard a small team needs.

### 8.4 When to use each

Use a lightweight custom engine like the one above for one dataset. Use Great Expectations or dbt tests or Deequ once many tables and many people share the rules.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Data quality rules catch the same known problem consistently every time without manual effort.
- A well-organized rule set becomes an evolving institutional record of what "good data" actually means for an organization.

### 9.2 Drawbacks

- Maintaining a growing rule set takes ongoing effort as data and business requirements evolve.
- An overly strict or outdated rule can flag genuinely valid data as a violation.

### 9.3 Trade-offs

Data quality rules trade some ongoing maintenance effort for consistent automated repeatable quality checking.

### 9.4 Common mistakes

- Writing a one-off check instead of formalizing it as a lasting reusable rule.
- Letting rules go stale never updated as the data or business requirements genuinely change.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to give every recurring check a name and an owner and a severity. Rules are reviewed when the business changes such as when a new city or product type is launched.

### 10.2 Optimization techniques

Group rules by quality dimension such as completeness and validity and uniqueness and consistency and timeliness. This makes a large rule set easier to navigate and shows which dimension is failing most.

### 10.3 Performance recommendations

Write rules as vectorised operations on whole columns. A Python loop over rows is many times slower on large tables.

---

## 11. Real Company Usage

### 11.1 Great Expectations

Great Expectations calls each rule an expectation and groups them into suites. The mostly parameter lets a rule pass when a chosen share of rows meets it which is the same idea as a threshold.

### 11.2 Amazon Deequ and AWS Glue Data Quality

Deequ from AWS Labs defines checks such as completeness and uniqueness on Spark data. AWS Glue Data Quality builds on it and uses a rule language called DQDL with rules such as IsComplete "customer_id".

### 11.3 dbt tests

dbt has built in tests named unique and not_null and accepted_values and relationships. Each test can be configured with a severity of warn or error.

### 11.4 Salesforce validation rules

Salesforce lets admins write validation rules as formulas on a record. When a formula finds bad data the record cannot be saved and the user sees the rule's error message. The rule stops bad data at entry instead of in a later report.

### 11.5 Google TensorFlow Data Validation

TensorFlow Data Validation stores rules as a schema with expected types and value domains and presence for each feature. Every new dataset is checked against that schema and anomalies are reported by feature.

### 11.6 Pandera

Pandera attaches checks such as greater than or in a list to each column of a schema. The schema object is the rule set and can be reused across scripts and tests.

### 11.7 Production architecture

A typical production setup keeps rules in Git and runs them on every batch. Error rules block the load. Warning rules raise alerts. Each rule's pass rate is tracked over time.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool defining and running a set of reusable data quality rules against a sample dataset.

### 12.2 Step-by-step implementation

1. Define at least four named rules covering completeness and validity and uniqueness and a cross-field check.
2. Give each rule a severity and a threshold.
3. Write an engine that runs every rule and prints the fail rate and the status of each rule.
4. Make the engine return a stop flag when any error rule fails and test it on a deliberately broken dataset.

### 12.3 Production-ready approach

A production-ready approach organizes rules into logical groups runs them automatically on every ingestion and reviews the rule set periodically for relevance.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a rule that quietly passes missing values. In pandas a comparison such as amount > 0 is False for NaN. With the older object dtype a string method such as str.contains returns NaN for a missing string and later code can treat that NaN as a pass. The pandas 3 str dtype returns False instead. Adding fillna(False) makes a rule safe on both.

### 13.2 Debugging techniques

When a rule flags data that seems genuinely valid review whether the rule itself needs updating to reflect a changed business requirement.

### 13.3 Monitoring

Monitor violation rates per rule over time watching for a rule that suddenly starts flagging far more than usual.

### 13.4 Logging

Log every rule violation along with which rule flagged it supporting review and debugging.

### 13.5 Security

Violation reports should show row ids and the rule name rather than full rows. Rows often contain names and phone numbers that the reviewer does not need to see.

### 13.6 Cost optimization

A well-maintained rule set catches known problems automatically avoiding the recurring cost of rediscovering the same issue manually.

---

## 14. Summary

### 14.1 Key takeaways

- Data quality rules turn checks into named reusable definitions that run on every batch.
- Each rule should have a name and a severity and a threshold and an owner.
- Grouping rules by dimension such as completeness and validity and uniqueness keeps a large rule set manageable.

### 14.2 Important points to remember

- Formalize recurring checks as named rules rather than one-off ad-hoc checks.
- Review and update the rule set periodically as requirements change.
- The next lesson covers automated data cleaning running cleaning steps without manual effort.

### 14.3 Quick revision

Data quality rules turn ad-hoc checks into named reusable definitions that run automatically on every new batch of data. The next lesson covers automated data cleaning running cleaning steps without manual effort.

