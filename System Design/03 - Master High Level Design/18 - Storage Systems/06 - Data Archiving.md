# Data Archiving

*Master High Level Design › Storage Systems*

Source: https://algorithmxlr8.io/hld/data-archiving

An online pharmacy in Jamshedpur has been running for six years. Its orders table has grown to 600 million rows and the database takes 4 TB of fast SSD storage on each of the primary and two replicas. Nightly backups take nine hours and a restore drill once took most of a day.

The team looks at real usage. More than 90% of queries touch orders from the last 90 days. Customers almost never open orders older than a year. Yet every old row sits on the most expensive storage and every index still covers six years of data so less of it fits in memory.

The old orders still mattered for tax records and the occasional dispute. They just did not need to live in the busiest database the company owned.

![An orders database with 4 TB and six years of rows feeds an archive job that moves orders older than 18 months into compressed Parquet files in object storage where they can be queried in place or restored](../images/data-archiving/overview.png)

*Archiving moves old data to cheaper storage while keeping it reachable*

This topic explains **data archiving**. You will learn how archiving differs from backups and how to choose what to archive and the main ways to move data out safely. You will also learn how to keep archived data useful and correct and how to serve it back when someone needs it.

---

## 1. What Is Data Archiving?

Data archiving means moving data that is no longer actively used out of the primary system into cheaper long term storage. The data is removed from the primary system but kept in a form that can still be found and read when needed.

The key word is inactive. Archived data is rarely read and almost never changed. A closed order from 2021 is a good candidate. A customer profile used every week is not.

> 💡 **Think of an Office Record Room**
> 
> A busy office keeps this year's files in cabinets next to the desks. Files from earlier years go into labelled boxes in a record room in the basement.
> 
> Nobody throws the old files away because auditors may ask for them. Fetching one takes ten minutes instead of ten seconds and that is fine because it happens a few times a year.
> 
> **Archiving is moving files to that record room. The desks stay clear and fast and nothing is lost.**

---

## 2. Archive Versus Backup Versus Delete

Three things are often confused. They solve different problems.

|  | Archive | Backup | Delete |
|---|---|---|---|
| Purpose | Keep old data cheaply and reachable | Recover from loss or corruption | Remove data that is no longer needed |
| Data in primary system afterwards | Removed | Still there | Removed |
| Typical contents | Old inactive records | A copy of everything at a point in time | Nothing remains |
| How it is used | Searched or restored for specific records | Restored as a whole after a disaster | Not used |
| Retention | Years based on business and legal rules | Days to months | Not applicable |

A backup is not an archive. Backups are usually kept for weeks and restoring a full backup to find one 2021 order is slow and awkward. An archive is designed to be searched record by record for years.

---

## 3. Why Archive

Archiving pays off in several ways at once.

- **Lower cost:** database block storage costs several times more per GB than standard object storage and deep archive classes cost around twenty times less again.
- **Faster queries:** smaller tables have smaller indexes that fit in memory so common queries hit RAM instead of disk.
- **Faster backups and restores:** a 1 TB database backs up and restores far faster than a 4 TB one which shortens recovery time.
- **Easier operations:** schema migrations and index builds finish sooner on smaller tables.
- **Compliance:** records that must be kept for years can sit in a controlled store with strict access rules.

---

## 4. Deciding What to Archive

Archiving the wrong data hurts users. Decide with data and with the business.

### 4.1 Measure Access

Look at query logs and analytics to see how often records of each age are read. Most systems show a sharp drop after a few weeks or months. The archive cutoff should sit well past that drop so archived records are truly cold.

### 4.2 Use Business State

Age alone is not enough. An order that is still under a return window or a dispute must stay live even if it is old. Common rules combine age with a final state such as delivered and paid and no open refund for 18 months.

### 4.3 Check Legal Rules

Many records must be kept for a fixed period. Indian GST rules require tax records to be kept for about six years. Banking and securities regulators set their own periods. The archive must hold data at least that long and the **Data Retention and Lifecycle Policies** topic covers when it can finally be deleted.

### 4.4 Keep Related Data Together

An order is not one row. It has items and payments and a delivery record. Archive the whole unit together so a restored order is complete. Archiving orders but leaving their items behind breaks both sides.

---

## 5. How to Move the Data

There are three common ways to move data out of the primary database.

