# Lists

*AI Engineer › FastAPI › Pydantic* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/lists

A field typed as a list accepts a JSON array. This topic covers list fields in more depth including constraining how many items they can hold and validating each item.

Every item in a list field gets validated individually against whatever type the list holds.

![A tags list field with min_length=1 rejecting an empty list](../images/lists/1786053712936-145839739.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a product listing endpoint required at least one image per product but an empty images list was slipping through as technically valid. Adding Field with min_length=1 on the list rejected any product missing at least one image right at validation before that product could ever be saved without a picture.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A plain list type only checks that the value is a list. Real requirements often include how many items it should have and what shape each item must be.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Field constraints and item level typing let you control both the size of a list and the shape of what it contains.

---

## 2. Core Concepts

### 2.1 Typing what a list contains

list[str] only accepts strings inside the array. list[Item] validates every entry against the Item model. To put a rule on each item rather than on the whole list wrap the item type with Annotated like list[Annotated[str, Field(min_length=2)]].

### 2.2 Length constraints

Field on a list field supports min_length and max_length which control how many items are allowed. These replace conlist from Pydantic 1 which you may still see in older code.

### 2.3 Every item is validated

If one or more entries fail validation the whole request is rejected. Pydantic reports every failing item and not just the first and each error carries the exact index of the bad entry.

### 2.4 Sets versus lists

A set field accepts a JSON array but silently drops duplicate values and does not keep order. Use it when order does not matter and a repeated value is harmless. If a duplicate should be reported as a mistake keep a list and add a custom validator instead.

| Declaration | Behavior |
|---|---|
| tags: list[str] | Ordered duplicates allowed |
| tags: set[str] | Unordered duplicates removed |
| tags: list[str] = Field(min_length=1) | Must contain at least one item |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow validating a list field**
> 
> - Type the list with the correct item type like str or a nested model.
> - Add Field constraints for min_length or max_length if needed.
> - A client sends a JSON array matching that shape.
> - Pydantic validates each item in turn and stops early once the list grows past max_length. A too short error is reported only when the items themselves are valid.

![Field on a list field carrying min_length and max_length constraints](../images/lists/1786053716800-326539504.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

When a list holds nested models instead of plain values each item goes through that model full validation individually.

![A list of Item models each item validated individually one bad item failing the whole list](../images/lists/1786053715034-577138148.png)

---

## 5. Examples

### 5.1 A simple example

A product with a tags list that needs one to five tags where every tag is at least two characters long.

```python
from typing import Annotated
from pydantic import BaseModel, Field, ValidationError

class Product(BaseModel):
    name: str
    tags: list[Annotated[str, Field(min_length=2)]] = Field(min_length=1, max_length=5)

print(Product(name="Kurta", tags=["cotton", "festive"]))

for tags in ([], ["cotton", "x", "y"]):
    try:
        Product(name="Kurta", tags=tags)
    except ValidationError as e:
        print([(err["loc"], err["type"]) for err in e.errors()])

# Output
# name='Kurta' tags=['cotton', 'festive']
# [(('tags',), 'too_short')]
# [(('tags', 1), 'string_too_short'), (('tags', 2), 'string_too_short')]

```

### 5.2 A slightly bigger example

An order model with an items field typed as a list of Item models each with its own name and quantity plus a set of coupon codes where a repeated code is simply dropped.

```python
from pydantic import BaseModel, Field, ValidationError

class Item(BaseModel):
    name: str
    quantity: int = Field(gt=0)

class Order(BaseModel):
    order_id: str
    items: list[Item] = Field(min_length=1)
    coupon_codes: set[str] = Field(default_factory=set)

order = Order(order_id="A1", items=[{"name": "pen", "quantity": 2}], coupon_codes=["DIWALI", "DIWALI"])
print(order.items[0], order.coupon_codes)

try:
    Order(order_id="A2", items=[{"name": "pen", "quantity": 1}, {"name": "book", "quantity": 0}])
except ValidationError as e:
    print(e.errors()[0]["loc"], e.errors()[0]["msg"])

# Output
# name='pen' quantity=2 {'DIWALI'}
# ('items', 1, 'quantity') Input should be greater than 0

```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A survey platform capped the number of answer choices per question using Field max_length on the list field since their UI could not render more than ten options cleanly. This constraint caught malformed survey definitions immediately at creation time instead of causing rendering problems much later on the frontend.

---

## 6. Code Implementation

A survey question model constraining the size of its choices list.

```python
from fastapi import FastAPI
from pydantic import BaseModel, Field

app = FastAPI()

class Question(BaseModel):
    text: str
    choices: list[str] = Field(min_length=2, max_length=10)

@app.post("/questions")
def create_question(question: Question):
    return question

# choices must have between 2 and 10 entries, or the request is rejected.
```

---

## 7. Libraries & Ecosystem

- Pydantic validating both list length and individual item shape.
- Python typing expressing item types directly as list of str or list of a model.
- The automatically generated docs showing the expected array shape and any length limits.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Catches an empty or oversized list automatically without manual length checks.
- Validates every item in the list against a real type or model not just checking the outer array.
- Error messages point to the exact index of a bad item making debugging faster.

### 8.2 Limitations

- Very large lists can be expensive to validate item by item.
- max_length runs only after the whole request body has been received and parsed so it does not limit how many bytes a client can send. Body size limits belong in the server or reverse proxy in front of FastAPI.
- List constraints do not express relationships between items like requiring them to be unique or sorted without extra validation.

### 8.3 Alternatives to consider

For unique items a set field or a custom validator checking for duplicates handles that requirement more directly. The validator is the better choice when a duplicate should produce a clear error instead of disappearing.

---

## 9. Best Practices

- Set a max_length on any list field exposed to untrusted clients so your code never has to loop over an absurd number of items.
- Type list items as precisely as the real data allows rather than falling back to a generic type.
- Use Annotated item types for per item rules like a minimum tag length.
- Use set instead of list when duplicate entries do not make sense and dropping them silently is acceptable.

---

## 10. Real Company Usage

Product listing platforms commonly constrain image and tag lists with both minimum and maximum lengths.

Survey and form builders cap the number of options per question to match real UI limitations.

Order and cart systems validate item lists as lists of nested models catching malformed line items early.

---

## 11. Hands-on Project

Here is a working question endpoint that you can run as a plain script. TestClient sends one invalid and one valid request without starting a server.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel, Field

app = FastAPI()

class Question(BaseModel):
    text: str
    choices: list[str] = Field(min_length=2, max_length=10)

@app.post("/questions")
def create_question(question: Question):
    return question

client = TestClient(app)
bad = client.post("/questions", json={"text": "Best city?", "choices": ["Pune"]})
print(bad.status_code, bad.json()["detail"][0]["type"])
good = client.post("/questions", json={"text": "Best city?", "choices": ["Pune", "Indore"]})
print(good.status_code, good.json())

# Output
# 422 too_short
# 200 {'text': 'Best city?', 'choices': ['Pune', 'Indore']}

```

The first request has only one choice and is rejected with a too_short error. The second has two choices and succeeds. Try sending eleven choices and look for a too_long error next.

---

## 12. Production Tips & Debugging

- If a list validation error names a specific index that index is exactly where the bad item is.
- Set reasonable max_length limits on any list field accepting client input and set a request body size limit at the server as well.
- Watch for accidentally allowing duplicate entries where a set or a uniqueness validator would be more correct.

> **Common mistake**
> 
> Leaving a list field with no max_length at all allowing a client to send an enormous array that is technically valid but impractical to process.

---

## 13. Summary

List fields validate both their overall length and every individual item based on Field constraints and the declared item type.

- min_length and max_length control how many items are allowed.
- A list of a model validates every entry against that model fully.
- The next topic covers Dictionaries for flexible key-value data.

