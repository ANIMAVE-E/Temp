# Field Validation

*AI Engineer › FastAPI › Validation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/field-validation

Module 7 shaped what an API sends back. This module turns to what comes in and gathers validation into one place. This first topic looks at field validation as a whole and ties path query header and body values together under one system.

Whether a value comes from the URL path the query string a header or the JSON body FastAPI validates it the same way. The same Pydantic engine runs the same constraint names such as gt min_length and pattern. The following topics then go deep into strings numbers lengths regex and custom validators one by one.

![Path query and body parameters all validated the same consistent way](../images/field-validation/1786054588631-249864185.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A new developer joining a FastAPI team was surprised to learn that Path Query Header and Field all support the same constraints such as gt max_length and pattern no matter where the value comes from. Once that clicked validating a query parameter and validating a body field felt like one skill and not two.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without a consistent validation approach across path query and body teams end up learning and maintaining several different validation styles for what is conceptually the same problem.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> FastAPI validates every kind of input value through the same consistent system making the rules you already know for one apply directly to the others.

---

## 2. Core Concepts

### 2.1 One validation system several sources

Path Query Header Cookie and Field are thin markers. Each one tells FastAPI where to read the value from. After that the value goes through the same Pydantic core with the same constraint rules. Only the source label in the error changes.

### 2.2 Layers of validation

For each value Pydantic first converts and checks the type. Then it applies declared constraints like gt or max_length. Then it runs any after style field_validator from the custom validation topic. If an earlier layer fails the later ones do not run for that value. The short script below shows each layer catching a different input.

```python
from pydantic import BaseModel, Field, ValidationError, field_validator

class Item(BaseModel):
    price: float = Field(gt=0)

    @field_validator("price")
    @classmethod
    def no_more_than_two_decimals(cls, value: float) -> float:
        if round(value, 2) != value:
            raise ValueError("price can have at most two decimals")
        return value

for raw in ["ten", -5, 9.999, "49.5"]:
    try:
        print(raw, "->", Item(price=raw).price)
    except ValidationError as exc:
        print(raw, "->", exc.errors()[0]["type"])

# ten -> float_parsing
# -5 -> greater_than
# 9.999 -> value_error
# 49.5 -> 49.5
```

### 2.3 Consistent error format

Every request validation failure from any source gives the same 422 Unprocessable Content response. Its detail list has one entry per problem with loc type msg and input. The first item of loc names the source such as path query header or body. FastAPI collects errors from all sources before answering so one response can list several problems at once.

### 2.4 Reusability across sources

A rule learned for one source works with the same syntax everywhere. gt=0 on a path id ge=1 on a query count and gt=0 on a body price are written the same way. The Annotated style shown below keeps that rule next to the type.

| Source | Validated Via | loc in the error |
|---|---|---|
| Path parameter | Annotated[int, Path(gt=0)] | path |
| Query parameter | Annotated[int, Query(ge=1)] | query |
| Header | Annotated[str, Header(min_length=3)] | header |
| Body field | Field(gt=0) on a Pydantic model | body |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow validation across sources**
> 
> - A request arrives with values in the path the query string the headers and the body.
> - FastAPI reads each value from its declared source.
> - Each value goes through type checking then declared constraints then any after validator.
> - FastAPI collects every failure and returns one 422 response listing them all.

![Type checking first Field constraints next a custom validator running last the same layered order everywhere](../images/field-validation/1786054590726-393838284.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Wherever an invalid value came from the error response has the same shape. Only the first item of loc changes. A frontend can therefore map every error to the right form field with one piece of code.

![An invalid field producing a 422 response naming the exact field path and the validation message](../images/field-validation/1786054592378-494817394.png)

---

## 5. Examples

### 5.1 A simple example

A single endpoint takes a path parameter a query parameter and a body. It uses the Annotated style that current FastAPI docs recommend. A valid request passes all three checks.

```python
from typing import Annotated
from fastapi import FastAPI, Path, Query
from pydantic import BaseModel, Field
from fastapi.testclient import TestClient

app = FastAPI()

class Item(BaseModel):
    name: str = Field(min_length=2)
    price: float = Field(gt=0)

@app.put("/items/{item_id}")
def update_item(
    item_id: Annotated[int, Path(gt=0)],
    quantity: Annotated[int, Query(ge=1)],
    item: Item,
):
    return {"item_id": item_id, "quantity": quantity, "item": item}

client = TestClient(app)
response = client.put("/items/5?quantity=2", json={"name": "Pen", "price": 10})
print(response.status_code, response.json())

# 200 {'item_id': 5, 'quantity': 2, 'item': {'name': 'Pen', 'price': 10.0}}
```

### 5.2 A slightly bigger example

Now send one bad path value and then one bad body value. Compare the two errors. The type and msg are identical. Only loc differs.

```python
from typing import Annotated
from fastapi import FastAPI, Path, Query
from pydantic import BaseModel, Field
from fastapi.testclient import TestClient

app = FastAPI()

class Item(BaseModel):
    name: str = Field(min_length=2)
    price: float = Field(gt=0)

@app.put("/items/{item_id}")
def update_item(
    item_id: Annotated[int, Path(gt=0)],
    quantity: Annotated[int, Query(ge=1)],
    item: Item,
):
    return {"item_id": item_id, "quantity": quantity, "item": item}

client = TestClient(app)

bad_path = client.put("/items/0?quantity=2", json={"name": "Pen", "price": 10})
bad_body = client.put("/items/5?quantity=2", json={"name": "Pen", "price": -1})

for response in [bad_path, bad_body]:
    error = response.json()["detail"][0]
    print(response.status_code, error["loc"], error["type"], error["msg"])

# 422 ['path', 'item_id'] greater_than Input should be greater than 0
# 422 ['body', 'price'] greater_than Input should be greater than 0
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A platform team wrote one internal guide for new engineers that said validation is the same system everywhere in FastAPI. Their frontend also used a single helper that read loc from any 422 error and highlighted the matching form field. New engineers stopped treating query validation and body validation as separate topics.

---

## 6. Code Implementation

One endpoint validating a path parameter a query parameter a header and a body with the same constraint style. FastAPI maps the x_store_id argument to the X-Store-Id header by turning underscores into hyphens.

```python
from typing import Annotated
from fastapi import FastAPI, Header, Path, Query
from pydantic import BaseModel, Field

app = FastAPI()

class Item(BaseModel):
    name: str = Field(min_length=2, max_length=50)
    price: float = Field(gt=0)

@app.put("/items/{item_id}")
def update_item(
    item_id: Annotated[int, Path(gt=0)],
    quantity: Annotated[int, Query(ge=1, le=100)],
    item: Item,
    x_store_id: Annotated[str, Header(min_length=3)],
):
    return {"item_id": item_id, "quantity": quantity, "store": x_store_id, "item": item}
```

---

## 7. Libraries & Ecosystem

- Pydantic is the shared validation engine behind every source of input.
- FastAPI wires Path Query Header Cookie and Body into that same system.
- The generated OpenAPI docs at /docs show every constraint for every source in one place.
- RequestValidationError in fastapi.exceptions is the exception FastAPI raises before it builds the 422 response.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- One mental model covers validation everywhere in a FastAPI application.
- Errors from any source follow the same predictable structured format.
- Skills learned validating one kind of input transfer directly to the others.

### 8.2 Limitations

- A rule spanning two sources such as a path id and a body field together still needs code inside the endpoint or a dependency.
- The default error format is built for machines and looks verbose to a person.
- Newcomers take a little time to learn the order of type check then constraints then custom validators.

### 8.3 Alternatives to consider

You keep the same validation system but you can change how errors look. Register a handler with @app.exception_handler(RequestValidationError) to turn the default 422 detail list into your own error format such as one message per field. Do this only when clients need a different shape because it changes your API contract.

---

## 9. Best Practices

- Treat path query header and body validation as one system and apply the same care to each.
- Read a 422 error literally. loc tells you the source and field and msg tells you what went wrong.
- Prefer the Annotated style for parameters so the type and its rules sit together.
- Use the coming topics on string number length and regex validation as building blocks inside this one system.

---

## 10. Real Company Usage

The official FastAPI documentation teaches Path Query Header and Body validation with the same Annotated pattern and the same constraint names.

OpenAPI docs that FastAPI generates show minimum maximum minLength and pattern for every parameter. Client generators such as openapi-generator read these to build typed clients.

Frontends that talk to FastAPI often map loc from 422 errors straight to form fields so users see the error next to the box they typed in.

---

## 11. Hands-on Project

This project validates all four sources and then sends one request where every source has a problem. FastAPI reports all four errors in one response.

```python
from typing import Annotated
from fastapi import FastAPI, Header, Path, Query
from pydantic import BaseModel, Field

app = FastAPI()

class Item(BaseModel):
    name: str = Field(min_length=2, max_length=50)
    price: float = Field(gt=0)

@app.put("/items/{item_id}")
def update_item(
    item_id: Annotated[int, Path(gt=0)],
    quantity: Annotated[int, Query(ge=1, le=100)],
    item: Item,
    x_store_id: Annotated[str, Header(min_length=3)],
):
    return {"item_id": item_id, "quantity": quantity, "store": x_store_id, "item": item}

from fastapi.testclient import TestClient

client = TestClient(app)

good = client.put(
    "/items/5",
    params={"quantity": 2},
    json={"name": "Pen", "price": 10},
    headers={"X-Store-Id": "BLR01"},
)
print(good.status_code, good.json())

bad = client.put(
    "/items/0",
    params={"quantity": 0},
    json={"name": "P", "price": 10},
    headers={"X-Store-Id": "B1"},
)
print(bad.status_code)
for error in bad.json()["detail"]:
    print(error["loc"], error["msg"])

# 200 {'item_id': 5, 'quantity': 2, 'store': 'BLR01', 'item': {'name': 'Pen', 'price': 10.0}}
# 422
# ['path', 'item_id'] Input should be greater than 0
# ['query', 'quantity'] Input should be greater than or equal to 1
# ['header', 'x-store-id'] String should have at least 3 characters
# ['body', 'name'] String should have at least 2 characters
```

Notice that the 422 response lists the path the query the header and the body problem together. Now try sending item_id as abc. The path error changes to int_parsing because the type check failed before gt=0 was even tried.

---

## 12. Production Tips & Debugging

- When debugging a 422 read loc first. It tells you whether the problem is in the path query header or body.
- Log the detail list for 422 responses during development but avoid logging full input values that may hold personal data.
- Keep constraint styles the same across the codebase so every parameter reads the same way.
- Remember that a response model validation failure is a 500 error and not a 422. It means the server sent bad data and not the client.

> **Common mistake**
> 
> Treating query parameter validation and body validation as separate systems to learn. They share the same engine and the same constraint names.

---

## 13. Summary

Field validation in FastAPI is one system across path query header and body values.

- Type checking then declared constraints then after validators run in the same order everywhere.
- Every request validation failure produces the same structured 422 response with loc naming the source.
- The next topic goes deeper into String Validation.

