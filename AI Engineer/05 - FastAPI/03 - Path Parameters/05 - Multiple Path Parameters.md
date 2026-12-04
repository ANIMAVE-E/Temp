# Multiple Path Parameters

*AI Engineer › FastAPI › Path Parameters* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/multiple-path-parameters

This module has covered path parameters type conversion validation and enums each working with a single path parameter. This final topic covers using several path parameters together on one route.

Multiple path parameters come up constantly in real APIs especially for nested resources like an order that belongs to a specific user. A URL like `/users/7/orders/42` reads naturally as order 42 of user 7.

![A path capturing both a user id and an order id together two separate parameters from one single URL](../images/multiple-path-parameters/1786050565755-328450846.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building an order details endpoint first looked up orders by order id alone using `/orders/{order_id}`. A tester changed the number in the URL and saw another customer order. The team moved to `/users/{user_id}/orders/{order_id}` and looked up the pair together. The endpoint now returns the order only if it matches both the user and the order id. In a real app the user id is also checked against the logged in user which you will learn in the authentication module.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some resources only make sense inside another resource like an order belonging to a specific user. Identifying the child alone is not enough information to answer the request safely.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Multiple path parameters let a single route capture a nested relationship directly from the URL. Each identifier gets its own type and its own validation.

---

## 2. Core Concepts

### 2.1 Declaring several path parameters

You can include more than one curly brace section in a single route path like `/users/{user_id}/orders/{order_id}`. Each section becomes its own path parameter and each needs a function parameter with the same name.

### 2.2 Nested resources

Multiple path parameters are common for nested resources where a child like an order only makes sense in the context of a parent like the user it belongs to.

### 2.3 Order in the path order in the function

FastAPI matches path parameters to function parameters by name not by position. The order of the parameters in your function signature does not have to match the order of the sections in the URL. The country and city example below declares city first and still works.

### 2.4 Each validated independently

Every path parameter is validated on its own with its own type hint and its own Path rules. If several are invalid FastAPI reports all of the failures together in one 422 response with one entry per parameter.

### 2.5 A practical limit on how many to use

FastAPI supports many path parameters on one route but a URL with too many becomes hard to read. Two or three levels of nesting is a common practical limit.

| Path | Captured Parameters | Example URL |
|---|---|---|
| /users/{user_id}/orders/{order_id} | user_id and order_id | /users/7/orders/42 |
| /countries/{country}/cities/{city} | country and city | /countries/india/cities/pune |
| /organizations/{org_id}/projects/{project_id} | org_id and project_id | /organizations/10/projects/2 |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using multiple path parameters**
> 
> - Identify the nested relationship your URL needs to express like an order belonging to a user.
> - Write the route path with a curly brace section for each identifier.
> - Add a function parameter with the same name and a type hint for each one.
> - FastAPI captures and validates each one independently and passes all of them into your function.
> - Inside the function check that the child really belongs to the parent.

![A nested resource an order belonging to a user with both ids captured together in one path](../images/multiple-path-parameters/1786050567851-287144134.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

FastAPI reads the values from the URL by position in the path and then hands them to your function by name. That is why the order of parameters in your function signature does not matter.

![A path with user_id appearing first and order_id second matched left to right in path order](../images/multiple-path-parameters/1786050569555-6173266.png)

Each path parameter on a route is validated independently with its own type and its own rules regardless of how many others exist on that route.

![Multiple path parameters each validated on its own with its own type and its own rules](../images/multiple-path-parameters/1786050571215-438822057.png)

---

## 5. Examples

### 5.1 A simple example

A route capturing both a country and a city like `/countries/india/cities/pune`. The function lists city before country to show that matching is by name.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/countries/{country}/cities/{city}")
def get_city(city: str, country: str):
    return {"country": country, "city": city}

client = TestClient(app)
print(client.get("/countries/india/cities/pune").json())

# Output
# {'country': 'india', 'city': 'pune'}
```

### 5.2 A slightly bigger example

A route capturing a user id and an order id with a positive number rule on each. One bad request with two invalid values returns two separate errors.

```python
from typing import Annotated

from fastapi import FastAPI, Path
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/users/{user_id}/orders/{order_id}")
def get_user_order(
    user_id: Annotated[int, Path(gt=0)],
    order_id: Annotated[int, Path(gt=0)],
):
    return {"user_id": user_id, "order_id": order_id}

client = TestClient(app)
print(client.get("/users/1/orders/42").json())
r = client.get("/users/0/orders/abc")
for error in r.json()["detail"]:
    print(error["loc"], error["msg"])

# Output
# {'user_id': 1, 'order_id': 42}
# ['path', 'user_id'] Input should be greater than 0
# ['path', 'order_id'] Input should be a valid integer, unable to parse string as an integer
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A multi tenant SaaS platform keeps each customer organization data separate. It uses a route like `/organizations/{org_id}/projects/{project_id}` and only returns a project if it belongs to that organization. The hands-on project below builds this pattern and also shows why route order matters.

---

## 6. Code Implementation

A route using two path parameters together and verifying that the order belongs to the user. The function returns 404 when the pair does not exist.

```python
from fastapi import FastAPI, HTTPException

app = FastAPI()

orders_db = {(1, 42): {"item": "Notebook"}, (1, 43): {"item": "Pen"}}

@app.get("/users/{user_id}/orders/{order_id}")
def get_user_order(user_id: int, order_id: int):
    order = orders_db.get((user_id, order_id))
    if order is None:
        raise HTTPException(status_code=404, detail="Order not found for this user")
    return {"user_id": user_id, "order_id": order_id, **order}

# GET /users/1/orders/42   -> 200 {"user_id": 1, "order_id": 42, "item": "Notebook"}
# GET /users/2/orders/42   -> 404 {"detail": "Order not found for this user"}
```

---

## 7. Libraries & Ecosystem

- Starlette which provides the routing that matches several path parameters in one URL.
- Pydantic which validates each path parameter against its own type and rules.
- An ORM like SQLAlchemy where the ownership check usually becomes a query filtering on both ids.
- The docs at /docs which list every path parameter of a route.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A URL can express a nested relationship directly.
- Each parameter is validated independently so the validation stays simple.
- It matches how many REST APIs are structured with resources nested under other resources.

### 8.2 Limitations

- Too many path parameters make a URL hard to read and remember.
- Checking that a child belongs to its parent still needs explicit logic in your function.
- A very deeply nested URL often signals a design worth reconsidering.

### 8.3 Alternatives to consider

When the child id is already unique across the whole system a flat route like `/orders/{order_id}` plus an ownership check against the logged in user inside the function can be simpler than a fully nested URL.

---

## 9. Best Practices

- Use multiple path parameters for nested resources not to combine unrelated values.
- Keep nesting to two or three levels.
- Always verify the parent child relationship in your function. The URL shape alone guarantees nothing.
- Declare fixed paths like /projects/latest before parameter paths like /projects/{project_id}.

---

## 10. Real Company Usage

The GitHub REST API uses nested paths like `/repos/{owner}/{repo}/issues/{issue_number}` where three path parameters together identify one issue.

The Stripe API nests some resources under their parent too for example the balance transactions of a customer live under `/v1/customers/{customer}/balance_transactions`.

The OWASP API Security Top 10 lists Broken Object Level Authorization as its first risk. It is exactly the bug of returning a child object without checking that the caller is allowed to see it.

---

## 11. Hands-on Project

Here is a small multi tenant projects API. It has two routes that share the same prefix. The fixed route `/projects/latest` is declared first.

```python
from fastapi import FastAPI, HTTPException
from fastapi.testclient import TestClient

app = FastAPI()

projects_db = {
    (10, 1): {"name": "Payments revamp"},
    (10, 2): {"name": "Mobile app"},
    (20, 1): {"name": "Data warehouse"},
}

@app.get("/organizations/{org_id}/projects/latest")
def latest_project(org_id: int):
    ids = [p for (o, p) in projects_db if o == org_id]
    if not ids:
        raise HTTPException(status_code=404, detail="No projects for this organization")
    return {"org_id": org_id, "project_id": max(ids)}

@app.get("/organizations/{org_id}/projects/{project_id}")
def get_project(org_id: int, project_id: int):
    project = projects_db.get((org_id, project_id))
    if project is None:
        raise HTTPException(status_code=404, detail="Project not found in this organization")
    return {"org_id": org_id, "project_id": project_id, **project}

client = TestClient(app)
print(client.get("/organizations/10/projects/2").json())
print(client.get("/organizations/20/projects/2").json())
print(client.get("/organizations/10/projects/latest").json())

# Output
# {'org_id': 10, 'project_id': 2, 'name': 'Mobile app'}
# {'detail': 'Project not found in this organization'}
# {'org_id': 10, 'project_id': 2}
```

Project 2 exists for organization 10 but not for organization 20 so the second call returns 404. FastAPI checks routes in the order you declare them. If you move the latest route below the project_id route the text latest is matched against `{project_id}` first and you get a 422 error because latest is not an integer. Try swapping them to see it.

## 12. Production Tips & Debugging

- If a nested lookup returns data for the wrong parent check that your function uses both ids together not just the child id.
- Keep nested URL structures shallow at two or three levels.
- Test with a mismatched pair of ids not just the happy path.
- If a fixed path returns a 422 for a path parameter check whether a parameter route declared above it is catching the request.

> **Common mistake**
> 
> Capturing a parent id like user_id in the path but never using it in the lookup. Any user can then read another user data just by guessing a valid order id.

---

## 13. Summary

Multiple path parameters let a single route capture several identifiers together. They are commonly used for nested relationships like an order belonging to a specific user.

- Each parameter is matched by name and validated independently.
- Your function must verify the relationship between them. It is not automatic.
- Declare fixed routes before parameter routes that share the same prefix.
- This closes the Path Parameters module. The next module covers query parameters another way to pass data through a URL.

