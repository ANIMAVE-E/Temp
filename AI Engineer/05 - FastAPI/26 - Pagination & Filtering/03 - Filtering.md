# Filtering

*AI Engineer › FastAPI › Pagination & Filtering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/filtering-2

Pagination limits how many results come back. Sorting controls their order. Filtering decides which rows are allowed into the result at all. A client asks for only the products that match some criteria and the database does the narrowing.

This topic sits between Sorting and Searching in this module. Filtering matches exact values and ranges such as category equals kitchen or price below 2000. The next topic adds partial text search on top. A well designed list endpoint supports pagination sorting and filtering together in one query.

![category=electronics building a WHERE clause only matching rows returned](../images/filtering-2/1786059866490-997100969.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a product catalogue for an online store had one endpoint that returned all ten thousand products. The mobile app downloaded the whole list and filtered it on the phone. Shoppers on slow 4G connections waited several seconds before they could see electronics under 20000 rupees. The team added optional category min_price and max_price query parameters. Each one adds a WHERE condition only when the client sends it. The app now downloads a few dozen rows and users can combine filters freely without a separate endpoint for every combination.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Returning every record and letting the client filter locally wastes bandwidth and server memory. It also breaks pagination because page two of an unfiltered list is not page two of the filtered list. Filtering has to happen inside the database query so that pagination and counts are correct.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Filtering turns optional query parameters into WHERE conditions. The database uses its indexes to skip rows that do not match. The client gets a small correct result and the server never loads rows it does not need.

---

## 2. Core Concepts

### 2.1 Optional filter parameters

Each filter is a query parameter with a default of None. FastAPI reads it from the URL such as /products?category=kitchen and validates its type. If the client leaves it out the value stays None and that filter is simply not applied.

Validation belongs on the parameter itself. Query(default=None, ge=0) rejects a negative price with a 422 response before your function even runs. This is the same Query validation covered earlier in the course.

### 2.2 Building the query conditionally

A SQLAlchemy select statement is immutable. Every call to where returns a new statement with one more condition joined by AND. So the endpoint starts with select(Product) and adds one where call for each parameter that is not None.

Always test with is not None and never with a plain if. A plain if treats 0 an empty string and False as missing. A client asking for max_price=0 or in_stock=false would silently get the unfiltered list. Example 5.2 shows this bug.

### 2.3 Range filters

Numeric and date fields usually need a range rather than one exact value. A pair like min_price and max_price or created_after and created_before maps to the operators >= and <=. Either end can be left open so min_price alone means at least this much.

Check that the range makes sense. If min_price is greater than max_price the query can never match. It is kinder to return a clear 400 error than an empty list that confuses the user.

### 2.4 Combining with pagination and sorting

The order of operations is fixed. First filter with WHERE. Then sort with ORDER BY. Then cut out one page with OFFSET and LIMIT. All three go into one SQL statement so the database does the work in a single round trip.

If the response includes a total count it must be the count of the filtered rows and not of the whole table. Otherwise the frontend shows the wrong number of pages.

### 2.5 Multi value filters

Sometimes a user ticks two categories at once. FastAPI accepts a repeated parameter like ?category=kitchen&category=sports when the type is list[str]. On the database side Product.category.in_(values) turns that list into a single IN condition.

| Parameter state | Query behaviour | Example |
|---|---|---|
| Provided by the client | Adds that condition to the WHERE clause | category=kitchen becomes WHERE category = 'kitchen' |
| Omitted by the client | Skips that condition entirely | No category means every category |
| Provided with a falsy value like 0 | Must still add the condition | max_price=0 means free items only |
| Invalid value | Rejected by FastAPI validation | min_price=-1 returns 422 |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow adding filtering**
> 
> - Add each filter as an optional query parameter with a default of None and validation such as ge=0.
> - Start with the base statement select(Product).
> - For every parameter that is not None add one where condition.
> - Apply order_by and then offset and limit on top of the filtered statement.
> - Execute the combined statement once and return the rows through a response model.

![A filter given adding a condition a filter omitted skipping that condition entirely](../images/filtering-2/1786059868315-210500453.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The diagram shows how one list endpoint stacks the three features from this module. Query parameters arrive in the URL. FastAPI validates them. The endpoint turns them into a single SQL statement with WHERE then ORDER BY then LIMIT and OFFSET. The database uses indexes on the filtered columns and sends back only one page of matching rows.

Nothing is filtered in Python memory. That is the key design rule. The application server stays light because the database does the narrowing where the data already lives.

![Pagination sorting and filtering combined together into one endpoint](../images/filtering-2/1786059869936-50340030.png)

---

## 5. Examples

### 5.1 A simple example

You can see the conditional WHERE clause without running a server. SQLAlchemy prints the SQL a statement will send. This script builds the same query three times with different filters.

```python
from sqlalchemy import select, String
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column


class Base(DeclarativeBase):
    pass


class Product(Base):
    __tablename__ = "products"
    id: Mapped[int] = mapped_column(primary_key=True)
    name: Mapped[str] = mapped_column(String(100))
    category: Mapped[str] = mapped_column(String(50))
    price: Mapped[float]


def build_query(category: str | None = None, max_price: float | None = None):
    stmt = select(Product.name)
    if category is not None:
        stmt = stmt.where(Product.category == category)
    if max_price is not None:
        stmt = stmt.where(Product.price <= max_price)
    return stmt


print(build_query())
print("---")
print(build_query(category="electronics"))
print("---")
print(build_query(category="electronics", max_price=20000))
```

Output:

```text
SELECT products.name 
FROM products
---
SELECT products.name 
FROM products 
WHERE products.category = :category_1
---
SELECT products.name 
FROM products 
WHERE products.category = :category_1 AND products.price <= :price_1
```

With no filters there is no WHERE clause. Each filter that is provided adds one condition joined with AND. The values appear as bound parameters like :category_1 so user input never becomes part of the SQL text. That protects against SQL injection.

### 5.2 A slightly bigger example

This example uses a plain Python list to show the most common filtering bug. One version checks if max_price and the other checks if max_price is not None.

```python
products = [
    {"name": "USB cable", "price": 0.0},
    {"name": "Earphones", "price": 899.0},
    {"name": "Power bank", "price": 1499.0},
]


def filter_wrong(min_price=None, max_price=None):
    rows = products
    if min_price:
        rows = [p for p in rows if p["price"] >= min_price]
    if max_price:
        rows = [p for p in rows if p["price"] <= max_price]
    return [p["name"] for p in rows]


def filter_right(min_price=None, max_price=None):
    rows = products
    if min_price is not None:
        rows = [p for p in rows if p["price"] >= min_price]
    if max_price is not None:
        rows = [p for p in rows if p["price"] <= max_price]
    return [p["name"] for p in rows]


print("wrong:", filter_wrong(max_price=0))
print("right:", filter_right(max_price=0))
```

Output:

```text
wrong: ['USB cable', 'Earphones', 'Power bank']
right: ['USB cable']
```

The client asked for free items only. The wrong version treats 0 as missing and returns everything. The right version returns only the USB cable. The same rule applies to SQLAlchemy filters and to boolean filters like in_stock=false.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Property listing sites let users combine city budget range and number of bedrooms in one search. The backend exposes these as optional query parameters on a single listing endpoint. Range filters cover the budget. Exact filters cover the city and bedroom count. The frontend builds its filter panel directly from these parameters. There is no separate endpoint for every combination and the URL itself can be bookmarked or shared because it holds the whole filter state.

---

## 6. Code Implementation

Here is a complete runnable endpoint with three optional filters. It uses SQLite in memory so you can run it as one file. The test client at the bottom calls it with different filter combinations.

```python
from fastapi import FastAPI, Depends, Query
from fastapi.testclient import TestClient
from pydantic import BaseModel, ConfigDict
from sqlalchemy import create_engine, select, String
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
    category: Mapped[str] = mapped_column(String(50), index=True)
    price: Mapped[float] = mapped_column(index=True)


class ProductOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    name: str
    category: str
    price: float


Base.metadata.create_all(engine)
with SessionLocal() as db:
    db.add_all([
        Product(name="Redmi phone", category="electronics", price=12999),
        Product(name="Bluetooth speaker", category="electronics", price=2499),
        Product(name="Steel bottle", category="kitchen", price=599),
        Product(name="Pressure cooker", category="kitchen", price=1899),
    ])
    db.commit()


def get_db():
    with SessionLocal() as db:
        yield db


app = FastAPI()


@app.get("/products", response_model=list[ProductOut])
def list_products(
    category: str | None = Query(default=None),
    min_price: float | None = Query(default=None, ge=0),
    max_price: float | None = Query(default=None, ge=0),
    db: Session = Depends(get_db),
):
    stmt = select(Product)
    if category is not None:
        stmt = stmt.where(Product.category == category)
    if min_price is not None:
        stmt = stmt.where(Product.price >= min_price)
    if max_price is not None:
        stmt = stmt.where(Product.price <= max_price)
    return db.scalars(stmt.order_by(Product.id)).all()


client = TestClient(app)
for url in ["/products", "/products?category=kitchen", "/products?category=electronics&max_price=5000", "/products?min_price=-1"]:
    r = client.get(url)
    body = r.json()
    names = [p["name"] for p in body] if r.status_code == 200 else body["detail"][0]["msg"]
    print(url, r.status_code, names)
```

Output:

```text
/products 200 ['Redmi phone', 'Bluetooth speaker', 'Steel bottle', 'Pressure cooker']
/products?category=kitchen 200 ['Steel bottle', 'Pressure cooker']
/products?category=electronics&max_price=5000 200 ['Bluetooth speaker']
/products?min_price=-1 422 Input should be greater than or equal to 0
```

A few details matter here. select(Product) is the SQLAlchemy 2.x style. The older db.query(Product).filter(...) still works but new code should use select with where. The response_model with from_attributes=True turns ORM objects into JSON safely. The index=True on category and price is what keeps these filters fast on a large table. The last call shows FastAPI rejecting a negative price before the endpoint runs.

---

## 7. Libraries & Ecosystem

- SQLAlchemy select and where for building conditions step by step. in_ for multi value filters and between for ranges.
- FastAPI Query for typed and validated optional parameters. Since FastAPI 0.115 a whole Pydantic model can be used as a group of query parameters.
- fastapi-filter is a third party package that generates filter classes for SQLAlchemy and MongoDB models when an API has many filterable fields.
- Frontend filter panels and URL state libraries that map checkboxes and sliders directly onto these query parameters.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A client can combine filters freely without a separate endpoint for every combination.
- Filtering in the database sends far less data over the network than filtering on the client.
- Indexes on filtered columns let the database skip non matching rows quickly.
- It composes with pagination and sorting in one statement and one round trip.

### 8.2 Limitations

- Many optional filters make the endpoint signature long. A Pydantic filter model fixes this.
- Every filterable column needs thought about indexes. A filter on an unindexed column scans the whole table.
- Combinations of filters can need composite indexes and it is hard to index every possible combination.
- Exact filters do not handle partial text like lap for laptop. That needs search which is the next topic.

### 8.3 Alternatives to consider

For an endpoint with many filters group them in a Pydantic model and declare it as filters: Annotated[ProductFilters, Query()]. The hands-on project below does exactly this. For very rich filtering across many resources a package like fastapi-filter or a query language like GraphQL can save repetitive code. Full text and fuzzy matching belong to search engines rather than filters.

---

## 9. Best Practices

- Make every filter optional with a default of None and test it with is not None.
- Validate values at the parameter level with ge le and Literal types.
- Index the columns people actually filter on and check slow queries with EXPLAIN.
- Filter then sort then paginate in one database statement.
- Return the filtered total alongside the page when the frontend shows page numbers.
- Reject impossible ranges like min_price greater than max_price with a clear 400 error.

---

## 10. Real Company Usage

The GitHub REST API is a good public example. Its list issues endpoint accepts optional filters such as state labels assignee and since. Each one narrows the result and they can be combined freely along with sort direction and pagination parameters.

The Stripe API follows the same idea. Its list endpoints accept filters such as customer and a created range written as created[gte] and created[lte]. Range filters on dates are exactly the pattern from section 2.3.

Shopping and job portals expose the same pattern in their URLs. When you tick a brand and set a price slider the page URL changes to carry those filters as query parameters. That is a sign the backend treats them as optional filters on one listing endpoint.

---

## 11. Hands-on Project

Build a product listing endpoint that groups its filters in one Pydantic model. It supports several categories at once a price range an in_stock flag and pagination. It also returns the filtered total and rejects an impossible price range.

```python
from typing import Annotated

from fastapi import FastAPI, Depends, Query, HTTPException
from fastapi.testclient import TestClient
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy import create_engine, select, func, String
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
    category: Mapped[str] = mapped_column(String(50), index=True)
    price: Mapped[float] = mapped_column(index=True)
    in_stock: Mapped[bool] = mapped_column(default=True)


class ProductOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    name: str
    category: str
    price: float
    in_stock: bool


class ProductPage(BaseModel):
    total: int
    items: list[ProductOut]


class ProductFilters(BaseModel):
    category: list[str] = []
    min_price: float | None = Field(default=None, ge=0)
    max_price: float | None = Field(default=None, ge=0)
    in_stock: bool | None = None
    skip: int = Field(default=0, ge=0)
    limit: int = Field(default=10, ge=1, le=100)


Base.metadata.create_all(engine)
with SessionLocal() as db:
    db.add_all([
        Product(name="Redmi phone", category="electronics", price=12999),
        Product(name="Bluetooth speaker", category="electronics", price=2499, in_stock=False),
        Product(name="Steel bottle", category="kitchen", price=599),
        Product(name="Pressure cooker", category="kitchen", price=1899),
        Product(name="Cricket bat", category="sports", price=3499),
    ])
    db.commit()


def get_db():
    with SessionLocal() as db:
        yield db


app = FastAPI()


@app.get("/products", response_model=ProductPage)
def list_products(
    filters: Annotated[ProductFilters, Query()],
    db: Session = Depends(get_db),
):
    if (
        filters.min_price is not None
        and filters.max_price is not None
        and filters.min_price > filters.max_price
    ):
        raise HTTPException(status_code=400, detail="min_price cannot be more than max_price")

    stmt = select(Product)
    if filters.category:
        stmt = stmt.where(Product.category.in_(filters.category))
    if filters.min_price is not None:
        stmt = stmt.where(Product.price >= filters.min_price)
    if filters.max_price is not None:
        stmt = stmt.where(Product.price <= filters.max_price)
    if filters.in_stock is not None:
        stmt = stmt.where(Product.in_stock == filters.in_stock)

    total = db.scalar(select(func.count()).select_from(stmt.subquery()))
    page = stmt.order_by(Product.price).offset(filters.skip).limit(filters.limit)
    return {"total": total, "items": db.scalars(page).all()}


client = TestClient(app)
urls = [
    "/products?category=kitchen&category=sports",
    "/products?category=electronics&in_stock=true",
    "/products?min_price=1000&max_price=4000&limit=2",
    "/products?min_price=5000&max_price=1000",
]
for url in urls:
    r = client.get(url)
    body = r.json()
    if r.status_code == 200:
        print(url, "->", body["total"], [p["name"] for p in body["items"]])
    else:
        print(url, "->", r.status_code, body["detail"])
```

Output:

```text
/products?category=kitchen&category=sports -> 3 ['Steel bottle', 'Pressure cooker', 'Cricket bat']
/products?category=electronics&in_stock=true -> 1 ['Redmi phone']
/products?min_price=1000&max_price=4000&limit=2 -> 3 ['Pressure cooker', 'Bluetooth speaker']
/products?min_price=5000&max_price=1000 -> 400 min_price cannot be more than max_price
```

Look at the third line. The total is 3 because three products fall in the price range. Only 2 items come back because limit=2. The total is counted from the filtered statement as a subquery so it stays correct when filters change. Now try these changes yourself. Add a created_after date filter. Send in_stock=false and confirm the out of stock speaker appears. Misspell a parameter like categry=kitchen and notice that it is silently ignored. Adding model_config = {"extra": "forbid"} to ProductFilters makes FastAPI reject unknown parameters instead.

---

## 12. Production Tips & Debugging

- If a filtered query is slow run EXPLAIN on the generated SQL and check that the filtered column has an index.
- Test combinations of filters and not only each filter alone. Many bugs only appear when two conditions interact.
- Test falsy values such as 0 and false. They are the easiest filters to break.
- Log the final SQL during development with create_engine(..., echo=True) to see exactly which conditions were added.
- Move to a filter model once the parameter list grows beyond four or five filters.

> **Common mistake**
> 
> Loading all rows with select(Product) and then filtering them in a Python list comprehension. It looks fine with twenty test rows. In production it pulls the whole table into memory on every request and pagination counts become wrong. Build every condition into the database query instead.

---

## 13. Summary

Filtering narrows a list at the database level using optional query parameters. Each provided value adds one WHERE condition and each missing value is skipped. It combines with sorting and pagination in one statement.

- Default every filter to None and check with is not None so 0 and false still work.
- Use range filters for numbers and dates and in_ for multi value filters.
- Index the filtered columns and count the filtered total for correct page numbers.
- Group many filters into a Pydantic model used with Query().
- The next topic covers Searching which adds partial and case-insensitive text matching across fields.

