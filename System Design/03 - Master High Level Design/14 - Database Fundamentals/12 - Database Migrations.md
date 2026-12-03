# Database Migrations

*Master High Level Design › Database Fundamentals*

Source: https://algorithmxlr8.io/hld/database-migrations

An online tutoring platform in Amritsar has 30 million rows in its sessions table. One Friday evening a developer ships a release that renames the column name to full_name in the users table and adds an index on sessions to speed up a report. The migration runs as part of the deploy.

Two things go wrong at once. The index build locks the sessions table against writes for 12 minutes so no tutor can start a lesson on time. Meanwhile half the app servers still run the old code during the rolling deploy and every request they send for the name column fails because it no longer exists. Support gets 2,000 complaints in 15 minutes.

Both changes were correct on paper. They were just applied in a way that ignored locks and the old code that was still running.

![A migration tool compares migration files V1 to V4 in the repo with a history table showing V1 to V3 applied and then applies V4 and records it](../images/database-migrations/tool.png)

*A migration tool applies only the versions that are missing*

This topic explains **database migrations**. You will learn how migration tools track versions and which schema changes are safe on large live tables. You will also learn the expand and contract pattern for changes that need several deploys and how to backfill data and roll back safely.

---

## 1. What Is a Database Migration?

A migration is a versioned script that changes a database from one state to the next. It might add a table or a column or an index. It might also change data such as filling a new column from an old one.

Migrations live in the code repository next to the application code. Every environment from a laptop to production runs the same files in the same order. So every database ends up with the same schema.

> 💡 **Think of Renovating a Running Railway Station**
> 
> A busy station cannot close for a month to rebuild a platform. The work happens in stages while trains keep running. A new platform is built beside the old one. Trains move over one at a time. Only then is the old platform removed.
> 
> Every stage is written down in a logbook so the next shift knows exactly what has been done.
> 
> **Migrations are that staged work and the logbook. The database keeps serving traffic while its structure changes underneath.**

---

## 2. Why Migrations Need Care

Changing a schema on a laptop takes milliseconds. Changing it in production is different for four reasons.

- **Locks:** many schema changes take locks that block reads or writes while they run.
- **Size:** an operation that rewrites a table of 30 million rows can take many minutes.
- **Old code keeps running:** during a rolling deploy old and new app servers serve traffic at the same time against one database.
- **Data changes are hard to undo:** a dropped column or a bad backfill cannot be reversed by rerunning old code.

---

## 3. How Migration Tools Work

Every popular stack has a migration tool. They all follow the same idea.

1. Each migration is a file with a version such as V4 or a timestamp.
2. The tool keeps a history table inside the database that lists applied versions.
3. On each run it compares files with the history and applies the missing ones in order.
4. After each success it records the version so it never runs twice.
5. It takes a lock so two app servers starting together do not both run migrations.

| Tool | Ecosystem | History Table |
|---|---|---|
| Flyway | Java and any SQL database | flyway_schema_history with checksums |
| Liquibase | Java and any SQL database | DATABASECHANGELOG plus a lock table |
| Rails migrations | Ruby on Rails | schema_migrations |
| Alembic | Python with SQLAlchemy | alembic_version |
| Prisma Migrate | Node.js and TypeScript | _prisma_migrations |
| golang-migrate | Go and many databases | schema_migrations |

Never edit a migration that has already run anywhere shared. Flyway stores a checksum for each file and refuses to continue if an applied file changed. Write a new migration instead.

---

## 4. Schema Migrations and Data Migrations

Migrations come in two kinds and they behave very differently.

| Kind | Example | Main Risk |
|---|---|---|
| Schema migration | Add a column or an index or a table | Locks on large tables |
| Data migration | Copy name into full_name for every row | Long running updates and huge transactions |

Keep the two apart. A schema change should be quick. A data change on millions of rows should run as a **backfill** in small batches outside the deploy. Updating 30 million rows in one statement creates one giant transaction. It holds locks for a long time and fills the log and leaves millions of old row versions for cleanup as the **MVCC** topic explains.

### 4.1 Backfilling in Batches

1. Pick a batch size such as 5,000 rows.
2. Update rows whose IDs fall in the next range and commit.
3. Pause briefly such as 100 ms so normal traffic and replicas keep up.
4. Record progress so the job can resume after a crash.
5. Repeat until no rows are left and then verify the counts.

---

## 5. Which Changes Are Safe

The same SQL can be instant or dangerous depending on the database version and the table size. This table covers PostgreSQL and MySQL 8 behaviour for large tables.

