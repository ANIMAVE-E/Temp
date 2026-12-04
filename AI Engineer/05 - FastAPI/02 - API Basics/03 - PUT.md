# PUT

*AI Engineer › FastAPI › API Basics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/put

The previous topic covered POST used to create new data. This topic covers PUT the HTTP method used to fully replace an existing resource with new data.

PUT is easy to confuse with PATCH which is covered in the next topic. The key difference is a full replace versus a partial update and getting it wrong can quietly erase data your users saved earlier.

![A client sending a PUT request with full data the entire record replaced and fields not sent genuinely gone](../images/put/1786049926507-838676661.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a profile edit page used PUT and sent the entire profile object every time a user saved a change even fields that had not changed. This matched what PUT means a full replacement and it worked well. Later a mobile app team building a smaller edit screen also called the PUT endpoint but sent only the one field they wanted to change. The backend model gave every other field a default value so the request passed validation and the bio city and preferences of every user who saved from the app were reset to those defaults. PUT had done exactly what it promises. It replaced the whole profile with what was sent.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Using PUT without understanding it means a full replacement can silently wipe out fields that were not included in the request. This is a serious and common mistake in real APIs.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> PUT is meant to replace an entire resource with new data. Understanding that clearly helps you avoid accidentally losing fields that a client left out of the request.

---

## 2. Core Concepts

### 2.1 What PUT is for

PUT is used to replace an entire existing resource with new data sent completely in the request body.

### 2.2 A full replacement not a partial update

PUT means replace the whole thing. In FastAPI what happens to a missing field depends on your Pydantic model. If the field is required the request is rejected with a 422 error. If the field has a default value the request passes and the stored value is reset to that default. Either way the client is expected to send the complete resource.

### 2.3 Idempotent unlike POST

PUT is idempotent. Calling it once with some data or calling it five times with that exact same data leaves the resource in the same final state.

### 2.4 PUT versus PATCH a quick preview

PUT replaces the entire resource while PATCH which is covered in the next topic updates only the fields you send.

### 2.5 Defining a PUT route in FastAPI

In FastAPI a PUT route is defined using the app dot put decorator. It takes the resource id as a path parameter and a Pydantic model that describes the complete resource as the request body.

| Property | POST | PUT |
|---|---|---|
| Purpose | Create new data | Replace an existing resource entirely |
| Target URL | The collection like slash items | One resource like slash items slash 1 |
| Idempotent | No | Yes |
| Missing fields | Not applicable since the resource is new | Rejected with 422 if required or reset to the default value |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow handling a PUT request in FastAPI**
> 
> - A client sends a PUT request to a specific resource path like slash items slash 1 with the complete new data.
> - FastAPI matches that path to the function decorated with app dot put for it.
> - The request body is validated against the declared Pydantic model. A missing required field gets a 422 response.
> - The function replaces the stored resource entirely with this new data and returns it.

![An old record with three fields a PUT sending only two of them and the third field genuinely gone afterward](../images/put/1786049928646-177702600.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Because PUT is idempotent calling it once with some data or calling it several times with that exact same data leaves the resource in the same final state.

![Calling PUT once with data X the record becoming X calling PUT again with the same data X the record staying X no real change](../images/put/1786049930260-928687821.png)

Choosing between PUT and PATCH comes down to one question. Does the client want to replace the whole resource or change just one or two fields.

![Updating a resource PUT replacing everything PATCH covered next changing just one specific field](../images/put/1786049931977-105676396.png)

---

## 5. Examples

### 5.1 A simple example

A PUT endpoint replacing an entire item record with a new name and a new price. Sending the same body twice gives the same result. Leaving out name is rejected because name is required. An unknown id returns 404.

```python
from fastapi import FastAPI, HTTPException
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Item(BaseModel):
    name: str
    price: float

items_db = {1: {"name": "Notebook", "price": 49.5}}

@app.put("/items/{item_id}")
def replace_item(item_id: int, item: Item):
    if item_id not in items_db:
        raise HTTPException(status_code=404, detail="Item not found")
    items_db[item_id] = item.model_dump()
    return items_db[item_id]

client = TestClient(app)
body = {"name": "Notebook A5", "price": 59.0}
print(client.put("/items/1", json=body).json())
print(client.put("/items/1", json=body).json())
r = client.put("/items/1", json={"price": 65.0})
print(r.status_code, r.json()["detail"][0]["loc"])
print(client.put("/items/99", json=body).status_code)

# {'name': 'Notebook A5', 'price': 59.0}
# {'name': 'Notebook A5', 'price': 59.0}
# 422 ['body', 'name']
# 404
```

### 5.2 A slightly bigger example

A PUT endpoint replacing a full user profile. Here bio and newsletter have default values. The client sends only name and city so the stored bio and newsletter choice are reset to their defaults. This is the exact trap from the story at the start.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Profile(BaseModel):
    name: str
    city: str
    bio: str = ""
    newsletter: bool = False

profiles = {1: {"name": "Priya", "city": "Pune", "bio": "Backend dev", "newsletter": True}}

@app.put("/profiles/{user_id}")
def replace_profile(user_id: int, profile: Profile):
    profiles[user_id] = profile.model_dump()
    return profiles[user_id]

client = TestClient(app)
print(client.put("/profiles/1", json={"name": "Priya", "city": "Bengaluru"}).json())

# {'name': 'Priya', 'city': 'Bengaluru', 'bio': '', 'newsletter': False}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A settings page that always loads the complete current settings object and saves the entire object back on every change is a natural fit for PUT. The client already holds the full picture so sending all of it is simple and safe.

---

## 6. Code Implementation

A PUT endpoint replacing an entire item using a complete Pydantic model. The model_dump method turns the validated model into a plain dictionary. Older Pydantic v1 code used item dot dict() which is deprecated in Pydantic v2.

```python
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

app = FastAPI()

class Item(BaseModel):
    name: str
    price: float

items_db = {1: {"name": "Notebook", "price": 49.5}}

@app.put("/items/{item_id}")
def replace_item(item_id: int, item: Item):
    if item_id not in items_db:
        raise HTTPException(status_code=404, detail="Item not found")
    items_db[item_id] = item.model_dump()
    return items_db[item_id]
```

---

## 7. Libraries & Ecosystem

- Pydantic providing the model used to declare and validate the complete request body for a PUT endpoint.
- RFC 9110 the HTTP standard which defines PUT as replacing the state of the target resource with the state in the request.
- FastAPI's TestClient plus Postman or curl for testing a PUT request with a complete request body.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- PUT is idempotent so it is safe to retry without creating duplicates.
- It gives a clear mental model. The resource always becomes exactly what was sent.
- It works well when a client already holds and manages the complete resource state.

### 8.2 Limitations

- A client must send every field even unchanged ones which is wasteful for a small change.
- Forgetting a field that has a default value silently resets it.
- It is a poor fit for a client that only wants to change one field.

### 8.3 Alternatives to consider

For updating just one or two fields without sending the entire resource PATCH is the safer choice. It is covered in the next topic.

---

## 9. Best Practices

- Use PUT only when the client has and is sending the complete resource.
- Prefer required fields in a PUT model so a missing field is rejected with 422 instead of being silently reset to a default.
- Return 404 for an unknown id unless your API deliberately lets PUT create a resource at a client chosen id which the HTTP standard also allows.
- Consider PATCH instead whenever a client only needs to change a small part of a resource.

---

## 10. Real Company Usage

Settings and profile pages that always load and save the complete object commonly use PUT for this reason.

Public API style guides such as the Google API Improvement Proposals and the Microsoft REST API Guidelines document how full replace and partial update methods should behave so that client developers are not surprised.

Some teams avoid PUT for updates and expose only PATCH so that a client can never wipe fields by accident.

---

## 11. Hands-on Project

Here is a PUT endpoint that deliberately demonstrates the full replace risk. The stored item has a stock field that the model does not know about.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Item(BaseModel):
    name: str
    price: float

items_db = {1: {"name": "Notebook", "price": 49.5, "stock": 20}}

@app.put("/items/{item_id}")
def replace_item(item_id: int, item: Item):
    items_db[item_id] = item.model_dump()
    return items_db[item_id]

client = TestClient(app)
print("before", items_db[1])
client.put("/items/1", json={"name": "Notebook", "price": 55.0})
print("after ", items_db[1])

# before {'name': 'Notebook', 'price': 49.5, 'stock': 20}
# after  {'name': 'Notebook', 'price': 55.0}
```

Run it and compare the two lines. The PUT request only sent name and price so the stock field is gone. The whole record was replaced by what was sent. Now try adding stock to the Item model as a required field and run it again. The same request is rejected with 422 which is a much safer failure.

---

## 12. Production Tips & Debugging

- If data disappears after an update check whether a PUT endpoint is being called with only some of the fields.
- Document your PUT endpoints clearly so the full replace behaviour is obvious to anyone calling them.
- Consider whether PATCH would be a safer default for your use case.

> **Common mistake**
> 
> Using PUT to update just one field by sending only that field. Depending on the model the request is either rejected with 422 or every other field is reset or dropped since PUT replaces the whole resource.

---

## 13. Summary

PUT is the HTTP method used to fully replace an existing resource. It is idempotent and expects the complete data in every request.

- Missing fields in a PUT request are either rejected or reset to their defaults which is a common source of lost data.
- It is defined in FastAPI using the app dot put decorator.
- The next topic covers PATCH the method used for partial updates instead of a full replacement.

