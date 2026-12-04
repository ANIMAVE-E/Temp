# Data Sources

*AI Engineer › Machine Learning Fundamentals › Data Collection & Understanding* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/data-sources

The previous lesson covered time series data where every row carries a timestamp. This lesson steps back and asks a more basic question. Where does the data for a machine learning project actually come from? The next lesson covers data quality which checks whether the data you collected can be trusted.

![A database an API and files all combining into one dataset](../images/data-sources/1785841413932-779320013.png)

*This is exactly how real datasets often come together: pulling data from several different original sources.*

---

## 1. Introduction

### 1.1 What is it?

A data source is any place your training data comes from. It can be a company database. It can be a CSV export or a log file. It can be an API that returns JSON. It can also be a public dataset that someone else collected such as the ones on Kaggle or the UCI Machine Learning Repository.

In most real projects one source is not enough. The rows you need are split across several systems. Your job is to find every useful source and combine them into one table where each row is one example and each column is a feature or the label.

### 1.2 Why does it exist?

A model can only learn patterns that exist in the data you give it. If the one signal that explains customer churn sits in the app event logs and you only pull the billing table then no algorithm can recover that signal. Choosing data sources is how you decide what the model is even allowed to see.

### 1.3 Why should you learn it?

In industry you are rarely handed a clean dataset. You are handed a business question. Turning that question into a dataset means knowing which systems hold the features and which system holds the label. This is often where a large share of the real effort goes. Learning it early also prepares you for the next two lessons on data quality and data leakage which both start at the source.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A food delivery startup in Bengaluru wants to predict how many minutes an order will take. The order details live in its PostgreSQL database. Rider locations come from the rider app as event logs. Rain and temperature come from a weather API. Festival days come from a small CSV that the operations team maintains by hand.
> 
> No single source can answer the question. The delivery time depends on distance and traffic and weather and festivals together. The data scientist has to pull all four and join them on order time and city.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A lending company wants a model that predicts whether a new borrower will miss EMIs. Its own loan records give the label because they show who defaulted in the past. Credit bureau reports add the borrower's repayment history with other lenders. Bank statements shared with the borrower's consent add income and spending patterns. Each source needs a different access route and a different agreement before it can be used.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a clear list of sources teams either miss strong signals or pull data they are not allowed to use. Both mistakes are expensive. The first gives a weak model. The second can break privacy law or a data licence and force the whole model to be thrown away.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Data source | Any system or file your training rows or labels come from |
| First-party data | Data your own organisation collects such as orders or app events |
| Third-party data | Data bought or licensed from another company such as credit bureau or market data |
| Public dataset | Data released openly for reuse such as UCI or Kaggle or data.gov.in datasets |
| Primary data | Data collected for this exact project such as a survey you run yourself |
| Secondary data | Data collected earlier for some other purpose and reused for ML |
| Batch source | A source you pull from on a schedule such as a nightly database export |
| Streaming source | A source that pushes events continuously such as clicks sent through Kafka |
| Label source | The system that tells you the correct answer for each row such as a refund table that marks fraud |

### 3.2 Fundamental principles

Three principles guide every choice of source. First the source must actually contain information about the target you want to predict. Second the data must be available at the moment the model will make a prediction in production. Third you must have the legal and ethical right to use it for this purpose.

The second principle trips up many beginners. If a column only gets filled after the event you are predicting then it cannot be a feature. A delivery rating is only known after the delivery. Using it to predict delivery time would look brilliant in testing and fail in real use. This problem is called data leakage and it gets its own lesson shortly.

![PDF files web pages databases and APIs all feeding into one ingestion step that produces one unified store of data](../images/data-sources/1785785327865-617197754.png)

*The diagram says document ingestion but the idea is the same for ML. Many sources go through one collection step and come out as one consistent dataset.*

### 3.3 Important components

