# Default Values

*AI Engineer › FastAPI › Query Parameters* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/default-values

The previous topic covered optional query parameters that default to None. This topic covers default values more broadly. A query parameter can fall back to a real value like 10 or created_at when the client does not send one.

A thoughtful default makes an endpoint pleasant to use. A client gets a reasonable result immediately without having to think about every parameter on every call.

![A GET request to slash items with no limit given using 10 a real sensible default](../images/default-values/1786052019533-86922393.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a product listing endpoint first required every client to send how many items to return. Most clients guessed a number or copied whatever value they saw in an example and one script asked for 100000 rows. Adding a default of `limit: int = 10` with an upper bound meant a client could call the endpoint with no parameters and still get a usable page while still being able to ask for a different size when needed.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Forcing clients to send every parameter even ones with an obvious common value makes an API tedious and error prone. Each client then picks its own value and behaviour drifts between them.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A default value gives a query parameter a sensible fallback. A client can omit it and still get a good result or send its own value to override it.

---

## 2. Core Concepts

### 2.1 Declaring a default value

You declare a default by assigning it to the function parameter like `limit: int = 10`. No special syntax is needed. Any parameter with a default becomes optional.

### 2.2 A real value versus None

A default like 10 is different from defaulting to None as in the previous topic. Your function always receives a real int so it can use the value directly without a None check.

### 2.3 The client can still override it

A default is only a fallback. If a client sends its own value for that parameter the client value replaces the default completely and is converted and validated against the type hint as usual.

### 2.4 Choosing a sensible default

A good default reflects what most clients want most of the time like a page size of 10 or 20 and a sort order of newest first. Pair a numeric default with limits. With a plain `limit: int = 10` a client can still send `limit=-1`. Python slicing then quietly returns 99 of 100 items. A rule like `Query(ge=1, le=50)` blocks this the same way Path rules did in the previous module.

### 2.5 Defaults show up in the docs too

The generated documentation at `/docs` shows the default value next to each query parameter so anyone calling your API knows exactly what happens if they leave it out. Note that FastAPI does not validate the default itself. It trusts the value you wrote in code so make sure your defaults match their types.

| Declaration | Behaviour When Omitted |
|---|---|
| limit: int | Required and the request is rejected with 422 |
| limit: int \| None = None | Optional and arrives as None |
| limit: int = 10 | Optional and arrives as 10 |
| limit: Annotated[int, Query(ge=1, le=50)] = 10 | Optional and arrives as 10 while values outside 1 to 50 are rejected |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using a default value**
> 
> - Choose a sensible fallback value for the query parameter.
> - Assign it to the function parameter like `limit: int = 10`.
> - A request omitting the parameter receives the default.
> - A request sending a value overrides the default and that value is converted and validated as usual.

![A default of 10 with a client sending 50 instead used overriding the default completely](../images/default-values/1786052021079-553149601.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A real default is different from defaulting to None. A real default lets your function use the value directly without an extra None check.

![A fallback value a default like 10 needing no extra check None needing an extra check covered in the previous topic](../images/default-values/1786052024976-181758846.png)

Pagination is the most common place for default values. There is one fallback for how many items to return and one for where to start.

![Pagination defaults limit defaulting to 10 offset defaulting to 0](../images/default-values/1786052026958-43090183.png)

---

## 5. Examples

### 5.1 A simple example

A listing endpoint with a limit that defaults to 10. Calling it with no parameters returns the first ten ids and sending limit overrides the default.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

items = [{"id": i, "name": f"Item {i}"} for i in range(1, 101)]

@app.get("/items")
def list_items(limit: int = 10):
    return [item["id"] for item in items[:limit]]

client = TestClient(app)
print(client.get("/items").json())
print(client.get("/items?limit=3").json())

# Output
# [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
# [1, 2, 3]
```

### 5.2 A slightly bigger example

A course listing with a sort_by default of created_at and a descending default of true so the newest courses come first. sort_by uses an enum from the previous module so an unknown field like price gets a 422 instead of crashing the sort. Boolean parameters like descending are covered in detail in the next topic.

```python
from enum import Enum

from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

class SortField(str, Enum):
    created_at = "created_at"
    rating = "rating"

courses = [
    {"title": "FastAPI Basics", "created_at": "2026-01-05", "rating": 4.6},
    {"title": "Pandas Deep Dive", "created_at": "2026-04-18", "rating": 4.8},
    {"title": "Intro to LLMs", "created_at": "2026-02-27", "rating": 4.2},
]

@app.get("/courses")
def list_courses(sort_by: SortField = SortField.created_at, descending: bool = True):
    ordered = sorted(courses, key=lambda c: c[sort_by.value], reverse=descending)
    return [c["title"] for c in ordered]

client = TestClient(app)
print(client.get("/courses").json())
print(client.get("/courses?sort_by=rating").json())
print(client.get("/courses?sort_by=rating&descending=false").json())
print(client.get("/courses?sort_by=price").status_code)

# Output
# ['Pandas Deep Dive', 'Intro to LLMs', 'FastAPI Basics']
# ['Pandas Deep Dive', 'FastAPI Basics', 'Intro to LLMs']
# ['Intro to LLMs', 'FastAPI Basics', 'Pandas Deep Dive']
# 422
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A social media feed API defaults its page size to a value like 20 posts. The mobile app the web app and any third party integration all get a working result without each client having to agree on and send the same number. The hands-on project below adds the upper bound that keeps such a default safe.

---

## 6. Code Implementation

An endpoint using default values for pagination with limit and offset.

```python
from fastapi import FastAPI

app = FastAPI()

items = [{"id": i, "name": f"Item {i}"} for i in range(1, 101)]

@app.get("/items")
def list_items(limit: int = 10, offset: int = 0):
    return items[offset : offset + limit]

# GET /items                     -> items 1 to 10
# GET /items?limit=5             -> items 1 to 5
# GET /items?limit=5&offset=10   -> items 11 to 15
```

---

## 7. Libraries & Ecosystem

- Pydantic which converts and validates any value the client sends while the default itself is used as written.
- Query from fastapi which adds rules like ge and le to a query parameter with a default.
- The docs at /docs which show the default value for every query parameter.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A sensible default makes an endpoint easier to use immediately.
- Your function can use the value directly without a None check.
- Clients can still override it whenever they need something different.

### 8.2 Limitations

- A poorly chosen default can surprise clients who did not know it was being applied.
- Changing a default later silently changes behaviour for every client that relies on it.
- A default with no upper bound lets one client request a huge expensive page.

### 8.3 Alternatives to consider

When a value has no sensible fallback at all use None from the previous topic or make the parameter required as in the topic before that. Do not force an arbitrary default.

---

## 9. Best Practices

- Choose defaults that reflect what most clients want most of the time.
- Add ge and le limits next to numeric defaults like limit and offset.
- Treat changing a default in production as a breaking change and announce it.

---

## 10. Real Company Usage

The GitHub REST API returns 30 results per page by default and lets clients raise this with per_page up to 100.

The Stripe API list endpoints default to 10 objects and accept a limit between 1 and 100.

Both examples pair a default with a hard maximum which is the same pattern as the hands-on project in this topic.

---

## 11. Hands-on Project

This hands-on project adds safe limits to the pagination endpoint. The defaults stay the same but limit must be between 1 and 50 and offset cannot be negative.

```python
from typing import Annotated

from fastapi import FastAPI, Query
from fastapi.testclient import TestClient

app = FastAPI()

items = [{"id": i, "name": f"Item {i}"} for i in range(1, 101)]

@app.get("/items")
def list_items(
    limit: Annotated[int, Query(ge=1, le=50)] = 10,
    offset: Annotated[int, Query(ge=0)] = 0,
):
    page = items[offset : offset + limit]
    return {"limit": limit, "offset": offset, "ids": [item["id"] for item in page]}

client = TestClient(app)
print(client.get("/items").json())
print(client.get("/items?limit=5&offset=10").json())
r = client.get("/items?limit=5000")
print(r.status_code, r.json()["detail"][0]["msg"])
r = client.get("/items?limit=-1")
print(r.status_code, r.json()["detail"][0]["msg"])

# Output
# {'limit': 10, 'offset': 0, 'ids': [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]}
# {'limit': 5, 'offset': 10, 'ids': [11, 12, 13, 14, 15]}
# 422 Input should be less than or equal to 50
# 422 Input should be greater than or equal to 1
```

The first call uses both defaults and gets ids 1 to 10. The second overrides both and gets ids 11 to 15. Asking for 5000 items or a negative limit is rejected before your function runs. Without these rules `limit=-1` would have returned 99 items because of how Python slicing treats negative numbers.

## 12. Production Tips & Debugging

- If unexpected behaviour appears only when a parameter is omitted check which default is being applied.
- Review defaults from time to time and confirm they still match how clients use the API.
- Always set a maximum alongside a numeric default to prevent expensive unbounded requests.

> **Common mistake**
> 
> Choosing an arbitrary default without thinking about what most clients want or leaving a numeric default with no limits so a value like minus one or 100000 slips through.

---

## 13. Summary

A default value gives a query parameter a sensible fallback. A client can omit it and still get a usable result or send its own value to override it.

- Your function always receives a real value so no None check is needed.
- Pair numeric defaults with Query(ge=..., le=...) limits.
- Pagination with limit and offset is the most common use.
- The next topic covers boolean parameters a common type of query parameter worth understanding on its own.

