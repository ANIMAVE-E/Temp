# Yield Dependencies

*AI Engineer › FastAPI › Dependency Injection* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/yield-dependencies

Some dependencies need to run cleanup code after the endpoint finishes like closing a database connection. A dependency using yield instead of return handles exactly this.

Everything before yield runs as setup. The yielded value goes to the endpoint. Everything after yield runs as cleanup. Put that cleanup in a finally block and it runs even if the endpoint raised an error.

![A dependency yielding a db session the endpoint using it then the code after yield closing it](../images/yield-dependencies/1786055747674-190633965.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team opening a database session in a plain return based dependency kept forgetting to close it at the end of endpoints and slowly leaked connections. Switching to a yield based dependency fixed this for good. The session opened before yield and closed in a finally block after it whether the endpoint succeeded or raised an error.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Resources like database connections or file handles need cleanup after use. Relying on every endpoint to remember that by hand is fragile and error prone.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A yield-based dependency guarantees cleanup code runs after the request finishes succeeding or failing without every endpoint needing to remember it.

---

## 2. Core Concepts

### 2.1 Setup before yield

Code before the yield statement runs as setup like opening a database session. It runs before the endpoint receives the yielded value. A dependency must yield exactly once.

### 2.2 The yielded value goes to the endpoint

Whatever is yielded becomes the injected value the endpoint receives exactly like a plain return based dependency. Yield dependencies can be nested and cached in the same way as the ones from the previous topic.

### 2.3 Cleanup after yield

Code after the yield statement runs once the endpoint finishes. By default FastAPI runs it after the response has been sent to the client. Recent FastAPI versions also let you pass Depends(get_db, scope="function") to run the cleanup right after the endpoint function returns and before the response is sent.

### 2.4 Cleanup runs even on error

If the endpoint raises an exception FastAPI throws it into the generator at the yield line. So an except block around yield sees it and a finally block still runs. If you catch the exception you must raise it again. Swallowing it makes FastAPI fail with a Response not awaited error.

| Dependency Style | Cleanup Behaviour |
|---|---|
| return | No cleanup step after the request |
| yield with code after it | Cleanup runs only if the endpoint did not raise |
| yield inside try finally | Cleanup always runs even when the endpoint raises |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using a yield dependency**
> 
> - Write setup code like opening a resource before yield.
> - Yield the resource itself this is what the endpoint receives.
> - Write cleanup code like closing the resource after yield.
> - FastAPI runs the cleanup automatically once the request finishes.

![Setup running before yield the endpoint running with the yielded value cleanup running after](../images/yield-dependencies/1786055749845-689359558.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

One of the most important guarantees of a yield dependency is that a finally block still runs even when the endpoint itself raises an error.

![The endpoint raising an error the cleanup code after yield still running regardless](../images/yield-dependencies/1786055751571-189311825.png)

---

## 5. Examples

### 5.1 A simple example

A yield dependency that opens a log file for the endpoint and closes it afterwards. The prints show the order in which the three parts run.

```python
from fastapi import Depends, FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

def get_log_file():
    print("setup: open file")
    f = open("visits.log", "a")
    yield f
    f.close()
    print("cleanup: file closed")

@app.post("/visit")
def record_visit(page: str, log=Depends(get_log_file)):
    log.write(page + "\n")
    print("endpoint: wrote", page)
    return {"recorded": page}

client = TestClient(app)
print(client.post("/visit?page=home").json())
```

```text
setup: open file
endpoint: wrote home
cleanup: file closed
{'recorded': 'home'}
```

### 5.2 A slightly bigger example

A yield dependency wrapping setup and cleanup in try except finally. The except block rolls back and raises again. The finally block always closes the session. Even an HTTPException raised by the endpoint reaches the except block.

```python
from fastapi import Depends, FastAPI, HTTPException
from fastapi.testclient import TestClient

app = FastAPI()

class FakeSession:
    def close(self):
        print("session closed")
    def rollback(self):
        print("rolled back")

def get_db():
    db = FakeSession()
    try:
        yield db
    except Exception:
        db.rollback()
        raise
    finally:
        db.close()

@app.get("/items/{item_id}")
def get_item(item_id: int, db: FakeSession = Depends(get_db)):
    if item_id == 0:
        raise HTTPException(status_code=400, detail="Invalid item id")
    return {"item_id": item_id}

client = TestClient(app)
print(client.get("/items/5").json())
print(client.get("/items/0").json())
```

```text
session closed
{'item_id': 5}
rolled back
session closed
{'detail': 'Invalid item id'}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> The FastAPI SQL databases tutorial uses a yield based get_session dependency for SQLModel. Teams on SQLAlchemy follow the same shape. They open a session before yield then commit or roll back and close it after. This removes a whole category of connection leak bugs that are hard to track down when each endpoint manages its own session.

---

## 6. Code Implementation

Two yield dependencies show when cleanup runs. One uses the default request scope and one uses scope="function".

```python
from typing import Annotated

from fastapi import Depends, FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

def request_scoped():
    print("request scope: setup")
    yield "r"
    print("request scope: cleanup")

def function_scoped():
    print("function scope: setup")
    yield "f"
    print("function scope: cleanup")

@app.get("/")
def home(
    a: Annotated[str, Depends(request_scoped)],
    b: Annotated[str, Depends(function_scoped, scope="function")],
):
    print("endpoint runs")
    return {"a": a, "b": b}

client = TestClient(app)
r = client.get("/")
print(r.json())
```

```text
request scope: setup
function scope: setup
endpoint runs
function scope: cleanup
request scope: cleanup
{'a': 'r', 'b': 'f'}
```

The function scope cleanup runs straight after the endpoint. The request scope cleanup runs last. With a real server that means after the response bytes have gone out. TestClient waits for the whole request cycle so both cleanups print before the JSON line.

---

## 7. Libraries & Ecosystem

- FastAPI Depends supporting generator based yield dependencies for both def and async def functions.
- Python generators and contextlib style setup and cleanup as the underlying idea.
- SQLAlchemy and SQLModel whose session lifecycle fits this yield dependency shape exactly.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Guarantees cleanup runs removing an entire category of leaked resource bugs.
- Keeps setup and cleanup logic together in one place easy to reason about.
- Cleanup runs correctly even when the endpoint itself raises an exception.

### 8.2 Limitations

- Slightly less familiar syntax than a plain return based dependency for newcomers.
- Cleanup that must differ between success and failure needs an explicit try except around the yield.
- With the default scope the cleanup runs after the response is sent. A commit that fails there cannot change the response the client already received.
- An exception raised inside cleanup code can hide the original error so keep cleanup simple.

### 8.3 Alternatives to consider

For a resource that needs no cleanup at all a plain return based dependency stays simpler with no real downside.

---

## 9. Best Practices

- Use yield dependencies for any resource that needs guaranteed cleanup like connections or file handles.
- Always put the cleanup in a finally block.
- If you catch an exception in an except block raise it again.
- Use scope="function" when the cleanup step such as a commit must finish before the client gets the response.

---

## 10. Real Company Usage

The FastAPI documentation itself shows database sessions managed with a yield dependency and most FastAPI project templates follow it.

File and connection handling code commonly relies on yield dependencies to guarantee proper cleanup.

Teams building on ORMs like SQLAlchemy and SQLModel follow this pattern as a standard documented convention.

---

## 11. Hands-on Project

Here is a real database version using Python's built in sqlite3. The dependency commits on success and rolls back when the endpoint raises. The stock check proves that a failed purchase leaves the table unchanged.

```python
import sqlite3

from fastapi import Depends, FastAPI, HTTPException
from fastapi.testclient import TestClient

DB_PATH = "shop.db"

with sqlite3.connect(DB_PATH) as setup:
    setup.execute("DROP TABLE IF EXISTS stock")
    setup.execute("CREATE TABLE stock (item TEXT PRIMARY KEY, qty INTEGER)")
    setup.execute("INSERT INTO stock VALUES ('pen', 5)")

app = FastAPI()

def get_db():
    conn = sqlite3.connect(DB_PATH, check_same_thread=False)
    try:
        yield conn
        conn.commit()
    except Exception:
        conn.rollback()
        print("rolled back")
        raise
    finally:
        conn.close()
        print("connection closed")

@app.post("/buy/{item}")
def buy(item: str, qty: int, conn: sqlite3.Connection = Depends(get_db)):
    conn.execute("UPDATE stock SET qty = qty - ? WHERE item = ?", (qty, item))
    left = conn.execute("SELECT qty FROM stock WHERE item = ?", (item,)).fetchone()[0]
    if left < 0:
        raise HTTPException(status_code=409, detail="Not enough stock")
    return {"item": item, "left": left}

def current_qty():
    with sqlite3.connect(DB_PATH) as c:
        return c.execute("SELECT qty FROM stock WHERE item = 'pen'").fetchone()[0]

client = TestClient(app)
print(client.post("/buy/pen?qty=2").json())
print("stock now", current_qty())
print(client.post("/buy/pen?qty=10").json())
print("stock now", current_qty())
```

Running the file prints this. The second purchase asks for more than the 3 pens left. The endpoint raises a 409 and the dependency rolls back the UPDATE so stock stays at 3.

```text
connection closed
{'item': 'pen', 'left': 3}
stock now 3
rolled back
connection closed
{'detail': 'Not enough stock'}
stock now 3
```

---

## 12. Production Tips & Debugging

- If resources seem to leak over time check whether cleanup lives in the finally block of a yield dependency rather than in each endpoint.
- Test the error path of a yield dependency explicitly and confirm cleanup runs on failure.
- A Response not awaited FastAPIError usually means an except block in a yield dependency caught an error and did not raise it again.
- Avoid raising a new exception inside cleanup code that could mask the original error from the endpoint.

> **Common mistake**
> 
> Writing cleanup code directly after yield without try finally. It works on the happy path but is skipped when the endpoint raises an error so connections leak exactly when things go wrong.

---

## 13. Summary

A yield based dependency runs setup before yield and cleanup after it. With try finally that cleanup is guaranteed and protects against leaked resources.

- Cleanup in a finally block runs even when the endpoint itself raises an exception.
- By default cleanup runs after the response is sent and scope="function" runs it before.
- This pattern is the standard way database sessions and similar resources are managed in FastAPI.
- The next topic covers Global Dependencies applying a dependency across every endpoint in an application at once.

