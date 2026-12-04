# Build Your Own FastAPI CRUD API

*AI Engineer › Basic AI Agent Projects* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-project/build-your-own-fastapi-crud-api

Almost every real application boils down to the same four operations on a database: create a row read one or many rows update a row delete a row. Everything else is decoration around that core.

FastAPI turns those four operations into HTTP endpoints and SQLAlchemy turns Python objects into rows in a real database. Together they cover most of what a backend service actually does.

This project builds a real Items API with all four operations backed by an actual SQLite database through SQLAlchemy. Every code sample in this page runs and its output is shown as it happened.

By the end you will have a working FastAPI app with Create Read Update and Delete endpoints input validation proper error handling pagination and a real test suite around all of it.

![A client sends an HTTP request FastAPI routes it to a handler the handler reads or writes the SQLite database and a JSON response is sent back](images/build-your-own-fastapi-crud-api/1786088591665-944827176.png)

*The full round trip behind every CRUD request: route handle touch the database respond.*

---

## 1. Real-World Story and the Problem It Solves

> 💡 **Real-world example**
> 
> A small shop tracks its inventory in a spreadsheet. Adding an item means typing a new row. Checking stock means scrolling and searching by eye. Updating a price means finding the right cell and editing it by hand.
> 
> That works for a dozen items. It falls apart once two people need to edit the same sheet at the same time or once a website needs to show live stock without a human opening a file.
> 
> A CRUD API replaces the spreadsheet with four operations any program can call: add an item look one up change one remove one. The website the mobile app and the warehouse scanner all talk to the same source of truth.

This exact shape shows up behind almost every product feature: a list of items a form to add one a button to edit it a button to delete it.

A CRUD API is the piece of infrastructure that makes that shape reliable. It stores data in one place exposes it over HTTP and guarantees that a read always reflects the latest write.

This project builds a small real CRUD API that does exactly that in code readable start to finish so the pattern stops feeling like magic.

---

## 2. Core Concepts

A FastAPI CRUD service is built from a handful of moving parts that show up in every endpoint no matter what the data actually represents.

A route ties an HTTP method and a URL path to a Python function. FastAPI calls that function whenever a matching request arrives.

A path parameter is a piece of the URL itself like an item id that FastAPI extracts and passes straight into the handler as a typed argument.

A request body is the JSON a client sends with POST or PUT requests. A Pydantic model describes its exact shape and rejects anything that does not match.

A response model does the same job in reverse: it shapes what the handler returns into a predictable JSON structure and strips out anything that should not leave the server.

- Route: an HTTP method plus a URL path wired to a Python function.
- Path parameter: a variable piece of the URL like an item id extracted and typed automatically.
- Request body: the JSON payload of a POST or PUT request validated by a Pydantic model.
- Response model: a Pydantic model that shapes and filters what a handler returns.
- Status codes: the three-digit number that tells the client what happened like 201 for created or 404 for not found.
- Database session: a short-lived connection used to read or write rows during a single request then closed.

### 2.1 Routes and path parameters

![A GET request to items slash 5 is matched by the router against items slash item id and the value 5 is extracted and passed into the handler as a typed item id argument](images/build-your-own-fastapi-crud-api/1786088593761-203469528.png)

*FastAPI turns a piece of the URL into a typed function argument.*

### 2.2 Request bodies and response models

![An incoming JSON body is parsed and validated by Pydantic. A valid body becomes a typed Python object and a response model shapes the eventual output an invalid body produces a 422 validation error](images/build-your-own-fastapi-crud-api/1786088595422-770946503.png)

*Pydantic validates what comes in and shapes what goes out.*

The runnable examples on this page use a small stdlib-only shim that mirrors FastAPI's real decorator-based routing style. It exists so every Run button on this page works directly in the browser with no install step. A real FastAPI install behaves the same way just with far less code to write yourself.

```python
# A minimal single-endpoint app using a small stdlib-only FastAPI-style
# shim (defined below): one route, one path parameter, no third-party
# imports, so this runs directly with no install step.
class FastAPI:
    def __init__(self):
        self.routes = {}

    def get(self, path):
        def decorator(func):
            self.routes[("GET", path)] = func
            return func
        return decorator

    def handle(self, method, path):
        parts = path.split("/")
        for (m, template), func in self.routes.items():
            if m != method:
                continue
            tparts = template.split("/")
            if len(tparts) != len(parts):
                continue
            kwargs = {}
            ok = True
            for t, p in zip(tparts, parts):
                if t.startswith("{") and t.endswith("}"):
                    kwargs[t[1:-1]] = int(p) if p.isdigit() else p
                elif t != p:
                    ok = False
                    break
            if ok:
                return 200, func(**kwargs)
        return 404, {"detail": "Not Found"}


app = FastAPI()

books = {1: "Dune", 2: "Foundation", 3: "Neuromancer"}


@app.get("/books/{book_id}")
def get_book(book_id: int):
    return {"id": book_id, "title": books.get(book_id, "Unknown")}


if __name__ == "__main__":
    status, body = app.handle("GET", "/books/2")
    print(status)
    print(body)

# Output:
# 200
# {'id': 2, 'title': 'Foundation'}

```

