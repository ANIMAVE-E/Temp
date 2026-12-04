# Validation Errors

*AI Engineer › FastAPI › Exception Handling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/validation-errors-2

FastAPI already returns a 422 automatically whenever Pydantic validation fails on a request. This topic covers customising that default response. Its shape is precise but verbose and it is not always what a frontend wants to display.

RequestValidationError is the exception FastAPI raises internally when request data fails validation. You register your own handler for it with the same app.exception_handler decorator from the previous topic.

![An invalid request body triggering RequestValidationError either the default 422 or a customized shape](../images/validation-errors-2/1786055455749-338162418.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A frontend team found the default 422 error shape too complex to work with directly. It is a list of objects with type loc msg and input fields for every invalid field. Registering a custom RequestValidationError handler that flattened this into a simple field to message dictionary made their form error code much simpler. Nothing the form needed was lost.

### 1.2 The business problem

> 💡 **The business problem**
> 
> The default validation error shape is precise and complete but that same completeness can make it awkward for a frontend to consume directly without extra parsing logic.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A custom handler for RequestValidationError lets you reshape the default 422 response into whatever format fits your API consumers best.

---

## 2. Core Concepts

### 2.1 The default validation error shape

The default 422 body has one key called detail. It holds a list with one entry per problem. Each entry has type (a machine readable code such as missing or float_parsing) loc (where the problem is such as body then price) msg (a human readable message) and input (the value that was sent). Some entries also carry ctx with extra details like the minimum length.

### 2.2 RequestValidationError

FastAPI raises RequestValidationError when Pydantic validation fails on path query header cookie or body data. Its errors() method returns the same list you see under detail. You can catch it with a handler just like any other exception.

### 2.3 Overriding with a custom handler

Registering a handler for RequestValidationError replaces the built in one for every endpoint. Inside it you read exc.errors() and return any JSONResponse you like. Keep the status code at 422 unless your API contract says otherwise.

### 2.4 Balancing simplicity and detail

A simplified shape is easier to consume but can lose detail. A dictionary with one message per field drops the second error when a field has two problems. Keeping a list of messages per field avoids that loss.

| Approach | Tradeoff |
|---|---|
| Default shape | Very precise but verbose for a frontend to parse and it echoes the input value back |
| Custom field to message map | Easy to show under form inputs but only one message per field |
| Custom field to list map | Still simple and keeps every error |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow customising validation errors**
> 
> - Decide whether the default 422 shape fits your API consumers.
> - If not register a handler for RequestValidationError.
> - Read exc.errors() to get the original structured details.
> - Build a field name from loc and collect the msg and type values.
> - Return a JSONResponse with status 422 and your new shape.

![The default 422 body a list of field errors verbose but very precise](../images/validation-errors-2/1786055457832-276801753.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A custom handler sits between the default verbose format and the shape the frontend consuming these errors expects.

![The default verbose format transformed by a custom handler into a simpler shape for frontend use](../images/validation-errors-2/1786055459437-577384176.png)

---

## 5. Examples

### 5.1 A simple example

First look at what FastAPI returns by default. This request misses name and sends text for price.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Item(BaseModel):
    name: str
    price: float

@app.post("/items")
def create_item(item: Item):
    return item

client = TestClient(app)
r = client.post("/items", json={"price": "not-a-number"})
print(r.status_code)
print(r.json())
```

```text
422
{'detail': [{'type': 'missing', 'loc': ['body', 'name'], 'msg': 'Field required', 'input': {'price': 'not-a-number'}}, {'type': 'float_parsing', 'loc': ['body', 'price'], 'msg': 'Input should be a valid number, unable to parse string as a number', 'input': 'not-a-number'}]}
```

Notice the input field. It sends back whatever the client sent. For a password field that means the rejected password is echoed in the response body.

### 5.2 A slightly bigger example

A custom handler builds a dotted field name from loc so nested fields like address.pincode stay clear. It also keeps a list of messages per field so no error is lost. The location prefix such as body or query is dropped because the frontend does not need it.

```python
from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from fastapi.testclient import TestClient
from pydantic import BaseModel, Field

app = FastAPI()

class Address(BaseModel):
    city: str
    pincode: str = Field(pattern=r"^\d{6}$")

class Signup(BaseModel):
    name: str = Field(min_length=2)
    age: int = Field(ge=18)
    address: Address

@app.exception_handler(RequestValidationError)
async def validation_exception_handler(request: Request, exc: RequestValidationError):
    errors = {}
    for err in exc.errors():
        parts = [str(p) for p in err["loc"] if p not in ("body", "query", "path", "header", "cookie")]
        field = ".".join(parts) or "body"
        errors.setdefault(field, []).append(err["msg"])
    return JSONResponse(status_code=422, content={"errors": errors})

@app.post("/signup")
def signup(data: Signup):
    return {"status": "ok"}

client = TestClient(app)
payload = {"name": "A", "age": 15, "address": {"city": "Indore", "pincode": "45200"}}
print(client.post("/signup", json=payload).json())
```

```text
{'errors': {'name': ['String should have at least 2 characters'], 'age': ['Input should be greater than or equal to 18'], 'address.pincode': ["String should match pattern '^\\d{6}$'"]}}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Form heavy applications often key validation errors by the same dotted path their form library uses for nested inputs such as address.pincode. The form can then show each error directly under the matching input without any extra mapping code on the frontend.

---

## 6. Code Implementation

A custom handler that turns the default list into a simple field to message dictionary.

```python
from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from pydantic import BaseModel

app = FastAPI()

class Item(BaseModel):
    name: str
    price: float

@app.exception_handler(RequestValidationError)
async def validation_exception_handler(request: Request, exc: RequestValidationError):
    simplified = {}
    for err in exc.errors():
        field = err["loc"][-1]
        simplified[field] = err["msg"]
    return JSONResponse(status_code=422, content={"errors": simplified})

@app.post("/items")
def create_item(item: Item):
    return item

# {"name": "x", "price": "not-a-number"} now returns:
# {"errors": {"price": "Input should be a valid number, unable to parse string as a number"}}
```

---

## 7. Libraries & Ecosystem

- FastAPI providing RequestValidationError and the default 422 handler you can override. The default handler is also importable as request_validation_exception_handler from fastapi.exception_handlers if you only want to log and then reuse it.
- Pydantic generating the structured error details that exc.errors() exposes.
- Frontend form libraries that consume a field keyed error shape directly.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets the error response shape match what your specific API consumers need.
- Can noticeably simplify frontend error handling code.
- Still built on the same detailed information the default handler already computed.

### 8.2 Limitations

- A field to single message map loses detail when one field has two errors.
- Changes here affect validation errors on every endpoint since the handler is global.
- Consumers relying on the original default shape need updating if you change the format later.
- The generated OpenAPI docs still describe the default 422 schema unless you document your own shape.

### 8.3 Alternatives to consider

If the default shape already fits your consumers well leaving it as is avoids unnecessary custom code and keeps behavior standard.

---

## 9. Best Practices

- Only customise the validation error shape when the default causes real friction for your consumers.
- Keep the type code from each error since it lets clients react without parsing English messages.
- Do not send the input value back for sensitive fields. The default response echoes it and that includes passwords.
- Document the custom error shape clearly since it differs from standard FastAPI behaviour.

---

## 10. Real Company Usage

FastAPI documentation has a section on overriding the request validation exception handler. It shows both returning plain text and reusing the default handler after logging.

Public APIs often keep the default shape unchanged since it is standard FastAPI behaviour that client developers already expect.

Internal tools and form heavy apps often switch to a field keyed shape to speed up their own frontend work.

---

## 11. Hands-on Project

Here is a complete handler that keeps every error per field with its type code. It also covers query parameters and a broken JSON body. TestClient sends three bad requests and prints the results.

```python
from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from fastapi.testclient import TestClient
from pydantic import BaseModel, Field

app = FastAPI()

class Item(BaseModel):
    name: str = Field(min_length=1)
    price: float = Field(gt=0)
    tags: list[str] = []

LOCATIONS = ("body", "query", "path", "header", "cookie")

@app.exception_handler(RequestValidationError)
async def validation_exception_handler(request: Request, exc: RequestValidationError):
    errors = {}
    for err in exc.errors():
        if err["type"] == "json_invalid":
            field = "body"
        else:
            field = ".".join(str(p) for p in err["loc"] if p not in LOCATIONS) or "body"
        errors.setdefault(field, []).append({"type": err["type"], "message": err["msg"]})
    return JSONResponse(status_code=422, content={"detail": "Validation failed", "errors": errors})

@app.post("/items")
def create_item(item: Item, limit: int = 10):
    return item

client = TestClient(app)
print(client.post("/items", json={"name": "", "price": -5, "tags": ["new", 7]}).json())
print(client.post("/items?limit=ten", json={"name": "pen", "price": 20}).json())
print(client.post("/items", content="not json", headers={"content-type": "application/json"}).json())
```

A broken JSON body produces a json_invalid error whose loc is body followed by a character position. The handler maps that case to body so the client sees a sensible key. Running the file prints this output.

```text
{'detail': 'Validation failed', 'errors': {'name': [{'type': 'string_too_short', 'message': 'String should have at least 1 character'}], 'price': [{'type': 'greater_than', 'message': 'Input should be greater than 0'}], 'tags.1': [{'type': 'string_type', 'message': 'Input should be a valid string'}]}}
{'detail': 'Validation failed', 'errors': {'limit': [{'type': 'int_parsing', 'message': 'Input should be a valid integer, unable to parse string as an integer'}]}}
{'detail': 'Validation failed', 'errors': {'body': [{'type': 'json_invalid', 'message': 'JSON decode error'}]}}
```

---

## 12. Production Tips & Debugging

- If a frontend error display breaks suddenly check whether the validation error shape was changed recently.
- Keep exc.errors() as the source of truth inside a custom handler rather than rebuilding error details by hand.
- Do not pass exc.errors() straight into JSONResponse when you have custom validators. The ctx field can hold a Python exception object that is not JSON serialisable. Pass it through fastapi.encoders.jsonable_encoder first or copy only the fields you need.
- Test a custom validation handler against several different invalid payloads including nested fields list items and broken JSON.

> **Common mistake**
> 
> Building a custom handler that keeps only one message per field. When a field has two problems the client sees one fix then hits the second error on the next try.

---

## 13. Summary

RequestValidationError can be caught with a custom handler that reshapes the default 422 response into whatever format fits your API consumers.

- The default shape is precise but verbose a custom shape trades some detail for simplicity.
- exc.errors() remains the reliable source of the original structured validation details.
- This completes Module 10. The next module covers Dependency Injection a core FastAPI pattern for reusable request logic.

