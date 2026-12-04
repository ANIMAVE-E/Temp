# Managed Database Integration

*AI Engineer › AI Agent Development › Deploying AI Agents to Production* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-managed-database-integration

Agents keep a lot in databases. Conversations and job state and bookings and evaluation results all need a safe home. Running a database yourself means patching it and backing it up and handling failover at three in the morning. Cloud providers offer managed databases that do this work for you. Yet the agent still has to use the database well. Each connection costs memory on the database and there is a hard limit. Passwords and network access must be locked down. Schema changes must reach every environment in the same order. **Managed database integration** covers connecting agents to such a database safely and efficiently.

![The agent API and workers use a connection pool per process. They reach the database over a private network with TLS. The managed database has backups. The schema is changed by migrations](../images/aad-managed-database-integration/overview.png)

*A managed database still needs careful use.*

This lesson covers what a managed database gives you and what stays your job. It also covers connection pools and migrations and failover. A Python example then shows connection leaks against a pool and runs migrations twice.

---

## 1. Understanding Managed Databases

These words come up when an agent uses a cloud database.

- **Managed database:** A database the cloud provider runs and patches and backs up.
- **Connection limit:** The most open connections the database accepts.
- **Connection pool:** A set of open connections reused across requests.
- **Migration:** A numbered change to the schema applied in order.
- **Read replica:** A copy that serves reads to take load off the main database.
- **Failover:** Switching to a standby copy when the main one fails.

> 💡 **Think of It Like This**
> 
> Think of a cold storage in Athani that keeps raisins for many farmers. The owner rents it with guards and power backup included. Yet he still decides how many loading bays to open.
> 
> Lorries that come and never leave block the bays for everyone. A wise owner keeps five bays and sends each lorry out as soon as it is loaded. He also writes every change to the shelf layout in a numbered list.
> 
> **The rented cold storage is the managed database. The five reused bays are a connection pool. That numbered list is a set of migrations.**

---

## 2. A Real Story: Too Many Connections

Athani is a town in Belagavi district of Karnataka. Grapes and raisins from its farms are stored and sold across the country.

### 2.1 The Setup

A raisin growers group in Athani used an agent to book cold storage space and record lots. President Basavaraj Kumbar wanted farmers to book space from their phones at harvest. Developer Laxmi Hosamani moved the database to a managed cloud service and kept her code as it was.

### 2.2 What Went Wrong

Each agent run opened a new database connection. When a model reply could not be parsed the run failed and its connection stayed open. At harvest the database hit its connection limit and refused everyone. The password was in the code and the database had a public address. A column added by hand in staging was never added in production.

Bookings stopped for half a day at the peak of the harvest.

![A new connection was opened for every run. Failed runs never closed theirs. The database hit its connection limit. Cold storage bookings stopped at harvest](../images/aad-managed-database-integration/exhausted.png)

*Leaked connections filled the database.*

### 2.3 Using the Database Well

Laxmi changed how the agent connected.

> 💡 **Step by Step**
> 
> - Each process kept a small pool of connections and returned them after use.
> - Connections were returned even when a run failed.
> - The database moved to a private network with TLS required.
> - The password came from the secret store and was rotated.
> - Every schema change became a numbered migration run by the pipeline.
> - A standby in a second zone and daily restore tests were turned on.

---

## 3. What the Provider Does and What You Do

A managed database takes away much of the hard work but not all.

![The managed database gives backups and restore points and a standby in another zone and read replicas and patches and upgrades](../images/aad-managed-database-integration/parts.png)

*Work the provider takes off your hands.*

| Provider Handles | You Still Handle |
|---|---|
| Hardware and patches | Connection use and pool sizes |
| Backups and restore points | Testing that restores work |
| Standby and failover | Retrying during a failover |
| Encryption at rest | Network access and passwords |
| Scaling storage | Indexes and slow queries |

---

## 4. Connection Pools

Pools keep connection counts steady and low.

