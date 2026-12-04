# PATCH

*AI Engineer › FastAPI › API Basics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/patch

The previous topic covered PUT that replaces an entire resource. This topic covers PATCH the HTTP method used to update just part of a resource without touching the fields you did not include.

PATCH is the safer and more common choice for most everyday updates because it avoids the accidental field clearing risk you saw in the PUT topic.

![A client sending a PATCH request with one field only that field updated everything else staying exactly the same](../images/patch/1786049989047-449481780.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a settings page wanted users to toggle a single notification preference without reloading and resending their entire profile. Using PATCH they sent only that one changed field and every other setting on the profile stayed exactly as it was. Using PUT for the same small change would have risked resetting every field the app did not send.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Many updates touch only one or two fields. Forcing the client to resend the entire resource for a small change as PUT does is wasteful and risky.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> PATCH lets a client send only the fields that changed. The server updates just those and leaves everything else on the resource untouched.

---

## 2. Core Concepts

### 2.1 What PATCH is for

PATCH is used to update only part of an existing resource by sending just the fields that need to change.

### 2.2 A partial update not a full replacement

Unlike PUT a PATCH request leaves every field you did not send untouched. Only the fields included in the request are updated.

### 2.3 Optional fields in the Pydantic model

A PATCH endpoint in FastAPI typically uses a separate Pydantic model where every field is optional with a default of None. A client might send one field or several depending on what changed and the model must accept all of those shapes.

### 2.4 Idempotency a bit more nuanced

PATCH is not guaranteed to be idempotent by the HTTP standard. A PATCH that sets fields like price to 45 is idempotent in practice since repeating it leaves the same state. A PATCH that says add 1 to the stock count is not since every repeat changes the result.

### 2.5 Defining a PATCH route in FastAPI

In FastAPI a PATCH route is defined using the app dot patch decorator. Inside the function you call model_dump with exclude_unset=True so you get only the fields the client actually sent and apply just those.

| Property | PUT | PATCH |
|---|---|---|
| Purpose | Replace the entire resource | Update only specific fields |
| Missing fields | Rejected or reset to defaults | Left untouched |
| Typical model fields | All required | All optional with default None |
| Idempotent | Always by definition | Depends on how the change is written |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow handling a PATCH request in FastAPI**
> 
> - A client sends a PATCH request with only the fields that changed.
> - FastAPI matches that path to the function decorated with app dot patch for it.
> - The function calls model_dump with exclude_unset=True to find which fields were included in the request.
> - Only those fields are updated and everything else on the resource stays exactly as it was.

![An old record with three fields a PATCH sending only price with name and stock genuinely staying unchanged](../images/patch/1786049991130-678095408.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A PATCH Pydantic model marks every field as optional. Pydantic remembers which fields were explicitly set so the function can tell which fields the client included and apply only those.

![A PATCH Pydantic model with every field marked optional applying only the fields genuinely sent](../images/patch/1786049992832-587366019.png)

Choosing between PUT and PATCH comes down to whether the client is sending everything or only what changed.

![Updating a resource PUT sending everything for a full replace PATCH sending only what changed for a partial update](../images/patch/1786049994724-129332436.png)

---

## 5. Examples

### 5.1 A simple example

A PATCH endpoint updating just the price of an item and leaving its name untouched. Repeating the same PATCH gives the same result. An empty body changes nothing. An unknown id returns 404.

```python
from fastapi import FastAPI, HTTPException
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class ItemUpdate(BaseModel):
    name: str | None = None
    price: float | None = None

items_db = {1: {"name": "Notebook", "price": 49.5}}

@app.patch("/items/{item_id}")
def update_item(item_id: int, item: ItemUpdate):
    if item_id not in items_db:
        raise HTTPException(status_code=404, detail="Item not found")
    stored = items_db[item_id]
    stored.update(item.model_dump(exclude_unset=True))
    return stored

client = TestClient(app)
print(client.patch("/items/1", json={"price": 45.0}).json())
print(client.patch("/items/1", json={"price": 45.0}).json())
print(client.patch("/items/1", json={}).json())
print(client.patch("/items/99", json={"price": 1}).status_code)

# {'name': 'Notebook', 'price': 45.0}
# {'name': 'Notebook', 'price': 45.0}
# {'name': 'Notebook', 'price': 45.0}
# 404
```

### 5.2 A slightly bigger example

A PATCH endpoint updating a user notification preference alone without the name or bio being sent at all. The last two lines show why exclude_unset matters. A plain model_dump fills every missing field with None while exclude_unset keeps only what the client sent. Notice also that sending bio as null on purpose does set it to None. That is the difference between a field set to null and a field not sent.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class ProfileUpdate(BaseModel):
    name: str | None = None
    bio: str | None = None
    newsletter: bool | None = None

profiles = {1: {"name": "Priya", "bio": "Backend dev", "newsletter": True}}

@app.patch("/profiles/{user_id}")
def update_profile(user_id: int, changes: ProfileUpdate):
    profiles[user_id].update(changes.model_dump(exclude_unset=True))
    return profiles[user_id]

client = TestClient(app)
print(client.patch("/profiles/1", json={"newsletter": False}).json())
print(client.patch("/profiles/1", json={"bio": None}).json())
print(ProfileUpdate(newsletter=False).model_dump())
print(ProfileUpdate(newsletter=False).model_dump(exclude_unset=True))

# {'name': 'Priya', 'bio': 'Backend dev', 'newsletter': False}
# {'name': 'Priya', 'bio': None, 'newsletter': False}
# {'name': None, 'bio': None, 'newsletter': False}
# {'newsletter': False}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A project management tool that lets users drag a task from one status column to another sends a PATCH request updating just the status field. The task title description and every other field stay untouched which matches the small nature of that one user action.

---

## 6. Code Implementation

A PATCH endpoint updating only the fields included in the request. Older tutorials write item dot dict(exclude_unset=True) and Optional from the typing module. In Pydantic v2 the method is model_dump and modern Python writes str | None.

```python
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

app = FastAPI()

class ItemUpdate(BaseModel):
    name: str | None = None
    price: float | None = None

items_db = {1: {"name": "Notebook", "price": 49.5}}

@app.patch("/items/{item_id}")
def update_item(item_id: int, item: ItemUpdate):
    if item_id not in items_db:
        raise HTTPException(status_code=404, detail="Item not found")
    stored = items_db[item_id]
    updates = item.model_dump(exclude_unset=True)
    stored.update(updates)
    return stored
```

---

## 7. Libraries & Ecosystem

- Pydantic providing model_dump(exclude_unset=True) the exact tool used to know which fields were included in a PATCH request.
- JSON Merge Patch defined in RFC 7396 which is the simple send only the changed fields style used in this lesson.
- JSON Patch defined in RFC 6902 a more advanced format that sends a list of operations like add remove and replace for teams that need precise control.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- PATCH avoids the accidental field clearing risk that comes with PUT.
- It is more efficient since only the changed fields travel over the network.
- It matches most everyday update scenarios well like changing a single setting.

### 8.2 Limitations

- Telling a field deliberately set to null apart from a field simply not sent takes extra care.
- Idempotency is not guaranteed. It depends on whether the change sets a value or adjusts it.
- It needs slightly more thoughtful code than a plain PUT replace since you must check which fields were included.

### 8.3 Alternatives to consider

For a simple case where the client always has and sends the complete resource anyway PUT from the previous topic can be a simpler and equally valid choice.

---

## 9. Best Practices

- Use model_dump(exclude_unset=True) to know which fields a client included in a PATCH request.
- Make every field in a PATCH model optional with a default of None so a client never has to resend unchanged fields.
- Keep a separate update model like ItemUpdate rather than reusing the create model where fields are required.
- Prefer PATCH for most update scenarios and keep PUT for true full replace cases.

---

## 10. Real Company Usage

GitHub's public REST API uses PATCH for edits such as updating a repository or an issue where you send only the fields you want to change.

Project management and collaboration tools rely heavily on PATCH for small frequent single field changes such as status assignee or due date.

Kubernetes is another well known example. kubectl patch sends partial changes to a resource and supports both JSON Merge Patch and JSON Patch.

---

## 11. Hands-on Project

Here is a PATCH endpoint that updates only the fields you send. Compare it with the PUT hands-on project from the previous topic which lost the stock field.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class ItemUpdate(BaseModel):
    name: str | None = None
    price: float | None = None

items_db = {1: {"name": "Notebook", "price": 49.5, "stock": 20}}

@app.patch("/items/{item_id}")
def update_item(item_id: int, item: ItemUpdate):
    stored = items_db[item_id]
    stored.update(item.model_dump(exclude_unset=True))
    return stored

client = TestClient(app)
print(client.patch("/items/1", json={"price": 55.0}).json())

# {'name': 'Notebook', 'price': 55.0, 'stock': 20}
```

Run it. Only price changed while name and stock kept their values. The same request sent to the PUT version from the previous topic dropped stock completely. Now remove exclude_unset=True and run it again. Name becomes None which is the most common PATCH bug.

---

## 12. Production Tips & Debugging

- If a PATCH update clears fields unexpectedly check whether exclude_unset=True is being used.
- Decide how your API treats a field explicitly set to null versus a field not sent and document it.
- Test PATCH endpoints with several partial combinations of fields and with an empty body not just a single full update.

> **Common mistake**
> 
> Implementing a PATCH endpoint that behaves just like PUT internally. Calling model_dump without exclude_unset turns every field the client did not send into None and silently clears it.

---

## 13. Summary

PATCH is the HTTP method used to update only specific fields of a resource while leaving everything else untouched unlike the full replace behaviour of PUT.

- It typically uses a Pydantic model with every field optional combined with model_dump(exclude_unset=True).
- It is the safer default for most everyday update scenarios.
- The next topic covers DELETE the method used to remove a resource entirely.