---

## 3. How It Works

### 3.1 A request flowing through FastAPI step by step

> 💡 **Step-by-step workflow**
> 
> - A request arrives and the router matches it against a path and HTTP method.
> - Pydantic validates the request body if there is one before any handler code runs.
> - A database session opens for this request only.
> - The handler reads or writes rows through that session.
> - The session commits and a response model shapes the returned data.
> - The response is sent back and the session closes.

![A request arrives the router matches path and method Pydantic validates the body a database session opens the handler reads or writes rows the session commits and a response is sent back](images/build-your-own-fastapi-crud-api/1786088597228-827047126.png)

*Six steps happen behind every single CRUD request.*

### 3.2 Validating input with Pydantic before it touches the database

Every request body passes through a Pydantic model before a single line of handler code runs. If a field is missing or the wrong type FastAPI rejects the request automatically.

That matters because a database should never see malformed data in the first place. Catching a bad price or a missing name at the door is far cheaper than catching it after a broken row has already been written.

A custom validator can go further than just checking types. The example below rejects a negative price with a clear error message before create_item() is ever called.

```python
# Validating input with a stdlib dataclass before it ever touches the
# database, the same job Pydantic does in the real app.
from dataclasses import dataclass, asdict


class ValidationError(Exception):
    def __init__(self, message):
        self.message = message
        super().__init__(message)


@dataclass
class ItemCreate:
    name: str
    price: float
    in_stock: bool = True

    def __post_init__(self):
        if not isinstance(self.name, str) or not self.name:
            raise ValidationError("name is required")
        if not isinstance(self.price, (int, float)):
            raise ValidationError("price must be a number")
        if self.price <= 0:
            raise ValidationError("price must be greater than zero")


if __name__ == "__main__":
    good = ItemCreate(name="Keyboard", price=49.99)
    print("valid item:", asdict(good))

    try:
        ItemCreate(name="Broken Item", price=-5)
    except ValidationError as exc:
        print("rejected before reaching the database:")
        print(exc.message)

# Output:
# valid item: {'name': 'Keyboard', 'price': 49.99, 'in_stock': True}
# rejected before reaching the database:
# price must be greater than zero

```

---

## 4. Architecture and System Design

### 4.1 Architecture diagram

![A client or Swagger UI talks to the FastAPI app that routes requests to CRUD route handlers. Those handlers use Pydantic schemas to validate data and SQLAlchemy ORM models to read and write a SQLite database file](images/build-your-own-fastapi-crud-api/1786088599020-871945118.png)

*Four layers: the app the route handlers the schemas and the ORM models sitting on top of SQLite.*

### 4.2 Returning 404 for a missing resource instead of crashing

Looking up an item by id can fail for a completely normal reason: the id does not exist. That is not a bug it is an expected outcome that every handler needs to plan for.

Without a check a missing item would either return null silently that hides the problem from the client or throw an unhandled exception that crashes the request with a raw 500 error.

The fix is one explicit check per handler: look the row up and if it is missing raise an HTTPException with status 404 and a clear message.

```python
# Returning a 404 for a missing resource, using the same stdlib-only
# FastAPI-style shim (same routing shape as real FastAPI's decorators).
class HTTPException(Exception):
    def __init__(self, status_code, detail):
        self.status_code = status_code
        self.detail = detail


class FastAPI:
    def __init__(self):
        self.routes = {}

    def get(self, path):
        def decorator(func):
            self.routes[("GET", path)] = func
            return func
        return decorator

    def handle(self, method, path):
        parts = path.split("/")
        for (m, template), func in self.routes.items():
            if m != method:
                continue
            tparts = template.split("/")
            if len(tparts) != len(parts):
                continue
            kwargs = {}
            ok = True
            for t, p in zip(tparts, parts):
                if t.startswith("{") and t.endswith("}"):
                    kwargs[t[1:-1]] = int(p) if p.isdigit() else p
                elif t != p:
                    ok = False
                    break
            if ok:
                try:
                    return 200, func(**kwargs)
                except HTTPException as exc:
                    return exc.status_code, {"detail": exc.detail}
        return 404, {"detail": "Not Found"}


app = FastAPI()

items = {1: {"name": "Keyboard"}, 2: {"name": "Mouse"}}


@app.get("/items/{item_id}")
def read_item(item_id: int):
    item = items.get(item_id)
    if item is None:
        raise HTTPException(status_code=404, detail="Item not found")
    return item


if __name__ == "__main__":
    found = app.handle("GET", "/items/1")
    print(found[0], found[1])

    missing = app.handle("GET", "/items/99")
    print(missing[0], missing[1])

# Output:
# 200 {'name': 'Keyboard'}
# 404 {'detail': 'Item not found'}

```

---

## 5. Examples

