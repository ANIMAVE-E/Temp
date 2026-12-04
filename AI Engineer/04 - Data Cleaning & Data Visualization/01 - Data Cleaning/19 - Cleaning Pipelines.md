# Cleaning Pipelines

*AI Engineer › Data Cleaning & Data Visualization › Data Cleaning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/cleaning-pipelines

The previous lesson covered automated data cleaning running cleaning steps without manual effort. This lesson covers cleaning pipelines organizing those automated steps into one reliable process that always runs in the correct defined order.

![Several cleaning steps needing to run in a specific order organized by a cleaning pipeline into one reliable process resulting in raw data flowing through every step in the right order](../images/cleaning-pipelines/1785927442566-832291635.png)

*This is exactly what a cleaning pipeline does: organizing several cleaning steps into one reliable process that always runs in the right order.*

---

## 1. Introduction

### 1.1 What is it?

A cleaning pipeline chains cleaning steps into one ordered process. Raw data goes in at one end and passes through each stage in a fixed order. Clean data that has passed validation comes out at the other end. The order is written down in code so it is the same on every run and for every person.

### 1.2 Why does it exist?

Cleaning pipelines exist because the order of steps changes the result. If you fill missing values with the column mean before removing duplicates the duplicated rows pull the mean towards their value. If you standardize before removing outliers the outliers stretch the scale for everyone else. A pipeline fixes the order once so it cannot drift.

### 1.3 Why should you learn it?

This builds on automated data cleaning from the previous lesson. That lesson made steps run without a person. This lesson gives those steps a clear structure with a defined order and with validation at the end.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An assembly line where each station performs its task in a fixed reliable order produces a consistent product every time unlike workers doing tasks in a random order. A cleaning pipeline gives data that same reliable ordered process.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's cleaning steps sometimes ran in a different order depending on who wrote the script that week occasionally producing subtly different results. Organizing them into a fixed pipeline guaranteed the same correct order every single time.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Automated data cleaning covered in the previous lesson runs steps without manual effort. A cleaning pipeline adds the missing piece: guaranteeing those steps always run in the correct defined order.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Pipeline | A defined ordered sequence of processing steps |
| Pipeline stage | One step within the pipeline such as load or deduplicate or impute or validate |
| Pipeline order | The fixed sequence the stages run in. Changing it can change the output |
| Fit and transform | Learning numbers such as a mean from training data and then applying them to any data |

### 3.2 Fundamental principles

A loose set of functions runs in whatever order someone calls them. A pipeline runs its stages in a fixed order every time. Stages fall into two kinds. Some only follow rules such as trimming spaces or dropping duplicates. Others learn something from the data such as the mean used for filling gaps or for scaling. Learning stages must learn from training data only.

![Loose set of functions having steps run in whatever order someone happens to call them compared with a cleaning pipeline having steps run in a fixed defined order every single time](../images/cleaning-pipelines/1785927444458-237934051.png)

*This comparison shows exactly what a pipeline guarantees: the same correct order every time instead of leaving it to chance.*

### 3.3 Important components

- Pipeline stages the individual cleaning steps chained together.
- A defined order specifying exactly which stage runs before which.
- Data flow moving raw data through every stage from start to finish.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Decide the correct order cleaning steps need to run in.
> - Chain the steps together into one defined pipeline.
> - Feed raw data through the pipeline from start to end.
> - Fully cleaned data emerges from the end of the pipeline.

### 4.2 Internal processing

You decide the correct order steps need to run in chain them into one defined pipeline feed raw data through it from start to end and fully cleaned data then emerges from the end.

![Deciding the correct order cleaning steps need to run in chaining the steps together into one defined pipeline feeding raw data through the pipeline from start to end fully cleaned data emerging from the end of the pipeline](../images/cleaning-pipelines/1785927446074-653582014.png)

*This flow is exactly the practical process behind cleaning data reliably through a well-ordered pipeline.*

### 4.3 Data flow

Typical cleaning pipeline stages are load which reads the raw data. Then transform which applies each cleaning step in order such as fixing types and removing duplicates and handling missing values. Then validate which checks the output against the data quality rules before anyone uses it.

![Typical cleaning pipeline stages including load reading the raw data into the pipeline transform applying every cleaning step in order and validate confirming the final output meets quality rules](../images/cleaning-pipelines/1785927448464-352677078.png)

*Recognizing these stages together is exactly what a developer needs to structure a reliable well-organized cleaning pipeline.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A system needing reliable repeatable multi-step cleaning has its cleaning steps chained into one defined ordered pipeline. Raw data is fed through the pipeline from start to finish producing fully reliably cleaned data every single time.

![A system needing reliable repeatable multi-step cleaning cleaning steps chained into one defined ordered pipeline raw data fed through the pipeline from start to finish fully reliably cleaned data produced every single time](../images/cleaning-pipelines/1785927450057-601886.png)

*This end-to-end view is exactly how a cleaning pipeline fits into a real system needing reliable repeatable multi-step cleaning.*

### 5.2 Component interaction