| Method | How It Works | Strength | Weakness |
|---|---|---|---|
| Copy then delete in batches | A job copies old rows to the archive and then deletes them in small batches | Works with any table | Deletes create bloat and load |
| Partition based | The table is partitioned by month and whole old partitions are detached and exported and dropped | Dropping a partition is instant with no bloat | Needs partitioning set up in advance |
| Continuous stream | Change data capture copies every row to the archive as it is written and old rows are later dropped from the primary | The archive is always up to date | More moving parts |

![Monthly partitions where 2020 to 2023 are archived and April 2025 is next to go while May 2025 to October 2026 stay live with steps to detach the oldest month and export it and verify and drop the partition](../images/data-archiving/partitions.png)

*Partition based archiving drops a whole month at once*

Partition based archiving is the cleanest for large tables. In PostgreSQL a table partitioned by month lets the job detach the oldest partition in one quick step. The detached table is exported and verified and then dropped. No row by row deletes run and no dead rows pile up for VACUUM to clean.

---

## 6. Formats and Storage Classes

How archived data is stored decides how cheap it is and how easy it is to use later.

### 6.1 File Formats

| Format | Strength | Best For |
|---|---|---|
| Parquet or ORC | Columnar and compressed and readable by many query engines | Tables that may be queried later |
| JSON lines | Simple and keeps nested data | Documents and events |
| CSV | Opens anywhere | Small simple tables |
| Database dump | Exact copy that can be restored into the same database | Whole partitions restored as they were |

Parquet usually compresses order data several times over and lets a query read only the columns it needs. Store the schema with each file or in a catalogue so future readers know what every column meant at the time.

### 6.2 Storage Classes

| Class | Example | First Byte Latency | Good For |
|---|---|---|---|
| Standard object storage | S3 Standard | Milliseconds | Archives read every week |
| Infrequent access | S3 Standard IA and Glacier Instant Retrieval | Milliseconds with a retrieval fee | Archives read a few times a month |
| Cold archive | S3 Glacier Flexible Retrieval | Minutes to hours | Records needed occasionally |
| Deep archive | S3 Glacier Deep Archive | Within about 12 hours | Compliance copies rarely touched |

Google Cloud's archive class keeps millisecond access but charges more to read and expects data to stay at least a year. Azure's archive tier needs data to be rehydrated for hours before it can be read. Always check retrieval cost and minimum storage periods along with the price per GB. The **Storage Tiering** topic compares tiers in more depth.

---

## 7. Reading Archived Data

Archived data is only useful if people can get it back when they need it.

![The app reads recent orders from the database in 20 ms and when the customer taps load older orders it asks the archive store for 2021 orders and gets them in about 3 seconds](../images/data-archiving/older-orders.png)

*Recent data from the database and older data from the archive*

- **Query in place:** engines such as Amazon Athena and BigQuery external tables and Trino read Parquet files in object storage with SQL.
- **Archive API:** the app offers a load older orders button that calls a slower service backed by the archive.
- **Restore on demand:** for rare deep needs such as an audit a whole month is restored into a temporary database.
- **Set expectations:** tell users older records load more slowly so a three second wait does not feel like a bug.

Partition the archive files by date and by a key such as customer bucket. A query for one customer's 2021 orders then reads a few small files instead of scanning the whole year.

### 7.1 Bringing Records Back

Sometimes an archived record becomes active again. A customer reopens a dispute about a 2021 order or a court asks for a full history. Plan an un-archive path that copies the whole unit back into the database. Keep primary keys stable across the move so links from other tables and from emails still work. Mark the record so the archive job does not move it out again the next night.

---

## 8. Keeping the Archive Correct

An archive that is missing data or cannot be read is worse than none because people trust it.

- **Verify before deleting:** compare row counts and checksums between the source and the archive before anything is removed from the primary.
- **Keep a grace period:** leave the data in both places for a while after the copy so problems can be caught.
- **Version the schema:** columns change over the years. Each archive file must say which schema it uses.
- **Encrypt and restrict:** archives hold years of personal data. Encrypt them and give access only to the few people who need it.
- **Honour deletion requests:** privacy laws such as India's DPDP Act can require erasing a person's data. The archive must support finding and removing it.
- **Test restores:** a yearly drill that reads real archived records proves the archive still works.

### 8.1 Keep a Catalogue

Years of archive files are hard to search without a map. Keep a small catalogue table with one row per archived batch. Record the date range and the row count and the checksum and the schema version and the file location. Audits and restores start from this table. It also makes it easy to prove that every month was archived exactly once.

---

