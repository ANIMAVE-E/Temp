# BaseModel

*AI Engineer › FastAPI › Pydantic* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/basemodel

Every model used so far in this course has been a class inheriting from Pydantic BaseModel. This topic looks directly at what BaseModel itself actually is and does.

BaseModel is the foundation Pydantic gives you for defining structured validated data as a plain Python class.

![A class inheriting BaseModel with typed fields becoming a validated Python object](../images/basemodel/1786053300858-468436309.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A backend team kept writing manual checks for every incoming payload is this a string is that missing is this number actually a number. Once they started defining every shape of data as a BaseModel subclass that entire category of manual checking disappeared. The class definition itself became the validation logic and every part of the codebase that needed that shape of data reused the same class.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without a shared way to define data shapes teams end up validating the same kind of data differently in different places leading to inconsistent bugs and duplicated logic.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> BaseModel gives you one consistent way to define validate and work with structured data reused everywhere from request bodies to settings.

---

## 2. Core Concepts

### 2.1 A BaseModel subclass is a data shape

Every field you declare with its type becomes part of that shape. Pydantic reads these type hints directly.

### 2.2 Instantiating a model

Creating a BaseModel instance runs validation immediately before you get the object back. You can build one from keyword arguments like User(name=...) from a dict with User.model_validate or from a raw JSON string with User.model_validate_json. If any field fails Pydantic raises a ValidationError that lists every problem at once.

### 2.3 Where BaseModel shows up

Request bodies and response models commonly use BaseModel subclasses. Application settings use BaseSettings from the separate pydantic-settings package which builds on the same idea. All three are structured validated data.

### 2.4 Models are plain Python classes underneath

A BaseModel subclass behaves like a normal Python class. You can add methods properties and computed values on top of the declared fields.

| Feature | What It Gives You |
|---|---|
| Type hints as fields | Automatic validation and conversion |
| Default values | Optional fields |
| model_validate and model_validate_json | Build a model from a dict or a JSON string |
| model_dump | Turn a model back into a plain dict |
| Regular methods | Custom logic on top of validated data |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using BaseModel**
> 
> - Define a class inheriting from BaseModel.
> - Declare fields as typed class attributes.
> - Create an instance from raw data like JSON.
> - Pydantic validates and returns a real Python object or raises a clear error.

![Raw JSON going in BaseModel validating it a real Python object coming out](../images/basemodel/1786053305717-662529253.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

BaseModel is not only for request bodies. The same base class defines response models and application settings too.

![BaseModel used for request bodies response models and settings all as the same underlying pattern](../images/basemodel/1786053303869-934890188.png)

---

## 5. Examples

### 5.1 A simple example

A minimal User model with just two fields name and email.

```python
from pydantic import BaseModel, ValidationError

class User(BaseModel):
    name: str
    email: str

a = User(name="Priya", email="priya@example.com")
b = User.model_validate({"name": "Rahul", "email": "rahul@example.com"})
c = User.model_validate_json('{"name": "Anita", "email": "anita@example.com"}')
print(a.name, b.name, c.name)
# Priya Rahul Anita
print(c.model_dump())
# {'name': 'Anita', 'email': 'anita@example.com'}

try:
    User(name="Priya")
except ValidationError as e:
    error = e

print(error.error_count(), error.errors()[0]["type"], error.errors()[0]["loc"])
# 1 missing ('email',)
```

The same User model is built three ways from keyword arguments from a dict and from a JSON string. model_dump turns it back into a plain dict. The last attempt leaves out email so Pydantic raises a ValidationError with one missing error pointing at email.

### 5.2 A slightly bigger example

A Product model with a mix of required fields optional fields and a regular method computing a discounted price.

```python
from pydantic import BaseModel

class Product(BaseModel):
    name: str
    price: float
    discount_percent: float = 0.0
    description: str | None = None

    def discounted_price(self) -> float:
        return round(self.price * (1 - self.discount_percent / 100), 2)

phone = Product(name="Phone", price="15999", discount_percent=12.5)
print(phone.price, phone.discounted_price())
# 15999.0 13999.12
print(phone.model_dump())
# {'name': 'Phone', 'price': 15999.0, 'discount_percent': 12.5, 'description': None}
print(Product(name="Cable", price=299).discounted_price())
# 299.0
```

The price arrives as the string "15999" and is converted to a float. description is optional and defaults to None. The method works on already validated data so it never has to check types itself.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A payments team defined a PaymentRequest BaseModel used in three different places the incoming API request an internal message queue payload and a database write. Because all three reused the exact same class a validation rule added once like requiring a positive amount automatically applied everywhere that model was used with no risk of the three places drifting out of sync.

---

## 6. Code Implementation

A BaseModel subclass with fields a default value and a regular method.

```python
from pydantic import BaseModel

class Product(BaseModel):
    name: str
    price: float
    discount_percent: float = 0.0

    def discounted_price(self) -> float:
        return self.price * (1 - self.discount_percent / 100)

product = Product(name="Notebook", price=100.0, discount_percent=10)
print(product.discounted_price())  # 90.0
```

---

## 7. Libraries & Ecosystem

- Pydantic providing BaseModel as its core building block.
- FastAPI using BaseModel subclasses directly as request and response models.
- pydantic-settings a separate package whose BaseSettings class reads configuration from environment variables with the same validation.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Gives you one consistent reusable way to define and validate structured data.
- Behaves like a normal Python class so you can add methods and logic naturally.
- Integrates directly with FastAPI request and response handling with no extra glue code.

### 8.2 Limitations

- Validation runs at instantiation so expensive checks there can add real overhead.
- Overusing methods on models can blur the line between a data shape and business logic.
- Very large models with many fields can become harder to navigate.

### 8.3 Alternatives to consider

Python dataclasses give you a similar class based shape without validation. They suit internal data that is already trusted. TypedDict only describes the shape of a dict for type checkers and does nothing at runtime. BaseModel is the right choice whenever data comes from outside your code.

---

## 9. Best Practices

- Keep BaseModel subclasses focused on data shape moving heavier logic elsewhere when it grows complex.
- Reuse the same model across request response and internal layers where the shape matches.
- Name models clearly since these names appear directly in the generated API docs.

---

## 10. Real Company Usage

FastAPI itself is built on Pydantic. Every request and response model you write in FastAPI is a BaseModel subclass.

The official OpenAI and Anthropic Python SDKs return their API responses as Pydantic model objects. That is why you can read fields with dot access and call model_dump on a response.

LangChain uses Pydantic models to describe tool inputs and structured output so a BaseModel you write here is reused directly in the AI parts of this course.

---

## 11. Hands-on Project

Here is the Product model used inside an endpoint. The method now rounds to two decimal places because 499 * 0.8 in floating point gives 399.20000000000005. TestClient from fastapi.testclient calls the app directly so you can run the file without starting a server.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Product(BaseModel):
    name: str
    price: float
    discount_percent: float = 0.0

    def discounted_price(self) -> float:
        return round(self.price * (1 - self.discount_percent / 100), 2)

@app.post("/products/price")
def get_price(product: Product):
    return {"final_price": product.discounted_price()}

client = TestClient(app)
print(client.post("/products/price", json={"name": "Bag", "price": 499, "discount_percent": 20}).json())
# {'final_price': 399.2}
print(client.post("/products/price", json={"name": "Bag", "price": 499}).json())
# {'final_price': 499.0}
```

The first request applies the 20 percent discount and returns 399.2. The second leaves out discount_percent so it defaults to 0.0 and the full price comes back.

---

## 12. Production Tips & Debugging

- If a model instantiation fails unexpectedly check field types first that is the most common source of validation errors.
- Keep expensive work out of validators because they run on every instantiation. Regular methods like discounted_price run only when you call them.
- Reuse existing models instead of redefining a near identical shape elsewhere to avoid drift between them.

> **Common mistake**
> 
> Redefining a slightly different version of an existing model instead of reusing it causing two models that were meant to represent the same data to slowly drift apart.

---

## 13. Summary

BaseModel is the foundation every Pydantic model in this course builds on giving you validated structured data as a normal Python class.

- Fields are declared as typed class attributes.
- Instantiating a model validates the data immediately.
- The next topic looks closer at Field for adding extra rules and metadata to individual fields.

