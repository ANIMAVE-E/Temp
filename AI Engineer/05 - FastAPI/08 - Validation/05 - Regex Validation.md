# Regex Validation

*AI Engineer › FastAPI › Validation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/regex-validation

Some string fields need a specific format such as a phone number a PIN code or a product code. This topic focuses on pattern which uses a regular expression to enforce that format.

A well chosen pattern catches malformed input at once. A careless one either lets bad values through or rejects good ones. Two details cause most of the trouble. Patterns are not anchored for you and \d matches more than the digits 0 to 9.

![A phone field with a digits-only pattern rejecting anything that does not match](../images/regex-validation/1786054823738-776078072.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team accepting Indian PIN codes kept seeing malformed values slip through because a plain string field accepts any text. They added pattern=r"\d{6}" and bad values still got in. A value like abc4110012xyz passed because the pattern only has to be found somewhere inside the string. Changing it to ^[1-9][0-9]{5}$ fixed it before the values reached the shipping system.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some data has a fixed and well known format. Accepting anything looser feeds malformed values into downstream systems such as courier APIs and SMS gateways that expect the exact format.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> pattern enforces a specific string format using a regular expression catching malformed values that length constraints alone cannot.

---

## 2. Core Concepts

### 2.1 What pattern does

pattern takes a regular expression. Pydantic searches for it anywhere in the value. So the whole value must match only if you anchor the pattern with ^ at the start and $ at the end. Without anchors \d{6} also accepts a 10 digit string because six of its digits match.

### 2.2 Common pattern use cases

Phone numbers PIN codes product codes and other structured ids are common fits. Prefer [0-9] over \d. Pydantic uses the Rust regex engine by default where \d matches any Unicode digit. So Devanagari digits like ९८७६५४३२१० pass \d{10} but are useless to an SMS gateway.

### 2.3 Readability versus strictness

A simple pattern is easy to read but may be loose. A very precise pattern is strict but hard to read at a glance. The default Rust engine also does not support look ahead or back references. If you need them set model_config = ConfigDict(regex_engine="python-re"). The Rust engine runs in linear time so a nasty input cannot make it hang. Python re can backtrack badly on some patterns so keep python-re patterns simple.

### 2.4 pattern is not a substitute for full validation

A pattern only checks format and not real world correctness. 110001 has a valid PIN format and is a real New Delhi PIN. Another six digit value can pass the same pattern and still belong to no post office. Checking that needs a lookup in a custom validator and not a regex.

| Field | Example pattern | Intent |
|---|---|---|
| Indian mobile number | ^[6-9][0-9]{9}$ | Ten digits starting with 6 7 8 or 9 |
| Indian PIN code | ^[1-9][0-9]{5}$ | Six digits and the first is not 0 |
| Product code | ^[A-Z]{2}[0-9]{4}$ | Two capital letters then four digits |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using pattern**
> 
> - Write down the exact format the field must match.
> - Write a regex for it with ^ at the start and $ at the end and [0-9] for digits.
> - Test it against valid values and tricky invalid ones such as extra digits or other scripts.
> - Add it as pattern on the Field definition.

![A simple pattern being easy to read but less strict a complex pattern being very strict but harder to read](../images/regex-validation/1786054827430-888802495.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Phone numbers and PIN codes are the two most common uses for pattern in Indian apps. Both have short fixed formats that a small regex expresses well.

![pattern used for phone numbers and postal codes two common fixed-format fields](../images/regex-validation/1786054825857-615743750.png)

---

## 5. Examples

### 5.1 A simple example

A loose phone pattern next to a strict one. The loose version is unanchored and uses \d. The strict version is anchored and allows only Indian mobile numbers.

```python
from pydantic import BaseModel, Field, ValidationError

class Loose(BaseModel):
    phone: str = Field(pattern=r"\d{10}")

class Strict(BaseModel):
    phone: str = Field(pattern=r"^[6-9][0-9]{9}$")

for value in ["9876543210", "call 98765432100 now", "९८७६५४३२१०", "1234567890"]:
    results = []
    for model in [Loose, Strict]:
        try:
            model(phone=value)
            results.append("ok")
        except ValidationError:
            results.append("rejected")
    print(repr(value), results)

# '9876543210' ['ok', 'ok']
# 'call 98765432100 now' ['ok', 'rejected']
# '९८७६५४३२१०' ['ok', 'rejected']
# '1234567890' ['ok', 'rejected']
```

### 5.2 A slightly bigger example

A product code field that needs two uppercase letters followed by four digits. Lowercase letters and wrong lengths fail with the error type string_pattern_mismatch. A second snippet shows a look ahead pattern for a password rule which needs the python-re engine.

```python
from pydantic import BaseModel, Field, ValidationError

class Product(BaseModel):
    code: str = Field(pattern=r"^[A-Z]{2}[0-9]{4}$")

for value in ["PN1024", "pn1024", "PN10245", "P1024"]:
    try:
        print(value, "->", Product(code=value).code)
    except ValidationError as exc:
        print(value, "->", exc.errors()[0]["type"])

# PN1024 -> PN1024
# pn1024 -> string_pattern_mismatch
# PN10245 -> string_pattern_mismatch
# P1024 -> string_pattern_mismatch
```

```python
from pydantic import BaseModel, ConfigDict, Field, ValidationError

class Password(BaseModel):
    model_config = ConfigDict(regex_engine="python-re")
    value: str = Field(pattern=r"^(?=.*[0-9]).{8,}$")

print(Password(value="chai2026").value)
try:
    Password(value="chaitime")
except ValidationError as exc:
    print(exc.errors()[0]["type"])

# chai2026
# string_pattern_mismatch
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A logistics company enforced a pattern on tracking number fields across its API matching the exact format of each courier partner. Malformed tracking numbers were caught at the API boundary before they caused a confusing failure deep inside the courier integration.

---

## 6. Code Implementation

A shipping model with anchored patterns for an Indian mobile number and an Indian PIN code.

```python
from fastapi import FastAPI
from pydantic import BaseModel, Field

app = FastAPI()

class ShippingInfo(BaseModel):
    phone: str = Field(pattern=r"^[6-9][0-9]{9}$")
    postal_code: str = Field(pattern=r"^[1-9][0-9]{5}$")

@app.post("/shipping")
def set_shipping(info: ShippingInfo):
    return info
```

---

## 7. Libraries & Ecosystem

- Pydantic runs pattern with the Rust regex crate by default through pydantic-core. It is fast and runs in linear time.
- Python re is available through regex_engine="python-re" when you need look ahead or back references.
- regex101.com lets you test a pattern against sample values before you add it.
- The generated docs show the exact pattern to API consumers.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Catches malformed fixed-format values immediately at validation.
- Documents the exact expected format directly in the generated docs.
- Works consistently for any field with a well defined structure.

### 8.2 Limitations

- A badly written pattern is hard to read and maintain.
- Pattern matching checks format only and not real world correctness.
- Strict patterns reject valid variations such as +91 or spaces in phone numbers unless you clean the value first.
- The default engine does not support look ahead or back references.

### 8.3 Alternatives to consider

To accept +91 98765 43210 and 9876543210 alike clean the value first with a before validator and then apply the strict pattern. The Custom Validators topic shows how. To confirm a PIN code really exists look it up in a custom validator against a PIN code dataset.

---

## 9. Best Practices

- Always anchor patterns with ^ and $.
- Use [0-9] instead of \d when you mean ASCII digits.
- Test every pattern against valid and tricky invalid values before trusting it.
- Keep patterns short and explain any complex one in a docstring or the field description.

---

## 10. Real Company Usage

India Post PIN codes are six digits and the first digit is never 0. A PIN pattern encodes exactly this rule.

Indian mobile numbers under the national numbering plan are ten digits that start with 6 7 8 or 9. Signup and OTP flows commonly check this before sending an SMS.

Inventory systems use pattern to keep SKU or product codes in one consistent format.

---

## 11. Hands-on Project

A working shipping endpoint with anchored patterns. The test sends one valid body and two invalid ones.

```python
from fastapi import FastAPI
from pydantic import BaseModel, Field

app = FastAPI()

class ShippingInfo(BaseModel):
    phone: str = Field(pattern=r"^[6-9][0-9]{9}$")
    postal_code: str = Field(pattern=r"^[1-9][0-9]{5}$")

@app.post("/shipping")
def set_shipping(info: ShippingInfo):
    return info

from fastapi.testclient import TestClient

client = TestClient(app)

cases = [
    {"phone": "9876543210", "postal_code": "411001"},
    {"phone": "98765abcde", "postal_code": "4110001"},
    {"phone": "+919876543210", "postal_code": "011001"},
]
for body in cases:
    response = client.post("/shipping", json=body)
    if response.status_code == 200:
        print(200, response.json())
    else:
        print(response.status_code, [e["loc"][-1] for e in response.json()["detail"]])

# 200 {'phone': '9876543210', 'postal_code': '411001'}
# 422 ['phone', 'postal_code']
# 422 ['phone', 'postal_code']
```

The third case fails on purpose. +919876543210 is a real number written with the country code and 011001 starts with 0. Now try changing the phone pattern to \d{10} without anchors and run again. The +91 number passes because ten digits appear somewhere inside it.

---

## 12. Production Tips & Debugging

- If bad values get through check that the pattern has ^ and $.
- If a pattern raises a regex parse error when the model is defined it probably uses look ahead or back references. Switch to python-re or simplify it.
- If valid data is rejected check real variations such as +91 prefixes and spaces and clean them first.
- Keep a small set of valid and invalid sample values for every non trivial pattern and test them.

> **Common mistake**
> 
> Writing a pattern without ^ and $. Pydantic searches the string so the pattern matches any value that merely contains the format somewhere inside it.

---

## 13. Summary

pattern enforces a fixed string format with a regular expression. Anchor it with ^ and $ and use [0-9] for ASCII digits.

- It fits fields with a clear structure such as mobile numbers PIN codes and product codes.
- The default Rust engine is fast but has no look ahead. Use python-re when you need it.
- The next topic covers Custom Validators for rules a pattern alone cannot express.