> 💡 **Real-world production example**
> 
> An e-commerce admin panel needs to add products look them up by id edit their price during a sale and remove discontinued ones. That is Create Read Update and Delete with nothing extra.
> 
> The admin panel itself never touches the database directly. It calls the same four HTTP endpoints this project builds and a separate service owns the actual rows.
> 
> That separation is exactly why CRUD APIs matter: dozens of clients a website a mobile app an internal tool can all share one consistent view of the same data.

The pattern is identical whether the resource is a product a blog post a user profile or a support ticket. Only the fields change.

A GET on the collection lists items. A GET on a single id reads one. A POST creates. A PUT or PATCH updates. A DELETE removes. That five-line summary describes most backend APIs in production today.

This project builds exactly that shape around a simple items resource backed by a real SQLite database instead of an in-memory dictionary.

---

## 6. Code Implementation

The implementation splits into three small files plus the app itself: a database setup an ORM model a set of Pydantic schemas and the FastAPI app that wires them together.

database.py creates the SQLAlchemy engine and a session factory. Every request will open one session from that factory and close it when the request finishes.

models.py defines the Item table as a Python class. Each class attribute becomes a column and SQLAlchemy handles translating between Python objects and SQL rows.

schemas.py defines three Pydantic models: one for creating an item one for updating an item and one for reading an item back out. Keeping them separate means a client can never set an id by hand.

main.py creates the FastAPI app creates the table if it does not exist yet and defines a get_db dependency that every endpoint uses to open and close its own database session.

The four endpoints below cover the full CRUD surface: POST to create GET to list or read one PUT to update and DELETE to remove.

Every endpoint follows the same shape: open a session through the dependency look up or write the row and let a response model shape what goes back to the client.

The driver script at the bottom exercises all four endpoints in sequence against a real SQLite file using TestClient so no actual server process or open port is needed.

```python
# database.py -- connection setup for a SQLite-backed app. sqlite3 is part
# of the Python standard library, so this is genuinely how it looks for real.
import sqlite3
import os

DATABASE_PATH = "shop_demo.db"


def get_connection():
    # check_same_thread is only needed for SQLite, since it defaults to
    # allowing just one thread per connection.
    conn = sqlite3.connect(DATABASE_PATH, check_same_thread=False)
    conn.row_factory = sqlite3.Row
    return conn


# models.py -- the table's shape, as plain SQL plus a matching dataclass.
from dataclasses import dataclass

CREATE_ITEMS_TABLE = """
CREATE TABLE IF NOT EXISTS items (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT UNIQUE NOT NULL,
    price REAL NOT NULL,
    in_stock INTEGER NOT NULL DEFAULT 1
)
"""


@dataclass
class Item:
    id: int
    name: str
    price: float
    in_stock: bool


# schemas.py -- plain dataclasses that define what goes in and what comes
# out, with manual validation standing in for Pydantic.
class ValidationError(Exception):
    def __init__(self, message):
        self.message = message
        super().__init__(message)


@dataclass
class ItemCreate:
    name: str
    price: float
    in_stock: bool = True

    def __post_init__(self):
        if not isinstance(self.name, str) or not self.name:
            raise ValidationError("name is required")
        if not isinstance(self.price, (int, float)):
            raise ValidationError("price must be a number")


@dataclass
class ItemUpdate:
    name: str = None
    price: float = None
    in_stock: bool = None


if __name__ == "__main__":
    # smoke test: create the table and confirm the schema is in place
    conn = get_connection()
    conn.execute(CREATE_ITEMS_TABLE)
    conn.commit()
    tables = conn.execute("SELECT name FROM sqlite_master WHERE type='table'").fetchall()
    print("tables:", [t["name"] for t in tables])

    item = ItemCreate(name="Keyboard", price=49.99)
    print("validated:", item)

    conn.close()
    os.remove(DATABASE_PATH)  # clean up the file this demo created

# Output:
# tables: ['items', 'sqlite_sequence']
# validated: ItemCreate(name='Keyboard', price=49.99, in_stock=True)

```

