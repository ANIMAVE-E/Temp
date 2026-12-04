# Searching

*AI Engineer › FastAPI › Pagination & Filtering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/searching

Filtering from the previous topic matches exact values such as category equals bags. Searching goes further. It finds rows where a text field contains what the user typed anywhere inside it. A user types laptop and gets every product with laptop somewhere in its name or description whatever the casing.

This is the last topic of the Pagination and Filtering module. After it a list endpoint can paginate sort filter and search in one query. The lesson uses the database's own LIKE and ILIKE operators which work well for small and medium tables. It also shows where they stop being enough and a search engine takes over.

![q=laptop an ILIKE partial match rows genuinely containing that text returned](../images/searching/1786059919152-37388299.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Think**
> 
> A team built a search box for an electronics shop using the exact match filter from the previous topic. A user typed laptop and got nothing because no product was named exactly laptop. Another user typed Lenovo in capitals and also got nothing because the stored name was Lenovo IdeaPad Laptop. The team switched to a case-insensitive contains search across the name and description columns. Both users now found what they wanted.

### 1.2 The business problem

> 💡 **Think**
> 
> People rarely type the exact name of what they want. They type part of a word, the brand, or a feature like 14 inch. An exact filter returns empty results for most real queries and an empty result page loses the sale. The search also has to stay safe and fast as the table grows.

### 1.3 Why this concept is needed

> 💡 **Think**
> 
> A partial case-insensitive search matches the way people actually type. Done inside the database it works together with pagination and filtering so the client only receives one small page of matches.

---

## 2. Core Concepts

### 2.1 Exact match versus partial search

A filter checks equality such as WHERE category = 'bags'. A search checks containment such as WHERE name LIKE '%laptop%'. In LIKE patterns the percent sign means any run of characters and the underscore means exactly one character. Wrapping the term in percent signs on both sides means contains anywhere.

### 2.2 Case-insensitive matching

Users do not care about capital letters so the search should not either. PostgreSQL has ILIKE for this. Other databases do not, so SQLAlchemy's ilike() writes lower(column) LIKE lower(value) for them. Example 5.1 prints both versions. SQLAlchemy 2.x also offers icontains() which adds the percent signs for you.

### 2.3 Escaping wildcards in user input

If a user types a percent sign or an underscore it is treated as a wildcard unless you escape it. A search for % with a hand built pattern matches every row. icontains(term, autoescape=True) escapes these characters so they match literally. Example 5.2 shows the difference. Bound parameters already protect against SQL injection but they do not stop wildcard surprises.

### 2.4 Searching across multiple fields

A search box usually checks several columns. or_() combines one condition per column so a row matches if any column contains the term. For several words such as laptop 14 the usual rule is that every word must match somewhere. That is an and_() of one or_() per word as in the hands-on project.

### 2.5 When simple search is enough

A pattern that starts with a percent sign cannot use a normal B-tree index. The database reads every row and checks it. That is fine for a few thousand rows. For larger tables PostgreSQL offers trigram indexes through the pg_trgm extension and built in full text search with tsvector. Beyond that a search engine such as Elasticsearch, OpenSearch or Meilisearch adds ranking, typo tolerance and facets.

| Need | Approach | Example |
|---|---|---|
| Exact value | Filter with == | category=bags |
| Part of a word in any case | ilike or icontains | q=lap finds Laptop Sleeve |
| Several words in any field | and_ of or_ conditions | q=laptop 14 |
| Ranking and typo tolerance at scale | Full text search or a search engine | q=lenvo finds Lenovo |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Think**
> 
> - Add a q query parameter with min_length and max_length.
> - Strip spaces and reject a blank term.
> - Build one icontains condition per searchable column and join them with or_.
> - For several words join the per word conditions with and_.
> - Add any filters and an order_by with a tie-breaker.
> - Apply offset and limit so a broad term never returns the whole table.

![An exact filter match on category a partial text search on name containing laptop](../images/searching/1786059921168-330603810.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The diagram shows the two stages most products go through. At first the API sends the search straight to the main database with ILIKE. It is simple and needs no extra service. As the catalogue grows the search moves to a dedicated engine that keeps its own index and is updated whenever products change. The FastAPI endpoint stays the same for the client and only its inside changes.

While search lives in the main database keep it cheap. Limit the term length, cap the number of words and always paginate. A slow search query on the primary database slows down every other request too.

![A simple ILIKE search being fine for smaller tables genuinely large scale search fitting a dedicated search engine better](../images/searching/1786059922867-536392668.png)

---

## 5. Examples

### 5.1 A simple example

This script builds one search query and prints the SQL for PostgreSQL and for SQLite. It shows how ilike() changes with the database.

```python
from sqlalchemy import select, or_, String
from sqlalchemy.dialects import postgresql, sqlite
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column


class Base(DeclarativeBase):
    pass


class Product(Base):
    __tablename__ = "products"
    id: Mapped[int] = mapped_column(primary_key=True)
    name: Mapped[str] = mapped_column(String(100))
    description: Mapped[str] = mapped_column(String(500))


term = "%laptop%"
stmt = select(Product.name).where(
    or_(Product.name.ilike(term), Product.description.ilike(term))
)
print(stmt.compile(dialect=postgresql.dialect()))
print("---")
print(stmt.compile(dialect=sqlite.dialect()))
```

Output:

```text
SELECT products.name 
FROM products 
WHERE products.name ILIKE %(name_1)s::VARCHAR OR products.description ILIKE %(description_1)s::VARCHAR
---
SELECT products.name 
FROM products 
WHERE lower(products.name) LIKE lower(?) OR lower(products.description) LIKE lower(?)
```

PostgreSQL gets a real ILIKE. SQLite has no ILIKE so SQLAlchemy lowers both sides and uses LIKE. The search term is always a bound parameter and never pasted into the SQL text.

### 5.2 A slightly bigger example

This script shows why wildcard escaping matters. It runs two searches with a hand built pattern and with icontains using autoescape.

```python
from sqlalchemy import create_engine, select, String
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column, Session


class Base(DeclarativeBase):
    pass


class Product(Base):
    __tablename__ = "products"
    id: Mapped[int] = mapped_column(primary_key=True)
    name: Mapped[str] = mapped_column(String(100))


engine = create_engine("sqlite://")
Base.metadata.create_all(engine)
with Session(engine) as db:
    db.add_all([
        Product(name="100% cotton kurta"),
        Product(name="Cotton bedsheet"),
        Product(name="USB_C cable"),
        Product(name="USB C charger"),
    ])
    db.commit()

    def names(condition):
        return db.scalars(select(Product.name).where(condition).order_by(Product.id)).all()

    for q in ["%", "usb_c"]:
        print(f"q={q!r}")
        print("  ilike f'%{q}%'          :", names(Product.name.ilike(f"%{q}%")))
        print("  icontains autoescape    :", names(Product.name.icontains(q, autoescape=True)))
```

Output:

```text
q='%'
  ilike f'%{q}%'          : ['100% cotton kurta', 'Cotton bedsheet', 'USB_C cable', 'USB C charger']
  icontains autoescape    : ['100% cotton kurta']
q='usb_c'
  ilike f'%{q}%'          : ['USB_C cable', 'USB C charger']
  icontains autoescape    : ['USB_C cable']
```

A user searching for the percent sign got every product with the hand built pattern. A user searching usb_c also got USB C charger because the underscore matched the space. With autoescape=True both searches return only the exact text the user typed.

### 5.3 A real-world production example

> 💡 **Think**
> 
> Many online shops start with a database search like this one. As the catalogue grows to lakhs of products two problems appear. The leading wildcard makes every search scan the table and users expect misspellings like lenvo to still work. At that point teams usually add a search engine that indexes products separately and keep the database as the source of truth.

---

## 6. Code Implementation

Here is a complete runnable search endpoint. It uses SQLite in memory so the file runs on its own. It searches name and description, escapes wildcards and paginates.

```python
from fastapi import FastAPI, Depends, Query
from fastapi.testclient import TestClient
from pydantic import BaseModel, ConfigDict
from sqlalchemy import create_engine, select, or_, String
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
    description: Mapped[str] = mapped_column(String(500))


class ProductOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    name: str


Base.metadata.create_all(engine)
with SessionLocal() as db:
    db.add_all([
        Product(name="Lenovo IdeaPad Laptop", description="14 inch thin and light"),
        Product(name="Laptop Sleeve", description="Fits 13 to 14 inch devices"),
        Product(name="Backpack", description="Padded laptop pocket and rain cover"),
        Product(name="Steel Bottle", description="Keeps water cold for 12 hours"),
    ])
    db.commit()


def get_db():
    with SessionLocal() as db:
        yield db


app = FastAPI()


@app.get("/products/search", response_model=list[ProductOut])
def search_products(
    q: str | None = Query(default=None, min_length=2, max_length=50),
    skip: int = Query(default=0, ge=0),
    limit: int = Query(default=20, ge=1, le=100),
    db: Session = Depends(get_db),
):
    stmt = select(Product)
    if q is not None and q.strip():
        term = q.strip()
        stmt = stmt.where(
            or_(
                Product.name.icontains(term, autoescape=True),
                Product.description.icontains(term, autoescape=True),
            )
        )
    stmt = stmt.order_by(Product.id).offset(skip).limit(limit)
    return db.scalars(stmt).all()


client = TestClient(app)
for url in ["/products/search?q=LAPTOP", "/products/search?q=%20inch%20", "/products/search?q=laptop&limit=1&skip=1", "/products/search?q=a"]:
    r = client.get(url)
    body = r.json()
    result = [p["name"] for p in body] if r.status_code == 200 else body["detail"][0]["msg"]
    print(url, r.status_code, result)
```

Output:

```text
/products/search?q=LAPTOP 200 ['Lenovo IdeaPad Laptop', 'Laptop Sleeve', 'Backpack']
/products/search?q=%20inch%20 200 ['Lenovo IdeaPad Laptop', 'Laptop Sleeve']
/products/search?q=laptop&limit=1&skip=1 200 ['Laptop Sleeve']
/products/search?q=a 422 String should have at least 2 characters
```

LAPTOP in capitals still matches all three laptop items including the Backpack whose description mentions a laptop pocket. The spaces around inch are stripped. The one letter search is rejected by min_length because a single letter would match almost every row. The code uses select with db.scalars which is the SQLAlchemy 2.x style. The older db.query(Product).filter(...) still works.

---

## 7. Libraries & Ecosystem

- SQLAlchemy ilike, icontains and istartswith for case-insensitive matching. The autoescape option escapes percent and underscore.
- SQLAlchemy or_ and and_ to combine conditions across fields and words.
- PostgreSQL pg_trgm with a GIN index to speed up ILIKE '%term%' and add similarity search.
- PostgreSQL full text search with to_tsvector and to_tsquery for word based matching and ranking.
- Search engines such as Elasticsearch, OpenSearch and Meilisearch for typo tolerance, ranking and facets at large scale.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Matches how people type with partial words in any case.
- Needs no extra infrastructure because it runs in the existing database.
- Works together with pagination, sorting and filtering in a single query.
- Bound parameters keep it safe from SQL injection.

### 8.2 Limitations

- A leading percent sign cannot use a normal index so large tables are scanned on every search.
- There is no relevance ranking. A weak match in a description counts the same as a strong match in the name.
- No typo tolerance. lenvo does not find Lenovo.
- Searching many columns with OR conditions gets slower as you add columns.

### 8.3 Alternatives to consider

For medium tables on PostgreSQL add a pg_trgm GIN index on the searched columns so the same ILIKE query becomes fast. For word based search with ranking use PostgreSQL full text search. When you need typo tolerance, synonyms, faceted counts or ranking across millions of rows use a dedicated search engine and sync your data to it.

---

## 9. Best Practices

- Use icontains with autoescape=True so percent and underscore in user input match literally.
- Set min_length and max_length on q and reject a term that is blank after stripping.
- Cap the number of words you turn into conditions.
- Always paginate search results and return a total for the frontend.
- Add a tie-breaker such as id to the order so pages stay stable.
- Measure the query with EXPLAIN as the table grows and move to trigram indexes or a search engine when it gets slow.

---

## 10. Real Company Usage

The GitHub REST API exposes search as separate endpoints such as /search/repositories and /search/issues that take a q parameter. They return a total_count and a page of items ranked by a score. That design keeps search separate from the normal list endpoints which only filter.

PostgreSQL's own documentation recommends the pg_trgm extension with GIN or GiST indexes for speeding up LIKE and ILIKE searches with leading wildcards. Elasticsearch and OpenSearch are widely used for large catalogues because they support fuzzy queries for misspellings and relevance scoring out of the box.

---

## 11. Hands-on Project

Build a product search that splits the term into words. Every word must appear in the name or the description. It supports a category filter, returns the total and puts products whose name contains the first word ahead of products that only match in the description.

```python
from fastapi import FastAPI, Depends, Query, HTTPException
from fastapi.testclient import TestClient
from pydantic import BaseModel, ConfigDict
from sqlalchemy import create_engine, select, func, or_, and_, case, String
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
    description: Mapped[str] = mapped_column(String(500))
    category: Mapped[str] = mapped_column(String(50), index=True)


class ProductOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    name: str
    category: str


class SearchPage(BaseModel):
    total: int
    items: list[ProductOut]


Base.metadata.create_all(engine)
with SessionLocal() as db:
    db.add_all([
        Product(name="Backpack", description="Padded laptop pocket and rain cover", category="bags"),
        Product(name="Lenovo IdeaPad Laptop", description="14 inch thin and light", category="electronics"),
        Product(name="Laptop Sleeve", description="Fits 13 to 14 inch devices", category="bags"),
        Product(name="Gaming Laptop", description="RTX graphics and 16 GB RAM", category="electronics"),
        Product(name="Steel Bottle", description="Keeps water cold for 12 hours", category="kitchen"),
    ])
    db.commit()


def get_db():
    with SessionLocal() as db:
        yield db


MAX_WORDS = 5
app = FastAPI()


@app.get("/products/search", response_model=SearchPage)
def search_products(
    q: str = Query(min_length=2, max_length=100),
    category: str | None = Query(default=None),
    skip: int = Query(default=0, ge=0),
    limit: int = Query(default=10, ge=1, le=50),
    db: Session = Depends(get_db),
):
    words = q.split()[:MAX_WORDS]
    if not words:
        raise HTTPException(status_code=400, detail="Search term cannot be blank")
    word_conditions = [
        or_(
            Product.name.icontains(w, autoescape=True),
            Product.description.icontains(w, autoescape=True),
        )
        for w in words
    ]
    stmt = select(Product).where(and_(*word_conditions))
    if category is not None:
        stmt = stmt.where(Product.category == category)

    total = db.scalar(select(func.count()).select_from(stmt.subquery()))

    name_hit = case((Product.name.icontains(words[0], autoescape=True), 0), else_=1)
    page = stmt.order_by(name_hit, Product.id).offset(skip).limit(limit)
    return {"total": total, "items": db.scalars(page).all()}


client = TestClient(app)
urls = [
    "/products/search?q=laptop",
    "/products/search?q=laptop%2014",
    "/products/search?q=laptop&category=bags",
    "/products/search?q=  ",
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
/products/search?q=laptop -> 4 ['Lenovo IdeaPad Laptop', 'Laptop Sleeve', 'Gaming Laptop', 'Backpack']
/products/search?q=laptop%2014 -> 2 ['Lenovo IdeaPad Laptop', 'Laptop Sleeve']
/products/search?q=laptop&category=bags -> 2 ['Laptop Sleeve', 'Backpack']
/products/search?q=   -> 400 Search term cannot be blank
```

For laptop the Backpack comes last because only its description matches. The case() expression gives name matches a lower sort value and Product.id breaks ties. laptop 14 needs both words so Gaming Laptop drops out. A term of only spaces passes min_length but has no words so the endpoint rejects it with 400. Without that check words[0] would crash. Now try this yourself. Add a brand column to the search. Return the matched field in each item. Cap the result with limit=1 and check that total stays the same.

---

## 12. Production Tips & Debugging

- If search is slow run EXPLAIN on the query. A sequential scan on a big table means it is time for a trigram index.
- Test with messy input such as mixed case, extra spaces, percent signs, underscores and Hindi or other non English text.
- Log slow search terms. They show what users want and which queries need better indexes.
- Watch for empty result pages and consider suggesting nearby filters instead of showing nothing.
- Keep search on a read replica when it starts competing with writes on the primary database.

> **Note**
> 
> Returning every match with no limit. A broad term like a or the can match most of the table and the endpoint suddenly sends megabytes of JSON. Always set min_length on q and paginate the results.

---

## 13. Summary

Searching finds rows that contain the user's text anywhere in chosen fields regardless of case. In SQLAlchemy it is built with icontains or ilike combined with or_ across fields and and_ across words, then paginated like any list.

- Use icontains with autoescape=True to handle percent and underscore safely.
- Validate the term length and reject blank terms.
- Always paginate search results.
- Move to pg_trgm, full text search or a search engine when the table grows or ranking matters.
- This completes the Pagination and Filtering module. The next module covers Logging starting with Python's built in logging library.

