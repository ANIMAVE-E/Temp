# OLTP vs OLAP

*Master High Level Design › Big Data Processing*

Source: https://algorithmxlr8.io/hld/oltp-vs-olap

A bus ticket company in Moradabad sells tickets on 900 routes across Uttar Pradesh. Its PostgreSQL database holds 50 crore booking rows from eight years. Each booking takes a few milliseconds and the site runs smoothly.

At the end of each month the finance team ran a report of revenue by route and month. The query scanned every booking and ran for 40 minutes. It filled the disk cache and pushed out the pages that bookings needed. Ticket searches slowed from 30 ms to 4 seconds. On a festival weekend before Diwali someone ran that report at noon and bookings failed for a quarter of an hour.

The team first added a read replica which saved the primary but the report still took 40 minutes. Analysts had started to ask harder questions such as seat use by bus type in each festival week. Each new question meant another slow query.

The real problem was that one database was being asked to do two very different jobs. The team kept PostgreSQL for bookings and streamed every change into ClickHouse. The same monthly report now takes under 2 seconds and no ticket buyer ever feels it.

![App users book one ticket on an OLTP PostgreSQL database and a CDC stream copies changes to an OLAP ClickHouse warehouse that serves dashboards such as revenue by route](../images/oltp-vs-olap/overview.png)

*One system runs the business and another analyses it*

This topic explains **OLTP and OLAP**. You will learn how the two workloads differ and why one database struggles with both. You will also learn why column storage makes analytics so fast and how star schemas shape the data. Finally you will see how to move data between the two and when a single system can serve both.

---

## 1. Two Kinds of Work

**OLTP** means online transaction processing. It runs the daily business through many small reads and writes such as booking a seat. **OLAP** means online analytical processing. It answers questions about the business by scanning large amounts of history such as total revenue by route.

> 💡 **Think of a Shop Counter and the Accountant**
> 
> A shop counter handles one customer at a time. Each sale is quick and the billing book must be right at that moment. Hundreds of small entries are made through the day.
> 
> At the end of the year an accountant studies the books. The accountant adds up thousands of entries by month and by product. This takes days and nobody wants it happening at the counter while customers wait.
> 
> **OLTP is the counter and OLAP is the accountant. Both use the same facts but they need very different ways of working.**

---

## 2. Comparing the Two

The table below shows how differently the two workloads behave.

| Point | OLTP | OLAP |
|---|---|---|
| Main users | Customers and apps | Analysts and dashboards |
| Typical query | Fetch or change a few rows | Scan and group millions of rows |
| Columns used | Most of a row | A few of many columns |
| Latency | Milliseconds | Seconds to minutes |
| Concurrency | Thousands of users | Tens of users |
| Data | Current state | History |
| Schema | Normalized | Star schema or wide tables |
| Writes | Constant small updates | Bulk or streamed loads |
| Storage | Rows | Columns |
| Examples | PostgreSQL and MySQL | ClickHouse and BigQuery and Snowflake |

---

## 3. Why One Database Struggles With Both

Running analytics on the database that serves customers causes predictable damage.

- **Buffer cache pollution:** a large scan pushes hot booking pages out of memory.
- **Disk and CPU contention:** one long query can use several cores for many minutes.
- **Long transactions:** in PostgreSQL an open snapshot delays vacuum so tables bloat.
- **Wrong indexes:** indexes that speed up reports slow down every write.
- **Wrong layout:** row storage reads many columns that the report does not need.

A read replica fixes the first few by moving the load. It does not fix the last one. A row database is simply built for a different shape of work. The **Read Replicas** topic explains the limits of replicas.

### 3.1 Why Indexes Do Not Solve It

A natural first idea is to add indexes. An index helps when a query picks a small share of rows. A monthly total touches nearly every row so the database reads the whole table anyway. Adding one index for each analyst question also slows every booking since each write must update each index. Analysts ask new questions each week and no fixed set of indexes can keep up.

---

## 4. Row and Column Storage

The layout on disk is the heart of the difference.

![A row store keeps whole rows together such as id 1 with Delhi and 450 rupees and 37 other fields while a column store keeps all ids together and all cities together and all fares together](../images/oltp-vs-olap/columns.png)

*Row stores keep rows together and column stores keep columns together*

| Query | Row Store | Column Store |
|---|---|---|
| Fetch one booking by id | Very fast with one page read | Slower as it touches many columns |
| Sum fares for a year | Reads every full row | Reads one column |
| Change one field | Simple in place update | Costly and often batched |

### 4.1 Why Columns Are So Fast for Analytics