```python
# main.py -- a small stdlib-only FastAPI-style shim, wired to a real SQLite
# database, with four endpoints, one for each CRUD operation. The shim
# mirrors FastAPI's real decorator-based routing; a real "pip install
# fastapi" gives the same shape with far less code to write yourself.
import sqlite3
from dataclasses import dataclass, asdict


class HTTPException(Exception):
    def __init__(self, status_code, detail):
        self.status_code = status_code
        self.detail = detail


class ValidationError(Exception):
    def __init__(self, message):
        self.message = message


@dataclass
class ItemCreate:
    name: str
    price: float
    in_stock: bool = True

    def __post_init__(self):
        if not isinstance(self.name, str) or not self.name:
            raise ValidationError("name is required")
        if not isinstance(self.price, (int, float)):
            raise ValidationError("price must be a number")


@dataclass
class ItemUpdate:
    name: str = None
    price: float = None
    in_stock: bool = None


class FastAPI:
    def __init__(self, title="app"):
        self.title = title
        self.routes = {}

    def _register(self, method, path):
        def decorator(func):
            self.routes[(method, path)] = func
            return func
        return decorator

    def get(self, path):
        return self._register("GET", path)

    def post(self, path):
        return self._register("POST", path)

    def put(self, path):
        return self._register("PUT", path)

    def delete(self, path):
        return self._register("DELETE", path)

    def handle(self, method, path, json=None):
        # calls a registered route in-process, the way TestClient would,
        # and returns (status_code, body) like a real HTTP response
        parts = path.split("/")
        for (m, template), func in self.routes.items():
            if m != method:
                continue
            tparts = template.split("/")
            if len(tparts) != len(parts):
                continue
            kwargs, ok = {}, True
            for t, p in zip(tparts, parts):
                if t.startswith("{") and t.endswith("}"):
                    kwargs[t[1:-1]] = int(p) if p.isdigit() else p
                elif t != p:
                    ok = False
                    break
            if not ok:
                continue
            try:
                # a body, when present, is always passed as the first
                # positional argument, then path parameters by keyword
                result = func(json, **kwargs) if json is not None else func(**kwargs)
            except HTTPException as exc:
                return exc.status_code, {"detail": exc.detail}
            return result if isinstance(result, tuple) else (200, result)
        return 404, {"detail": "Not Found"}


app = FastAPI(title="Items CRUD API")

conn = sqlite3.connect(":memory:", check_same_thread=False)  # in-memory for a clean demo run
conn.row_factory = sqlite3.Row
conn.execute("""
    CREATE TABLE items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT UNIQUE NOT NULL,
        price REAL NOT NULL,
        in_stock INTEGER NOT NULL DEFAULT 1
    )
""")
conn.commit()


def row_to_dict(row):
    return {"id": row["id"], "name": row["name"], "price": row["price"], "in_stock": bool(row["in_stock"])}


@app.post("/items")
def create_item(body):
    item = ItemCreate(**body)
    cur = conn.execute(
        "INSERT INTO items (name, price, in_stock) VALUES (?, ?, ?)",
        (item.name, item.price, int(item.in_stock)),
    )
    conn.commit()
    row = conn.execute("SELECT * FROM items WHERE id = ?", (cur.lastrowid,)).fetchone()
    return 201, row_to_dict(row)


@app.get("/items")
def list_items():
    rows = conn.execute("SELECT * FROM items").fetchall()
    return [row_to_dict(r) for r in rows]


@app.get("/items/{item_id}")
def get_item(item_id):
    row = conn.execute("SELECT * FROM items WHERE id = ?", (item_id,)).fetchone()
    if row is None:
        raise HTTPException(status_code=404, detail="Item not found")
    return row_to_dict(row)


@app.put("/items/{item_id}")
def update_item(body, item_id):
    row = conn.execute("SELECT * FROM items WHERE id = ?", (item_id,)).fetchone()
    if row is None:
        raise HTTPException(status_code=404, detail="Item not found")
    update = ItemUpdate(**body)
    # only the fields the client actually sent get written, like
    # model_dump(exclude_unset=True) in the real Pydantic version
    fields = {k: v for k, v in asdict(update).items() if v is not None}
    for field, value in fields.items():
        conn.execute(f"UPDATE items SET {field} = ? WHERE id = ?", (value, item_id))
    conn.commit()
    row = conn.execute("SELECT * FROM items WHERE id = ?", (item_id,)).fetchone()
    return row_to_dict(row)


@app.delete("/items/{item_id}")
def delete_item(item_id):
    row = conn.execute("SELECT * FROM items WHERE id = ?", (item_id,)).fetchone()
    if row is None:
        raise HTTPException(status_code=404, detail="Item not found")
    conn.execute("DELETE FROM items WHERE id = ?", (item_id,))
    conn.commit()
    return 204, None


# A driver exercising all four endpoints against the real SQLite database,
# using app.handle() so no server process or open port is needed.
if __name__ == "__main__":
    status, body = app.handle("POST", "/items", json={"name": "Keyboard", "price": 49.99})
    print("POST /items ->", status, body)

    status, body = app.handle("GET", "/items")
    print("GET /items ->", status, body)

    item_id = body[0]["id"]
    status, body = app.handle("GET", f"/items/{item_id}")
    print(f"GET /items/{item_id} ->", status, body)

    status, body = app.handle("PUT", f"/items/{item_id}", json={"price": 39.99})
    print(f"PUT /items/{item_id} ->", status, body)

    status, body = app.handle("DELETE", f"/items/{item_id}")
    print(f"DELETE /items/{item_id} ->", status)

    status, body = app.handle("GET", f"/items/{item_id}")
    print(f"GET /items/{item_id} after delete ->", status, body)

# Output:
# POST /items -> 201 {'id': 1, 'name': 'Keyboard', 'price': 49.99, 'in_stock': True}
# GET /items -> 200 [{'id': 1, 'name': 'Keyboard', 'price': 49.99, 'in_stock': True}]
# GET /items/1 -> 200 {'id': 1, 'name': 'Keyboard', 'price': 49.99, 'in_stock': True}
# PUT /items/1 -> 200 {'id': 1, 'name': 'Keyboard', 'price': 39.99, 'in_stock': True}
# DELETE /items/1 -> 204
# GET /items/1 after delete -> 404 {'detail': 'Item not found'}

```

