# Nested Models

*AI Engineer › FastAPI › Pydantic* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/nested-models-2

An earlier topic introduced nesting one model inside another. This topic goes further covering reusing the same nested model across several parent models and models that reference themselves.

Both patterns lean on the same core idea a model is just a reusable type usable anywhere a field needs that particular shape.

![One Address model reused as a nested field inside both an Order model and an Employee model](../images/nested-models-2/1786053666302-639737454.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team had defined address validation separately in three different models order employee and vendor each with slightly different rules. When pin code checks had to be tightened to the six digit Indian format they fixed two models and missed the third. Extracting a single shared Address model and reusing it everywhere meant that fix and every future one only ever needed to happen once.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Duplicating the same nested shape across multiple models leads to inconsistent validation rules and repeated maintenance work whenever that shape changes.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A Pydantic model is a reusable Python class. Defining a nested shape once and reusing it everywhere keeps validation rules consistent and centralized.

---

## 2. Core Concepts

### 2.1 Reusing a nested model

The same model class can be used as a field type in multiple unrelated parent models.

### 2.2 Self-referencing models

A model can reference itself as a field type useful for recursive data like nested comments or category trees.

### 2.3 Forward references

Python evaluates the annotations in a class body while the class is still being built so the name Comment does not exist yet. Writing it as a string like list["Comment"] delays the lookup. Pydantic then resolves the string automatically once the class is complete. On Python 3.14 and later annotations are evaluated lazily so the quotes become optional. On older versions keep the quotes or add from __future__ import annotations at the top of the file.

### 2.4 Keeping shared models in one place

Shared nested models are commonly kept in their own module so every parent model importing them stays in sync with one source of truth.

| Pattern | Use Case |
|---|---|
| Shared nested model | Same shape reused across several parent models |
| Self-referencing model | Recursive data like threaded comments |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow reusing a nested model**
> 
> - Define the shared model once in its own place.
> - Import it into every parent model that needs that same shape.
> - Update the shared model whenever its rules change.
> - Every parent model using it picks up that change automatically.

![One shared Address class used by many parent models one rule change updating every parent automatically](../images/nested-models-2/1786053669751-139150510.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A self-referencing model like a Comment with a list of replies typed as a list of Comment lets you model recursive structures naturally.

![A Comment model with a replies field typed as a list of Comment a comment nested inside a comment](../images/nested-models-2/1786053668204-576843132.png)

---

## 5. Examples

### 5.1 A simple example

One Address model reused inside both an Order model and a Vendor model.

```python
from pydantic import BaseModel, Field, ValidationError

class Address(BaseModel):
    street: str
    city: str
    pincode: str = Field(pattern=r"^[1-9][0-9]{5}$")

class Order(BaseModel):
    customer_name: str
    address: Address

class Vendor(BaseModel):
    company_name: str
    address: Address

order = Order(customer_name="Asha", address={"street": "MG Road", "city": "Bengaluru", "pincode": "560001"})
print(order.address.city)

try:
    Vendor(company_name="Mandla Traders", address={"street": "Main Road", "city": "Mandla", "pincode": "48166"})
except ValidationError as e:
    print(e.errors()[0]["loc"], e.errors()[0]["type"])

# Output
# Bengaluru
# ('address', 'pincode') string_pattern_mismatch

```

### 5.2 A slightly bigger example

A Comment model with a replies field referencing itself modeling a nested comment thread.

```python
from pydantic import BaseModel, Field

class Comment(BaseModel):
    text: str
    replies: list["Comment"] = Field(default_factory=list)

def count(comment: Comment) -> int:
    return 1 + sum(count(r) for r in comment.replies)

thread = Comment.model_validate({
    "text": "Is FastAPI good for ML serving?",
    "replies": [
        {"text": "Yes for most models", "replies": [{"text": "Agreed"}]},
        {"text": "Use a GPU server for big ones"},
    ],
})
print(count(thread))
print(thread.replies[0].replies[0].text)

# Output
# 4
# Agreed

```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A forum platform modeled its comment threads using a self-referencing Comment model with each comment holding a list of reply Comment objects. This let the same validation and serialization logic handle a thread of any depth without writing separate code for each nesting level.

---

## 6. Code Implementation

A shared Address model with one pin code rule reused across two parent models and a self-referencing Comment model.

```python
from pydantic import BaseModel, Field

class Address(BaseModel):
    street: str
    city: str
    pincode: str = Field(pattern=r"^[1-9][0-9]{5}$")

class Order(BaseModel):
    customer_name: str
    address: Address

class Vendor(BaseModel):
    company_name: str
    address: Address

class Comment(BaseModel):
    text: str
    replies: list["Comment"] = Field(default_factory=list)

```

---

## 7. Libraries & Ecosystem

- Pydantic supporting both plain model reuse and self-referencing models with forward references.
- Python typing using a string forward reference for a model referencing itself.
- model_rebuild which forces Pydantic to resolve forward references again. You only need it when Pydantic cannot find a referenced name on its own and it tells you so in the error.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps a shared shape defined and validated in exactly one place.
- Self-referencing models handle recursive real-world data cleanly.
- Changes to a shared nested model propagate automatically everywhere it is used.

### 8.2 Limitations

- Forward references to models in other modules can fail to resolve and then need an explicit model_rebuild call.
- Deep recursive data can still be expensive to validate if nesting is unbounded.
- Sharing a nested model too broadly can create coupling between parts of a codebase that otherwise had no reason to depend on each other.

### 8.3 Alternatives to consider

If two shapes only look similar today but are likely to diverge keeping them as separate models avoids incorrect coupling later.

---

## 9. Best Practices

- Extract a shared nested model the moment the same shape repeats across two or more parent models.
- Use a string forward reference for self-referencing fields and call model_rebuild only when Pydantic asks for it.
- Keep shared models in a clearly named dedicated module for easy discovery.

---

## 10. Real Company Usage

Forum and social platforms commonly use self-referencing comment or reply models for threaded discussions.

Organizations with multiple entities sharing a common address or contact shape reuse one nested model across them.

Category and taxonomy systems often use self-referencing models to represent nested category trees.

---

## 11. Hands-on Project

Here is a working comment endpoint using a self-referencing model for nested replies. TestClient sends a valid thread and then a broken one without starting a server.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel, Field

app = FastAPI()

class Comment(BaseModel):
    text: str
    replies: list["Comment"] = Field(default_factory=list)

@app.post("/comments")
def create_comment(comment: Comment):
    return comment

client = TestClient(app)
body = {"text": "root", "replies": [{"text": "first", "replies": [{"text": "nested"}]}]}
print(client.post("/comments", json=body).json())
bad = {"text": "root", "replies": [{"text": "first", "replies": [{"body": "no text"}]}]}
response = client.post("/comments", json=bad)
print(response.status_code, response.json()["detail"][0]["loc"])

# Output
# {'text': 'root', 'replies': [{'text': 'first', 'replies': [{'text': 'nested', 'replies': []}]}]}
# 422 ['body', 'replies', 0, 'replies', 0, 'text']

```

The first response echoes the full nested thread with empty replies filled in at every level. The second shows that an error deep inside the thread comes back with an exact path through every level so you can see which reply is broken.

---

## 12. Production Tips & Debugging

- If you see an error saying a model is not fully defined and asking you to call model_rebuild define the missing model first and then call it on the model that references it.
- Watch for unbounded recursion depth in untrusted input and consider limiting nesting depth or total comment count in production.
- When reusing a nested model keep its validation rules general enough to fit every parent using it.
- Read the loc path in a 422 error from left to right to find the exact nested item that failed.

> **Common mistake**
> 
> Writing list[Comment] without quotes on Python 3.12 or 3.13. The class body runs before the name Comment exists so Python raises a NameError. Write list["Comment"] or add from __future__ import annotations.

---

## 13. Summary

A Pydantic model is a reusable type usable as a field in multiple parent models or even inside itself.

- Shared nested models keep validation rules consistent across every place they are used.
- Self-referencing models handle recursive data with a small string forward reference that Pydantic resolves for you.
- The next topic covers Lists using list fields with their own constraints in Pydantic.