- **Read less:** a query on 3 of 40 columns skips the other 37.
- **Compress better:** similar values sit together. A city column with 900 repeated names shrinks hugely.
- **Run length encoding:** a sorted column stores Agra 1,200 times as one entry.
- **Vectorised execution:** the CPU processes batches of values in tight loops.
- **Skip blocks:** min and max values for each block let whole blocks be skipped.

### 4.2 The Maths of a Scan

With 50 crore rows at 200 bytes each the table holds 100 GB. A row store reads all of it. At 500 MB a second that is 200 seconds with an ideal disk and far more in practice. A column store reads 3 columns of 8 bytes each which is 12 GB. After 4 times compression that is 3 GB and takes 6 seconds at the same speed. With 8 cores working in parallel it finishes in a second or two.

### 4.3 How Column Stores Handle Writes

Writing one row into many columns is expensive so column stores do not write row by row. New data lands in a small buffer or a new sorted part. Background jobs later merge those parts into larger ones. ClickHouse calls this family of engines MergeTree and the idea resembles the **LSM Trees** topic. This is why large batches work far better than a stream of single inserts. A common rule is to batch at least a few thousand rows or wait a second or two.

---

## 5. Modelling Data for Analytics

OLTP schemas avoid repetition so that updates stay safe. Analytics wants the opposite. Queries should be simple and need few joins.

### 5.1 Star Schema

A **star schema** puts one large fact table at the centre with smaller dimension tables around it.

![A fact table of bookings with date route bus and customer ids plus seats and fare is surrounded by dimension tables for date and route and bus and customer](../images/oltp-vs-olap/star.png)

*A star schema joins one fact table to its dimensions*

| Table Type | Holds | Size | Example |
|---|---|---|---|
| Fact | Measurable events | Billions of rows | Bookings with seats and fare |
| Dimension | Descriptions of things | Thousands of rows | Route with from and to |

A **snowflake schema** splits dimensions into further tables to save space but it needs more joins. Many modern systems use one wide table with everything in it since column stores compress the repeats so well. The **Denormalization** topic explains the trade off.

### 5.2 History in Dimensions

Dimensions change. If a bus moves from one operator to another old reports should still show the old operator. A **slowly changing dimension** keeps a new row for each version with valid from and valid to dates. Facts then point to the version that was true at that moment.

### 5.3 Partitions and Sort Order

Analytics tables are partitioned by date so that a query on last month reads only that part. The sort order matters too. ClickHouse sorts data by a chosen key so that filters on that key skip most blocks. Choosing a good key can make a query 100 times faster.

---

## 6. Moving Data From OLTP to OLAP

The two systems must be linked. There are several ways.

| Method | Delay | Fits |
|---|---|---|
| Nightly dump | About a day | Simple reports |
| Batch ETL | Hours | Classic warehouses |
| ELT | Hours | Cloud warehouses that transform with SQL |
| CDC stream | Seconds | Fresh dashboards |
| Event stream | Seconds | Product analytics |

**CDC** reads the database log so it adds little load and catches every change. Debezium with Kafka is a common stack. The **ETL Pipelines** and **Change Data Capture** topics cover these in detail. Deletes and updates need care because column stores handle them poorly. Many teams append each change and use engines such as ReplacingMergeTree that merge versions later.

### 6.1 Keeping the Two in Agreement

Pipelines drift. A failed job or a schema change can leave the warehouse short of rows. Compare daily totals between both systems and alert on any gap. Finance numbers should always state how fresh they are. The **Data Lineage and Data Quality** topic covers these checks in depth.

---

## 7. OLAP Systems

OLAP systems differ mainly in who queries them.

| System | Type | Strength |
|---|---|---|
| Snowflake | Cloud warehouse | Separate compute and storage |
| BigQuery | Serverless warehouse | No servers to run |
| Redshift | Cloud warehouse | Fits AWS well |
| ClickHouse | Column database | Very fast and self hosted options |
| Apache Pinot | Real time OLAP | Low latency for user facing dashboards |
| Apache Druid | Real time OLAP | Time series and streaming events |
| DuckDB | In process analytics | Laptop and small data |

Internal reports can wait several seconds and serve a few analysts. **User facing analytics** such as a merchant's sales screen needs replies within about 100 ms for thousands of users at once. Pinot and ClickHouse were built with such needs in mind. The **Data Warehousing** topic goes further into warehouses.

### 7.1 Pre Aggregation

Some dashboards ask the same question all day. Instead of scanning each time keep a table with totals by day and route and update it as data arrives. **Materialized views** do this automatically. They trade storage and flexibility for speed. The **Materialized Views** topic explains them.

