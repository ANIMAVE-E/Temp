# Model Serialization

*AI Engineer › FastAPI › Pydantic* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/model-serialization-2

A model instance eventually needs to become plain data again a dict or a JSON string to send back in a response or store somewhere. This topic covers model_dump and model_dump_json the two ways Pydantic does that.

Both support options to control exactly what comes out like excluding a sensitive field or using alias names.

![A model instance passed through model_dump becoming a plain dict or a JSON string](../images/model-serialization-2/1786053913831-314406098.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team returning a User model directly from an endpoint noticed the password_hash field was leaking into every response. Using model_dump with exclude equal to a set containing password_hash stripped it out cleanly at serialization time without needing a separate response model just for that one field.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A model often carries internal fields that should never reach a client and different output contexts sometimes need different shapes of the same data.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> model_dump and model_dump_json give you fine control over how a model instance turns back into plain data field by field.

---

## 2. Core Concepts

### 2.1 model_dump returns a dict

model_dump converts a model instance into a plain Python dict with nested models converted recursively too. By default it keeps Python objects such as datetime and Enum members as they are. Pass mode="json" to get only JSON friendly values like strings and numbers.

### 2.2 model_dump_json returns a string

model_dump_json does the same conversion but returns a JSON string and it is faster than calling json.dumps yourself. In FastAPI do not return that string directly from an endpoint because FastAPI would encode it again as one long JSON string. Wrap it in a Response with media_type application/json instead.

### 2.3 Controlling what gets included

exclude and include let you drop or keep only specific fields at the moment you dump. They also accept nested dicts to reach inside a nested model. For a field that must never be dumped mark it with Field(exclude=True) on the model itself.

### 2.4 by_alias for external-facing names

by_alias=True outputs field alias names instead of the internal Python attribute names matching whatever naming convention a client expects. model_dump uses attribute names by default while FastAPI uses aliases when it serializes a response_model.

| Method | Returns |
|---|---|
| model_dump() | A plain Python dict that may still hold datetime or Enum objects |
| model_dump(mode="json") | A dict with only JSON friendly values |
| model_dump_json() | A JSON formatted string |
| model_dump(exclude={"field"}) | A dict missing that one field |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow serializing a model**
> 
> - Decide whether you need a Python dict a JSON friendly dict or a JSON string.
> - Call model_dump model_dump with mode json or model_dump_json accordingly.
> - Pass exclude include or by_alias if the output needs adjusting.
> - Use the result as your response body cached value or stored data.

![model_dump producing a Python dict model_dump_json producing a JSON string](../images/model-serialization-2/1786053917708-438683922.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

exclude and by_alias are two of the most commonly used options letting you hide a field or reshape names for the output.

![model_dump options exclude hiding a field by_alias switching to alias names](../images/model-serialization-2/1786053915949-334247606.png)

---

## 5. Examples

### 5.1 A simple example

Calling model_dump in both modes and model_dump_json on a User with a datetime field. The last line shows why json.dumps on a plain model_dump fails.

```python
import json
from datetime import datetime
from pydantic import BaseModel

class User(BaseModel):
    id: int
    username: str
    joined_at: datetime

user = User(id=7, username="priya", joined_at=datetime(2026, 11, 30, 9, 30))

print(user.model_dump())
print(user.model_dump(mode="json"))
print(user.model_dump_json())

try:
    json.dumps(user.model_dump())
except TypeError as e:
    print("TypeError:", e)

# Output
# {'id': 7, 'username': 'priya', 'joined_at': datetime.datetime(2026, 11, 30, 9, 30)}
# {'id': 7, 'username': 'priya', 'joined_at': '2026-11-30T09:30:00'}
# {"id":7,"username":"priya","joined_at":"2026-11-30T09:30:00"}
# TypeError: Object of type datetime is not JSON serializable

```

### 5.2 A slightly bigger example

Using exclude include and by_alias on a User with a nested Address. password_hash never appears because the model marks it with Field(exclude=True).

```python
from pydantic import BaseModel, Field

class Address(BaseModel):
    city: str
    pincode: str

class User(BaseModel):
    id: int
    username: str
    full_name: str = Field(alias="fullName")
    password_hash: str = Field(exclude=True)
    internal_notes: str = ""
    address: Address

user = User(id=7, username="priya", fullName="Priya Nair", password_hash="x9f2", address={"city": "Kochi", "pincode": "682001"})

print(user.model_dump())
print(user.model_dump(exclude={"internal_notes": True, "address": {"pincode"}}))
print(user.model_dump(include={"id", "username"}))
print(user.model_dump(by_alias=True, exclude={"address", "internal_notes"}))

# Output
# {'id': 7, 'username': 'priya', 'full_name': 'Priya Nair', 'internal_notes': '', 'address': {'city': 'Kochi', 'pincode': '682001'}}
# {'id': 7, 'username': 'priya', 'full_name': 'Priya Nair', 'address': {'city': 'Kochi'}}
# {'id': 7, 'username': 'priya'}
# {'id': 7, 'username': 'priya', 'fullName': 'Priya Nair'}

```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An internal admin dashboard reused the same User model as a public facing profile endpoint but called model_dump with a different exclude set for each context hiding internal audit fields from the public endpoint while keeping them visible internally. One model served two different output shapes without duplicating any field definitions.

---

## 6. Code Implementation

A User model with a sensitive field excluded at serialization time.

```python
from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI()

class User(BaseModel):
    id: int
    username: str
    password_hash: str

@app.get("/users/{user_id}")
def get_user(user_id: int):
    user = User(id=user_id, username="priya", password_hash="secret_hash")
    return user.model_dump(exclude={"password_hash"})
```

---

## 7. Libraries & Ecosystem

- Pydantic providing model_dump and model_dump_json as the core serialization methods.
- FastAPI running Pydantic serialization internally when it returns a response model so you rarely need to call model_dump in an endpoint.
- The Python json module which cannot handle datetime values from a plain model_dump. model_dump_json and mode json avoid that problem.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Gives fine per call control over exactly what a model outputs without needing a separate model for every variation.
- model_dump_json is faster than model_dump followed by json.dumps and handles dates and Enum values for you.
- by_alias keeps internal naming and external naming independent.

### 8.2 Limitations

- Manually excluding sensitive fields at every call site is easy to forget in one spot. Field(exclude=True) or a dedicated response model is safer.
- Deeply nested models with many exclude rules can get hard to track.
- model_dump does not know which fields are sensitive. That judgment call is yours.

### 8.3 Alternatives to consider

For consistently hiding a field across every response a dedicated response model covered in the next module is often more reliable than remembering exclude at every call site. Field(exclude=True) is the simplest option when a field should never leave the model at all.

---

## 9. Best Practices

- Prefer a dedicated response model or Field(exclude=True) over manual exclude calls for sensitive fields.
- Use model_dump_json when you need a JSON string and model_dump(mode="json") when you need a JSON friendly dict.
- Keep alias and by_alias usage consistent across a codebase to avoid confusing naming mismatches.

---

## 10. Real Company Usage

Public APIs commonly use exclude at serialization to prevent internal fields from ever reaching external clients.

Systems integrating with external naming conventions rely on by_alias to bridge that gap cleanly.

Logging and audit systems often use model_dump_json directly to store a compact snapshot of an event.

---

## 11. Hands-on Project

Here is a working script with three endpoints. TestClient calls each one without starting a server. The third endpoint shows the mistake of returning the JSON string directly.

```python
from fastapi import FastAPI, Response
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class User(BaseModel):
    id: int
    username: str
    password_hash: str

def load_user(user_id: int) -> User:
    return User(id=user_id, username="priya", password_hash="secret_hash")

@app.get("/users/{user_id}")
def get_user(user_id: int):
    return load_user(user_id).model_dump(exclude={"password_hash"})

@app.get("/users/{user_id}/raw")
def get_user_raw(user_id: int):
    body = load_user(user_id).model_dump_json(exclude={"password_hash"})
    return Response(content=body, media_type="application/json")

@app.get("/users/{user_id}/wrong")
def get_user_wrong(user_id: int):
    return load_user(user_id).model_dump_json(exclude={"password_hash"})

client = TestClient(app)
print(client.get("/users/1").json())
print(client.get("/users/1/raw").json())
wrong = client.get("/users/1/wrong").json()
print(type(wrong).__name__, wrong)

# Output
# {'id': 1, 'username': 'priya'}
# {'id': 1, 'username': 'priya'}
# str {"id":1,"username":"priya"}

```

The first two endpoints return a proper JSON object without password_hash. The third returns a single JSON string that a client would have to decode twice. Remove the exclude argument from the first endpoint and run it again to see password_hash leak into the response.

---

## 12. Production Tips & Debugging

- If a sensitive field appears unexpectedly in a response check whether exclude was applied at that specific call site or move the rule onto the field with Field(exclude=True).
- If json.dumps raises a TypeError about datetime use model_dump_json or model_dump(mode="json") instead.
- If a client receives a quoted JSON string instead of an object check for an endpoint returning model_dump_json directly.
- Audit every place a model with sensitive fields is returned directly to confirm consistent exclusion.

> **Common mistake**
> 
> Relying on manual exclude calls scattered across many endpoints for a sensitive field instead of a dedicated response model that hides it consistently everywhere.

---

## 13. Summary

model_dump and model_dump_json convert a model instance back into a plain dict or JSON string with fine control over the output.

- exclude and include control which fields appear in the output.
- by_alias switches output field names to their declared alias.
- The next topic covers Model Deserialization the reverse direction turning raw data back into a validated model.

