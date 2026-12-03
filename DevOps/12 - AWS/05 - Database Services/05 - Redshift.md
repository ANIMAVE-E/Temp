# Redshift

*AWS › Database Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-redshift

Esha was the only data engineer at a quick commerce startup in Pune that delivered groceries in 14 cities. Every morning at 8 AM a long SQL report ran against the production PostgreSQL database on Amazon RDS. It scanned about 41 million order rows to tell the finance and city teams how much each store sold the day before, and it took 47 minutes.

Those 47 minutes hurt everyone. While the report ran, RDS CPU sat at 96%, the checkout API slowed from 300 ms to almost 4 seconds, and the morning rush of customers saw spinning loaders. Twice in one month the report timed out and the 9 AM business review started with no numbers at all. The CTO gave Esha a clear goal: get reporting off the app database and get the report under one minute. The answer was Amazon Redshift, and this lesson follows exactly how Esha set it up.

![Map of this topic. A black header node named Redshift points to six parts. Columnar warehouse, built for reports. Loading data, COPY and Spectrum. Inside it, the leader node and slices. Table design, distribution and sort keys. Two flavours, Serverless or provisioned RA3 nodes. Interviews, what they ask.](../images/aws-redshift/1796033063786-150202234.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Redshift Actually Is

> 💡 **In one line**
> 
> Amazon Redshift is a fully managed, columnar, massively parallel data warehouse on AWS that runs SQL analytics over gigabytes to petabytes of data, so heavy reports never touch your application database.

A **data warehouse** is a database built for reading and summarising huge amounts of history, not for handling one customer order at a time. Redshift speaks a PostgreSQL style SQL dialect, so tools like `psql`, Metabase, Tableau, QuickSight and most JDBC or ODBC drivers can connect to it on the default port `5439`.

Three ideas make it fast. It stores data **by column**, so a query that sums `amount` reads only that column. It **compresses** each column, so far fewer bytes come off storage. And it splits work across many **slices** that scan their share of rows in parallel.

---

## 2. Why Not Just Run Reports on RDS?

RDS and Aurora are built for OLTP, online transaction processing. Redshift is built for OLAP, online analytical processing. They solve different problems, and mixing them is exactly what hurt Esha's checkout API.

|  | RDS or Aurora (OLTP) | Redshift (OLAP) |
|---|---|---|
| Typical query | Fetch or update one order by id | Sum sales by city for the last 90 days |
| Storage layout | Row by row | Column by column, compressed |
| Rows touched per query | A handful | Millions to billions |
| Concurrency | Thousands of small transactions | Tens of heavy queries at once |
| Indexes | B tree indexes you create | No traditional indexes; sort keys and zone maps |
| Who uses it | Your application | Analysts, finance, dashboards, data science |

A read replica only moves the pain, because a row store still reads every column of every row. A columnar warehouse reads a small fraction of the bytes.

---

## 3. How Redshift Works Inside

A Redshift query goes through a leader and a team of workers. Clients only ever talk to the leader.

![Redshift architecture from top to bottom. SQL clients such as Metabase, psql and the Data API connect to the leader node, highlighted in yellow, which plans each query. The leader sends work to compute node 1 and compute node 2, where slices scan their own rows. Both compute nodes read from managed storage at the bottom, shown in black, which holds columnar blocks backed by S3.](../images/aws-redshift/1796033065973-479429005.png)

*The leader plans, the compute nodes do the heavy lifting in parallel, and managed storage holds the data.*

- **Leader node:** receives SQL, builds the query plan, compiles it and sends steps to compute nodes. It also merges the final result.
- **Compute nodes:** run the plan. Each node is split into **slices**, and each slice owns part of every table's rows.
- **Redshift managed storage:** on RA3 nodes and Serverless, data lives in managed storage backed by S3 with a local cache, so compute and storage scale separately.
- **Zone maps:** Redshift keeps the min and max value of every 1 MB block. If a query asks for yesterday and a block holds last March, that block is skipped.

When rows that are joined sit on the same slice, the join is local. Otherwise Redshift moves data between nodes, which is slow.

---

## 4. Serverless or Provisioned

Redshift comes in two flavours with the same SQL.

|  | Redshift Serverless | Provisioned cluster |
|---|---|---|
| What you pick | A workgroup with a base capacity in RPUs | A node type such as ra3.xlplus and a node count |
| Billing | RPU hours used, per second, 60 second minimum | Per node per hour while running |
| Idle cost | No compute charge when no queries run | Charged until you pause the cluster |
| Scaling | Adds capacity automatically up to a max you set | Resize, plus concurrency scaling |
| Best for | Spiky or daily reporting, new teams | Steady 24x7 heavy load, reserved node savings |

Serverless has two parts. A **namespace** holds your databases, users, schemas and snapshots. A **workgroup** holds the compute: base capacity, VPC subnets, security groups and the endpoint. The default base capacity is 128 RPUs; small workloads run well on much less, such as 8 RPUs.

#### Creating a Serverless namespace and workgroup with the CLI

```bash
aws redshift-serverless create-namespace \
  --namespace-name sales-ns \
  --admin-username esha_admin \
  --manage-admin-password \
  --db-name analytics \
  --iam-roles arn:aws:iam::123456789012:role/RedshiftLoadRole

aws redshift-serverless create-workgroup \
  --workgroup-name sales-wg \
  --namespace-name sales-ns \
  --base-capacity 8 \
  --subnet-ids subnet-0a1b2c3d subnet-0e4f5a6b subnet-0c7d8e9f \
  --security-group-ids sg-0123abcd \
  --no-publicly-accessible
```

*`--manage-admin-password` stores the admin password in Secrets Manager. The IAM role lets Redshift read from S3. Subnets are private, and the workgroup is not public.*

```bash
aws redshift-serverless get-workgroup \
  --workgroup-name sales-wg \
  --query 'workgroup.[status,baseCapacity,endpoint.address,endpoint.port]' \
  --output text
```

*Check that the workgroup is ready and grab the endpoint.*

After a few minutes the output in ap-south-1 looks like this; your account id will differ.

```plaintext
AVAILABLE	8	sales-wg.123456789012.ap-south-1.redshift-serverless.amazonaws.com	5439
```

#### The provisioned equivalent

```bash
aws redshift create-cluster \
  --cluster-identifier sales-dw \
  --node-type ra3.xlplus \
  --number-of-nodes 2 \
  --master-username esha_admin \
  --manage-master-password \
  --db-name analytics \
  --cluster-subnet-group-name dw-private \
  --vpc-security-group-ids sg-0123abcd \
  --no-publicly-accessible

aws redshift pause-cluster --cluster-identifier sales-dw
aws redshift resume-cluster --cluster-identifier sales-dw
```

*RA3 is the current node family for provisioned clusters. Pausing stops compute billing; you still pay for storage.*

---

## 5. The Same Setup in Terraform

Esha's team keeps infrastructure in Terraform, so the same setup became code.

```hcl
resource "aws_redshiftserverless_namespace" "sales" {
  namespace_name        = "sales-ns"
  db_name               = "analytics"
  admin_username        = "esha_admin"
  manage_admin_password = true
  iam_roles             = [var.load_role_arn]
  default_iam_role_arn  = var.load_role_arn
}

resource "aws_redshiftserverless_workgroup" "sales" {
  workgroup_name      = "sales-wg"
  namespace_name      = aws_redshiftserverless_namespace.sales.namespace_name
  base_capacity       = 8
  max_capacity        = 64
  subnet_ids          = var.subnet_ids
  security_group_ids  = [var.security_group_id]
  publicly_accessible = false
}

resource "aws_redshiftserverless_usage_limit" "monthly" {
  resource_arn  = aws_redshiftserverless_workgroup.sales.arn
  usage_type    = "serverless-compute"
  amount        = 300
  period        = "monthly"
  breach_action = "deactivate"
}

output "endpoint" {
  value = aws_redshiftserverless_workgroup.sales.endpoint[0].address
}
```

*Validated with terraform validate on the AWS provider 6.x. The variables for subnets, security group and role are declared in variables.tf.*

- **base_capacity:** the RPUs a query starts with. Higher means faster queries and a higher bill per second.
- **max_capacity:** a ceiling on how far Serverless may scale for this workgroup.
- **usage limit:** 300 RPU hours a month. With `deactivate`, queries stop once the limit is hit; `log` and `emit-metric` only warn.

---

## 6. Loading Data with COPY

The fastest way into Redshift is the `COPY` command reading files from S3. Every slice loads a share of the files at the same time. Row by row `INSERT` statements are the slowest possible way and should be avoided for bulk data.

![Esha's data pipeline in two rows. First row, left to right: RDS PostgreSQL holding live orders for the app, then a nightly export writing Parquet files to S3, then the COPY command, highlighted in yellow, loading in parallel by slices. Second row: the sales.orders table with distkey and sortkey set, also yellow, then the 9 AM dashboard in black, now producing the report in 40 seconds.](../images/aws-redshift/1796033067462-987224176.png)

*The app database only does a cheap nightly export. All heavy reading happens in Redshift.*

```bash
psql "host=sales-wg.123456789012.ap-south-1.redshift-serverless.amazonaws.com port=5439 dbname=analytics user=esha_admin sslmode=require" <<'SQL'
CREATE SCHEMA IF NOT EXISTS sales;

CREATE TABLE sales.orders (
  order_id     BIGINT,
  customer_id  BIGINT,
  store_id     INTEGER,
  city         VARCHAR(40),
  order_ts     TIMESTAMP,
  amount       DECIMAL(12,2)
)
DISTSTYLE KEY
DISTKEY (customer_id)
SORTKEY (order_ts);

COPY sales.orders
FROM 's3://quickkart-exports/orders/dt=2026-11-29/'
IAM_ROLE 'arn:aws:iam::123456789012:role/RedshiftLoadRole'
FORMAT AS PARQUET;
SQL
```

*Create the table with keys chosen for the report, then load one day of Parquet files with the IAM role attached to the namespace.*

From a bastion host inside the same VPC, psql prints something like this; the row count is for Esha's backfill of past months.

```plaintext
CREATE SCHEMA
CREATE TABLE
INFO:  Load into table 'orders' completed, 41288301 record(s) loaded successfully.
COPY
```

#### Querying without a SQL client: the Data API

Lambda functions and CI jobs often use the Redshift Data API, which runs SQL over HTTPS with IAM and needs no drivers.

```bash
aws redshift-data execute-statement \
  --workgroup-name sales-wg \
  --database analytics \
  --sql "SELECT city, SUM(amount) AS revenue FROM sales.orders WHERE order_ts >= '2026-11-01' GROUP BY city ORDER BY revenue DESC LIMIT 3"

aws redshift-data get-statement-result --id 5d1f8a2e-7c3b-4e9a-a1b6-0f2c9d8e7a61
```

*The first call returns a statement Id at once. The second fetches the rows when the query has finished.*

```plaintext
{
    "Records": [
        [{"stringValue": "Pune"}, {"stringValue": "18734520.50"}],
        [{"stringValue": "Bengaluru"}, {"stringValue": "16210388.00"}],
        [{"stringValue": "Hyderabad"}, {"stringValue": "12977041.25"}]
    ],
    "TotalNumRows": 3
}
```

The response is trimmed here; the real one also has a ColumnMetadata list. DECIMAL values come back as strings.

#### Querying S3 directly with Spectrum

Older order history stays in S3 as Parquet and is registered in the AWS Glue Data Catalog. Redshift Spectrum reads it through an external schema, so Esha joins three years of history without loading it.

```bash
psql "host=sales-wg.123456789012.ap-south-1.redshift-serverless.amazonaws.com port=5439 dbname=analytics user=esha_admin sslmode=require" <<'SQL'
CREATE EXTERNAL SCHEMA lake
FROM DATA CATALOG
DATABASE 'quickkart_lake'
IAM_ROLE 'arn:aws:iam::123456789012:role/RedshiftLoadRole'
CREATE EXTERNAL DATABASE IF NOT EXISTS;

SELECT query_id, status, elapsed_time / 1000000.0 AS seconds, LEFT(query_text, 50) AS sql
FROM sys_query_history
WHERE user_id > 1
ORDER BY start_time DESC
LIMIT 3;
SQL
```

*Create the external schema, then check recent queries in SYS_QUERY_HISTORY, which works on both Serverless and provisioned. elapsed_time is in microseconds.*

```plaintext
CREATE SCHEMA
 query_id  |  status  |  seconds  |                        sql
-----------+----------+-----------+----------------------------------------------------
  10482231 | success  | 38.412000 | SELECT s.city, s.store_id, SUM(o.amount) AS rev...
  10482198 | success  |  2.107000 | SELECT COUNT(*) FROM lake.orders_history WHERE ...
  10482177 | success  |  0.884000 | SELECT city, SUM(amount) AS revenue FROM sales....
(3 rows)
```

> **Note**
> 
> Zero ETL integrations can replicate data from Aurora MySQL, Aurora PostgreSQL, RDS for MySQL and DynamoDB into Redshift in near real time without you writing export jobs.

---

## 7. Table Design: Distribution and Sort Keys

Two choices on each big table decide most of the speed: where rows live and in what order they are stored.

| Distribution style | How rows are placed | Use it for |
|---|---|---|
| AUTO (default) | Redshift picks and changes the style as the table grows | Most tables when you are unsure |
| KEY | Rows with the same key value go to the same slice | Big fact tables joined on one column, like customer_id |
| EVEN | Round robin across slices | Tables with no clear join column |
| ALL | A full copy on every node | Small dimension tables like stores or cities |

- **Sort key:** orders the stored rows, which makes zone maps useful. A query on `order_ts` for yesterday skips almost every block when `order_ts` is the sort key.
- **AUTO:** Redshift can choose sort and distribution keys from your real query patterns, which is a safe default for new tables.
- **Maintenance:** Redshift runs automatic VACUUM DELETE and ANALYZE in the background, so you rarely run them by hand.

---

## 8. Esha's Report, Fixed Properly

Here is the order Esha followed over two weeks.

1. **Export:** a nightly job writes the previous day's orders from RDS to S3 as Parquet, partitioned by date. It takes 3 minutes.
2. **Create Serverless:** a namespace and a workgroup at 8 RPUs in private subnets, created with Terraform.
3. **Design tables:** `sales.orders` with `DISTKEY(customer_id)` and `SORTKEY(order_ts)`, and the small `stores` table as `DISTSTYLE ALL`.
4. **Load:** backfill 41 million rows once with COPY, then load each new day at 6 AM.
5. **Point the dashboard:** Metabase now connects to the Redshift endpoint on port 5439 instead of RDS.
6. **Guard the bill:** a 300 RPU hour monthly usage limit and a CloudWatch alarm on RPU usage.

> 💡 **What changed**
> 
> The report SQL barely changed. What changed was where it ran. RDS went back to serving customers at 30% CPU during the morning rush, and the same report now finishes in about 40 seconds on a columnar engine that reads only the columns it needs.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: Serverless starts small and bills only when queries run, so startups use it too.
- Reality: Redshift is for analytics; keep your app on RDS, Aurora or DynamoDB.
- Reality: COPY from S3 loads millions of rows in parallel in minutes.

**❌ Cons**

- Myth: Redshift is only for huge enterprises with petabytes.
- Myth: Redshift can replace the application database.
- Myth: loading a warehouse means writing millions of INSERT statements.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Loading with single row INSERTs | Loads take hours and slow every query | Write files to S3 and use COPY |
| Distributing a fact table on a low cardinality column | A few slices hold most rows, so queries wait on them | Use a high cardinality join column or AUTO |
| No usage limit on Serverless | A runaway dashboard refresh burns RPU hours all weekend | Set a usage limit and max capacity |
| Making the workgroup publicly accessible | The warehouse is reachable from the internet | Keep it private; connect from a bastion or VPN |

---

## 10. Interview Questions on This Topic

Redshift often comes up as a design question about reporting.

| Question | What a strong answer includes |
|---|---|
| What is Redshift and when would you use it? | Columnar MPP warehouse for OLAP, not for app transactions |
| Why is a columnar store faster for reports? | Reads only needed columns, compression, zone maps skip blocks |
| How do you load data fast? | COPY from S3 in parallel, columnar formats like Parquet, IAM role |
| Serverless or provisioned? | RPU hours and idle savings versus steady load on RA3 nodes |
| How do you pick a distribution key? | Common join column with high cardinality, ALL for small dimensions |

#### A weak answer and a strong one

> Redshift is a big database from AWS. You put your data in it and queries become faster.

> Redshift is a columnar, massively parallel data warehouse for analytics. The leader node plans the query and compute slices scan their share of rows, reading only the needed columns. I moved a 47 minute report off RDS by exporting Parquet to S3, loading it with COPY into a Serverless workgroup, and setting the distribution key on customer_id and the sort key on order_ts. It now runs in about 40 seconds, and a usage limit caps the monthly bill.

The strong answer explains why Redshift is fast, shows the right loading method and ends with a real result and a cost control.

---

## 11. Try This Today

AWS has offered a free trial credit for Redshift Serverless to first time users. Check the current offer on the Redshift console before you start, and delete everything when you finish.

- **Create:** a Serverless namespace and workgroup in the console with the lowest base capacity it allows, and set a small usage limit straight away.
- **Load sample data:** open Query Editor v2, connect to the workgroup and open the `sample_data_dev` database, then load the `tickit` sample schema.
- **Query:** run `SELECT eventname, SUM(pricepaid) FROM tickit.sales JOIN tickit.event USING (eventid) GROUP BY eventname ORDER BY 2 DESC LIMIT 5;`
- **Inspect:** run `SELECT query_id, elapsed_time FROM sys_query_history ORDER BY start_time DESC LIMIT 5;` and compare a cold run with a repeat run.
- **Clean up:** delete the workgroup first, then the namespace, so nothing keeps billing.

---

## 12. Key Takeaways

- Redshift is a managed columnar data warehouse for analytics; keep transactions on RDS, Aurora or DynamoDB.
- The leader node plans queries and compute node slices scan data in parallel from managed storage.
- Serverless bills RPU hours only while queries run; provisioned RA3 clusters suit steady heavy load.
- Load with COPY from S3, ideally Parquet, and query older data in S3 with Spectrum.
- Distribution and sort keys decide most of the speed; always set a usage limit on Serverless.
- Next up is **Neptune**, which covers the AWS graph database for data where the relationships between things matter most.