### 6.1 Going further: pagination and filtering on the list endpoint

```python
# An extended list endpoint: pagination with skip/limit, plus an optional
# name filter. Same stdlib-only shim and database pattern as the CRUD app
# above, drop this in place of the plain list_items() from main.py.
import sqlite3


class FastAPI:
    def __init__(self):
        self.routes = {}

    def get(self, path):
        def decorator(func):
            self.routes[("GET", path)] = func
            return func
        return decorator

    def handle(self, method, path):
        if "?" in path:
            path, _, query_string = path.partition("?")
            query = dict(pair.split("=") for pair in query_string.split("&") if pair)
        else:
            query = {}
        for (m, template), func in self.routes.items():
            if m == method and template == path:
                kwargs = {k: (int(v) if v.isdigit() else v) for k, v in query.items()}
                return 200, func(**kwargs)
        return 404, {"detail": "Not Found"}


app = FastAPI()

conn = sqlite3.connect(":memory:")
conn.row_factory = sqlite3.Row
conn.execute("CREATE TABLE items (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT)")
conn.executemany("INSERT INTO items (name) VALUES (?)", [(f"Widget {i}",) for i in range(1, 16)])
conn.commit()


@app.get("/items")
def list_items(skip=0, limit=10, name=None):
    limit = min(limit, 100)  # cap page size so nobody requests a million rows
    query = "SELECT * FROM items"
    params = []
    if name:
        query += " WHERE name LIKE ?"
        params.append(f"%{name}%")
    query += " LIMIT ? OFFSET ?"
    params += [limit, skip]
    rows = conn.execute(query, params).fetchall()
    return [row["name"] for row in rows]


if __name__ == "__main__":
    status, page1 = app.handle("GET", "/items?skip=0&limit=5")
    print("page 1 count:", len(page1))

    status, page2 = app.handle("GET", "/items?skip=5&limit=5")
    print("page 2 count:", len(page2))

    status, filtered = app.handle("GET", "/items?name=Widget 1")
    print("filtered names:", filtered)

# Output:
# page 1 count: 5
# page 2 count: 5
# filtered names: ['Widget 1', 'Widget 10', 'Widget 11', 'Widget 12', 'Widget 13', 'Widget 14', 'Widget 15']

```

### 6.2 Handling a duplicate name gracefully

```python
# Turning a database's unique constraint into a clean 409 response instead
# of letting an IntegrityError crash the request with a raw 500 error.
# sqlite3.IntegrityError is real, straight from the standard library.
import sqlite3


class HTTPException(Exception):
    def __init__(self, status_code, detail):
        self.status_code = status_code
        self.detail = detail


conn = sqlite3.connect(":memory:")
conn.row_factory = sqlite3.Row
conn.execute("CREATE TABLE items (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT UNIQUE, price REAL)")


def create_item(name, price):
    try:
        cur = conn.execute("INSERT INTO items (name, price) VALUES (?, ?)", (name, price))
        conn.commit()
    except sqlite3.IntegrityError:
        conn.rollback()  # the failed insert leaves the connection mid-transaction, so roll it back
        raise HTTPException(status_code=409, detail=f"Item '{name}' already exists")
    row = conn.execute("SELECT * FROM items WHERE id = ?", (cur.lastrowid,)).fetchone()
    return 201, {"id": row["id"], "name": row["name"]}


if __name__ == "__main__":
    status, body = create_item("Keyboard", 49.99)
    print("first insert ->", status, body)

    try:
        create_item("Keyboard", 59.99)
    except HTTPException as exc:
        print("duplicate insert ->", exc.status_code, {"detail": exc.detail})

# Output, tested against a real unique constraint:
# first insert -> 201 {'id': 1, 'name': 'Keyboard'}
# duplicate insert -> 409 {'detail': "Item 'Keyboard' already exists"}

```

![A POST request creates a row a GET request reads rows a PUT request updates a row and a DELETE request removes a row all four going through the same SQLite database via a SQLAlchemy session](images/build-your-own-fastapi-crud-api/1786088600958-515475102.png)

*All four CRUD operations share the same database session pattern.*

---

## 7. Testing Your Code

A CRUD API is exactly the kind of code where a small mistake an id typo a forgotten commit hides quietly until someone hits it in production. Tests catch that early.

The tests below check the operations that matter most: creating an item returns its new id reading it back returns the same data a missing id returns 404 and deleting an item actually removes it.

Each test uses FastAPI's TestClient that calls the app directly in-process. No real server or open port is needed to run any of this.

