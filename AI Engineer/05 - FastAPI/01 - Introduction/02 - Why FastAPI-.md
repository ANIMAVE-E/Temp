# Why FastAPI?

*AI Engineer › FastAPI › Introduction* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/why-fastapi

The previous topic covered what FastAPI actually is. This topic goes deeper into why teams specifically choose it over the other Python frameworks already available.

Understanding the real concrete reasons behind its popularity helps you judge for yourself whether it fits your own next project.

![Why teams choose FastAPI real runtime speed real development speed fewer bugs and documentation that never goes stale](../images/why-fastapi/1786049029160-153417597.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A backend team had previously used an older Python framework. They were used to spending real time every sprint updating documentation by hand since it was a completely separate task from writing the actual endpoint code. After switching to FastAPI for a new service that separate documentation task disappeared. The documentation stayed accurate on its own generated directly from the same code the endpoints were already written in.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Choosing a framework that adds ongoing overhead like manual documentation or manual validation costs a team real time on every feature. That time compounds across a whole product over months and years.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Understanding FastAPI concrete advantages speed safety and always accurate documentation helps you make an informed choice about your next backend project.

---

## 2. Core Concepts

### 2.1 Runtime performance

FastAPI is built on Starlette and the ASGI standard. This lets it handle many requests concurrently and it regularly appears near the top of Python frameworks in independent benchmarks such as TechEmpower. Keep this in proportion though. In a real app most time is usually spent waiting for a database, another API or a model, so the framework speed matters less than writing those waits properly.

### 2.2 Development speed

So much validation and documentation work happens automatically. Developers spend less time on repetitive manual work and more time on the actual business logic.

### 2.3 Fewer bugs caught automatically

Type hint driven validation catches a large category of bugs automatically. A string arriving where a number was expected, a missing required field or an email without an @ sign gets rejected with a clear 422 error before it ever reaches your application logic. Values that can be safely converted, such as the text "49.5" for a float, are converted for you.

### 2.4 Editor support as you type

FastAPI relies on standard Python type hints. Your code editor can understand your API code offering autocomplete and catching mistakes as you type not just when you run the code.

### 2.5 Documentation that cannot drift out of date

The documentation is generated directly from your actual code rather than written separately. It cannot fall out of sync with what the API actually does.

### 2.6 A large still growing community

FastAPI has a large active community and is one of the most starred Python web frameworks on GitHub. Its adoption keeps growing especially in the AI and machine learning space since it pairs naturally with Python based model code. Libraries such as SQLModel and Typer come from the same author and follow the same type hint style.

| Reason | What It Actually Gives You |
|---|---|
| Async performance | Handles many concurrent requests efficiently |
| Type hint validation | Catches bad data automatically before it spreads |
| Auto generated docs | Documentation that cannot drift out of sync with the code |
| Editor support | Autocomplete and error checking while you type |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow experiencing FastAPI advantages directly**
> 
> - Write a path operation function with clear specific type hints.
> - Your editor immediately offers autocomplete and flags obvious mistakes before you even run the code.
> - Run the application and send it invalid data. Watch FastAPI reject it automatically with a clear error.
> - Visit slash docs and see that exact endpoint already fully documented with no extra work.

![Type hints in your code being read by your editor giving you autocomplete and error checking as you type](../images/why-fastapi/1786049452413-419186271.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

When bad data arrives at an endpoint FastAPI validation built directly from your type hints catches and rejects it immediately. It never reaches your actual business logic.

![Bad data arriving caught by FastAPI automatic validation and rejected before ever reaching your actual logic](../images/why-fastapi/1786049032904-65548620.png)

A traditional synchronous framework generally handles one request at a time per worker thread, so a request waiting on a slow database holds that thread. FastAPI's async path operations release the worker while they wait, so one process can keep many slow requests in flight at once. This only helps when the waiting is done with await, as the timing example in section 12 shows.

![A traditional synchronous framework handling requests one at a time per worker FastAPI handling many requests concurrently per worker](../images/why-fastapi/1786049034422-119397352.png)

Documentation is generated directly from your current code. Any change you make is automatically reflected the next time the documentation page loads.

![Code changing with documentation generated from that same code automatically updating never drifting out of sync](../images/why-fastapi/1786049036059-75313224.png)

---

## 5. Examples

### 5.1 A simple example

A solo developer building a small side project chooses FastAPI specifically to avoid writing documentation and validation code by hand for a project only they will maintain. They open /docs to test each endpoint instead of writing curl commands.

### 5.2 A slightly bigger example

A team of five backend engineers relies on the automatically generated docs as their shared always accurate reference instead of a separate wiki page that constantly needs manual updates. The mobile team even generates its API client code from /openapi.json so request and response shapes always match the server.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A company building a machine learning powered product chose FastAPI specifically because it is written in Python the same language their machine learning models were already built in. The same team could serve their models through an API without switching languages or frameworks at all.

---

## 6. Code Implementation

A quick example showing how little code FastAPI needs to get validation and documentation working together. Save it as items.py.

```python
from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI()


class Item(BaseModel):
    name: str
    price: float
    in_stock: bool = True


@app.post("/items")
def create_item(item: Item):
    return {"received": item}
```

The test below sends a price written as "49.5" and a price written as "fifty". The first is safely converted to a float. The second is rejected automatically and the error message points at exactly what went wrong.

```python
from fastapi.testclient import TestClient

from items import app

client = TestClient(app)

print(client.post("/items", json={"name": "Notebook", "price": "49.5"}).json())

bad = client.post("/items", json={"name": "Notebook", "price": "fifty"})
print(bad.status_code, bad.json()["detail"][0]["msg"])

# Output
# {'received': {'name': 'Notebook', 'price': 49.5, 'in_stock': True}}
# 422 Input should be a valid number, unable to parse string as a number
```

---

## 7. Libraries & Ecosystem

- Pydantic powering the validation that catches bad data automatically.
- Swagger UI and ReDoc the two documentation interfaces generated for you automatically.
- SQLAlchemy and SQLModel commonly paired with FastAPI for database access, covered in the Database module later in this course.
- Uvicorn the ASGI server that runs FastAPI apps, and Pytest with TestClient for testing.

![FastAPI supported by a large active community a growing library ecosystem and strong adoption in AI and machine learning backends](../images/why-fastapi/1786049037822-175941721.png)

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Strong runtime performance thanks to async support built in from the start.
- Significantly less repetitive manual work since validation and documentation happen automatically.
- A large active community with plenty of learning resources and third party tools.

### 8.2 Limitations

- The performance benefit depends on writing your code in an async friendly way, covered in the Async Programming module.
- A team new to type hints has a small learning curve at first.
- Calling a blocking library such as requests or time.sleep inside an async def function freezes every other request in that worker. Either use an async library or write the function with plain def so FastAPI runs it in a thread pool.
- There is no built in admin panel, ORM or user accounts, so teams that need those out of the box may prefer Django.

### 8.3 Alternatives to consider

For a team already deeply invested in an older framework with a genuinely stable system switching purely for these benefits may not be worth the migration effort. A new project starting fresh is a different case.

---

## 9. Best Practices

- Lean into type hints fully, including constraints like Field(ge=0). They unlock most of FastAPI's real advantages.
- Use the automatically generated docs actively during development not just as an afterthought.
- Use async def only when the code inside awaits async libraries. Use plain def for code that calls blocking libraries.

---

## 10. Real Company Usage

Uber's Ludwig team is quoted on the FastAPI website saying they adopted FastAPI to spawn a REST server that serves model predictions.

The founders of Explosion AI, the company behind spaCy, are also quoted on the FastAPI site recommending it, and many AI startups choose it to serve machine learning models directly from Python without switching languages.

Teams moving new services from older Python frameworks commonly cite automatic validation, OpenAPI documentation and async support as the main reasons. Netflix, for example, built its open source Dispatch incident management tool on FastAPI.

---

## 11. Hands-on Project

Here is a small working signup endpoint showing FastAPI's real advantages in one file, with validation rules and automatic docs built in. Save it as signup.py. EmailStr needs one extra package, so install it with pip install "pydantic[email]".

```python
from typing import Annotated

from fastapi import FastAPI
from pydantic import BaseModel, EmailStr, Field

app = FastAPI()


class SignupRequest(BaseModel):
    name: Annotated[str, Field(min_length=2)]
    email: EmailStr
    age: Annotated[int, Field(ge=13, le=120)]


users = []


@app.post("/signup", status_code=201)
def signup(data: SignupRequest):
    users.append(data.model_dump())
    return {"message": f"Welcome, {data.name}", "total_users": len(users)}
```

Run it with uvicorn signup:app --reload and visit /docs to try it in the browser, or run the test script below. A valid signup gets status 201. A one letter name, an email without an @ sign and a negative age are all rejected together in one 422 response that names every field that failed. The age rule only works because of Field(ge=13, le=120). A plain int would happily accept -5. Note model_dump, which is the Pydantic v2 name for the old dict method.

```python
from fastapi.testclient import TestClient

from signup import app

client = TestClient(app)

good = client.post("/signup", json={"name": "Priya", "email": "priya@example.com", "age": 24})
print(good.status_code, good.json())

bad = client.post("/signup", json={"name": "P", "email": "priya-at-example", "age": -5})
print(bad.status_code)
for error in bad.json()["detail"]:
    print(error["loc"][-1], "->", error["msg"])

# Output
# 201 {'message': 'Welcome, Priya', 'total_users': 1}
# 422
# name -> String should have at least 2 characters
# email -> value is not a valid email address: An email address must have an @-sign.
# age -> Input should be greater than or equal to 13
```

---

## 12. Production Tips & Debugging

- Use FastAPI's clear validation error messages as your first, fastest debugging step for bad request data.
- Keep your editor type checking enabled, catching mistakes before you even run the application.
- Check that slow endpoints actually await their I/O. The script below shows what happens when they do not.

```python
import asyncio
import time

import httpx
from fastapi import FastAPI

app = FastAPI()


@app.get("/blocking")
async def blocking():
    time.sleep(1)
    return {"done": True}


@app.get("/non-blocking")
async def non_blocking():
    await asyncio.sleep(1)
    return {"done": True}


@app.get("/plain-def")
def plain_def():
    time.sleep(1)
    return {"done": True}


async def timed(path):
    transport = httpx.ASGITransport(app=app)
    async with httpx.AsyncClient(transport=transport, base_url="http://test") as client:
        start = time.perf_counter()
        await asyncio.gather(*[client.get(path) for _ in range(5)])
        return time.perf_counter() - start


for path in ["/blocking", "/non-blocking", "/plain-def"]:
    seconds = asyncio.run(timed(path))
    print(f"5 requests to {path}: {round(seconds)} s")

# Output
# 5 requests to /blocking: 5 s
# 5 requests to /non-blocking: 1 s
# 5 requests to /plain-def: 1 s
```

The blocking endpoint used time.sleep inside async def, so the five requests ran one after another and took five seconds. await asyncio.sleep let them overlap and took one second. The plain def version also took one second because FastAPI ran each call in its thread pool. Swap time.sleep for any blocking database or HTTP call and the lesson is the same.

> **Common mistake**
> 
> Writing async def everywhere because it sounds faster, then calling blocking libraries inside it. This makes the app slower than plain def would be. Use async def only with async libraries, and add proper type hints and constraints, or you miss most of the real benefits that make FastAPI worth choosing.

---

## 13. Summary

Teams choose FastAPI for a combination of strong runtime performance faster development through automatic validation fewer bugs and documentation that cannot drift out of sync with the actual code.

- These benefits depend on actually using type hints, constraints and async code properly, not just installing the framework.
- A blocking call inside async def freezes the worker. Use plain def or an async library instead.
- A large active growing community backs FastAPI especially in the AI and machine learning space.
- The next topic compares FastAPI directly against Flask, one of the most common frameworks it is compared to.

