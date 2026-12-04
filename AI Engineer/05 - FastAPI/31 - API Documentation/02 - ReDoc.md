# ReDoc

*AI Engineer › FastAPI › API Documentation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/redoc

The `/docs` page from the previous topic is built for trying requests. FastAPI also serves `/redoc`. It shows the same API in a different layout that is built for reading.

Both pages come free with FastAPI because both read the same OpenAPI schema at `/openapi.json`. This lesson explains what ReDoc shows and when to share it and how to tune it with a few settings and ReDoc specific extensions.

![The same OpenAPI schema slash redoc showing a clean read-focused view](../images/redoc/1786060819399-753955992.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A logistics startup in Ahmedabad opened its API to partner shops. Its own developers loved `/docs` for quick tests. The partners were different. Their managers and integration leads wanted to read the whole API like a manual before writing code. The team shared `/redoc` instead. It gave them a searchable menu on the left and readable explanations in the middle and request and response samples on the right.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Different readers want different things. A developer debugging a call wants a button to send a request. A partner evaluating the API wants a clean reference with long explanations and samples. One page rarely serves both well.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> ReDoc gives a reading focused reference from the same schema with no extra work. You keep one source of truth and offer two views of it. Better descriptions in your code improve both pages at once.

---

## 2. Core Concepts

### 2.1 Same schema different presentation

FastAPI's `/redoc` route returns a small HTML page. That page loads the ReDoc JavaScript bundle from the jsDelivr CDN and tells it to read `/openapi.json`. Swagger UI on `/docs` loads its own bundle and reads the very same URL. ReDoc is an open source project maintained by Redocly.

### 2.2 A three-panel reading layout

ReDoc splits the screen into three columns. The left column is a menu of tags and endpoints with a search box. The middle column shows the description and parameters and schema of each endpoint. The right column shows request and response samples built from your examples. Markdown in your app description and docstrings is rendered as headings and lists and code. That makes it easy to add a short getting started guide at the top.

### 2.3 No interactive testing

Open source ReDoc has no Try it out button. It is purely for reading. If a reader wants to send a request they copy the sample into curl or Postman or use `/docs`. Redocly sells hosted products that add more features but those are separate from the free ReDoc page FastAPI serves.

### 2.4 Choosing between them

Use Swagger UI while building and testing. Use ReDoc as the reference you link from a README or partner portal. Many teams keep both during development and in production keep only ReDoc or neither. You control each one with `docs_url` and `redoc_url`.

| Point | Swagger UI on /docs | ReDoc on /redoc |
|---|---|---|
| Main purpose | Trying requests | Reading a reference |
| Layout | One column of expandable routes | Menu plus details plus samples |
| Send real requests | Yes with Try it out | No |
| Search | Optional filter box | Built-in search |
| Turn off | docs_url=None | redoc_url=None |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using ReDoc**
> 
> - Write routes and models as usual with descriptions and examples.
> - FastAPI serves `/openapi.json` and the `/redoc` HTML page.
> - The browser loads the ReDoc bundle and reads the schema.
> - ReDoc draws the three panel reference.
> - Share the URL or move it with `redoc_url` for external readers.

![Swagger UI offering interactive Try it out testing ReDoc offering a clean three-panel reading layout](../images/redoc/1786060821384-519047278.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

One OpenAPI schema powers both `/docs` and `/redoc` with no duplicated effort. The schema is built once and cached on the app. Each page is only a thin HTML shell around a JavaScript bundle. If you need a polished public reference without exposing your running API you can also export the schema to a file and build a static ReDoc HTML page with the Redocly CLI. That page can live on any static host.

![One OpenAPI schema powering both slash docs and slash redoc](../images/redoc/1786060822986-779385747.png)

---

## 5. Examples

### 5.1 A simple example

One route appears on both pages. The test checks that both pages point at `openapi.json` and that each loads its own JavaScript bundle.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI(title="Bookstore API")

@app.get("/books/{book_id}", tags=["Books"])
def get_book(book_id: int):
    return {"book_id": book_id}

client = TestClient(app)
for page in ["/docs", "/redoc"]:
    html = client.get(page).text
    print(page, "openapi.json" in html, "redoc.standalone.js" in html, "swagger-ui-bundle.js" in html)
```

Expected output:

```text
/docs True False True
/redoc True True False
```

### 5.2 A slightly bigger example

ReDoc shines when the schema carries rich text. This app uses a Markdown description with a getting started section. It adds tag descriptions and a link to an external partner guide. The field examples feed the samples panel on the right.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel, Field

DESCRIPTION = """
Bookstore API for partner shops.

## Getting started
1. Ask us for an API key.
2. Send it in the `X-API-Key` header.

Prices are in **rupees**.
"""

app = FastAPI(
    title="Bookstore API",
    description=DESCRIPTION,
    version="2.0.0",
    openapi_tags=[
        {"name": "Books", "description": "Browse the catalogue."},
        {"name": "Orders", "description": "Place and track partner orders."},
    ],
    openapi_external_docs={"description": "Partner guide", "url": "https://example.com/partner-guide"},
)

class Order(BaseModel):
    book_id: int = Field(description="Id of the book", examples=[101])
    quantity: int = Field(ge=1, le=50, description="Copies to order", examples=[3])

@app.post("/orders", tags=["Orders"], summary="Place an order", status_code=201)
def place_order(order: Order) -> Order:
    """Places an order for one title. Large orders above 50 copies need a call with sales."""
    return order

client = TestClient(app)
schema = client.get("/openapi.json").json()
print([tag["name"] for tag in schema["tags"]])
print(schema["externalDocs"])
print(schema["info"]["description"].splitlines()[3])
print(schema["components"]["schemas"]["Order"]["properties"]["quantity"])
```

Expected output:

```text
['Books', 'Orders']
{'description': 'Partner guide', 'url': 'https://example.com/partner-guide'}
## Getting started
{'type': 'integer', 'maximum': 50.0, 'minimum': 1.0, 'title': 'Quantity', 'description': 'Copies to order', 'examples': [3]}
```

On `/redoc` the Getting started heading appears at the top as a real section in the left menu.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A payments company links its ReDoc page from the public developer portal as the official reference. The interactive Swagger page is kept for a sandbox environment only. Their CI exports the schema on every release and builds a static ReDoc page so the published reference always matches the deployed version.

---

## 6. Code Implementation

ReDoc understands a few vendor extensions that Swagger UI ignores. `x-logo` inside `info` shows your logo at the top of the menu. `x-tagGroups` groups tags under headings which helps a large API. FastAPI does not set these for you so you add them by overriding `app.openapi`. The function builds the schema once and caches it. The OpenAPI topic next explains this override in more depth.

```python
from fastapi import FastAPI
from fastapi.openapi.utils import get_openapi
from fastapi.testclient import TestClient

app = FastAPI(title="Bookstore API", version="2.0.0")

@app.get("/books", tags=["Books"])
def list_books():
    return []

@app.post("/orders", tags=["Orders"])
def place_order():
    return {}

@app.get("/invoices", tags=["Billing"])
def list_invoices():
    return []

def custom_openapi():
    if app.openapi_schema:
        return app.openapi_schema
    schema = get_openapi(title=app.title, version=app.version, routes=app.routes)
    schema["info"]["x-logo"] = {"url": "https://example.com/logo.png", "altText": "Bookstore logo"}
    schema["x-tagGroups"] = [
        {"name": "Catalogue", "tags": ["Books"]},
        {"name": "Sales", "tags": ["Orders", "Billing"]},
    ]
    app.openapi_schema = schema
    return app.openapi_schema

app.openapi = custom_openapi

client = TestClient(app)
schema = client.get("/openapi.json").json()
print(schema["info"]["x-logo"]["altText"])
print(schema["x-tagGroups"])
```

Expected output:

```text
Bookstore logo
[{'name': 'Catalogue', 'tags': ['Books']}, {'name': 'Sales', 'tags': ['Orders', 'Billing']}]
```

Replace the logo URL with your own hosted image. Once you use `x-tagGroups` every tag should belong to a group or ReDoc will leave it out of the menu.

---

## 7. Libraries & Ecosystem

- ReDoc is the open source renderer from Redocly that FastAPI loads on `/redoc`.
- The Redocly CLI can lint an OpenAPI file and build a static HTML reference with `build-docs`.
- `fastapi.openapi.docs.get_redoc_html` builds the ReDoc page and lets you point it at a different bundle URL.
- The same OpenAPI schema also feeds Swagger UI and client generators.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Comes free with FastAPI and stays in sync with the code.
- Three panel layout with search and samples is easy to read for large APIs.
- Markdown descriptions and tag groups let you add real guide content.

### 8.2 Limitations

- No way to send a real request from the page.
- Styling options are fewer than a full developer portal platform.
- Like `/docs` it loads its bundle from a CDN so it fails where the CDN is blocked unless you host the file yourself.

### 8.3 Alternatives to consider

Swagger UI is the choice when readers need to try requests. When neither default page fits the Custom Documentation topic at the end of this module shows how to serve your own docs page and self-host the bundles. Static site tools that read OpenAPI files are another option for a full branded portal.

---

## 9. Best Practices

- Write the app description in Markdown with a short getting started guide.
- Give every tag a description and keep the number of tags small and meaningful.
- Add examples to every model so the samples panel is useful.
- Share ReDoc with external readers and keep Swagger UI for people who test.
- Move or hide docs in production with `redoc_url` and `docs_url`.

---

## 10. Real Company Usage

FastAPI serves ReDoc on `/redoc` by default next to Swagger UI on `/docs`.

Redocly maintains ReDoc as open source on GitHub and publishes a live demo built from a sample OpenAPI file.

Teams that publish static API references often generate them in CI from an exported OpenAPI file using the Redocly CLI.

---

## 11. Hands-on Project

Prepare a partner facing app. Hide Swagger UI and move ReDoc to a friendlier URL. Then export the schema so you can also build a static page.

```python
import json
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI(
    title="Bookstore Partner API",
    version="2.0.0",
    docs_url=None,
    redoc_url="/reference",
)

@app.get("/books", tags=["Books"], summary="List books")
def list_books(limit: int = 20):
    return []

client = TestClient(app)
print(client.get("/docs").status_code, client.get("/redoc").status_code, client.get("/reference").status_code)

with open("openapi.json", "w") as f:
    json.dump(app.openapi(), f, indent=2)
print("saved", len(app.openapi()["paths"]), "path to openapi.json")
```

Expected output:

```text
404 404 200
saved 1 path to openapi.json
```

If you have Node.js installed build a static reference page from the file. Open the HTML file in a browser and compare it with `/reference`.

```bash
npx @redocly/cli build-docs openapi.json -o api-reference.html
```

Finally add a Markdown description with a getting started section and two tag groups and check how the left menu changes.

---

## 12. Production Tips & Debugging

- If `/redoc` is blank check the browser console for a blocked CDN request or a Content Security Policy error.
- If an endpoint is missing from the menu after adding `x-tagGroups` its tag is not in any group.
- If a sample on the right looks empty add `examples` to the model fields.
- Remember to clear `app.openapi_schema` or restart the app after changing a custom schema function.

> **Common mistake**
> 
> Thinking ReDoc needs its own separate docs. It reads the same schema as Swagger UI so the fix for a thin ReDoc page is better descriptions and examples in your code.

---

## 13. Summary

ReDoc on `/redoc` is a reading focused view of the same OpenAPI schema that powers `/docs`.

- Three panels show the menu and details and samples side by side.
- There is no Try it out so it suits reference reading more than testing.
- Markdown descriptions and tags and `x-tagGroups` and `x-logo` make it richer.
- `redoc_url` moves or hides it and the Redocly CLI builds a static copy.
- The next topic is OpenAPI which is the schema behind both pages.