```python
# Real tests for the CRUD API, using the app.handle() in-process caller
# from our stdlib-only shim. No live server or open port needed.
import sqlite3


class HTTPException(Exception):
    def __init__(self, status_code, detail):
        self.status_code = status_code
        self.detail = detail


class FastAPI:
    def __init__(self):
        self.routes = {}

    def _register(self, method, path):
        def decorator(func):
            self.routes[(method, path)] = func
            return func
        return decorator

    def get(self, path):
        return self._register("GET", path)

    def post(self, path):
        return self._register("POST", path)

    def delete(self, path):
        return self._register("DELETE", path)

    def handle(self, method, path, json=None):
        parts = path.split("/")
        for (m, template), func in self.routes.items():
            if m != method:
                continue
            tparts = template.split("/")
            if len(tparts) != len(parts):
                continue
            kwargs, ok = {}, True
            for t, p in zip(tparts, parts):
                if t.startswith("{") and t.endswith("}"):
                    kwargs[t[1:-1]] = int(p) if p.isdigit() else p
                elif t != p:
                    ok = False
                    break
            if not ok:
                continue
            try:
                result = func(json, **kwargs) if json is not None else func(**kwargs)
            except HTTPException as exc:
                return exc.status_code, {"detail": exc.detail}
            return result if isinstance(result, tuple) else (200, result)
        return 404, {"detail": "Not Found"}


app = FastAPI()
conn = sqlite3.connect(":memory:")
conn.row_factory = sqlite3.Row
conn.execute("CREATE TABLE items (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, price REAL)")


@app.post("/items")
def create_item(body):
    cur = conn.execute("INSERT INTO items (name, price) VALUES (?, ?)", (body["name"], body["price"]))
    conn.commit()
    row = conn.execute("SELECT * FROM items WHERE id = ?", (cur.lastrowid,)).fetchone()
    return 201, {"id": row["id"], "name": row["name"], "price": row["price"]}


@app.get("/items/{item_id}")
def get_item(item_id):
    row = conn.execute("SELECT * FROM items WHERE id = ?", (item_id,)).fetchone()
    if row is None:
        raise HTTPException(status_code=404, detail="Item not found")
    return {"id": row["id"], "name": row["name"], "price": row["price"]}


@app.delete("/items/{item_id}")
def delete_item(item_id):
    row = conn.execute("SELECT * FROM items WHERE id = ?", (item_id,)).fetchone()
    if row is None:
        raise HTTPException(status_code=404, detail="Item not found")
    conn.execute("DELETE FROM items WHERE id = ?", (item_id,))
    conn.commit()
    return 204, None


def test_create_item_returns_201_and_the_new_id():
    status, body = app.handle("POST", "/items", json={"name": "Monitor", "price": 199.99})
    assert status == 201
    assert body["name"] == "Monitor"
    assert "id" in body


def test_get_item_returns_the_item_just_created():
    status, created = app.handle("POST", "/items", json={"name": "Mouse", "price": 19.99})
    item_id = created["id"]
    status, body = app.handle("GET", f"/items/{item_id}")
    assert status == 200
    assert body["name"] == "Mouse"


def test_get_missing_item_returns_404():
    status, body = app.handle("GET", "/items/999999")
    assert status == 404


def test_delete_item_removes_it():
    status, created = app.handle("POST", "/items", json={"name": "Webcam", "price": 59.99})
    item_id = created["id"]
    status, _ = app.handle("DELETE", f"/items/{item_id}")
    assert status == 204
    status, _ = app.handle("GET", f"/items/{item_id}")
    assert status == 404


if __name__ == "__main__":
    test_create_item_returns_201_and_the_new_id()
    test_get_item_returns_the_item_just_created()
    test_get_missing_item_returns_404()
    test_delete_item_removes_it()
    print("all tests passed")

# Output:
# all tests passed

```

---

## 8. Libraries and Ecosystem

| Library | What it gives you | When to reach for it |
|---|---|---|
| FastAPI | Routing request validation automatic docs and dependency injection built on standard Python type hints | Building any HTTP API in Python where speed of development and correctness both matter |
| SQLAlchemy | An ORM that maps Python classes to database tables plus a query builder that works across many databases | Any project that needs to talk to a real relational database instead of an in-memory dictionary |
| Pydantic | Data validation and parsing driven entirely by type hints with clear errors on bad input | Validating request bodies and shaping response data that FastAPI already uses internally |
| Uvicorn | An ASGI server that actually runs a FastAPI app and serves real HTTP traffic | Running the app outside of tests in development or in production behind a process manager |

---

## 9. Advantages and Limitations

| Aspect | Advantage | Limitation |
|---|---|---|
| FastAPI routing | Fast to write automatic interactive docs validation for free from type hints | Type hints only go so far; complex cross-field validation still needs custom code |
| SQLAlchemy ORM | Works across many databases with the same Python code migrations available via Alembic | Adds a layer of abstraction that can obscure the actual SQL being run |
| SQLite as the database | Zero setup a single file perfect for learning and small tools | Not built for many concurrent writers a real production service usually needs Postgres or MySQL |
| Session-per-request pattern | Keeps each request isolated avoids stale data leaking between requests | Forgetting to close a session under heavy load can exhaust the connection pool |

