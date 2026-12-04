# Swagger UI

*AI Engineer › FastAPI › API Documentation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/swagger-ui

You have opened `/docs` all through this course to test endpoints. This topic explains what that page is. It is Swagger UI and FastAPI builds it for you from your own code.

You did not write any separate documentation for it. The page comes from the path operations and type hints and Pydantic models you already wrote for validation. This lesson shows how that works and how to make the page clear and safe enough to hand to another team.

![A FastAPI app slash docs an interactive Swagger UI with genuinely no separate setup needed](../images/swagger-ui/1786060758437-204386894.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A new engineer joined a FastAPI team in Gurugram. On day one she opened `/docs` and found every endpoint with its parameters and request body and possible errors. She clicked Authorize and pasted a test token and called a protected route from the browser. She understood the API in an hour without asking anyone for a Postman collection or a wiki link.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Hand written API docs go stale. A field is renamed or a parameter becomes required and nobody updates the wiki. Frontend and mobile developers then build against wrong information and bugs appear only at integration time.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Swagger UI is generated from the running code so it changes whenever the code changes. It is also interactive. Anyone with access can send a real request and see the real response. That makes it both documentation and a quick testing tool.

---

## 2. Core Concepts

### 2.1 Where /docs comes from

At startup FastAPI walks through every route and builds an OpenAPI schema. Path parameters and query parameters come from the function signature. Request bodies and responses come from Pydantic models. The schema is served at `/openapi.json`. The `/docs` page is a small HTML page that loads the Swagger UI JavaScript bundle from a CDN and points it at that JSON. Swagger UI is an open source project maintained by SmartBear.

### 2.2 Try it out

Each endpoint on the page has a Try it out button. You fill in parameters and a request body and click Execute. The browser sends a real HTTP request to your server and shows the status code and headers and body. It also shows the equivalent `curl` command which is handy for bug reports. Because the request is real it can change real data so be careful when the page points at a shared server.

### 2.3 Docs stay in sync with the code

The schema is built from the same code that handles requests. If you add a field to a model it appears on the page after the next restart. This only covers what the code knows. Business rules that live inside a function body are not visible unless you describe them in a docstring or `description`.

### 2.4 Enriching it with the details from earlier modules

Several things you learnt earlier feed this page. `Field(description=..., examples=[...])` fills in model fields. Route `tags` from the Routers module group endpoints. `summary` sets the one line title and the function docstring becomes the long description. `responses={404: ...}` documents error replies. Security dependencies such as `OAuth2PasswordBearer` or `HTTPBearer` add an Authorize button.

| What you write in code | Where it shows in Swagger UI |
|---|---|
| FastAPI(title, description, version) | Header at the top of the page |
| tags=[...] and openapi_tags | Collapsible groups with a description |
| summary and docstring | Endpoint title and long description |
| Field(description, examples) | Schema field notes and the example body |
| responses={404: ...} | Extra response codes with their models |
| Security dependency | Authorize button and lock icons |
| deprecated=True | Endpoint shown greyed out and struck through |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow understanding Swagger UI**
> 
> - You write routes with type hints and Pydantic models.
> - FastAPI builds the OpenAPI schema from them and serves it at `/openapi.json`.
> - The browser opens `/docs` and loads the Swagger UI bundle.
> - Swagger UI fetches `/openapi.json` and draws every endpoint.
> - Try it out sends a real request to your API and shows the response.

![Type hints and models read automatically the docs genuinely always matching the real code](../images/swagger-ui/1786060760452-447243478.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The Try it out button sends a real request and shows the actual response and not a simulated example. Behind the scenes there are three pieces. Your app serves the schema. Swagger UI is static JavaScript and CSS that FastAPI loads from the jsDelivr CDN by default. The browser runs Swagger UI and makes calls to your API. If your servers or users cannot reach the CDN the page stays blank. The Custom Documentation topic later in this module shows how to serve those files yourself.

![Try it out sending a real request showing the actual response directly](../images/swagger-ui/1786060762176-705319279.png)

---

## 5. Examples

### 5.1 A simple example

A plain route with no extra settings already appears on the page. The test checks that `/docs` loads and prints what FastAPI put in the schema for the two parameters.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/books/{book_id}")
def get_book(book_id: int, include_reviews: bool = False):
    return {"book_id": book_id, "include_reviews": include_reviews}

client = TestClient(app)
docs = client.get("/docs")
print(docs.status_code, "swagger-ui" in docs.text)
operation = client.get("/openapi.json").json()["paths"]["/books/{book_id}"]["get"]
for param in operation["parameters"]:
    print(param["name"], param["in"], param["schema"]["type"], param["required"])
```

Expected output. FastAPI knows `book_id` is a required path integer and `include_reviews` is an optional query boolean.

```text
200 True
book_id path integer True
include_reviews query boolean False
```

### 5.2 A slightly bigger example

Now add an app title and field descriptions and examples and a summary and a docstring. Swagger UI uses the examples to pre-fill the request body when you click Try it out.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel, Field

app = FastAPI(
    title="Bookstore API",
    description="Manage the books and stock of a small bookstore.",
    version="1.0.0",
)

class Book(BaseModel):
    title: str = Field(description="The book title", examples=["Wings of Fire"])
    author: str = Field(description="Full name of the author", examples=["A. P. J. Abdul Kalam"])
    price: float = Field(gt=0, description="Price in rupees", examples=[350.0])

@app.post("/books", summary="Create a new book", tags=["Books"], status_code=201)
def create_book(book: Book) -> Book:
    """Add a book to the catalogue. The price must be above zero."""
    return book

client = TestClient(app)
schema = client.get("/openapi.json").json()
print(schema["info"])
op = schema["paths"]["/books"]["post"]
print(op["summary"], op["tags"], op["description"])
print(schema["components"]["schemas"]["Book"]["properties"]["price"])
```

Expected output:

```text
{'title': 'Bookstore API', 'description': 'Manage the books and stock of a small bookstore.', 'version': '1.0.0'}
Create a new book ['Books'] Add a book to the catalogue. The price must be above zero.
{'type': 'number', 'exclusiveMinimum': 0.0, 'title': 'Price', 'description': 'Price in rupees', 'examples': [350.0]}
```

Notice that `gt=0` became `exclusiveMinimum` in the schema. Validation rules are documented for free.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Many teams publish their OpenAPI schema and point Swagger UI at it for partners. The value comes from the details. Every field has a description and an example. Every error code is listed with its body. A staging server sits behind the Try it out button so partners can experiment without touching production data.

---

## 6. Code Implementation

This version adds the features that make Swagger UI pleasant for a real team. Tag descriptions group the page. A bearer token dependency adds the Authorize button. A 404 response is documented with its model. An old route is marked deprecated. `swagger_ui_parameters` collapses all groups by default and adds a filter box and remembers the token across page reloads.

```python
from typing import Annotated
from fastapi import Depends, FastAPI, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from fastapi.testclient import TestClient
from pydantic import BaseModel, Field

tags_metadata = [
    {"name": "Books", "description": "Read and create books in the catalogue."},
    {"name": "Admin", "description": "Staff only. Needs a bearer token."},
]

app = FastAPI(
    title="Bookstore API",
    version="1.2.0",
    openapi_tags=tags_metadata,
    swagger_ui_parameters={
        "docExpansion": "none",
        "filter": True,
        "persistAuthorization": True,
        "defaultModelsExpandDepth": -1,
    },
)
bearer = HTTPBearer()
BOOKS = {1: {"id": 1, "title": "Wings of Fire", "price": 350.0}}

class Book(BaseModel):
    id: int
    title: str = Field(description="The book title")
    price: float = Field(gt=0, description="Price in rupees")

class ErrorMessage(BaseModel):
    detail: str

def require_staff(creds: Annotated[HTTPAuthorizationCredentials, Depends(bearer)]) -> str:
    if creds.credentials != "staff-token":
        raise HTTPException(status_code=403, detail="Not a staff token")
    return "staff"

@app.get(
    "/books/{book_id}",
    tags=["Books"],
    summary="Get one book",
    responses={404: {"model": ErrorMessage, "description": "No book with this id"}},
)
def get_book(book_id: int) -> Book:
    if book_id not in BOOKS:
        raise HTTPException(status_code=404, detail="Book not found")
    return BOOKS[book_id]

@app.delete("/books/{book_id}", tags=["Admin"], summary="Delete a book", status_code=204)
def delete_book(book_id: int, user: Annotated[str, Depends(require_staff)]) -> None:
    BOOKS.pop(book_id, None)

@app.get("/books/search/old", tags=["Books"], deprecated=True, summary="Old search")
def old_search(q: str):
    return []

client = TestClient(app)
schema = client.get("/openapi.json").json()
print(list(schema["components"]["securitySchemes"]))
print(sorted(schema["paths"]["/books/{book_id}"]["get"]["responses"]))
print(schema["paths"]["/books/{book_id}"]["delete"]["security"])
print(schema["paths"]["/books/search/old"]["get"]["deprecated"])
print('"docExpansion": "none"' in client.get("/docs").text)
print(client.delete("/books/1", headers={"Authorization": "Bearer wrong"}).status_code)
print(client.delete("/books/1", headers={"Authorization": "Bearer staff-token"}).status_code)
```

Expected output:

```text
['HTTPBearer']
['200', '404', '422']
[{'HTTPBearer': []}]
True
True
403
204
```

FastAPI adds the 422 response by itself because the route has a path parameter that can fail validation.

---

## 7. Libraries & Ecosystem

- Swagger UI is the open source interactive viewer that FastAPI loads on `/docs`.
- The OpenAPI specification is the JSON schema that Swagger UI renders. It is covered in the OpenAPI topic of this module.
- Pydantic `Field` supplies descriptions and examples and constraints.
- `fastapi.security` classes such as `HTTPBearer` and `OAuth2PasswordBearer` add the Authorize button.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Basic docs appear with no extra work and stay in sync with the code.
- You can test any endpoint from the browser including protected ones after clicking Authorize.
- Validation rules such as minimum values and required fields appear automatically.

### 8.2 Limitations

- Without descriptions and examples the page is technically complete but hard to understand.
- Rules hidden inside function bodies and multi-step workflows do not show up unless you write them down.
- An open `/docs` on a public server tells attackers every route. Hide or protect it as shown in the Deployment module and in section 11 below.

### 8.3 Alternatives to consider

ReDoc reads the same schema and shows it as a clean three panel reference page. It is better for reading and has no Try it out button. That is the next topic. Desktop tools such as Postman and Insomnia can also import `/openapi.json` and build a request collection from it.

---

## 9. Best Practices

- Give every model field a description and a realistic example.
- Set a clear title and description and version on the FastAPI app.
- Use tags with `openapi_tags` descriptions so related routes sit together.
- Document error responses with `responses` so clients know what a 404 or 409 body looks like.
- Turn docs off or protect them in production.

---

## 10. Real Company Usage

FastAPI serves Swagger UI on `/docs` by default so almost every FastAPI service has it during development.

The Swagger Petstore at petstore.swagger.io is the public demo the Swagger team runs to show the tool.

Postman and Insomnia can import an OpenAPI file so teams often share the same schema in both the browser page and desktop tools.

---

## 11. Hands-on Project

Turn docs on in development and off in production with one environment variable. Setting `docs_url` and `redoc_url` and `openapi_url` to `None` removes the routes completely. Turning off only `docs_url` would still leave the raw schema public.

```python
import os
from fastapi import FastAPI
from fastapi.testclient import TestClient

def create_app(environment: str) -> FastAPI:
    show_docs = environment != "production"
    return FastAPI(
        title="Bookstore API",
        docs_url="/docs" if show_docs else None,
        redoc_url="/redoc" if show_docs else None,
        openapi_url="/openapi.json" if show_docs else None,
    )

app = create_app(os.getenv("APP_ENV", "development"))

for env in ["development", "production"]:
    client = TestClient(create_app(env))
    print(env, client.get("/docs").status_code, client.get("/openapi.json").status_code)
```

Expected output:

```text
development 200 200
production 404 404
```

Then take the section 6 app and improve its page. Add an example body for every model. Document a 409 response for a duplicate title. Add a `Stock` tag with two routes. Open `/docs` and check each change.

---

## 12. Production Tips & Debugging

- If `/docs` is blank check the browser console. The CDN may be blocked or your Content Security Policy may forbid it.
- If a field is missing from the page make sure the route uses the model as a type hint or `response_model`.
- If Authorize does not appear the route does not use a `fastapi.security` dependency.
- Behind a path prefix such as `/api` set `root_path` so Try it out calls the right URL.

> **Common mistake**
> 
> Leaving every Pydantic field without a description. The page lists the fields but nobody can tell what `status` or `ref` actually mean.

---

## 13. Summary

Swagger UI on `/docs` is an interactive page that FastAPI builds from your routes and models through the OpenAPI schema.

- Descriptions and examples and tags and responses make the page useful.
- Try it out sends real requests so point it at a safe server.
- `swagger_ui_parameters` tunes the page and security dependencies add Authorize.
- Set the docs URLs to `None` to hide them in production.
- The next topic is ReDoc which shows the same schema as a reading focused reference.

