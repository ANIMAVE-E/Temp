# Enums

*AI Engineer › FastAPI › Pydantic* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/enums

Some fields should only ever hold one of a small fixed set of values like a status that is pending shipped or delivered and nothing else. An earlier topic used Enum for path parameters. This topic uses Python Enum classes as field types inside Pydantic models.

An Enum field restricts input to its listed members rejecting anything outside that fixed set automatically.

![A Status Enum class a field typed as Status only listed values accepted](../images/enums/1786053815713-486295712.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team using a plain str field for order status kept seeing typos slip in shiped instead of shipped or inconsistent casing like Pending versus pending. Switching that field to an Enum with the exact allowed values fixed both problems at once any request sending a value outside that fixed list was rejected immediately with a clear list of what was actually valid.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A plain string field for something like a status allows any text at all letting typos and inconsistent values creep into the system with no warning.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Enum restricts a field to a fixed known set of values catching invalid input immediately and documenting the valid choices clearly.

---

## 2. Core Concepts

### 2.1 Defining an Enum

An Enum class lists its allowed members as class attributes each with an underlying value commonly a string.

### 2.2 Using an Enum as a field type

Typing a field with an Enum class restricts it to exactly those members nothing else validates.

### 2.3 str Enum for clean JSON

Inheriting from both str and Enum or from StrEnum which Python 3.11 added makes every member a real string. Status.shipped == "shipped" is then True which keeps comparisons with plain strings from a database or a config file simple. The JSON output is the plain value either way because Pydantic always serializes an Enum member to its value in JSON mode. StrEnum has one more advantage. Formatting a member in an f-string gives shipped while a str plus Enum member gives Status.shipped on Python 3.12.

### 2.4 Enums improve the generated docs

The generated schema lists the exact allowed values of an Enum field. Swagger UI shows them as a dropdown for query and path parameters and as an enum list in the schema view for request bodies which helps anyone integrating with the API.

| Approach | Behavior |
|---|---|
| status: str | Any string accepted typos possible |
| status: Status (plain Enum) | Only listed members accepted. Member is not equal to a plain string |
| status: Status (str Enum or StrEnum) | Only listed members accepted. Member also behaves as a plain string |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using an Enum field**
> 
> - Define an Enum class listing every valid value.
> - Use that Enum as a field type on your model.
> - A client sends one of the listed values as a string.
> - Anything outside that fixed set gets rejected automatically.

![An Enum member PENDING its value the plain string pending sent and received as plain text in JSON](../images/enums/1786053817887-281695779.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

One of the most visible benefits of an Enum is what it does to the generated schema. A free text field becomes a documented list of allowed values that client code generators can turn into their own enum types.

![An Enum class shown in the generated docs as a dropdown only valid choices selectable](../images/enums/1786053819595-63938039.png)

---

## 5. Examples

### 5.1 A simple example

A Status Enum with pending shipped and delivered as its only allowed values. Matching is exact so Shipped with a capital S is rejected with a message that lists the valid values.

```python
from enum import Enum
from pydantic import BaseModel, ValidationError

class Status(str, Enum):
    pending = "pending"
    shipped = "shipped"
    delivered = "delivered"

class Order(BaseModel):
    id: int
    status: Status = Status.pending

print(Order(id=1, status="shipped").status)
print(Order(id=2).status is Status.pending)

try:
    Order(id=3, status="Shipped")
except ValidationError as e:
    print(e.errors()[0]["msg"])

# Output
# Status.shipped
# True
# Input should be 'pending', 'shipped' or 'delivered'

```

### 5.2 A slightly bigger example

A Role StrEnum used across both a request model and a response model keeping the allowed roles consistent everywhere. The output shows that model_dump keeps the Enum member while mode json gives the plain string.

```python
from enum import StrEnum
from pydantic import BaseModel

class Role(StrEnum):
    admin = "admin"
    editor = "editor"
    viewer = "viewer"

class InviteRequest(BaseModel):
    email: str
    role: Role = Role.viewer

class MemberOut(BaseModel):
    email: str
    role: Role

invite = InviteRequest(email="neha@example.com", role="editor")
member = MemberOut(email=invite.email, role=invite.role)

print(member.role == "editor", f"{member.role}")
print(member.model_dump())
print(member.model_dump(mode="json"))
print([r.value for r in Role])

# Output
# True editor
# {'email': 'neha@example.com', 'role': <Role.editor: 'editor'>}
# {'email': 'neha@example.com', 'role': 'editor'}
# ['admin', 'editor', 'viewer']

```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A support ticket system defined a Priority Enum with low medium high and urgent as its only members. Every part of the system the creation endpoint the update endpoint and internal filtering logic referenced this same Enum keeping the exact set of valid priorities perfectly consistent across the entire codebase with no risk of a stray misspelled value anywhere.

---

## 6. Code Implementation

An order model using a str Enum for its status field.

```python
from enum import Enum
from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI()

class Status(str, Enum):
    pending = "pending"
    shipped = "shipped"
    delivered = "delivered"

class Order(BaseModel):
    id: int
    status: Status = Status.pending

@app.post("/orders")
def create_order(order: Order):
    return order

# {"id": 1, "status": "shipped"} is valid
# {"id": 1, "status": "shiped"} is rejected
```

---

## 7. Libraries & Ecosystem

- Python standard library Enum and StrEnum the foundation for defining a fixed set of allowed values.
- Pydantic validating a field against an Enum class directly and serializing members to their values in JSON.
- The automatically generated schema listing the allowed values which Swagger UI shows as a dropdown for query and path parameters.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Eliminates typos and inconsistent casing for fields with a fixed set of values.
- Makes the generated docs clearer showing exactly what values are valid.
- Keeps the same fixed set reusable and consistent across multiple models.

### 8.2 Limitations

- Adding a new valid value means updating the Enum class and redeploying not a runtime configuration change.
- Enum values shared across many models can create tight coupling if that fixed set differs by context.
- A very large Enum can make the generated docs dropdown unwieldy.

### 8.3 Alternatives to consider

If the set of valid values changes frequently at runtime a database-backed lookup table might fit better than a hardcoded Enum.

---

## 9. Best Practices

- Use StrEnum on Python 3.11 and later or str plus Enum on older versions for API facing fields so members compare equal to plain strings.
- Keep an Enum limited to values that are truly fixed at the code level.
- Reuse the same Enum class across request and response models where the same fixed set applies.
- Use model_dump(mode="json") when you need plain strings in a dict for example before writing to a cache.

---

## 10. Real Company Usage

Order and shipment tracking systems commonly use Enum fields for status values across their entire API surface.

Support and ticketing platforms use Enum fields for priority and category values shown consistently in dropdowns.

Role based access systems often use Enum fields to define the fixed set of valid user roles.

---

## 11. Hands-on Project

Here is a working order endpoint that you can run as a plain script. TestClient sends a valid and an invalid status and the last line prints the allowed values from the generated schema.

```python
from enum import Enum
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Status(str, Enum):
    pending = "pending"
    shipped = "shipped"
    delivered = "delivered"

class Order(BaseModel):
    id: int
    status: Status = Status.pending

@app.post("/orders")
def create_order(order: Order):
    return order

client = TestClient(app)
print(client.post("/orders", json={"id": 1, "status": "shipped"}).json())
bad = client.post("/orders", json={"id": 2, "status": "shiped"})
print(bad.status_code, bad.json()["detail"][0]["msg"])
print(app.openapi()["components"]["schemas"]["Status"]["enum"])

# Output
# {'id': 1, 'status': 'shipped'}
# 422 Input should be 'pending', 'shipped' or 'delivered'
# ['pending', 'shipped', 'delivered']

```

Run it and compare the three lines with the output above. Then start the app with fastapi dev and open the docs page at /docs. Expand the Status schema at the bottom and you will see the three allowed values listed.

---

## 12. Production Tips & Debugging

- If a value that should be valid gets rejected check whether the Enum class was updated to include it and whether the casing matches exactly.
- Compare a field with Status.shipped rather than the raw string when the Enum is a plain Enum since a plain member is not equal to its string.
- Keep Enum definitions in a shared module when reused across multiple models.

> **Common mistake**
> 
> Using a plain Enum and then comparing the field with a raw string like order.status == "shipped". The comparison is always False for a plain Enum member. Use str plus Enum or StrEnum or compare with Status.shipped instead.

---

## 13. Summary

Enum fields restrict a value to a fixed known set catching typos and inconsistent values automatically.

- str Enum and StrEnum members behave like plain strings in comparisons and the JSON output is always the plain value.
- The generated schema lists the exact allowed values of an Enum field.
- The next topic covers Custom Validation for rules an Enum or Field constraint alone cannot express.

