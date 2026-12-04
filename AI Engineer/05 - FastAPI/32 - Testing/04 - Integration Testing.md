# Integration Testing

*AI Engineer › FastAPI › Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/integration-testing-2

Unit testing from the previous topic checks one piece on its own. Integration testing checks that several real pieces work together. A typical FastAPI integration test sends a request through TestClient to an endpoint that reads and writes a real test database.

It uses TestClient again and adds a dedicated test database plugged in through dependency_overrides. That brings together everything in this module.

![An endpoint plus a real database tested together verifying the full flow](../images/integration-testing-2/1786061207898-538093723.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A Noida team had unit tests for every CRUD function and all of them passed. Yet the create endpoint called get_user instead of create_user after a refactor so nothing was ever saved. No unit test could see that because each function was correct on its own. An integration test that posted a user and then listed users failed at once and pointed at the wiring.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Every piece can be correct in isolation and still be connected wrongly. Wrong dependency wiring and missing commits and mismatched field names and database constraints only show up when the pieces run together.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Integration tests run the real endpoint with the real ORM against a real but disposable database. They catch wiring and persistence bugs that unit tests miss.

---

## 2. Core Concepts

### 2.1 Testing the full flow

The test sends a request through TestClient. The request goes through routing and validation and the get_db dependency into SQLAlchemy and a test database. The test then checks the response and can also query the database to confirm what was stored.

### 2.2 A dedicated test database

Tests must never touch production or shared development data. An in memory SQLite database is quick to create and vanishes when the test ends. For in memory SQLite you must pass poolclass=StaticPool and check_same_thread=False. TestClient runs sync endpoints in a worker thread and without StaticPool each thread gets its own empty in memory database so the endpoint fails with no such table.

### 2.3 Overriding the get_db dependency

app.dependency_overrides is a dictionary on the app. Setting app.dependency_overrides[get_db] = override_get_db makes every endpoint that depends on get_db receive the test session instead. Clear the dictionary after the test so other tests see the normal wiring.

### 2.4 Why you need both unit and integration tests

Unit tests catch logic errors quickly and point at one function. Integration tests catch wiring and database errors but are slower and less precise. A healthy suite has many unit tests and a smaller set of integration tests for each endpoint.

| Test Type | What It Catches |
|---|---|
| Unit test | A bug inside one function such as wrong arithmetic |
| Integration test | A bug in how pieces connect such as a wrong call or a missing commit or a constraint error |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow writing an integration test**
> 
> - Create a test engine for in memory SQLite with StaticPool and create the tables.
> - Write an override_get_db that yields a session from that engine.
> - Register it in app.dependency_overrides.
> - Send real requests with TestClient and assert on the responses.
> - Query the test database directly when the stored state matters.
> - Clear the overrides and drop the engine after each test.

![A unit test covering one isolated function alone an integration test covering several pieces working together](../images/integration-testing-2/1786061209770-323522429.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The override sits between FastAPI and the database. Production requests use get_db and the real database. Test requests use override_get_db and the throwaway database. Endpoint code is the same in both cases.

![A get_db override pointing at a test database real queries isolated from production data](../images/integration-testing-2/1786061211339-571720157.png)

---

## 5. Examples

### 5.1 A simple example

Create a book through POST then read it back through GET. Two requests prove the data was really committed and can be read by a later request with a new session.

```python
from fastapi import Depends, FastAPI, HTTPException
from fastapi.testclient import TestClient
from sqlalchemy import Column, Integer, String, create_engine
from sqlalchemy.orm import Session, declarative_base, sessionmaker
from sqlalchemy.pool import StaticPool

Base = declarative_base()

class Book(Base):
    __tablename__ = "books"
    id = Column(Integer, primary_key=True)
    title = Column(String)

engine = create_engine("sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool)
SessionLocal = sessionmaker(bind=engine)
Base.metadata.create_all(engine)

def get_db():
    with SessionLocal() as db:
        yield db

app = FastAPI()

@app.post("/books", status_code=201)
def add_book(title: str, db: Session = Depends(get_db)):
    book = Book(title=title)
    db.add(book)
    db.commit()
    return {"id": book.id, "title": book.title}

@app.get("/books/{book_id}")
def read_book(book_id: int, db: Session = Depends(get_db)):
    book = db.get(Book, book_id)
    if book is None:
        raise HTTPException(status_code=404, detail="Book not found")
    return {"id": book.id, "title": book.title}

client = TestClient(app)

def test_create_then_read():
    created = client.post("/books", params={"title": "Godan"})
    assert created.status_code == 201
    book_id = created.json()["id"]
    fetched = client.get(f"/books/{book_id}")
    assert fetched.status_code == 200
    assert fetched.json() == {"id": book_id, "title": "Godan"}
```

pytest -q reports 1 passed. If the add_book endpoint forgot db.commit() the GET would return 404 and this test would fail while a unit test on the model would still pass.

### 5.2 A slightly bigger example

A fixture that builds a fresh in memory database for each test so tests can never affect each other. The hands on project below uses exactly this pattern.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> The official FastAPI SQL databases guide shows the same approach. It overrides the session dependency with one bound to a test SQLite engine that uses StaticPool. Larger teams often run the same tests in CI against a PostgreSQL service container so behaviour matches production more closely.

---

## 6. Code Implementation

The original example of this lesson with the pool fixed. It creates a user through the endpoint and then checks the database row directly.

```python
from fastapi import Depends, FastAPI
from fastapi.testclient import TestClient
from sqlalchemy import Column, Integer, String, create_engine
from sqlalchemy.orm import Session, declarative_base, sessionmaker
from sqlalchemy.pool import StaticPool

Base = declarative_base()

class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True)
    username = Column(String, unique=True)

app = FastAPI()

def get_db():
    raise RuntimeError("the real database is not used in tests")

@app.post("/users")
def create_user(username: str, db: Session = Depends(get_db)):
    user = User(username=username)
    db.add(user)
    db.commit()
    db.refresh(user)
    return {"id": user.id, "username": user.username}

test_engine = create_engine(
    "sqlite://",
    connect_args={"check_same_thread": False},
    poolclass=StaticPool,
)
TestSessionLocal = sessionmaker(bind=test_engine)
Base.metadata.create_all(bind=test_engine)

def override_get_db():
    db = TestSessionLocal()
    try:
        yield db
    finally:
        db.close()

app.dependency_overrides[get_db] = override_get_db
client = TestClient(app)

def test_create_user_integration():
    response = client.post("/users", params={"username": "priya"})
    assert response.status_code == 200
    assert response.json() == {"id": 1, "username": "priya"}
    with TestSessionLocal() as db:
        assert db.query(User).filter_by(username="priya").count() == 1
```

pytest -q reports 1 passed. Remove the poolclass=StaticPool line and run again. The test now fails with sqlite3.OperationalError no such table users because the endpoint ran in another thread and got a different empty in memory database.

---

## 7. Libraries & Ecosystem

- app.dependency_overrides which swaps get_db for the test session.
- SQLAlchemy with StaticPool for a shared in memory SQLite test database.
- TestClient from the earlier topic which sends the real requests.
- pytest fixtures for creating and removing the database for each test.
- Testcontainers for Python or a CI service container when you need a real PostgreSQL in tests.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Catches wiring mistakes and missing commits and constraint errors that unit tests cannot see.
- Runs the real request to database path that production uses.
- Still fast with in memory SQLite. A full test usually takes a few milliseconds.

### 8.2 Limitations

- Slower than unit tests because each one creates tables and runs real queries.
- SQLite is not PostgreSQL. Things like JSONB columns and some locking and type rules behave differently so some bugs only show on the real engine.
- Tests must clean up their data and overrides or they start affecting each other.

### 8.3 Alternatives to consider

For production parity run the integration suite against a real PostgreSQL test database started by Docker or a CI service. Keep SQLite for the quick local loop if your models do not use database specific features.

---

## 9. Best Practices

- Override get_db with a dedicated test database and never point tests at real data.
- Use StaticPool with in memory SQLite and check_same_thread=False.
- Give every test a fresh database through a fixture and clear app.dependency_overrides afterwards.
- Check both the response and the stored rows when the test is about saving data.

---

## 10. Real Company Usage

The FastAPI documentation section on testing a database documents dependency_overrides with a StaticPool SQLite engine as the standard approach.

GitHub Actions and GitLab CI both support service containers so a pipeline can start PostgreSQL next to the test job and run integration tests against it.

Teams commonly require both unit and integration tests to pass before a pull request can be merged.

---

## 11. Hands-on Project

A users API with a unique username rule and its integration tests. Save the first block as app.py and the second as test_app.py in the same folder. The app points at a file database but the tests never touch it.

```python
from fastapi import Depends, FastAPI, HTTPException
from sqlalchemy import String, create_engine
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import DeclarativeBase, Mapped, Session, mapped_column, sessionmaker

class Base(DeclarativeBase):
    pass

class User(Base):
    __tablename__ = "users"
    id: Mapped[int] = mapped_column(primary_key=True)
    username: Mapped[str] = mapped_column(String(50), unique=True)

engine = create_engine("sqlite:///./app.db", connect_args={"check_same_thread": False})
SessionLocal = sessionmaker(bind=engine)

def get_db():
    with SessionLocal() as db:
        yield db

app = FastAPI()

@app.post("/users", status_code=201)
def create_user(username: str, db: Session = Depends(get_db)):
    user = User(username=username)
    db.add(user)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(status_code=409, detail="Username already taken")
    return {"id": user.id, "username": user.username}

@app.get("/users")
def list_users(db: Session = Depends(get_db)):
    return [{"id": u.id, "username": u.username} for u in db.query(User).order_by(User.id)]
```

```python
import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool
from app import Base, User, app, get_db

@pytest.fixture
def session_factory():
    engine = create_engine("sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool)
    Base.metadata.create_all(engine)
    yield sessionmaker(bind=engine)
    engine.dispose()

@pytest.fixture
def client(session_factory):
    def override_get_db():
        with session_factory() as db:
            yield db
    app.dependency_overrides[get_db] = override_get_db
    with TestClient(app) as test_client:
        yield test_client
    app.dependency_overrides.clear()

def test_create_and_list(client):
    assert client.post("/users", params={"username": "priya"}).status_code == 201
    assert client.post("/users", params={"username": "arjun"}).status_code == 201
    assert client.get("/users").json() == [{"id": 1, "username": "priya"}, {"id": 2, "username": "arjun"}]

def test_duplicate_username_returns_409(client, session_factory):
    client.post("/users", params={"username": "priya"})
    response = client.post("/users", params={"username": "priya"})
    assert response.status_code == 409
    with session_factory() as db:
        assert db.query(User).count() == 1

def test_each_test_starts_empty(client):
    assert client.get("/users").json() == []
```

Run pytest -q and confirm 3 passed. test_duplicate_username_returns_409 checks the database constraint and the error handling and the rollback together and then confirms only one row was stored. test_each_test_starts_empty proves the fixture gives every test a clean database. No app.db file appears because the real get_db is never called.

---

## 12. Production Tips & Debugging

- If unit tests pass but an integration test fails the bug is in how the pieces are connected.
- no such table with in memory SQLite almost always means StaticPool is missing.
- If a test passes alone but fails in the full run look for overrides or data left behind by an earlier test.
- Run the suite against PostgreSQL in CI if you use features SQLite does not support.

> **Common mistake**
> 
> Using sqlite:///:memory: in tests without StaticPool. The tables are created on one connection and the endpoint runs on another thread with a different empty database so every request fails with no such table.

---

## 13. Summary

Integration testing checks that real pieces work together by sending requests through TestClient to endpoints backed by a disposable test database.

- dependency_overrides swaps the real get_db for a test session.
- In memory SQLite needs StaticPool and a fresh database per test.
- This completes Module 32. The next module covers Performance which is about measuring and improving application speed.

