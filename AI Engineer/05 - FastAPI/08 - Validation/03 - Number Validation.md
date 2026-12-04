# Number Validation

*AI Engineer › FastAPI › Validation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/number-validation

Numbers need their own validation rules. This topic covers range constraints step constraints and two edge cases that only floats have. It also shows when Decimal is a better type than float.

Getting numeric validation right matters most for prices quantities percentages and anything that feeds into a calculation. A negative quantity or a price of infinity can break billing in ways that are hard to trace later.

![A price field with gt=0 and multiple_of=0.01 only valid currency amounts accepted](../images/number-validation/1786054688564-768232088.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a pricing endpoint noticed that a price like 9.999 was slipping through. That is not a valid amount in rupees which has only two decimal places. Adding multiple_of=0.01 rejected it. Later they moved the field to Decimal with decimal_places=2 so the money value is stored exactly and not as an approximate float.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Numeric fields often have real world rules beyond the type. A valid range. A step size. No special values like infinity. A plain float or int type check catches none of these.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Field constraints for numbers cover range step size and floating point edge cases catching invalid values a plain type check alone would miss.

---

## 2. Core Concepts

### 2.1 Range constraints

gt and ge mean greater than and greater than or equal. lt and le mean less than and less than or equal. gt=0 rejects zero while ge=0 allows it. So a price uses gt=0 and a stock count uses ge=0.

### 2.2 multiple_of for step values

multiple_of restricts a number to fixed steps. discount_percent with multiple_of=5 allows 0 5 10 and so on. On floats Pydantic allows for tiny rounding error so 9.99 passes multiple_of=0.01 even though 9.99 cannot be stored exactly as a float.

### 2.3 allow_inf_nan

A float can hold inf and nan. Pydantic accepts them by default and also accepts the strings "inf" and "nan". gt=0 does not stop inf because infinity is greater than zero. allow_inf_nan=False rejects both with the error type finite_number.

### 2.4 Combining constraints

Several numeric constraints can sit on one field. A discount can have ge=0 and le=100 and multiple_of=5 together. Each failing rule gives its own error type. In lax mode Pydantic also converts "42" to 42 and 10.0 to 10 but rejects 10.5 for an int. Pass strict=True if strings should not count as numbers.

| Constraint | Purpose | Error type |
|---|---|---|
| gt / ge / lt / le | Bounds the valid range | greater_than and similar |
| multiple_of | Restricts to fixed steps | multiple_of |
| allow_inf_nan=False | Rejects inf and nan on floats | finite_number |
| max_digits / decimal_places | Limits digits on a Decimal | decimal_max_digits and decimal_max_places |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow validating a numeric field**
> 
> - Pick the type. Use int for counts. Use Decimal for money. Use float for measurements.
> - Add gt ge lt or le for the valid range.
> - Add multiple_of if the value must land on fixed steps.
> - Add allow_inf_nan=False on floats and max_digits with decimal_places on Decimals.

![Infinity or NaN sent allow_inf_nan=False rejecting it as invalid](../images/number-validation/1786054692745-830394733.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Range constraints and step constraints solve different problems and often sit on the same field. A range says how big or small. A step says which values in between are allowed.

![Numeric constraints range constraints like gt and le step constraints like multiple_of](../images/number-validation/1786054690912-966142193.png)

---

## 5. Examples

### 5.1 A simple example

An age field using ge=0 and le=150 to keep it in a realistic range. Notice that "42" is converted to 42 while 30.5 is rejected for an int field.

```python
from pydantic import BaseModel, Field, ValidationError

class Person(BaseModel):
    age: int = Field(ge=0, le=150)

for value in [29, -1, 200, "42", 30.5]:
    try:
        print(repr(value), "->", Person(age=value).age)
    except ValidationError as exc:
        print(repr(value), "->", exc.errors()[0]["msg"])

# 29 -> 29
# -1 -> Input should be greater than or equal to 0
# 200 -> Input should be less than or equal to 150
# '42' -> 42
# 30.5 -> Input should be a valid integer, got a number with a fractional part
```

### 5.2 A slightly bigger example

A price checked two ways. The float version uses gt=0 and multiple_of=0.01. The Decimal version uses gt=0 with max_digits and decimal_places. Both reject 9.999 and 0. The Decimal keeps 9.99 exactly.

```python
from decimal import Decimal
from pydantic import BaseModel, Field, ValidationError

class FloatPrice(BaseModel):
    price: float = Field(gt=0, multiple_of=0.01)

class DecimalPrice(BaseModel):
    price: Decimal = Field(gt=0, max_digits=10, decimal_places=2)

for value in ["9.99", "9.999", "0"]:
    for model in [FloatPrice, DecimalPrice]:
        try:
            print(model.__name__, value, "->", repr(model(price=value).price))
        except ValidationError as exc:
            print(model.__name__, value, "->", exc.errors()[0]["type"])

# FloatPrice 9.99 -> 9.99
# DecimalPrice 9.99 -> Decimal('9.99')
# FloatPrice 9.999 -> multiple_of
# DecimalPrice 9.999 -> decimal_max_places
# FloatPrice 0 -> greater_than
# DecimalPrice 0 -> greater_than
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A food delivery app only supported discount tiers in steps of 5 percent. The coupon API used ge=0 and le=100 and multiple_of=5 on discount_percent. A buggy admin screen that sent 7 percent got a clear 422 at the API boundary instead of a wrong bill later in the pricing service.

---

## 6. Code Implementation

A pricing model with a Decimal price a float weight and an int discount. Each type gets the constraints that make sense for it.

```python
from decimal import Decimal
from fastapi import FastAPI
from pydantic import BaseModel, Field

app = FastAPI()

class Pricing(BaseModel):
    price: Decimal = Field(gt=0, max_digits=10, decimal_places=2)
    weight_kg: float = Field(gt=0, le=1000, allow_inf_nan=False)
    discount_percent: int = Field(default=0, ge=0, le=100, multiple_of=5)

@app.post("/pricing")
def set_pricing(data: Pricing):
    return data
```

---

## 7. Libraries & Ecosystem

- Pydantic provides gt ge lt le multiple_of allow_inf_nan max_digits and decimal_places.
- Python decimal.Decimal stores money exactly. FastAPI returns it as a JSON string like "499.99" so no precision is lost on the way out.
- The generated docs show minimum maximum exclusiveMinimum and multipleOf to API consumers.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Catches invalid numeric values like negative prices or malformed step values automatically.
- Prevents floating point edge cases like infinity and NaN from silently entering the system.
- Documents the exact valid numeric range and steps directly in the generated docs.

### 8.2 Limitations

- multiple_of on floats relies on a small tolerance because floats cannot store most decimals exactly.
- Ranges that are too strict reject valid edge cases such as an age of 0 for a newborn.
- Single field constraints cannot express rules between two fields such as min_price below max_price. That needs a model_validator.

### 8.3 Alternatives to consider

For money use Decimal or store whole paise as an int. Payment gateways such as Razorpay and Stripe take amounts in the smallest currency unit as integers for exactly this reason. 499 rupees is sent as 49900 paise.

---

## 9. Best Practices

- Set a realistic range on every numeric field that comes from client input.
- Use multiple_of for values that only make sense in fixed steps like discount tiers.
- Use Decimal or integer paise for money and never a plain float.
- Add allow_inf_nan=False to float fields where infinity or nan make no sense.

---

## 10. Real Company Usage

Razorpay and Stripe APIs take amounts as integers in the smallest currency unit such as paise. This avoids float rounding entirely.

E-commerce APIs bound quantity fields with ge=1 and a sensible le so a typo of 10000 items does not go through.

Financial systems pair range checks with Decimal so totals add up to the exact paise.

---

## 11. Hands-on Project

A working pricing endpoint. The test sends one valid body and three broken ones and prints the error types. The last line checks infinity directly on the model.

```python
from decimal import Decimal
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel, Field, ValidationError

app = FastAPI()

class Pricing(BaseModel):
    price: Decimal = Field(gt=0, max_digits=10, decimal_places=2)
    weight_kg: float = Field(gt=0, le=1000, allow_inf_nan=False)
    discount_percent: int = Field(default=0, ge=0, le=100, multiple_of=5)

@app.post("/pricing")
def set_pricing(data: Pricing):
    return data

client = TestClient(app)

cases = [
    {"price": 499.99, "weight_kg": 1.25, "discount_percent": 10},
    {"price": 9.999, "weight_kg": 1.25},
    {"price": 499, "weight_kg": 2, "discount_percent": 7},
    {"price": -1, "weight_kg": 0},
]
for body in cases:
    response = client.post("/pricing", json=body)
    if response.status_code == 200:
        print(200, response.json())
    else:
        print(response.status_code, [(e["loc"][-1], e["type"]) for e in response.json()["detail"]])

try:
    Pricing(price=499, weight_kg=float("inf"))
except ValidationError as exc:
    print("inf ->", exc.errors()[0]["type"])

# 200 {'price': '499.99', 'weight_kg': 1.25, 'discount_percent': 10}
# 422 [('price', 'decimal_max_places')]
# 422 [('discount_percent', 'multiple_of')]
# 422 [('price', 'greater_than'), ('weight_kg', 'greater_than')]
# inf -> finite_number
```

Look at the fourth case. Both fields fail and both errors come back in one response. Then remove allow_inf_nan=False and run again. The last line now succeeds with weight_kg set to inf because inf is greater than zero.

---

## 12. Production Tips & Debugging

- If a valid looking float is rejected by multiple_of check for precision trouble and move the field to Decimal.
- Python json accepts Infinity and NaN even though they are not valid JSON. Set allow_inf_nan=False on floats and test what your API does with such a body.
- If "10" is accepted where you expected a type error remember lax mode and use strict=True where needed.
- Prefer Decimal or integer paise for money if rounding ever shows up in totals.

> **Common mistake**
> 
> Using a plain float for money with no step or precision rule. Values like 9.999 slip through and small rounding errors add up across many orders.

---

## 13. Summary

Numeric validation combines range constraints step constraints and float edge case handling. For money Decimal is the safer type.

- gt ge lt and le bound the range. multiple_of fixes the step.
- allow_inf_nan=False guards floats and max_digits with decimal_places guard Decimals.
- The next topic covers Length Validation for strings and collections.