| Change | What Happens | Safe Way |
|---|---|---|
| Add a nullable column | Instant metadata change | Safe as it is |
| Add a column with a constant default | Instant in PostgreSQL 11 and later and MySQL 8 with INSTANT | Safe on modern versions |
| Create an index | Blocks writes for the whole build | CREATE INDEX CONCURRENTLY in PostgreSQL or an online build in MySQL |
| Make an existing column NOT NULL | Scans the whole table under a strong lock | Add a CHECK constraint as NOT VALID then validate it then set NOT NULL |
| Change a column type | Often rewrites the whole table | Add a new column and migrate with expand and contract |
| Rename a column | Instant but breaks running code | Expand and contract |
| Drop a column | Instant but breaks code that still reads it | Stop all reads first and drop in a later release |

### 5.1 The Lock Queue Trap

Even an instant change needs a brief exclusive lock. If a long query is reading the table the ALTER waits for it. Worse every new query that arrives now waits behind the ALTER. A change that would take one millisecond can freeze the table for as long as the slowest running query.

![A long report reads orders for 3 minutes so an ALTER TABLE waits for an exclusive lock and every new query queues behind it until lock_timeout of 5 seconds makes the ALTER give up](../images/database-migrations/lock-queue.png)

*A waiting ALTER can block every query behind it*

The fix is to set a short lock timeout such as 5 seconds on the migration session. If the lock is not granted quickly the migration fails harmlessly and can be retried a moment later. Normal traffic never piles up behind it.

### 5.2 The NOT NULL Trick

Setting NOT NULL on an existing column makes PostgreSQL scan every row while holding a strong lock. A gentler path has three steps. Add a CHECK constraint that the column is not null and mark it NOT VALID which is instant. Validate it which scans rows with a lighter lock that allows normal traffic. Then set NOT NULL. Since PostgreSQL 12 the database sees the validated check and skips the second scan.

---

## 6. Expand and Contract

Some changes cannot be made safely in one step while old code is running. Renaming a column is the classic example. The **expand and contract** pattern also called parallel change spreads it across several deploys.

![Six steps to rename a column with expand by adding full_name then dual write then backfill then switch reads then stop old writes and finally contract by dropping the old column](../images/database-migrations/expand-contract.png)

*Expand and contract renames a column with no downtime*

1. **Expand:** add full_name as a nullable column. Old code ignores it.
2. **Dual write:** deploy code that writes both name and full_name on every save.
3. **Backfill:** copy name into full_name for old rows in batches.
4. **Switch reads:** deploy code that reads full_name. It still writes both so a rollback stays safe.
5. **Stop old writes:** release code that writes only full_name.
6. **Contract:** drop the name column in a later release once nothing touches it.

At every step both the current code and the previous code work with the schema. A rollback of any single deploy is safe. The cost is time because a rename becomes several releases spread over days.

---

## 7. Compatibility During Deploys

Rolling deploys replace servers a few at a time. For several minutes old and new code share the database. Two rules keep this safe.

- **Backward compatible schema:** after a migration the old code must still work. So migrations only add things until old code is fully gone.
- **Forward compatible code:** new code must tolerate the old schema if it starts before the migration finishes or after a rollback.

A practical order is to run additive migrations before deploying the new code and run removals only after every server runs code that no longer needs the old structure.

---

## 8. Reference Data and Old Migrations

Some migrations insert data the app needs such as a new order status or a new plan. Write them so running twice does no harm. INSERT with ON CONFLICT DO NOTHING in PostgreSQL or INSERT IGNORE in MySQL keeps them idempotent.

After a few years a project can have hundreds of migration files. New environments then spend minutes replaying history. Many teams create a baseline. They dump the current schema as one starting file and mark older versions as applied. Flyway supports this with its baseline command.

---

## 9. Online Schema Change Tools

Some changes on very large MySQL tables still need a full copy. Two open source tools do this without long locks.

| Tool | How It Works |
|---|---|
| gh-ost from GitHub | Creates a shadow table with the new schema and copies rows while reading ongoing changes from the binary log then swaps the tables |
| pt-online-schema-change from Percona | Creates a shadow table and uses triggers to copy ongoing changes then swaps the tables |

Both can be paused and throttled when the database is busy. PostgreSQL users rely more on built in concurrent operations and the NOT VALID pattern for constraints as the **Keys and Constraints** topic explains.

---

## 10. Rolling Back

Most tools support down migrations that reverse an up migration. In practice they are less useful than they look.

- **Data loss:** the down step for adding a column drops it along with any data written since.
- **Rarely tested:** down scripts often fail exactly when they are needed.
- **Roll forward instead:** fix problems with a new migration that moves the schema to a correct state.
- **Back up before destructive steps:** take a snapshot or confirm point in time recovery works before dropping columns or tables.

