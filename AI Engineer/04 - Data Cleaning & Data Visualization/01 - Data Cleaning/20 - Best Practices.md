# Best Practices

*AI Engineer › Data Cleaning & Data Visualization › Data Cleaning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/best-practices

The previous lesson covered cleaning pipelines organizing automated steps into a reliable ordered process. This lesson closes out the Data Cleaning module by pulling together everything learned so far into a practical reusable set of best practices.

![Everything learned across this data cleaning module pulled together by best practices into one practical checklist resulting in data cleaning approached reliably on any real project](../images/best-practices/1785927542278-46002617.png)

*This is exactly what this lesson does: pulling together every principle covered in this module into one practical reliable checklist.*

---

## 1. Introduction

### 1.1 What is it?

This lesson gathers the data cleaning practices from this module into one checklist you can use on any project. Each practice links back to an earlier lesson. Assess first. Keep raw data untouched. Clean in a deliberate order. Validate the result. Log what changed. Automate and document the steps.

### 1.2 Why does it exist?

It exists because knowing each technique on its own is not enough. Most real cleaning mistakes come from how steps fit together. A gap is filled before duplicates are removed. Raw data is overwritten. Rows are dropped with no record of how many. A checklist catches these.

### 1.3 Why should you learn it?

This connects to every lesson covered in this module from data quality assessment through cleaning pipelines tying them together into a single memorable approach you can apply consistently.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A pilot's pre-flight checklist followed the same reliable way before every single flight catches problems consistently instead of relying on memory. Data cleaning best practices give you that same reliable checklist for every project.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's data cleaning quality varied wildly depending on who worked on a given project since everyone had their own informal approach. Adopting a shared set of best practices made cleaning quality consistent across the whole team.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Cleaning pipelines covered in the previous lesson organize steps into a process. Best practices instead capture the deeper principles behind why that process works so you can apply them to any new project not just one specific pipeline.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Best practice | A proven approach worth following on every project |
| Raw data | The data exactly as it arrived from the source. It is never edited |
| Data lineage | A record of where data came from and what was done to it |
| Reproducibility | Getting the same cleaned result by running the same code on the same raw data |

### 3.2 Fundamental principles

Ad-hoc cleaning takes a different approach every time depending on memory. Best practices instead apply a consistent reliable approach on every project.

![Ad-hoc cleaning taking a different approach every time depending on memory compared with best practices applying a consistent reliable approach on every project](../images/best-practices/1785927544329-707167013.png)

*This comparison shows exactly what best practices provide: consistency across every project instead of reinventing the approach each time.*

### 3.3 Important components

- Assessment first always measuring data quality before deciding what to clean.
- Deliberate ordering applying cleaning steps in a sensible dependency-aware sequence.
- Documentation and automation making the process repeatable for the next project.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Assess the dataset's quality before doing anything else.
> - Apply cleaning steps in a sensible deliberate order.
> - Validate the result against defined quality rules.
> - Document and automate the process for next time.

### 4.2 Internal processing

You assess the dataset's quality first apply cleaning steps in a sensible order validate the result against defined rules and then document and automate the process for next time.

![Assessing the dataset quality before doing anything else applying cleaning steps in a sensible deliberate order validating the result against defined quality rules documenting and automating the process for next time](../images/best-practices/1785927546098-380666241.png)

*This flow is exactly the practical process best practices recommend pulling together everything covered in this module.*

### 4.3 Data flow

The core principles are these. Never modify raw data and always clean a copy. Measure quality before and after cleaning. Prefer fixing or flagging values over silently deleting rows. Log how many rows each step changed. Fit any learned values such as means on training data only. Automate and document every repeatable step.

![Core data cleaning principles including never modify raw data directly keep an original copy measure before and after cleaning to confirm real improvement and automate and document every repeatable step](../images/best-practices/1785927547775-988492151.png)

*Recognizing these principles together is exactly what a developer needs to approach data cleaning reliably on any project.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A team wanting a reliable repeatable approach to data cleaning across projects applies best practices consistently from assessment through automation. Cleaning is approached the same reliable way every time so every project benefits from a proven trustworthy cleaning process.

![A team wanting a reliable repeatable approach to data cleaning across projects best practices applied consistently from assessment through automation cleaning approached the same reliable way every time every project benefiting from a proven trustworthy cleaning process](../images/best-practices/1785927549457-548831828.png)

*This end-to-end view is exactly how best practices fit into a real team wanting a reliable repeatable approach across projects.*

### 5.2 Component interaction

- This completes the Data Cleaning module. The next module is Visualization Fundamentals starting with why data visualization matters.
- This connects to every lesson in this module from data quality assessment through cleaning pipelines.
- It also connects to every visualization technique covered later in this course since a chart built on badly cleaned data tells a wrong story.

### 5.3 Scalability considerations

A documented consistent approach to cleaning scales across a growing team letting new members apply the same reliable practices rather than reinventing their own.

### 5.4 Where it fits in production

Production data teams adopt these best practices as a shared organization-wide standard ensuring every project handles data cleaning reliably and consistently.

