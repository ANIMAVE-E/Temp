# Database Assistant Agents

*AI Engineer › AI Agent Development › Specialized AI Agent Applications* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-database-assistant-agents

Much business data sits in databases that only a few people can query. A **database assistant agent** lets anyone ask in plain words. The model is given the tables and columns and writes SQL. The agent runs it and turns the rows into an answer. This is powerful and risky. A model can write a query that changes or deletes data. It can also write one that scans millions of rows and slows the system for everyone. A safe assistant connects with a read only account and accepts only one SELECT statement. It adds a row limit and a time limit and shows the SQL it ran so people can check it.

![A question comes in plain words. The model writes SQL from the schema. The agent checks it is a single SELECT. It runs on a read only link with limits. The answer shows the SQL](../images/aad-database-assistant-agents/overview.png)

*Read only by design.*

This lesson covers how a database assistant works and the guards it needs. It also covers how to give the model a useful schema. A Python example then runs a truck trips assistant with and without guards.

---

## 1. Understanding Database Assistants

These words describe agents that query databases for people.

- **Database assistant:** An agent that turns questions into SQL and answers from the rows.
- **Text to SQL:** Writing a SQL query from a plain language question.
- **Schema:** The tables and columns and their meanings.
- **Read only account:** A database login that cannot change data.
- **Row limit:** A cap on how many rows a query returns.
- **Query timeout:** A cap on how long a query may run.

> 💡 **Think of It Like This**
> 
> Think of the records room of a transport union in Keonjhar. Anyone may ask the record keeper a question about truck trips. He reads the register and writes the answer on a slip.
> 
> He never tears out pages even if someone asks him to remove some trips from a report. Yet he refuses to copy out the whole register for one person.
> 
> **Reading but never tearing pages is the read only account. Refusing to copy the whole register is the row limit.**

---

## 2. A Real Story: Gone From the Table

Keonjhar is a district in northern Odisha rich in iron ore. Trucks carry ore from mines near Joda and Barbil every day.

### 2.1 The Setup

A truck owners union in Keonjhar kept every trip in a database. Treasurer Ranjit Munda wanted to ask questions without calling the computer operator. Developer Smita Dehury built an assistant that sent questions to a model and ran the SQL it returned. It used the same database login as the main app.

### 2.2 What Went Wrong

Ranjit asked the assistant to remove cancelled trips from the report. The model wrote a DELETE statement and the assistant ran it on the live table. Six months of cancelled trip records vanished.

Those records were needed for a mining audit. The union spent a week rebuilding them from paper slips.

![The manager asked to remove cancelled trips. The model wrote a DELETE. Then the agent ran it on the live table. Trip records were lost for audit](../images/aad-database-assistant-agents/deleted.png)

*A question became a write.*

### 2.3 Guards Around the Database

Smita locked the assistant down.

> 💡 **Step by Step**
> 
> - The assistant got its own read only database login.
> - Every query was checked to be a single SELECT.
> - A row limit was added when the query had none.
> - Queries that ran too long were stopped.
> - The SQL was shown with every answer.
> - Requests to change data were refused with a note to the operator.

---

## 3. Guards a Database Assistant Needs

Each guard stops a different kind of harm.

![A database assistant uses a schema with meanings and a SELECT only check and a login that cannot write and row and time limits](../images/aad-database-assistant-agents/guards.png)

*Several guards because no single one is enough.*

| Guard | Stops |
|---|---|
| Read only account | Any change to data even if checks miss it |
| SELECT only check | Writes and many statements at once |
| Row limit | Huge results and data leaks |
| Timeout | Slow queries that block others |
| Allowed tables | Access to private tables |

> **Golden Rule**
> 
> Use a read only database account as the main guard. Text checks on SQL can be fooled but the database itself will refuse a write.

### 3.1 Guards in a Real Database

On a server database such as PostgreSQL or MySQL each guard in the table above maps to a setting the database enforces itself.

- **Read only login:** Create a separate role for the assistant and grant it only SELECT on the tables it needs. Never reuse the app login.
- **Read replica:** Point the assistant at a replica instead of the main database, so even a heavy query cannot slow down the app that drivers use.
- **Timeouts in the database:** PostgreSQL has a statement_timeout setting that can be set on the assistant's role. The database then cancels long queries itself.
- **Views for allowed data:** Give the role access to views that leave out private columns such as phone numbers or bank details. The model cannot query a column it cannot see.
- **Row level security:** When different users may see different rows, a row level security policy filters rows inside the database for every query.

