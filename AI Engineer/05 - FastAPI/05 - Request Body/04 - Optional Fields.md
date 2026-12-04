# Optional Fields

*AI Engineer › FastAPI › Request Body* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/optional-fields

Not every field in a request body is required. This topic covers marking fields as optional so a client can leave them out safely.

An optional field needs a default value. Without one Pydantic treats it as required and rejects any request missing it.

![A field with a None default falling back to None when the client leaves it out](../images/optional-fields/1786053175206-943991643.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a profile update endpoint found most clients only wanted to change one or two fields at a time not resend the entire profile. They marked most model fields optional with a default of None so a client sending just a new bio did not need to resend name email and every other field just to satisfy validation.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Forcing every field to be required makes partial updates and optional extras painful for clients who then have to resend data that has not changed.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A field with a default value becomes optional. Leaving it required with no default means Pydantic rejects any request that does not include it.

---

## 2. Core Concepts

### 2.1 Giving a field a default

Assigning any default value including None makes a field optional. The client can leave it out and get that default back.

### 2.2 Optional type hint

Writing str | None or the older Optional[str] tells Pydantic and the docs that null is an allowed value. It does not make the field optional on its own. A field written as nickname: str | None with no default is still required. The client must send it but may send null. Only the default value makes a field skippable.

### 2.3 None sent versus field omitted

A client can either leave a field out entirely or send it explicitly as null. Both give you None as the value once the field is optional. Pydantic still remembers the difference in model_fields_set which lists only the fields the client actually sent. That difference matters for partial updates as section 11 shows.

### 2.4 Optional does not mean any type is allowed

An optional field still gets validated if the client does send a value. Only a missing value falls back to the default.

| Field Style | Behavior |
|---|---|
| name: str | Required and request rejected if missing |
| name: str = "Guest" | Optional and defaults to Guest if missing. Sending null is rejected |
| name: str \| None | Required but null is an allowed value |
| name: str \| None = None | Optional and defaults to None if missing or null |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using optional fields**
> 
> - Decide which fields a client can skip.
> - Give each of those fields a sensible default value.
> - A client sends only the fields it has omitting the rest.
> - Pydantic fills in the defaults for anything missing.

![A field with a default value being optional a field with no default staying required](../images/optional-fields/1786053177696-604239859.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Whether a field is left out of the JSON entirely or sent explicitly as null both are treated the same way once that field is optional.

![A field left out entirely and a field sent as null both handled the same way by an optional type](../images/optional-fields/1786053179719-5903651.png)

---

## 5. Examples

### 5.1 A simple example

A user profile model where bio is optional defaulting to None if not sent.

```python
from pydantic import BaseModel

class Profile(BaseModel):
    username: str
    bio: str | None = None

left_out = Profile(username="priya")
sent_null = Profile(username="priya", bio=None)

print(left_out.bio, sent_null.bio)
# None None
print(sorted(left_out.model_fields_set))
# ['username']
print(sorted(sent_null.model_fields_set))
# ['bio', 'username']
```

Both profiles end up with bio set to None. The difference shows only in model_fields_set. The first profile never received bio while the second received it as an explicit null.

### 5.2 A slightly bigger example

A product model where discount_price is optional so most products can skip it while a sale item includes it.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Product(BaseModel):
    name: str
    price: float
    discount_price: float | None = None

@app.post("/products")
def create_product(product: Product):
    final = product.discount_price if product.discount_price is not None else product.price
    return {"name": product.name, "final_price": final}

client = TestClient(app)
print(client.post("/products", json={"name": "Pen", "price": 20}).json())
# {'name': 'Pen', 'final_price': 20.0}
print(client.post("/products", json={"name": "Bag", "price": 900, "discount_price": 699}).json())
# {'name': 'Bag', 'final_price': 699.0}
r = client.post("/products", json={"name": "Bag", "price": 900, "discount_price": "half"})
print(r.status_code, r.json()["detail"][0]["loc"])
# 422 ['body', 'discount_price']
```

The pen has no discount so its price is used. The bag sends discount_price and that value wins. Sending text for discount_price still fails because an optional field is validated whenever a value is actually sent.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A settings update endpoint at a SaaS company made every field optional since a client typically changes only one setting per request. The handler applied only the fields the client actually sent using model_dump(exclude_unset=True). Fields left out kept their existing stored value instead of being wiped out to None.

---

## 6. Code Implementation

A profile model with a mix of required and optional fields.

```python
from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI()

class Profile(BaseModel):
    username: str
    bio: str | None = None
    website: str | None = None
    age: int | None = None

@app.post("/profile")
def update_profile(profile: Profile):
    return profile

# Only username is required.
# {"username": "priya"} is a valid request body on its own.
# {"username": "priya", "age": "old"} is rejected because age must still be an int.
```

---

## 7. Libraries & Ecosystem

- Pydantic applying the default whenever a field is left out.
- Python typing expressing Optional or a union with None directly in the field type.
- The automatically generated docs marking optional fields clearly as not required.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets clients send only what changed instead of the entire object every time.
- Keeps the model expressive about what is truly required versus optional extras.
- The generated docs show this distinction clearly to anyone integrating with the API.

### 8.2 Limitations

- Too many optional fields can make it unclear what a valid complete request actually needs.
- A None default does not distinguish between a client explicitly clearing a field and a client never touching it without extra handling.
- Optional fields still need sensible defaults chosen carefully a bad default can hide bugs.

### 8.3 Alternatives to consider

For partial updates where null and omitted must mean different things use model_dump(exclude_unset=True) as shown in section 11. The PATCH topic in the API Basics module and the Model Serialization topic in the next module cover this further.

---

## 9. Best Practices

- Only make a field optional if a client can function without sending it.
- Pick defaults that make sense on their own not arbitrary placeholder values.
- Document what None actually means for a field cleared value or simply not provided.

---

## 10. Real Company Usage

GitHub's Update a repository endpoint is a real example. It is a PATCH request where every body field such as description homepage and private is optional so a client sends only what it wants to change.

E-commerce product models commonly make fields like discount_price or short_description optional since most products do not need them.

Form-based signup flows often make secondary fields like phone_number or referral_code optional keeping only the essentials required.

---

## 11. Hands-on Project

Here is a partial update endpoint built on optional fields. It keeps a stored profile and applies only the fields a client actually sends. TestClient from fastapi.testclient calls the app directly so you can run the file without starting a server.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

stored = {"username": "priya", "bio": "Backend dev", "website": "https://priya.dev", "age": 27}

class ProfileUpdate(BaseModel):
    bio: str | None = None
    website: str | None = None
    age: int | None = None

@app.patch("/profile")
def update_profile(update: ProfileUpdate):
    changes = update.model_dump(exclude_unset=True)
    stored.update(changes)
    return {"changed": changes, "profile": stored}

client = TestClient(app)

r = client.patch("/profile", json={"bio": "AI engineer"})
print(r.json()["changed"])
# {'bio': 'AI engineer'}
print(r.json()["profile"])
# {'username': 'priya', 'bio': 'AI engineer', 'website': 'https://priya.dev', 'age': 27}

r = client.patch("/profile", json={"website": None})
print(r.json()["changed"])
# {'website': None}
print(r.json()["profile"])
# {'username': 'priya', 'bio': 'AI engineer', 'website': None, 'age': 27}
```

The first request sends only bio so only bio changes and every other stored value stays as it was. The second sends website as null on purpose. Because it was sent model_dump(exclude_unset=True) includes it and the stored website is cleared. Without exclude_unset every field the client left out would have been written back as None and wiped the stored profile.

---

## 12. Production Tips & Debugging

- If a required field error appears unexpectedly check whether it is missing a default value it was supposed to have.
- Check the generated docs to confirm which fields are actually marked optional before debugging a client integration.
- Mutable defaults like an empty list are safe in a Pydantic model because Pydantic copies the default for each new instance. Use Field(default_factory=...) when the default must be computed fresh such as the current time. The Pydantic module covers Field in detail.

> **Common mistake**
> 
> Forgetting to give a field a default value while still expecting clients to be able to skip it resulting in confusing required field errors for what was meant to be optional.

---

## 13. Summary

A field becomes optional the moment it has a default value most commonly None.

- A client can either omit an optional field or send it as null. Both give None while model_fields_set and exclude_unset still tell them apart.
- Optional fields still get validated whenever a value is actually sent.
- The next topic covers complex data types going beyond simple strings and numbers in a model.

