# PostgreSQL for Persistent State

*AI Engineer › AI Agent Development › Agent Backend Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-postgresql-for-persistent-state

Agent runs create records that must last. A run has a status and a list of finished steps and the messages exchanged and the real world actions it took. Keeping these in memory or in loose JSON files or only in a cache works until something crashes or someone asks a question across many runs. **PostgreSQL** is a relational database that most agent backends use as the source of truth. It keeps data safe on disk. Transactions make several writes succeed or fail together. Constraints such as UNIQUE and CHECK stop bad or duplicate rows even when code has a bug. Indexes make common lookups fast and JSONB columns hold flexible details. Plain SQL can answer questions like how many claims are waiting at each office.

![An agent step begins a transaction. It writes the step and the claim and the status. It commits all or nothing. State can be queried any time](../images/aad-postgresql-for-persistent-state/overview.png)

*One trusted record of every run.*

This lesson covers how to lay out tables for agent state and why transactions and constraints matter. It also covers what to index. A Python example then stores veteran pension claim runs and shows a crash and a duplicate retry and some reports.

---

## 1. Understanding Persistent State

These words describe keeping agent records safe in a database.

- **Source of truth:** The one store whose data wins when copies disagree.
- **Transaction:** A group of writes that all succeed or all fail.
- **Constraint:** A rule the database enforces such as UNIQUE or CHECK or a foreign key.
- **Index:** An extra structure that makes lookups on a column fast.
- **JSONB:** A PostgreSQL column type for JSON that can be searched and indexed.
- **Migration:** A versioned script that changes the schema in a controlled way.

> 💡 **Think of It Like This**
> 
> Think of the record room at a welfare office for former soldiers in Jhunjhunu. Each case has a numbered file and a register line. A clerk never notes a claim as sent unless the claim slip and the register line and the file note are all done together.
> 
> The register will not accept a second claim of the same kind for the same soldier in one month. Anyone can count pending cases by reading the register.
> 
> **The register is the database. Doing all three notes together is a transaction. Refusing a second claim is a UNIQUE constraint.**

---

## 2. A Real Story: The Double Claim

Jhunjhunu is a district in the Shekhawati region of Rajasthan known for its painted havelis. It has sent a very large number of soldiers to the Indian Army.

### 2.1 The Setup

A former servicemen welfare office in Jhunjhunu ran an agent that helped veterans and widows with pension paperwork. It checked documents and filled claims and tracked replies. Retired Colonel Rajendra Shekhawat wanted fewer trips to the office for elderly families. Developer Neha Saini saved each run as a JSON file and kept the claim list in the cache.

### 2.2 What Went Wrong

A power cut came just after a claim was sent but before the run file was updated. On restart the run still looked unfinished so the agent sent the claim again. The pension office flagged both as duplicates and froze the file. When the cache restarted the list of sent claims was lost. Nobody could answer how many claims were waiting at each tehsil.

Several widows waited three extra months for their pension revision.

![Runs were saved as JSON files. A crash left half written state. A retry submitted the claim again. There were duplicate claims and no pending list](../images/aad-postgresql-for-persistent-state/lost.png)

*Files and caches are not a source of truth.*

### 2.3 Moving to PostgreSQL

Neha moved agent state into a database.

> 💡 **Step by Step**
> 
> - Runs and steps and claims became tables.
> - Recording a claim and updating the run happened in one transaction.
> - A UNIQUE rule allowed one claim per veteran per kind per month.
> - A CHECK rule allowed only known status values.
> - An index on status made the pending list instant.
> - Office and channel details went in a JSONB column.

---

## 3. Tables for Agent State

A few tables cover most agents.

![The runs table has one row per run. Steps and messages and claims tables point to it by run id. Claims are unique per month](../images/aad-postgresql-for-persistent-state/tables.png)

*Small tables joined by run id.*

| Table | Key Columns | Notes |
|---|---|---|
| runs | id and user and status and timestamps | Index status and user |
| steps | run id and step number and output | Primary key on both |
| messages | run id and turn and role and text | Trim or archive old ones |
| actions | run id and kind and idempotency key | UNIQUE on the key |
| meta | JSONB on runs | Flexible details without new columns |

> **Golden Rule**
> 
> Let the database enforce the rules that matter most. A UNIQUE constraint stops duplicates even when the code that should have stopped them has a bug.

The same database often holds more than these tables. LangGraph has a Postgres checkpointer that saves graph state per thread in its own tables. The pgvector extension adds a vector column type so embeddings for memory and retrieval can live next to the runs they belong to. One database means one backup and one place to join run data with memory.

---

## 4. Transactions

Related writes must land together. If a crash can stop the code between two writes then sooner or later it will.