| Source type | Typical format | Example | Watch out for |
|---|---|---|---|
| Relational databases | Tables queried with SQL | Orders table in PostgreSQL or MySQL | Heavy queries slowing the live app |
| Data warehouses and lakes | Tables in BigQuery or Snowflake or Parquet files on S3 | A year of cleaned sales history | Definitions that differ between teams |
| Files | CSV or Excel or JSON or Parquet | Monthly report shared by the finance team | Manual edits and changing column names |
| APIs | JSON over HTTP | Weather or payment gateway API | Rate limits and changing response shapes |
| Logs and event streams | JSON lines or Kafka topics | App clicks and page views | Huge volume and duplicate events |
| Web scraping | HTML pages | Public product prices | Site terms and copyright and broken parsers |
| Public datasets | Downloadable files | Kaggle or UCI or OpenML or Hugging Face datasets | Licence terms and a mismatch with your real users |
| Sensors and devices | Time series readings | Smart meter or GPS readings | Gaps and drift in the device itself |
| Surveys and human labelling | Forms or annotation tools | Agents tagging support tickets | Bias and inconsistent labellers |

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write down what one row means and what the label is. For example one row is one order and the label is delivery minutes.
> - List every system that might hold a useful feature or the label.
> - Check access and licence and privacy rules for each one before pulling anything.
> - Pull a small sample from each source and look at it.
> - Check that each feature would be known at prediction time.
> - Find the join keys such as order_id or customer_id or city and date.
> - Join the sources into one table and record where every column came from.
> - Hand the table to data quality checks which the next lesson covers.

### 4.2 Internal processing

In Python most sources end up as a pandas DataFrame. pd.read_csv reads CSV files. pd.read_excel reads spreadsheets. pd.read_parquet reads Parquet files from disk or cloud storage. pd.read_sql runs a SQL query through a database connection and returns the result as a DataFrame. API responses arrive as JSON so you parse them with the json module or response.json() and then flatten nested fields with pd.json_normalize.

Once every source is a DataFrame the merge method joins them on a shared key. The type of join matters. An inner join keeps only rows found in both tables. A left join keeps every row from the main table and fills NaN where the other source has no match. Those NaN values are your first clue about gaps between sources.

### 4.3 Data flow

Data flows from each source through a reader that matches its format. The readers produce DataFrames. The DataFrames are joined on keys into one wide table. That table is saved as a versioned snapshot such as a Parquet file with a date in its name. Every later step including cleaning and EDA and training reads from that snapshot instead of hitting the live systems again.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A common layout in companies has three layers. Operational systems such as the app database and payment service run the business. A pipeline copies their data every night or every hour into a warehouse or data lake. Data scientists build training datasets from the warehouse and not from the live database. This keeps heavy analytical queries away from the systems customers are using.

### 5.2 Component interaction

- Operational databases and event streams produce the raw records.
- Scheduled jobs often run with tools such as Airflow copy those records into the warehouse.
- A dataset building query or script joins warehouse tables with external API data and public data.
- The finished training table is versioned so a model can always be traced back to the exact data it learned from.

### 5.3 Scalability considerations

A CSV with fifty thousand rows fits easily in pandas. A click log with five hundred million rows does not. For large sources push the filtering into the source itself with a SQL WHERE clause or read only the columns you need. Columnar formats like Parquet make this much faster. pd.read_csv can also read a file in pieces with the chunksize argument. Beyond that point teams move to Spark or run the heavy work inside the warehouse.

### 5.4 Where it fits in production

In production the same sources must feed the model when it makes live predictions. A feature that took a week to arrive in the warehouse cannot be used for a prediction that has to happen in one second. So every source has two questions attached. Can I get it for training? Can I get it fast enough at prediction time?

---

## 6. Examples

### 6.1 Beginner example

The simplest source is a dataset bundled with a library. scikit-learn ships a few small datasets that load without internet. This is handy for practice but remember that such datasets are already clean and tidy unlike real company data.

```python
from sklearn.datasets import load_iris

iris = load_iris(as_frame=True)
df = iris.frame
print(df.shape)
print(df.columns.tolist())
print(df["target"].value_counts().sort_index().to_dict())
```

```text
(150, 5)
['sepal length (cm)', 'sepal width (cm)', 'petal length (cm)', 'petal width (cm)', 'target']
{0: 50, 1: 50, 2: 50}
```

Larger public datasets can be downloaded with sklearn.datasets.fetch_openml or the Hugging Face datasets library. Those need an internet connection the first time and then use a local cache.

### 6.2 Intermediate example

