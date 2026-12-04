# Default Values

*AI Engineer › FastAPI › Pydantic* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/default-values-2

Earlier topics used simple default values like None or zero. This topic goes deeper into defaults. It covers values that must be fresh for every instance like a timestamp or an ID and it explains what really happens with mutable defaults like lists and dicts in Pydantic.

A default written as a plain value is computed once when the class is defined. default_factory takes a function instead and calls it for every new instance so each one gets its own fresh value.

![A tags list field using default_factory=list giving every instance its own fresh list](../images/default-values-2/1786053565508-819131904.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team gave the created_at field of an Order model a default of datetime.now() written straight in the class. Every order saved after a restart showed the same timestamp which was the exact moment the server had started. The call ran once when Python read the class and that single value was reused for every order. Switching to Field with default_factory equal to datetime.now fixed it immediately since the function is now called again for every new order.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A default that is computed once gets reused by every instance that does not set the field. For a timestamp or an ID that means many records silently share one value. In plain Python function defaults and class attributes the same thing happens with lists and dicts which leads to confusing bugs where unrelated objects appear to affect each other.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Field default_factory creates a brand new value for every instance. It fixes per instance values like time and IDs and it is the clearest and most portable way to give a list or dict field an empty default.

---

## 2. Core Concepts

### 2.1 Simple defaults

Numbers strings booleans and None are immutable so a plain default value is safe for these types.

### 2.2 The mutable default problem

Lists dicts and sets are mutable. In a plain Python function default or a dataclass a single shared object would leak changes between callers and dataclasses even refuse a plain list default for this reason. Pydantic is safer here. It copies a plain mutable default like [] for each new instance so items: list[str] = [] does not leak. Most teams still write default_factory=list so the intent is obvious and the habit stays correct outside Pydantic too.

### 2.3 default_factory for fresh values

default_factory takes a callable like list dict datetime.now or a small function wrapping uuid4 and calls it fresh for every new instance. Recent Pydantic 2 releases also accept a factory with one parameter. Pydantic passes it a dict of the fields validated so far so a default can depend on an earlier field.

### 2.4 Default versus required

Any field with either default or default_factory set becomes optional. A field with neither stays required.

| Default Style | Safe For |
|---|---|
| Field(default=0) | Immutable values like int str bool |
| Field(default_factory=list) | Mutable values like list dict set with clear intent |
| Field(default_factory=datetime.now) | Values that must be fresh per instance like time or IDs |
| created_at: datetime = datetime.now() | Nothing. It is computed once and shared by every instance |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow choosing a default**
> 
> - Ask whether the value must be computed fresh for each instance like a timestamp or an ID. If yes use default_factory.
> - Check whether the field type is mutable like a list or dict. If yes use default_factory as a clear habit.
> - Otherwise a plain default value is safe.
> - Every new instance now gets its own independent value.

![A plain mutable default being shared across instances as a bug default_factory giving a fresh value every time](../images/default-values-2/1786053567501-699715955.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The choice between a plain default and default_factory comes down to two questions. Is the value mutable and must it be computed fresh for each instance? If either answer is yes reach for default_factory.

![A simple immutable default being fine as is a mutable default needing default_factory instead](../images/default-values-2/1786053569372-47628216.png)

---

## 5. Examples

### 5.1 A simple example

A status field defaulting to the plain string pending and a quantity defaulting to 1. Both are immutable so plain defaults are safe and both fields become optional.

```python
from pydantic import BaseModel

class Order(BaseModel):
    item: str
    status: str = "pending"
    quantity: int = 1

print(Order(item="pen"))
print(Order(item="book", status="shipped"))

# Output
# item='pen' status='pending' quantity=1
# item='book' status='shipped' quantity=1

```

### 5.2 A slightly bigger example

A cart model with an items field using default_factory=list and a created_at field using default_factory=datetime.now. The BadCart version shows what goes wrong when the time is written as a plain default.

```python
import time
from datetime import datetime
from pydantic import BaseModel, Field

class BadCart(BaseModel):
    created_at: datetime = datetime.now()

class Cart(BaseModel):
    items: list[str] = Field(default_factory=list)
    created_at: datetime = Field(default_factory=datetime.now)

a = BadCart()
time.sleep(0.01)
b = BadCart()
print(a.created_at == b.created_at)

c = Cart()
time.sleep(0.01)
d = Cart()
c.items.append("pen")
print(c.created_at == d.created_at)
print(c.items, d.items)

# Output
# True
# False
# ['pen'] []

```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An order service gave its order_id field a default of str(uuid4()) written directly in the class. The ID was generated once when the module loaded so every order created by that process got the same ID and the database rejected the second insert as a duplicate key. Moving the call into a small new_order_id function passed as default_factory gave every order its own ID and the bug disappeared.

---

## 6. Code Implementation

A cart model using default_factory for its collections and for its creation time.

```python
from datetime import datetime
from fastapi import FastAPI
from pydantic import BaseModel, Field

app = FastAPI()

class Cart(BaseModel):
    owner: str
    items: list[str] = Field(default_factory=list)
    metadata: dict[str, str] = Field(default_factory=dict)
    created_at: datetime = Field(default_factory=datetime.now)

@app.post("/carts")
def create_cart(cart: Cart):
    return cart

# Every Cart built without items gets its own empty list and dict
# and its own created_at taken at the moment it was created.

```

A factory can also take one parameter. Pydantic passes it the fields validated so far so total below can be worked out from price and gst_rate. This only works because total is declared after the fields it reads. new_order_id shows the safe way to generate an ID per instance.

```python
from uuid import uuid4
from pydantic import BaseModel, Field

def new_order_id() -> str:
    return str(uuid4())

class Order(BaseModel):
    order_id: str = Field(default_factory=new_order_id)
    item: str
    price: float
    gst_rate: float = 0.18
    total: float = Field(default_factory=lambda data: round(data["price"] * (1 + data["gst_rate"]), 2))

a = Order(item="pen", price=100)
b = Order(item="book", price=250, gst_rate=0.05)
print(a.order_id != b.order_id)
print(a.total, b.total)

# Output
# True
# 118.0 262.5

```

---

## 7. Libraries & Ecosystem

- Pydantic Field providing default_factory for fresh per instance values and for clear collection defaults.
- Python itself where the mutable default trap exists for plain function arguments. The dataclasses module raises an error for a plain list default and asks for default_factory.
- The automatically generated docs showing plain defaults in the schema. A factory default has no fixed value so the docs show no default for it.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Gives every instance a fresh value for timestamps IDs and collections.
- Keeps every model instance properly independent of every other instance.
- Works with any callable not just list and dict for more elaborate default construction.

### 8.2 Limitations

- Easy to forget since a default written as datetime.now() or str(uuid4()) does not raise any error. It just silently gives every instance the same value.
- A factory takes either no arguments or one argument holding the already validated fields. Anything more complex needs a small wrapper function or a model validator.
- The generated docs cannot show a concrete default for a factory field since the value only exists once an instance is created.

### 8.3 Alternatives to consider

For a default that depends on another field a one parameter default_factory works when that field is declared earlier in the model. For anything more involved a model validator covered later in this module can compute it from the rest of the data.

---

## 9. Best Practices

- Always use default_factory for timestamps IDs and anything else that must be fresh per instance.
- Use default_factory for list dict and set fields as a consistent habit even though Pydantic copies plain mutable defaults.
- Keep default_factory functions small and side effect free.
- Test that two separately created instances get different IDs and timestamps and do not share collection state.

---

## 10. Real Company Usage

Shopping cart and wishlist models across e-commerce platforms rely on default_factory for their item lists.

Configuration and settings models commonly use default_factory for nested dict based options.

Event and logging systems use default_factory for event IDs timestamps and tags attached to every event.

---

## 11. Hands-on Project

Here is a working cart endpoint that you can run as a plain script. TestClient sends two requests to the app without starting a server.

```python
from datetime import datetime
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel, Field

app = FastAPI()

class Cart(BaseModel):
    owner: str
    items: list[str] = Field(default_factory=list)
    created_at: datetime = Field(default_factory=datetime.now)

@app.post("/carts")
def create_cart(cart: Cart):
    cart.items.append("welcome-coupon")
    return cart

client = TestClient(app)
first = client.post("/carts", json={"owner": "asha"}).json()
second = client.post("/carts", json={"owner": "ravi"}).json()
print(first["items"], second["items"])
print(first["created_at"] != second["created_at"])

```

Run it and confirm each cart comes back with exactly one welcome-coupon item and a different created_at. Then change created_at to a plain default of datetime.now() and run it again. The second line now prints False because both carts share the time the class was defined.

---

## 12. Production Tips & Debugging

- If every record shows the same timestamp or ID check for a default written as a function call instead of default_factory.
- Prefer default_factory even for empty collections as a consistent habit.
- Watch for the mutable default trap in plain Python function defaults and dataclasses. Pydantic copies plain defaults but those do not.

> **Common mistake**
> 
> Writing created_at: datetime = datetime.now() as a plain default. The time is computed once when the class is defined so every instance without an explicit value gets the same timestamp. Use Field(default_factory=datetime.now) instead.

---

## 13. Summary

Immutable defaults like numbers and strings are safe as plain values. Values that must be fresh for each instance need default_factory and it is the clearest way to write list and dict defaults too.

- default_factory creates a fresh value for every new instance.
- It prevents shared timestamps and IDs and keeps collection defaults safe even outside Pydantic.
- The next topic looks again at optional fields this time inside the Pydantic module.

