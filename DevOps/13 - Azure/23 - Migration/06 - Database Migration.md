# Database Migration

*Azure › Migration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-database-migration

Saanvi was the only platform engineer at a mid sized insurance broker in Pune. The company rented two racks in a Hinjewadi data centre for ₹4.2 lakh a month, and the lease ended in 90 days. Everything had to move to Azure, including two databases nobody wanted to touch: a 60 GB PostgreSQL 12 database behind the claims app and a 380 GB SQL Server 2016 database behind the policy system.

The first rehearsal for the claims database went badly. Saanvi ran a plain `pg_dump` over the 100 Mbps VPN, copied the file, and restored it into a new Azure server. The business had approved a two hour window. The dump took 2 hours 10 minutes, the single threaded restore took 3 hours 40 minutes, and when the app finally came up, claim search was broken because the `pg_trgm` extension had failed to install. Fourteen support tickets arrived before lunch. Saanvi rolled back to the old server and decided to learn database migration properly before trying again.

![Map of this topic. A black header node reads Database Migration and points to six parts. Pick the target, SQL, PostgreSQL and MySQL, in yellow. Hands on move with pg_dump and pg_restore, in yellow. Offline or online, how much downtime. Validate and cut over, Saanvi's second attempt. Five phases, discover to cutover. And interview questions, what they really ask, in grey.](../images/azure-database-migration/1796034179523-458678891.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Database Migration Means on Azure

> 💡 **In one line**
> 
> Database migration is moving a database's schema, data, users and jobs from where it runs today to a database service on Azure, then switching applications to it with a downtime the business has agreed to, and with proof that nothing was lost.

Moving a web server is easy because a web server holds almost no state. A database is the opposite. It holds every rupee, every claim and every customer record, and it keeps changing while you copy it. That is why database migration gets its own plan, its own rehearsals and its own rollback path.

A complete migration moves more than tables. It moves indexes, sequences, extensions, stored procedures, logins, permissions, scheduled jobs and the connection strings inside every app that talks to the database. Forgetting any one of these is how a migration that looked finished at 2 AM turns into an incident at 10 AM.

---

## 2. Picking the Target: The Azure Database Menu

Before any data moves, you decide where it lands. Azure has a managed service for most common engines, and the right choice depends on how much of the old engine's behaviour your app relies on.

| Source database | Common Azure targets | Pick it when |
|---|---|---|
| SQL Server | Azure SQL Database | A single app database that does not need SQL Agent or cross database queries |
| SQL Server | Azure SQL Managed Instance | You need near full SQL Server compatibility: SQL Agent, cross database queries, CLR |
| SQL Server | SQL Server on Azure Virtual Machines | You need OS access, a specific version or features the managed services lack |
| PostgreSQL | Azure Database for PostgreSQL flexible server | Almost always; check that your extensions are supported |
| MySQL | Azure Database for MySQL flexible server | Almost always; plan around the MySQL version you run |
| MongoDB | Azure Cosmos DB for MongoDB | You want a managed service that speaks the MongoDB wire protocol |
| Oracle | PostgreSQL flexible server, or Oracle on a VM or Oracle Database@Azure | Converting is a project in itself; staying on Oracle is a valid answer |

For Saanvi the claims database was simple: PostgreSQL 12 goes to Azure Database for PostgreSQL flexible server on a newer major version. The policy database used SQL Agent jobs and queried a second database on the same server, which pointed straight at Azure SQL Managed Instance.

> **Note**
> 
> A migration is also the cheapest time to upgrade a major version. Jumping from PostgreSQL 12 to 16 during the move costs one test cycle. Doing it later costs a second outage.

---

## 3. Offline or Online: The Downtime Question

Every database migration is one of two shapes. The first question is how long the application is allowed to stop.

![Decision flow from top to bottom. A black node asks: can the app stop for the whole copy? If yes, offline migration: dump or backup, then restore. If no, online migration in yellow: full load first, then keep syncing changes while the source stays live, also yellow. Both paths end at a black node: cut over, point the app at Azure.](../images/azure-database-migration/1796034180246-822090056.png)

*Offline is simpler. Online keeps downtime to the final switch only.*

- **Offline migration:** stop writes, take a dump or backup, restore it on Azure, validate, switch. Downtime equals the whole copy plus checks. Tools include pg_dump and pg_restore, mysqldump, SqlPackage BACPAC files and native SQL Server backups.
- **Online migration:** copy a full snapshot while the source keeps working, then stream every change made since the snapshot until the target catches up. Downtime is only the final cutover, often a few minutes. Azure Database Migration Service, the built in migration service in PostgreSQL flexible server and logical replication all work this way.

A quick sum tells you which shape you need. Saanvi's 380 GB policy database over a 100 Mbps link needs about 380 × 8 × 1024 ÷ 100 seconds, which is roughly 8.6 hours just for the transfer. No business will approve that window, so that database had to go online. The 60 GB claims database could fit in a window if the dump and restore ran in parallel.

---

## 4. The Five Phases of Every Migration

![Six steps across two rows. Top row from left to right: Discover, list every database. Assess, blockers and sizing, in yellow. Prepare target, server, network and extensions. An arrow drops to the second row: Move data, offline or online. Validate, counts, checksums and tests, in yellow. Cut over, switch connection strings, in black.](../images/azure-database-migration/1796034180920-360121367.png)

*Most failed migrations skipped assess or validate, not move data.*

1. **Discover:** list every database, its engine, version, size, daily growth and the apps that connect to it. Azure Migrate can discover SQL Server instances and databases in your data centre.
2. **Assess:** find blockers before they find you. Unsupported extensions, features the target lacks, collation differences and the right compute size. Azure Migrate assessments give SQL Server readiness and size recommendations for each Azure SQL target.
3. **Prepare the target:** create the server, private networking, firewall rules, allowed extensions, logins and monitoring before the night of the move.
4. **Move the data:** offline or online, using the tool that fits the engine and size.
5. **Validate:** compare row counts and checksums, run the app's smoke tests and check that scheduled jobs exist.
6. **Cut over:** stop writes on the source, let the last changes land, switch connection strings, and keep the source read only for a few days as the rollback path.

---

## 5. Hands On: Moving PostgreSQL With pg_dump and pg_restore

This is the offline path Saanvi redid for the claims database. First, create the target with the Azure CLI. Private access inside a virtual network is the norm for production; the flags below show the core settings.

```bash
az postgres flexible-server create \
  --resource-group rg-claims-prod \
  --name pg-claims-prod \
  --location centralindia \
  --tier GeneralPurpose \
  --sku-name Standard_D4ds_v5 \
  --storage-size 256 \
  --version 16 \
  --admin-user pgadmin \
  --admin-password "$PG_ADMIN_PASSWORD"

az postgres flexible-server parameter set \
  --resource-group rg-claims-prod \
  --server-name pg-claims-prod \
  --name azure.extensions \
  --value pg_trgm,uuid-ossp
```

*The second command is the fix for Saanvi's first failure. Flexible server only lets you create extensions listed in the `azure.extensions` server parameter.*

Next, dump with the directory format so both the dump and the restore can run with several parallel jobs. Run the restore from a machine close to the target, such as a small VM in the same Azure region, so the slow link is crossed only once.

```bash
pg_dump -h 10.20.1.15 -U claims_owner -d claims \
  -Fd -j 8 -Z 6 -f /backup/claims_dir

export PGSSLMODE=require
time pg_restore -h pg-claims-prod.postgres.database.azure.com \
  -U pgadmin -d claims -j 8 --no-owner --no-acl /backup/claims_dir
```

*`-Fd` writes one file per table, `-j 8` runs eight jobs in parallel, `--no-owner` and `--no-acl` skip ownership and grants from the old server, which you recreate on purpose.*

On Saanvi's restore VM the timing at the end looked like this; your numbers will differ with data shape and VM size.

```plaintext
real    31m48.212s
user    6m02.441s
sys     1m15.909s
```

The dump was also parallel this time, so the whole offline copy dropped from almost six hours to under an hour. Remember that the database must exist on the target before `pg_restore -d claims` runs. Create it with `createdb` or by connecting with `psql` first.

| Engine | Offline tool | Online option on Azure |
|---|---|---|
| PostgreSQL | pg_dump and pg_restore | Migration service in Azure Database for PostgreSQL, or logical replication |
| MySQL | mysqldump, mydumper and myloader | Azure Database Migration Service, or binlog replication |
| SQL Server to Azure SQL Database | SqlPackage BACPAC export and import | Azure Database Migration Service |
| SQL Server to Managed Instance | Native backup and RESTORE FROM URL | Azure Database Migration Service, Log Replay Service, Managed Instance link |

---

## 6. The SQL Server Path in Short

SQL Server has more routes than any other engine. For a small database going to Azure SQL Database, a BACPAC file made with SqlPackage is the simplest offline route. It packs schema and data into one file.

```bash
sqlpackage /Action:Export \
  /SourceServerName:sql01.corp.local /SourceDatabaseName:Agents \
  /SourceUser:migrator /SourcePassword:"$SRC_PASSWORD" \
  /SourceTrustServerCertificate:True \
  /TargetFile:/backup/Agents.bacpac

sqlpackage /Action:Import \
  /SourceFile:/backup/Agents.bacpac \
  /TargetServerName:sql-pune-prod.database.windows.net \
  /TargetDatabaseName:Agents \
  /TargetUser:sqladmin /TargetPassword:"$TGT_PASSWORD"
```

*Export reads the source while it is quiet; import creates the database on Azure SQL Database and loads it.*

BACPAC export and import get slow as data grows, and the source must stay quiet during export for a consistent copy. For large databases like the 380 GB policy database, teams use native backups restored to Managed Instance or an online migration with Azure Database Migration Service, which is the next topic.

---

## 7. Validate, Then Cut Over: Saanvi's Second Attempt

Two weeks after the failed rehearsal, Saanvi ran the claims migration again with a written runbook. The window was the same two hours, on a Sunday at 6 AM.

1. **T minus 7 days:** target server created, `pg_trgm` and `uuid-ossp` allowed, private endpoint tested from the app subnet.
2. **T minus 2 days:** full rehearsal on a copy, timed at 47 minutes end to end.
3. **6:00 AM:** claims app put into maintenance mode, so no new writes reach the source.
4. **6:02 AM:** parallel dump and restore started.
5. **6:51 AM:** validation queries run on both sides and compared.
6. **7:05 AM:** app connection string switched through Key Vault, smoke tests passed.
7. **7:10 AM:** maintenance mode off. The old server is set read only and kept for seven days.

Validation was a small script that ran the same count query on both servers for the ten biggest tables and compared the results.

```bash
for host in 10.20.1.15 pg-claims-prod.postgres.database.azure.com; do
  psql -h "$host" -U pgadmin -d claims -At \
    -c "SELECT count(*), max(updated_at) FROM claims;"
done
```

```plaintext
4812331|2026-11-29 05:59:41.318+05:30
4812331|2026-11-29 05:59:41.318+05:30
```

> 💡 **What changed**
> 
> Nothing about the database or the network. Saanvi changed the process: assess extensions first, use parallel jobs, rehearse with a stopwatch, validate with numbers instead of a glance, and keep the old server as a rollback path.

---

## 8. Common Myths

**✅ Pros**

- Reality: the copy is one step; logins, jobs, extensions and connection strings break more migrations than data does.
- Reality: online migration keeps downtime to the final cutover, often a few minutes.
- Reality: a migration is the cheapest moment to move to a newer major version, if you test it.
- Reality: Azure Migrate assessments and test restores catch most blockers weeks before the real night.

**❌ Cons**

- Myth: migrating a database just means copying the data.
- Myth: a big database always needs a long weekend of downtime.
- Myth: you must keep the same version on Azure to be safe.
- Myth: you only find problems on the night of the migration.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No assessment before the move | Unsupported features or extensions fail mid restore | Assess with Azure Migrate and test restore weeks earlier |
| Single threaded dump and restore | A one hour job takes six hours | Use directory format with -j on pg_dump and pg_restore |
| Restoring across the slow link | Every byte crosses the VPN twice | Restore from a VM in the same Azure region as the target |
| Forgetting logins and jobs | App fails to log in, nightly jobs silently stop | List users, roles and jobs in the runbook and recreate them |
| Validating by eye | Missing rows go unnoticed for days | Compare counts and max timestamps or checksums on both sides |
| Deleting the source right away | No rollback when a bug appears on Monday | Keep the source read only for a few days |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Offline vs online migration? | Offline stops writes for the whole copy; online does a full load then syncs changes, downtime only at cutover |
| How do you pick between Azure SQL Database and Managed Instance? | Feature needs like SQL Agent, cross database queries and CLR point to Managed Instance |
| How do you prove no data was lost? | Row counts, max timestamps or checksums per table, plus app smoke tests |
| How do you shrink a PostgreSQL migration window? | Directory format with parallel jobs, restore near the target, or switch to online |
| What is your rollback plan? | Keep the source read only, keep old connection strings ready, define a go or no go time |

#### A weak answer and a strong one

> I would take a backup of the database and restore it on Azure, then change the connection string.

> First I size the move. 60 GB over our link fits a two hour window only with parallel pg_dump and pg_restore, so that one goes offline; 380 GB does not fit, so that one goes online with change sync. I assess extensions and features first, rehearse with a stopwatch, validate with counts and timestamps on both sides, and keep the source read only for a week as rollback. That is how we moved our claims database in 70 minutes.

The strong answer does the downtime maths, picks a shape per database and ends with a real result the interviewer can probe.

---

## 11. Try This Today

Do a full offline migration in about 45 minutes using the Azure free account, which includes a burstable PostgreSQL flexible server for the first 12 months.

- **Make a source:** run PostgreSQL locally with `docker run -d --name src -e POSTGRES_PASSWORD=lab -p 5432:5432 postgres:16`, then load sample data with `pgbench -i -s 10 -h localhost -U postgres postgres`, which creates one million rows in `pgbench_accounts`.
- **Make a target:** create a flexible server on the Burstable B1ms tier in the portal, with public access limited to your own IP.
- **Move it:** run `pg_dump -Fd -j 2` and `pg_restore -j 2 --no-owner --no-acl` as shown in section 5.
- **Prove it:** run `SELECT count(*) FROM pgbench_accounts;` on both sides and write down the time each step took.
- **Clean up:** delete the resource group so the free hours are not wasted.

---

## 12. Key Takeaways

- Database migration moves schema, data, users, jobs and connection strings, not just tables.
- Pick the Azure target by the features your app needs, such as Managed Instance for SQL Agent and cross database queries.
- Do the downtime maths first; if the copy cannot fit the window, the migration has to be online.
- Discover, assess, prepare, move, validate and cut over, and never skip assess or validate.
- Parallel pg_dump and pg_restore, allowed extensions and a nearby restore machine turned a six hour failure into a 70 minute success.
- Next up is **Azure Database Migration Service**, which shows how to run online SQL Server migrations with change sync and a cutover of a few minutes.
