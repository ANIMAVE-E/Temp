# Fields

*AI Engineer › FastAPI › Pydantic* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/fields

A plain type hint on a model field only says what type the value should be. Field from Pydantic lets you attach extra rules and metadata to that same field.

This covers using Field for constraints like minimum and maximum values and for extra metadata like titles and descriptions.

![A price field using Field with gt=0 rejecting zero or negative values](../images/fields/1786053377695-326954322.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a product catalog kept seeing negative prices slip through since a plain float type hint accepts any number negative included. Switching the field to use Field with gt=0 rejected any zero or negative price automatically right at the validation layer with no manual if check anywhere in their endpoint code.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A type hint alone only checks the type. Many fields need additional rules like a minimum value or a maximum length that a bare type cannot express.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Field lets you attach constraints and metadata directly on a model field keeping validation rules next to the field they apply to.

---

## 2. Core Concepts

### 2.1 Numeric constraints

Field supports gt ge lt and le for greater than greater than or equal less than and less than or equal checks on numbers.

### 2.2 String constraints

Field supports min_length and max_length for strings and pattern for matching against a regular expression. In Pydantic v1 this argument was called regex. Pydantic v2 renamed it to pattern.

### 2.3 Metadata for documentation

Field also accepts title description and examples. These show up directly in the generated OpenAPI schema and the docs page. In Pydantic v2 examples is a list such as examples=["Notebook"].

### 2.4 Alias for a different incoming name

Field can set an alias so the JSON key differs from the Python attribute name like sellerId mapping to seller_id. By default the model then accepts only the alias on input. Sending seller_id instead fails as a missing sellerId unless you enable populate by name in the model config.

| Field Argument | Purpose |
|---|---|
| gt / ge / lt / le | Numeric range constraints |
| min_length / max_length | String or list length constraints |
| pattern | Regular expression a string must match |
| default / default_factory | A fixed default or a function that builds one |
| description / examples | Shown in the generated docs |
| alias | A different incoming JSON key name |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using Field**
> 
> - Import Field from pydantic.
> - Assign Field(...) as the value of a model field. Leave out the default to keep the field required or pass default= to make it optional. Older code writes Field(..., gt=0) where the three dots also mean required.
> - Pass constraints and metadata as keyword arguments to Field.
> - Pydantic enforces these rules every time a model is created.

![Field carrying constraints like gt and max_length alongside metadata like title and description](../images/fields/1786053380128-997844575.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

An alias lets the client send a JSON key in one naming style while your Python code keeps using its own attribute name. JavaScript clients usually send camelCase keys while Python code uses snake_case.

![A client sending userName in JSON mapped through Field alias to the Python attribute user_name](../images/fields/1786053381963-879210628.png)

---

## 5. Examples

### 5.1 A simple example

A price field using Field with gt=0 to reject invalid prices.

```python
from pydantic import BaseModel, Field, ValidationError

class Product(BaseModel):
    name: str
    price: float = Field(gt=0)

print(Product(name="Pen", price=10).price)
# 10.0

try:
    Product(name="Pen", price=0)
except ValidationError as e:
    error = e.errors()[0]

print(error["type"], error["msg"])
# greater_than Input should be greater than 0
```

A positive price passes. Zero fails with the error type greater_than and a readable message. You never wrote an if check for it.

### 5.2 A slightly bigger example

A username field using Field with min_length max_length and a pattern restricting allowed characters.

```python
from pydantic import BaseModel, Field, ValidationError

class Signup(BaseModel):
    username: str = Field(min_length=3, max_length=20, pattern=r"^[a-z0-9_]+$")

def check(value):
    try:
        Signup(username=value)
        return "ok"
    except ValidationError as e:
        return e.errors()[0]["type"]

print(check("priya_99"))
# ok
print(check("pk"))
# string_too_short
print(check("Priya Sharma"))
# string_pattern_mismatch
```

Three rules sit on one field. A good username passes. pk is shorter than three characters. Priya Sharma has a capital letter and a space so it fails the pattern which allows only lowercase letters digits and underscores.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A signup API used Field extensively on its registration model setting min_length on passwords a pattern on usernames and description text on every field. The generated docs became self-explanatory for external integrators cutting down support questions about what each field expected since the constraints and their explanations lived directly in the docs instead of a separate document.

---

## 6. Code Implementation

A product model using Field for constraints and documentation metadata. The three dots in Field(...) mark a field as required. Pydantic v2 also lets you leave the default out entirely as Field(min_length=2) and it means the same thing.

```python
from fastapi import FastAPI
from pydantic import BaseModel, Field

app = FastAPI()

class Product(BaseModel):
    name: str = Field(..., min_length=2, max_length=50, description="Product name")
    price: float = Field(..., gt=0, description="Price must be positive")
    stock: int = Field(default=0, ge=0, description="Available stock count")

@app.post("/products")
def create_product(product: Product):
    return product
```

---

## 7. Libraries & Ecosystem

- Pydantic providing Field as the way to attach constraints and metadata.
- The automatically generated docs rendering Field metadata like description and examples directly.
- FastAPI applying the same Field constraints during request body validation.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps validation rules right next to the field they describe easy to read at a glance.
- Feeds directly into the generated docs keeping documentation and validation in sync.
- Covers a wide range of constraints without needing custom validator functions for simple cases.

### 8.2 Limitations

- Field only covers constraints expressible as simple rules not cross-field logic.
- Overusing aliases across many fields can make the model harder to reason about internally.
- Very long Field calls with many arguments can clutter a model definition.

### 8.3 Alternatives to consider

For validation logic that needs custom code a validator function covered in the Custom Validation topic handles cases Field alone cannot.

---

## 9. Best Practices

- Add a description to fields that are not immediately obvious from their name alone.
- Prefer Field constraints over manual if checks whenever the rule is simple enough to express directly.
- Use alias only when the incoming key must differ from your Python attribute name.

---

## 10. Real Company Usage

FastAPI turns every Field description and constraint into the OpenAPI schema. Tools that read that schema such as Swagger UI and client code generators then show the rules to every API consumer without extra documentation.

Payment APIs work in the smallest currency unit such as paise for Razorpay. An amount field declared as int with gt=0 rejects zero negative and fractional amounts before any payment logic runs.

Google's JSON style guide recommends camelCase property names. Python services that talk to such clients use Field alias to accept camelCase keys while keeping snake_case attributes in Python.

---

## 11. Hands-on Project

Here is the product endpoint with an alias added for the seller id. It is tested with a good body a negative price and the wrong key name and then the generated schema is printed. TestClient from fastapi.testclient calls the app directly so you can run the file without starting a server.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel, Field

app = FastAPI()

class Product(BaseModel):
    name: str = Field(min_length=2, max_length=50, description="Product name")
    price: float = Field(gt=0, description="Price must be positive")
    stock: int = Field(default=0, ge=0, description="Available stock count")
    seller_id: int = Field(alias="sellerId", description="Seller sending this product")

@app.post("/products")
def create_product(product: Product):
    return {"name": product.name, "seller_id": product.seller_id, "stock": product.stock}

client = TestClient(app)

ok = client.post("/products", json={"name": "Notebook", "price": 49.5, "sellerId": 7})
print(ok.json())
# {'name': 'Notebook', 'seller_id': 7, 'stock': 0}

bad = client.post("/products", json={"name": "Notebook", "price": -5, "sellerId": 7})
print(bad.status_code, bad.json()["detail"][0]["msg"])
# 422 Input should be greater than 0

snake = client.post("/products", json={"name": "Notebook", "price": 49.5, "seller_id": 7})
print(snake.status_code, snake.json()["detail"][0]["loc"])
# 422 ['body', 'sellerId']

schema = app.openapi()["components"]["schemas"]["Product"]["properties"]
print(schema["price"])
# {'type': 'number', 'exclusiveMinimum': 0.0, 'title': 'Price', 'description': 'Price must be positive'}
```

The good body uses sellerId and is accepted. A negative price fails with the gt message. Sending seller_id fails because by default only the alias is accepted on input. The schema shows that gt=0 became exclusiveMinimum 0 and that the description travels into the docs. Open slash docs to see the same description next to each field.

---

## 12. Production Tips & Debugging

- If a request fails validation unexpectedly check the exact Field constraint named in the error message first.
- Use description on fields liberally since it costs nothing and helps API consumers.
- Keep alias usage documented clearly. Remember that input accepts only the alias by default and that FastAPI responses use the alias too when you return the model itself.

> **Common mistake**
> 
> Writing a manual if check for a constraint that Field could already express directly duplicating logic that belongs in one place.

---

## 13. Summary

Field lets you attach constraints and metadata directly to a model field going beyond what a plain type hint can express.

- Numeric and string constraints cover most common validation needs.
- Metadata like description feeds directly into the generated docs.
- The next topic covers default values in more depth including Field default_factory.

