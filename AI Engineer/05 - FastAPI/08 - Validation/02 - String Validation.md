# String Validation

*AI Engineer › FastAPI › Validation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/string-validation

Strings are the most common field type and also the messiest. Users add stray spaces. They type the same email in different casing. They paste characters you never expected. This topic focuses on validating and cleaning string fields.

Field covers length and pattern checks for strings. Cleanup such as trimming spaces and changing case lives in StringConstraints which you attach to the type with Annotated. Pydantic cleans the value first and then validates it.

![A username field with min_length max_length and pattern only clean values accepted](../images/string-validation/1786054638564-413004228.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team kept seeing usernames stored with trailing spaces like Priya with an extra space at the end. Exact match lookups failed for no visible reason. They first tried Field(strip_whitespace=True) and nothing changed because Pydantic v2 ignores that keyword on Field. Switching to StringConstraints(strip_whitespace=True) fixed it at the source. Every incoming username was trimmed before it reached the database.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Raw string input from clients is messy. Stray whitespace and mixed casing cause quiet bugs such as failed lookups and duplicate accounts. They are easy to miss until a confused user reports them.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Field gives length and pattern checks. StringConstraints adds cleanup such as strip_whitespace and to_lower. Together they keep string data consistent from the moment it arrives.

---

## 2. Core Concepts

### 2.1 Length constraints for strings

min_length and max_length bound how many characters a string can have. They catch empty values and absurdly long ones. Both work on Field and on StringConstraints.

### 2.2 Pattern matching

pattern takes a regular expression and restricts a string to a specific format such as letters numbers and underscores only. Add ^ at the start and $ at the end so the whole value must match. The Regex Validation topic later in this module goes deeper.

### 2.3 strip_whitespace

strip_whitespace=True in StringConstraints removes leading and trailing spaces before any length or pattern check runs. So "  ab  " with min_length=3 fails because it becomes "ab" first. To trim every string field in a model at once set model_config = ConfigDict(str_strip_whitespace=True).

### 2.4 to_lower and to_upper

to_lower and to_upper in StringConstraints normalise casing. They suit fields such as email addresses or coupon codes where case should not matter. Do not put them on Field. Field silently ignores them as the snippet below shows.

```python
import warnings
from pydantic import BaseModel, Field

warnings.simplefilter("ignore")

class Signup(BaseModel):
    email: str = Field(strip_whitespace=True, to_lower=True)

print(repr(Signup(email="  Priya.K@Example.com  ").email))

# '  Priya.K@Example.com  '
```

| Option | Where it goes | Effect |
|---|---|---|
| min_length / max_length | Field or StringConstraints | Bounds string length |
| pattern | Field or StringConstraints | Restricts to a regex format |
| strip_whitespace | StringConstraints | Removes leading and trailing spaces |
| to_lower / to_upper | StringConstraints | Normalises casing |
| str_strip_whitespace | model_config | Trims every string field in the model |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow validating a string field**
> 
> - Decide what length and format the string needs.
> - Add min_length max_length and pattern.
> - If the value needs cleanup build an Annotated type with StringConstraints and reuse it across models.
> - Pydantic cleans the string first and then checks length and pattern.

![A username with extra spaces strip_whitespace cleaning it before validation finishes](../images/string-validation/1786054642436-128884978.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

strip_whitespace and to_lower are the two most used cleanup options. The first fixes copy paste spaces and the second fixes casing differences in values such as emails.

![String constraint options strip_whitespace and to_lower each cleaning input automatically](../images/string-validation/1786054640666-775093802.png)

---

## 5. Examples

### 5.1 A simple example

A username field with min_length max_length and a pattern that allows only letters numbers and underscores. Each bad input fails for a different reason.

```python
from pydantic import BaseModel, Field, ValidationError

class Signup(BaseModel):
    username: str = Field(min_length=3, max_length=20, pattern=r"^[a-zA-Z0-9_]+$")

for name in ["priya_k", "pk", "priya k", "priya@123"]:
    try:
        print(name, "->", Signup(username=name).username)
    except ValidationError as exc:
        print(name, "->", exc.errors()[0]["msg"])

# priya_k -> priya_k
# pk -> String should have at least 3 characters
# priya k -> String should match pattern '^[a-zA-Z0-9_]+$'
# priya@123 -> String should match pattern '^[a-zA-Z0-9_]+$'
```

### 5.2 A slightly bigger example

An email type built with StringConstraints using strip_whitespace and to_lower. Two addresses that look different now normalise to the same stored value.

```python
from typing import Annotated
from pydantic import BaseModel, StringConstraints

CleanEmail = Annotated[str, StringConstraints(strip_whitespace=True, to_lower=True, min_length=5, max_length=254)]

class Signup(BaseModel):
    email: CleanEmail

first = Signup(email="  Priya.K@Example.com  ")
second = Signup(email="priya.k@example.COM")
print(repr(first.email))
print(first.email == second.email)

# 'priya.k@example.com'
# True
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A signup system normalised every incoming email with strip_whitespace and to_lower before checking for an existing account. This fixed a real bug where users had created two accounts with the same address typed in different casing. Strictly the part before @ can be case sensitive by the email standard but in practice providers like Gmail treat it as case insensitive so lowercasing is the common choice.

---

## 6. Code Implementation

A signup model with reusable Username and CleanEmail types. Each type carries its own cleanup and checks so any other model can reuse it.

```python
from typing import Annotated
from fastapi import FastAPI
from pydantic import BaseModel, StringConstraints

app = FastAPI()

Username = Annotated[
    str,
    StringConstraints(strip_whitespace=True, min_length=3, max_length=20, pattern=r"^[a-zA-Z0-9_]+$"),
]
CleanEmail = Annotated[
    str,
    StringConstraints(strip_whitespace=True, to_lower=True, min_length=5, max_length=254),
]

class Signup(BaseModel):
    username: Username
    email: CleanEmail

@app.post("/signup")
def signup(data: Signup):
    return data
```

---

## 7. Libraries & Ecosystem

- Pydantic provides Field and StringConstraints for strings.
- typing.Annotated attaches StringConstraints to str so the rules travel with the type.
- EmailStr from Pydantic validates real email syntax. It needs the extra install pip install "pydantic[email]".
- The generated docs show minLength maxLength and pattern to API consumers.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Catches messy or malformed strings automatically without manual cleanup code in every endpoint.
- Normalizes data consistently at the boundary preventing subtle downstream bugs.
- Keeps validation rules visible right on the model easy to review at a glance.

### 8.2 Limitations

- A badly written regex pattern is hard to read and debug later.
- Automatic to_lower surprises people when a field needs to keep its original casing such as a display name.
- A permissive pattern can still accept strings that are valid in form but meaningless such as a username of only underscores.

### 8.3 Alternatives to consider

For rules too complex for one regex a field_validator from the custom validation topic gives you full Python logic. For emails EmailStr checks real email syntax instead of a home made pattern.

---

## 9. Best Practices

- Trim user entered text fields. Use StringConstraints per field or str_strip_whitespace for the whole model.
- Keep regex patterns simple and anchor them with ^ and $.
- Normalise casing only where case carries no meaning such as emails and coupon codes.
- Define cleaned types like Username once and reuse them in every model.

---

## 10. Real Company Usage

Signup systems commonly lowercase and trim emails before checking for an existing account. Gmail for example ignores case in addresses.

GitHub usernames allow only letters numbers and single hyphens with a maximum of 39 characters. That is the kind of rule a pattern plus max_length expresses.

Search and filter endpoints often trim and lowercase the search text so that comparisons are reliable.

---

## 11. Hands-on Project

A working signup endpoint. The first request sends messy but valid data and gets clean values back. The second request breaks both rules.

```python
from typing import Annotated
from fastapi import FastAPI
from pydantic import BaseModel, StringConstraints

app = FastAPI()

Username = Annotated[
    str,
    StringConstraints(strip_whitespace=True, min_length=3, max_length=20, pattern=r"^[a-zA-Z0-9_]+$"),
]
CleanEmail = Annotated[
    str,
    StringConstraints(strip_whitespace=True, to_lower=True, min_length=5, max_length=254),
]

class Signup(BaseModel):
    username: Username
    email: CleanEmail

@app.post("/signup")
def signup(data: Signup):
    return data

from fastapi.testclient import TestClient

client = TestClient(app)

clean = client.post("/signup", json={"username": "  priya_k ", "email": "  Priya.K@Example.com  "})
print(clean.status_code, clean.json())

bad = client.post("/signup", json={"username": "priya k", "email": "a@b"})
print(bad.status_code)
for error in bad.json()["detail"]:
    print(error["loc"], error["msg"])

# 200 {'username': 'priya_k', 'email': 'priya.k@example.com'}
# 422
# ['body', 'username'] String should match pattern '^[a-zA-Z0-9_]+$'
# ['body', 'email'] String should have at least 5 characters
```

Notice that the spaces around priya_k were removed before the pattern check so the username passed. Now replace StringConstraints with the old Field(strip_whitespace=True, to_lower=True) style and run again. The username with spaces is rejected by the pattern and the email comes back with its capitals and spaces.

---

## 12. Production Tips & Debugging

- If duplicate looking records slip through check that normalisation runs before the comparison. Print the stored value with repr to see hidden spaces.
- If cleanup seems to do nothing check for strip_whitespace or to_lower passed to Field. Pydantic v2 only warns and ignores them.
- Test regex patterns against real messy sample data before trusting them.
- Document fields with automatic casing changes so they do not surprise the next reader.

> **Common mistake**
> 
> Passing strip_whitespace=True or to_lower=True to Field. In Pydantic v2 these keywords are ignored with only a deprecation warning so the value is never cleaned.

---

## 13. Summary

String validation combines length and pattern checks with cleanup such as strip_whitespace and to_lower from StringConstraints.

- Cleanup runs before length and pattern checks.
- Put cleanup options in StringConstraints or model_config and never on Field.
- The next topic covers Number Validation.

