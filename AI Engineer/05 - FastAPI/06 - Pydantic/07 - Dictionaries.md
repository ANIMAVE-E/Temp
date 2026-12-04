# Dictionaries

*AI Engineer › FastAPI › Pydantic* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/dictionaries

Not every piece of data has a fixed known set of fields. This topic covers dict fields for flexible key-value shaped data.

A dict field can still be typed restricting what kind of keys and values it accepts even while staying open ended in structure.

![A metadata field typed as dict flexible in shape but still checked for key and value types](../images/dictionaries/1786053762144-841828552.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building an analytics event system found that different event types needed different extra fields. A click event needed x and y coordinates and a purchase event needed an amount. Instead of creating a separate model for every event type they used a typed dict field for that variable part keeping the rest of the event structure fixed and validated normally.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Forcing every variable piece of data into a fixed model creates an unmanageable number of near identical models one for every variation.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A dict field lets part of your data stay flexible while the rest of the model keeps normal strict validation.

---

## 2. Core Concepts

### 2.1 Typed dict fields

dict[str, int] restricts both the key type and the value type so a malformed entry is still caught. JSON object keys always arrive as strings. A key type like int makes Pydantic convert "7" into 7 and reject a key that is not a number. Remember that Pydantic does not turn a number into a string by default so dict[str, str] rejects {"x": 120}.

### 2.2 Fully open dict fields

A plain dict with no type arguments accepts any JSON object shape with no further checking.

### 2.3 When to reach for a dict versus a model

A fixed known set of fields belongs in a proper model. Variable unpredictable fields belong in a dict.

### 2.4 Nested structure inside dict values

A dict field can hold another model as its value type too like dict of str Item keeping some structure while the keys stay flexible.

| Field Type | Validation Level |
|---|---|
| dict | No structure checked at all |
| dict[str, int] | Keys and values type checked |
| dict[str, str \| int \| float] | Values may be any of the listed simple types |
| dict[str, Item] | Keys checked and values fully validated as Item |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow choosing a dict field**
> 
> - Check whether the data has a fixed known shape.
> - If yes use a proper model instead of a dict.
> - If the shape is variable use a dict field.
> - Type the dict as precisely as the variability allows.

![Fixed known fields calling for a proper model genuinely variable fields calling for a dict field](../images/dictionaries/1786053766101-391531139.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Typing a dict with concrete key and value types still gives you real validation just without a fixed set of field names.

![A typed dict checking both keys and values a plain untyped dict staying fully open ended](../images/dictionaries/1786053764349-550888855.png)

---

## 5. Examples

### 5.1 A simple example

A stock_by_city field typed as dict[str, int]. A numeric string like "5" is converted to 5 while a word like many is rejected with the exact key in the error.

```python
from pydantic import BaseModel, ValidationError

class Product(BaseModel):
    name: str
    stock_by_city: dict[str, int]

print(Product(name="Kurta", stock_by_city={"Pune": 12, "Indore": "5"}))

try:
    Product(name="Kurta", stock_by_city={"Pune": 12, "Bhopal": "many"})
except ValidationError as e:
    print(e.errors()[0]["loc"], e.errors()[0]["type"])

# Output
# name='Kurta' stock_by_city={'Pune': 12, 'Indore': 5}
# ('stock_by_city', 'Bhopal') int_parsing

```

### 5.2 A slightly bigger example

An event model with a fixed type and timestamp plus a flexible extra_data dict for type specific details and a cart whose dict values are full Item models.

```python
from datetime import datetime
from pydantic import BaseModel, Field, ValidationError

class Item(BaseModel):
    price: float
    quantity: int

class Event(BaseModel):
    event_type: str
    timestamp: datetime
    extra_data: dict[str, str | int | float] = Field(default_factory=dict)

class Cart(BaseModel):
    lines: dict[str, Item]

click = Event(event_type="click", timestamp="2026-11-30T10:00:00", extra_data={"x": 120, "y": 45, "page": "/home"})
print(click.extra_data)

cart = Cart(lines={"SKU-1": {"price": 499.0, "quantity": 2}})
print(cart.lines["SKU-1"].quantity)

try:
    Event(event_type="click", timestamp="2026-11-30T10:00:00", extra_data={"x": [1, 2]})
except ValidationError as e:
    print(e.errors()[0]["loc"][:2])

# Output
# {'x': 120, 'y': 45, 'page': '/home'}
# 2
# ('extra_data', 'x')

```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A webhook receiving service modeled incoming payloads with a few fixed fields like source and received_at alongside a raw_payload dict field holding whatever the sending service actually sent. This let them accept webhooks from many different providers without needing a separate model for each one.

---

## 6. Code Implementation

An analytics event model combining fixed fields with a flexible dict field whose values may be text or numbers.

```python
from fastapi import FastAPI
from pydantic import BaseModel, Field

app = FastAPI()

class AnalyticsEvent(BaseModel):
    event_type: str
    user_id: str
    extra_data: dict[str, str | int | float] = Field(default_factory=dict)

@app.post("/events")
def track_event(event: AnalyticsEvent):
    return event

# {"event_type": "click", "user_id": "u1", "extra_data": {"x": 120, "y": 45}}
# {"event_type": "purchase", "user_id": "u2", "extra_data": {"amount": 999.5}}

```

---

## 7. Libraries & Ecosystem

- Pydantic supporting typed dict fields with real key and value validation.
- Python typing expressing dict[str, int] directly as a field type.
- The automatically generated docs showing a dict field as an object whose additionalProperties describe the value type but not which keys exist.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Handles variable data without an unmanageable number of near identical models.
- Typed dict fields still catch a malformed key or value.
- Keeps the fixed predictable parts of a model strictly validated as normal.

### 8.2 Limitations

- The generated docs can describe the value type of a typed dict but never which keys a client should send unlike a proper model.
- A fully open dict field gives up validation entirely for that part of the request.
- Overusing dict fields where a proper model would fit better hides real structure that clients need to know about.

### 8.3 Alternatives to consider

If a dict field starts to have a consistent predictable shape over time migrating it to a proper nested model regains full validation. When the keys are known but some are optional a TypedDict is another option. Import it from typing_extensions on Python versions older than 3.12. Pydantic validates it key by key.

---

## 9. Best Practices

- Reach for a dict field only when the shape is variable not as a shortcut to skip defining a model.
- Type dict keys and values as precisely as possible rather than leaving them fully open.
- Document what a dict field can contain since the generated docs will not do it for you.

---

## 10. Real Company Usage

Analytics and event tracking systems commonly use dict fields for type specific event properties.

Webhook receivers and integration platforms use dict fields to accept payloads from many different external providers.

Configuration systems occasionally use dict fields for dynamic plugin specific settings.

---

## 11. Hands-on Project

Here is a working analytics endpoint that you can run as a plain script. TestClient sends two valid events and one invalid one and the last line prints how the docs describe extra_data.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel, Field

app = FastAPI()

class AnalyticsEvent(BaseModel):
    event_type: str
    user_id: str
    extra_data: dict[str, str | int | float] = Field(default_factory=dict)

@app.post("/events")
def track_event(event: AnalyticsEvent):
    return event

client = TestClient(app)
print(client.post("/events", json={"event_type": "click", "user_id": "u1", "extra_data": {"x": 120, "y": 45}}).json())
print(client.post("/events", json={"event_type": "purchase", "user_id": "u2", "extra_data": {"amount": 999.5}}).json())
print(client.post("/events", json={"event_type": "click", "user_id": "u3", "extra_data": {"x": {"nested": 1}}}).status_code)
print(app.openapi()["components"]["schemas"]["AnalyticsEvent"]["properties"]["extra_data"]["additionalProperties"])

# Output
# {'event_type': 'click', 'user_id': 'u1', 'extra_data': {'x': 120, 'y': 45}}
# {'event_type': 'purchase', 'user_id': 'u2', 'extra_data': {'amount': 999.5}}
# 422
# {'anyOf': [{'type': 'string'}, {'type': 'integer'}, {'type': 'number'}]}

```

The click and purchase events are both accepted with their different extra fields. The third event sends a nested object as a value which none of the allowed value types accept so it gets a 422. Change the value type to plain dict and send it again to see what you give up.

---

## 12. Production Tips & Debugging

- If a dict field is silently accepting malformed data check whether it needs stricter key or value typing.
- Log or document the real shapes a dict field has held historically to catch this data drifting toward needing a proper model.
- Avoid dict fields for anything security sensitive where strict predictable structure matters more.

> **Common mistake**
> 
> Using a fully open dict field for data that actually does have a fixed known shape giving up validation that a proper model would have provided for free.

---

## 13. Summary

Dict fields handle variable key-value shaped data while still allowing typed keys and values for partial validation.

- Use a proper model whenever the shape is fixed and known.
- Reserve dict fields for data that truly varies like type specific metadata.
- The next topic covers Enums for fields restricted to a fixed set of allowed values.

