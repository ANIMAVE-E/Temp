# PostgreSQL

*skill roadmap* · about 200 hours · Databases

> Step by step guide to becoming a PostgreSQL expert in 2026

Source: https://roadmap.algorithmxlr8.io/postgresql

PostgreSQL is a free, open source relational database known for correctness, rich features and extensibility. It powers everything from small apps to large platforms and handles JSON, full text search, geospatial data and more.
This roadmap assumes you know basic SQL. It goes deep into Postgres itself: data types, indexes, query plans, transactions, replication, backups and tuning, so you can run it confidently in production.

## 1. Getting Started

### Overview *(rec)*

Install Postgres and learn how to talk to it.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/why-databases-exist

- *official*: [PostgreSQL documentation](https://www.postgresql.org/docs/)
- *article*: [PostgreSQL](https://en.wikipedia.org/wiki/PostgreSQL)

### Installing

Use a package, Docker image or managed service to get a server running.

Lesson: https://algorithmxlr8.io/software-engineer/sql-lab

### psql *(rec)*

The official command line client. Learn meta commands like backslash d and backslash l.

### GUI clients

pgAdmin, DBeaver and DataGrip help you browse and query.

- *tool*: [pgAdmin](https://www.pgadmin.org/)

### Connection strings

Host, port, database, user and SSL options in one URL.

Lesson: https://algorithmxlr8.io/hld/topic/connection-pooling

### Roles and databases

Create your first database and a role that is not superuser.

Lesson: https://algorithmxlr8.io/hld/topic/rbac

## 2. SQL Essentials

### Overview *(rec)*

Postgres follows the SQL standard closely. Refresh the core.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-select

### Queries and joins

SELECT, WHERE, joins, GROUP BY and ordering.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/inner-join

### Data changes

INSERT, UPDATE, DELETE and RETURNING.

### CTEs and subqueries

Break big queries into readable steps.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/ctes

### Window functions

Ranking, running totals and comparisons across rows.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/window-functions

- *official*: [Window functions](https://www.postgresql.org/docs/current/tutorial-window.html)

### LATERAL joins

Let a subquery reference columns from earlier tables in the FROM list.

## 3. Data Types

### Overview *(rec)*

Postgres has many types. Choosing the right one avoids bugs.

- *official*: [Data types](https://www.postgresql.org/docs/current/datatype.html)

### Numbers and text

integer, bigint, numeric, text and varchar. Use numeric for money.

### Dates and time zones

timestamptz is almost always the right timestamp type.

### JSONB *(rec)*

Store and index JSON documents inside a table and query them with operators.

- *official*: [JSON types](https://www.postgresql.org/docs/current/datatype-json.html)

### Arrays

Columns that hold lists of values.

### Enums and domains

Custom constrained types.

### UUIDs and identity columns

Pick keys that are safe to expose and easy to generate.

### Range and geometric types *(opt)*

Ranges of dates or numbers and basic shapes.

## 4. Schema Design

### Overview *(rec)*

Good structure makes everything else easier.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/schema-design-basics

### Constraints

Primary key, foreign key, unique, check and not null.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/primary-key

### Normalization

Reduce duplication while knowing when to denormalize.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/why-normalization

### Schemas and search_path

Namespaces inside a database and how names resolve.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/schema-design-basics

### Generated columns

Columns computed automatically from others.

### Table inheritance and partitioning

Split huge tables by range, list or hash to keep them manageable.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/partitioning

- *official*: [Table partitioning](https://www.postgresql.org/docs/current/ddl-partitioning.html)

### Migrations

Manage schema changes with tools like Flyway, Liquibase or your framework.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-migration-scripts

### More

#### checkpoint

Checkpoint: Solid schemas. You can now model data with correct types, constraints and relations.

## 5. Indexes

### Overview *(rec)*

Indexes are the most important tool for speed.

Lesson: https://algorithmxlr8.io/hld/topic/indexing

- *official*: [Indexes](https://www.postgresql.org/docs/current/indexes.html)

### B-tree *(rec)*

The default index for equality and range lookups and sorting.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/b-tree-index

### Multicolumn and covering

Column order matters. INCLUDE columns can enable index only scans.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/covering-index

### Partial and expression indexes

Index only the rows or computed values you query.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/index-tradeoffs

### GIN and GiST

Index JSONB, arrays, full text and geometric data.

### BRIN

Tiny indexes for very large, naturally ordered tables.

### Index maintenance

Watch bloat and use REINDEX and concurrent builds on live systems.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/index-tradeoffs

## 6. Query Planning

### Overview *(rec)*

Learn why a query is slow and how to fix it.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/reading-execution-plans

- *official*: [Using EXPLAIN](https://www.postgresql.org/docs/current/using-explain.html)

### EXPLAIN ANALYZE *(rec)*

Show the plan with real timings and row counts.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/reading-execution-plans

### Scan and join types

Sequential, index and bitmap scans, plus nested loop, hash and merge joins.

### Statistics

ANALYZE feeds the planner. Bad statistics cause bad plans.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/slow-query-analysis

### pg_stat_statements

Find the slowest and most frequent queries in a running system.

- *official*: [pg_stat_statements](https://www.postgresql.org/docs/current/pgstatstatements.html)

### Query rewriting

Avoid functions on indexed columns and select only what you need.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/query-optimization-techniques

## 7. Transactions and MVCC

### Overview *(rec)*

How Postgres lets many users work at once.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/what-is-a-transaction

- *official*: [Concurrency control](https://www.postgresql.org/docs/current/mvcc.html)

### ACID and MVCC

Multiversion concurrency keeps readers and writers from blocking each other.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/acid-deep-dive

### Isolation levels

Read committed, repeatable read and serializable.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/isolation-levels

### Locks

Row and table locks, SELECT FOR UPDATE and advisory locks.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/locking-basics

### Deadlocks

Why they happen and how to design to avoid them.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/deadlocks-in-databases

### VACUUM and autovacuum

Reclaim dead rows and keep statistics fresh. Never disable autovacuum casually.

- *official*: [Routine vacuuming](https://www.postgresql.org/docs/current/routine-vacuuming.html)

### More

#### checkpoint

Checkpoint: Performance aware. You can now read plans, add the right indexes and explain locking behaviour.

## 8. Server Side Logic

### Overview *(rec)*

Move logic into the database when it makes sense.

### Views and materialized views

Saved queries and cached query results.

Lesson: https://algorithmxlr8.io/hld/topic/materialized-views

### Functions and procedures

SQL and PL/pgSQL routines.

### Triggers

Run code on row changes for audit logs and derived data.

### Event triggers and notify

LISTEN and NOTIFY for lightweight messaging.

### Row level security

Enforce who sees which rows inside the database.

## 9. Extensions

### Overview *(rec)*

Postgres is built to be extended.

- *official*: [Extensions](https://www.postgresql.org/docs/current/contrib.html)

### PostGIS

Geospatial types and queries.

- *official*: [PostGIS](https://postgis.net/)

### pgvector

Store embeddings and run similarity search for AI features.

### pg_trgm

Fuzzy text search and fast LIKE queries.

### Full text search

tsvector and tsquery for built in search.

Lesson: https://algorithmxlr8.io/hld/topic/elasticsearch-and-search-systems

### TimescaleDB

Time series storage on top of Postgres.

### Foreign data wrappers *(opt)*

Query other databases as if they were local tables.

## 10. Security

### Overview *(rec)*

Lock down who can connect and what they can do.

Lesson: https://algorithmxlr8.io/hld/topic/rbac

- *official*: [Client authentication](https://www.postgresql.org/docs/current/client-authentication.html)

### Roles and privileges

GRANT and REVOKE with least privilege.

Lesson: https://algorithmxlr8.io/hld/topic/rbac

### pg_hba.conf

Control which hosts and users can connect and how.

### TLS

Encrypt connections to the server.

Lesson: https://algorithmxlr8.io/hld/topic/ssl-tls-deep-dive

### SQL injection

Always use parameterised queries.

Lesson: https://algorithmxlr8.io/ai/engineering/home/security/common-attacks/sql-injection

### Auditing

Log changes and access with pgaudit or triggers.

## 11. Backup and Recovery

### Overview *(rec)*

A backup you have never restored is a hope, not a plan.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-database-backups

- *official*: [Backup and restore](https://www.postgresql.org/docs/current/backup.html)

### pg_dump and pg_restore

Logical backups that are portable between versions.

### Physical backups

pg_basebackup copies the data directory.

### Point in time recovery *(rec)*

Archive WAL files and restore to an exact moment.

### pgBackRest and Barman

Tools that automate serious backup strategies.

### Restore drills

Practise restoring regularly.

## 12. Replication and HA

### Overview *(rec)*

Stay up and scale reads.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/replication

- *official*: [High availability](https://www.postgresql.org/docs/current/high-availability.html)

### WAL

The write ahead log underlies durability, replication and recovery.

Lesson: https://algorithmxlr8.io/hld/topic/write-ahead-logging

### Streaming replication

Keep standby servers in sync for failover and read replicas.

Lesson: https://algorithmxlr8.io/hld/topic/read-replicas

### Logical replication

Replicate selected tables, useful for migrations and upgrades.

Lesson: https://algorithmxlr8.io/hld/topic/change-data-capture

### Failover tools

Patroni and cloud managed failover handle promotions.

### Connection pooling

PgBouncer protects the server from too many connections.

Lesson: https://algorithmxlr8.io/hld/topic/connection-pooling

- *tool*: [PgBouncer](https://www.pgbouncer.org/)

## 13. Tuning and Operations

### Overview *(rec)*

Keep a database healthy over years.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/query-optimization-techniques

### postgresql.conf

Memory, checkpoint and planner settings such as shared_buffers and work_mem.

### Monitoring

Track connections, cache hit ratio, replication lag and bloat.

Lesson: https://algorithmxlr8.io/hld/topic/alerting-and-monitoring

### Upgrades

Minor upgrades are easy. Major ones use pg_upgrade or logical replication.

### Scaling

Vertical scaling, read replicas, partitioning and sharding tools such as Citus.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/database-bottlenecks

### Managed Postgres

RDS, Aurora, Cloud SQL, Supabase and Neon compared.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-rds

### More

#### checkpoint

Checkpoint: Postgres operator. You can now back up, replicate, monitor and tune a production database.

## FAQ

**Do I need to know SQL before this roadmap?**

Yes, basic SQL helps a lot. If you cannot yet write joins and aggregates, do the SQL roadmap first and come back for Postgres specific features.

**Why choose PostgreSQL over MySQL?**

Postgres has stricter standards support, richer types, powerful indexing options and a huge extension ecosystem. MySQL is also solid. For most new projects Postgres is a safe and flexible default.

**Should I run Postgres myself or use a managed service?**

Managed services such as RDS, Cloud SQL, Supabase or Neon handle backups, patching and failover. Self hosting gives more control but needs real operations skills. Learn the internals either way.

**Can Postgres replace a NoSQL database?**

Often yes for moderate scale. JSONB columns, full text search and extensions cover many document and search needs. Very large scale or special access patterns may still justify another system.

## Related roadmaps

- [sql](sql.md)
- [backend](backend.md)
- [redis](redis.md)