## 9. Archiving Other Kinds of Data

The same ideas apply well beyond order tables.

| Data | Typical Archive Approach |
|---|---|
| Application logs | Ship to object storage and move to colder classes after a few weeks |
| Chat messages | Keep recent months in the main store and move older conversations to a cheaper store loaded on scroll |
| Analytics events | Raw events land in a data lake as Parquet and only summaries stay in hot databases |
| User uploads | Files untouched for a year move to an infrequent access class automatically |

For files and logs the archive step is often just a lifecycle rule on the bucket. The **Data Retention and Lifecycle Policies** topic shows how those rules work.

---

## 10. Running the Job Safely

Archiving touches the busiest database you have. Treat the job with care.

1. Run a dry run that only counts what would move.
2. Process in small batches such as 10,000 rows or one partition at a time.
3. Record progress after every batch so the job can resume after a crash without duplicates.
4. Run off peak and pause when replica lag or database load rises.
5. Alert on failures and on archives that stop growing when they should.

Make every step idempotent. Copying the same batch twice must not create duplicates in the archive and deleting rows that are already gone must not fail the job.

---

## 11. A Worked Example

The Jamshedpur pharmacy keeps the last 18 months in the database and archives everything older. Order volume has grown each year so recent months are larger than old ones.

> 💡 **Dry Run**
> 
> - **Rows to archive:** about 450 million of the 600 million rows are older than 18 months and fully closed.
> - **Database size after:** roughly 1 TB on the primary instead of 4 TB because the remaining months are the busiest ones.
> - **Archive size:** the old rows take about 3 TB in the database with indexes. As compressed Parquet without indexes they take about 400 GB.
> - **Storage cost:** moving 3 TB from database SSD on three servers to object storage cuts the storage bill for that data by well over 90%.
> - **Backups:** nightly backups drop from about nine hours to under three and restores shrink in the same way.
> - **Query speed:** the order indexes are now small enough to fit in memory. The my orders page drops from about 120 ms to about 20 ms.
> - **Old order lookups:** a customer opening a 2021 order waits about three seconds through Athena which happens a few hundred times a day.

| Measure | Before | After |
|---|---|---|
| Orders database size | About 4 TB | About 1 TB |
| Nightly backup time | About 9 hours | Under 3 hours |
| My orders page | About 120 ms | About 20 ms |
| Opening a 2021 order | About 120 ms | About 3 s from the archive |

---

## 12. Common Mistakes

Archiving projects fail in predictable ways.

- **Treating backups as the archive:** finding one old record means restoring a whole database.
- **Archiving by age alone:** open disputes and active subscriptions vanish from the app.
- **Splitting related data:** orders reach the archive without their items or payments.
- **Deleting before verifying:** a failed export silently loses data.
- **Huge single delete statements:** the database bloats and replicas fall behind.
- **No schema history:** nobody can read a 2020 file after columns were renamed.
- **Ignoring retrieval cost and time:** deep archive is cheap to store and slow and costly to read.

---

## 13. Questions Interviewers Ask

Archiving comes up whenever a design must store years of data such as orders or messages or logs. These answers cover the usual follow ups.

- **How is an archive different from a backup?** An archive moves old data out and keeps it searchable for years. A backup copies everything to recover from loss.
- **How do you decide what to archive?** Combine age with a final business state and check legal retention rules.
- **How do you move data without hurting the database?** Partition by time and drop whole partitions or move small batches off peak.
- **Which format would you use?** Compressed columnar files such as Parquet in object storage with the schema recorded.
- **How do users read archived data?** Query in place with Athena or BigQuery or call an archive API with slower but acceptable latency.
- **How do you make sure nothing is lost?** Verify counts and checksums before deleting and keep a grace period with both copies.

> **Golden Rule**
> 
> Keep hot data in the fast database and move cold data to cheap storage in a form you can still search. Verify every copy before you delete anything from the source.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Archiving | Move inactive data to cheap storage and keep it reachable |
| Not a backup | Backups recover everything and archives serve old records |
| Benefits | Lower cost and faster queries and faster backups |
| What to archive | Old and closed and past legal hold |
| Keep together | Archive whole business units such as an order with its items |
| Best method | Time partitions detached and exported and dropped |
| Format | Parquet with the schema recorded |
| Storage | Object storage classes chosen by read frequency |
| Reading | Athena or BigQuery or an archive API |
| Safety | Verify first and wait before deleting |
| Privacy | Archives must support deletion requests |
