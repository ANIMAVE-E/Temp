# Upgrade

*AI Engineer › FastAPI › Database Migration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/upgrade

A migration script from the previous topic does nothing on its own. It is just a file. alembic upgrade is the command that runs it against a real database.

On a laptop you run it whenever you pull new migrations. In production it is a deliberate step in the release process and it usually follows a fresh backup.

![alembic upgrade head applying pending migrations the real database schema updated](../images/upgrade/1786059618841-38125084.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team in Gurugram generated a migration that added a delivery_slot column and merged it with the code that used the column. The deploy pipeline shipped the new code but nobody had added the migration step. Every checkout request failed with column delivery_slot does not exist. The outage lasted until someone ran alembic upgrade head by hand. The fix was to make the migration a required step in the pipeline before the new code goes live.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Code and schema must change together. If new code expects a column that the database does not have yet every request that touches it fails. If the schema changes in a way old code cannot handle the old servers still running during the rollout fail instead.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> alembic upgrade applies every pending migration in order and records the new version in alembic_version. Running it as a fixed step in the release keeps code and schema in step every time.

---

## 2. Core Concepts

### 2.1 upgrade head

alembic upgrade head runs every migration between the current version and the newest one. If the database is already at head nothing happens. That makes it safe to run on every deploy.

### 2.2 Applying to a specific revision

You can pass a revision id instead of head to stop at a specific migration. Relative targets also work. alembic upgrade +1 applies only the next migration which is handy when you want to test one step at a time.

### 2.3 Ordering with deployment

Additive changes like a new table or a new nullable column should be applied before the new code goes live. Old code simply ignores them. Destructive changes like dropping a column should wait until no running code still reads that column. This split is often called expand and contract.

### 2.4 Backing up before applying

Before a production migration take a backup you have tested restoring. A migration that drops or rewrites data cannot be undone by downgrade alone. The backup is what saves you.

| Command | Effect |
|---|---|
| alembic upgrade head | Applies every pending migration up to the newest |
| alembic upgrade | Applies migrations up to that revision |
| alembic upgrade +1 | Applies only the next pending migration |
| alembic upgrade head --sql | Prints the SQL instead of running it |
| alembic current | Shows the revision the database is at now |

### 2.5 Transactions and partial failure

PostgreSQL supports transactional DDL. With the default env.py Alembic runs the whole upgrade inside one transaction so a failure rolls everything back. MySQL commits each DDL statement on its own so a failure halfway leaves some changes applied. SQLite logs Will assume non-transactional DDL which you will see in the output below. Keep each migration small so a failure is easy to understand and fix.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow applying an upgrade**
> 
> - Take a backup of the production database and check it can be restored.
> - Preview the SQL with alembic upgrade head --sql if the change is large.
> - Run alembic upgrade head once from a single place.
> - Confirm the result with alembic current.
> - Roll out the application code that depends on the new schema.

![New code deployed the migration applied schema and code staying in sync](../images/upgrade/1786059621081-816512653.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Taking a backup right before a production migration gives you a way back if the migration damages data. Downgrade can reverse structure but it cannot bring back deleted data.

![Before applying a migration in production taking a backup first](../images/upgrade/1786059622756-759496940.png)

---

## 5. Examples

### 5.1 A simple example

Apply the pending migrations on your machine and confirm where the database is now.

```bash
alembic upgrade head
alembic current

# Output:
# INFO  [alembic.runtime.migration] Context impl SQLiteImpl.
# INFO  [alembic.runtime.migration] Will assume non-transactional DDL.
# INFO  [alembic.runtime.migration] Running upgrade  -> a44ce3e234cd, create users table
# INFO  [alembic.runtime.migration] Running upgrade a44ce3e234cd -> ff78b9271e61, add phone_number to users
# ...
# ff78b9271e61 (head)

```

To see the SQL without touching the database run alembic upgrade head --sql. Alembic prints statements like ALTER TABLE users ADD COLUMN phone_number VARCHAR(15) along with the UPDATE to alembic_version. Some teams hand this output to a DBA for review before a big release.

### 5.2 A slightly bigger example

A release script that backs up the database and applies migrations before the new application version starts taking traffic. It runs once per release from the pipeline. It is not baked into every app container.

```bash
#!/usr/bin/env bash
set -euo pipefail

echo "Taking database backup..."
pg_dump --format=custom --file="backup_$(date +%Y%m%d_%H%M%S).dump" "$DATABASE_URL"

echo "Applying pending migrations..."
alembic upgrade head
alembic current

echo "Migrations done. Rolling out the new app version..."

```

set -euo pipefail stops the script at the first failure so a failed backup never leads to a migration. pg_dump needs a plain postgresql:// URL. Drop the +psycopg driver part if your app URL has one. If you run five app replicas and each one ran alembic upgrade on startup they could all try the same migration at once. Run it once as a separate job. Examples are a Kubernetes Job or a release phase on your platform.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Several hosting platforms build this step in. Heroku has a release phase that runs a command such as alembic upgrade head before a new release goes live and stops the release if the command fails. Teams on Kubernetes often do the same with a Job or Helm hook that must finish before the new pods start. Apache Airflow follows the same idea with its airflow db migrate command which runs Alembic migrations as part of every upgrade.

---

## 6. Code Implementation

You can also run upgrade from Python with the Alembic command API. This is useful in test setup or in a small management script.

```bash
from alembic import command
from alembic.config import Config

config = Config("alembic.ini")
command.upgrade(config, "head")
command.current(config)

# Output (after the INFO lines):
# ff78b9271e61 (head)

```

---

## 7. Libraries & Ecosystem

- The alembic upgrade and current and history commands.
- alembic.command and alembic.config.Config for running migrations from Python code.
- pg_dump and mysqldump for taking a backup right before a production migration.
- CI and CD tools like GitHub Actions or Kubernetes Jobs or platform release phases that run the migration once per release.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps schema and code in step when it runs as a fixed release step.
- Safe to run repeatedly because it does nothing when the database is already at head.
- Easy to automate and easy to preview with --sql.

### 8.2 Limitations

- Altering a large table can lock it for a long time on some databases.
- Forgetting the step before deploying dependent code causes an immediate outage.
- On databases without transactional DDL a failure halfway can leave the schema partly changed.

### 8.3 Alternatives to consider

For very large MySQL tables tools like gh-ost and pt-online-schema-change apply changes with far less locking than a plain ALTER TABLE. On PostgreSQL use patterns like CREATE INDEX CONCURRENTLY for big indexes. Alembic supports it through op.create_index with postgresql_concurrently=True inside an autocommit block.

---

## 9. Best Practices

- Back up the production database before every migration there.
- Run migrations as one automated pipeline step and not by hand.
- Apply additive changes before new code and destructive changes after old code is gone.
- Test every migration on staging with realistic data size first.

---

## 10. Real Company Usage

Heroku documents running database migrations in its release phase and many Python teams use it for alembic upgrade head.

Projects like Apache Airflow ship their schema changes as Alembic migrations that users apply during upgrades.

Staging environments that copy production data size are the standard place to time a migration before release.

---

## 11. Hands-on Project

Continue in the alembic-demo project. Apply your migrations and check the table really changed.

```bash
alembic upgrade head
alembic current

# Check the real table structure (SQLite)
sqlite3 app.db "PRAGMA table_info(users);"

# Output:
# 0|id|INTEGER|1||1
# 1|username|VARCHAR(50)|1||0
# 2|phone_number|VARCHAR(15)|0||0

# Run it again. Nothing new is applied.
alembic upgrade head

```

Confirm that phone_number now appears in the table and that alembic current ends with (head). The second upgrade prints only the two INFO lines about the context because there is nothing left to apply.

---

## 12. Production Tips & Debugging

- If deployed code fails with a missing column error check alembic current on that database first.
- If two apps share a database make sure only one of them owns and runs the migrations.
- Never skip the backup for a production migration even a small one.
- Time big migrations on staging so you know how long the lock will last.

> **Common mistake**
> 
> Deploying code that needs a new column before alembic upgrade has run. Every request that touches the column fails until the migration is applied.

---

## 13. Summary

alembic upgrade head applies every pending migration in order and records the new version. In production it is a deliberate automated release step that follows a backup.

- Run it once per release and before code that depends on the new schema.
- Use --sql to preview and alembic current to confirm.
- The next topic covers Downgrade which reverses a migration when you need to.

