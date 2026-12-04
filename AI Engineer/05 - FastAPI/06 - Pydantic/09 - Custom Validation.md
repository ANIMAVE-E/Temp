# Custom Validation

*AI Engineer › FastAPI › Pydantic* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/custom-validation

Field constraints and Enum cover a lot of ground but some rules are custom like requiring a password to contain a digit or a start date to come before an end date.

Pydantic lets you write real Python functions as validators using field_validator for one field and model_validator when a rule spans several fields together.

![A password field with a field_validator enforcing a custom rule must contain a digit](../images/custom-validation/1786053863937-896784071.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team needed passwords to contain at least one digit a rule no built in Field constraint could express directly. They kept Field(min_length=8) for the length and wrote a field_validator checking for a digit raising a clear ValueError when it failed. FastAPI turned that ValueError into a 422 validation error response automatically with no extra error handling code needed in the endpoint itself.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some validation rules are too specific or too cross-cutting for a simple type or Field constraint to express on its own.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Custom validators let you write real Python logic for rules that go beyond what type hints and Field constraints alone can check.

---

## 2. Core Concepts

### 2.1 field_validator for one field

A field_validator is a class method that receives the value of one specific field. It checks the value and either returns it possibly cleaned up or raises a ValueError. One validator can also be attached to several fields by listing their names in the decorator.

### 2.2 model_validator for cross-field rules

A model_validator with mode="after" receives the fully built model as self letting you check relationships between fields like a start date before an end date. It must return self at the end.

### 2.3 Raising a clear error

Raising ValueError or AssertionError inside a validator with a clear message becomes a specific error in the validation response. The message appears with a Value error prefix. Any other exception such as TypeError or KeyError is not converted and escapes as a server error so always raise ValueError for bad input.

### 2.4 When validators run

By default validators run in after mode. Type checking and Field constraints run first and the validator only sees data that already passed those checks. A validator with mode="before" runs on the raw input instead which is useful for cleaning data like trimming spaces before the normal checks happen.

| Validator Type | Scope |
|---|---|
| field_validator (after mode) | One field after its type and Field checks pass |
| field_validator(mode="before") | One field on the raw input before any checks |
| model_validator(mode="after") | The whole model across multiple fields |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow writing a custom validator**
> 
> - Decide if the rule needs one field or several fields together.
> - Write a field_validator or model_validator function for it.
> - Raise ValueError with a clear message when the rule fails.
> - Pydantic runs it automatically. After mode validators run once the type and Field checks pass while before mode validators run on the raw input.

![Type checking first Field constraints next custom validator running last](../images/custom-validation/1786053867894-541718565.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

field_validator and model_validator solve different problems. One looks at a single field and the other checks a relationship across fields.

![field_validator checking one field alone model_validator checking across several fields together](../images/custom-validation/1786053866317-751536403.png)

---

## 5. Examples

### 5.1 A simple example

A field_validator on password requiring at least one digit alongside a normal Field length rule. A password that is too short fails the length rule and the digit check never runs.

```python
from pydantic import BaseModel, Field, ValidationError, field_validator

class SignUp(BaseModel):
    email: str
    password: str = Field(min_length=8)

    @field_validator("password")
    @classmethod
    def must_contain_digit(cls, v: str) -> str:
        if not any(ch.isdigit() for ch in v):
            raise ValueError("password must contain at least one digit")
        return v

print(SignUp(email="ravi@example.com", password="chai2026").password)

for pw in ("short1", "longbutnodigit"):
    try:
        SignUp(email="ravi@example.com", password=pw)
    except ValidationError as e:
        print(e.errors()[0]["type"], "|", e.errors()[0]["msg"])

# Output
# chai2026
# string_too_short | String should have at least 8 characters
# value_error | Value error, password must contain at least one digit

```

### 5.2 A slightly bigger example

A booking model with a before mode validator that tidies the guest name and a model_validator requiring check_in to come before check_out. A model level error has an empty loc because it belongs to the whole model.

```python
from datetime import date
from pydantic import BaseModel, ValidationError, field_validator, model_validator

class Booking(BaseModel):
    guest_name: str
    check_in: date
    check_out: date

    @field_validator("guest_name", mode="before")
    @classmethod
    def tidy_name(cls, v):
        if isinstance(v, str):
            return " ".join(v.split()).title()
        return v

    @model_validator(mode="after")
    def check_in_before_out(self):
        if self.check_in >= self.check_out:
            raise ValueError("check_in must be before check_out")
        return self

print(Booking(guest_name="  priya   sharma ", check_in="2026-12-24", check_out="2026-12-26"))

try:
    Booking(guest_name="Priya", check_in="2026-12-26", check_out="2026-12-24")
except ValidationError as e:
    print(e.errors()[0]["loc"], e.errors()[0]["msg"])

# Output
# guest_name='Priya Sharma' check_in=datetime.date(2026, 12, 24) check_out=datetime.date(2026, 12, 26)
# () Value error, check_in must be before check_out

```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A financial platform used a model_validator on a transfer model to ensure the source and destination accounts were different a rule that no single field constraint could express. This caught a real category of accidental self-transfer bugs at the validation layer before any transfer logic ever ran.

---

## 6. Code Implementation

A booking model with both a field_validator and a model_validator.

```python
from datetime import date
from fastapi import FastAPI
from pydantic import BaseModel, field_validator, model_validator

app = FastAPI()

class Booking(BaseModel):
    guest_name: str
    check_in: date
    check_out: date

    @field_validator("guest_name")
    @classmethod
    def name_not_blank(cls, v):
        if not v.strip():
            raise ValueError("guest_name cannot be blank")
        return v

    @model_validator(mode="after")
    def check_in_before_out(self):
        if self.check_in >= self.check_out:
            raise ValueError("check_in must be before check_out")
        return self

@app.post("/bookings")
def create_booking(booking: Booking):
    return booking
```

---

## 7. Libraries & Ecosystem

- Pydantic providing field_validator and model_validator as decorators.
- Pydantic AfterValidator and BeforeValidator used with Annotated for small rules you want to reuse across many models.
- Plain Python since a validator body is just a normal function.
- FastAPI automatically converting a raised ValueError into a 422 error response.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Expresses rules that type hints and Field constraints cannot cover alone.
- Keeps validation logic centralized in the model instead of scattered across endpoint code.
- Reuses normal Python so any logic you can write in a function is fair game.

### 8.2 Limitations

- After mode validators only see values that already passed type checks so raw input cleanup needs a before mode validator instead.
- Overusing validators for logic that belongs elsewhere can make a model harder to reason about.
- A validator with expensive logic like a database lookup can slow down every single request using that model.

### 8.3 Alternatives to consider

If a rule needs external data like checking a database that check fits better as a dependency covered in the Dependency Injection module rather than inside the model itself. For a small rule used in many models an Annotated type with AfterValidator keeps it reusable.

---

## 9. Best Practices

- Keep validator functions small and focused on one specific rule.
- Raise ValueError with a clear specific message describing exactly what failed.
- Use a built in Field constraint when one exists and write a validator only for what remains.
- Avoid expensive operations like network or database calls inside a validator.

---

## 10. Real Company Usage

Signup and authentication systems commonly use field_validator for password strength rules.

Booking and reservation platforms use model_validator to enforce date ordering and other cross-field rules.

Financial systems use model_validator to catch invalid relationships between fields like matching source and destination accounts.

---

## 11. Hands-on Project

Here is a working booking endpoint that you can run as a plain script. TestClient sends one valid and two invalid bookings without starting a server.

```python
from datetime import date
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel, field_validator, model_validator

app = FastAPI()

class Booking(BaseModel):
    guest_name: str
    check_in: date
    check_out: date

    @field_validator("guest_name")
    @classmethod
    def name_not_blank(cls, v: str) -> str:
        if not v.strip():
            raise ValueError("guest_name cannot be blank")
        return v

    @model_validator(mode="after")
    def check_in_before_out(self):
        if self.check_in >= self.check_out:
            raise ValueError("check_in must be before check_out")
        return self

@app.post("/bookings")
def create_booking(booking: Booking):
    return booking

client = TestClient(app)
ok = client.post("/bookings", json={"guest_name": "Arjun", "check_in": "2026-12-24", "check_out": "2026-12-26"})
print(ok.status_code, ok.json())
for body in (
    {"guest_name": "Arjun", "check_in": "2026-12-26", "check_out": "2026-12-24"},
    {"guest_name": "   ", "check_in": "2026-12-24", "check_out": "2026-12-26"},
):
    r = client.post("/bookings", json=body)
    print(r.status_code, r.json()["detail"][0]["loc"], r.json()["detail"][0]["msg"])

# Output
# 200 {'guest_name': 'Arjun', 'check_in': '2026-12-24', 'check_out': '2026-12-26'}
# 422 ['body'] Value error, check_in must be before check_out
# 422 ['body', 'guest_name'] Value error, guest_name cannot be blank

```

The reversed dates are rejected by the model_validator with an error located on the whole body. The blank name is caught by the field_validator with an error located on guest_name. Change the ValueError in name_not_blank to a TypeError and run it again to see why only ValueError should be raised.

---

## 12. Production Tips & Debugging

- If a custom validation error appears confusing check the raised ValueError message first. It should describe exactly what failed.
- If a bad request returns 500 instead of 422 check whether a validator raised something other than ValueError or AssertionError.
- Keep validators free of side effects since they can run more than once during validation in some flows such as unions.
- Write a small test for every custom validator since these rules are easy to silently break during refactors.

> **Common mistake**
> 
> Putting expensive logic like a database query directly inside a validator slowing down every request that touches that model.

---

## 13. Summary

Custom validators cover rules that type hints and Field constraints alone cannot express using real Python functions.

- field_validator checks one field and model_validator checks relationships across fields.
- Raising ValueError produces a clear 422 validation error response.
- The next topic covers Model Serialization controlling how a model turns back into a dict or JSON.

