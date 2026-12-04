# SQLAlchemy

*AI Engineer › FastAPI › Database* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/sqlalchemy

This module moves from in-memory lists to real persistent storage. SQLAlchemy is the most widely used Python ORM. An ORM or Object Relational Mapper lets you work with database tables through Python classes instead of writing raw SQL strings by hand.

The yield-based dependency from the Dependency Injection module is exactly how a database session is opened and closed for each request in FastAPI. This lesson uses the SQLAlchemy 2.0 style with typed Mapped columns and select statements which is what current SQLAlchemy versions recommend.

![A Python class becoming a SQLAlchemy model mapping to a real database table](../images/sqlalchemy/1786058856786-498158343.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team writing raw SQL strings found one endpoint that built a query by pasting user input straight into the string. That opened a SQL injection hole. Moving to SQLAlchemy queries which send values as bound parameters closed that whole class of bug across the app and not just in the one endpoint that had been caught.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Raw SQL strings spread across an application are hard to maintain and one careless string concatenation is enough to allow SQL injection. Mapping rows to Python objects by hand is also repetitive code that breaks whenever a column changes.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> SQLAlchemy lets you define tables as Python classes and query them with Python expressions. It builds the SQL for you and always sends user values as parameters so they are never treated as SQL code.

---

## 2. Core Concepts

### 2.1 Models as Python classes

A model is a class that inherits from a DeclarativeBase. The __tablename__ attribute names the table and each attribute declared with Mapped and mapped_column becomes a column. The Python type in Mapped such as int or str decides the column type and whether it can be null.

### 2.2 The engine and session

The engine holds the connection details and a pool of database connections. You create one engine for the whole app. A session is one unit of work: you add and change objects in it and commit to save them all in one transaction. sessionmaker is a factory that creates sessions bound to the engine.

### 2.3 Session as a yield dependency

A get_db function with yield opens a session before the endpoint runs and closes it in finally after the response even if the endpoint raised an error. Endpoints receive it through Depends so they never manage the session lifecycle themselves.

### 2.4 Querying with Python not SQL strings

In SQLAlchemy 2.0 you build a query with select(User).where(User.username == name) and run it with session.scalars or session.execute. The value of name is sent separately as a bound parameter. The older session.query style still works but is now called the legacy API.

### 2.5 Returning ORM objects from FastAPI

A Pydantic response model with from_attributes=True reads fields straight from a SQLAlchemy object. Declaring it as response_model documents the output in the API docs and makes sure only the listed fields are returned so a column like password_hash never leaks by accident.

| Approach | Safety |
|---|---|
| Raw SQL string concatenation | User input becomes part of the SQL so injection is possible |
| SQLAlchemy select statements | Values are sent as bound parameters automatically |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using SQLAlchemy**
> 
> - Define a model class that maps to a database table.
> - Create one engine for the app and a sessionmaker bound to it.
> - Use a get_db yield dependency to open and close a session per request.
> - Query with select and save with add and commit inside that session.

![A session opened a query or write happening the session closed reliably via a yield dependency](../images/sqlalchemy/1786058860890-719773343.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The endpoint gets a session from get_db and runs a select statement. SQLAlchemy turns it into SQL with bound parameters and sends it to the database through a pooled connection. Rows come back as model objects which the response model turns into JSON.

![Raw SQL strings being manual and error prone the SQLAlchemy ORM using Python objects and real query building](../images/sqlalchemy/1786058858879-671857603.png)

---

## 5. Examples

### 5.1 A simple example

A model and an in-memory SQLite database with two rows added and read back. This runs as is.

```python
from sqlalchemy import create_engine, select, String
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column, Session

class Base(DeclarativeBase):
    pass

class User(Base):
    __tablename__ = "users"
    id: Mapped[int] = mapped_column(primary_key=True)
    username: Mapped[str] = mapped_column(String(50), unique=True)

engine = create_engine("sqlite:///:memory:")
Base.metadata.create_all(engine)

with Session(engine) as session:
    session.add_all([User(username="asha"), User(username="vikram")])
    session.commit()
    for user in session.scalars(select(User).order_by(User.username)):
        print(user.id, user.username)
```

Output:

```text
1 asha
2 vikram
```

### 5.2 A slightly bigger example

Printing a select statement shows how SQLAlchemy keeps user input out of the SQL. Even a classic injection string ends up as a plain parameter value.

```python
from sqlalchemy import select, String
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column

class Base(DeclarativeBase):
    pass

class User(Base):
    __tablename__ = "users"
    id: Mapped[int] = mapped_column(primary_key=True)
    username: Mapped[str] = mapped_column(String(50))

user_input = "x' OR '1'='1"
stmt = select(User).where(User.username == user_input)
print(stmt)
print(stmt.compile().params)
```

Output:

```text
SELECT users.id, users.username 
FROM users 
WHERE users.username = :username_1
{'username_1': "x' OR '1'='1"}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team moving a legacy app off raw SQL strings scattered across dozens of files switched to SQLAlchemy models. This removed a whole category of injection risk and gave them reusable Python classes for their core entities such as User and Order that the rest of the codebase could share.

---

## 6. Code Implementation

A SQLAlchemy 2.0 model with an engine and a get_db dependency used in an endpoint. The response model reads the ORM objects with from_attributes.

```python
from sqlalchemy import create_engine, select, String
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column, sessionmaker, Session
from fastapi import FastAPI, Depends
from pydantic import BaseModel, ConfigDict

DATABASE_URL = "sqlite:///./app.db"
engine = create_engine(DATABASE_URL, connect_args={"check_same_thread": False})
SessionLocal = sessionmaker(bind=engine)

class Base(DeclarativeBase):
    pass

class User(Base):
    __tablename__ = "users"
    id: Mapped[int] = mapped_column(primary_key=True)
    username: Mapped[str] = mapped_column(String(50), unique=True, index=True)

Base.metadata.create_all(bind=engine)

class UserOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    username: str

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

app = FastAPI()

@app.get("/users", response_model=list[UserOut])
def list_users(db: Session = Depends(get_db)):
    return db.scalars(select(User).order_by(User.id)).all()
```

check_same_thread=False is needed only for SQLite because FastAPI may run a sync endpoint in a different thread from the one that opened the connection. Other databases do not take this argument.

---

## 7. Libraries & Ecosystem

- SQLAlchemy the widely used Python ORM that this whole module builds on.
- Database drivers such as psycopg for PostgreSQL and pymysql for MySQL which SQLAlchemy uses underneath.
- Alembic for schema migrations which is covered in the Database Migration module.
- SQLModel a library by the FastAPI author that combines SQLAlchemy models and Pydantic models in one class.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Removes a whole category of SQL injection risk because values are always sent as parameters.
- Represents rows as reusable Python objects across the application.
- Works across SQLite and PostgreSQL and MySQL with mostly the same code.

### 8.2 Limitations

- Has a learning curve for someone who already knows SQL well.
- Very complex or heavily tuned queries sometimes still need hand written SQL through text() with bound parameters.
- The ORM can hide the generated SQL so slow queries such as the N plus one pattern are less obvious until you turn on logging.

### 8.3 Alternatives to consider

For small apps or teams fluent in SQL a lighter option such as the SQLAlchemy Core layer or a plain driver with parameterised queries is a valid choice.

---

## 9. Best Practices

- Use the yield dependency pattern for sessions so every session is closed.
- Prefer select statements over raw SQL strings and never build SQL by joining user input.
- Use a response model so only the intended fields are returned.
- Keep models in one place such as a models.py file as the app grows.

---

## 10. Real Company Usage

SQLAlchemy is the ORM used in the official FastAPI SQL database tutorial and in most FastAPI project templates.

Teams moving away from raw SQL usually cite safety and maintainability as the main reasons.

Larger apps pair SQLAlchemy with Alembic for migrations which is the standard workflow you will meet in Module 25.

---

## 11. Hands-on Project

Here is a self contained app with a create endpoint and a list endpoint on a temporary SQLite file. Creating a duplicate username returns 409 because the unique constraint raises IntegrityError. TestClient lets a plain Python script call the app without starting a server. The Testing module covers it in depth later.

```python
import tempfile
from pathlib import Path
from sqlalchemy import create_engine, select, String
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column, sessionmaker, Session
from fastapi import FastAPI, Depends, HTTPException
from fastapi.testclient import TestClient
from pydantic import BaseModel, ConfigDict

DB_PATH = Path(tempfile.mkdtemp()) / "app.db"
engine = create_engine(f"sqlite:///{DB_PATH}", connect_args={"check_same_thread": False})
SessionLocal = sessionmaker(bind=engine)

class Base(DeclarativeBase):
    pass

class User(Base):
    __tablename__ = "users"
    id: Mapped[int] = mapped_column(primary_key=True)
    username: Mapped[str] = mapped_column(String(50), unique=True, index=True)

Base.metadata.create_all(bind=engine)

class UserIn(BaseModel):
    username: str

class UserOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    username: str

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

app = FastAPI()

@app.post("/users", response_model=UserOut, status_code=201)
def create_user(data: UserIn, db: Session = Depends(get_db)):
    user = User(username=data.username)
    db.add(user)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(status_code=409, detail="Username already taken")
    db.refresh(user)
    return user

@app.get("/users", response_model=list[UserOut])
def list_users(db: Session = Depends(get_db)):
    return db.scalars(select(User).order_by(User.id)).all()

if __name__ == "__main__":
    client = TestClient(app)
    print(client.get("/users").json())
    print(client.post("/users", json={"username": "asha"}).json())
    print(client.post("/users", json={"username": "vikram"}).json())
    r = client.post("/users", json={"username": "asha"})
    print(r.status_code, r.json())
    print(client.get("/users").json())
```

Run the file and you should see this output:

```text
[]
{'id': 1, 'username': 'asha'}
{'id': 2, 'username': 'vikram'}
409 {'detail': 'Username already taken'}
[{'id': 1, 'username': 'asha'}, {'id': 2, 'username': 'vikram'}]
```

Then pass echo=True to create_engine and run it again. SQLAlchemy prints every SQL statement it sends which is the quickest way to see what the ORM is doing.

---

## 12. Production Tips & Debugging

- If sessions seem to leak confirm every database access goes through the get_db dependency.
- Pass echo=True to create_engine during development to see the SQL that is generated.
- Never build SQL by joining user input even for a quick fix. Use text() with bound parameters when you need raw SQL.

> **Common mistake**
> 
> Creating a session by hand inside an endpoint without the yield dependency and forgetting to close it. Each request then leaks a connection until the pool runs out and the app hangs.

---

## 13. Summary

SQLAlchemy lets you define tables as Python classes and query them safely without raw SQL strings.

- The yield dependency opens and closes a session for every request.
- Use the 2.0 style with Mapped and mapped_column and select.
- The next topic covers Async SQLAlchemy which applies the async concepts from the earlier module here.

