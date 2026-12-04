# Path Parameters

*AI Engineer › FastAPI › Path Parameters* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/path-parameters

The previous module covered the core HTTP methods FastAPI supports. This module goes deeper into path parameters. A path parameter is the part of a URL that identifies a specific resource such as the 42 in slash items slash 42.

Path parameters are one of the first building blocks you will use in almost every FastAPI endpoint that works with one specific resource. You already saw them in the PUT PATCH and DELETE topics. This topic explains properly how they work.

![A client requesting slash items slash 42 with 42 captured as item_id passed directly into your function](../images/path-parameters/1786050304231-669509606.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a product page needed each URL to identify one specific product like slash products slash 42 instead of every request returning the same generic response. With a path parameter FastAPI captured that 42 from the URL and passed it into the function as a value the code could use. The endpoint could now return the right product every time based only on what was in the URL.

### 1.2 The business problem

> 💡 **The business problem**
> 
> An API needs a way to tell which specific resource a request is about directly from the URL instead of every request to an endpoint behaving the same way.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A path parameter lets part of a URL act as a variable. FastAPI captures it and passes it into your function so the function knows which resource the request is about.

---

## 2. Core Concepts

### 2.1 What a path parameter is

A path parameter is a part of the URL path marked with curly braces in your route definition. FastAPI treats that part as a variable whose value changes from request to request.

### 2.2 Declaring one in FastAPI

You declare a path parameter by writing curly braces around a name in your route path like slash items slash curly item_id and adding a function parameter with the same name.

### 2.3 Names must match

The name inside the curly braces must match the name of the function parameter exactly. FastAPI uses this match to know which value goes where. If the names differ FastAPI does not raise an error at startup. It quietly treats the function parameter as a query parameter instead so every request fails with a 422 error saying that query parameter is missing.

### 2.4 Always required by default

A path parameter is always required. FastAPI has no optional path parameters because the route simply does not match a URL that is missing that part. A request to slash users with no id gets 404 Not Found from a slash users slash curly user_id route.

### 2.5 Type hints drive automatic conversion

Adding a type hint to a path parameter like item_id colon int tells FastAPI to convert and validate that value. Without a type hint the value always arrives as a string. Type conversion is covered in full depth in the next topic.

| Path | Function Parameter | Result |
|---|---|---|
| /items/{item_id} | item_id | Matches and the value is passed in |
| /items/{item_id} | itemId | Does not match. itemId becomes a required query parameter and requests fail with 422 |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using a path parameter**
> 
> - Decide which part of a URL should act as a variable such as an id.
> - Write that part of your route path in curly braces like curly item_id.
> - Add a function parameter with exactly the same name.
> - FastAPI captures the value from the URL on every request and passes it into your function.

![A path with curly braces treated by FastAPI as a variable its value captured from the actual URL](../images/path-parameters/1786050306042-309675448.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The name inside the curly braces must match the function parameter name. This exact match is how FastAPI knows which captured value goes into which parameter.

![A path with item_id in curly braces matched to a function parameter also named item_id names genuinely needing to match](../images/path-parameters/1786050307721-948113810.png)

A path parameter is always required since the route does not match a URL that is missing it.

![A path parameter always being required with the route genuinely not matching without it](../images/path-parameters/1786050309200-4417269.png)

---

## 5. Examples

### 5.1 A simple example

A route slash users slash curly user_id capturing whichever id appears in the URL. Without a type hint the value is always a string even when it looks like a number. A URL with no id does not match the route at all.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/users/{user_id}")
def read_user(user_id):
    return {"user_id": user_id}

client = TestClient(app)
print(client.get("/users/7").json())
print(client.get("/users/priya").json())
print(client.get("/users").status_code)

# {'user_id': '7'}
# {'user_id': 'priya'}
# 404
```

### 5.2 A slightly bigger example

A route slash orders slash curly order_id slash items capturing an order id and returning the items that belong to that order. The path parameter can sit in the middle of a path.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

order_items = {"A101": ["pen", "notebook"], "A102": ["water bottle"]}

@app.get("/orders/{order_id}/items")
def list_order_items(order_id):
    return {"order_id": order_id, "items": order_items.get(order_id, [])}

client = TestClient(app)
print(client.get("/orders/A101/items").json())
print(client.get("/orders/A999/items").json())

# {'order_id': 'A101', 'items': ['pen', 'notebook']}
# {'order_id': 'A999', 'items': []}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An e-commerce product detail page relies on a path parameter like slash products slash curly product_id. Every product gets its own unique URL so customers can bookmark share or link to one specific product page reliably.

---

## 6. Code Implementation

A basic path parameter example capturing an item id from the URL. The second snippet shows what happens when the names do not match.

```python
from fastapi import FastAPI

app = FastAPI()

@app.get("/items/{item_id}")
def read_item(item_id):
    return {"item_id": item_id}

# GET /items/42   -> {"item_id": "42"}
# GET /items/abc  -> {"item_id": "abc"}
```

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/items/{item_id}")
def read_item(id):
    return {"id": id}

client = TestClient(app)
r = client.get("/items/42")
print(r.status_code, r.json()["detail"][0]["loc"], r.json()["detail"][0]["msg"])

# 422 ['query', 'id'] Field required
```

---

## 7. Libraries & Ecosystem

- Starlette providing the routing that matches URLs and captures path parameters.
- Pydantic used together with type hints to validate and convert path parameters as covered in the next topic.
- The automatically generated docs at slash docs which list every path parameter for each route.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- One route definition can handle requests for any resource id.
- They are simple to declare using just curly braces in the path.
- They are documented automatically and appear in the interactive docs.

### 8.2 Limitations

- A path parameter is always required and cannot be made optional.
- Without a type hint a path parameter arrives as a string and needs manual conversion.
- Too many path parameters on one route make the URL structure harder to read.

### 8.3 Alternatives to consider

For a value that is optional or used to filter or sort results rather than identify one resource a query parameter is the better choice. Query parameters are covered in the next module.

---

## 9. Best Practices

- Use path parameters to identify one specific resource like an id.
- Always add a type hint to a path parameter to get automatic validation and conversion.
- Keep path parameter names clear like order_id and item_id rather than a vague id when a route has several parameters.

---

## 10. Real Company Usage

GitHub's public REST API is a good example. A path like slash repos slash curly owner slash curly repo slash issues slash curly issue_number uses three path parameters to identify one issue.

Public API style guides such as the Google API Improvement Proposals describe resources by a collection name followed by an id in the path like publishers slash 123 slash books slash 456.

Most URLs on the web follow this same pattern of a resource name followed by its id in the path.

---

## 11. Hands-on Project

Here is a small users API using a path parameter to identify each user. There is no type hint yet so the code converts the value by hand with int.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

users = {1: "Priya", 2: "Rahul", 3: "Aditi"}

@app.get("/users/{user_id}")
def get_user(user_id):
    return {"user_id": user_id, "name": users.get(int(user_id), "Unknown")}

client = TestClient(app, raise_server_exceptions=False)
for path in ["/users/1", "/users/2", "/users/9", "/users/abc"]:
    r = client.get(path)
    print(path, r.status_code, r.text)

# /users/1 200 {"user_id":"1","name":"Priya"}
# /users/2 200 {"user_id":"2","name":"Rahul"}
# /users/9 200 {"user_id":"9","name":"Unknown"}
# /users/abc 500 Internal Server Error
```

Run it and read the four lines. The first three work although user_id comes back as the string 1 and not the number 1. The last one crashes because int of abc raises a ValueError inside your function and the client gets a 500 Internal Server Error. The next topic fixes both problems with one type hint.

---

## 12. Production Tips & Debugging

- If a path parameter is not being captured check that the name in the curly braces matches your function parameter name. A 422 error mentioning a missing query parameter is the usual sign.
- Use the generated docs at slash docs to confirm which parameters a route expects and where FastAPI thinks each one comes from.
- Keep path parameter names consistent across related routes for a clearer API.

> **Common mistake**
> 
> Using a different name in the route path than in the function such as item_id in the path but id in the function. FastAPI then treats id as a required query parameter and every request fails with a 422 error.

---

## 13. Summary

A path parameter lets part of a URL act as a variable that FastAPI captures and passes into your function.

- It is always required and its name must match between the route path and the function parameter.
- It is the standard way to identify a specific resource within a URL.
- The next topic covers type conversion which is how FastAPI turns a path parameter into a properly typed value.