- The next lesson covers best practices wrapping up everything learned about data cleaning in this module.
- This builds directly on automated data cleaning covered in the previous lesson.
- It also connects to data quality rules covered earlier in this module which usually form the validation stage at the end of a pipeline.

### 5.3 Scalability considerations

A well-structured pipeline scales cleanly letting a new cleaning stage be inserted at the correct point without disturbing the rest of the process.

### 5.4 Where it fits in production

Production data systems run a defined cleaning pipeline as a core stage of every data ingestion process guaranteeing consistent correctly ordered cleaning.

---

## 6. Examples

### 6.1 Beginner example

Showing that the order of deduplication and mean imputation changes the answer.

```python
import pandas as pd

raw = pd.DataFrame({"order_id": [1, 1, 2, 3], "amount": [50.0, 50.0, None, 30.0]})

dedupe_first = raw.drop_duplicates()
dedupe_first = dedupe_first.assign(amount=dedupe_first["amount"].fillna(dedupe_first["amount"].mean()))

impute_first = raw.assign(amount=raw["amount"].fillna(raw["amount"].mean()))
impute_first = impute_first.drop_duplicates()

print("dedupe then impute:", dedupe_first["amount"].round(2).tolist())
print("impute then dedupe:", impute_first["amount"].round(2).tolist())

```

Output:

```text
dedupe then impute: [50.0, 40.0, 30.0]
impute then dedupe: [50.0, 43.33, 30.0]
```

Order 1 was recorded twice. If you impute first the duplicate counts twice in the mean and order 2 gets 43.33. If you remove the duplicate first the mean uses each real order once and order 2 gets 40.0. Only one of these is right and the pipeline is what guarantees it.

### 6.2 Intermediate example

Building a pipeline with scikit-learn so that learning stages are fitted on training data only.

```python
import numpy as np
from sklearn.impute import SimpleImputer
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import StandardScaler

train = np.array([[25.0, 30000.0], [32.0, np.nan], [41.0, 52000.0], [np.nan, 61000.0]])
new_rows = np.array([[np.nan, 45000.0]])

prep = Pipeline([
    ("impute", SimpleImputer(strategy="median")),
    ("scale", StandardScaler()),
])
prep.fit(train)

print("medians learned:", prep.named_steps["impute"].statistics_.tolist())
print("new row:", prep.transform(new_rows).round(3).tolist())

```

Output:

```text
medians learned: [32.0, 52000.0]
new row: [[-0.088, -0.328]]
```

The imputer learns the median of each column from the training rows and the scaler then learns the mean and standard deviation of the imputed data. The new row's missing age is filled with the training median of 32 and then scaled with the training statistics. The order impute then scale is fixed inside the Pipeline object.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A data warehouse loads raw files and runs the same ordered stages every night. Types are fixed first. Then duplicates are removed. Then gaps are filled. Then the quality rules run. Only if the rules pass is the cleaned table published to analysts. If any stage fails the previous night's table stays in place.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small ordered cleaning pipeline in pandas with a validate stage at the end. Each stage returns a new DataFrame instead of changing its input.

```python
import pandas as pd


def load_data(raw_data):
    return raw_data.copy()


def remove_duplicates(df):
    return df.drop_duplicates()


def fill_missing(df):
    return df.assign(amount=df["amount"].fillna(df["amount"].mean()))


def validate(df):
    assert df["amount"].notna().all(), "amount still has gaps"
    assert not df.duplicated().any(), "duplicates remain"
    return df


STAGES = [load_data, remove_duplicates, fill_missing, validate]


def run_pipeline(raw_data, stages):
    df = raw_data
    for stage in stages:
        df = stage(df)
        print(f"after {stage.__name__}: {len(df)} rows")
    return df


if __name__ == "__main__":
    raw = pd.DataFrame({"order_id": [1, 1, 2, 3], "amount": [50, 50, None, 30]})
    cleaned = run_pipeline(raw, STAGES)
    print(cleaned)
    print("raw unchanged:", raw["amount"].isna().sum() == 1)
```

Output:

```text
after load_data: 4 rows
after remove_duplicates: 3 rows
after fill_missing: 3 rows
after validate: 3 rows
   order_id  amount
0         1    50.0
2         2    40.0
3         3    30.0
raw unchanged: True

```

### 7.2 Code explanation

- Each function is one stage. STAGES lists them in the only order they are allowed to run.
- fill_missing uses assign so it returns a new DataFrame. Writing df["amount"] = ... inside a stage would change whatever DataFrame was passed in which is a common source of hidden bugs.
- validate raises an AssertionError if the earlier stages failed. A failed check stops the pipeline instead of passing bad data on.
- run_pipeline prints the row count after each stage. The output shows the duplicate removed and the gap filled with 40.0 and the raw data left untouched.

### 7.3 Best coding practices

- Keep the stage order in one visible list or Pipeline object rather than hidden inside other functions.
- Make every stage return a new DataFrame. pandas DataFrame.pipe lets you chain such functions as df.pipe(remove_duplicates).pipe(fill_missing).
- End every pipeline with a validate stage that runs the data quality rules.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing Pipeline for ordered steps and ColumnTransformer for different steps on different columns.
- pandas providing DataFrame.pipe for chaining cleaning functions in a readable order.
- Orchestrators such as Airflow and Dagster and Prefect for running the stages of a larger pipeline as separate tasks with retries.

