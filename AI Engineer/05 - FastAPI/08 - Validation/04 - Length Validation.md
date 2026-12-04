# Length Validation

*AI Engineer › FastAPI › Validation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/length-validation

Length constraints apply to both strings and collections. min_length and max_length work the same way on a str a list a set or a dict and bound how much data one field can hold.

The String Validation topic used length as one rule among several. This topic treats it as its own idea because an unbounded field is one of the easiest ways to let a client overload your storage memory and pages.

![Both strings and lists sharing min_length and max_length constraints](../images/length-validation/1786054775491-261486779.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team left a bio field with no max_length. One user submitted a multi megabyte string as their bio and every page that showed that profile slowed down. A max_length of 500 would have stopped it at validation before the value reached storage or the page.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without a length bound a client can send a huge string or a list with thousands of items. That strains storage bandwidth and every service that later processes the data.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> min_length and max_length bound strings and collections and protect the system from empty or oversized input.

---

## 2. Core Concepts

### 2.1 Length on strings

On a string the limits count characters as Python sees them which are Unicode code points and not bytes. The Hindi word नमस्ते is 6 characters to Pydantic but 18 bytes in UTF-8. If your database column limit is in bytes leave room for that.

### 2.2 Length on lists and sets

The same min_length and max_length names work on lists sets tuples and dicts. There they count items or keys. The limit on the list does not limit each item inside it. To bound each string in a list put the length rule on the item type with Annotated.

### 2.3 Why unbounded fields are risky

A field with no max_length lets a client send an arbitrarily large value. Pydantic still has to read and check it and your database still has to store it. That is a real cost and a cheap way to attack an API.

### 2.4 Choosing sensible bounds

A good max_length reflects what the field needs and what your UI can show. A bio might allow 500 characters. A display name might allow 50. A tags list might allow 10 entries of 30 characters each. Setting min_length=0 on a list does nothing because 0 is already the minimum.

| Field Type | What the limit counts | Error type |
|---|---|---|
| str | Unicode characters | string_too_short or string_too_long |
| list / set / tuple | Number of items | too_short or too_long |
| dict | Number of keys | too_short or too_long |
| list of Annotated str | Items and each item length | too_long for the list and string_too_long for an item |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow bounding field length**
> 
> - List every string and collection field that accepts client input.
> - Decide a sensible minimum and maximum for each one.
> - For lists of strings also bound each item with an Annotated item type.
> - Pydantic rejects anything outside the bounds with a clear 422 error.

![A field with no max_length set a client able to send an unbounded size value](../images/length-validation/1786054777570-215394126.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A bio string and a tags list are two common fields that both need the same max_length protection. The bio is limited in characters and the list is limited in items.

![A bio string field and a tags list field both protected by max_length](../images/length-validation/1786054779100-751973356.png)

---

## 5. Examples

### 5.1 A simple example

A bio field bounded to 500 characters. The last lines show that a Hindi word counts by characters and not by bytes.

```python
from pydantic import BaseModel, Field, ValidationError

class Profile(BaseModel):
    bio: str = Field(default="", max_length=500)

print(len(Profile(bio="Backend engineer from Pune").bio))

try:
    Profile(bio="a" * 501)
except ValidationError as exc:
    print(exc.errors()[0]["msg"])

hindi = Profile(bio="नमस्ते").bio
print(len(hindi), len(hindi.encode("utf-8")))

# 26
# String should have at most 500 characters
# 6 18
```

### 5.2 A slightly bigger example

A tags list with between 1 and 10 items where each tag is trimmed and limited to 30 characters. Notice the loc of the last error. It points at item 1 inside tags.

```python
from typing import Annotated
from pydantic import BaseModel, Field, StringConstraints, ValidationError

Tag = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=30)]

class Post(BaseModel):
    tags: list[Tag] = Field(min_length=1, max_length=10)

print(Post(tags=[" python ", "fastapi"]).tags)

for tags in [[], [f"tag{i}" for i in range(11)], ["ok", "x" * 31]]:
    try:
        Post(tags=tags)
    except ValidationError as exc:
        error = exc.errors()[0]
        print(error["loc"], error["msg"])

# ['python', 'fastapi']
# ('tags',) List should have at least 1 item after validation, not 0
# ('tags',) List should have at most 10 items after validation, not 11
# ('tags', 1) String should have at most 30 characters
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Social platforms pick text limits based on what their screens can show. X limits a standard post to 280 characters and Instagram limits a bio to 150 characters. Bounding every user text field this way keeps storage and page rendering predictable.

---

## 6. Code Implementation

A profile model that bounds a display name a bio and a list of interests. Each interest is also limited on its own.

```python
from typing import Annotated
from fastapi import FastAPI
from pydantic import BaseModel, Field, StringConstraints

app = FastAPI()

Interest = Annotated[str, StringConstraints(strip_whitespace=True, min_length=2, max_length=30)]

class Profile(BaseModel):
    display_name: str = Field(min_length=1, max_length=50)
    bio: str = Field(default="", max_length=500)
    interests: list[Interest] = Field(default_factory=list, max_length=10)

@app.post("/profile")
def update_profile(profile: Profile):
    return profile
```

---

## 7. Libraries & Ecosystem

- Pydantic applies min_length and max_length to strings lists sets tuples and dicts.
- StringConstraints with Annotated bounds each item inside a collection.
- The generated docs show minLength maxLength minItems and maxItems to API consumers.
- Web servers and proxies such as Nginx limit the whole request body. Nginx uses client_max_body_size which is 1 MB by default.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Protects storage bandwidth and processing from oversized input.
- Uses the same simple consistent constraint names for both strings and collections.
- Documents realistic limits directly to anyone integrating with the API.

### 8.2 Limitations

- A max_length that is too small frustrates real users with valid data.
- Field limits do not stop a huge request body from being received and parsed. That needs a body size limit at the server or proxy.
- Choosing the right bound often needs real usage data and not a guess.

### 8.3 Alternatives to consider

When limits depend on the user plan such as 10 tags for free users and 50 for paid users a fixed Field constraint cannot express it. Check the limit in the endpoint or in a dependency that knows the current user.

---

## 9. Best Practices

- Set a max_length on every string and collection field that accepts client input.
- Bound list items as well as the list itself.
- Base limits on real usage and on what your UI can show.
- Combine field limits with a request body size limit at the proxy or server.

---

## 10. Real Company Usage

X limits a standard post to 280 characters and documents the limit publicly.

Instagram limits a profile bio to 150 characters which keeps every profile header the same size.

Public APIs commonly publish field limits in their OpenAPI schema so client apps can check input before sending it.

---

## 11. Hands-on Project

A working profile endpoint. The test sends one valid body and three bodies that break different limits.

```python
from typing import Annotated
from fastapi import FastAPI
from pydantic import BaseModel, Field, StringConstraints

app = FastAPI()

Interest = Annotated[str, StringConstraints(strip_whitespace=True, min_length=2, max_length=30)]

class Profile(BaseModel):
    display_name: str = Field(min_length=1, max_length=50)
    bio: str = Field(default="", max_length=500)
    interests: list[Interest] = Field(default_factory=list, max_length=10)

@app.post("/profile")
def update_profile(profile: Profile):
    return profile

from fastapi.testclient import TestClient

client = TestClient(app)

cases = [
    {"display_name": "Priya", "bio": "Backend engineer", "interests": ["python", " cricket "]},
    {"display_name": "", "bio": "x" * 501},
    {"display_name": "Priya", "interests": [f"topic{i}" for i in range(11)]},
    {"display_name": "Priya", "interests": ["ai", "x" * 31]},
]
for body in cases:
    response = client.post("/profile", json=body)
    if response.status_code == 200:
        print(200, response.json())
    else:
        print(response.status_code, [(e["loc"][1:], e["type"]) for e in response.json()["detail"]])

# 200 {'display_name': 'Priya', 'bio': 'Backend engineer', 'interests': ['python', 'cricket']}
# 422 [(['display_name'], 'string_too_short'), (['bio'], 'string_too_long')]
# 422 [(['interests'], 'too_long')]
# 422 [(['interests', 1], 'string_too_long')]
```

Read the loc of each error. A list that is too long reports interests. A single item that is too long reports interests and the index 1. Now remove the Interest type and use list[str] instead. The last case passes even with a 31 character interest because nothing bounds the items.

---

## 12. Production Tips & Debugging

- If storage or page speed degrades check for a field with no max_length.
- If a database rejects a value that passed validation check whether the column limit counts bytes while Pydantic counts characters.
- Review limits against real usage and adjust if they are too tight or too loose.
- Pair field limits with a request body size limit at the proxy.

> **Common mistake**
> 
> Adding min_length to a field but forgetting max_length. The upper end is where the real risk lives. The same goes for bounding a list but not the items inside it.

---

## 13. Summary

min_length and max_length bound strings and collections the same way and protect the system from empty or oversized input.

- Every client facing string and collection field needs a considered max_length and lists need item limits too.
- String limits count characters and not bytes.
- The next topic covers Regex Validation for pattern based string rules.

