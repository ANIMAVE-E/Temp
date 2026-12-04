# Data Pipelines

*AI Engineer › Machine Learning Fundamentals › Production Machine Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/data-pipelines

The previous lesson covered the full ML pipeline from raw data to a deployed model. Data Pipelines take a close look at the data-moving part of that chain. This is the first stage and everything after it depends on it.

![Raw data sources passing through extract transform load steps into clean usable data](../images/data-pipelines/1785842633274-496885368.png)

*This is exactly what a data pipeline does: it moves and cleans data through a defined sequence of steps.*

---

## 1. Introduction

### 1.1 What is it?

A data pipeline is an automated system that extracts data from its sources and checks and transforms it and loads it into a place where training jobs and prediction services can read it. Sources can be application databases or event streams or files or third party APIs. Destinations are usually a data warehouse or a data lake or a feature store.

Two patterns are common. In ETL (extract then transform then load) data is cleaned before it lands in storage. In ELT (extract then load then transform) raw data lands first in a warehouse such as BigQuery or Snowflake and SQL transforms run there. Pipelines also differ by timing. Batch pipelines process a chunk of data on a schedule such as every night. Streaming pipelines process events continuously within seconds using tools like Apache Kafka and Apache Flink.

### 1.2 Why does it exist?

Raw data rarely arrives clean. Columns go missing and duplicates appear and an upstream team changes a unit from rupees to paise without telling anyone. Data pipelines exist to collect and check and clean data the same way every time so that models never depend on someone fixing files by hand.

### 1.3 Why should you learn it?

A machine learning system is only as good as the data feeding it. In practice many production model failures turn out to be data pipeline failures such as a stale table or a silent schema change. Knowing how pipelines work lets you find and prevent these problems.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A water treatment plant pulls in raw water and filters and tests it and sends clean water to homes. If a test fails the bad water is held back instead of being sent on. A data pipeline does the same for data. It pulls raw data in and checks and cleans it and holds back anything that fails a quality check.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An online grocery company in Bengaluru retrains its demand model every week. Orders come from the app database and stock levels come from a warehouse system and weather comes from an API. Today an analyst downloads and joins these files by hand. The team wants a pipeline that delivers one clean and checked table every morning without anyone touching it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a reliable data pipeline a model can train on stale or incomplete or inconsistent data. The model code is fine but its predictions are wrong and the cause is hard to find.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Extract | Pulling raw data from its sources such as databases or APIs or files |
| Transform | Cleaning and reshaping and joining and validating the data |
| Load | Writing the processed data to storage for downstream use |
| ETL and ELT | Transform before loading versus loading raw data first and transforming inside the warehouse |
| Batch and streaming | Processing data in scheduled chunks versus processing events continuously as they arrive |
| Schema | The expected column names and types of a dataset |
| Idempotent | Running the same job twice gives the same result with no duplicate rows |
| Watermark | A saved marker such as the last processed date used to pick up only new data |

### 3.2 Fundamental principles

A data pipeline follows the extract and transform and load pattern. It pulls data from its sources and cleans and checks it and delivers it to storage that the ML pipeline reads. Good pipelines are also incremental (they process only new data) and idempotent (rerunning a day does not create duplicates).

![Extracting data from multiple sources transforming and cleaning into a usable shape and loading into storage the ML pipeline reads from](../images/data-pipelines/1785755090853-209884239.png)

*This extract transform load pattern is the foundational structure behind nearly every data pipeline.*

### 3.3 Important components

- Extraction that pulls raw data from each source.
- Transformation that cleans and joins and reshapes the data.
- Validation that checks schema and value ranges and row counts and stops or quarantines bad data.
- Loading that writes the result to storage in a way that is safe to rerun.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Extract new or changed data from each source since the last successful run.
> - Validate the schema and value ranges and row counts and quarantine rows that fail.
> - Transform the data by cleaning and joining and reshaping it into the format downstream users need.
> - Load the result into storage by overwriting the affected date partitions so reruns never duplicate data.

### 4.2 Internal processing

A batch data pipeline usually runs as a scheduled job in an orchestrator. On each run it reads a watermark such as the last processed date and extracts only newer data. It applies the same transformation code every time. It writes output into partitions (for example one folder per day) so a failed day can be rerun on its own. Re-processing old partitions after a bug fix is called a backfill.

### 4.3 Data flow

Data from several sources flows through extraction and validation and transformation. Rows that pass land in the warehouse or lake or feature store. Rows that fail go to a quarantine table where someone can inspect them. Training jobs and prediction services read only from the clean output.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

