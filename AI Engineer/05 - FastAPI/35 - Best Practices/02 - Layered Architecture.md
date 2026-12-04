# Layered Architecture

*AI Engineer › FastAPI › Best Practices* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/layered-architecture

The previous topic decided which folder each feature lives in. Layered Architecture decides how the code inside that folder is split. It separates three jobs. The router handles HTTP. The service applies business rules. The data access layer talks to the database.

You already saw a small version of this in the CRUD Operations topic of the Database module where queries moved into their own functions. This topic turns that habit into a clear rule about which layer may call which. The next two topics then zoom into the data access layer and the service layer one at a time.

![A router layer a service layer and a data access layer each distinct](../images/layered-architecture/1786062139077-968936680.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> An ed tech team in Noida had endpoints that were eighty lines long. Each one parsed the request and checked coupon rules and ran SQL queries and built the response. To test one coupon rule they had to start the whole app and send an HTTP request with a test database. After they split each endpoint into a router function and a service function and a data access function the coupon rules could be tested as plain Python functions. Their slowest tests became their fastest.

### 1.2 The business problem

> 💡 **The business problem**
> 
> When HTTP handling and business rules and SQL live in one function nothing can be reused or tested alone. The same rule gets copied into a second endpoint and the copies drift apart. A change to the database touches code full of business logic and a change to a business rule risks breaking a query.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Layers give each piece of code one reason to change. HTTP details change in the router. Business rules change in the service. Queries change in the data access layer. Each layer can be read and tested on its own which keeps a large FastAPI app manageable.

---

## 2. Core Concepts

### 2.1 The router layer

The router layer deals only with HTTP. It reads the path and query and body through Pydantic models. It calls the service. It turns the result into a response with the right status code. It also turns domain errors from the service into HTTPException. It should not contain business rules or SQL.

### 2.2 The service layer

The service layer holds the business rules. Can this user place this order? What is the total after discount? Is there enough stock? It knows nothing about HTTP. It does not import FastAPI and it raises plain Python exceptions such as InvalidOrder instead of HTTPException. The Service Layer topic later in this module covers it in depth.

### 2.3 The data access layer

The data access layer runs the queries and writes. These are the CRUD functions from the Database module such as save_order and get_order. It knows about SQLAlchemy and tables. It does not decide whether an order is allowed. The next topic turns this layer into a proper repository class.

### 2.4 Dependency direction matters

Calls flow one way. The router calls the service. The service calls the data access layer. A lower layer never imports a higher one. If the data access layer imported the router you would get circular imports and the layers would stop being separate.

| Layer | Responsibility | May import |
|---|---|---|
| Router | HTTP parsing and responses and status codes | FastAPI and the service |
| Service | Business rules and orchestration | The data access layer and plain Python |
| Data access | Database queries and writes | SQLAlchemy and the models |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow applying layered architecture**
> 
> - Find an endpoint that mixes HTTP and rules and queries.
> - Move every query into data access functions that take a Session.
> - Move every business rule into a service function that takes plain values and raises domain exceptions.
> - Shrink the endpoint so it only parses input and calls the service and maps errors to HTTP status codes.
> - Write unit tests for the service and a few TestClient tests for the router.

![Everything crammed into the endpoint function being hard to test or reuse a layered separated design being testable piece by piece](../images/layered-architecture/1786062141138-417358212.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The router depends on the service and the service depends on data access. The database session is created once per request by the get_db dependency from the Dependency Injection module. The router passes it down to the service and the service passes it to data access.

![The router depending on the service that depends on data access a clean dependency direction](../images/layered-architecture/1786062142872-961081433.png)

FastAPI's Depends fits this design well. The router can ask for the session and pass it on. In bigger apps a dependency can build the service object itself so the router just receives a ready service. Either way the rule stays the same. Only the router knows about the HTTP request.

---

## 5. Examples

### 5.1 A simple example

Here is the problem first. This endpoint mixes all three jobs. Testing the minimum total rule needs an HTTP request and a database. The Order model and the OrderIn schema and get_db are the ones defined in the hands-on file in section 11.

```python
from fastapi import Depends, FastAPI, HTTPException
from sqlalchemy.orm import Session

app = FastAPI()


@app.post("/orders")
def create_order(payload: OrderIn, db: Session = Depends(get_db)):
    if payload.total <= 0:
        raise HTTPException(status_code=400, detail="Total must be positive")
    order = Order(user_id=payload.user_id, total=payload.total)
    db.add(order)
    db.commit()
    db.refresh(order)
    return order
```

### 5.2 A slightly bigger example

Once the rule lives in a service function you can test it with nothing but Python. This stock check knows nothing about HTTP or databases.

```python
class OutOfStock(Exception):
    pass


def reserve_stock(stock: dict[str, int], item: str, quantity: int) -> int:
    available = stock.get(item, 0)
    if quantity > available:
        raise OutOfStock(f"Only {available} {item} left")
    stock[item] = available - quantity
    return stock[item]


stock = {"paneer roll": 3}
print(reserve_stock(stock, "paneer roll", 2))
try:
    reserve_stock(stock, "paneer roll", 5)
except OutOfStock as e:
    print("Rejected:", e)
```

Output:

```text
1
Rejected: Only 1 paneer roll left
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Teams that enforce layers often add a check to CI. The import-linter tool lets you declare a layers contract such as router above service above repository. The build then fails if a service module imports FastAPI or a repository imports a router. The rule no longer depends on every reviewer noticing it.

---

## 6. Code Implementation

Here are the three layers for an orders feature split into the files from the Folder Structure topic. The service raises its own exception and the router maps it to a 400 response.

```python
# app/orders/repository.py
from sqlalchemy.orm import Session

from app.orders.models import Order


def save_order(db: Session, user_id: int, total: float) -> Order:
    order = Order(user_id=user_id, total=total)
    db.add(order)
    db.commit()
    db.refresh(order)
    return order
```

```python
# app/orders/service.py
from sqlalchemy.orm import Session

from app.orders import repository


class InvalidOrder(Exception):
    pass


def place_order(db: Session, user_id: int, total: float):
    if total <= 0:
        raise InvalidOrder("Total must be positive")
    return repository.save_order(db, user_id, round(total, 2))
```

```python
# app/orders/router.py
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.orders import service
from app.orders.schemas import OrderIn, OrderOut

router = APIRouter(prefix="/orders", tags=["Orders"])


@router.post("/", response_model=OrderOut, status_code=201)
def create_order(payload: OrderIn, db: Session = Depends(get_db)):
    try:
        return service.place_order(db, payload.user_id, payload.total)
    except service.InvalidOrder as e:
        raise HTTPException(status_code=400, detail=str(e))
```

Notice that service.py never imports FastAPI. The same place_order function can be called from a background job or a command line script.

---

## 7. Libraries & Ecosystem

- FastAPI APIRouter and Depends for the router layer.
- Pydantic models for request and response shapes at the router edge.
- SQLAlchemy for the data access layer as in the Database module.
- Pytest from the Testing module for direct service tests and TestClient for router tests.
- import-linter to enforce the layer order in CI.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Each layer can be tested alone. Service tests need no HTTP and often no database.
- Business rules can be reused from other entry points such as jobs and scripts.
- Changes stay local. A new database index does not touch the router and a new status code does not touch the service.
- New developers learn one pattern and find code faster.

### 8.2 Limitations

- More files and more function calls than a single endpoint.
- For a tiny CRUD endpoint the service can end up as a one line pass through.
- Layers leak over time without review. A quick query in a router is the usual first crack.

### 8.3 Alternatives to consider

For a small app keeping logic in the router is fine. Some teams use only two layers and let the service call SQLAlchemy directly. Larger systems sometimes go further with hexagonal or clean architecture where the core depends only on interfaces. Start with three layers and add more only when you feel the need.

---

## 9. Best Practices

- Keep the router limited to HTTP work.
- Never import FastAPI in the service layer. Raise domain exceptions and map them in the router or in a global exception handler.
- Keep queries in the data access layer only.
- Let calls flow one way from router to service to data access.
- Test the service directly and keep a smaller number of full HTTP tests.

---

## 10. Real Company Usage

This three layer split is the common shape of most large web backends in Python and Java and Go. Spring apps call the layers controller and service and repository. The names differ but the idea is the same.

FastAPI does not force any layout so each team chooses its own. Public codebases such as Netflix Dispatch keep a service module next to the views in each domain which follows the same idea.

---

## 11. Hands-on Project

Here is the whole layered flow in one runnable file. It uses an in memory SQLite database so you can run it anywhere.

```python
from fastapi import APIRouter, Depends, FastAPI, HTTPException
from fastapi.testclient import TestClient
from pydantic import BaseModel, ConfigDict
from sqlalchemy import create_engine
from sqlalchemy.orm import DeclarativeBase, Mapped, Session, mapped_column, sessionmaker
from sqlalchemy.pool import StaticPool

engine = create_engine(
    "sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool
)
SessionLocal = sessionmaker(bind=engine)


class Base(DeclarativeBase):
    pass


class Order(Base):
    __tablename__ = "orders"
    id: Mapped[int] = mapped_column(primary_key=True)
    user_id: Mapped[int]
    total: Mapped[float]


Base.metadata.create_all(engine)


def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


def save_order(db: Session, user_id: int, total: float) -> Order:
    order = Order(user_id=user_id, total=total)
    db.add(order)
    db.commit()
    db.refresh(order)
    return order


class InvalidOrder(Exception):
    pass


def place_order(db: Session, user_id: int, total: float) -> Order:
    if total <= 0:
        raise InvalidOrder("Total must be positive")
    return save_order(db, user_id, round(total, 2))


class OrderIn(BaseModel):
    user_id: int
    total: float


class OrderOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    user_id: int
    total: float


router = APIRouter()


@router.post("/orders", response_model=OrderOut, status_code=201)
def create_order(payload: OrderIn, db: Session = Depends(get_db)):
    try:
        return place_order(db, payload.user_id, payload.total)
    except InvalidOrder as e:
        raise HTTPException(status_code=400, detail=str(e))


app = FastAPI()
app.include_router(router)

client = TestClient(app)
print(client.post("/orders", json={"user_id": 7, "total": 249.5}).json())
print(client.post("/orders", json={"user_id": 7, "total": 0}).json())

with SessionLocal() as db:
    try:
        place_order(db, 7, -10)
    except InvalidOrder as e:
        print("Service test passed:", e)
```

Output:

```text
{'id': 1, 'user_id': 7, 'total': 249.5}
{'detail': 'Total must be positive'}
Service test passed: Total must be positive
```

The last three lines test place_order with no FastAPI app and no HTTP request. Add a second rule such as a maximum total and write a direct service test for it before you touch the router.

---

## 12. Production Tips & Debugging

- If a router function contains db.query or db.add it is time to move that code down a layer.
- If service code imports HTTPException it is coupled to HTTP. Replace it with a domain exception.
- If you see a circular import between layers a lower layer is importing a higher one.
- Review layer boundaries in code review or enforce them with import-linter.

> **Common mistake**
> 
> Raising HTTPException from the service layer. It looks harmless but it ties business rules to HTTP. A background job that calls the same service then receives an HTTP error object that means nothing outside a request.

---

## 13. Summary

Layered architecture splits each feature into a router for HTTP and a service for business rules and a data access layer for queries. Calls flow one way and each layer can be tested alone.

- Keep the router thin and free of business rules and SQL.
- Keep the service free of FastAPI and raise domain exceptions.
- Keep queries in the data access layer.
- The next topic covers the Repository Pattern which turns the data access layer into a swappable class.

