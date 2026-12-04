# Include Fields

*AI Engineer › FastAPI › Response Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/include-fields

response_model gives one fixed shape per endpoint. Sometimes you want the same model just trimmed down to fewer fields for one specific endpoint.

response_model_include lets you list exactly which fields of an existing model should be sent without defining a whole new model just for that.

![A full model with many fields response_model_include trimming it to only the listed fields](../images/include-fields/1786054097664-358548259.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team had a Product model with a dozen fields but their search results endpoint only needed to show three of them name price and thumbnail. Rather than creating a whole separate ProductSummary model just for that one case they used response_model_include with exactly those three field names keeping the code simple for a small trimming need.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Creating a brand new model for every minor variation in output fields adds real maintenance overhead especially when the difference is just a smaller subset of an existing shape.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> response_model_include lets you reuse an existing model while limiting output to a specific subset of its fields for one particular endpoint.

---

## 2. Core Concepts

### 2.1 Passing a set of field names

response_model_include takes a set of the exact field names from the model that should appear in the output. If you pass a list or tuple FastAPI converts it to a set for you. A name that does not exist in the model is ignored without any error.

### 2.2 Reusing one model several trimmed views

The same underlying model can back several endpoints each with its own response_model_include set for a different subset.

### 2.3 Include versus a separate model

response_model_include fits a smaller subset of the same shape. A truly different shape still deserves its own dedicated model.

### 2.4 This is still filtering not renaming

response_model_include only decides which fields appear it does not rename or restructure them that still needs a separate model.

Nested models and lists need a slightly different form. For a nested model you pass a dict such as {"name": True, "owner": {"city"}} to keep only some fields of the inner model. For a list response such as response_model=list[Product] the set refers to list positions not field names. A plain {"name", "price"} on a list returns an empty list. Use {"__all__": {"name", "price"}} to apply the field set to every item.

| Need | Approach |
|---|---|
| Same fields fewer of them | response_model_include |
| different structure or names | A separate response model |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using response_model_include**
> 
> - Identify which fields of an existing model this one endpoint needs.
> - Pass those field names as a set to response_model_include.
> - Keep response_model pointed at the original full model.
> - FastAPI sends back only the listed subset for that endpoint.

![One shared model a summary endpoint showing few fields a detail endpoint showing all fields](../images/include-fields/1786054099715-679447745.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The decision comes down to whether the difference is just fewer fields or an actually different shape.

![A genuinely different shape needing a separate response model fewer fields of the same shape needing response_model_include](../images/include-fields/1786054101390-541753350.png)

---

## 5. Examples

### 5.1 A simple example

A search results endpoint using response_model_include to show only name price and thumbnail from a full Product model.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Product(BaseModel):
    id: int
    name: str
    price: float
    thumbnail: str
    description: str
    stock: int

catalog = [
    Product(id=1, name="Kurta", price=899, thumbnail="/img/1.jpg", description="Cotton kurta", stock=40),
    Product(id=2, name="Saree", price=2499, thumbnail="/img/2.jpg", description="Silk saree", stock=12),
]

@app.get("/search", response_model=list[Product], response_model_include={"__all__": {"name", "price", "thumbnail"}})
def search(q: str = ""):
    return [p for p in catalog if q.lower() in p.name.lower()]

client = TestClient(app)
print(client.get("/search").json())
```

Output

```text
[{'name': 'Kurta', 'price': 899.0, 'thumbnail': '/img/1.jpg'}, {'name': 'Saree', 'price': 2499.0, 'thumbnail': '/img/2.jpg'}]
```

Because the endpoint returns a list the field set sits inside __all__. Writing response_model_include={"name", "price", "thumbnail"} here would return an empty list. TestClient from fastapi.testclient calls the app in process without starting a server so you can see the response at once. The Testing module covers it fully.

### 5.2 A slightly bigger example

Two endpoints a list view and a detail view both backed by the same User model each with its own response_model_include set.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class User(BaseModel):
    id: int
    name: str
    email: str
    city: str
    phone: str

users = [
    User(id=1, name="Ananya", email="ananya@example.com", city="Pune", phone="9800000001"),
    User(id=2, name="Vikram", email="vikram@example.com", city="Indore", phone="9800000002"),
]

@app.get("/users", response_model=list[User], response_model_include={"__all__": {"id", "name"}})
def list_users():
    return users

@app.get("/users/{user_id}", response_model=User, response_model_include={"id", "name", "email", "city"})
def get_user(user_id: int):
    return users[user_id - 1]

client = TestClient(app)
print(client.get("/users").json())
print(client.get("/users/2").json())
```

Output

```text
[{'id': 1, 'name': 'Ananya'}, {'id': 2, 'name': 'Vikram'}]
{'id': 2, 'name': 'Vikram', 'email': 'vikram@example.com', 'city': 'Indore'}
```

One User model backs both views. The list keeps only id and name for a light payload while the detail view adds email and city. phone is in neither set so it never leaves the server from these two endpoints.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A marketplace platform used response_model_include on its listing search endpoint showing only the handful of fields their search results grid displayed while the full listing detail page endpoint used the complete model with every field included. Both endpoints stayed backed by one shared Listing model avoiding duplicate model definitions.

---

## 6. Code Implementation

Two endpoints reusing one Product model one trimmed with response_model_include.

```python
from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI()

class Product(BaseModel):
    id: int
    name: str
    price: float
    description: str
    stock: int

products = {1: Product(id=1, name="Notebook", price=5.0, description="A ruled notebook", stock=100)}

@app.get("/products/{product_id}/summary", response_model=Product, response_model_include={"name", "price"})
def get_summary(product_id: int):
    return products[product_id]

@app.get("/products/{product_id}", response_model=Product)
def get_full(product_id: int):
    return products[product_id]
```

---

## 7. Libraries & Ecosystem

- FastAPI providing response_model_include as a path operation option.
- Pydantic applying the field filtering under the hood.
- The automatically generated docs which still show the complete model schema for an endpoint even when response_model_include trims the actual response.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Avoids creating a near duplicate model just to trim a few fields.
- Keeps one shared model as the single source of truth for the full shape.
- Quick to adjust a small set change instead of editing a separate model class.

### 8.2 Limitations

- Field names must match exactly a typo silently just gets ignored rather than erroring.
- Cannot rename fields or restructure the output only select a subset.
- Overusing include across many endpoints can make it harder to see from a glance what each endpoint returns without checking the code.
- The OpenAPI schema and /docs still describe every field of the full model so clients reading the docs expect fields that never arrive.

### 8.3 Alternatives to consider

The FastAPI documentation itself recommends separate response models over response_model_include and response_model_exclude because only a real model gives the docs and client generators the correct shape. When several endpoints reuse the same trimmed subset or when the API is public a small dedicated model such as ProductSummary is the clearer choice. Inheritance keeps the duplication low since ProductSummary can be the base class and Product can extend it.

---

## 9. Best Practices

- Use response_model_include for small one-off trims not as a general substitute for dedicated models.
- Double check field names carefully since a typo does not raise an error.
- Document why a specific endpoint trims its output if it is not obvious from context.

---

## 10. Real Company Usage

Search and listing endpoints commonly trim a full model down to just the fields shown in a results grid.

Mobile-facing API variants sometimes use response_model_include to reduce payload size for slower connections.

Internal dashboards frequently reuse a full backend model with a trimmed subset for specific summary views.

---

## 11. Hands-on Project

Here is a working example showing a trimmed summary endpoint alongside a full detail endpoint.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Product(BaseModel):
    id: int
    name: str
    price: float
    description: str
    stock: int

products = {1: Product(id=1, name="Notebook", price=5.0, description="A ruled notebook", stock=100)}

@app.get("/products/{product_id}/summary", response_model=Product, response_model_include={"name", "price"})
def get_summary(product_id: int):
    return products[product_id]

@app.get("/products/{product_id}/typo", response_model=Product, response_model_include={"name", "prce"})
def get_typo(product_id: int):
    return products[product_id]

@app.get("/products/{product_id}", response_model=Product)
def get_full(product_id: int):
    return products[product_id]

client = TestClient(app)
print(client.get("/products/1/summary").json())
print(client.get("/products/1/typo").json())
print(client.get("/products/1").json())

schema = app.openapi()
summary_ref = schema["paths"]["/products/{product_id}/summary"]["get"]["responses"]["200"]["content"]["application/json"]["schema"]
print(summary_ref)
```

Output

```text
{'name': 'Notebook', 'price': 5.0}
{'name': 'Notebook'}
{'id': 1, 'name': 'Notebook', 'price': 5.0, 'description': 'A ruled notebook', 'stock': 100}
{'$ref': '#/components/schemas/Product'}
```

The summary call keeps only name and price. The typo endpoint asked for prce and quietly lost the price field with no error at all. The full endpoint returns everything from the same data. The last line shows the summary endpoint still documents the full Product schema which is why the FastAPI docs recommend a separate model for anything public.

---

## 12. Production Tips & Debugging

- If an included field never appears check for a typo against the actual model field name.
- Keep the include set close to the endpoint definition so the trimmed shape stays easy to spot.
- Prefer a dedicated model once the same include set gets copy-pasted across several endpoints.

> **Common mistake**
> 
> Misspelling a field name in response_model_include expecting an error but instead silently getting a response missing that field with no warning at all.

---

## 13. Summary

response_model_include trims an existing model down to a specific subset of fields for one endpoint without needing a whole new model.

- It fits small trims of an existing shape not structural differences.
- One shared model can back several endpoints each with its own include set.
- The next topic covers Exclude Fields the complementary approach of removing fields instead of listing them.