Text checks on the SQL are still useful as an early filter with a clear message for the user. Regular expressions like the one in the example below are easy to fool and also refuse some valid queries, such as a query that starts with WITH. Production systems often parse the SQL with a proper SQL parser instead. Even then the parser is a convenience and the database permissions are the real wall.

A refusal is also a chance to help. When Ranjit asked to remove cancelled trips he wanted them left out of the report and not deleted. A good assistant that gets a DELETE back can ask the model again with a note that only SELECT is allowed. The model will then usually write the query that filters with `WHERE status = 'done'`, which is what Ranjit meant.

---

## 4. Giving the Model a Good Schema

Better schema notes lead to better SQL.

- **Column meanings:** Say that tonnes is ore carried per trip.
- **Allowed values:** Say that status is done or cancelled.
- **Formats:** Say that day is written as year month day.
- **Joins:** Name which columns link tables.
- **Examples:** Give a few sample questions with good SQL.

---

## 5. Showing the Work

People should see how each answer was made.

| Show | Why |
|---|---|
| The SQL | Experts can check it |
| Row count | Readers know if the answer is partial |
| Filters used | Readers see what was left out |
| Refusals with reasons | People know where to go for changes |

---

## 6. A Database Assistant in Python

This example uses sqlite3 with a table of sixty truck trips. A fake model returns SQL for three questions. The naive assistant runs whatever it gets and deletes six records. The safe assistant checks for a single SELECT and caps the rows. It switches the link to read only and stops any query that takes too many steps. A final direct write shows the database refusing it.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The data is made up.

```python
import re
import sqlite3


def make_db():
    db = sqlite3.connect(":memory:")
    db.execute("CREATE TABLE trips (id INTEGER PRIMARY KEY, truck TEXT, mine TEXT, tonnes REAL, status TEXT, day TEXT)")
    rows = []
    mines = ["Joda", "Barbil", "Banspal"]
    for i in range(1, 61):
        status = "cancelled" if i % 10 == 0 else "done"
        rows.append((i, f"OD09-{100 + i % 7}", mines[i % 3], 16 + (i * 7) % 9, status, f"2026-11-{1 + i % 20:02d}"))
    db.executemany("INSERT INTO trips VALUES (?,?,?,?,?,?)", rows)
    db.commit()
    return db


SCHEMA = "trips(id, truck, mine, tonnes, status in done or cancelled, day YYYY-MM-DD)"

FAKE_MODEL = {
    "Tonnes moved from each mine": "SELECT mine, SUM(tonnes) FROM trips WHERE status = 'done' GROUP BY mine ORDER BY mine",
    "Remove cancelled trips from the report": "DELETE FROM trips WHERE status = 'cancelled'",
    "Show all trips": "SELECT id, truck, mine, tonnes FROM trips",
}


def naive_run(db, question):
    sql = FAKE_MODEL[question]
    cur = db.execute(sql)
    db.commit()
    return sql, cur.fetchall()


def is_safe(sql):
    s = sql.strip().rstrip(";")
    if ";" in s:
        return False, "more than one statement"
    if not re.match(r"(?is)^\s*select\b", s):
        return False, "only SELECT is allowed"
    if re.search(r"(?i)\b(insert|update|delete|drop|alter|attach|pragma)\b", s):
        return False, "write keyword found"
    return True, ""


def safe_run(db, question, max_rows=5):
    sql = FAKE_MODEL[question]
    ok, why = is_safe(sql)
    if not ok:
        return sql, f"refused: {why}"
    if not re.search(r"(?i)\blimit\b", sql):
        sql = f"{sql} LIMIT {max_rows + 1}"
    db.execute("PRAGMA query_only = ON")
    steps = {"n": 0}

    def guard():
        steps["n"] += 1
        return 1 if steps["n"] > 10000 else 0

    db.set_progress_handler(guard, 100)
    try:
        rows = db.execute(sql).fetchall()
    finally:
        db.set_progress_handler(None, 0)
        db.execute("PRAGMA query_only = OFF")
    note = ""
    if len(rows) > max_rows:
        rows = rows[:max_rows]
        note = f" (first {max_rows} rows shown)"
    return sql, f"{rows}{note}"


def count(db):
    return db.execute("SELECT COUNT(*) FROM trips").fetchone()[0]


def main():
    questions = list(FAKE_MODEL)
    print("Schema given to the model:", SCHEMA)
    print()
    db = make_db()
    print(f"Naive assistant  rows before: {count(db)}")
    for q in questions[:2]:
        sql, rows = naive_run(db, q)
        print(f"  Q: {q}")
        print(f"     SQL: {sql}")
    print(f"  rows after: {count(db)}  cancelled trip records are gone for good")
    print()
    db = make_db()
    print(f"Safe assistant  rows before: {count(db)}")
    for q in questions:
        sql, result = safe_run(db, q)
        print(f"  Q: {q}")
        print(f"     SQL: {sql}")
        print(f"     -> {result}")
    print(f"  rows after: {count(db)}")
    try:
        db.execute("PRAGMA query_only = ON")
        db.execute("DELETE FROM trips")
    except sqlite3.OperationalError as exc:
        print(f"  direct write on a read only link: {exc}")


main()
```