---

## 6. Examples

### 6.1 Beginner example

Applying the assess then clean then compare approach to one small dataset.

```python
import pandas as pd

raw = pd.DataFrame({"city": ["Pune", "pune ", None, "Delhi"], "amount": [100, 100, 80, None]})


def profile(df):
    return {"rows": len(df), "missing_cells": int(df.isna().sum().sum()), "duplicate_rows": int(df.duplicated().sum())}


normalised = raw.assign(city=raw["city"].str.strip().str.title())
cleaned = normalised.drop_duplicates()

print("raw:", profile(raw))
print("after fixing text:", profile(normalised))
print("after dedupe:", profile(cleaned))

```

Output:

```text
raw: {'rows': 4, 'missing_cells': 2, 'duplicate_rows': 0}
after fixing text: {'rows': 4, 'missing_cells': 2, 'duplicate_rows': 1}
after dedupe: {'rows': 3, 'missing_cells': 2, 'duplicate_rows': 0}
```

The raw profile shows no duplicates because Pune and "pune " look different. After trimming spaces and fixing case the profile finds one duplicate row which the next step removes. Comparing the two profiles shows what the cleaning actually did. The remaining two missing cells are now a known decision for the next step rather than a surprise.

### 6.2 Intermediate example

Logging what each cleaning step did so a colleague can reproduce and review it.

```python
import logging
import sys

import pandas as pd

logging.basicConfig(stream=sys.stdout, level=logging.INFO, format="%(levelname)s %(message)s")
log = logging.getLogger("cleaning")


def logged(step):
    def wrapper(df):
        out = step(df)
        log.info("%s: %d rows -> %d rows", step.__name__, len(df), len(out))
        return out
    return wrapper


@logged
def drop_duplicates(df):
    return df.drop_duplicates()


@logged
def drop_missing_amount(df):
    return df.dropna(subset=["amount"])


raw = pd.DataFrame({"amount": [100, 100, None, 40]})
cleaned = raw.pipe(drop_duplicates).pipe(drop_missing_amount)

```

Output:

```text
INFO drop_duplicates: 4 rows -> 3 rows
INFO drop_missing_amount: 3 rows -> 2 rows
```

A small decorator writes one log line per step with rows in and rows out. In a real project these lines go to a file or a log service. Together with the code in Git they form a simple lineage record of how the cleaned data was produced.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A data team keeps a short shared checklist in its repository. Raw files go into data/raw and are never edited. Cleaning code lives in Git. Every run logs rows in and rows out per step. A validation stage must pass before a table is published. Each dataset has a README saying where it came from and what each column means. New team members follow the same checklist from day one.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small example that applies the main practices together. It assesses the raw data and cleans a copy and validates the result and reports before and after numbers.

```python
import pandas as pd


def assess(df):
    return {
        "rows": len(df),
        "missing_rate": round(float(df.isna().mean().mean()), 3),
        "duplicate_rate": round(float(df.duplicated().mean()), 3),
    }


def clean(df):
    df = df.copy()
    df = df.drop_duplicates()
    return df.assign(amount=df["amount"].fillna(df["amount"].median()))


def validate(df):
    return bool(df["amount"].notna().all() and not df.duplicated().any())


if __name__ == "__main__":
    raw = pd.DataFrame({"order_id": [1, 1, 2, 3], "amount": [50, 50, None, 30]})
    print("before:", assess(raw))

    cleaned = clean(raw)
    print("after:", assess(cleaned))
    print("valid:", validate(cleaned))
    print("raw still has its gap:", int(raw["amount"].isna().sum()))
    print(cleaned)
```

Output:

```text
before: {'rows': 4, 'missing_rate': 0.125, 'duplicate_rate': 0.25}
after: {'rows': 3, 'missing_rate': 0.0, 'duplicate_rate': 0.0}
valid: True
raw still has its gap: 1
   order_id  amount
0         1    50.0
2         2    40.0
3         3    30.0

```

### 7.2 Code explanation

- assess measures rows and the share of missing cells and duplicate rows before anything changes. float and round turn NumPy numbers into plain readable values.
- clean works on a copy and removes duplicates before filling gaps so the duplicate does not bias the fill value. The median is used because it is less affected by extreme amounts.
- validate confirms there are no gaps and no duplicates left and returns a plain True or False.
- The last lines prove the raw DataFrame still has its original gap so the cleaning can always be rerun from the true source.

### 7.3 Best coding practices

- Keep raw data read only and write cleaned data to a separate place.
- Print or log an assess profile before and after cleaning.
- Remove duplicates before computing any statistic used for filling or scaling.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas the main tool for every technique covered in this module.
- Git for versioning cleaning code and DVC for versioning the data files that the code reads and writes.
- Great Expectations or Pandera for turning the validate step into shared reusable checks.

### 8.2 Frameworks

Project templates such as Cookiecutter Data Science set up separate folders for raw and interim and processed data. The template's own guidance is that raw data is immutable.

### 8.3 Tools

