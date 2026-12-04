# OpenAPI

*AI Engineer › FastAPI › API Documentation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/openapi

Swagger UI and ReDoc from the previous two topics both read one source. That source is the OpenAPI schema that FastAPI serves at `/openapi.json`. This topic looks at the schema itself.

OpenAPI is an industry standard for describing HTTP APIs in JSON or YAML. Because it is a standard many tools beyond FastAPI can read it. They generate typed client code and import requests into Postman and set up API gateways and even turn your endpoints into tools an AI agent can call.

![Your FastAPI code producing openapi.json a standard machine-readable API description](../images/openapi/1786060875292-632852988.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A fintech team in Mumbai had a FastAPI backend and a React web app and a Flutter mobile app. Each frontend team wrote its own API client by hand and each one drifted. A renamed field broke the mobile app in production. The team started generating typed clients from `openapi.json` in CI. Now a renamed field shows up as a type error in the frontend build before anything ships.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Every consumer of an API needs code to call it. Writing that code by hand for each language and keeping it current is slow and error prone. Changes on the backend silently break consumers that nobody remembered to update.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> The OpenAPI schema is a machine-readable contract. It lists every path and parameter and body and response. Docs and client generators and contract tests and gateways can all work from this one file. FastAPI writes it for you from code you already have.

---

## 2. Core Concepts

### 2.1 The openapi.json endpoint

FastAPI builds the schema the first time it is requested and caches it on `app.openapi_schema`. You can fetch it over HTTP at `/openapi.json` or call `app.openapi()` in Python. You can move it with `openapi_url` or set that to `None` to turn it off. Turning it off also breaks `/docs` and `/redoc` because they depend on it. Current FastAPI generates OpenAPI version 3.1.0 which uses the same rules as JSON Schema for describing data.

### 2.2 What the schema contains

The top level has a few keys. `openapi` is the spec version. `info` holds your title and version and description. `paths` maps each URL and method to an operation with its parameters and request body and responses. `components.schemas` holds one JSON Schema per Pydantic model and operations point to them with `$ref`. `components.securitySchemes` appears when you use security dependencies. Every operation also has an `operationId` which is a unique name that generators turn into a function name.

### 2.3 Powers multiple tools from one source

Swagger UI and ReDoc render it as pages. Code generators turn it into TypeScript or Python or Kotlin clients. Postman and Insomnia import it as request collections. API gateways can load it to set up routes and validation. Agent frameworks can turn each operation into a tool description so an LLM knows how to call your API. All of them see the same contract.

### 2.4 A widely adopted industry standard

The format started life as the Swagger specification. It was renamed OpenAPI when it moved to the OpenAPI Initiative which is part of the Linux Foundation. That is why the tool is still called Swagger UI while the format is called OpenAPI. Any tool that supports OpenAPI 3.1 works with a FastAPI app without custom glue.

| Consumer | What it does with openapi.json |
|---|---|
| Swagger UI | Renders the interactive /docs page |
| ReDoc | Renders the reading focused /redoc page |
| Code generators | Produce a typed client library |
| Postman or Insomnia | Import every endpoint as a request |
| Contract tests in CI | Compare versions to catch breaking changes |
| AI agent frameworks | Turn operations into callable tools |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using the OpenAPI schema**
> 
> - Write routes with type hints and Pydantic models.
> - FastAPI builds the schema from the routes and caches it.
> - Export it from `/openapi.json` or `app.openapi()` into a file.
> - Run a generator or contract check on that file in CI.
> - Regenerate clients on each backend release so they never drift.

![openapi.json powering slash docs slash redoc and client SDK generation all from one source](../images/openapi/1786060877516-144853391.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A code generator reads `openapi.json` and produces a whole typed client library. In a healthy setup the schema is treated as a build artifact. The backend pipeline exports it and stores it with the release. Frontend pipelines pull it and generate their clients. A contract check compares the new schema with the last released one and fails the build on a breaking change. The quality of every one of these outputs depends on the schema so good models and descriptions pay off many times.

![openapi.json fed into a code generator producing an auto-generated typed client library](../images/openapi/1786060879299-809745703.png)

---

## 5. Examples

### 5.1 A simple example

Here is the raw schema for a one route app. The request body points to the `Book` model through a `$ref` and the `gt=0` rule shows up as `exclusiveMinimum`.

```python
import json
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel, Field

app = FastAPI(title="Bookstore API", version="1.0.0")

class Book(BaseModel):
    title: str
    price: float = Field(gt=0)

@app.post("/books")
def create_book(book: Book) -> Book:
    return book

schema = TestClient(app).get("/openapi.json").json()
print(schema["openapi"], schema["info"])
operation = schema["paths"]["/books"]["post"]
print(operation["operationId"])
print(operation["requestBody"]["content"]["application/json"]["schema"])
print(json.dumps(schema["components"]["schemas"]["Book"], indent=2))
```

Expected output:

```text
3.1.0 {'title': 'Bookstore API', 'version': '1.0.0'}
create_book_books_post
{'$ref': '#/components/schemas/Book'}
{
  "properties": {
    "title": {
      "type": "string",
      "title": "Title"
    },
    "price": {
      "type": "number",
      "exclusiveMinimum": 0.0,
      "title": "Price"
    }
  },
  "type": "object",
  "required": [
    "title",
    "price"
  ],
  "title": "Book"
}
```

Notice the default `operationId` is `create_book_books_post`. It is unique but long. Section 6 fixes that.

### 5.2 A slightly bigger example

Because the schema is plain JSON you can walk it with ordinary Python. This script prints a one line summary of every operation. It is the same thing a generator does before it writes code. FastAPI adds a 422 response to any route with parameters or a body because validation can fail.

```python
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

app = FastAPI(title="Bookstore API", version="1.0.0")

class Book(BaseModel):
    id: int
    title: str
    price: float

class NewBook(BaseModel):
    title: str
    price: float

@app.get("/books", tags=["Books"])
def list_books(limit: int = 20) -> list[Book]:
    return []

@app.post("/books", tags=["Books"], status_code=201)
def create_book(book: NewBook) -> Book:
    return Book(id=1, **book.model_dump())

@app.get("/books/{book_id}", tags=["Books"], responses={404: {"description": "Book not found"}})
def get_book(book_id: int) -> Book:
    raise HTTPException(status_code=404, detail="Book not found")

def describe(schema: dict) -> None:
    for path, methods in schema["paths"].items():
        for method, op in methods.items():
            body = op.get("requestBody", {}).get("content", {}).get("application/json", {}).get("schema", {})
            body_name = body.get("$ref", "-").split("/")[-1]
            codes = ",".join(sorted(op["responses"]))
            print(f"{method.upper():6} {path:18} body={body_name:8} responses={codes}")
    print("models:", sorted(schema["components"]["schemas"]))

describe(app.openapi())
```

Expected output:

```text
GET    /books             body=-        responses=200,422
POST   /books             body=NewBook  responses=201,422
GET    /books/{book_id}   body=-        responses=200,404,422
models: ['Book', 'HTTPValidationError', 'NewBook', 'ValidationError']
```

To turn a schema into a TypeScript client a common choice is Hey API or OpenAPI Generator. For Python clients `openapi-python-client` is popular. Each takes the schema URL or file as input.

```bash
npx @hey-api/openapi-ts -i http://localhost:8000/openapi.json -o src/client
npx @openapitools/openapi-generator-cli generate -i openapi.json -g typescript-axios -o ./client
openapi-python-client generate --url http://localhost:8000/openapi.json
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A company with a large FastAPI backend and a React frontend exports `openapi.json` in the backend CI job. The frontend build regenerates its TypeScript client from that file. If a backend change renames a field the frontend fails to compile in CI. The bug is caught in a pull request instead of by users.

---

## 6. Code Implementation

Generators name client functions after `operationId`. FastAPI's default joins the function name with the path and method which gives names like `get_book_books__book_id__get`. Pass `generate_unique_id_function` to the app to build cleaner ids. This one uses the first tag plus the function name. Ids must stay unique so keep function names unique within a tag.

```python
from fastapi import FastAPI
from fastapi.routing import APIRoute
from pydantic import BaseModel

def tag_and_name(route: APIRoute) -> str:
    return f"{route.tags[0]}-{route.name}" if route.tags else route.name

class Book(BaseModel):
    id: int
    title: str
    price: float

def build_app(clean_ids: bool) -> FastAPI:
    kwargs = {"generate_unique_id_function": tag_and_name} if clean_ids else {}
    app = FastAPI(title="Bookstore API", version="1.1.0", **kwargs)

    @app.get("/books", tags=["books"])
    def list_books() -> list[Book]:
        return []

    @app.get("/books/{book_id}", tags=["books"])
    def get_book(book_id: int) -> Book:
        return Book(id=book_id, title="Wings of Fire", price=350)

    @app.post("/orders", tags=["orders"])
    def create_order(book_id: int) -> dict:
        return {"book_id": book_id}

    return app

for clean in [False, True]:
    schema = build_app(clean).openapi()
    ids = [op["operationId"] for methods in schema["paths"].values() for op in methods.values()]
    print("clean" if clean else "default", ids)
```

Expected output:

```text
default ['list_books_books_get', 'get_book_books__book_id__get', 'create_order_orders_post']
clean ['books-list_books', 'books-get_book', 'orders-create_order']
```

A generated client now exposes methods named after `list_books` and `get_book` under a books service instead of the long default names.

---

## 7. Libraries & Ecosystem

- The OpenAPI Specification is maintained by the OpenAPI Initiative under the Linux Foundation.
- OpenAPI Generator and Hey API and `openapi-python-client` generate typed clients from a schema.
- Postman and Insomnia import OpenAPI files as request collections.
- Linters such as the Redocly CLI and Spectral check a schema for style and errors.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- One contract feeds docs and clients and tests and gateways.
- Standard tooling works with FastAPI without custom integration.
- Generated clients catch backend changes at compile time instead of in production.

### 8.2 Limitations

- The schema only knows what is in type hints and models. Rules inside function bodies are invisible to it.
- Generated code can be verbose and sometimes needs small wrappers for auth or retries.
- Some behaviour such as streaming or WebSockets is hard to describe fully. OpenAPI does not cover WebSocket endpoints at all.

### 8.3 Alternatives to consider

When the generated schema needs changes that settings cannot express you can override `app.openapi` as you saw with ReDoc extensions. The Custom Documentation topic that ends this module goes further. For internal services that talk only to each other some teams use gRPC with Protocol Buffers instead of OpenAPI since the contract and the client code come from the same file.

---

## 9. Best Practices

- Use separate input and output models such as `NewBook` and `Book` so the contract is precise.
- Set clean and stable `operationId` values before clients depend on them.
- Export the schema in CI and generate clients from it on every release.
- Check each new schema against the last release for breaking changes.
- Bump the app `version` when the contract changes.

---

## 10. Real Company Usage

The FastAPI documentation has a section on generating client SDKs from `openapi.json` and shows how to customise `operationId` for cleaner names.

GitHub publishes an OpenAPI description of its REST API in a public repository so tools can be generated from it.

Stripe publishes OpenAPI specifications for its API in a public GitHub repository.

---

## 11. Hands-on Project

Build a tiny contract check that compares two versions of an API. It flags removed operations and removed fields and fields that became required. Each of these breaks existing clients. Run it on the two versions below.

```python
from fastapi import FastAPI
from pydantic import BaseModel

def find_breaking_changes(old: dict, new: dict) -> list[str]:
    problems = []
    for path, methods in old["paths"].items():
        for method in methods:
            if method not in new["paths"].get(path, {}):
                problems.append(f"removed {method.upper()} {path}")
    old_models = old.get("components", {}).get("schemas", {})
    new_models = new.get("components", {}).get("schemas", {})
    for name, model in old_models.items():
        new_props = new_models.get(name, {}).get("properties", {})
        for field in model.get("properties", {}):
            if field not in new_props:
                problems.append(f"removed field {name}.{field}")
        newly_required = set(new_models.get(name, {}).get("required", [])) - set(model.get("required", []))
        for field in sorted(newly_required):
            problems.append(f"field {name}.{field} is now required")
    return problems

def version_one() -> dict:
    app = FastAPI(title="Bookstore API", version="1.0.0")

    class Book(BaseModel):
        title: str
        price: float
        isbn: str | None = None

    @app.post("/books")
    def create_book(book: Book) -> Book:
        return book

    @app.get("/books/{book_id}")
    def get_book(book_id: int) -> Book:
        return Book(title="Wings of Fire", price=350)

    return app.openapi()

def version_two() -> dict:
    app = FastAPI(title="Bookstore API", version="2.0.0")

    class Book(BaseModel):
        title: str
        price: float
        author: str

    @app.post("/books")
    def create_book(book: Book) -> Book:
        return book

    return app.openapi()

old, new = version_one(), version_two()
problems = find_breaking_changes(old, new)
for problem in problems:
    print("BREAKING:", problem)
print("safe to release" if not problems else f"{len(problems)} breaking changes found")
```

Expected output:

```text
BREAKING: removed GET /books/{book_id}
BREAKING: removed field Book.isbn
BREAKING: field Book.author is now required
3 breaking changes found
```

Now extend it. Make `author` optional with a default and check that the third problem disappears. Then save `version_one()` to a JSON file and turn the script into a pytest test that loads the file and fails on any breaking change. You will write tests like this properly in the Testing module next.

---

## 12. Production Tips & Debugging

- If a generated client looks wrong inspect `openapi.json` first. The client is only as good as the schema.
- If two routes share a function name in the same tag the custom id function creates duplicate ids and FastAPI warns. Rename one.
- If the schema seems out of date after you changed `app.openapi` clear `app.openapi_schema` or restart.
- If you hide `/openapi.json` in production still export it in CI so clients can be generated.

> **Common mistake**
> 
> Writing a client library by hand for a FastAPI backend. It drifts from the real API on the first change while a client generated from `openapi.json` stays in step automatically.

---

## 13. Summary

The OpenAPI schema at `/openapi.json` is a standard machine-readable contract for your API that FastAPI generates from your code.

- It contains info and paths and operation ids and component schemas.
- Swagger UI and ReDoc and code generators and contract tests all read it.
- Clean `operationId` values give clean generated client methods.
- Compare schemas between releases to catch breaking changes early.
- The next topic is Custom Documentation which changes the schema and its pages beyond the defaults.

