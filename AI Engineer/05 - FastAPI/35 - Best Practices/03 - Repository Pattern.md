# Repository Pattern

*AI Engineer › FastAPI › Best Practices* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/repository-pattern

The previous topic split each feature into a router and a service and a data access layer. The Repository Pattern gives that data access layer a formal shape. You write an interface that lists the data operations the service needs. The service depends on that interface and not on SQLAlchemy directly.

Because the service only knows the interface you can plug in different implementations. Production uses a SQL repository. Unit tests use a fake repository that keeps data in a Python dict. The business rules run the same way against both.

![A service layer depending on a repository interface that talks to the actual database](../images/repository-pattern/1786062194923-538469017.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a job portal in Gurugram had four hundred service tests. Every test created tables in PostgreSQL and the suite took twelve minutes. Developers stopped running it before pushing. The team put a UserRepository and a JobRepository interface in front of SQLAlchemy and wrote in memory fakes. Most service tests moved to the fakes and the suite dropped to under a minute. A smaller set of integration tests still ran against a real database.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A service that calls SQLAlchemy directly can only be tested with a database. Tests become slow and flaky and developers write fewer of them. The service is also tied to one storage choice. Moving a table to another store or adding a cache means editing business logic.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> The repository pattern puts a clear contract between business rules and storage. The service asks for what it needs such as get_by_username and add. How that happens is the repository's job. That makes the service fast to test and keeps SQL in one place.

---

## 2. Core Concepts

### 2.1 A repository interface

The interface is a class that lists methods without implementing them. In Python you can write it with abc.ABC and abstractmethod. Any class that inherits from it must implement every abstract method or Python refuses to create an instance. A typing.Protocol is a lighter option that checks the shape with a type checker instead of inheritance.

### 2.2 A concrete SQL implementation

The SQL repository implements the interface with SQLAlchemy. It receives a Session and runs select and add and get calls. It also converts database rows into simple domain objects such as a User dataclass. That way the service never handles SQLAlchemy objects and both implementations return the same type.

### 2.3 A fake implementation for testing

The fake repository implements the same interface with a dict. It is not a mock that records calls. It is a small working store with real behaviour so tests check outcomes like the user now exists. Keep it simple so it is obviously correct.

### 2.4 Repository pattern versus plain CRUD functions

The CRUD functions from the Database module work well for many apps and are the right default. A repository adds an interface and a second implementation to maintain. It pays off when you have many service tests or more than one storage backend or a plan to change storage later.

| Approach | Best fit | Cost |
|---|---|---|
| Plain CRUD functions | Small and medium apps with simple rules | Service tests need a database |
| Repository pattern | Many service tests or more than one backend | One interface and one fake to maintain |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow applying the repository pattern**
> 
> - List the data operations a service really uses such as get_by_username and add.
> - Write an abstract UserRepository with only those methods.
> - Implement SQLUserRepository with SQLAlchemy and return domain objects.
> - Implement FakeUserRepository with a dict.
> - Make service functions accept a UserRepository.
> - In FastAPI provide the SQL repository through a dependency and swap in the fake with dependency_overrides in tests.

![The service depending on the interface a SQL repository or a fake one for tests swappable without touching the service](../images/repository-pattern/1786062196924-65438476.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The router asks FastAPI for a repository through Depends. The dependency builds a SQLUserRepository around the request's Session. The service receives the repository and calls its methods. In tests app.dependency_overrides replaces that dependency with a function that returns the fake. No router or service code changes.

![Plain CRUD functions being simple and working well the repository pattern formalizing swappable data access](../images/repository-pattern/1786062198757-359181614.png)

Who commits the transaction is a design choice. In this lesson the SQL repository commits inside add to keep things simple. In larger apps a unit of work object or the get_db dependency commits once at the end of the request. That way several repository calls succeed or fail together.

---

## 5. Examples

### 5.1 A simple example

A typing.Protocol describes the interface without inheritance. Any class with matching methods fits. Type checkers such as mypy and Pyright check it.

```python
from typing import Protocol


class OrderRepository(Protocol):
    def add(self, item: str, quantity: int) -> int: ...
    def count(self) -> int: ...


class InMemoryOrderRepository:
    def __init__(self) -> None:
        self.orders: list[tuple[str, int]] = []

    def add(self, item: str, quantity: int) -> int:
        self.orders.append((item, quantity))
        return len(self.orders)

    def count(self) -> int:
        return len(self.orders)


def place_order(repo: OrderRepository, item: str, quantity: int) -> int:
    if quantity < 1:
        raise ValueError("quantity must be at least 1")
    return repo.add(item, quantity)


repo = InMemoryOrderRepository()
print(place_order(repo, "chai", 2), repo.count())
```

Output:

```text
1 1
```

### 5.2 A slightly bigger example

This endpoint gets its repository through a dependency. The test replaces it with the fake from section 6 using dependency_overrides. Save section 6 as users.py next to this file.

```python
from fastapi import Depends, FastAPI, HTTPException
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import Session

from users import Base, FakeUserRepository, SQLUserRepository, UserRepository, UsernameTaken, register_user

engine = create_engine("sqlite:///./app.db")
Base.metadata.create_all(engine)
app = FastAPI()


def get_user_repo():
    with Session(engine) as db:
        yield SQLUserRepository(db)


@app.post("/users", status_code=201)
def create_user(username: str, repo: UserRepository = Depends(get_user_repo)):
    try:
        user = register_user(repo, username)
    except UsernameTaken:
        raise HTTPException(status_code=409, detail="Username already taken")
    return {"id": user.id, "username": user.username}


fake = FakeUserRepository()
app.dependency_overrides[get_user_repo] = lambda: fake
client = TestClient(app)
print(client.post("/users", params={"username": "Arjun"}).json())
print(client.post("/users", params={"username": "arjun"}).status_code)
print(len(fake.users))
```

Output:

```text
{'id': 1, 'username': 'arjun'}
409
1
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> The book Architecture Patterns with Python by Harry Percival and Bob Gregory builds a real allocation service around a repository and a fake repository. It shows the same split used here with SQLAlchemy in production and a set based fake in tests. It is free to read online at cosmicpython.com and is a good next step after this topic.

---

## 6. Code Implementation

Here is a complete users.py with the interface and both implementations and a service function. Both repositories return the same User dataclass.

```python
from abc import ABC, abstractmethod
from dataclasses import dataclass

from sqlalchemy import select
from sqlalchemy.orm import DeclarativeBase, Mapped, Session, mapped_column


@dataclass
class User:
    id: int
    username: str


class UserRepository(ABC):
    @abstractmethod
    def get_by_username(self, username: str) -> User | None: ...

    @abstractmethod
    def add(self, username: str) -> User: ...


class Base(DeclarativeBase):
    pass


class UserRow(Base):
    __tablename__ = "users"
    id: Mapped[int] = mapped_column(primary_key=True)
    username: Mapped[str] = mapped_column(unique=True)


class SQLUserRepository(UserRepository):
    def __init__(self, db: Session):
        self.db = db

    def get_by_username(self, username: str) -> User | None:
        row = self.db.scalar(select(UserRow).where(UserRow.username == username))
        return User(row.id, row.username) if row else None

    def add(self, username: str) -> User:
        row = UserRow(username=username)
        self.db.add(row)
        self.db.commit()
        return User(row.id, row.username)


class FakeUserRepository(UserRepository):
    def __init__(self):
        self.users: dict[int, User] = {}

    def get_by_username(self, username: str) -> User | None:
        return next((u for u in self.users.values() if u.username == username), None)

    def add(self, username: str) -> User:
        user = User(len(self.users) + 1, username)
        self.users[user.id] = user
        return user


class UsernameTaken(Exception):
    pass


def register_user(repo: UserRepository, username: str) -> User:
    username = username.strip().lower()
    if repo.get_by_username(username):
        raise UsernameTaken(username)
    return repo.add(username)
```

register_user is the service. It cleans the username and checks for duplicates. It has no idea whether data lives in SQLite or PostgreSQL or a dict.

---

## 7. Libraries & Ecosystem

- The abc module for ABC and abstractmethod and typing.Protocol for structural interfaces.
- SQLAlchemy 2 for the SQL implementation using select and Session.
- FastAPI Depends and app.dependency_overrides to swap implementations in tests.
- Pytest from the Testing module to run the same test against both repositories.
- Architecture Patterns with Python at cosmicpython.com for repository and unit of work in depth.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Service tests run in milliseconds against the fake with no database.
- All SQL for one entity sits in one class so queries are easy to find and tune.
- Storage can change behind the interface without touching business rules.
- The interface documents exactly which data operations a service needs.

### 8.2 Limitations

- More code than plain CRUD functions. Every new query needs an interface method and two implementations.
- A fake can drift from real database behaviour. A unique constraint or case sensitive match may behave differently.
- Generic repositories with dozens of methods hide the real needs of each service and become hard to maintain.
- Overkill for a small app with few rules.

### 8.3 Alternatives to consider

For most small and medium apps the CRUD functions from the Database module are simpler and enough. You can also test against a real SQLite or PostgreSQL test database as shown in the Integration Testing topic. Choose the repository pattern when test speed or storage flexibility clearly matters.

---

## 9. Best Practices

- Add only the methods your services use. Avoid a generic repository with every possible query.
- Return domain objects from both implementations so the service sees one type.
- Run one shared test suite against both the fake and the real repository to catch drift.
- Keep a smaller set of integration tests against a real database.
- Wire the repository through Depends so tests can swap it with dependency_overrides.

---

## 10. Real Company Usage

The repository pattern comes from Martin Fowler's Patterns of Enterprise Application Architecture and Eric Evans' Domain Driven Design. It is a standard part of Spring Data in Java and Entity Framework based apps in .NET.

In Python it is less universal. Many FastAPI codebases call SQLAlchemy from services directly. Teams that follow domain driven design or have large test suites tend to adopt repositories as described in Architecture Patterns with Python.

---

## 11. Hands-on Project

Prove that the same service rules hold for both repositories. Save section 6 as users.py and this file as test_users.py next to it.

```python
from sqlalchemy import create_engine
from sqlalchemy.orm import Session

from users import Base, FakeUserRepository, SQLUserRepository, UsernameTaken, register_user


def check_register_rules(repo):
    user = register_user(repo, "  Priya ")
    assert user.username == "priya"
    try:
        register_user(repo, "PRIYA")
    except UsernameTaken:
        pass
    else:
        raise AssertionError("duplicate username was accepted")


def test_with_fake_repo():
    check_register_rules(FakeUserRepository())


def test_with_sql_repo():
    engine = create_engine("sqlite://")
    Base.metadata.create_all(engine)
    with Session(engine) as db:
        check_register_rules(SQLUserRepository(db))


if __name__ == "__main__":
    test_with_fake_repo()
    test_with_sql_repo()
    print("both repositories pass")
```

Run it with pytest or with python test_users.py. The script prints both repositories pass. Now add a get_by_id method to the interface and notice that Python will not create either repository until you implement it in both.

---

## 12. Production Tips & Debugging

- A TypeError saying you cannot instantiate an abstract class means an implementation is missing a method from the interface.
- If service tests pass but production fails compare the fake with the real repository. Case sensitivity and unique constraints are common gaps.
- If the service receives SQLAlchemy objects from one repository and dicts from the other the interface is leaking. Return the same domain type from both.
- If a slow test suite is mostly database setup move service tests to the fake.

> **Common mistake**
> 
> Adding the repository pattern to a small app by default. You end up with an interface and two implementations for every table and almost no business rules to protect. Start with CRUD functions and introduce repositories when tests or storage needs ask for them.

---

## 13. Summary

The repository pattern puts an interface between the service and the database. Production uses a SQL repository and tests use a fast fake with the same methods.

- Keep interfaces small and return domain objects.
- Swap implementations with FastAPI dependency_overrides.
- Run the same tests against both implementations to catch drift.
- The next topic covers the Service Layer in depth which is where these repositories are used.