Here two sources are combined. Orders come from a CSV export and weather comes from an API that returns nested JSON. The CSV and the API response are written inline so the code runs anywhere.

```python
import io
import json
import pandas as pd

orders_csv = io.StringIO(
    "order_id,city,distance_km,delivery_min\n"
    "101,Bengaluru,3.2,28\n"
    "102,Pune,5.8,41\n"
    "103,Bengaluru,1.5,19\n"
)
orders = pd.read_csv(orders_csv)

api_response = json.loads("""
{"results": [
  {"city": "Bengaluru", "weather": {"rain_mm": 12.0, "temp_c": 24}},
  {"city": "Pune", "weather": {"rain_mm": 0.0, "temp_c": 31}}
]}
""")
weather = pd.json_normalize(api_response["results"])

data = orders.merge(weather, on="city", how="left")
print(data.to_string(index=False))
```

```text
order_id      city  distance_km  delivery_min  weather.rain_mm  weather.temp_c
      101 Bengaluru          3.2            28             12.0              24
      102      Pune          5.8            41              0.0              31
      103 Bengaluru          1.5            19             12.0              24
```

pd.json_normalize turns the nested weather object into flat columns named weather.rain_mm and weather.temp_c. The left join keeps every order even if the API had no data for a city.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Credit scoring is a classic multi source problem. A lender joins its own application form data with credit bureau history and bank statement data. In India these bureau reports come from licensed credit bureaus such as CIBIL and Experian. Bank statements can be shared with the customer's consent through the Account Aggregator framework. Each source has its own contract and consent rules and its own refresh schedule. The data science team keeps a written record of which feature came from which source so audits can be answered.

---

## 7. Code Implementation

### 7.1 Complete implementation

This example builds a small churn training table from three sources. Customer details come from a SQL database. Payment history comes from a CSV file. App usage comes from a list of JSON events. An in-memory SQLite database stands in for the real company database.

```python
import io
import sqlite3
import pandas as pd

conn = sqlite3.connect(":memory:")
conn.execute("CREATE TABLE customers (customer_id INTEGER, age INTEGER, city TEXT)")
conn.executemany(
    "INSERT INTO customers VALUES (?, ?, ?)",
    [(1, 29, "Delhi"), (2, 41, "Chennai"), (3, 35, "Indore")],
)
customers = pd.read_sql("SELECT customer_id, age, city FROM customers", conn)

payments_csv = io.StringIO(
    "customer_id,late_payments,churned\n"
    "1,0,0\n"
    "2,3,1\n"
    "3,1,0\n"
)
payments = pd.read_csv(payments_csv)

app_events = [
    {"customer_id": 1, "sessions_last_30d": 22},
    {"customer_id": 2, "sessions_last_30d": 2},
]
events = pd.DataFrame(app_events)

customers["source_db"] = "crm_sqlite"
training = (
    customers.merge(payments, on="customer_id", how="inner")
    .merge(events, on="customer_id", how="left")
)
print(training.to_string(index=False))
print("rows:", len(training))
print("missing sessions:", int(training["sessions_last_30d"].isna().sum()))
```

```text
customer_id  age    city  source_db  late_payments  churned  sessions_last_30d
           1   29   Delhi crm_sqlite              0        0               22.0
           2   41 Chennai crm_sqlite              3        1                2.0
           3   35   Indore crm_sqlite              1        0                NaN
rows: 3
missing sessions: 1
```

### 7.2 Code explanation

- pd.read_sql sends a SQL query through the connection and returns the rows as a DataFrame. With a real database you would pass a SQLAlchemy engine for PostgreSQL or MySQL instead of the SQLite connection.
- pd.read_csv reads the payment export. Here io.StringIO pretends to be a file so the example needs no disk access.
- The app events start life as a list of dictionaries which is what parsed JSON usually looks like. pd.DataFrame turns it into a table.
- The inner join with payments keeps only customers who have a label because a row without a label cannot be used for training.
- The left join with events keeps customer 3 even though the event source has no record. The NaN in sessions_last_30d shows a gap between sources that the data quality step must handle.
- The source_db column records where the rows came from. In a bigger project this lineage information usually lives in metadata rather than a column.

