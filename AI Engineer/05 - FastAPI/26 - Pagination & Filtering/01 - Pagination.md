# Pagination

*AI Engineer › FastAPI › Pagination & Filtering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/pagination-2

Every list endpoint in this course so far returned every row at once. That is fine for ten rows and painful for a hundred thousand. Pagination returns one page of results at a time.

This connects to the warning in the Relationships module about loading a large list of related rows. Querying the child table with a page size is exactly the fix that warning pointed to.

![Thousands of rows skip and limit returning one manageable page](../images/pagination-2/1786059758768-753884110.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team in Ahmedabad built a GET /orders endpoint for an admin dashboard. It worked well in testing with fifty sample rows. In production the orders table passed a hundred thousand rows and the endpoint started timing out. It was loading every order and turning all of them into JSON on every call. Adding skip and limit query parameters fixed it the same day. Each request now returned twenty rows.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Returning a whole large table in one response wastes database time and server memory and network bandwidth. It also slows down the browser or mobile app that has to render it. One slow endpoint can also hold database connections that other requests need.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Pagination puts a hard upper bound on how much work one request can do. Response time then stays steady as the table grows.

---

## 2. Core Concepts

### 2.1 skip and limit

skip says how many rows to pass over and limit says how many to return. Together they define one page. Page 3 with 20 rows per page is skip=40 and limit=20. In SQL they become OFFSET and LIMIT.

### 2.2 Applying it at the database level

Pagination must happen in the SQL query. Loading everything with .all() and slicing the Python list still reads every row from the database. Always add a stable order_by as well. SQL does not promise any row order without ORDER BY so the same page could return different rows on two calls. Ordering by the primary key or by another unique column keeps pages stable.

### 2.3 Including total count

Returning the total row count with each page lets a client show page numbers and a Page 3 of 13 label. The count is a second query so it has its own cost on very large tables.

### 2.4 Reasonable default and maximum limits

Give limit a sensible default such as 20 and a hard maximum such as 100. FastAPI Query with ge and le validates both and returns 422 for bad values before your code even runs.

| Parameter | Purpose |
|---|---|
| skip | How many rows to pass over before returning results. Becomes OFFSET in SQL. |
| limit | The maximum number of rows in this page. Becomes LIMIT in SQL. |

### 2.5 Page and size instead of skip and limit

Some APIs expose page and size instead. The server converts them with skip = (page - 1) * size. Both styles produce the same SQL. Pick one and use it on every endpoint so clients do not have to guess.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow adding pagination**
> 
> - Add skip and limit as Query parameters with a default and a hard maximum.
> - Build the query with a stable order_by then offset and limit.
> - Run a separate count query for the total.
> - Return the items with total and skip and limit through a response model.
> - The client moves through pages by changing skip.

![No pagination meaning the entire table loaded at once a real risk](../images/pagination-2/1786059760864-741080092.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A good paginated response carries the items plus everything a client needs to draw page controls. That means the total count and the current skip and limit.

![A paginated response with items total count and page info together](../images/pagination-2/1786059762550-927384563.png)

---

## 5. Examples

### 5.1 A simple example

Paginate a query with offset and limit and an explicit order. Printing the statement shows the SQL that SQLAlchemy sends.

```python
from sqlalchemy import create_engine, Column, Integer, Numeric, select
from sqlalchemy.orm import declarative_base, Session

engine = create_engine("sqlite://")
Base = declarative_base()

class Order(Base):
    __tablename__ = "orders"
    id = Column(Integer, primary_key=True)
    total = Column(Numeric(10, 2), nullable=False)

Base.metadata.create_all(engine)

with Session(engine) as db:
    db.add_all([Order(total=100 + i) for i in range(1, 26)])
    db.commit()

    skip, limit = 10, 5
    stmt = select(Order).order_by(Order.id).offset(skip).limit(limit)
    print(stmt.compile(compile_kwargs={"literal_binds": True}))
    print([o.id for o in db.scalars(stmt)])

# Output:
# SELECT orders.id, orders.total
# FROM orders ORDER BY orders.id
#  LIMIT 5 OFFSET 10
# [11, 12, 13, 14, 15]

```

### 5.2 A slightly bigger example

A response model that adds the number of pages and the current page from total and skip and limit. Pydantic computed fields are included in the JSON output automatically.

```python
import math
from pydantic import BaseModel, computed_field

class Page(BaseModel):
    items: list[dict]
    total: int
    skip: int
    limit: int

    @computed_field
    @property
    def pages(self) -> int:
        return math.ceil(self.total / self.limit)

    @computed_field
    @property
    def current_page(self) -> int:
        return self.skip // self.limit + 1

page = Page(items=[{"id": 41}, {"id": 42}], total=250, skip=40, limit=20)
print(page.model_dump(exclude={"items"}))

# Output:
# {'total': 250, 'skip': 40, 'limit': 20, 'pages': 13, 'current_page': 3}

```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Public APIs publish their page size rules. The GitHub REST API defaults to 30 items per page with a maximum of 100 on most list endpoints and returns links to the next pages in a Link header. Stripe caps limit at 100 and uses a cursor with starting_after instead of an offset. Both caps protect the service from a single huge request.

---

## 6. Code Implementation

A paginated orders endpoint with validated parameters and a stable order and a total count. The response model controls exactly which fields go out.

```python
from decimal import Decimal
from fastapi import FastAPI, Depends, Query
from pydantic import BaseModel, ConfigDict
from sqlalchemy import create_engine, Column, Integer, Numeric, select, func
from sqlalchemy.orm import declarative_base, sessionmaker, Session
from sqlalchemy.pool import StaticPool

engine = create_engine("sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool)
SessionLocal = sessionmaker(bind=engine)
Base = declarative_base()

class Order(Base):
    __tablename__ = "orders"
    id = Column(Integer, primary_key=True)
    total = Column(Numeric(10, 2), nullable=False)

Base.metadata.create_all(engine)

with SessionLocal() as db:
    db.add_all([Order(total=Decimal(100 + i)) for i in range(1, 251)])
    db.commit()

class OrderOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    total: Decimal

class OrderPage(BaseModel):
    items: list[OrderOut]
    total: int
    skip: int
    limit: int

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

app = FastAPI()

@app.get("/orders", response_model=OrderPage)
def list_orders(
    skip: int = Query(default=0, ge=0),
    limit: int = Query(default=20, ge=1, le=100),
    db: Session = Depends(get_db),
):
    total = db.scalar(select(func.count()).select_from(Order))
    stmt = select(Order).order_by(Order.id).offset(skip).limit(limit)
    items = db.scalars(stmt).all()
    return {"items": items, "total": total, "skip": skip, "limit": limit}

```

---

## 7. Libraries & Ecosystem

- SQLAlchemy select() with order_by and offset and limit for paging in SQL.
- FastAPI Query with ge and le for validated skip and limit values.
- Pydantic response models for a typed page with items and total.
- The fastapi-pagination package which adds ready made Page types and paginate helpers if you prefer not to write them yourself.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Response time and memory stay bounded no matter how big the table gets.
- A hard maximum limit protects the server from one oversized request.
- The total count lets clients build page navigation.

### 8.2 Limitations

- OFFSET gets slower on deep pages because the database still walks past every skipped row.
- COUNT on a huge table adds its own query cost.
- Rows inserted or deleted between two requests can make a row appear twice or be skipped.

### 8.3 Alternatives to consider

For very large tables or infinite scroll use keyset pagination which is also called cursor pagination. Instead of an offset the client sends the last id it saw and the query asks for rows after it. An index on that column makes every page equally fast. The trade off is that you cannot jump straight to page 50.

```python
from sqlalchemy import create_engine, Column, Integer, select
from sqlalchemy.orm import declarative_base, Session

engine = create_engine("sqlite://")
Base = declarative_base()

class Order(Base):
    __tablename__ = "orders"
    id = Column(Integer, primary_key=True)

Base.metadata.create_all(engine)

def next_page(db, after_id: int | None, limit: int = 5):
    stmt = select(Order).order_by(Order.id).limit(limit)
    if after_id is not None:
        stmt = stmt.where(Order.id > after_id)
    rows = db.scalars(stmt).all()
    next_cursor = rows[-1].id if len(rows) == limit else None
    return [o.id for o in rows], next_cursor

with Session(engine) as db:
    db.add_all([Order() for _ in range(12)])
    db.commit()

    cursor = None
    while True:
        ids, cursor = next_page(db, cursor)
        print(ids, "next cursor:", cursor)
        if cursor is None:
            break

# Output:
# [1, 2, 3, 4, 5] next cursor: 5
# [6, 7, 8, 9, 10] next cursor: 10
# [11, 12] next cursor: None

```

---

## 9. Best Practices

- Always enforce a maximum limit and never trust a client value without bounds.
- Paginate in the SQL query and never by slicing a Python list.
- Always add a stable order_by on a unique column.
- Return total and skip and limit in every paginated response.

---

## 10. Real Company Usage

The GitHub REST API documents per_page with a default of 30 and a maximum of 100 for most endpoints.

Stripe documents a limit between 1 and 100 and cursor parameters starting_after and ending_before for every list endpoint.

Large feeds and timelines usually use cursor pagination because users scroll forward and rarely jump to a page number.

---

## 11. Hands-on Project

A complete app you can run as one script. It seeds 250 orders and calls the endpoint through TestClient. You can see normal pages and a short last page and the validation errors.

```python
from decimal import Decimal
from fastapi import FastAPI, Depends, Query
from fastapi.testclient import TestClient
from pydantic import BaseModel, ConfigDict
from sqlalchemy import create_engine, Column, Integer, Numeric, select, func
from sqlalchemy.orm import declarative_base, sessionmaker, Session
from sqlalchemy.pool import StaticPool

engine = create_engine("sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool)
SessionLocal = sessionmaker(bind=engine)
Base = declarative_base()

class Order(Base):
    __tablename__ = "orders"
    id = Column(Integer, primary_key=True)
    total = Column(Numeric(10, 2), nullable=False)

Base.metadata.create_all(engine)

with SessionLocal() as db:
    db.add_all([Order(total=Decimal(100 + i)) for i in range(1, 251)])
    db.commit()

class OrderOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    total: Decimal

class OrderPage(BaseModel):
    items: list[OrderOut]
    total: int
    skip: int
    limit: int

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

app = FastAPI()

@app.get("/orders", response_model=OrderPage)
def list_orders(
    skip: int = Query(default=0, ge=0),
    limit: int = Query(default=20, ge=1, le=100),
    db: Session = Depends(get_db),
):
    total = db.scalar(select(func.count()).select_from(Order))
    stmt = select(Order).order_by(Order.id).offset(skip).limit(limit)
    items = db.scalars(stmt).all()
    return {"items": items, "total": total, "skip": skip, "limit": limit}

client = TestClient(app)

first = client.get("/orders", params={"limit": 3}).json()
print([o["id"] for o in first["items"]], first["total"])

third = client.get("/orders", params={"skip": 6, "limit": 3}).json()
print([o["id"] for o in third["items"]])

last = client.get("/orders", params={"skip": 240, "limit": 20}).json()
print(len(last["items"]), last["items"][-1])

print(client.get("/orders", params={"limit": 500}).status_code)
print(client.get("/orders", params={"skip": -1}).status_code)

# Output:
# [1, 2, 3] 250
# [7, 8, 9]
# 10 {'id': 250, 'total': '350.00'}
# 422
# 422

```

Run it and compare with the output. The last page has only 10 rows because 250 is not a multiple of 20. A limit of 500 and a negative skip are both rejected with 422 by FastAPI validation. Now remove order_by from the query and think about why the same page could come back in a different order on PostgreSQL.

---

## 12. Production Tips & Debugging

- If a list endpoint is slow check that offset and limit appear in the SQL with echo=True.
- If users report duplicate or missing rows between pages check that the query has a stable order_by on a unique column.
- If deep pages are slow switch that endpoint to keyset pagination.
- If the count query is slow on a huge table consider caching the total or returning an estimate.

> **Common mistake**
> 
> Paginating without order_by. The database may return rows in any order so pages can overlap or skip rows. It often looks fine on a small test table and fails only in production.

---

## 13. Summary

Pagination returns one page of results per request using offset and limit in SQL with a stable order and a hard maximum page size.

- Apply it in the database query with order_by and an enforced maximum limit.
- Return the total count so clients can build page controls.
- The next topic covers Sorting which lets a client choose the order of results.