If bad data enters the pipeline quality checks should catch it before training. The model never trains on corrupted or invalid data.

![Bad data entering the pipeline quality checks catching it before training and the model never training on corrupted data](../images/data-pipelines/1785755092259-889039874.png)

*This quality gate is one of the most important safeguards a well-designed data pipeline provides.*

### 5.2 Component interaction

- Data pipelines feed the ML pipeline covered in the previous lesson as its first stage.
- They apply the data quality and data leakage ideas from Module 2 automatically on every run.
- Feature stores covered next store the engineered features that these pipelines produce so they can be reused.

### 5.3 Scalability considerations

pandas works well while data fits in one machine's memory. Beyond that teams use distributed engines such as Apache Spark or run the transformations as SQL inside a warehouse. Incremental processing keeps cost flat as total history grows.

### 5.4 Where it fits in production

The data pipeline is the first stage of production ML infrastructure. It runs on a schedule or continuously to keep training jobs and feature stores supplied with fresh clean data.

---

## 6. Examples

### 6.1 Beginner example

Extract a small customer CSV and clean it. Duplicates and missing ages and impossible ages are removed and city names are normalised. The data is inline here so the code runs anywhere.

```python
import io

import pandas as pd

raw_csv = io.StringIO("""customer_id,age,city,signup_date
101,29,Pune,2026-01-05
102,,Delhi,2026-01-07
103,41,Mumbai,2026-01-09
103,41,Mumbai,2026-01-09
104,-3,Indore,2026-01-11
105,35, bengaluru ,2026-01-12
""")


def extract(source):
    return pd.read_csv(source, parse_dates=["signup_date"])


def transform(df):
    before = len(df)
    df = df.drop_duplicates()
    df = df.dropna(subset=["age"])
    df = df[df["age"].between(18, 100)].copy()
    df["age"] = df["age"].astype(int)
    df["city"] = df["city"].str.strip().str.title()
    print(f"transform: {before} rows in, {len(df)} rows out")
    return df


def load(df, path):
    df.to_csv(path, index=False)
    print(f"load: wrote {len(df)} rows to {path}")


clean = transform(extract(raw_csv))
load(clean, "clean_customers.csv")
print(clean.to_string(index=False))
```

```text
transform: 6 rows in, 3 rows out
load: wrote 3 rows to clean_customers.csv
 customer_id  age      city signup_date
         101   29      Pune  2026-01-05
         103   41    Mumbai  2026-01-09
         105   35 Bengaluru  2026-01-12
```

Printing rows in and rows out at each step is a cheap habit. A sudden jump in dropped rows is often the first sign that a source changed.

### 6.2 Intermediate example

Combine two sources. Orders come from a database table and customer details come from an API. After the join a validation step lists problems and moves bad rows into quarantine instead of silently dropping them.

```python
import pandas as pd

orders = pd.DataFrame({
    "order_id": [1, 2, 3, 4],
    "customer_id": [101, 102, 999, 101],
    "amount_inr": [499.0, 1299.0, 250.0, None],
})
customers_api = [
    {"customer_id": 101, "city": "Pune"},
    {"customer_id": 102, "city": "Delhi"},
]


def validate(df):
    problems = []
    if df["amount_inr"].isna().any():
        problems.append("amount_inr has nulls")
    if df["city"].isna().any():
        problems.append("orders with unknown customer_id")
    return problems


customers = pd.DataFrame(customers_api)
joined = orders.merge(customers, on="customer_id", how="left")
problems = validate(joined)
good = joined.dropna(subset=["amount_inr", "city"])
quarantine = joined.drop(good.index)

print("problems:", problems)
print("good rows:", len(good), "quarantined rows:", len(quarantine))
print(quarantine[["order_id", "customer_id", "amount_inr", "city"]].to_string(index=False))
```

```text
problems: ['amount_inr has nulls', 'orders with unknown customer_id']
good rows: 2 quarantined rows: 2
 order_id  customer_id  amount_inr city
        3          999       250.0  NaN
        4          101         NaN Pune
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An e-commerce platform runs a nightly batch pipeline that pulls orders and returns and inventory into its warehouse and checks row counts against the source systems. A separate streaming pipeline reads click events from Kafka so that recommendation features stay fresh within minutes. Both write to the same feature store that training and serving read from.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete incremental pipeline. It remembers the last loaded date in a state file and extracts only newer orders. It validates the schema and the values with a real exception rather than assert (assert statements are removed when Python runs with the -O flag). It writes one file per day so reruns overwrite instead of duplicating.

```python
import json
import tempfile
from pathlib import Path

