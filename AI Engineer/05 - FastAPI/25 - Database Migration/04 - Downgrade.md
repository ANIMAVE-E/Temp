# Downgrade

*AI Engineer › FastAPI › Database Migration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/downgrade

Every migration in this module has a downgrade function next to upgrade. This topic covers running it to reverse a schema change.

Downgrade is not something to run casually. A downgrade that drops a column deletes every value stored in it. Understand exactly what it will do before you run it against production.

![alembic downgrade -1 running the downgrade function the schema reverted](../images/downgrade/1786059670500-446422090.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team in Kolkata applied a migration that added a composite index to a busy orders table. Query plans changed and one report became ten times slower. They ran alembic downgrade -1 which dropped just that index. The report recovered within minutes and they took the time to design a better index before applying a corrected migration. It went smoothly because removing an index loses no data.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A migration can turn out to be wrong after it is applied. You need a tested way back. Writing the way back during an incident at 2 AM is the worst time to do it.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> alembic downgrade runs downgrade functions in reverse order and moves alembic_version back. It is your undo button for schema structure. It is not an undo button for data.

---

## 2. Core Concepts

### 2.1 downgrade -1

alembic downgrade -1 reverses only the most recently applied migration. It is the most common and safest way to roll back one step.

### 2.2 Downgrading to a specific revision

You can also pass a revision id to go back to that exact point. Every migration after it is reversed in order. alembic downgrade base reverses all of them and leaves only the empty alembic_version table.

### 2.3 Data loss risk

A downgrade that drops a column or a table deletes the data in it. Upgrading again brings back the empty column but not the values. Only a backup can restore them.

### 2.4 Testing downgrade paths

A downgrade function that has never run is a guess. Test it in CI by upgrading and downgrading every migration on a scratch database. Then you know the rollback path works before you need it.

| Command | Effect |
|---|---|
| alembic downgrade -1 | Reverses the most recent migration |
| alembic downgrade | Reverses every migration after that revision |
| alembic downgrade base | Reverses every migration |
| alembic downgrade : --sql | Prints the SQL for that range without running it |

### 2.5 Irreversible migrations and rolling forward

Some changes cannot be reversed cleanly. Merging two columns into one or deleting old rows are examples. For those the convention is to raise NotImplementedError inside downgrade so nobody believes a rollback is safe. In production many teams prefer to roll forward. They write a new migration that fixes the problem instead of running downgrade. That keeps the history moving in one direction and is easier to reason about across many servers.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow safely downgrading**
> 
> - Confirm which migration caused the problem with alembic history and alembic current.
> - Read its downgrade function and check what data it would delete.
> - Confirm a recent backup exists.
> - Run alembic downgrade -1 or downgrade to a specific revision.
> - Verify the schema with alembic current and fix the real cause in a new migration.

![A downgrade dropping a column any data in it gone](../images/downgrade/1786059672500-339700772.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Downgrade is a recovery step for structure. If the faulty migration only added things then reversing it is usually safe. If it removed things then downgrade cannot bring the data back.

![A migration breaking something downgrade used as a real recovery step](../images/downgrade/1786059674089-696659754.png)

---

## 5. Examples

### 5.1 A simple example

Reverse the most recent migration on your machine and check the new current revision.

```bash
alembic downgrade -1
alembic current

# Output:
# INFO  [alembic.runtime.migration] Running downgrade ff78b9271e61 -> a44ce3e234cd, add phone_number to users
# ...
# a44ce3e234cd

```

Notice that alembic current no longer shows (head). The database is one migration behind the code. Run alembic upgrade head to move forward again.

### 5.2 A slightly bigger example

A CI check that proves every downgrade works. It walks the migrations from the oldest to the newest. At each step it upgrades and downgrades by one and then upgrades again. It runs against a throwaway SQLite file so it never touches a real database.

```python
from alembic import command
from alembic.config import Config
from alembic.script import ScriptDirectory

config = Config("alembic.ini")
config.set_main_option("sqlalchemy.url", "sqlite:///./roundtrip_test.db")

revisions = list(ScriptDirectory.from_config(config).walk_revisions("base", "heads"))
revisions.reverse()

for rev in revisions:
    command.upgrade(config, rev.revision)
    command.downgrade(config, "-1")
    command.upgrade(config, rev.revision)
    print("ok", rev.revision, rev.doc)

command.downgrade(config, "base")
print("full round trip passed")

# Output (after the INFO lines):
# ok a44ce3e234cd create users table
# ok ff78b9271e61 add phone_number to users
# full round trip passed

```

Run it against the same database engine you use in production when you can. A downgrade that works on SQLite can still fail on PostgreSQL. The pytest-alembic plugin packages this same check as a ready made test called test_up_down_consistency.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Teams that run many app servers often treat production downgrades as a last resort. A safer pattern is to make every migration backward compatible with the previous app version. Then a bad release can be fixed by rolling back the code alone while the schema stays put. Downgrade remains available for the rare case where the schema change itself is the problem and it loses no data.

---

## 6. Code Implementation

The migration from the earlier topics with its matching downgrade and a second migration that marks itself as irreversible.

```python
from alembic import op
import sqlalchemy as sa


def upgrade() -> None:
    op.add_column("users", sa.Column("phone_number", sa.String(length=15), nullable=True))


def downgrade() -> None:
    op.drop_column("users", "phone_number")


# A separate migration file that cannot be reversed safely
def upgrade() -> None:
    op.execute("DELETE FROM users WHERE username LIKE 'test_%'")


def downgrade() -> None:
    raise NotImplementedError("Deleted test users cannot be restored. Use a backup.")

```

---

## 7. Libraries & Ecosystem

- The alembic downgrade and current and history commands.
- alembic.command for running round trip tests from Python.
- pytest-alembic which ships ready made tests for migration history and up and down consistency.
- pg_dump and other backup tools which restore the data a downgrade deletes.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Gives you a fast way back when a migration changes structure in a harmful way.
- A tested downgrade lowers the stress of a production incident.
- Matching upgrade and downgrade functions keep the history consistent in both directions.

### 8.2 Limitations

- A downgrade that drops a column or table deletes that data for good.
- Downgrade functions run rarely so bugs in them hide until the worst moment.
- Some changes have no clean reverse at all.

### 8.3 Alternatives to consider

For a change that destroyed or transformed data restore from a backup or roll forward with a new migration. Do not expect downgrade to undo it.

---

## 9. Best Practices

- Write a real downgrade for every migration or raise NotImplementedError when there is none.
- Test upgrade and downgrade together in CI.
- Confirm a backup exists before any production downgrade.
- Prefer rolling forward with a fix when many servers or teams depend on the schema.

---

## 10. Real Company Usage

pytest-alembic is an open source plugin that many teams add to CI to test migration history and up and down consistency on every pull request.

Backward compatible migrations that let you roll back code without touching the schema are a common pattern in continuous delivery.

Incident runbooks usually require a confirmed backup before any data losing schema change in production.

---

## 11. Hands-on Project

Continue in the alembic-demo project. Store a phone number and then reverse the migration that added the column. Watch what happens to the data.

```bash
alembic upgrade head
sqlite3 app.db "INSERT INTO users (username, phone_number) VALUES ('priya', '9876543210');"
sqlite3 app.db "SELECT * FROM users;"
# 1|priya|9876543210

alembic downgrade -1
sqlite3 app.db "SELECT * FROM users;"
# 1|priya

alembic upgrade head
sqlite3 app.db "SELECT * FROM users;"
# 1|priya|

```

The column comes back after the second upgrade but the phone number does not. That empty value is the data loss you must plan for before running a downgrade on real data.

---

## 12. Production Tips & Debugging

- If a downgrade fails halfway check alembic current and the real table before running anything else. Restoring the backup is often the safest path.
- Run the round trip test in CI so broken downgrades are caught at review time.
- Read the downgrade function before running it in production and look for drop_column and drop_table.
- Remember that downgrade --sql needs a from and to range like head:a44ce3e234cd.

> **Common mistake**
> 
> Never testing a downgrade until a production incident forces its use. Only then does the team discover it fails or was never written correctly.

---

## 13. Summary

alembic downgrade reverses applied migrations and moves the recorded version back. It undoes structure and never brings back deleted data.

- A downgrade that drops data is permanent without a backup.
- Test upgrade and downgrade together for every migration.
- This completes the Database Migration module. The next module covers Pagination & Filtering for handling large result sets.