- **Size the pool:** Pool size times the number of processes must stay below the limit.
- **Always return:** Use a with block or try and finally so errors still return the connection.
- **Time out waits:** A request waiting for a pool connection should give up after a short time.
- **Use a proxy for serverless:** Hundreds of short lived functions each opening their own pool will exhaust the limit. Put a shared pooling proxy such as PgBouncer or Amazon RDS Proxy in front of the database.

> **Golden Rule**
> 
> Count processes before choosing a pool size. Ten workers with a pool of twenty each need two hundred connections.

In a real Python agent you rarely write the pool yourself. SQLAlchemy gives every engine a pool and lets you set its limits in one place. This is the setup Laxmi used against a managed PostgreSQL database. The `DATABASE_URL` comes from the secret store and looks like `postgresql+psycopg://agent@db.internal:5432/athani`. It needs the `sqlalchemy` and `psycopg` packages.

```python
import os

from sqlalchemy import create_engine, text

engine = create_engine(
    os.environ["DATABASE_URL"],
    pool_size=5,
    max_overflow=0,
    pool_timeout=5,
    pool_pre_ping=True,
    pool_recycle=1800,
    connect_args={"sslmode": "require", "connect_timeout": 5},
)


def save_lot(farmer: str, kg: int) -> None:
    with engine.begin() as conn:
        conn.execute(
            text("INSERT INTO lots (farmer, kg) VALUES (:farmer, :kg)"),
            {"farmer": farmer, "kg": kg},
        )
```

- **pool_size=5 and max_overflow=0:** Each process holds at most five connections. That makes the sum across processes easy to count.
- **pool_timeout=5:** A request that cannot get a connection within five seconds fails fast instead of hanging.
- **pool_pre_ping=True:** Each connection is tested before use. Connections broken by a failover are replaced quietly.
- **pool_recycle=1800:** Connections older than thirty minutes are reopened before idle timeouts on the network close them.
- **engine.begin():** Commits on success and rolls back on error. The connection always goes back to the pool even when the agent raises.

---

## 5. Migrations and Failover

The schema and the connection both change over time.

- **Numbered migrations:** A version table records which ones ran.
- **Run by the pipeline:** The same steps run in staging and then production.
- **Backward friendly changes:** Add columns first and remove old ones in a later release.
- **Retry on failover:** A short burst of errors is normal while the standby takes over.
- **Query timeouts:** One slow query should not hold a connection for minutes.

---

## 6. Pools and Migrations in Python

This example uses SQLite to stand in for a managed database with a limit of ten connections. Migrations run on the first deploy and again on the second where nothing new is applied. Then sixty requests arrive and every fourth one fails with a parse error. The first approach opens a connection per request and forgets to close it on errors. The second uses a pool of five and always returns connections.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. A real agent would use a driver such as psycopg with its pool.