### 8.2 Frameworks

Spark ML has its own Pipeline class for large datasets. Kedro organises a project into nodes and pipelines with a data catalog. dbt builds SQL cleaning models in dependency order worked out from ref calls.

### 8.3 Tools

Airflow and Dagster both draw the pipeline as a graph of tasks. That picture makes the order and the dependencies easy to review.

### 8.4 When to use each

Use a list of functions or DataFrame.pipe for a small project. Use a scikit-learn Pipeline whenever a stage learns from data and a model follows. Use an orchestrator once stages run on different machines or on a schedule.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A cleaning pipeline guarantees steps always run in the correct defined order.
- It makes the full cleaning process easy to see review and extend as one coherent structure.

### 9.2 Drawbacks

- A poorly designed pipeline order can produce subtly incorrect results if dependencies between steps aren't considered carefully.
- A very long pipeline can become harder to debug if a failure isn't traced to the specific stage that caused it.

### 9.3 Trade-offs

A cleaning pipeline trades some upfront design effort for a reliable correctly ordered and easy-to-understand cleaning process.

### 9.4 Common mistakes

- Imputing missing values with the mean before removing duplicates so the duplicated rows bias the mean.
- Fitting imputers or scalers on the whole dataset before the train and test split which leaks test information.
- Stages that change their input in place so rerunning the pipeline on the same object gives a different answer.
- Not validating the final output and assuming every stage worked.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice designs pipeline order deliberately considering how each stage depends on the ones before it and validates the final output.

### 10.2 Optimization techniques

Keep each pipeline stage focused and independently testable making the whole pipeline easier to debug and maintain over time.

### 10.3 Performance recommendations

Monitor how long each stage takes within the pipeline identifying any specific stage that becomes a performance bottleneck as data grows.

---

## 11. Real Company Usage

### 11.1 scikit-learn Pipeline

scikit-learn's Pipeline chains transformers and a final estimator. During cross validation the whole Pipeline is fitted on each training fold so imputers and scalers never see the validation fold.

### 11.2 Apache Spark ML Pipeline

Spark ML uses the same idea at cluster scale. A Pipeline is a list of stages and fitting it returns a PipelineModel that can be saved and applied to new data.

### 11.3 Apache Airflow

Airflow which began at Airbnb describes a pipeline as a DAG of tasks. Each task runs only after the tasks it depends on succeed.

### 11.4 dbt

In dbt each cleaning step is a SQL model. When one model selects from another with ref dbt learns the dependency and builds the models in the right order.

### 11.5 Kedro

Kedro is an open source Python framework first built at QuantumBlack. It structures data science code as small functions called nodes joined into pipelines.

### 11.6 Spotify Luigi

Luigi from Spotify defines each task with the tasks it requires. Running the last task makes Luigi run every missing earlier task in order.

### 11.7 Production architecture

A typical production architecture has load and transform and validate stages defined in code. It runs them in a fixed order on every batch and publishes the output only when validation passes.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small cleaning pipeline with at least three ordered stages applied to a sample dataset.

### 12.2 Step-by-step implementation

1. Write a load stage that reads a sample CSV.
2. Write transform stages for type fixes and deduplication and missing value handling that each return a new DataFrame.
3. Write a validate stage that checks the output against two quality rules.
4. Run the stages in two different orders and compare the outputs to see why order matters.

### 12.3 Production-ready approach

A production-ready approach designs pipeline order deliberately keeps stages independently testable and validates the final output before considering data ready.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is two stages in the wrong relative order such as imputing before deduplicating. Another is a stage that changes its input in place so the raw data is no longer raw after the pipeline runs.

### 13.2 Debugging techniques

When pipeline output looks wrong check the intermediate result after each individual stage to isolate exactly where it diverged from expected.

### 13.3 Monitoring

Monitor how long each pipeline stage takes and whether it completes successfully on every run.

### 13.4 Logging

Log the outcome of each pipeline stage separately supporting debugging of exactly where a problem originated.

### 13.5 Security

Pipelines often write intermediate files between stages. Store them with the same access controls as the raw data because they still contain the same personal fields.

### 13.6 Cost optimization

A well-designed pipeline avoids redundant work by running each stage exactly once in the correct order rather than repeating steps unnecessarily.

---

## 14. Summary

### 14.1 Key takeaways

- A cleaning pipeline chains cleaning steps into one fixed order that runs the same way every time.
- Load then transform then validate is the typical shape.
- Order matters. Deduplicate before computing statistics and fit learning stages on training data only.

### 14.2 Important points to remember

- Design pipeline order deliberately considering dependencies between stages.
- Validate the final pipeline output before considering data ready.
- The next lesson covers best practices wrapping up everything learned about data cleaning.

### 14.3 Quick revision

A cleaning pipeline chains cleaning steps together into one defined correctly ordered process guaranteeing reliable results every time. The next lesson covers best practices wrapping up everything learned about data cleaning.

