# Enum Parameters

*AI Engineer › FastAPI › Path Parameters* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/enum-parameters

The previous topic covered path validation which adds rules like greater than zero to a path parameter. This topic covers enum parameters which restrict a path parameter to one of a fixed set of allowed values like pending shipped or delivered.

An enum is one of the cleanest ways to say this value can only be one of these exact options. FastAPI supports it directly. You write the enum class once and FastAPI handles the checking the error message and the documentation.

![A status path parameter restricted to pending shipped or delivered with anything else rejected automatically](../images/enum-parameters/1786050503472-926935617.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building an order filtering endpoint accepted the status as a plain string. Soon some requests sent Pending others sent pending and one client sent Pendng with a typo. The typo silently returned an empty list instead of an error so the bug stayed hidden for weeks. Switching the path parameter to an Enum listing the exact valid statuses fixed this. Any typo or unexpected value was now rejected with a 422 error that listed the allowed values.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A plain string path parameter accepts any text at all including typos and unexpected values. These cause silent wrong results instead of a clear error.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> An enum parameter restricts a value to a fixed known set of options. A typo or invalid value is caught immediately with a clear error and your function only ever sees valid values.

---

## 2. Core Concepts

### 2.1 What an enum is

An enum short for enumeration is a Python class from the built in `enum` module that defines a fixed set of named values. For FastAPI you usually write `class OrderStatus(str, Enum)`. Inheriting from str as well makes each member behave like a string so it compares equal to the text pending and turns into plain text in the JSON response. On Python 3.11 and later `StrEnum` from the enum module does the same job.

### 2.2 Using an enum as a type hint

You use the enum class directly as the type hint like `status: OrderStatus`. Inside your function status is an enum member not raw text. You can compare it with `status is OrderStatus.delivered` or read the text with `status.value`.

### 2.3 Automatic validation against the enum

FastAPI checks the incoming text against the values of your enum. The match is exact and case sensitive. So with a value of pending the URL text Pending is rejected. The 422 error message lists every allowed value which makes the mistake easy for the client to fix.

### 2.4 Shown as a dropdown in the docs

FastAPI writes the allowed values into the OpenAPI schema. The interactive docs at `/docs` then show the parameter as a dropdown of valid options instead of a free text box.

### 2.5 Enum versus a plain string with manual checks

Using an enum is cleaner and safer than accepting a plain string and checking it against a list yourself. The allowed values live in one class and FastAPI handles the validation the error message and the documentation for you.

| Approach | Invalid Value Handling | Shown in Docs As |
|---|---|---|
| Plain str | Accepted with no automatic check | Free text box |
| Plain str with manual if check | Rejected only if you remember to write the check | Free text box |
| Enum | Rejected automatically with a 422 listing allowed values | Dropdown of allowed values |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using an enum path parameter**
> 
> - Define a class that inherits from str and Enum and list every valid option.
> - Use that class as the type hint for your path parameter.
> - FastAPI compares the incoming text with every value in the enum.
> - A match arrives in your function as an enum member and anything else is rejected with a 422 error.

![A Python Enum class listing every valid option used directly as a type hint](../images/enum-parameters/1786050505422-554263109.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Because FastAPI reads your enum directly the interactive documentation shows it as a dropdown of valid options rather than a plain free text field.

![An Enum path parameter shown as a dropdown in the interactive docs rather than free text](../images/enum-parameters/1786050507948-843756404.png)

A plain string status accepts any text at all while an enum accepts only the values you defined.

![Accepting a status value a plain string allowing any text an enum accepting only real defined options](../images/enum-parameters/1786050509577-494542738.png)

---

## 5. Examples

### 5.1 A simple example

An enum restricting an order status path parameter to exactly pending shipped or delivered. Notice that Pending with a capital P is rejected because the match is case sensitive. The test client from `fastapi.testclient` calls the app directly without starting a server so you can see the exact response.

```python
from enum import Enum

from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

class OrderStatus(str, Enum):
    pending = "pending"
    shipped = "shipped"
    delivered = "delivered"

@app.get("/orders/status/{status}")
def get_orders_by_status(status: OrderStatus):
    return {"status": status, "is_done": status is OrderStatus.delivered}

client = TestClient(app)
print(client.get("/orders/status/delivered").json())
r = client.get("/orders/status/Pending")
print(r.status_code, r.json()["detail"][0]["msg"])

# Output
# {'status': 'delivered', 'is_done': True}
# 422 Input should be 'pending', 'shipped' or 'delivered'
```

### 5.2 A slightly bigger example

An enum restricting a sort direction path parameter to exactly asc or desc. A typo like ascending is caught immediately and the function uses the member to decide the sort order.

```python
from enum import Enum

from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

class SortDirection(str, Enum):
    asc = "asc"
    desc = "desc"

prices = [499, 120, 999, 250]

@app.get("/products/sorted/{direction}")
def sorted_prices(direction: SortDirection):
    reverse = direction == SortDirection.desc
    return {"direction": direction.value, "prices": sorted(prices, reverse=reverse)}

client = TestClient(app)
print(client.get("/products/sorted/desc").json())
print(client.get("/products/sorted/ascending").status_code)

# Output
# {'direction': 'desc', 'prices': [999, 499, 250, 120]}
# 422
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A content moderation API records a reviewer decision in the URL like `/reviews/42/approve`. An enum restricts the decision to approve reject or flag so a misspelled decision like aprove can never be recorded against a real piece of content. The example below runs this route with the test client.

---

## 6. Code Implementation

Defining an enum and using it in a path parameter. The function compares the member with the enum and returns a message based on it.

```python
from enum import Enum

from fastapi import FastAPI

app = FastAPI()

class OrderStatus(str, Enum):
    pending = "pending"
    shipped = "shipped"
    delivered = "delivered"

@app.get("/orders/status/{status}")
def get_orders_by_status(status: OrderStatus):
    if status is OrderStatus.pending:
        message = "These orders are waiting to be packed"
    else:
        message = f"Showing orders with status {status.value}"
    return {"status": status, "message": message}

# GET /orders/status/pending   -> 200 {"status": "pending", "message": "These orders are waiting to be packed"}
# GET /orders/status/shipped   -> 200 {"status": "shipped", "message": "Showing orders with status shipped"}
# GET /orders/status/typo      -> 422 enum error listing the allowed values
```

---

## 7. Libraries & Ecosystem

- The Python built in enum module which provides Enum and on Python 3.11 and later StrEnum.
- Pydantic which performs the check against the enum values underneath.
- Swagger UI at /docs which renders an enum parameter as a dropdown.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Enums remove a whole category of typo bugs by catching them immediately.
- They are documented automatically as a dropdown rather than free text.
- Valid values live in one place your enum class instead of scattered checks.

### 8.2 Limitations

- Adding a new valid option means updating the enum and redeploying the app.
- An enum is the wrong choice for an open ended value like a search term.
- Matching is case sensitive so clients must send the exact text.

### 8.3 Alternatives to consider

When the set of valid options is large or changes often and lives in a database rather than in code accept a plain string and check it against the database inside your function. A hardcoded enum fits values that change only with a code release.

---

## 9. Best Practices

- Use an enum for any path parameter with a fixed small set of valid values.
- Keep enum values identical to how they are stored elsewhere like your database.
- Use lowercase values consistently so clients do not have to guess the casing.

---

## 10. Real Company Usage

Order and shipment status fields on e-commerce platforms are a classic fixed set of values and are commonly modelled as enums.

Sorting endpoints commonly restrict direction to asc or desc. The official FastAPI tutorial on path parameters also uses an enum for its predefined values example.

The OpenAPI specification has an enum keyword for exactly this purpose and FastAPI fills it from your class so client code generators can create matching types.

---

## 11. Hands-on Project

This hands-on version records a moderation decision for a review. It combines a normal int path parameter with an enum path parameter and calls both a valid and a misspelled URL.

```python
from enum import Enum

from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

class Decision(str, Enum):
    approve = "approve"
    reject = "reject"
    flag = "flag"

@app.post("/reviews/{review_id}/{decision}")
def record_decision(review_id: int, decision: Decision):
    return {"review_id": review_id, "decision": decision}

client = TestClient(app)
print(client.post("/reviews/42/approve").json())
r = client.post("/reviews/42/aprove")
print(r.status_code, r.json()["detail"][0])

# Output
# {'review_id': 42, 'decision': 'approve'}
# 422 {'type': 'enum', 'loc': ['path', 'decision'], 'msg': "Input should be 'approve', 'reject' or 'flag'", 'input': 'aprove', 'ctx': {'expected': "'approve', 'reject' or 'flag'"}}
```

The misspelled aprove never reaches your function. The error shows the type enum the parameter name in loc and the allowed values in msg. Run the same app with `fastapi dev main.py` and open `/docs`. The decision field shows as a dropdown with approve reject and flag.

## 12. Production Tips & Debugging

- If invalid status values keep appearing in your data consider whether that field should be an enum.
- Keep enum values identical between your API layer and your database.
- Treat removing or renaming an enum value as a breaking change for existing clients.

> **Common mistake**
> 
> Accepting a status or category as a plain string for convenience and only later discovering that different capitalisations and typos had been silently accepted the whole time.

---

## 13. Summary

An enum parameter restricts a path parameter to a fixed set of valid values and catches a typo or invalid value immediately with a clear error.

- Write class Name(str, Enum) and use the class as the type hint.
- The match is exact and case sensitive.
- It is shown as a dropdown in the interactive documentation.
- The next and final topic in this module covers multiple path parameters on one route.