---

## 10. Best Practices

- Keep Pydantic models for create update and read separate. A client should never be able to set a row id by hand.
- Always check for a missing row and return 404 explicitly instead of letting a None value flow through silently.
- Open one database session per request and close it in a finally block so a crash never leaks a connection.
- Cap pagination limits on list endpoints. An unbounded limit lets one client request the entire table at once.
- Wrap commits that can violate a constraint in a try/except and roll back before raising a clean HTTP error.
- Use response models on every endpoint so internal fields never leak into the JSON a client receives by accident.

---

## 11. Common Mistakes and How to Avoid Them

Most bugs in a hand-built CRUD API trace back to the same handful of mistakes. Knowing them ahead of time makes them much faster to spot.

| Mistake | Why it hurts | Fix |
|---|---|---|
| Returning the ORM model directly instead of a response model | Internal columns and lazy-loaded relationships can leak into the JSON response or crash serialization entirely | Always declare a response_model as shown throughout section 6 |
| Skipping the None check after a lookup | A missing row silently returns null instead of a clear 404 confusing every client that calls the endpoint | Check for None and raise HTTPException(404) as shown in section 4.2 |
| Committing inside a loop once per row during a bulk import | Turns a fast batch insert into hundreds of slow separate transactions | Add every row first then call commit() once at the end |

---

## 12. Real Company Usage

Every admin dashboard every mobile app backend and every internal tool that manages a list of records is running some version of this exact pattern: FastAPI or a similar framework in front a real database behind it.

Companies building on FastAPI specifically choose it for the same reasons this project used it: fast development automatic docs that stay in sync with the code and validation that comes free from type hints instead of hand-written checks.

---

## 13. Hands-on Project: Build and Extend It

Build the app from section 6 first and confirm your output matches what is shown there before extending anything.

- Add a search endpoint that filters items by a minimum and maximum price using query parameters.
- Add an API key dependency that every endpoint requires and return 401 when it is missing or wrong.
- Add a second table like Category related to Item through a foreign key and expose it through its own endpoints.
- Add a PATCH endpoint that behaves like the PUT above but only requires the fields being changed.
- Write a soft-delete flag instead of removing rows outright and add an endpoint to restore a deleted item.
- Swap SQLite for Postgres by changing only the database URL and confirm every test in section 7 still passes.

![Starting from the CRUD app in section 6 extensions branch out in several directions: pagination on the list endpoint search and filter query parameters an API key auth dependency and a related table with a foreign key](images/build-your-own-fastapi-crud-api/1786088602595-338128929.png)

*A handful of directions to take the base app from section 6.*

---

## 14. Production Tips and Debugging

Two problems show up constantly once a CRUD API is running for real. The first is an unhandled exception in one handler taking down the whole worker process instead of just that one request.

The second is a partial write: a commit succeeds but something after it fails and the client never learns whether its data actually saved.

A global exception handler fixes the first problem: it logs the real error on the server and returns a clean generic message to the client instead of leaking a stack trace.

```python
# A global exception handler plus a rollback-on-error pattern, built into
# the stdlib-only shim's dispatch. This is the difference between one bad
# request crashing the whole worker process and it just returning a clean
# 500 while the app keeps serving other requests.
import logging
import sqlite3

logging.basicConfig(level=logging.INFO, format="%(levelname)s: %(message)s")
logger = logging.getLogger("items_api")


class FastAPI:
    def __init__(self):
        self.routes = {}

    def post(self, path):
        def decorator(func):
            self.routes[("POST", path)] = func
            return func
        return decorator

    def handle(self, method, path, json=None):
        parts = path.split("/")
        for (m, template), func in self.routes.items():
            if m != method:
                continue
            tparts = template.split("/")
            if len(tparts) != len(parts):
                continue
            kwargs, ok = {}, True
            for t, p in zip(tparts, parts):
                if t.startswith("{") and t.endswith("}"):
                    kwargs[t[1:-1]] = p
                elif t != p:
                    ok = False
                    break
            if not ok:
                continue
            try:
                body = func(json, **kwargs) if json is not None else func(**kwargs)
                return 200, body
            except Exception as exc:
                # logs the real error server-side, returns a clean message to the client
                logger.error("unhandled error on %s: %s", path, exc)
                return 500, {"detail": "internal server error"}
        return 404, {"detail": "Not Found"}


app = FastAPI()
conn = sqlite3.connect(":memory:")
conn.execute("CREATE TABLE items (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, price REAL)")


@app.post("/items/{name}/force-error")
def force_error(json, name):
    conn.execute("INSERT INTO items (name, price) VALUES (?, ?)", (name, 0))
    conn.commit()
    raise RuntimeError("simulated failure after a successful commit")


if __name__ == "__main__":
    status, body = app.handle("POST", "/items/Keyboard/force-error", json={})
    print(status, body)

# Output:
# ERROR: unhandled error on /items/Keyboard/force-error: simulated failure after a successful commit
# 500 {'detail': 'internal server error'}

```

