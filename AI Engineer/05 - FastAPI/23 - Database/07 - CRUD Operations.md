# CRUD Operations

*AI Engineer › FastAPI › Database* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/crud-operations

This last topic of the module ties everything together. Create and Read and Update and Delete are the four basic operations every database backed application needs and together they are called CRUD.

Putting these operations in their own functions separate from the endpoints keeps database logic reusable and easy to test. The endpoint deals with HTTP such as status codes and error responses and the CRUD function deals only with data.

![Create Read Update Delete the four core data operations](../images/crud-operations/1786059179296-465898997.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team had database queries written directly inside every endpoint. When a background job needed the same user lookup they had to copy the query and the two copies slowly drifted apart. Moving the logic into a crud module let both the endpoint and the background job call the same tested function.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Database logic repeated inside endpoint functions is hard to reuse from background jobs or scripts and hard to test without sending full HTTP requests. Fixing a bug means finding and fixing every copy.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Separate functions for create and read and update and delete keep database logic reusable and testable and keep endpoints short. Each layer does one job.

---

## 2. Core Concepts

### 2.1 Create

Validate the incoming data with a Pydantic model such as UserCreate and then add a new row and commit. If a unique column such as username already exists the database raises IntegrityError which the endpoint turns into a 409 Conflict.

### 2.2 Read

Read one record by primary key with session.get or many records with a select statement. List endpoints should always take a limit and an offset so one request can never load the whole table.

### 2.3 Update

Load the record first and return None if it does not exist. For partial updates use model_dump(exclude_unset=True) so only the fields the client actually sent are changed and the rest stay as they were.

### 2.4 Delete

Load the record first and report whether it existed. Decide on purpose between a hard delete that removes the row and a soft delete that sets a flag such as is_deleted so the data can be restored or audited later.

| Operation | HTTP Method | Typical success status |
|---|---|---|
| Create | POST | 201 Created |
| Read | GET | 200 OK |
| Update | PUT for a full replace or PATCH for a partial change | 200 OK |
| Delete | DELETE | 204 No Content |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow organizing CRUD operations**
> 
> - Write one function for each operation that takes a session and the data it needs.
> - Keep these functions free of HTTP concerns and return the object or None or True or False.
> - Call them from endpoints and turn None or False into a 404 there.
> - Reuse the same functions from background jobs and tests without any HTTP request.

![POST GET PUT/PATCH and DELETE each mapping to Create Read Update or Delete](../images/crud-operations/1786059181270-534897268.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The endpoint receives the request and the session through Depends. It calls a CRUD function that talks to the database and returns plain data. The endpoint then decides the status code and the response.

![An endpoint calling a CRUD function that handles the actual database interaction](../images/crud-operations/1786059182992-726632151.png)

---

## 5. Examples

### 5.1 A simple example

Calling create_user and get_user directly with a session and no web server at all. Save the section 6 code as crud.py next to this file.

```python
from crud import Base, UserCreate, create_user, get_user
from sqlalchemy import create_engine
from sqlalchemy.orm import Session

engine = create_engine("sqlite:///:memory:")
Base.metadata.create_all(engine)

with Session(engine) as db:
    asha = create_user(db, UserCreate(username="asha", city="Pune"))
    print(asha.id, asha.username, asha.city)
    found = get_user(db, asha.id)
    print(found is asha, get_user(db, 99))
```

Output:

```text
1 asha Pune
True None
```

get_user returns the same object that is already in the session and returns None for an id that does not exist. The function never decides what None means for HTTP.

### 5.2 A slightly bigger example

A partial update that changes only the city and a delete that reports whether anything was removed. This also uses crud.py from section 6.

```python
from crud import Base, UserCreate, UserUpdate, create_user, update_user, delete_user
from sqlalchemy import create_engine
from sqlalchemy.orm import Session

engine = create_engine("sqlite:///:memory:")
Base.metadata.create_all(engine)

with Session(engine) as db:
    user = create_user(db, UserCreate(username="ravi", city="Indore"))
    update_user(db, user.id, UserUpdate(city="Bhopal"))
    print(user.username, user.city)
    print(update_user(db, 42, UserUpdate(city="Delhi")))
    print(delete_user(db, user.id), delete_user(db, user.id))
```

Output:

```text
ravi Bhopal
None
True False
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team gave every resource in their app its own crud.py module following the modular project structure from the Routers module. A new engineer could find the database logic for any resource in seconds and the same functions served the API and the nightly jobs and the tests.

---

## 6. Code Implementation

A crud.py module with all four operations for a User model in SQLAlchemy 2.0 style. The functions return the object or None or a boolean and never raise HTTP errors so they can be reused anywhere.

```python
from sqlalchemy import select, String
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column, Session
from pydantic import BaseModel

class Base(DeclarativeBase):
    pass

class User(Base):
    __tablename__ = "users"
    id: Mapped[int] = mapped_column(primary_key=True)
    username: Mapped[str] = mapped_column(String(50), unique=True)
    city: Mapped[str | None] = mapped_column(String(50))

class UserCreate(BaseModel):
    username: str
    city: str | None = None

class UserUpdate(BaseModel):
    username: str | None = None
    city: str | None = None

def create_user(db: Session, data: UserCreate) -> User:
    user = User(**data.model_dump())
    db.add(user)
    db.commit()
    db.refresh(user)
    return user

def get_user(db: Session, user_id: int) -> User | None:
    return db.get(User, user_id)

def list_users(db: Session, skip: int = 0, limit: int = 20) -> list[User]:
    stmt = select(User).order_by(User.id).offset(skip).limit(limit)
    return list(db.scalars(stmt))

def update_user(db: Session, user_id: int, data: UserUpdate) -> User | None:
    user = db.get(User, user_id)
    if user is None:
        return None
    for field, value in data.model_dump(exclude_unset=True).items():
        setattr(user, field, value)
    db.commit()
    db.refresh(user)
    return user

def delete_user(db: Session, user_id: int) -> bool:
    user = db.get(User, user_id)
    if user is None:
        return False
    db.delete(user)
    db.commit()
    return True
```

---

## 7. Libraries & Ecosystem

- SQLAlchemy which provides the session and select statements every CRUD function relies on.
- Pydantic models such as UserCreate and UserUpdate which validate input before it reaches a create or update function.
- FastAPI Depends which injects the session into endpoints that then pass it to CRUD functions.
- SQLModel and FastAPI CRUD generators which can reduce boilerplate once the pattern is clear.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps database logic reusable across endpoints and background jobs and tests.
- Separates HTTP concerns from data logic so each layer has one job.
- Makes testing database logic fast because no HTTP request is needed.

### 8.2 Limitations

- Adds a little structure and indirection compared to writing logic inside endpoints.
- For a very small app this separation can feel like extra work.
- Every update and delete still needs an existence check and it is easy to forget one.

### 8.3 Alternatives to consider

For a small app with only a few endpoints keeping the queries inside the endpoints is simpler. The CRUD layer earns its place as the app grows. The Best Practices module later builds on this with the repository pattern and a service layer.

---

## 9. Best Practices

- Keep CRUD functions free of HTTP concerns. Return data or None and let the endpoint raise HTTPException.
- Check that a record exists before an update or delete and return a clear 404 when it does not.
- Use model_dump(exclude_unset=True) for PATCH so missing fields are not overwritten with None.
- Always limit list queries.
- Reuse the same CRUD functions across endpoints and background jobs and tests.

---

## 10. Real Company Usage

The FastAPI full stack template from the FastAPI team keeps its database operations in a separate crud module that the API routes call.

Background jobs commonly reuse the same CRUD functions the endpoints use so the logic lives in one place.

Test suites often call CRUD functions directly against a test database which is faster and more focused than going through HTTP.

---

## 11. Hands-on Project

Here is a complete app with all five endpoints built on crud.py from section 6. Save that code as crud.py in the same folder and run this file. It uses a temporary SQLite database. TestClient lets a plain Python script call the app without starting a server. The Testing module covers it in depth later.

```python
import tempfile
from pathlib import Path
from fastapi import Depends, FastAPI, HTTPException
from fastapi.testclient import TestClient
from pydantic import BaseModel, ConfigDict
from sqlalchemy import create_engine
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session, sessionmaker

import crud
from crud import Base, UserCreate, UserUpdate

DB_PATH = Path(tempfile.mkdtemp()) / "crud_app.db"
engine = create_engine(f"sqlite:///{DB_PATH}", connect_args={"check_same_thread": False})
SessionLocal = sessionmaker(bind=engine)
Base.metadata.create_all(bind=engine)

class UserOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    username: str
    city: str | None

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

app = FastAPI()

@app.post("/users", response_model=UserOut, status_code=201)
def create_user(data: UserCreate, db: Session = Depends(get_db)):
    try:
        return crud.create_user(db, data)
    except IntegrityError:
        db.rollback()
        raise HTTPException(status_code=409, detail="Username already taken")

@app.get("/users", response_model=list[UserOut])
def list_users(skip: int = 0, limit: int = 20, db: Session = Depends(get_db)):
    return crud.list_users(db, skip, limit)

@app.get("/users/{user_id}", response_model=UserOut)
def get_user(user_id: int, db: Session = Depends(get_db)):
    user = crud.get_user(db, user_id)
    if user is None:
        raise HTTPException(status_code=404, detail="User not found")
    return user

@app.patch("/users/{user_id}", response_model=UserOut)
def update_user(user_id: int, data: UserUpdate, db: Session = Depends(get_db)):
    user = crud.update_user(db, user_id, data)
    if user is None:
        raise HTTPException(status_code=404, detail="User not found")
    return user

@app.delete("/users/{user_id}", status_code=204)
def delete_user(user_id: int, db: Session = Depends(get_db)):
    if not crud.delete_user(db, user_id):
        raise HTTPException(status_code=404, detail="User not found")

if __name__ == "__main__":
    client = TestClient(app)
    print(client.post("/users", json={"username": "asha", "city": "Pune"}).json())
    print(client.post("/users", json={"username": "ravi"}).json())
    print(client.post("/users", json={"username": "asha"}).status_code)
    print(client.patch("/users/2", json={"city": "Indore"}).json())
    print(client.get("/users").json())
    print(client.delete("/users/1").status_code)
    print(client.get("/users/1").json())
```

Run the file and you should see this output:

```text
{'id': 1, 'username': 'asha', 'city': 'Pune'}
{'id': 2, 'username': 'ravi', 'city': None}
409
{'id': 2, 'username': 'ravi', 'city': 'Indore'}
[{'id': 1, 'username': 'asha', 'city': 'Pune'}, {'id': 2, 'username': 'ravi', 'city': 'Indore'}]
204
{'detail': 'User not found'}
```

The duplicate username returns 409 and the PATCH changes only the city. After the delete the same id returns 404. Every endpoint is only a few lines because the real work happens in crud.py.

---

## 12. Production Tips & Debugging

- If the same query appears in an endpoint and a background job move it into a shared CRUD function.
- Check existence before update or delete so the client gets a clear 404 and not a 500.
- Catch IntegrityError on create and update and return 409 for duplicates.
- Test CRUD functions directly against a test database and not only through full HTTP requests.

> **Common mistake**
> 
> Raising HTTPException inside CRUD functions. It looks convenient but ties the data layer to HTTP so a background job calling the same function gets a web error it cannot use. Return None or False and let the endpoint decide the response.

---

## 13. Summary

Well organised Create and Read and Update and Delete functions keep database logic reusable and testable and separate from endpoint code.

- Check existence before an update or delete and handle duplicates with a 409.
- Reuse the same CRUD functions across endpoints and background jobs and tests.
- This completes Module 23. The next module covers Relationships which models connections between database tables.