- **Group related writes:** Step row and action row and status change in one transaction.
- **Keep them short:** Never hold a transaction open while calling a model.
- **Outside calls:** A transaction cannot undo a call to another system. Record intent in the database first and pass an idempotency key to the outside system so a retry is recognised there.
- **Row locks:** SELECT FOR UPDATE SKIP LOCKED lets workers claim rows safely.
- **Retry on conflict:** Under the SERIALIZABLE or REPEATABLE READ levels PostgreSQL may abort a transaction with a serialization error. That is expected and the whole transaction should be retried. The default READ COMMITTED level does not raise these errors.

The double claim in the story needed exactly this. The fix has three steps. First a transaction inserts the claim row with status pending and a unique idempotency key. Then the agent calls the pension portal with that key. Last a second short transaction marks the claim as sent. If the power fails between the steps the restarted run finds the pending row and checks with the portal before trying again. This is often called the outbox pattern.

---

## 5. Indexes and Growth

Agent tables grow fast. Every run adds steps and messages so a busy agent writes thousands of rows a day and a query that was instant in the first week slows down by the third month.

- **Index what you filter on:** Status and user and created time.
- **Check the plan:** EXPLAIN shows whether an index is used.
- **Archive old messages:** Move finished runs to cheaper storage after a few months.
- **Use migrations:** Change the schema with versioned scripts from a tool such as Alembic and never by hand on the live database.
- **Keep big blobs out:** Store files in object storage and keep paths in rows.

---

## 6. Persistent State in Python

This example uses Python's built in sqlite3 as a stand in for PostgreSQL because the ideas carry over. It creates runs and steps and claims tables with UNIQUE and CHECK rules and an index. A power cut is simulated between saving a claim and updating the run status with and without a transaction. A retried run then tries to submit the same claim. Last some reports are run with SQL.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. With PostgreSQL you would use a driver such as psycopg and JSONB in place of the JSON text column.

```python
import json
import sqlite3

SCHEMA = """
CREATE TABLE runs (
    id TEXT PRIMARY KEY,
    veteran_id TEXT NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('running', 'waiting', 'done', 'failed')),
    meta TEXT NOT NULL
);
CREATE TABLE steps (
    run_id TEXT NOT NULL REFERENCES runs(id),
    n INTEGER NOT NULL,
    name TEXT NOT NULL,
    output TEXT NOT NULL,
    PRIMARY KEY (run_id, n)
);
CREATE TABLE claims (
    veteran_id TEXT NOT NULL,
    kind TEXT NOT NULL,
    month TEXT NOT NULL,
    run_id TEXT NOT NULL,
    UNIQUE (veteran_id, kind, month)
);
CREATE INDEX runs_by_status ON runs(status);
"""


class Crash(Exception):
    pass


def connect():
    db = sqlite3.connect(":memory:", isolation_level=None)
    db.execute("PRAGMA foreign_keys = ON")
    db.executescript(SCHEMA)
    return db


def submit_claim(db, run_id, veteran, kind, month, crash_before_status=False, use_tx=True):
    if use_tx:
        db.execute("BEGIN")
    try:
        db.execute("INSERT INTO steps VALUES (?, 2, 'submit claim', ?)", (run_id, json.dumps({"kind": kind, "month": month})))
        db.execute("INSERT INTO claims VALUES (?, ?, ?, ?)", (veteran, kind, month, run_id))
        if crash_before_status:
            raise Crash("power cut")
        db.execute("UPDATE runs SET status = 'waiting' WHERE id = ?", (run_id,))
        if use_tx:
            db.execute("COMMIT")
        return "submitted"
    except sqlite3.IntegrityError as err:
        if use_tx:
            db.execute("ROLLBACK")
        return f"refused by database: {err}"
    except Crash as err:
        if use_tx:
            db.execute("ROLLBACK")
        return f"crashed: {err}"


def start_run(db, run_id, veteran, office):
    db.execute("INSERT INTO runs VALUES (?, ?, 'running', ?)", (run_id, veteran, json.dumps({"office": office, "channel": "whatsapp"})))
    db.execute("INSERT INTO steps VALUES (?, 1, 'check documents', '{\"ok\": true}')", (run_id,))


def state(db, run_id):
    status = db.execute("SELECT status FROM runs WHERE id = ?", (run_id,)).fetchone()[0]
    steps = db.execute("SELECT COUNT(*) FROM steps WHERE run_id = ?", (run_id,)).fetchone()[0]
    claims = db.execute("SELECT COUNT(*) FROM claims WHERE run_id = ?", (run_id,)).fetchone()[0]
    return f"status {status}  steps {steps}  claims {claims}"


def main():
    print("Crash after saving the claim but before the status")
    for use_tx in (False, True):
        db = connect()
        start_run(db, "run-1", "JC-40411", "Jhunjhunu")
        result = submit_claim(db, "run-1", "JC-40411", "pension revision", "2026-11", True, use_tx)
        label = "inside a transaction" if use_tx else "no transaction"
        print(f"  {label:<22} {result}  ->  {state(db, 'run-1')}")
    print()

    db = connect()
    print("Unique claim per veteran per kind per month")
    start_run(db, "run-2", "JC-40411", "Jhunjhunu")
    print(f"  first submit   {submit_claim(db, 'run-2', 'JC-40411', 'pension revision', '2026-11')}")
    start_run(db, "run-3", "JC-40411", "Jhunjhunu")
    print(f"  retried run    {submit_claim(db, 'run-3', 'JC-40411', 'pension revision', '2026-11')}")
    try:
        db.execute("INSERT INTO runs VALUES ('run-4', 'JC-1', 'sleeping', '{}')")
    except sqlite3.IntegrityError as err:
        print(f"  bad status     refused by database: {err}")
    print()

    for n, (vet, office, status) in enumerate([
        ("JC-50122", "Jhunjhunu", "waiting"), ("JC-50123", "Nawalgarh", "done"),
        ("JC-50124", "Chirawa", "waiting"), ("JC-50125", "Jhunjhunu", "failed"),
    ], start=5):
        start_run(db, f"run-{n}", vet, office)
        db.execute("UPDATE runs SET status = ? WHERE id = ?", (status, f"run-{n}"))
    print("Questions the office can now answer with SQL")
    rows = db.execute("SELECT status, COUNT(*) FROM runs GROUP BY status ORDER BY status").fetchall()
    print(f"  runs by status: {dict(rows)}")
    rows = db.execute(
        "SELECT json_extract(meta, '$.office'), COUNT(*) FROM runs WHERE status = 'waiting' GROUP BY 1 ORDER BY 1"
    ).fetchall()
    print(f"  waiting runs by office: {dict(rows)}")
    plan = db.execute("EXPLAIN QUERY PLAN SELECT id FROM runs WHERE status = 'waiting'").fetchall()
    print(f"  query plan: {plan[0][-1]}")


main()
```

