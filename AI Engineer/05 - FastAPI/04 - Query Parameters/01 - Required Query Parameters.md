# Required Query Parameters

*AI Engineer › FastAPI › Query Parameters* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/required-query-parameters

The previous module covered path parameters in depth. This module moves to query parameters which are the key and value pairs after the question mark in a URL. It starts with required query parameters which a request cannot succeed without.

Query parameters are everywhere in real APIs. They carry search terms filters sort orders and page sizes. Knowing when one should be required is the first step to designing them well.

![A GET request to slash search question mark q equals books with q captured as a query parameter after the question mark](../images/required-query-parameters/1786050674808-545815725.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a search endpoint noticed that a request with no search term made no sense because there was nothing to search for. Their first version gave q an empty default and quietly ran a full table scan that returned thousands of rows. Making the search term a required query parameter meant FastAPI rejected any request missing it with a clear 422 error that named q. The slow accidental query disappeared.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some operations cannot proceed sensibly without a specific value. Letting a request through without it only pushes the problem deeper into your logic where it becomes a confusing crash or a wrong result.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A required query parameter tells FastAPI to reject any request missing it with a clear error before your function runs. Your function can then assume the value is always present.

---

## 2. Core Concepts

### 2.1 What a query parameter is

A query parameter is a key and value pair after the question mark in a URL. In `/search?q=books&page=2` there are two query parameters q with the value books and page with the value 2. Pairs are separated by an ampersand. They are not part of the route path itself.

### 2.2 Query parameters versus path parameters

A path parameter usually identifies a specific resource like an id in `/users/7`. A query parameter usually filters searches sorts or changes how the request is handled like `?sort=price`. FastAPI decides which is which for you. A function parameter whose name appears in the route path is a path parameter. A simple typed parameter like str int or bool that is not in the path is a query parameter.

### 2.3 What makes a query parameter required

In FastAPI a query parameter with no default value is required. It is the same rule you already know from normal Python functions where a parameter without a default must be passed.

### 2.4 Automatic rejection when missing

If a required query parameter is missing FastAPI rejects the request with a 422 response. The error has type missing with loc set to query and the parameter name and msg Field required. If several required parameters are missing every one of them is listed in the same response.

### 2.5 When to make one required

Make a query parameter required when your endpoint cannot produce a sensible result without it like a search term for a search endpoint or the two currencies for a conversion endpoint. Note that required only means the key must be present. A request like `/search?q=` sends an empty string and passes. If empty text should be rejected too add a rule like `Query(min_length=1)` which works just like the Path rules from the previous module.

| Parameter Type | Where It Appears | Purpose | Example |
|---|---|---|---|
| Path parameter | Inside the URL path | Identifies a specific resource | /users/7 |
| Query parameter | After the question mark | Filters searches or modifies a request | /search?q=books |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow a required query parameter**
> 
> - Add a function parameter with a type hint and no default value.
> - FastAPI sees that the name is not in the route path so it treats it as a query parameter.
> - Because there is no default it becomes required.
> - A request missing it is rejected with a 422 error and a request including it runs your function with the converted value.

![A function parameter with no default value given treated by FastAPI as required](../images/required-query-parameters/1786050677075-189668892.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A request missing a required query parameter is rejected automatically with an error that names exactly what was missing.

![A GET request with no q parameter at all required rejected with a clear specific error](../images/required-query-parameters/1786050678887-311364049.png)

Choosing between a path parameter and a query parameter comes down to one question. Does the value identify one specific resource or does it filter and modify a broader request.

![Identifying one specific resource fitting a path parameter filtering or modifying a request fitting a query parameter](../images/required-query-parameters/1786050680395-455895787.png)

---

## 5. Examples

### 5.1 A simple example

A search endpoint that requires a q query parameter. The test client from `fastapi.testclient` calls the app directly without starting a server so you can see the exact responses. The third call shows that an empty q still passes because the key is present.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/search")
def search_items(q: str):
    return {"query": q, "results": [f"Result for {q}"]}

client = TestClient(app)
print(client.get("/search?q=books").json())
r = client.get("/search")
print(r.status_code, r.json())
print(client.get("/search?q=").json())

# Output
# {'query': 'books', 'results': ['Result for books']}
# 422 {'detail': [{'type': 'missing', 'loc': ['query', 'q'], 'msg': 'Field required', 'input': None}]}
# {'query': '', 'results': ['Result for ']}
```

### 5.2 A slightly bigger example

A currency conversion endpoint that requires an amount a from_currency and a to_currency since a conversion cannot happen without all three. The rates are sample values for the example. When two parameters are missing both are reported in one response.

```python
from fastapi import FastAPI, HTTPException
from fastapi.testclient import TestClient

app = FastAPI()

rates_to_inr = {"INR": 1.0, "USD": 88.0, "EUR": 102.0}

@app.get("/convert")
def convert(amount: float, from_currency: str, to_currency: str):
    if from_currency not in rates_to_inr or to_currency not in rates_to_inr:
        raise HTTPException(status_code=400, detail="Unknown currency")
    inr = amount * rates_to_inr[from_currency]
    return {"result": round(inr / rates_to_inr[to_currency], 2)}

client = TestClient(app)
print(client.get("/convert?amount=10&from_currency=USD&to_currency=INR").json())
r = client.get("/convert?amount=10")
for error in r.json()["detail"]:
    print(error["loc"], error["msg"])

# Output
# {'result': 880.0}
# ['query', 'from_currency'] Field required
# ['query', 'to_currency'] Field required
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A geocoding API that turns an address into coordinates needs the address as a required query parameter. There is nothing meaningful it could return without one. The Google Maps Geocoding API for example rejects a request that has no address and no other location input.

---

## 6. Code Implementation

A search endpoint with a required query parameter. The comments show the response for a request with q and one without it.

```python
from fastapi import FastAPI

app = FastAPI()

@app.get("/search")
def search_items(q: str):
    return {"query": q, "results": [f"Result for {q}"]}

# GET /search?q=books   -> 200 {"query": "books", "results": ["Result for books"]}
# GET /search           -> 422 {"detail": [{"type": "missing", "loc": ["query", "q"], "msg": "Field required", "input": null}]}
```

---

## 7. Libraries & Ecosystem

- Starlette which parses the query string of the URL.
- Pydantic which converts and validates query parameters just like path parameters.
- The docs at /docs which mark a required query parameter with a required label.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Required query parameters catch a missing essential value at the API boundary.
- The 422 error is clear and automatic with no manual checking code.
- The function signature honestly shows what the endpoint needs.

### 8.2 Limitations

- Making too many query parameters required makes an endpoint rigid to use.
- A required parameter has no fallback behaviour unlike an optional one covered in the next topic.
- Changing an optional query parameter to required later is a breaking change for existing clients.
- Required does not mean non empty. An empty string still passes unless you add a min_length rule.

### 8.3 Alternatives to consider

When a query parameter has a sensible fallback make it optional or give it a default value as shown in the next two topics. That is usually friendlier for clients.

---

## 9. Best Practices

- Make a query parameter required only when the endpoint cannot produce a sensible result without it.
- Choose clear names so a Field required error makes sense to whoever reads it.
- Add a min_length rule when empty text should also be rejected.

---

## 10. Real Company Usage

Search APIs commonly require the search term. The YouTube Data API search endpoint for example takes the search text in a q query parameter.

Currency and unit conversion APIs need both the source and the target unit and usually reject a request missing either one.

The OpenAPI specification has a required flag for every parameter and FastAPI sets it to true for query parameters that have no default.

---

## 11. Hands-on Project

This hands-on project mixes a path parameter and a required query parameter. The city comes from the path and the search text comes from the query string.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

stores = {
    "pune": ["Notebook", "Pen", "Laptop bag"],
    "indore": ["Notebook", "Water bottle"],
}

@app.get("/stores/{city}/search")
def search_store(city: str, q: str):
    items = stores.get(city, [])
    matches = [item for item in items if q.lower() in item.lower()]
    return {"city": city, "query": q, "matches": matches}

client = TestClient(app)
print(client.get("/stores/pune/search?q=note").json())
print(client.get("/stores/indore/search?q=BOTTLE").json())
r = client.get("/stores/pune/search")
print(r.status_code, r.json()["detail"][0]["loc"])

# Output
# {'city': 'pune', 'query': 'note', 'matches': ['Notebook']}
# {'city': 'indore', 'query': 'BOTTLE', 'matches': ['Water bottle']}
# 422 ['query', 'q']
```

The search is case insensitive because both sides are lowercased before comparing. The last call has no q so FastAPI rejects it and the error location is the query parameter q. Run the app with `fastapi dev main.py` and open `/docs`. q is marked required while city is shown as a path parameter.

## 12. Production Tips & Debugging

- If clients keep hitting a Field required error check whether that parameter really needs to be required.
- Use /docs to quickly see which query parameters are required.
- Think about existing clients before changing an optional query parameter to required.
- If the same key is sent twice like ?q=a&q=b a plain str parameter receives only the last value. Lists of values are covered later in this module.

> **Common mistake**
> 
> Making a query parameter required out of habit without asking whether a sensible default would make the endpoint easier to use.

---

## 13. Summary

A required query parameter is one with no default value. FastAPI rejects any request missing it with a clear 422 error.

- Use it when an endpoint cannot produce a sensible result without that value.
- It follows the same no default means required rule as normal Python functions.
- Required means present not non empty. Add min_length for that.
- The next topic covers optional query parameters which a request can succeed without.

