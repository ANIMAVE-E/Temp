# Sorting

*AI Engineer › FastAPI › Pagination & Filtering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/sorting-2

Pagination decides how many rows come back. Sorting decides the order they come back in. A shopper wants the cheapest items first. An admin wants the newest orders first. A reader wants articles A to Z. Sorting lets the client pick that order through query parameters instead of the server hard coding one.

This is the second topic of the Pagination and Filtering module. It builds on the Pagination topic before it and the next topic adds Filtering. The one rule to remember here is safety. A client must never be able to put any column name it likes into the ORDER BY clause. The server checks the requested field against a fixed allowlist first.

![sort_by=price and order=desc ORDER BY applied results returned in that order](../images/sorting-2/1786059814373-946349769.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Think**
> 
> A small team built a product listing API for a home goods store. The first version accepted sort_by and passed it straight into a raw SQL string with an f-string. During a security review someone sent sort_by=cost_price and the API happily sorted by the internal purchase price. That leaked which items had the best margins. A crafted value could have gone further and injected SQL. The team replaced the f-string with a dictionary that maps a few public names like price and rating to real columns. Anything else now gets a clear error.

### 1.2 The business problem

> 💡 **Think**
> 
> Users expect to reorder a list without waiting for a new page design. If the server only returns one fixed order the frontend has to download everything and sort it on the phone. That breaks pagination and wastes data. But letting the client control ORDER BY freely opens two risks. One is SQL injection when the value is pasted into raw SQL. The other is exposing internal columns that were never meant to be public.

### 1.3 Why this concept is needed

> 💡 **Think**
> 
> Sorting moves the ordering work into the database where indexes make it fast. The allowlist keeps it safe. Together they give the client control over the order while the server keeps control over which columns can be used.

---

## 2. Core Concepts

### 2.1 sort_by and order parameters

The simplest design uses two query parameters. sort_by names the field such as price. order gives the direction asc for ascending or desc for descending. A request looks like /products?sort_by=price&order=asc. Both should have sensible defaults so a client that sends nothing still gets a stable order.

Many public APIs use one parameter instead such as sort=-price where a leading minus means descending. The JSON:API specification uses this style. It also makes multi field sorting easy because fields can be listed with commas. Both styles are fine. Pick one and use it on every endpoint.

### 2.2 The allowlist pattern

An allowlist is a fixed mapping from public sort names to real model columns. In Python it is usually a dictionary like {"price": Product.price}. The endpoint looks up the requested name. If it is missing the request is rejected with a 400 or 422 error. The client never touches a column directly.

The allowlist also separates the public name from the database name. The API can offer newest while the column is called created_at. You can rename the column later without breaking clients. Fields like cost_price or internal_score simply never appear in the dictionary.

### 2.3 Applying it in SQLAlchemy

Once the column is known it goes into order_by. SQLAlchemy provides asc(column) and desc(column) or the methods column.asc() and column.desc(). Because you pass a column object and not a string SQLAlchemy writes the SQL itself and the client value never becomes part of the SQL text.

Avoid passing a client string to text() inside order_by and avoid getattr(Product, sort_by). The first is raw SQL. The second lets a client reach any attribute on the model including private ones.

### 2.4 Multi-field sorting

Sometimes one field is not enough. A shop may sort by category and then by price inside each category. order_by accepts several clauses and applies them left to right. The second field only matters when two rows tie on the first. Every field in the list goes through the same allowlist check.

### 2.5 A tie-breaker keeps pages stable

If two products have the same price the database may return them in any order and that order can change between requests. With pagination this causes a row to appear on two pages or on none. The fix is to always add a unique column such as id as the last sort key. The order then becomes fully deterministic.

| Approach | Safe | Why |
|---|---|---|
| f-string with sort_by inside raw SQL | No | Client text becomes part of the SQL and can inject commands |
| getattr(Product, sort_by) | No | Client can sort by any attribute including private columns |
| Dictionary allowlist mapping names to columns | Yes | Only listed columns can be used and SQLAlchemy writes the SQL |
| Literal or Enum type on the parameter | Yes | FastAPI rejects unknown values with 422 before the endpoint runs |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Think**
> 
> - Define an allowlist that maps public sort names to model columns.
> - Read sort_by and order as query parameters with defaults.
> - Reject any sort_by that is not in the allowlist.
> - Turn the name and direction into asc(column) or desc(column).
> - Add a unique tie-breaker such as Product.id.
> - Apply order_by first and then offset and limit for the page.

![A client-requested field checked against an allowlist only genuinely safe columns sortable](../images/sorting-2/1786059816585-776570917.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The diagram shows where the check happens. The request carries sort parameters in the URL. FastAPI validates their type. The endpoint maps the name to a column through the allowlist. Only then does SQLAlchemy build an ORDER BY clause and send one query to the database. A raw string never reaches the SQL.

Sorting must run inside the database and before LIMIT and OFFSET. Sorting one page in Python after the query only reorders those ten rows. It does not give the ten cheapest products in the whole table.

![A raw client string used directly in ORDER BY genuinely risking SQL injection](../images/sorting-2/1786059818221-544860810.png)

---

## 5. Examples

### 5.1 A simple example

This script builds the query for a few sort requests and prints the SQL. It needs no server. Notice that the allowed requests become clean ORDER BY clauses and the bad ones are rejected before any SQL is built.

```python
from sqlalchemy import select, asc, desc, String
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column


class Base(DeclarativeBase):
    pass


class Product(Base):
    __tablename__ = "products"
    id: Mapped[int] = mapped_column(primary_key=True)
    name: Mapped[str] = mapped_column(String(100))
    price: Mapped[float]
    cost_price: Mapped[float]


SORTABLE = {"name": Product.name, "price": Product.price}


def build(sort_by: str, order: str):
    if sort_by not in SORTABLE:
        return f"rejected: cannot sort by {sort_by}"
    column = SORTABLE[sort_by]
    direction = asc(column) if order == "asc" else desc(column)
    return select(Product.name).order_by(direction, Product.id)


print(build("price", "asc"))
print("---")
print(build("name", "desc"))
print("---")
print(build("cost_price", "asc"))
print("---")
print(build("price; DROP TABLE products", "asc"))
```

Output:

```text
SELECT products.name 
FROM products ORDER BY products.price ASC, products.id
---
SELECT products.name 
FROM products ORDER BY products.name DESC, products.id
---
rejected: cannot sort by cost_price
---
rejected: cannot sort by price; DROP TABLE products
```

cost_price is a real column but it is not in the allowlist so it is refused. The injection attempt is just an unknown name and fails the same check. Every allowed query also ends with products.id as the tie-breaker.

### 5.2 A slightly bigger example

This helper parses the comma separated style where a minus sign means descending. It returns a list of field and direction pairs and raises an error for any field outside the allowlist.

```python
def parse_sort(sort: str, allowed: set[str]):
    fields = []
    for part in sort.split(","):
        part = part.strip()
        if not part:
            continue
        direction = "desc" if part.startswith("-") else "asc"
        name = part.lstrip("-")
        if name not in allowed:
            raise ValueError(f"cannot sort by {name}")
        fields.append((name, direction))
    return fields


allowed = {"price", "name", "rating", "created_at"}
print(parse_sort("-rating,price", allowed))
print(parse_sort("name", allowed))
try:
    parse_sort("-price,cost_price", allowed)
except ValueError as e:
    print("error:", e)
```

Output:

```text
[('rating', 'desc'), ('price', 'asc')]
[('name', 'asc')]
error: cannot sort by cost_price
```

-rating,price means highest rating first and then cheapest first among items with the same rating. The hands-on project later turns these pairs into SQLAlchemy clauses.

### 5.3 A real-world production example

> 💡 **Think**
> 
> Shopping sites usually show a small sort menu with options like Relevance, Price low to high, Price high to low, Newest and Customer rating. Each option maps to a fixed sort key on the backend. Internal fields such as purchase cost or supplier margin are never offered. The menu is effectively the allowlist shown to the user.

---

## 6. Code Implementation

Here is a complete runnable endpoint. It uses SQLite in memory so the whole file runs on its own. sort_by and order use Literal types so FastAPI itself rejects unknown values. The dictionary still maps the public names to columns.

```python
from typing import Literal

from fastapi import FastAPI, Depends, Query
from fastapi.testclient import TestClient
from pydantic import BaseModel, ConfigDict
from sqlalchemy import create_engine, select, asc, desc, String
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column, Session, sessionmaker
from sqlalchemy.pool import StaticPool

engine = create_engine(
    "sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool
)
SessionLocal = sessionmaker(bind=engine)


class Base(DeclarativeBase):
    pass


class Product(Base):
    __tablename__ = "products"
    id: Mapped[int] = mapped_column(primary_key=True)
    name: Mapped[str] = mapped_column(String(100), index=True)
    price: Mapped[float] = mapped_column(index=True)
    cost_price: Mapped[float]


class ProductOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    name: str
    price: float


Base.metadata.create_all(engine)
with SessionLocal() as db:
    db.add_all([
        Product(name="Steel bottle", price=599, cost_price=310),
        Product(name="Pressure cooker", price=1899, cost_price=1200),
        Product(name="Bluetooth speaker", price=2499, cost_price=1500),
        Product(name="Cricket bat", price=599, cost_price=280),
    ])
    db.commit()


def get_db():
    with SessionLocal() as db:
        yield db


SORTABLE_FIELDS = {"id": Product.id, "name": Product.name, "price": Product.price}

app = FastAPI()


@app.get("/products", response_model=list[ProductOut])
def list_products(
    sort_by: Literal["id", "name", "price"] = Query(default="id"),
    order: Literal["asc", "desc"] = Query(default="asc"),
    db: Session = Depends(get_db),
):
    column = SORTABLE_FIELDS[sort_by]
    direction = asc(column) if order == "asc" else desc(column)
    stmt = select(Product).order_by(direction, Product.id)
    return db.scalars(stmt).all()


client = TestClient(app)
for url in ["/products", "/products?sort_by=price", "/products?sort_by=name&order=desc", "/products?sort_by=cost_price"]:
    r = client.get(url)
    body = r.json()
    result = [p["name"] for p in body] if r.status_code == 200 else body["detail"][0]["msg"]
    print(url, r.status_code, result)
```

Output:

```text
/products 200 ['Steel bottle', 'Pressure cooker', 'Bluetooth speaker', 'Cricket bat']
/products?sort_by=price 200 ['Steel bottle', 'Cricket bat', 'Pressure cooker', 'Bluetooth speaker']
/products?sort_by=name&order=desc 200 ['Steel bottle', 'Pressure cooker', 'Cricket bat', 'Bluetooth speaker']
/products?sort_by=cost_price 422 Input should be 'id', 'name' or 'price'
```

Steel bottle and Cricket bat both cost 599. They come back in id order because Product.id is the tie-breaker. The last request asks for cost_price and FastAPI rejects it with 422 and lists the allowed values. The code uses the SQLAlchemy 2.x select style with db.scalars. The older db.query(Product).order_by(...) still works but new code should prefer select.

---

## 7. Libraries & Ecosystem

- SQLAlchemy asc and desc plus nulls_first and nulls_last when a sortable column can be empty.
- FastAPI Query with Literal or an Enum so only allowed sort values pass validation and they show up as a dropdown in the Swagger docs.
- A plain Python dictionary as the allowlist that maps public names to model columns.
- fastapi-filter, a third party package that can generate ordering fields together with filters when an API has many models.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Clients get the order they need without extra endpoints.
- The allowlist removes SQL injection through sort parameters and hides internal columns.
- Sorting runs in the database together with pagination in one query.
- Public sort names stay stable even if the database columns are renamed.

### 8.2 Limitations

- Sorting by an unindexed column forces the database to sort the whole table on every request.
- Each new sortable field needs an allowlist entry and usually an index.
- Multi field sorting needs composite indexes to stay fast and you cannot index every combination.
- Offset pagination with a changing sort order can still skip rows when new data is inserted between requests.

### 8.3 Alternatives to consider

For a small fixed set of options use a Literal or a str Enum from the Pydantic module as the parameter type. FastAPI validates it and documents it automatically. For very large tables combine a fixed sort with cursor based pagination such as sorting by created_at and id and passing the last seen pair. That avoids slow large offsets.

---

## 9. Best Practices

- Map public sort names to columns through an explicit allowlist and never trust the raw string.
- Give sort parameters a default so the response order is always predictable.
- Always add a unique tie-breaker such as id as the last sort key.
- Index the columns you offer for sorting and check slow queries with EXPLAIN.
- Limit how many fields a client can sort by in one request.
- Document the allowed sort values in the API docs.

---

## 10. Real Company Usage

The GitHub REST API is a good public example. Its endpoint for listing the repositories of the signed in user accepts a sort parameter with a small fixed set of values created updated pushed and full_name. A separate direction parameter takes asc or desc. Anything else is not a valid option.

The JSON:API specification which many companies follow defines sort as a comma separated list such as sort=-created,title where the minus means descending. Section 5.2 used this same style. The Stripe API takes the opposite approach. Its list endpoints always return newest objects first and do not let clients choose a sort field at all. Fewer options can also be a valid design.

---

## 11. Hands-on Project

Build a product listing endpoint that accepts one sort parameter in the -field,field style. It supports up to three fields, rejects unknown or repeated fields, always adds id as a tie-breaker and paginates after sorting.

```python
from fastapi import FastAPI, Depends, Query, HTTPException
from fastapi.testclient import TestClient
from pydantic import BaseModel, ConfigDict
from sqlalchemy import create_engine, select, asc, desc, String
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column, Session, sessionmaker
from sqlalchemy.pool import StaticPool

engine = create_engine(
    "sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool
)
SessionLocal = sessionmaker(bind=engine)


class Base(DeclarativeBase):
    pass


class Product(Base):
    __tablename__ = "products"
    id: Mapped[int] = mapped_column(primary_key=True)
    name: Mapped[str] = mapped_column(String(100))
    category: Mapped[str] = mapped_column(String(50))
    price: Mapped[float]
    rating: Mapped[float]


class ProductOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    name: str
    category: str
    price: float
    rating: float


Base.metadata.create_all(engine)
with SessionLocal() as db:
    db.add_all([
        Product(name="Steel bottle", category="kitchen", price=599, rating=4.4),
        Product(name="Pressure cooker", category="kitchen", price=1899, rating=4.6),
        Product(name="Cricket bat", category="sports", price=3499, rating=4.6),
        Product(name="Yoga mat", category="sports", price=799, rating=4.2),
        Product(name="Tiffin box", category="kitchen", price=599, rating=4.1),
    ])
    db.commit()


def get_db():
    with SessionLocal() as db:
        yield db


SORTABLE_FIELDS = {
    "name": Product.name,
    "category": Product.category,
    "price": Product.price,
    "rating": Product.rating,
}
MAX_SORT_FIELDS = 3


def parse_sort(sort: str):
    clauses = []
    seen = set()
    for part in sort.split(","):
        part = part.strip()
        if not part:
            continue
        name = part.removeprefix("-")
        if name not in SORTABLE_FIELDS:
            raise HTTPException(status_code=400, detail=f"Cannot sort by {name}")
        if name in seen:
            raise HTTPException(status_code=400, detail=f"{name} appears twice in sort")
        seen.add(name)
        column = SORTABLE_FIELDS[name]
        clauses.append(desc(column) if part.startswith("-") else asc(column))
    if len(clauses) > MAX_SORT_FIELDS:
        raise HTTPException(status_code=400, detail=f"At most {MAX_SORT_FIELDS} sort fields")
    clauses.append(Product.id)
    return clauses


app = FastAPI()


@app.get("/products", response_model=list[ProductOut])
def list_products(
    sort: str = Query(default="-rating", max_length=100),
    skip: int = Query(default=0, ge=0),
    limit: int = Query(default=10, ge=1, le=100),
    db: Session = Depends(get_db),
):
    stmt = select(Product).order_by(*parse_sort(sort)).offset(skip).limit(limit)
    return db.scalars(stmt).all()


client = TestClient(app)
urls = [
    "/products",
    "/products?sort=category,-price",
    "/products?sort=price,-rating&limit=3",
    "/products?sort=price,-rating&skip=3&limit=3",
    "/products?sort=-cost_price",
]
for url in urls:
    r = client.get(url)
    body = r.json()
    if r.status_code == 200:
        print(url, "->", [p["name"] for p in body])
    else:
        print(url, "->", r.status_code, body["detail"])
```

Output:

```text
/products -> ['Pressure cooker', 'Cricket bat', 'Steel bottle', 'Yoga mat', 'Tiffin box']
/products?sort=category,-price -> ['Pressure cooker', 'Steel bottle', 'Tiffin box', 'Cricket bat', 'Yoga mat']
/products?sort=price,-rating&limit=3 -> ['Steel bottle', 'Tiffin box', 'Yoga mat']
/products?sort=price,-rating&skip=3&limit=3 -> ['Pressure cooker', 'Cricket bat']
/products?sort=-cost_price -> 400 Cannot sort by cost_price
```

Look at the default request. Pressure cooker and Cricket bat both have a 4.6 rating so id decides between them. The third and fourth calls ask for two pages of the same sort and every product appears exactly once across them. Now try a few changes yourself. Add a newest option that maps to a created_at column. Send sort=price,price and see the duplicate check. Remove Product.id from parse_sort and think about which rows could move between pages.

---

## 12. Production Tips & Debugging

- If a sort request is rejected check the exact spelling in the allowlist. Public names are case sensitive.
- If rows repeat or go missing across pages check that a unique tie-breaker is the last sort key.
- If sorting is slow run EXPLAIN and look for a full table sort. Add an index on that column.
- Decide where empty values go with nulls_last so users do not see a page of blank entries first.
- Log the sort value during development with create_engine(..., echo=True) to see the final ORDER BY.

> **Note**
> 
> Building the query with an f-string such as text(f"SELECT * FROM products ORDER BY {sort_by}"). It works in testing and passes a quick demo. It also lets any client inject SQL or sort by private columns. Always map the name through an allowlist to a column object.

---

## 13. Summary

Sorting lets a client choose the order of a list through query parameters. The server keeps it safe by mapping each requested name to a real column through an allowlist and lets SQLAlchemy build the ORDER BY clause.

- Never put a raw client string into ORDER BY.
- Use a dictionary allowlist or a Literal type for sort fields.
- Add id as the final tie-breaker so pagination stays stable.
- Index the columns you allow clients to sort by.
- The next topic covers Filtering which lets a client narrow results by exact values and ranges.