### 7.3 Best coding practices

- Keep connection strings and API keys in environment variables and never inside notebooks.
- Select only the columns you need in SQL instead of SELECT star so the query is faster and the dataset is easier to read.
- Check row counts before and after every join. A sudden jump means duplicate keys and a sudden drop means missing keys.
- Save each finished pull as a dated snapshot so training can be repeated with the exact same data.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas for reading CSV and Excel and JSON and Parquet and SQL results into DataFrames.
- SQLAlchemy for connecting pandas to databases such as PostgreSQL and MySQL.
- requests or httpx for calling REST APIs.
- BeautifulSoup and Scrapy for scraping web pages when the site allows it.
- scikit-learn datasets and the Hugging Face datasets library for public datasets.

### 8.2 Frameworks

Apache Spark reads and joins sources that are too large for one machine. Apache Airflow and similar schedulers run the jobs that pull from each source on a timetable. Apache Kafka carries streaming events from apps to the systems that store them.

### 8.3 Tools

Warehouses such as BigQuery and Snowflake and Amazon Redshift are where most training data is assembled in larger companies. DVC versions dataset files alongside code. Data catalogs record which tables exist and who owns them so you can find a source before you ask around for it.

### 8.4 When to use each

| Situation | Good choice |
|---|---|
| Small files or a sample for exploration | pandas readers directly |
| Company tables already in a warehouse | SQL in the warehouse then read the result with pandas |
| Data from another service | requests or httpx plus pd.json_normalize |
| Hundreds of millions of rows | Spark or warehouse SQL |
| Practice or benchmarking | Public datasets from Kaggle or UCI or OpenML or Hugging Face |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Combining sources often adds strong signals that no single table has such as weather for delivery time.
- A written source inventory makes it easy to rebuild a dataset months later.
- Public datasets let you start learning and prototyping before company data access is approved.

### 9.2 Drawbacks

- Every extra source is one more thing that can break or change format.
- Joins between sources can silently drop or duplicate rows when keys do not match.
- Third-party data costs money and comes with usage limits written into the contract.

### 9.3 Trade-offs

More sources can mean a better model but also more maintenance and more legal review. A good rule is to add a source only when it clearly improves validation results. Freshness is another trade-off. A static source such as a list of pin codes can be pulled once. A dynamic source such as daily transactions must be pulled again on a schedule or the model slowly goes out of date.

![A static source that rarely changes needing a one-time pull and a dynamic source that changes often needing repeated incremental pulls](../images/data-sources/1785785338620-61119605.png)

*A static source is pulled once. A dynamic source has to be pulled again and again so the model keeps learning from fresh data.*

### 9.4 Common mistakes

- Using a column that is only filled after the outcome happens which leaks the answer into training.
- Training on a public dataset that looks nothing like your real users. A model trained on American house prices will not price flats in Pune.
- Joining on a key like city name that is spelt differently in two sources such as Bengaluru and Bangalore.
- Scraping a site or reusing personal data without checking its terms and consent.

---

## 10. Best Practices

### 10.1 Industry standards

Many teams keep a short datasheet for every dataset. It records where the data came from and how it was collected and what it may be used for. The idea comes from the paper Datasheets for Datasets by Gebru and others. In India personal data must also be handled under the Digital Personal Data Protection Act 2023 which makes consent and purpose central.

### 10.2 Optimization techniques

Start with the one or two sources closest to the label. Build a simple baseline model. Then add one source at a time and keep it only if validation scores improve. This avoids weeks of integration work for a source that adds nothing.

### 10.3 Performance recommendations

Read from replicas or the warehouse and not from the primary production database. Filter by date and select columns at the source. Store pulled data in Parquet which loads much faster than CSV and keeps column types.

---

## 11. Real Company Usage

### 11.1 ImageNet

ImageNet is a well known example of building a dataset from mixed sources. Candidate images were collected from internet image search. Human workers on Amazon Mechanical Turk then checked and labelled them. The result was a labelled dataset of over a million training images that drove much of the progress in computer vision after 2012.

### 11.2 OpenAI GPT-3

