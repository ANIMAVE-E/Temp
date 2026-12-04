# Data Engineer

*role roadmap* · about 560 hours · Databases, Machine Learning

> Step by step guide to building reliable data pipelines and platforms

Source: https://roadmap.algorithmxlr8.io/data-engineer

A data engineer builds the systems that move, store and prepare data so analysts, scientists and applications can trust it. You design pipelines, warehouses and streaming platforms, and you make sure they are fast, correct and affordable.
The role mixes software engineering with databases and distributed systems. Good data engineers write tested code, think about failure first and treat data quality as a product feature.

## 1. Programming and CLI

### Overview

Data engineering is software engineering with large data. You need solid coding and terminal habits.

Lesson: https://algorithmxlr8.io/languages/python/module-1-introduction-to-python/python-what-is-python

- *official*: [Python documentation](https://docs.python.org/3/)

### Python

The most used language for pipelines and tooling. Learn typing, packaging, testing and working with files and APIs.

Lesson: https://algorithmxlr8.io/languages/python/module-1-introduction-to-python/python-what-is-python

### Command line and Linux

Shell, permissions, processes, cron and ssh. Most servers and containers are Linux.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/common-linux-commands

- *article*: [Linux](https://en.wikipedia.org/wiki/Linux)

### Git and code review

Branches, pull requests and clean history keep team pipelines safe.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/code-reviews

- *book*: [Pro Git book](https://git-scm.com/book/en/v2)

### Data structures and algorithms

Know complexity and the common structures so you can reason about performance.

Lesson: https://algorithmxlr8.io/dsa-topic/what-is-dsa-and-patterns

### Java and Scala *(alt)*

The JVM powers Spark, Kafka and Flink. Useful when you dig deep into those systems.

### Testing

Unit and integration tests with pytest protect pipelines from regressions.

Lesson: https://algorithmxlr8.io/languages/python/module-24-testing/python-test-organization-and-fixtures

- *official*: [pytest documentation](https://docs.pytest.org/)

## 2. SQL Mastery

### Overview *(rec)*

SQL is the main language of data work and appears in every interview.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-select

- *official*: [PostgreSQL documentation](https://www.postgresql.org/docs/)
- *course*: [SQLBolt interactive lessons](https://sqlbolt.com/)

### Joins and aggregations

Combine and summarise data correctly and spot duplicated rows.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/inner-join

### Window functions and CTEs

Ranking, running totals, sessionisation and readable query steps.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/window-functions

### Query plans and indexes

Read EXPLAIN output and know why a query is slow.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/reading-execution-plans

### Transactions and isolation

ACID guarantees and what each isolation level allows.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/isolation-levels

- *article*: [ACID](https://en.wikipedia.org/wiki/ACID)

### Advanced SQL patterns

Slowly changing dimensions, deduplication, incremental loads and upserts.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/gaps-and-islands

## 3. Databases

### Overview *(rec)*

Different data shapes need different stores. Knowing the trade offs lets you pick well.

Lesson: https://algorithmxlr8.io/hld/topic/database-types

### Relational databases

PostgreSQL and MySQL for transactional data with strong consistency.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/rdbms-vs-nosql

### Document stores

MongoDB style stores for flexible nested records.

Lesson: https://algorithmxlr8.io/hld/topic/database-types

### Key value and cache

Redis for fast lookups and short lived state.

Lesson: https://algorithmxlr8.io/hld/topic/distributed-caching

- *official*: [Redis documentation](https://redis.io/docs/latest/)

### Wide column stores

Cassandra and similar systems for massive write heavy workloads.

Lesson: https://algorithmxlr8.io/hld/topic/lsm-trees

### Search engines

Elasticsearch and OpenSearch for text search and log analytics.

Lesson: https://algorithmxlr8.io/hld/topic/elasticsearch-and-search-systems

### Graph databases

Neo4j for connected data.

### CAP and consistency models

Understand trade offs between availability and consistency.

Lesson: https://algorithmxlr8.io/hld/topic/cap-theorem

- *article*: [CAP theorem](https://en.wikipedia.org/wiki/CAP_theorem)

### More

#### checkpoint

Checkpoint: Data foundations. You can write production quality Python and SQL and choose the right database for a simple use case.

## 4. Data Modeling

### Overview *(rec)*

A good model makes questions easy and data trustworthy. A poor one creates years of pain.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/schema-design-basics

- *book*: [The Data Warehouse Toolkit](https://www.kimballgroup.com/data-warehouse-business-intelligence-resources/books/data-warehouse-dw-toolkit/)

### Normalisation

Reduce redundancy in transactional systems with clear keys and relations.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/why-normalization

### Star and snowflake schemas

Fact and dimension tables organise analytics data for fast queries.

Lesson: https://algorithmxlr8.io/hld/topic/data-warehousing

- *article*: [Star schema](https://en.wikipedia.org/wiki/Star_schema)

### Slowly changing dimensions

Track history of changing attributes with type 1, 2 and 3 patterns.

### Data vault

A modelling method built for auditability and many changing sources.

### One big table

A denormalised approach popular in columnar warehouses. Know when it helps.

### Schema evolution

Add and change fields without breaking consumers.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-schema-evolution

## 5. Storage and File Formats

### Overview *(rec)*

How data is stored decides cost and speed. Columnar and open formats are the modern default.

Lesson: https://algorithmxlr8.io/hld/topic/object-storage

### Object storage

S3 style buckets are the cheap, durable base of most data platforms.

Lesson: https://algorithmxlr8.io/hld/topic/object-storage

- *official*: [Amazon S3 documentation](https://docs.aws.amazon.com/s3/)

### Parquet and ORC

Columnar file formats with compression and fast scans.

- *official*: [Apache Parquet](https://parquet.apache.org/docs/)

### Avro and JSON

Row formats for streaming and exchange. Avro carries a schema.

Lesson: https://algorithmxlr8.io/hld/topic/data-formats

### Partitioning and clustering

Lay out files so queries read less data.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/partitioning

### Compression and encoding

Snappy, zstd and dictionary encoding trade CPU for space.

Lesson: https://algorithmxlr8.io/hld/topic/data-compression

## 6. Data Warehouses and Lakes

### Overview *(rec)*

These are where analytical data lives. Lakehouse formats now blur the line between the two.

Lesson: https://algorithmxlr8.io/hld/topic/data-warehousing

- *article*: [Data lake](https://en.wikipedia.org/wiki/Data_lake)

### Cloud warehouses

Snowflake, BigQuery, Redshift and Synapse offer managed SQL at scale.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-redshift

- *official*: [Google BigQuery documentation](https://cloud.google.com/bigquery/docs)

### Lakehouse and table formats

Delta Lake, Apache Iceberg and Hudi add transactions and time travel to files.

Lesson: https://algorithmxlr8.io/hld/topic/data-lakehouse

- *official*: [Apache Iceberg](https://iceberg.apache.org/docs/latest/)

### DuckDB *(alt)*

An in process analytical database that is superb for local work and small data.

- *official*: [DuckDB documentation](https://duckdb.org/docs/)

### Medallion layers

Bronze, silver and gold stages organise raw to curated data.

### Cost control

Understand compute versus storage pricing, caching and query pruning.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cost-explorer

### Data catalogs

Make datasets discoverable with owners, descriptions and tags.

## 7. Ingestion and Integration

### Overview *(rec)*

Getting data in reliably from many sources is the first job of a pipeline.

Lesson: https://algorithmxlr8.io/hld/topic/etl-pipelines

### Batch ingestion

Scheduled loads from databases, files and APIs with incremental logic.

Lesson: https://algorithmxlr8.io/hld/topic/batch-vs-stream-processing

### Change data capture

Stream row level changes from a database log with tools like Debezium.

Lesson: https://algorithmxlr8.io/hld/topic/change-data-capture

- *opensource*: [Debezium](https://github.com/debezium/debezium)

### REST and API ingestion

Handle pagination, rate limits, retries and auth.

Lesson: https://algorithmxlr8.io/hld/topic/rest-api-design

### Managed connectors

Fivetran, Airbyte and cloud services reduce custom code.

- *opensource*: [Airbyte](https://github.com/airbytehq/airbyte)

### Idempotency

Design loads that can be rerun safely without duplicating data.

Lesson: https://algorithmxlr8.io/hld/topic/idempotency

### Schema contracts

Agree on formats with producers so changes do not break you.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-schema-registry

## 8. Transformation

### Overview *(rec)*

Raw data becomes useful through cleaning, joining and modelling. SQL first tools dominate this layer.

Lesson: https://algorithmxlr8.io/hld/topic/etl-pipelines

### dbt *(rec)*

SQL transformations with version control, tests, docs and lineage.

- *official*: [dbt documentation](https://docs.getdbt.com/)

### ETL vs ELT

Modern stacks load first and transform inside the warehouse.

Lesson: https://algorithmxlr8.io/hld/topic/etl-pipelines

- *article*: [Extract, transform, load](https://en.wikipedia.org/wiki/Extract,_transform,_load)

### Incremental models

Process only new or changed data to save time and money.

### Data quality tests

Not null, unique, referential and custom checks run on every build.

### SQLMesh *(alt)*

An alternative transformation framework with virtual environments.

## 9. Orchestration

### Overview *(rec)*

Pipelines are graphs of tasks with dependencies, schedules and retries. Orchestrators run them and show you when they fail.

### Apache Airflow *(rec)*

The most widely used orchestrator with Python defined workflows.

- *official*: [Apache Airflow documentation](https://airflow.apache.org/docs/)

### Dagster *(alt)*

An asset oriented orchestrator with strong testing and lineage.

- *official*: [Dagster documentation](https://docs.dagster.io/)

### Prefect *(alt)*

A Python native workflow tool with a friendly developer experience.

### Scheduling and dependencies

Cron expressions, sensors, backfills and SLAs.

### Retries and alerting

Fail loudly, notify the right people and recover cleanly.

Lesson: https://algorithmxlr8.io/hld/topic/alerting-and-monitoring

### Backfills

Reprocess historical periods safely after a bug fix.

### More

#### checkpoint

Checkpoint: Batch pipelines. You can ingest data from a source, transform it with tests and run it on a schedule with alerts.

## 10. Distributed Processing

### Overview *(rec)*

When data is too big for one machine you process it in parallel across many.

Lesson: https://algorithmxlr8.io/hld/topic/mapreduce

- *official*: [Apache Spark documentation](https://spark.apache.org/docs/latest/)

### Spark

The standard engine for large batch jobs with DataFrames and SQL.

### Partitioning and shuffles

Most Spark performance problems are bad partitioning or heavy shuffles.

Lesson: https://algorithmxlr8.io/hld/topic/sharding

### MapReduce ideas

The map and reduce model explains how distributed jobs split work.

Lesson: https://algorithmxlr8.io/hld/topic/mapreduce

- *article*: [MapReduce](https://en.wikipedia.org/wiki/MapReduce)

### Polars and Dask *(alt)*

Fast single machine or Python native parallel tools for mid sized data.

### Skew and memory tuning

Find hot keys and configure executors sensibly.

### Serverless query engines

Athena and Trino query data in place without managing clusters.

## 11. Streaming

### Overview *(rec)*

Some data must be processed within seconds. Streaming adds new problems like ordering and late events.

Lesson: https://algorithmxlr8.io/hld/topic/streaming-engines

- *article*: [Apache Kafka](https://en.wikipedia.org/wiki/Apache_Kafka)

### Apache Kafka

A durable distributed log for events. Learn topics, partitions, consumer groups and retention.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-what-is-apache-kafka

- *official*: [Apache Kafka documentation](https://kafka.apache.org/documentation/)

### Stream processing

Flink, Spark Structured Streaming and Kafka Streams transform data in motion.

Lesson: https://algorithmxlr8.io/hld/topic/batch-vs-stream-processing

- *official*: [Apache Flink documentation](https://nightlies.apache.org/flink/flink-docs-stable/)

### Event time and windows

Handle late data with watermarks and tumbling or sliding windows.

### Delivery guarantees

At most once, at least once and exactly once semantics.

Lesson: https://algorithmxlr8.io/hld/topic/exactly-once-processing-semantics

### Cloud streaming services *(alt)*

Kinesis, Pub/Sub and Event Hubs offer managed alternatives.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-kinesis

## 12. Cloud and Infrastructure

### Overview *(rec)*

Pipelines run on cloud platforms. You should be able to provision and secure what you use.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-what-is-cloud-computing

### AWS data services

S3, Glue, EMR, Redshift and Athena are common building blocks.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-redshift

- *official*: [AWS documentation](https://docs.aws.amazon.com/)

### Azure and GCP *(alt)*

Data Factory, Synapse, Dataflow and BigQuery serve the same roles.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-why-google-cloud

### Docker

Package pipelines and tools into reproducible containers.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-what-is-docker

- *official*: [Docker documentation](https://docs.docker.com/)

### Infrastructure as code

Terraform keeps environments reviewable and repeatable.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-infrastructure-as-code-iac

- *official*: [Terraform documentation](https://developer.hashicorp.com/terraform/docs)

### Kubernetes basics

Run scheduled and long lived data workloads on clusters.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-what-is-kubernetes

### Networking and IAM

Roles, least privilege, private networks and secrets.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-iam-roles

## 13. Data Quality and Governance

### Overview *(rec)*

Trust is the product. Bad data silently erodes it.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/data-collection-understanding/data-quality

### Testing and validation

Great Expectations, dbt tests and custom checks at every stage.

Lesson: https://algorithmxlr8.io/ai/engineering/home/data-visualization/module-1-data-cleaning/data-validation

- *official*: [Great Expectations](https://docs.greatexpectations.io/)

### Observability

Monitor freshness, volume, schema and distribution changes.

Lesson: https://algorithmxlr8.io/hld/topic/three-pillars-of-observability

### Lineage and metadata

Know which upstream sources feed every table.

### Security and privacy

Encrypt data, mask personal fields, and respect GDPR rules.

Lesson: https://algorithmxlr8.io/hld/topic/encryption-at-rest-and-in-transit

### Access control

Row and column level permissions and audit logs.

Lesson: https://algorithmxlr8.io/hld/topic/rbac

### Data contracts and ownership

Name an owner and agreed expectations for each dataset.

## 14. DevOps for Data

### Overview *(rec)*

Treat pipelines like production software with automated delivery.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-why-cicd

### CI and CD

Run tests and linters on every change and deploy automatically.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-why-cicd

- *official*: [GitHub Actions documentation](https://docs.github.com/en/actions)

### Environments

Separate dev, staging and production with safe test data.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-environment-separation

### Monitoring and alerting

Metrics, logs and on call practices for data incidents.

Lesson: https://algorithmxlr8.io/hld/topic/alerting-and-monitoring

### Cost and capacity planning

Forecast spend and size clusters sensibly.

Lesson: https://algorithmxlr8.io/hld/topic/capacity-estimation

## 15. Serving and ML Support

### Overview *(opt)*

Data engineers often power analytics and machine learning products.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/production-machine-learning/feature-stores

### BI and semantic layers

Provide clean marts and shared metric definitions to dashboards.

### Feature stores

Serve consistent features for training and online prediction.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/production-machine-learning/feature-stores

### Reverse ETL

Push warehouse data back into business tools.

### Vector and AI data pipelines

Prepare documents and embeddings for retrieval applications.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/vector-databases/what-is-a-vector-database

### Real time APIs

Expose data through low latency services.

Lesson: https://algorithmxlr8.io/hld/topic/real-time-communication

### More

#### checkpoint

Checkpoint: Platform engineer. You can design a reliable pipeline from source to warehouse with tests, orchestration, monitoring and a cost estimate.

## FAQ

**What should I learn first?**

SQL and Python, in that order, plus the command line and Git. Then learn how databases and warehouses work and build a small pipeline end to end. Everything else on the roadmap builds on those basics.

**Do I need to learn Spark and Kafka to get hired?**

Not always. Many teams run mostly SQL and a modern warehouse with an orchestrator. Spark and Kafka matter for very large or real time workloads, so learn them after you are strong with batch pipelines and warehouse modelling.

**Which cloud should I pick?**

Pick the one used by the jobs you want. AWS has the widest share, Azure is common in large companies and Google Cloud is popular for analytics. The concepts of object storage, compute and managed warehouses transfer well.

**How is data engineering different from data science?**

Data engineers build reliable data infrastructure. Data scientists use that data to analyse and model. If you enjoy building systems and fixing hard reliability problems, data engineering is a good fit.

## Related roadmaps

- [sql](sql.md)
- [python](python.md)
- [data-analyst](data-analyst.md)
- [aws](aws.md)

**isNew:** true