A README or a datasheet next to each dataset records its source and owner and column meanings and known issues. Writing it while you clean is much easier than months later.

### 8.4 When to use each

Apply these practices on every project. Scale the tooling to the project. A notebook with a copy and a profile and a few asserts is enough for a one-off analysis. A shared dataset deserves a pipeline with tests and logs and documentation.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Following consistent best practices produces reliably trustworthy reproducible cleaned data.
- It makes cleaning knowledge transferable across a team rather than trapped in one person's memory.

### 9.2 Drawbacks

- Following every practice formally adds overhead that a five minute one-off task may not need.
- Practices still need judgment. Whether to drop or fill or flag a value depends on the dataset and the question being asked.

### 9.3 Trade-offs

Following data cleaning best practices trades a little extra upfront discipline for genuinely reliable reproducible results across every project.

### 9.4 Common mistakes

- Skipping assessment and starting to clean without knowing the real problems.
- Overwriting the raw file with the cleaned version so mistakes cannot be undone.
- Dropping rows silently with no count logged so nobody knows how much data was lost.
- Computing fill values or scaling numbers on the full dataset before the train and test split.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to keep raw data immutable and clean with code in version control. Teams log what each step changed and validate before publishing. They document each dataset for the next person.

### 10.2 Optimization techniques

Automate every repeatable cleaning step reserving manual review specifically for genuinely ambiguous or judgment-based decisions.

### 10.3 Performance recommendations

Revisit your checklist after every data bug that reached a report or a model. Add the check that would have caught it.

---

## 11. Real Company Usage

### 11.1 Tidy Data by Hadley Wickham

The 2014 paper Tidy Data in the Journal of Statistical Software set out a widely used standard. Each variable is a column and each observation is a row and each type of observational unit is a table. Many cleaning steps aim at this shape.

### 11.2 Cookiecutter Data Science

This open source project template separates data/raw from data/interim and data/processed. Its guidance treats raw data as immutable and expects all cleaned data to be reproducible from raw data and code.

### 11.3 Google Rules of Machine Learning

Google's public Rules of Machine Learning guide by Martin Zinkevich stresses reusing the same code for preparing data at training time and at serving time. This is the same fit once and reuse idea from the standardization and pipeline lessons.

### 11.4 Datasheets for Datasets

The paper Datasheets for Datasets by Timnit Gebru and colleagues proposed that every dataset ship with a document covering its motivation and collection process and cleaning and recommended uses. Many ML teams now keep a lighter version of this as a dataset README.

### 11.5 DVC

DVC is an open source tool that versions large data files alongside Git. A commit can then record both the cleaning code and the exact data it produced so a result can be reproduced later.

### 11.6 Great Expectations Data Docs

Great Expectations can publish validation results as HTML pages called Data Docs. The team sees which checks ran on each batch and which failed which is documentation and validation in one place.

### 11.7 Production architecture

A typical production setup keeps raw data immutable and cleaning code in Git and data versions in a tool such as DVC. A pipeline assesses and cleans and validates and logs every run. Each dataset has its own README or datasheet.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small documented cleaning process that applies the best practices covered in this lesson end to end.

### 12.2 Step-by-step implementation

1. Pick a small public CSV and write an assess function that profiles missing values and duplicates and data types.
2. Write a clean function that works on a copy and logs rows in and rows out for each step.
3. Write a validate function with at least three rules and run it on the cleaned data.
4. Write a short README describing the source and each column and every cleaning decision you made.

### 12.3 Production-ready approach

A production-ready approach documents and automates the full assess-clean-validate cycle applying it consistently across every new project.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is losing the ability to reproduce a result because the raw data was overwritten or because cleaning was done by hand in a spreadsheet with no record of the steps.

### 13.2 Debugging techniques

When a cleaning result can't be reproduced check whether the original raw data was actually preserved separately from the cleaned version.

### 13.3 Monitoring

Monitor whether cleaning best practices are actually being followed consistently across different projects and team members.

### 13.4 Logging

Log the full cleaning process including assessment and validation results supporting reproducibility and review.

### 13.5 Security

Raw data often holds more personal fields than any analysis needs. Restrict who can read the raw folder and drop or mask columns such as phone numbers early in cleaning when they are not needed.

### 13.6 Cost optimization

A consistent well-documented cleaning approach avoids the repeated cost of solving the same data quality problem from scratch on every new project.

---

## 14. Summary

### 14.1 Key takeaways

- Assess first and keep raw data untouched and clean a copy in a deliberate order.
- Validate the result and log what every step changed.
- Automate and document the process so anyone can reproduce it.

### 14.2 Important points to remember

- Remove duplicates before computing any statistic used for filling or scaling.
- Never drop rows silently. Log the count.
- This completes the Data Cleaning module. The next module is Visualization Fundamentals starting with why data visualization matters.

### 14.3 Quick revision

Data cleaning best practices tie together everything from this module. Assess first. Keep raw data untouched. Clean in a deliberate order. Validate and log. Automate and document. This completes the Data Cleaning module. The next module is Visualization Fundamentals starting with why data visualization matters.