### 6.2 What You Will See

Save the file as persistent_state.py and run `python persistent_state.py`.

```text
Crash after saving the claim but before the status
  no transaction         crashed: power cut  ->  status running  steps 2  claims 1
  inside a transaction   crashed: power cut  ->  status running  steps 1  claims 0

Unique claim per veteran per kind per month
  first submit   submitted
  retried run    refused by database: UNIQUE constraint failed: claims.veteran_id, claims.kind, claims.month
  bad status     refused by database: CHECK constraint failed: status IN ('running', 'waiting', 'done', 'failed')

Questions the office can now answer with SQL
  runs by status: {'done': 1, 'failed': 1, 'running': 1, 'waiting': 3}
  waiting runs by office: {'Chirawa': 1, 'Jhunjhunu': 2}
  query plan: SEARCH runs USING INDEX runs_by_status (status=?)
```

### 6.3 How the Code Works

1. **SCHEMA.** Defines tables with keys and UNIQUE and CHECK rules and an index on status.
2. **start_run.** Inserts a run with JSON details and its first step.
3. **submit_claim.** Writes the step and claim and status inside BEGIN and COMMIT.
4. **state.** Counts the status and steps and claims of a run.
5. **main.** Runs the crash and duplicate tests and the reports.

Look at the crash test. Without a transaction the claim row was saved but the run still said running. The two tables now disagree and code that trusts the run status would try to submit again. Inside a transaction the rollback left nothing half done. The retried run was refused by the UNIQUE rule and a made up status was refused by CHECK. The reports grouped runs by status and by office and the query plan used the index.

### 6.4 Try These Changes Yourself

1. Add a messages table and store two turns per run.
2. Add an index on veteran_id and check the plan for a lookup.
3. Count steps per run with GROUP BY.

---

## 7. Common Mistakes

These mistakes lose or duplicate agent records.

### 7.1 Mistakes Teams Make

- Agent state in files or only in a cache.
- Related writes outside a transaction.
- Holding a transaction open during a model call.
- Relying on code alone to stop duplicates.
- No index on status or user.
- Schema changes made by hand on the live database.

> **Golden Rule**
> 
> Never hold a database transaction open while waiting on a model. Long transactions block other writers and use up connections.

---

## 8. Interview Questions

These questions check whether you understand persistent agent state.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why use a database as the source of truth? | It keeps data safe and enforces rules. |
| What does a transaction give you? | Related writes succeed or fail together. |
| How do you stop duplicate actions in the database? | A UNIQUE constraint on the action key. |
| What is JSONB good for? | Flexible details that can still be searched. |
| How do workers claim rows safely? | SELECT FOR UPDATE SKIP LOCKED. |
| Why keep transactions short? | Long ones block others and hold connections. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Keep agent state in a database.
- Group related writes in a transaction.
- Let constraints stop bad rows.
- Index what you filter on.
- Keep transactions short.

### 9.2 What Comes Next

Many customers may share the same database. The next lesson **Multi-Tenant Agent Architecture** covers keeping their data and limits apart.

