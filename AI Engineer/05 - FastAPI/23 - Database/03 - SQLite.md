# SQLite

*AI Engineer › FastAPI › Database* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/sqlite-2

The SQLAlchemy topic used SQLite quietly in its examples. SQLite is a database engine that runs inside your Python process and keeps the whole database in a single file. There is no separate server to install or start. Python even ships the sqlite3 driver in its standard library.

This topic looks at where SQLite fits well, the settings FastAPI needs and the real limits you should understand before using it in production.

![An entire SQLite database stored as a single file no separate server needed](../images/sqlite-2/1786058964511-202205635.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Imagine a college placement cell that builds a small FastAPI tool to track which students applied to which companies. Ten coordinators use it during office hours. Running a PostgreSQL server for this would mean installing it, creating users, patching it and taking backups. With SQLite the whole database is one placement.db file. The team backs it up with the SQLite .backup command every night and the tool has run for a full placement season without a database admin.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Setting up and running a full database server is more operational work than a prototype, a local development machine or a small internal tool actually needs. Tests also become slow and fragile when every run depends on a shared database server.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> SQLite gives you a real SQL database with transactions and indexes but no server. That makes it the fastest way to start building, a clean choice for automated tests and a solid store for small low-write applications.

---

## 2. Core Concepts

### 2.1 A file-based database

SQLite stores tables, indexes and data together in one file on disk. The database engine is a library linked into your process so a query is a function call rather than a network round trip. Copying the file while nothing is writing gives you a complete copy of the database.

### 2.2 Zero-configuration setup

The connection URL is just a path. sqlite:///./app.db means a file called app.db in the current folder, sqlite:////var/data/app.db with four slashes is an absolute path and sqlite:///:memory: is a database that lives only in RAM. There are no hosts, ports or passwords. For FastAPI pass connect_args={"check_same_thread": False}. Python's sqlite3 module refuses by default to use a connection in a thread other than the one that created it. FastAPI runs plain def endpoints in a thread pool and the SQLAlchemy pool hands connections between threads so the check must be turned off. It is safe here because each request gets its own session.

### 2.3 Concurrency limitations

SQLite allows many readers but only one writer at a time. A second writer waits and fails with database is locked if it waits longer than the busy timeout which is 5 seconds by default in Python. Turning on WAL mode with PRAGMA journal_mode=WAL lets readers keep reading while one write is in progress. It does not allow two writers at once.

### 2.4 When it fits

Local development, automated tests, prototypes, desktop and mobile apps and small read-heavy services fit SQLite well. A service with many concurrent writers, several application servers that must share one database or a need for user accounts and network access fits a server database such as PostgreSQL better.

### 2.5 SQLite behaviours that surprise people

Three defaults catch FastAPI developers. Foreign key constraints are not enforced unless every connection runs PRAGMA foreign_keys=ON. Column types are flexible so String(50) does not stop a 500 character value. An in-memory database belongs to one connection so a second connection sees a fresh empty database. In tests that last point shows up as no such table errors unless you use StaticPool which makes SQLAlchemy reuse a single connection.

| Use Case | SQLite Fit |
|---|---|
| Local development and testing | Excellent fit |
| Small low-concurrency or read-heavy application | Good fit with WAL mode and backups |
| Desktop or mobile app storing local data | Excellent fit |
| High-traffic production with many concurrent writes | Poor fit |
| Several app servers sharing one database | Poor fit because the file lives on one machine |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using SQLite with SQLAlchemy**
> 
> - Point the database URL at a file path such as sqlite:///./app.db.
> - Create the engine with connect_args={"check_same_thread": False} so FastAPI's thread pool can use it.
> - Run PRAGMA foreign_keys=ON and optionally PRAGMA journal_mode=WAL on every new connection through a connect event.
> - For tests create an in-memory engine with StaticPool and swap it in with app.dependency_overrides.
> - Move to a server database before you expect many concurrent writers or more than one app server.

![Local development and testing fitting SQLite well production with concurrent writes fitting a real server-based database better](../images/sqlite-2/1786058966571-326889296.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Many concurrent writers strain SQLite because only one write transaction can hold the lock at a time. Others wait in line and fail with database is locked once the busy timeout runs out.

![Many concurrent writers straining SQLite](../images/sqlite-2/1786058968315-521333801.png)

---

## 5. Examples

### 5.1 A simple example

A file-based database used for local development. The script recreates the table, saves one row and confirms the app.db file exists on disk.

```python
from pathlib import Path
from sqlalchemy import create_engine, Column, Integer, String, select
from sqlalchemy.orm import sessionmaker, declarative_base

engine = create_engine("sqlite:///./app.db", connect_args={"check_same_thread": False})
SessionLocal = sessionmaker(bind=engine)
Base = declarative_base()

class Note(Base):
    __tablename__ = "notes"
    id = Column(Integer, primary_key=True)
    text = Column(String(200))

Base.metadata.drop_all(engine)
Base.metadata.create_all(engine)

with SessionLocal() as db:
    db.add(Note(text="Buy milk"))
    db.commit()
    print(db.scalars(select(Note.text)).all())

print(Path("app.db").exists())

```

Output: ['Buy milk'] then True. drop_all at the top only keeps the demo repeatable. Remove it in a real app or you will lose your data on every start.

### 5.2 A slightly bigger example

An in-memory database used for fast isolated API tests. dependency_overrides replaces the real get_db with one that uses the test engine. StaticPool is what makes this work because FastAPI's worker thread and the test both see the same single in-memory connection.

```python
from fastapi import FastAPI, Depends
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, Column, Integer, String, select
from sqlalchemy.orm import sessionmaker, declarative_base, Session
from sqlalchemy.pool import StaticPool

Base = declarative_base()

class Note(Base):
    __tablename__ = "notes"
    id = Column(Integer, primary_key=True)
    text = Column(String(200))

app = FastAPI()

def get_db():
    raise RuntimeError("the real database is not used in tests")

@app.post("/notes")
def add_note(text: str, db: Session = Depends(get_db)):
    note = Note(text=text)
    db.add(note)
    db.commit()
    return {"id": note.id, "text": note.text}

@app.get("/notes")
def list_notes(db: Session = Depends(get_db)):
    return [n.text for n in db.scalars(select(Note))]

test_engine = create_engine(
    "sqlite:///:memory:",
    connect_args={"check_same_thread": False},
    poolclass=StaticPool,
)
TestSession = sessionmaker(bind=test_engine)
Base.metadata.create_all(test_engine)

def get_test_db():
    db = TestSession()
    try:
        yield db
    finally:
        db.close()

app.dependency_overrides[get_db] = get_test_db

client = TestClient(app)
print(client.post("/notes", params={"text": "first"}).json())
print(client.get("/notes").json())

```

Output: {'id': 1, 'text': 'first'} then ['first']. Remove poolclass=StaticPool and the same test fails with no such table: notes because the endpoint runs on a different thread and gets its own empty in-memory database.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A common split is SQLite in local development and in the unit test suite with PostgreSQL in staging and production. Teams that do this keep a smaller set of integration tests that run against real PostgreSQL in CI. Those tests catch the differences such as type strictness, foreign key enforcement and PostgreSQL-only SQL that SQLite would let through.

---

## 6. Code Implementation

A file-based engine for development with the two PRAGMAs set on every connection and an in-memory engine for tests that uses StaticPool. The last lines read the settings back to prove they were applied.

```python
from sqlalchemy import create_engine, event
from sqlalchemy.orm import sessionmaker, declarative_base
from sqlalchemy.pool import StaticPool

DATABASE_URL = "sqlite:///./app.db"
engine = create_engine(DATABASE_URL, connect_args={"check_same_thread": False, "timeout": 15})

@event.listens_for(engine, "connect")
def set_sqlite_pragmas(dbapi_connection, connection_record):
    cursor = dbapi_connection.cursor()
    cursor.execute("PRAGMA foreign_keys=ON")
    cursor.execute("PRAGMA journal_mode=WAL")
    cursor.close()

TEST_DATABASE_URL = "sqlite:///:memory:"
test_engine = create_engine(
    TEST_DATABASE_URL,
    connect_args={"check_same_thread": False},
    poolclass=StaticPool,
)

SessionLocal = sessionmaker(bind=engine)
TestSessionLocal = sessionmaker(bind=test_engine)
Base = declarative_base()

with engine.connect() as conn:
    print(conn.exec_driver_sql("PRAGMA journal_mode").scalar())
    print(conn.exec_driver_sql("PRAGMA foreign_keys").scalar())

```

Output: wal then 1. The timeout connect argument raises the busy timeout to 15 seconds so short write bursts wait instead of failing.

---

## 7. Libraries & Ecosystem

- SQLAlchemy which supports SQLite with the same engine, session and query API as every other database.
- Python's built-in sqlite3 module which is the driver SQLAlchemy uses for sqlite:// URLs.
- aiosqlite the async driver used with sqlite+aiosqlite URLs and AsyncSession from the previous topic.
- The sqlite3 command line shell and DB Browser for SQLite for opening and inspecting the database file by hand.
- Litestream an open source tool that streams SQLite changes to object storage such as S3 for continuous backups.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Zero setup with no server to install, configure, secure or patch.
- The whole database is one file that is easy to copy, inspect and ship with an app.
- Queries are in-process function calls so small reads are extremely fast.
- In-memory mode gives very fast isolated test runs with no state left between tests.

### 8.2 Limitations

- Only one writer at a time which becomes a bottleneck under heavy concurrent writes.
- Foreign keys are off by default and column types are loosely enforced so bad data can slip in.
- The file lives on one machine so several app servers cannot share it safely and network file systems are a bad idea.
- Fewer features than PostgreSQL such as no built-in user accounts and limited ALTER TABLE support.

### 8.3 Alternatives to consider

For production traffic with real concurrent writes or more than one app server PostgreSQL in the next topic is the standard choice. Because SQLAlchemy hides most differences moving later is mainly a change of URL plus a data migration.

---

## 9. Best Practices

- Use SQLite freely for local development and automated tests.
- Turn on PRAGMA foreign_keys=ON for every connection and consider WAL mode for apps with concurrent readers.
- Use StaticPool with in-memory databases in tests and override get_db through dependency_overrides.
- Run at least some tests against your real production database because SQLite accepts things PostgreSQL rejects.
- Move to a server database before you expect many concurrent writers or more than one app server.

---

## 10. Real Company Usage

The SQLite project describes it as the most widely deployed database engine in the world. It ships inside every Android and iOS device and inside major web browsers which use it for things like history and bookmarks.

The official FastAPI SQL databases tutorial uses SQLite through SQLModel so that readers can follow along without installing a database server.

The sqlite.org website itself runs on SQLite. Small read-heavy sites can do the same while services with heavy concurrent writes move to a server database such as PostgreSQL.

---

## 11. Hands-on Project

This script builds a small library database twice. First as a file with foreign keys switched on. Then as two in-memory databases that differ only in the foreign key PRAGMA so you can see why that setting matters.

```python
from pathlib import Path
from sqlalchemy import create_engine, event, Column, Integer, String, ForeignKey, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import sessionmaker, declarative_base
from sqlalchemy.pool import StaticPool

Base = declarative_base()

class Author(Base):
    __tablename__ = "authors"
    id = Column(Integer, primary_key=True)
    name = Column(String(100), nullable=False)

class Book(Base):
    __tablename__ = "books"
    id = Column(Integer, primary_key=True)
    title = Column(String(200), nullable=False)
    author_id = Column(Integer, ForeignKey("authors.id"), nullable=False)

def make_engine(url, foreign_keys):
    kwargs = {"connect_args": {"check_same_thread": False}}
    if url == "sqlite:///:memory:":
        kwargs["poolclass"] = StaticPool
    engine = create_engine(url, **kwargs)
    if foreign_keys:
        @event.listens_for(engine, "connect")
        def on_connect(dbapi_connection, connection_record):
            dbapi_connection.execute("PRAGMA foreign_keys=ON")
    return engine

def try_orphan_book(engine):
    Base.metadata.create_all(engine)
    Session = sessionmaker(bind=engine)
    with Session() as db:
        db.add(Book(title="Book with no author", author_id=999))
        try:
            db.commit()
            return "saved"
        except IntegrityError:
            db.rollback()
            return "rejected"

Path("library.db").unlink(missing_ok=True)
file_engine = make_engine("sqlite:///./library.db", foreign_keys=True)
Base.metadata.create_all(file_engine)
with sessionmaker(bind=file_engine)() as db:
    db.add(Author(id=1, name="R K Narayan"))
    db.add(Book(title="Malgudi Days", author_id=1))
    db.commit()
    print(db.scalars(select(Book.title)).all())
print("library.db exists:", Path("library.db").exists())

print("memory, foreign keys off:", try_orphan_book(make_engine("sqlite:///:memory:", foreign_keys=False)))
print("memory, foreign keys on:", try_orphan_book(make_engine("sqlite:///:memory:", foreign_keys=True)))

```

Expected output is ['Malgudi Days'] then library.db exists: True. Then memory, foreign keys off: saved because SQLite happily stores a book pointing at an author that does not exist. Last comes memory, foreign keys on: rejected because the PRAGMA makes SQLite raise an IntegrityError. Delete library.db afterwards or keep it and open it with the sqlite3 shell to look inside.

---

## 12. Production Tips & Debugging

- database is locked means a writer waited past the busy timeout. Keep transactions short, raise the timeout connect argument and enable WAL mode. If it still happens often your write load has outgrown SQLite.
- no such table in tests with sqlite:///:memory: usually means a second connection saw a fresh empty database. Add poolclass=StaticPool.
- If deleted parents leave child rows behind check that PRAGMA foreign_keys=ON runs on every connection.
- Back up a live database with the sqlite3 .backup command or VACUUM INTO rather than copying the file while writes are happening.

> **Common mistake**
> 
> Deploying SQLite behind several app server instances or containers that each mount the same file over a network share. File locking over network file systems is unreliable so this leads to locking errors and can corrupt the database. One machine with one database file is the rule.

---

## 13. Summary

SQLite is a zero-setup file-based SQL database that is excellent for development, tests and small applications but limited to one writer at a time.

- Set check_same_thread to False for FastAPI and use StaticPool for in-memory test databases.
- Foreign keys need PRAGMA foreign_keys=ON and WAL mode helps readers and a writer work together.
- It struggles with many concurrent writers and cannot be shared safely across several servers.
- The next topic covers PostgreSQL the most common choice for production FastAPI deployments.

