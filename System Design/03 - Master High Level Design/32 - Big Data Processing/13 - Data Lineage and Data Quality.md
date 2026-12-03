# Data Lineage and Data Quality

*Master High Level Design › Big Data Processing*

Source: https://algorithmxlr8.io/hld/data-lineage-and-quality

A farm loan company in Guntur lends to about 2 lakh chilli and cotton farmers. A credit model reads each farmer's repayment history from a data warehouse and suggests how much to lend. Field officers trust its numbers.

One Friday the collections team made a small change. Their service began storing payment amounts in paise and not in rupees. It was a sensible change for that team. Nobody told the data team. No pipeline failed and every job finished with a green tick. The warehouse simply began to show farmers repaying 100 times more than they really had.

The credit model believed the farmers were doing very well and raised their limits. For 9 days it approved about ₹1.5 crore of risky loans a day. A finance manager finally noticed that monthly collections looked larger than the company's whole loan book. Then a second problem began. The company had 340 tables and 60 dashboards and 12 models. Nobody could say which of them used that column. It took a week of reading SQL by hand to find them all.

The team added two things. Automatic **quality checks** now watch data as it moves and a **lineage** graph shows how each column flows from source to report. When a similar change came months later a check stopped the pipeline in 10 minutes and the graph listed every affected table in about 2 minutes.

![A change to paise in the collections service flows through the raw payments table and clean payments table to repayment features and the credit model as well as to the finance dashboard](../images/data-lineage-and-quality/overview.png)

*One small change upstream silently reached everything downstream*

This topic explains **data lineage and data quality**. You will learn why data pipelines fail silently and how to measure whether data is good. You will also learn where to place checks and how data contracts stop bad changes early. Finally you will see how lineage is captured and how to run a data incident.

---

## 1. What Are Lineage and Quality?

**Data quality** asks whether the data is fit for its use. **Data lineage** records the origin of data and what happened to it and where it went. Quality tells you something is wrong. Lineage tells you where it started and who it reached.

> 💡 **Think of a Milk Cooperative**
> 
> A dairy cooperative collects milk from thousands of farmers. Each village centre tests fat and water content before accepting a can. The plant tests it again before packing.
> 
> Each packet carries a batch number. If a batch goes bad the dairy can trace it back to one tanker and even to the centres that filled it. It can also recall every packet from that batch at once.
> 
> **The tests at each stage are data quality checks. The batch number is lineage.**

---

## 2. Why Data Fails Silently

A service failure is loud because users see errors. A data failure is quiet. The job finishes on time and the dashboard loads. Only the numbers are wrong.

| Silent Failure | Example | Who Notices |
|---|---|---|
| Unit change | Rupees became paise | Finance after 9 days |
| Schema drift | A renamed column loads as empty | An analyst next week |
| Duplicate rows | A retry loads one day twice | Totals look too good |
| Missing data | One region's file never arrived | A regional manager |
| Late data | Yesterday's run has not finished | A morning meeting |
| Changed meaning | Active user now includes bots | Nobody for months |

The cost grows with time. Bad data is cheap to fix at the source and very costly once a model or a report has acted on it. People also lose trust. Once a manager finds one wrong number they start to keep private spreadsheets and the data team loses its purpose.

---

## 3. Measuring Data Quality

Quality has several dimensions. Each one needs its own checks.

| Dimension | Question | Example Check |
|---|---|---|
| Completeness | Is anything missing? | Rows today within 20 percent of normal |
| Validity | Does it fit the rules? | Amount above zero and a valid date |
| Accuracy | Does it match reality? | Daily total matches the bank statement |
| Uniqueness | Are there duplicates? | One row per payment id |
| Consistency | Do systems agree? | Warehouse count equals source count |
| Freshness | Is it recent enough? | Table updated in the last hour |

Accuracy is the hardest because you need something trustworthy to compare with. A count of rows can look perfect while every amount is wrong. The Guntur failure would have passed all the simple rules. Only a check on the typical size of a payment could have caught it.

---

## 4. Data Observability

You cannot write a rule for everything. **Data observability** applies monitoring ideas to data itself. It learns what normal looks like and alerts on changes.

| Signal | Watches | Catches |
|---|---|---|
| Freshness | When a table last changed | Stuck pipelines |
| Volume | Rows added per run | Missing or doubled loads |
| Distribution | Averages and null rates and top values | Unit changes and broken fields |
| Schema | Columns and types | Renames and dropped fields |
| Lineage | Links between assets | Which alerts share one cause |

A simple distribution check compares today's mean with the last 30 days. If it moves by more than three standard deviations the check raises an alert. That single rule would have caught the paise change on its first run. Seasonal data needs care because harvest months really are different. Compare against the same weekday or the same month last year.

