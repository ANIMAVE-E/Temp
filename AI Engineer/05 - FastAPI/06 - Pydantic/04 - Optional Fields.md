# Optional Fields

*AI Engineer › FastAPI › Pydantic* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/optional-fields-2

An earlier topic covered optional fields at a basic level. This topic looks closer at a distinction that trips people up a nullable type is not automatically the same as an optional field.

A field can be typed to accept None while still being required if it has no default value attached.

![A bio field typed as str or None where the type allows null but a separate default controls whether it can be skipped](../images/optional-fields-2/1786053618065-708902638.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team typed a field as str or None assuming that alone made it optional and was confused when requests without that field still got rejected. The type only told Pydantic that null is a valid value it said nothing about whether the field could be skipped entirely. Adding equals None as the actual default fixed it since that default is what makes a field optional.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Conflating a nullable type with an optional field leads to confusing bugs where a field that was meant to be skippable still shows up as required.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Type and default are two separate things. The type says what values are valid the default says whether the field can be omitted.

---

## 2. Core Concepts

### 2.1 What the type controls

str | None as a type says a field can hold either a string or null. It says nothing about whether the field is required. Older code writes the same type as Optional[str] from the typing module and the name is misleading because Optional[str] alone still does not make the field skippable.

### 2.2 What the default controls

A default value including None is what actually lets a client omit the field from the request entirely.

### 2.3 Combining both correctly

str or None equals None together means the field accepts null and can be skipped defaulting to None if it is.

### 2.4 exclude_unset for partial updates

Pydantic remembers which fields were passed in when an instance was built and keeps their names in model_fields_set. model_dump with exclude_unset=True returns only those fields. This works the same for a parsed request body and for an instance you build yourself in code. exclude_none is different. It drops every field whose value is None including a null that the client sent on purpose.

| Declaration or call | Meaning |
|---|---|
| bio: str \| None | Required but null is an accepted value |
| bio: str \| None = None | Optional and defaults to None if skipped |
| model_dump(exclude_unset=True) | Only the fields that were actually passed including explicit nulls |
| model_dump(exclude_none=True) | Every field except those whose value is None |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow telling type and default apart**
> 
> - Ask if null is a valid value that decides the type.
> - Ask if the field can be skipped entirely that decides the default.
> - Combine both if a field needs to be nullable and skippable.
> - Test both cases missing field and explicit null separately.

![A nullable type with no default staying required a type plus a default becoming genuinely optional](../images/optional-fields-2/1786053620181-864752510.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

exclude_unset is especially useful in partial update endpoints where you only want to know what the client actually sent. A field the client left out never reaches the database update while a field sent as null still does.

![A client sending only bio exclude_unset keeping only that field in the resulting output](../images/optional-fields-2/1786053621854-412305237.png)

---

## 5. Examples

### 5.1 A simple example

A required nickname field that still accepts null. Leaving it out fails with a missing error while sending null is accepted.

```python
from pydantic import BaseModel, ValidationError

class Profile(BaseModel):
    username: str
    nickname: str | None

try:
    Profile(username="asha")
except ValidationError as e:
    print(e.errors()[0]["loc"], e.errors()[0]["type"])

print(Profile(username="asha", nickname=None))
print(Profile.model_json_schema()["required"])

# Output
# ('nickname',) missing
# username='asha' nickname=None
# ['username', 'nickname']

```

### 5.2 A slightly bigger example

A patch style update model where every field is nullable and defaults to None. The three dumps show how exclude_unset and exclude_none treat an explicit null differently.

```python
from pydantic import BaseModel

class UserPatch(BaseModel):
    bio: str | None = None
    website: str | None = None
    city: str | None = None

patch = UserPatch(bio="Backend dev in Pune", website=None)
print(sorted(patch.model_fields_set))
print(patch.model_dump())
print(patch.model_dump(exclude_unset=True))
print(patch.model_dump(exclude_none=True))

# Output
# ['bio', 'website']
# {'bio': 'Backend dev in Pune', 'website': None, 'city': None}
# {'bio': 'Backend dev in Pune', 'website': None}
# {'bio': 'Backend dev in Pune'}

```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A user settings API built its patch endpoint with every field nullable and defaulting to None then used exclude_unset when applying the update. This let a client send only the one setting it wanted to change with fields the client never touched staying completely untouched in the database instead of being wrongly reset to null.

---

## 6. Code Implementation

A patch model combining nullable types None defaults and exclude_unset for a real partial update.

```python
from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI()

class UserPatch(BaseModel):
    bio: str | None = None
    website: str | None = None

fake_db = {"bio": "old bio", "website": "old site"}

@app.patch("/users/me")
def patch_user(patch: UserPatch):
    updates = patch.model_dump(exclude_unset=True)
    fake_db.update(updates)
    return fake_db
```

---

## 7. Libraries & Ecosystem

- Pydantic distinguishing type nullability from default based optionality.
- model_dump with exclude_unset for reading only sent fields.
- The automatically generated docs showing required fields separately even when nullable.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets you express nullable and required at the same time when that matches the data.
- exclude_unset makes true partial updates possible without extra manual tracking.
- Keeps the distinction between missing and explicitly null available when you need it.

### 8.2 Limitations

- The distinction between nullable and optional is subtle and easy to get wrong at first.
- exclude_none cannot tell a missing field from an explicit null so using it by mistake makes clearing a value impossible.
- str | None = None lets any client send null and wipe a value. If a column must never be cleared you need a separate check such as a validator covered later in this module.
- Overusing nullable fields everywhere can make a model less clear about what data is expected.

### 8.3 Alternatives to consider

If null is never a valid value keep the field as a plain type with just a default skipping the extra nullable union entirely.

---

## 9. Best Practices

- Be explicit about whether a field is nullable skippable or both since they are different things.
- Use exclude_unset specifically for patch style partial update endpoints and avoid exclude_none there.
- Test the missing field and explicit null cases separately since they can behave differently.

---

## 10. Real Company Usage

Patch endpoints in many REST APIs rely on this nullable plus default plus exclude_unset combination for partial updates. The FastAPI documentation itself shows exclude_unset for exactly this purpose.

User profile and settings systems commonly need to distinguish a field being cleared from a field simply not being touched.

CRM and admin tools frequently expose partial update forms built on this same pattern.

---

## 11. Hands-on Project

Here is a working patch endpoint that you can run as a plain script. TestClient sends three requests to the app without starting a server.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class UserPatch(BaseModel):
    bio: str | None = None
    website: str | None = None

fake_db = {"bio": "old bio", "website": "old site"}

@app.patch("/users/me")
def patch_user(patch: UserPatch):
    updates = patch.model_dump(exclude_unset=True)
    fake_db.update(updates)
    return fake_db

client = TestClient(app)
print(client.patch("/users/me", json={"bio": "new bio"}).json())
print(client.patch("/users/me", json={"website": None}).json())
print(client.patch("/users/me", json={}).json())

# Output
# {'bio': 'new bio', 'website': 'old site'}
# {'bio': 'new bio', 'website': None}
# {'bio': 'new bio', 'website': None}

```

The first request sends only bio so website stays as old site. The second sends website as an explicit null and clears it. The third sends an empty body and changes nothing. Now swap exclude_unset for exclude_none and run it again to see the explicit null get ignored.

---

## 12. Production Tips & Debugging

- If a partial update wipes out fields the client never sent check whether exclude_unset is actually being used.
- Remember a nullable type with no default is still required a common source of confusion.
- Test both the missing field and the explicit null case whenever a field is nullable.

> **Common mistake**
> 
> Assuming str or None alone makes a field optional then being surprised when a request missing that field still gets rejected as required.

---

## 13. Summary

A nullable type and an optional field are two separate things controlled by the type and the default respectively.

- Combine both when a field needs to accept null and be skippable.
- exclude_unset reads only what was actually passed which is ideal for partial updates.
- The next topic looks again at nested models this time inside the Pydantic module.

