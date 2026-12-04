# Optional Query Parameters

*AI Engineer › FastAPI › Query Parameters* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/optional-query-parameters

The previous topic covered required query parameters. This topic covers optional query parameters which a request can succeed without. The same endpoint works whether or not the client sends that value.

Most everyday query parameters are optional. They filter or refine a result rather than being essential. In FastAPI declaring one takes a single default value.

![A GET request to slash items with no category provided fine treated as None](../images/optional-query-parameters/1786051955908-676793664.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a product listing endpoint wanted users to filter by category but also wanted the endpoint to show every product when no category was given. Making category an optional query parameter solved this. A request without it returned everything and a request with it returned only that category. Both came from the same endpoint so the mobile app and the website shared one URL.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Many filtering options are nice to have but not necessary. Forcing every client to always send them would make an endpoint rigid and harder to use.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> An optional query parameter lets a request succeed with or without a value. Clients get flexibility and the endpoint still supports filtering when the value is provided.

---

## 2. Core Concepts

### 2.1 What makes a query parameter optional

A query parameter becomes optional the moment you give it a default value. The most common default is None which means the client did not send anything. The type hint should then allow None too so the declaration looks like `category: str | None = None`.

### 2.2 The Optional type hint

`str | None` means the value is a string if provided or None if not. It is the modern Python 3.10 and later spelling of `Optional[str]` from the typing module and both behave the same in FastAPI. Remember that it is the `= None` default that makes the parameter optional. The type hint only tells FastAPI and your editor that None is an allowed value.

### 2.3 Checking whether a value was provided

Inside your function check `if category is None` to decide whether to apply the filter. Prefer this explicit check over `if category`. A plain truthiness test also skips valid values like 0 for a price or an empty string so a request like `?max_price=0` would silently ignore the filter.

### 2.4 Optional versus required side by side

A query parameter with no default is required. One with a default like None is optional. This is the same Python rule from the previous topic seen from the other side.

### 2.5 Optional parameters in the docs

The generated documentation at `/docs` shows optional query parameters without the required label so anyone calling your API can tell them apart at a glance.

| Declaration | Behaviour When Omitted |
|---|---|
| q: str | Required and the request is rejected with 422 |
| q: str \| None = None | Optional and arrives as None |
| q: Optional[str] = None | Same as above in the older typing syntax |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow an optional query parameter**
> 
> - Declare the parameter with a type that allows None and a default of None.
> - A request without that parameter still succeeds and the value arrives as None.
> - A request including it passes the converted value instead.
> - Your function checks `is None` to decide whether to apply that filter.

![Optional str equals None saying the value should be a string if provided or nothing defaulting to None](../images/optional-query-parameters/1786051959550-452001578.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Inside your function the None check decides whether to apply a filter or return every result unfiltered.

![Checking if category is None applying a filter if it was provided showing everything if it was missing](../images/optional-query-parameters/1786051961436-808602222.png)

Whether a query parameter is required or optional depends only on whether it has a default value. No default means required and a default of None means optional.

![A query parameter with no default being required one with a default of None being optional](../images/optional-query-parameters/1786051963242-750339566.png)

---

## 5. Examples

### 5.1 A simple example

A product listing endpoint with an optional category filter. The test client calls it once without the filter and once with it.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

products = [
    {"name": "Notebook", "category": "stationery"},
    {"name": "Laptop", "category": "electronics"},
]

@app.get("/products")
def list_products(category: str | None = None):
    if category is None:
        return products
    return [p for p in products if p["category"] == category]

client = TestClient(app)
print(client.get("/products").json())
print(client.get("/products?category=electronics").json())

# Output
# [{'name': 'Notebook', 'category': 'stationery'}, {'name': 'Laptop', 'category': 'electronics'}]
# [{'name': 'Laptop', 'category': 'electronics'}]
```

### 5.2 A slightly bigger example

A blog post listing endpoint with an optional author filter and a separate optional published_after date filter. Each works on its own and they can be combined. FastAPI converts text like 2026-05-01 into a Python date and rejects text that is not a valid date.

```python
from datetime import date

from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

posts = [
    {"title": "Intro to FastAPI", "author": "meera", "published": date(2026, 3, 10)},
    {"title": "Async in Python", "author": "arjun", "published": date(2026, 6, 2)},
    {"title": "Query Parameters", "author": "meera", "published": date(2026, 9, 21)},
]

@app.get("/posts")
def list_posts(author: str | None = None, published_after: date | None = None):
    result = posts
    if author is not None:
        result = [p for p in result if p["author"] == author]
    if published_after is not None:
        result = [p for p in result if p["published"] > published_after]
    return [p["title"] for p in result]

client = TestClient(app)
print(client.get("/posts").json())
print(client.get("/posts?author=meera").json())
print(client.get("/posts?published_after=2026-05-01").json())
print(client.get("/posts?author=meera&published_after=2026-05-01").json())
print(client.get("/posts?published_after=yesterday").status_code)

# Output
# ['Intro to FastAPI', 'Async in Python', 'Query Parameters']
# ['Intro to FastAPI', 'Query Parameters']
# ['Async in Python', 'Query Parameters']
# ['Query Parameters']
# 422
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An e-commerce product search endpoint supports several optional query parameters together such as category min_price and max_price. A customer can apply any combination of them or none at all from the same endpoint. The hands-on project below builds this exact endpoint.

---

## 6. Code Implementation

A product listing endpoint with an optional category filter in the modern syntax plus the same route in the older Optional syntax.

```python
from typing import Optional

from fastapi import FastAPI

app = FastAPI()

products = [
    {"name": "Notebook", "category": "stationery"},
    {"name": "Laptop", "category": "electronics"},
]

@app.get("/products")
def list_products(category: str | None = None):
    if category is None:
        return products
    return [p for p in products if p["category"] == category]

@app.get("/legacy/products")
def list_products_old_style(category: Optional[str] = None):
    if category is None:
        return products
    return [p for p in products if p["category"] == category]

# GET /products                       -> both products
# GET /products?category=stationery   -> [{"name": "Notebook", "category": "stationery"}]
# GET /legacy/products                -> same behaviour with the older Optional syntax
```

---

## 7. Libraries & Ecosystem

- Python type hints where str | None or Optional[str] from the typing module allow None as a value.
- Pydantic which validates the value when it is provided and lets None through when it is not.
- The docs at /docs which show optional parameters without a required label.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Clients can call the endpoint with or without a specific value.
- One endpoint can support several independent filters together.
- It matches how most filtering and searching endpoints are used.

### 8.2 Limitations

- Many optional parameters make an endpoint signature harder to read.
- Forgetting the None check leads to errors like comparing None with a number.
- None is the only fallback unless you give a real default value which is covered in the next topic.

### 8.3 Alternatives to consider

When an optional value has a sensible fallback other than None like a page size of 10 a real default value covered in the next topic is a cleaner choice.

---

## 9. Best Practices

- Use an optional parameter for any filter that is not essential.
- Check is None explicitly instead of relying on truthiness.
- Name filters clearly like min_price and max_price so their meaning is obvious.

---

## 10. Real Company Usage

E-commerce search pages send optional filters like brand price range and rating as query parameters. You can see this in the URL bar of most shopping sites when you apply a filter.

The GitHub REST API list issues endpoint takes optional query parameters like state labels and sort and returns sensible results when they are left out.

In the OpenAPI specification a parameter is optional unless it is marked required and FastAPI leaves that flag off for parameters with a default.

---

## 11. Hands-on Project

This hands-on project builds the e-commerce search from 5.3 with three optional filters that can be combined freely.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

products = [
    {"name": "Notebook", "category": "stationery", "price": 60},
    {"name": "Laptop", "category": "electronics", "price": 55000},
    {"name": "Earphones", "category": "electronics", "price": 1499},
]

@app.get("/products")
def list_products(
    category: str | None = None,
    min_price: int | None = None,
    max_price: int | None = None,
):
    result = products
    if category is not None:
        result = [p for p in result if p["category"] == category]
    if min_price is not None:
        result = [p for p in result if p["price"] >= min_price]
    if max_price is not None:
        result = [p for p in result if p["price"] <= max_price]
    return [p["name"] for p in result]

client = TestClient(app)
print(client.get("/products").json())
print(client.get("/products?category=electronics").json())
print(client.get("/products?category=electronics&max_price=2000").json())
print(client.get("/products?max_price=0").json())

# Output
# ['Notebook', 'Laptop', 'Earphones']
# ['Laptop', 'Earphones']
# ['Earphones']
# []
```

Each filter is applied only when its value is not None. The last call sends `max_price=0`. Because the code checks `is not None` the filter is applied and nothing matches. With `if max_price:` instead 0 would count as false and every product would come back which is a real bug clients would struggle to notice.

## 12. Production Tips & Debugging

- If an optional filter is not being applied check whether your function tests for None correctly.
- Use /docs to confirm which parameters are optional.
- Watch out for 0 and empty strings which are falsy but are real values a client sent.

> **Common mistake**
> 
> Using an optional query parameter without checking for None first. A comparison like price less than or equal to max_price then crashes with a TypeError whenever a client leaves the value out.

---

## 13. Summary

An optional query parameter declared with a default of None lets a request succeed with or without that value.

- Write str | None = None in new code. Optional[str] = None is the older equivalent.
- Your function checks is None to decide whether to apply the filter.
- It matches how most filtering and searching endpoints are built.
- The next topic covers default values which give a parameter a useful fallback beyond None.