import pandas as pd

EXPECTED = {"order_id": "int64", "customer_id": "int64", "amount_inr": "float64", "order_date": "str"}


class DataQualityError(Exception):
    pass


def extract_new(source, last_date):
    new = source[source["order_date"] > last_date] if last_date else source
    return new.copy()


def validate(df):
    schema = {c: str(t) for c, t in df.dtypes.items()}
    if schema != EXPECTED:
        raise DataQualityError(f"schema changed: {schema}")
    if df["order_id"].duplicated().any():
        raise DataQualityError("duplicate order_id")
    if (df["amount_inr"] <= 0).any():
        raise DataQualityError("non-positive amount")


def load_partitions(df, out_dir):
    for day, part in df.groupby("order_date"):
        part.to_csv(out_dir / f"orders_{day}.csv", index=False)
    return sorted(df["order_date"].unique())


def run(source, out_dir):
    state_file = out_dir / "state.json"
    last_date = json.loads(state_file.read_text())["last_date"] if state_file.exists() else None
    new = extract_new(source, last_date)
    if new.empty:
        print("no new data")
        return
    validate(new)
    days = load_partitions(new, out_dir)
    state_file.write_text(json.dumps({"last_date": days[-1]}))
    print(f"loaded {len(new)} rows for {days}")


source = pd.DataFrame({
    "order_id": [1, 2, 3],
    "customer_id": [101, 102, 101],
    "amount_inr": [499.0, 1299.0, 250.0],
    "order_date": ["2026-11-01", "2026-11-01", "2026-11-02"],
})

with tempfile.TemporaryDirectory() as tmp:
    out = Path(tmp)
    run(source, out)
    run(source, out)
    source.loc[len(source)] = [4, 103, 799.0, "2026-11-03"]
    run(source, out)
    source.loc[len(source)] = [5, 104, -10.0, "2026-11-04"]
    try:
        run(source, out)
    except DataQualityError as error:
        print("run stopped:", error)
    print("files:", sorted(p.name for p in out.glob("orders_*.csv")))