Expand and contract makes rollbacks rare. Each step is small and the previous code still works so you roll back the code and leave the schema alone.

---

## 11. Running Migrations Safely

Where and how migrations run matters as much as what they contain.

- **Run once as a separate step:** a single job before the deploy is easier to watch than every app server racing at startup.
- **Set timeouts:** a lock timeout of a few seconds and a statement timeout suited to the change.
- **Test on production sized data:** a restored copy shows how long each step really takes.
- **Lint migrations in CI:** tools such as squawk for PostgreSQL and the strong_migrations gem for Rails flag dangerous statements before review.
- **Avoid peak hours** for anything that rewrites or scans a large table.
- **Watch replicas:** big changes can make read replicas fall behind.

Keep a dashboard open while a migration runs. Watch lock waits and error rates and replica lag. Stop the migration at the first sign of trouble since an aborted additive change is almost always harmless.

---

## 12. Migrations in NoSQL Databases

A document database has no fixed schema but the data still has a shape that code depends on. Changing that shape is still a migration.

- **Schema version field:** store a version number in each document so code knows which shape it is reading.
- **Lazy migration:** upgrade a document to the new shape whenever it is read or saved. Busy documents move quickly and rarely used ones move later.
- **Background rewrite:** a batch job upgrades the remaining documents so old shapes eventually disappear.
- **Read both shapes:** code must handle old and new shapes until the rewrite finishes.

MongoDB can also enforce rules with schema validation once all documents match. DynamoDB needs a backfill when a new global secondary index depends on an attribute that old items lack.

---

## 13. A Worked Example

The Amritsar team replays the Friday release the safe way. The users table has 4 million rows and the sessions table has 30 million rows.

> 💡 **Dry Run**
> 
> - **Index on sessions:** built with CREATE INDEX CONCURRENTLY. It takes about 20 minutes but writes continue the whole time.
> - **Lock timeout:** every migration session sets a 5 second lock timeout so a long report cannot cause a lock queue.
> - **Release 1:** add full_name as nullable and ship code that writes both columns.
> - **Backfill:** 4 million rows in batches of 5,000 is 800 batches. Each takes about 50 ms plus a 100 ms pause so the job finishes in about 2 minutes.
> - **Release 2:** code reads full_name and still writes both.
> - **Release 3:** code writes only full_name.
> - **Release 4 a week later:** drop the name column after logs show nothing reads it.

| Approach | Write Downtime | Errors During Deploy | Releases Needed |
|---|---|---|---|
| Rename and plain index in one deploy | About 12 minutes | Thousands | 1 |
| Concurrent index and expand and contract | None | None | 4 over about a week |

---

## 14. Common Mistakes

Migration incidents follow familiar patterns.

- **Renaming or dropping a column in one step:** old code still running starts failing.
- **Plain index builds on big tables:** writes stop until the build finishes.
- **No lock timeout:** a waiting ALTER blocks every query behind it.
- **Huge single statement backfills:** long locks and replica lag and bloat.
- **Editing applied migrations:** environments drift apart.
- **Trusting down migrations:** they lose data and are rarely tested.
- **Testing only on a tiny database:** a step that takes 1 second locally takes 20 minutes in production.

---

## 15. Questions Interviewers Ask

Migration questions show whether you have run real systems. These answers cover the usual follow ups.

- **How do you rename a column with no downtime?** Expand and contract. Add the new column then dual write then backfill then switch reads then drop the old one later.
- **How do you add an index to a huge table?** Build it concurrently or with an online schema change tool so writes keep flowing.
- **Why set a lock timeout on migrations?** A waiting ALTER blocks all new queries behind it. A timeout lets it fail fast and retry.
- **How do you backfill millions of rows?** In small batches with pauses and saved progress outside the deploy.
- **Do you rely on down migrations?** Rarely. Prefer small backward compatible steps and roll forward with a new migration.
- **How do migrations fit rolling deploys?** Add before deploying code that needs the change and remove only after no running code uses the old structure.

> **Golden Rule**
> 
> Change the schema in small steps that the current code and the previous code can both live with. Add first and remove last and never let a migration hold a lock you did not expect.

---

## 16. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Migration | Versioned script that moves the schema forward |
| History table | Records applied versions so each runs once |
| Schema change | Keep it quick and lock aware |
| Data change | Backfill in batches outside the deploy |
| Safe adds | Nullable columns and constant defaults on modern versions |
| Indexes | CREATE INDEX CONCURRENTLY or online tools |
| NOT NULL | Validated CHECK first so the final step skips the scan |
| Lock queue | Set a short lock timeout and retry |
| Renames | Expand and contract over several releases |
| Rolling deploys | Schema must work for old and new code |
| Rollback | Prefer roll forward and back up before drops |