```python
import sqlite3
from contextlib import contextmanager


class ManagedDb:
    def __init__(self, max_connections):
        self.max_connections = max_connections
        self.open = 0
        self.file = sqlite3.connect(":memory:", check_same_thread=False)

    def connect(self):
        if self.open >= self.max_connections:
            raise ConnectionError("too many connections")
        self.open += 1
        return self.file

    def close(self, conn):
        self.open -= 1


MIGRATIONS = [
    (1, "CREATE TABLE lots (id INTEGER PRIMARY KEY, farmer TEXT, kg INTEGER)"),
    (2, "ALTER TABLE lots ADD COLUMN grade TEXT DEFAULT 'A'"),
    (3, "CREATE INDEX lots_farmer ON lots (farmer)"),
]


def migrate(conn):
    conn.execute("CREATE TABLE IF NOT EXISTS schema_version (version INTEGER)")
    row = conn.execute("SELECT MAX(version) FROM schema_version").fetchone()
    current = row[0] or 0
    applied = []
    for version, sql in MIGRATIONS:
        if version > current:
            conn.execute(sql)
            conn.execute("INSERT INTO schema_version VALUES (?)", (version,))
            applied.append(version)
    conn.commit()
    return current, applied


class Pool:
    def __init__(self, db, size):
        self.db = db
        self.free = [db.connect() for _ in range(size)]

    @contextmanager
    def connection(self):
        if not self.free:
            raise ConnectionError("pool empty")
        conn = self.free.pop()
        try:
            yield conn
        finally:
            self.free.append(conn)


def handle(conn, i):
    if i % 4 == 3:
        raise ValueError("model reply could not be parsed")
    conn.execute("INSERT INTO lots (farmer, kg) VALUES (?, ?)", (f"farmer-{i}", 100 + i))


def naive(db, requests):
    ok = failed = refused = 0
    for i in range(requests):
        try:
            conn = db.connect()
        except ConnectionError:
            refused += 1
            continue
        try:
            handle(conn, i)
            db.close(conn)
            ok += 1
        except ValueError:
            failed += 1
    return ok, failed, refused


def pooled(pool, requests):
    ok = failed = refused = 0
    for i in range(requests):
        try:
            with pool.connection() as conn:
                handle(conn, i)
            ok += 1
        except ValueError:
            failed += 1
        except ConnectionError:
            refused += 1
    return ok, failed, refused


def main():
    db = ManagedDb(max_connections=10)
    conn = db.connect()
    print("First deploy migrations: from version {} applied {}".format(*migrate(conn)))
    print("Second deploy migrations: from version {} applied {}".format(*migrate(conn)))
    db.close(conn)
    print()
    ok, failed, refused = naive(db, 60)
    print(f"New connection per request: ok {ok}  agent errors {failed}  refused by database {refused}  left open {db.open}")
    db2 = ManagedDb(max_connections=10)
    first = db2.connect()
    migrate(first)
    db2.close(first)
    pool = Pool(db2, size=5)
    ok, failed, refused = pooled(pool, 60)
    print(f"Pool of 5 connections:      ok {ok}  agent errors {failed}  refused by database {refused}  open {db2.open}")


main()
```

### 6.2 What You Will See

Save the file as managed_db.py and run `python managed_db.py`.

```text
First deploy migrations: from version 0 applied [1, 2, 3]
Second deploy migrations: from version 3 applied []

New connection per request: ok 30  agent errors 10  refused by database 20  left open 10
Pool of 5 connections:      ok 45  agent errors 15  refused by database 0  open 5
```

### 6.3 How the Code Works

1. **ManagedDb.** Counts open connections and refuses past the limit.
2. **migrate.** Applies only migrations newer than the stored version.
3. **Pool.connection.** Lends a connection and takes it back in a finally block.
4. **naive.** Opens a connection per request and leaks it when the agent fails.
5. **pooled.** Uses the pool for every request.

Look at the migrations. The second deploy applied nothing because version 3 was already stored. The naive approach leaked ten connections from failed runs and then the database refused the next twenty requests. With the pool only the real agent errors failed and the database never refused anyone.

### 6.4 Try These Changes Yourself

1. Add migration 4 that creates a bookings table and run it.
2. Make the pool wait briefly when empty instead of refusing.
3. Run two pools of five against the same limit of ten.

---

## 7. Common Mistakes

These mistakes cause outages even on a managed database.

### 7.1 Mistakes Teams Make

- A new connection for every request.
- Connections not returned when errors happen.
- Pool sizes that add up past the database limit.
- Databases with public addresses.
- Schema changes made by hand.
- Backups that are never test restored.

> **Golden Rule**
> 
> Test a restore from backup on a schedule. A backup you have never restored is only a hope.

---

## 8. Interview Questions

These questions check whether you can use a managed database well.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does a managed database handle? | Hardware and patches and backups and failover. |
| Why use a connection pool? | To reuse a few connections and stay under the limit. |
| How do leaks happen? | Connections not returned on error paths. |
| What is a migration? | A numbered schema change applied in order. |
| What should the agent do during failover? | Retry briefly. |
| How do you check backups work? | Restore them on a schedule. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Use a pool and always return connections.
- Keep total connections under the limit.
- Private network and secrets from a store.
- Change schemas only by migrations.
- Test restores and retry during failover.

### 9.2 What Comes Next

Jobs between the API and workers travel through queues. The next lesson **Queue Services** covers managed queues in the cloud.