The **Three Pillars of Observability** topic covers monitoring for services. Data needs the same care with different signals.

---

## 5. Where to Place Checks

Check early so that bad data travels the shortest distance.

| Stage | Check | Tool Examples |
|---|---|---|
| Source | Schema and contract tests in CI | Schema registry |
| Ingestion | Row counts and freshness | Airflow sensors |
| Transformation | Rules on models | dbt tests and Great Expectations |
| Serving | Business totals and anomalies | Soda and Monte Carlo |
| Model input | Feature drift | Evidently |

### 5.1 Write Audit Publish

Checks that run after publishing are too late since consumers have already read the bad rows. The **write audit publish** pattern fixes that.

![A pipeline run writes to a staging table and quality checks audit it then a pass publishes to the production table while a failure stops the run and alerts and consumers keep the old data](../images/data-lineage-and-quality/wap.png)

*Data is checked before anyone can read it*

Consumers see yesterday's good data rather than today's bad data. Iceberg branches and Delta Lake make this cheap because publishing is only a metadata change.

### 5.2 What to Do When a Check Fails

| Response | When to Use | Trade Off |
|---|---|---|
| Block the pipeline | Critical money and model tables | Data arrives late |
| Quarantine bad rows | A few bad rows among many | Totals are briefly incomplete |
| Warn only | New checks and minor tables | Bad data still flows |

Treat a new check as a warning during its first weeks. A noisy check that blocks pipelines will soon be turned off. Each alert should go to a named owner.

---

## 6. Data Contracts

The Guntur problem began because the producer did not know anyone depended on its column. A **data contract** is a written agreement between the producer of data and its consumers.

- **Schema:** field names and types.
- **Meaning:** amount is in paise and includes GST.
- **Rules:** amount is never negative.
- **Freshness:** events arrive within 5 minutes.
- **Owner:** who to call and how changes are announced.

Contracts work best when they are enforced in code. A check in the producer's CI compares the new schema with the contract and fails the build on a breaking change. A schema registry can refuse incompatible events at publish time. The **Data Formats** topic explains how Avro and Protobuf handle schema changes. This also moves ownership to the place where it belongs. Service teams treat their data as an API with users.

### 6.1 Changes That Pass Every Schema Check

Rupees to paise keeps the same integer type so no schema check can see it. That is why contracts must state meaning and why distribution checks still matter. Safer practice is to add a new column named amount_paise and retire the old one slowly. A name that carries the unit prevents this whole class of bug.

---

## 7. Data Lineage

Lineage is a graph. Nodes are tables and columns and dashboards and models. Edges show that one was built from another.

### 7.1 Levels of Detail

| Level | Shows | Value |
|---|---|---|
| System | Service to warehouse to dashboard | Good for a big picture |
| Table | Which tables feed which | Good for job order and ownership |
| Column | Which columns feed which | Exact impact of a change |

![Column lineage where payments.amount feeds clean.amount_rupees which feeds features.avg_repayment and finance.daily_total and those reach credit model v7 and the CFO dashboard while payments.upi_ref only feeds clean.reference](../images/data-lineage-and-quality/columns.png)

*Column lineage shows exactly what a change touches*

Table lineage would have flagged everything that touches the payments table. Column lineage shows that only amount matters and that upi_ref is safe. That saves a great deal of checking.

### 7.2 How Lineage Is Captured

| Method | How It Works | Limits |
|---|---|---|
| SQL parsing | Read queries and find inputs and outputs | Misses code outside SQL |
| Runtime capture | Jobs report what they read and wrote | Each engine needs an integration |
| Query logs | Mine warehouse history | Only covers that warehouse |
| Manual entry | People document links | Goes stale quickly |

**OpenLineage** is an open standard for runtime capture with support for Airflow and Spark and dbt. Automatic capture matters because hand drawn lineage is wrong within weeks.

### 7.3 What Lineage Is Used For

- **Impact analysis:** before a change see every affected consumer.
- **Root cause:** follow a bad number upstream to its source.
- **Compliance:** show where personal data flows for an audit under the DPDP Act.
- **Clean up:** find tables that nobody reads and save storage cost.
- **Backfills:** know the right order to rebuild downstream tables.

---

## 8. Catalogs and Ownership

Tools fail without owners. A **data catalog** is a searchable list of data assets with their owners and meaning and lineage.

| Tool | Notes |
|---|---|
| DataHub | Open source catalog that began at LinkedIn |
| Amundsen | Open source catalog from Lyft |
| OpenMetadata | Open source with built in quality tests |
| Atlan and Collibra | Commercial platforms |

