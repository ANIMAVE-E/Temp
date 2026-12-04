# Multiple Query Parameters

*AI Engineer › FastAPI › Query Parameters* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/multiple-query-parameters

This module has covered required optional default boolean and list query parameters one idea at a time. This final topic ties them together using several different query parameters on the same endpoint at once.

Real search and filter endpoints almost always combine more than one query parameter. Seeing how they work together closes out this module cleanly.

![A request with both category and min_price sent together two parameters captured at once](../images/multiple-query-parameters/1786052707918-830512194.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a product search page wanted users to filter by category a minimum price and whether to include out of stock items all at the same time. Declaring each as its own query parameter on the same endpoint let the frontend send any combination it needed. A user filtering only by category sent one parameter. A user filtering by all three sent three. The backend function simply received whichever values were actually provided.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Real filtering needs rarely involve just one condition. Users want to combine several filters together and an endpoint needs a clean way to accept any mix of them.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> FastAPI lets you declare as many query parameters as an endpoint needs each one independent letting a client combine them freely.

---

## 2. Core Concepts

### 2.1 Declaring several parameters together

You simply add more parameters to your function signature each with its own type hint default or validation rule.

### 2.2 Each one is independent

Every query parameter on an endpoint is evaluated independently. A client can send any combination of the optional ones. Only the required ones must always be present. If an endpoint has no required parameters a client can even send none at all.

### 2.3 Order in the URL does not matter

Query parameters can appear in any order in the actual URL. FastAPI matches them by name not by position. The one special case is a list parameter like tags where repeating the same name such as tags=sale and tags=new collects every value into one list.

### 2.4 Mixing required and optional together

An endpoint can freely mix required and optional parameters. Each one follows its own rule covered separately earlier in this module.

### 2.5 Keeping a growing signature readable

As an endpoint accumulates many query parameters its function signature can get long. Recent FastAPI versions can read a group of query parameters from one Pydantic model declared with Annotated and Query. Pydantic models are covered properly in the next two modules so for now plain function parameters are enough.

| Parameter | Type | Required |
|---|---|---|
| category | Optional[str] | No |
| min_price | Optional[float] | No |
| include_out_of_stock | bool = False | No has a default |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow combining several query parameters**
> 
> - List every filter your endpoint needs to support.
> - Declare each one as its own function parameter with the right type and default.
> - A client sends any combination of them in the URL in any order.
> - Your function applies each filter that was actually provided skipping the rest.

![Each query parameter being genuinely independent letting a client send any combination or none at all](../images/multiple-query-parameters/1786052710037-33320320.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Because FastAPI matches parameters by name the order they appear in the URL does not matter.

![A URL with q1 before q2 producing the same result as q2 before q1](../images/multiple-query-parameters/1786052711650-584725653.png)

As more query parameters accumulate on one endpoint the function signature can grow long. A Pydantic model can group them into one clean object instead.

![Many query parameters making a function signature long with a Pydantic model covered later grouping them cleanly](../images/multiple-query-parameters/1786052713711-736181513.png)

---

## 5. Examples

### 5.1 A simple example

An endpoint combining an optional category filter with a required search term.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/search")
def search(q: str, category: str | None = None):
    return {"q": q, "category": category}

client = TestClient(app)
print(client.get("/search?q=pen").json())
# {'q': 'pen', 'category': None}
print(client.get("/search?category=stationery&q=pen").json())
# {'q': 'pen', 'category': 'stationery'}
print(client.get("/search?category=stationery").status_code)
# 422
```

The first call sends only the required q. The second sends both parameters in a different order and FastAPI still matches them by name. The third leaves out the required q so FastAPI rejects it with a 422 validation error before the function runs.

### 5.2 A slightly bigger example

A product search endpoint combining category a price range a list of tags and pagination all in one request.

```python
from typing import Annotated
from fastapi import FastAPI, Query
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/products")
def list_products(
    category: str | None = None,
    min_price: float | None = None,
    max_price: float | None = None,
    tags: Annotated[list[str], Query()] = [],
    skip: int = 0,
    limit: int = 10,
):
    return {
        "category": category,
        "price_range": [min_price, max_price],
        "tags": tags,
        "skip": skip,
        "limit": limit,
    }

client = TestClient(app)
print(client.get("/products?tags=sale&limit=5&tags=new&min_price=100").json())
# {'category': None, 'price_range': [100.0, None], 'tags': ['sale', 'new'], 'skip': 0, 'limit': 5}
```

The URL sends three different parameters in a mixed order. The tags value appears twice and is collected into a list. The other three parameters were never sent so category and max_price stay None and skip falls back to its default of 0.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A travel booking site search endpoint accepts destination check in date number of guests and a maximum price together letting a user narrow down results from thousands of listings to a handful all through one flexible endpoint combining several independent query parameters.

---

## 6. Code Implementation

A product search endpoint combining four query parameters. Out of stock items stay hidden unless the client asks for them with include_out_of_stock=true. This matches the table in section 2.

```python
from typing import Optional
from fastapi import FastAPI

app = FastAPI()

products = [
    {"name": "Notebook", "category": "stationery", "price": 5.0, "in_stock": True},
    {"name": "Laptop", "category": "electronics", "price": 899.0, "in_stock": False},
    {"name": "Novel", "category": "books", "price": 12.0, "in_stock": True},
]

@app.get("/products")
def search_products(
    category: Optional[str] = None,
    min_price: Optional[float] = None,
    max_price: Optional[float] = None,
    include_out_of_stock: bool = False,
):
    results = products
    if not include_out_of_stock:
        results = [p for p in results if p["in_stock"]]
    if category:
        results = [p for p in results if p["category"] == category]
    if min_price is not None:
        results = [p for p in results if p["price"] >= min_price]
    if max_price is not None:
        results = [p for p in results if p["price"] <= max_price]
    return results
```

---

## 7. Libraries & Ecosystem

- Pydantic providing the models that can later group many related query parameters into one object.
- Starlette reading the raw query string from the URL before FastAPI converts and validates each value.
- The automatically generated docs listing every query parameter on an endpoint clearly together.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Combining several query parameters gives clients real flexible filtering from one single endpoint.
- Each parameter keeps its own independent rules required optional default or list.
- The pattern scales naturally as new filters are needed.

### 8.2 Limitations

- A function signature with many parameters can become harder to read at a glance.
- Testing every meaningful combination of filters takes real deliberate effort.
- Some combinations may need extra logic to handle sensibly like a min price greater than a max price.

### 8.3 Alternatives to consider

Once an endpoint accumulates many related query parameters you can group them into a single Pydantic model read with Annotated and Query. This keeps the function signature short and lets several endpoints share the same set of filters.

---

## 9. Best Practices

- Keep each query parameter focused on one specific filter or setting.
- Validate combinations that could conflict like a minimum price above a maximum price.
- Consider grouping a large number of related parameters into a model once the signature grows long.

---

## 10. Real Company Usage

GitHub's REST API endpoint for listing a repository's issues accepts state labels sort direction since per_page and page as query parameters on the same GET request. A client sends only the ones it needs and the rest fall back to documented defaults.

Most e-commerce search pages keep the chosen filters in the URL query string. That is why a filtered results page can be bookmarked or shared and opens again with the same filters applied.

Public API references such as GitHub's and Stripe's list every query parameter an endpoint supports along with its type and default. FastAPI builds the same kind of reference for your endpoint automatically at slash docs.

---

## 11. Hands-on Project

Here is a working product search combining three independent filters. It also rejects an impossible price range with a 400 error using HTTPException which the Exception Handling module covers in detail. TestClient from fastapi.testclient calls the app directly in Python so you can run the file and see real responses without starting a server.

```python
from fastapi import FastAPI, HTTPException
from fastapi.testclient import TestClient

app = FastAPI()

products = [
    {"name": "Notebook", "category": "stationery", "price": 5.0},
    {"name": "Laptop", "category": "electronics", "price": 899.0},
    {"name": "Novel", "category": "books", "price": 12.0},
]

@app.get("/products")
def search_products(
    category: str | None = None,
    min_price: float | None = None,
    max_price: float | None = None,
):
    if min_price is not None and max_price is not None and min_price > max_price:
        raise HTTPException(status_code=400, detail="min_price cannot be greater than max_price")
    results = products
    if category:
        results = [p for p in results if p["category"] == category]
    if min_price is not None:
        results = [p for p in results if p["price"] >= min_price]
    if max_price is not None:
        results = [p for p in results if p["price"] <= max_price]
    return [p["name"] for p in results]

client = TestClient(app)
print(client.get("/products").json())
# ['Notebook', 'Laptop', 'Novel']
print(client.get("/products?min_price=10").json())
# ['Laptop', 'Novel']
print(client.get("/products?min_price=10&category=books").json())
# ['Novel']
print(client.get("/products?category=books&min_price=10").json())
# ['Novel']
bad = client.get("/products?min_price=500&max_price=100")
print(bad.status_code, bad.json())
# 400 {'detail': 'min_price cannot be greater than max_price'}
```

With no parameters you get all three products. With only min_price=10 you get Laptop and Novel. Adding category=books on top leaves just Novel and swapping the order of the two parameters gives the same answer. A minimum price above the maximum price is rejected with a clear message instead of silently returning an empty list.

---

## 12. Production Tips & Debugging

- If a combined filter returns unexpected results test each parameter alone first before testing the combination.
- Log which filters were actually applied on a complex search endpoint to make debugging a specific request easier.
- Validate conflicting combinations explicitly rather than letting them silently produce an empty or confusing result.

> **Common mistake**
> 
> Adding many independent query parameters without ever testing how they behave combined only discovering a conflicting combination like an impossible price range once a real user hits it in production.

---

## 13. Summary

An endpoint can combine as many query parameters as it needs each one independent letting a client mix and match filters freely.

- Order in the URL does not matter FastAPI matches every parameter by name.
- A large number of related parameters can be grouped into a Pydantic model for better organization.
- This closes out the Query Parameters module. The next module covers the request body for sending structured data beyond what a URL can hold.