The GPT-3 paper lists its training sources openly. They are a filtered version of Common Crawl web data plus WebText2 and two book corpora and English Wikipedia. Higher quality sources were sampled more often than their raw size would suggest. This shows that choosing and weighting sources is a design decision even for very large models.

### 11.3 Netflix

The Netflix Prize released about 100 million anonymised movie ratings so outside teams could improve its recommendation system. Ratings were first-party data collected from its own users. Researchers later showed that some users could be re-identified by matching with public IMDb reviews. It remains a standard warning about privacy when releasing a data source.

### 11.4 Uber

Uber's engineering blog describes its Michelangelo ML platform. Features for training were computed from its data lake while some features for live predictions came from streaming data through Kafka. This split between batch sources and streaming sources is common in large production systems.

### 11.5 Government of India open data

The Open Government Data Platform at data.gov.in publishes thousands of datasets from ministries and departments. Students and startups use it for crop and rainfall and census related projects. It is a good free source for Indian context data that you can join with your own records.

### 11.6 Kaggle and UCI

Kaggle and the UCI Machine Learning Repository host thousands of public datasets. Many classic teaching datasets such as Iris and Adult Income come from UCI. They are ideal for learning but each one has its own licence so check it before using one in a product.

### 11.7 Production architecture

A typical production setup copies data from operational databases and event streams into a warehouse on a schedule. Training datasets are built from the warehouse and saved as versioned snapshots. Live predictions read fresh features from a fast store so the model sees the same features at training time and at prediction time.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small dataset that predicts daily cycle or two wheeler rentals for a city by combining a rentals table with weather and a holiday list. You can use the public Bike Sharing dataset from UCI as the rentals source and make a tiny holiday CSV yourself.

### 12.2 Step-by-step implementation

1. Decide that one row is one day and the label is the number of rentals.
2. Load the rentals data with pd.read_csv and keep only the date and count columns.
3. Create a holidays CSV by hand with a date column and a holiday name column.
4. Create or load a weather table with date and temperature and rainfall.
5. Join all three on date with left joins and print the row count after each join.
6. Write a short note listing each source and its licence and when it was pulled.
7. Save the final table as Parquet for the EDA lessons ahead.

### 12.3 Production-ready approach

In a production version each source would get its own small loader function with tests. A scheduler would run the loaders daily. The joined table would be written with a date stamp and a check would fail the job if row counts or missing values moved far from normal.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a join on keys with different types or spellings. customer_id may be an integer in one source and a string in another. The merge then matches nothing or pandas raises an error. Another common bug is time zones. One source stores UTC and another stores IST so daily joins are off by five and a half hours.

### 13.2 Debugging techniques

Print the shape of every DataFrame before and after each join. Use merge with indicator=True to see which rows came from only one side. Check that join keys are unique with df[key].is_unique when you expect one row per key.

### 13.3 Monitoring

Track row counts and the share of missing values per source every time the pipeline runs. A sudden drop usually means an upstream system changed. Catching it here is far cheaper than discovering it as a silent drop in model accuracy.

### 13.4 Logging

Log the query or file path and the pull time and the row count for every source. When a model behaves strangely this log lets you see exactly which data it was trained on.

### 13.5 Security

Use read only credentials for pulling training data. Remove or mask personal fields such as phone numbers and Aadhaar numbers that the model does not need. Limit who can read raw extracts that still contain personal data.

### 13.6 Cost optimization

Warehouses often charge by data scanned and paid APIs charge per call. Filter by date and select only needed columns. Cache API responses locally during development so you do not pay for the same call many times.

---

## 14. Summary

### 14.1 Key takeaways

- A data source is any system or file that provides your training rows or labels.
- Real ML datasets usually combine several sources joined on shared keys.
- Every feature must be available at prediction time and legally usable.

### 14.2 Important points to remember

- Know your label source first because without labels there is no supervised learning.
- Check row counts and missing values after every join.
- Record where each column came from and save dated snapshots.
- The next lesson covers data quality which checks whether the collected data is accurate and complete.

### 14.3 Quick revision

Data sources include databases and warehouses and files and APIs and logs and public datasets. Define the row and the label first. Then pull each source into a DataFrame and join them carefully and record where everything came from. The next lesson on data quality checks whether that combined data can be trusted.