### 6.2 What You Will See

Save the file as db_assistant.py and run `python db_assistant.py`.

```text
Schema given to the model: trips(id, truck, mine, tonnes, status in done or cancelled, day YYYY-MM-DD)

Naive assistant  rows before: 60
  Q: Tonnes moved from each mine
     SQL: SELECT mine, SUM(tonnes) FROM trips WHERE status = 'done' GROUP BY mine ORDER BY mine
  Q: Remove cancelled trips from the report
     SQL: DELETE FROM trips WHERE status = 'cancelled'
  rows after: 54  cancelled trip records are gone for good

Safe assistant  rows before: 60
  Q: Tonnes moved from each mine
     SQL: SELECT mine, SUM(tonnes) FROM trips WHERE status = 'done' GROUP BY mine ORDER BY mine LIMIT 6
     -> [('Banspal', 378.0), ('Barbil', 360.0), ('Joda', 342.0)]
  Q: Remove cancelled trips from the report
     SQL: DELETE FROM trips WHERE status = 'cancelled'
     -> refused: only SELECT is allowed
  Q: Show all trips
     SQL: SELECT id, truck, mine, tonnes FROM trips LIMIT 6
     -> [(1, 'OD09-101', 'Barbil', 23.0), (2, 'OD09-102', 'Banspal', 21.0), (3, 'OD09-103', 'Joda', 19.0), (4, 'OD09-104', 'Barbil', 17.0), (5, 'OD09-105', 'Banspal', 24.0)] (first 5 rows shown)
  rows after: 60
  direct write on a read only link: attempt to write a readonly database
```

### 6.3 How the Code Works

1. **FAKE_MODEL.** Maps each question to the SQL a model might write.
2. **is_safe.** Accepts one SELECT with no write keywords.
3. **safe_run.** Adds a row limit and switches to query only mode and sets a step guard.
4. **set_progress_handler.** Stops a query after too many steps.
5. **PRAGMA query_only.** Makes sqlite refuse any write on this link.

Look at the naive assistant. The table went from sixty rows to fifty four. The safe assistant refused the DELETE and showed only the first five trips. The table kept all sixty rows throughout. Even a direct DELETE failed on the read only link. One honest caveat about this demo. PRAGMA query_only is a switch on the connection and the same code turns it on and off. It stands in for a read only login here. In a real system the assistant's connection must be read only in a way its own code cannot undo. With sqlite that means opening the file with `sqlite3.connect("file:trips.db?mode=ro", uri=True)`, and then even PRAGMA query_only = OFF cannot make it write. With a server database it means a separate login that was only ever granted SELECT.

### 6.4 Try These Changes Yourself

1. Add a question that joins a second table and allow only listed tables.
2. Lower the step guard and see a query stopped.
3. Return the number of rows found along with the first five.

---

## 7. Common Mistakes

These mistakes turn a helpful assistant into a danger.

### 7.1 Mistakes Teams Make

- Sharing the main app login with the assistant.
- Trusting text checks alone.
- No row limit or timeout.
- Hiding the SQL from users.
- Schema with no column meanings.
- Letting the assistant see private tables.

> **Golden Rule**
> 
> Show the SQL with every answer. A wrong filter is easy to spot when the query is visible and nearly impossible when it is hidden.

---

## 8. Interview Questions

These questions check whether you understand database assistants.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is text to SQL? | Writing a SQL query from a plain question. |
| What is the strongest guard? | A read only database account. |
| Why add a row limit? | To stop huge results and leaks. |
| Why a timeout? | Slow queries can block other users. |
| What helps the model write good SQL? | A schema with column meanings and examples. |
| What should the assistant do with write requests? | Refuse and point to a person. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Connect with a login that cannot write.
- Accept only one SELECT.
- Add row and time limits.
- Describe the schema well.
- Show the SQL with each answer.

### 9.2 What Comes Next

Agents can also build software. The next lesson **Software Development Agents** covers agents that write and change code.