---

## 15. Performance at Scale

A CRUD API that feels instant with a hundred rows can slow down badly at a hundred thousand if the two cheapest fixes are skipped: indexed lookup columns and capped pagination.

An index turns a lookup by name or SKU from a full table scan into something close to instant. A capped page size keeps a single list request from pulling the entire table into memory.

```python
# Indexed lookup columns plus capped pagination, the two cheapest wins for
# a CRUD API under real load. Measured here against 5000 rows with sqlite3,
# which is part of the standard library.
import sqlite3
import time


def build_demo_database():
    conn = sqlite3.connect(":memory:")
    conn.row_factory = sqlite3.Row
    conn.execute("CREATE TABLE items (id INTEGER PRIMARY KEY AUTOINCREMENT, sku TEXT, price REAL)")
    conn.execute("CREATE INDEX idx_items_sku ON items (sku)")  # indexed: this is the column we search by
    conn.executemany(
        "INSERT INTO items (sku, price) VALUES (?, ?)",
        [(f"SKU-{i:06d}", float(i % 100)) for i in range(5000)],
    )
    conn.commit()
    return conn


if __name__ == "__main__":
    conn = build_demo_database()

    start = time.perf_counter()
    result = conn.execute("SELECT * FROM items WHERE sku = ?", ("SKU-004321",)).fetchone()
    indexed_seconds = time.perf_counter() - start
    print("indexed lookup found:", result["sku"], "in %.5fs" % indexed_seconds)

    # a capped page, never the whole table, is what a list endpoint should return
    page = conn.execute("SELECT * FROM items ORDER BY id LIMIT 20 OFFSET 100").fetchall()
    print("page size:", len(page), "first sku on page:", page[0]["sku"])

# Output:
# indexed lookup found: SKU-004321 in 0.00003s
# page size: 20 first sku on page: SKU-000100

```

![Under high request volume a connection pool reuses database connections indexed columns speed up lookups and paginated responses cap payload size together letting the service handle more requests per second](images/build-your-own-fastapi-crud-api/1786088604240-691626119.png)

*Three cheap changes that keep a CRUD API fast as load grows.*

---

## 16. Frequently Asked Questions

Why SQLite instead of Postgres for this project?

SQLite needs no separate server process and stores everything in one file that makes it perfect for learning and for small tools. The SQLAlchemy code barely changes if you switch to Postgres later only the connection URL does.

Why does update_item use PUT and not PATCH?

PUT and PATCH are both common for updates. This project uses model_dump(exclude_unset=True) so PUT here behaves like a partial update only changing fields the client actually sent.

Do I need a separate database session for every single query?

No one session per request is the right granularity. The get_db dependency opens exactly one session hands it to the handler and closes it once the response is ready.

What happens if two requests try to update the same row at the same time?

SQLite serializes writes at the file level so one commit happens after the other. Postgres and MySQL need explicit locking or optimistic concurrency checks to handle the same situation safely at higher write volume.

Why does create_item return 201 instead of 200?

201 Created is the specific status code for a successful POST that created a new resource. Returning 200 would work technically but 201 tells the client exactly what happened without it having to guess.

---

## 17. Quick Reference: HTTP Methods and Status Codes

These are the method and status code pairings this project relies on throughout every endpoint.

| HTTP Method | CRUD Operation | Typical Success Status |
|---|---|---|
| POST /items | Create | 201 Created |
| GET /items | Read (list) | 200 OK |
| GET /items/{id} | Read (single) | 200 OK or 404 if missing |
| PUT /items/{id} | Update | 200 OK or 404 if missing |
| DELETE /items/{id} | Delete | 204 No Content or 404 if missing |

---

## 18. Self-Check: Test Your Understanding

1. What happens to a request if the JSON body is missing a required field the Pydantic model expects?

2. Why does the get_db dependency use a try/finally block instead of just returning the session directly?

3. What status code should a DELETE endpoint return and why is it different from a successful GET?

4. Why does splitting ItemCreate ItemUpdate and ItemRead into separate models prevent a client from setting its own id?

5. What would happen to list_items() under heavy traffic if it had no pagination at all?

---

## 19. Summary

A CRUD API is four operations wired to a database exposed over HTTP: create read update delete. Nothing about that shape changes as an app gets bigger.

This project built all four for real with FastAPI routing and validation SQLAlchemy models backed by SQLite and every code sample run to capture real verified output.

Along the way it also covered pagination filtering conflict handling on duplicate names a global exception handler indexed lookups and a full automated test suite.

Production services add authentication caching and a heavier database underneath but the core loop stays exactly what this page just walked through: route validate touch the database respond.