```

```text
loaded 3 rows for ['2026-11-01', '2026-11-02']
no new data
loaded 1 rows for ['2026-11-03']
run stopped: non-positive amount
files: ['orders_2026-11-01.csv', 'orders_2026-11-02.csv', 'orders_2026-11-03.csv']
```

### 7.2 Code explanation

- The state file is the watermark. The second run finds nothing new and does no work. The third run loads only the order from 3 November.
- validate compares the actual column types with EXPECTED. In pandas 3 text columns use the str dtype so a schema check written for older pandas (object) would fail here. Pin and test schema checks against the pandas version you run.
- The run with a negative amount stops before loading and the watermark does not move. After the source is fixed the next run picks up the same day again.
- Writing one file per day makes the load idempotent. Rerunning a day replaces its file instead of appending duplicate rows.
- This watermark only looks at order_date. Rows that arrive late for an older date would be missed. Real pipelines use an updated_at column or reprocess the last few days on every run.

### 7.3 Best coding practices

- Validate schema and value ranges and row counts on every run and fail loudly or quarantine.
- Log rows in and rows out and rows dropped at each step.
- Use explicit exceptions for data checks and not assert statements.
- Make loads idempotent so any day can be safely rerun.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas for small and medium data that fits in memory.
- Apache Spark and Polars and DuckDB for larger data on one machine or a cluster.
- dbt for SQL transformations inside a warehouse in the ELT pattern.
- Apache Kafka and Apache Flink for streaming pipelines.

### 8.2 Frameworks

Orchestrators such as Apache Airflow and Dagster and Prefect schedule batch pipelines. Cloud services such as AWS Glue and Google Cloud Dataflow and Azure Data Factory run managed ETL jobs.

### 8.3 Tools

Data validation tools such as Great Expectations and pandera and TensorFlow Data Validation let you declare expectations (no nulls in amount and age between 18 and 100) and run them on every batch.

### 8.4 When to use each

Use pandas for datasets that fit comfortably in memory. Use SQL in the warehouse when the data already lives there. Use Spark when data is too big for one machine. Use streaming only when the model really needs data fresher than a scheduled batch can give.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Downstream systems always receive clean and consistent and up-to-date data.
- Problems are caught at the source instead of inside a model.
- Replaces slow manual data preparation.

### 9.2 Drawbacks

- Becomes complex to maintain as the number of sources grows.
- A failed or stale pipeline can silently starve models of fresh data.
- Streaming pipelines are much harder to build and operate than batch ones.

### 9.3 Trade-offs

Data pipelines give reliable data delivery. They trade away simplicity and need careful design and monitoring as sources and volume grow. Strict checks catch more problems but also stop the pipeline more often so decide which checks fail the run and which only warn.

### 9.4 Common mistakes

- Skipping data quality checks so bad data reaches model training.
- Appending on rerun so a retried day creates duplicate rows.
- Not monitoring freshness so models train on a table that stopped updating days ago.
- Using a date watermark that misses late arriving records.

---

## 10. Best Practices

### 10.1 Industry standards

Build explicit data quality checks into the pipeline rather than assuming incoming data is clean. Treat schema changes from upstream teams as contracts that must be agreed in advance.

### 10.2 Optimization techniques

Process only new or changed data where possible and partition output by date.

### 10.3 Performance recommendations

Monitor pipeline runtime and success rate and data freshness as closely as model accuracy.

---

## 11. Real Company Usage

### 11.1 Airbnb

Apache Airflow was created at Airbnb in 2014 to schedule and monitor its data pipelines. It became an Apache project and is one of the most common orchestrators for data and ML pipelines.

### 11.2 LinkedIn

Apache Kafka was built at LinkedIn to move activity data between systems in real time and was open sourced in 2011. It is now the standard backbone for streaming data pipelines.

### 11.3 Uber

Uber created Apache Hudi to support incremental upserts on its data lake so pipelines could process only changed records instead of rewriting whole tables.

### 11.4 Google

Google's paper Data Validation for Machine Learning (MLSys 2019) describes how TFX checks every batch of training data against a schema before it reaches a model. The tool is open source as TensorFlow Data Validation.

### 11.5 Spotify

Spotify open sourced Luigi in 2012. It is a Python tool for building batch pipelines as a graph of dependent tasks.

### 11.6 Netflix

Netflix open sourced Maestro in 2024. It is the workflow orchestrator that schedules its large volume of data and ML pipelines.

### 11.7 Production architecture

A typical production setup has batch jobs in an orchestrator that load application data into a warehouse or lake every night and streaming jobs that handle events within seconds. Validation runs on every batch and freshness alerts fire when a table stops updating.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an incremental data pipeline that combines two sources and validates them and loads clean partitions that are safe to rerun.

### 12.2 Step-by-step implementation

1. Create two small sources such as an orders CSV and a customers list.
2. Write an extract function that reads only rows newer than a saved watermark.
3. Write a validate function that raises a clear exception for schema or value problems and quarantines bad rows.
4. Write a load function that writes one file per day and confirm that running the pipeline twice gives no duplicates.

### 12.3 Production-ready approach

A production-ready approach schedules the pipeline in an orchestrator with retries and alerts. It adds data validation on every batch and freshness monitoring and documents the expected schema with the teams that own each source.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a silent schema change in a source such as a renamed column or a new unit. Without a schema check it causes errors far downstream or silently corrupts data.

### 13.2 Debugging techniques

If a model starts behaving strangely check the data pipeline's recent output first. Compare row counts and null rates and value ranges with the last good run before touching model code.

### 13.3 Monitoring

Monitor success rate and runtime and row counts and data freshness (how old the newest row is). A sudden drop in rows is often more urgent than a failed job.

### 13.4 Logging

Log how many rows were read and dropped and quarantined at each step together with the reason.

### 13.5 Security

Data pipelines often carry personal data such as phone numbers and addresses. Apply least privilege access and mask or remove fields models do not need. Follow India's Digital Personal Data Protection Act and similar laws on what you may collect and keep.

### 13.6 Cost optimization

Process data incrementally and partition by date so you never reprocess the full history without a reason.

---

## 14. Summary

### 14.1 Key takeaways

- A data pipeline extracts and transforms and loads data reliably for downstream use.
- Batch and streaming and ETL and ELT are the common patterns.
- Validation and quarantine stop bad data before it reaches training.
- Incremental and idempotent loads make pipelines cheap and safe to rerun.

### 14.2 Important points to remember

- Build explicit data quality checks into the pipeline.
- Monitor freshness and row counts and not just job success.
- Process incrementally and make every load safe to rerun.

### 14.3 Quick revision

A data pipeline reliably extracts and cleans and delivers data. It is the foundation every ML pipeline depends on. The next lesson covers feature stores which keep the engineered features this pipeline produces so they can be reused for training and serving.