---

## 8. Can One System Do Both?

**HTAP** means hybrid transactional and analytical processing. These systems keep a row store for transactions and a column copy for analytics inside one product.

| System | How It Works |
|---|---|
| TiDB | TiKV holds rows and TiFlash holds a column copy |
| SingleStore | Rows in memory and columns on disk |
| AlloyDB | PostgreSQL with a columnar engine |
| SQL Server | Columnstore indexes on normal tables |

HTAP removes the pipeline and gives fresh answers. It is a sensible choice for moderate data sizes. At large scale most companies keep separate systems because the data sources are many and the workloads are too different.

### 8.1 A Simple Path to Follow

1. Start with one database and keep reports small.
2. Add a read replica when reports begin to hurt.
3. Add a column store such as ClickHouse or a warehouse when scans get slow.
4. Add streaming when dashboards need fresh data.

---

## 9. A Worked Example

Here is the Moradabad system in numbers.

> 💡 **Dry Run**
> 
> - **OLTP load:** 300 bookings a second at peak with about 5 ms per write.
> - **Table size:** 50 crore rows at 200 bytes is 100 GB and 40 columns.
> - **Old report:** 40 minutes on PostgreSQL with bookings slowing to 4 seconds.
> - **Columns needed:** date and route and fare out of 40.
> - **Column size:** 12 GB raw and about 3 GB after compression.
> - **New report:** ClickHouse with 8 cores answers in about 1.5 seconds.
> - **Freshness:** Debezium and Kafka bring changes across in about 5 seconds.
> - **Primary load:** CDC reads the log and adds about 2 percent CPU.
> - **Cost:** one ClickHouse server and a small Kafka cluster add about ₹45,000 a month.

| Measure | Reports on PostgreSQL | Separate OLAP |
|---|---|---|
| Monthly report | 40 minutes | About 1.5 seconds |
| Effect on bookings | Slows to 4 seconds | None |
| Data scanned | 100 GB | About 3 GB |
| Data freshness | Live | About 5 seconds behind |
| New questions | Each one risks production | Safe to explore |

---

## 10. Real World Examples

Public engineering stories show these patterns at scale.

| Company | Approach |
|---|---|
| Cloudflare | Uses ClickHouse for HTTP analytics at huge scale |
| Uber | Uses Apache Pinot for real time user facing analytics |
| LinkedIn | Built Pinot to power features such as who viewed your profile |
| Airbnb | Uses Apache Druid for many internal dashboards |
| Shopify | Streams data into a warehouse for merchant analytics |

---

## 11. Common Mistakes

These mistakes cost teams a lot of time.

- **Heavy reports on the primary:** customers pay for an analyst's query.
- **Treating a replica as a warehouse:** the storage layout is still wrong.
- **Many small inserts into a column store:** batch them to avoid slow merges.
- **Selecting all columns:** this throws away the main benefit of columns.
- **Frequent row updates in a warehouse:** column stores handle these badly.
- **No date partitions:** every query scans all of history.
- **Ignoring slowly changing dimensions:** old reports silently change.
- **Building a warehouse too early:** a small product can use a replica.

---

## 12. Questions Interviewers Ask

This comparison comes up in almost every data design round.

- **What is the difference between OLTP and OLAP?** OLTP runs many small transactions while OLAP runs large scans for analysis.
- **Why are column stores fast for analytics?** They read only needed columns and compress well and process in batches.
- **Why not run reports on a replica?** It helps with load but row storage stays slow for scans.
- **What is a star schema?** One fact table joined to dimension tables.
- **How does data reach the warehouse?** Through ETL or ELT or a CDC stream.
- **What is HTAP?** One system with row and column storage for both workloads.
- **What is a slowly changing dimension?** A dimension that keeps its history through versions.
- **How do you serve analytics to customers?** A low latency store such as Pinot or ClickHouse with pre aggregation.

> **Golden Rule**
> 
> Never make a customer wait for an analyst. Keep transactions on a row store and send history to a column store built for scans.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| OLTP | Many small reads and writes |
| OLAP | Large scans and group by |
| Row store | Fast for one row |
| Column store | Fast for a few columns across many rows |
| Compression | Similar values sit together |
| Star schema | Fact table with dimensions |
| Dimension history | Slowly changing dimensions |
| Partitioning | By date |
| Data movement | ETL or ELT or CDC |
| User facing analytics | Pinot or ClickHouse |
| HTAP | Both workloads in one system |
| Growth path | Replica then column store then streaming |