Mark a small number of tables as **certified** so that people know which ones to trust. Each of them has an owner and tests and a freshness promise. A **data SLA** might say the finance table is ready by 7 AM with at least 99.5 percent of rows. The **Data Warehousing** topic explains how such tables are organised.

---

## 9. Running a Data Incident

Treat bad data like a production outage.

1. **Detect:** a check or a person raises an alert.
2. **Assess:** use lineage to list affected tables and consumers.
3. **Contain:** pause pipelines and label dashboards as unreliable.
4. **Tell people:** warn consumers before they act on bad numbers.
5. **Fix the source:** repair the producer or the transformation.
6. **Backfill:** rerun affected partitions in lineage order.
7. **Learn:** add a check so that the same fault cannot happen twice.

Backfills need jobs that are safe to rerun. Overwriting one date partition at a time gives clean results without duplicates. The **Idempotency** topic explains the principle. Models trained on bad data may need retraining too. Decisions already made such as loans need a business review.

---

## 10. A Worked Example

Here is the Guntur system in numbers.

> 💡 **Dry Run**
> 
> - **Data:** about 3 lakh payments a day with an average of about ₹4,000.
> - **The fault:** the average jumps to about ₹4 lakh while row counts stay normal.
> - **Old result:** 9 days at ₹1.5 crore of risky loans is ₹13.5 crore.
> - **New check:** mean over the last 30 days is ₹4,000 with a standard deviation of ₹300. A value of ₹4 lakh is far beyond 3 standard deviations.
> - **Detection:** the staging audit fails on the first run in about 10 minutes and nothing is published.
> - **Impact list:** column lineage shows 14 tables and 3 dashboards and 2 models in about 2 minutes.
> - **Coverage:** 180 tests on the 40 most used tables finish in about 6 minutes.
> - **Cost:** about ₹8,000 a month in warehouse compute.
> - **Backfill if needed:** rerunning 14 tables in lineage order takes about 40 minutes.

| Measure | Green Jobs Only | Checks and Lineage |
|---|---|---|
| Time to detect | 9 days | About 10 minutes |
| Risky loans approved | About ₹13.5 crore | None |
| Time to find affected assets | A week by hand | About 2 minutes |
| Who found it | A finance manager | An automatic check |
| Ongoing cost | None | About ₹8,000 a month |

---

## 11. Real World Examples

Many data teams have shared this journey.

| Company | Practice |
|---|---|
| LinkedIn | Built DataHub to track metadata and lineage |
| Netflix | Popularised write audit publish with Iceberg |
| Airbnb | Certifies key datasets through its Midas process |
| Uber | Runs data quality checks on critical tables at large scale |
| GoCardless | Wrote early about data contracts between teams |

---

## 12. Common Mistakes

These mistakes leave data teams guessing.

- **Treating a green job as good data:** success only means the code ran.
- **Checking only row counts:** every value can be wrong with a perfect count.
- **Checking after publishing:** consumers already read bad rows.
- **Hand drawn lineage:** it is out of date within weeks.
- **Hundreds of noisy alerts:** people stop reading them.
- **No owner for a table:** alerts go nowhere.
- **Columns with no unit in the name:** amount can mean anything.
- **Silent changes by producers:** downstream teams find out from angry users.

---

## 13. Questions Interviewers Ask

These questions come up in data engineering rounds.

- **What is data lineage?** A record of where data came from and how it changed and where it went.
- **Why do data failures go unnoticed?** Jobs succeed while the values inside are wrong.
- **What are the dimensions of quality?** Completeness and validity and accuracy and uniqueness and consistency and freshness.
- **What is write audit publish?** Write to staging and test and only then expose the data.
- **What is a data contract?** An enforced agreement on schema and meaning between producer and consumers.
- **Would a schema check catch rupees changing to paise?** No. You need a distribution check.
- **Why is column lineage better than table lineage?** It shows the exact impact of a change.
- **How do you repair bad data?** Fix the source and rebuild downstream tables in order.

> **Golden Rule**
> 
> A green job only proves the code ran. Test the data itself before anyone reads it and keep a map of where every number came from.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Quality | Is the data fit for use |
| Lineage | Origin and path of every value |
| Silent failure | Jobs pass and numbers are wrong |
| Dimensions | Complete and valid and accurate and unique and fresh |
| Observability | Freshness and volume and distribution and schema |
| Write audit publish | Test before exposing |
| Data contract | Schema and meaning and owner |
| Column lineage | Exact impact of a change |
| OpenLineage | Standard for runtime capture |
| Catalog | Searchable assets with owners |
| Backfill | Rebuild tables from upstream to downstream |
| Naming | Put the unit in the column name |
