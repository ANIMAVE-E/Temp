# Custom Documentation

*AI Engineer › FastAPI › API Documentation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/custom-documentation

The previous three topics covered Swagger UI at /docs and ReDoc at /redoc and the raw OpenAPI schema at /openapi.json. This final topic of the module shows how to change all three. You will hide them in production and protect them with a login and edit the schema itself and change how the pages look.

Every documentation default in FastAPI is a constructor argument or a function you can replace. Nothing here needs a plugin. You only need three arguments and two helper functions that FastAPI already ships.

![The default schema a custom openapi function adjusted branded documentation](../images/custom-documentation/1786060947758-334795486.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A Pune team was about to open its payments API to partner merchants. Product wanted the company logo and a clear description on the reference page. Security wanted /docs and /openapi.json gone from the public production server because the schema listed every internal route. Developers still needed the docs in staging every day. One codebase had to satisfy all three groups.

### 1.2 The business problem

> 💡 **The business problem**
> 
> The defaults put the same public docs on every environment with the plain FastAPI title. That is fine for a demo. It is not fine when the schema reveals internal routes or when partners need a branded reference with contact details.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> FastAPI lets you turn each docs page on or off per environment and put it behind a login and rewrite the generated schema and swap the HTML of the docs pages. These four controls cover almost every real requirement.

---

## 2. Core Concepts

### 2.1 Disabling docs in production

Passing docs_url=None turns off Swagger UI and redoc_url=None turns off ReDoc. They only remove the pages. The schema at /openapi.json stays public until you also pass openapi_url=None. Setting openapi_url=None turns off both docs pages too because they have no schema to load.

### 2.2 Custom branding

The swagger_ui_parameters argument passes options straight to Swagger UI such as docExpansion to collapse every route or defaultModelsExpandDepth set to -1 to hide the schemas section. For a custom page title or favicon or your own JavaScript and CSS files you turn off the default page and serve get_swagger_ui_html or get_redoc_html from your own route.

### 2.3 Modifying the raw schema itself

FastAPI builds the schema once by calling app.openapi(). You can replace that method with your own function that calls get_openapi and then edits the result. Common edits are a longer description and contact details and an x-logo entry. Note that x-logo is a ReDoc extension so the logo shows on /redoc and Swagger UI ignores it. Routes you never want listed can use include_in_schema=False.

### 2.4 Environment-based configuration

The Configuration module taught reading settings from environment variables. Here an ENVIRONMENT variable decides whether the docs routes exist at all. Development and staging get the docs. Production gets nothing.

| Setting | Effect |
|---|---|
| docs_url=None | Removes Swagger UI at /docs |
| redoc_url=None | Removes ReDoc at /redoc |
| openapi_url=None | Removes /openapi.json and so both docs pages |
| swagger_ui_parameters | Passes display options to Swagger UI |
| include_in_schema=False | Hides one route from the schema and docs |
| app.openapi = custom_openapi | Lets you edit the generated schema |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow customizing documentation**
> 
> - Decide per environment whether docs should be public or behind a login or turned off.
> - Set docs_url redoc_url and openapi_url from an environment variable.
> - Hide internal routes with include_in_schema=False.
> - Replace app.openapi with a function that adds description contact and logo details.
> - If you need a login or custom HTML turn off the defaults and serve the docs pages from your own routes.

![Customization points custom logo and branding hiding docs in production adjusting the raw schema itself](../images/custom-documentation/1786060949666-332044902.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The request first reaches the router. If the docs routes were never registered the request gets a 404. If they exist behind a dependency the login check runs first. Only then does the page load the edited schema from /openapi.json.

![docs_url set to None slash docs disabled](../images/custom-documentation/1786060951324-278522525.png)

---

## 5. Examples

### 5.1 A simple example

An internal service that nobody outside the team calls. All three documentation routes are turned off and only the real endpoint answers.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI(docs_url=None, redoc_url=None, openapi_url=None)

@app.get("/health")
def health_check():
    return {"status": "ok"}

client = TestClient(app)
print(client.get("/health").status_code)
print(client.get("/docs").status_code)
print(client.get("/redoc").status_code)
print(client.get("/openapi.json").status_code)
```

Running it prints 200 for /health and 404 for /docs and /redoc and /openapi.json. The app still works normally. Only the documentation is gone.

### 5.2 A slightly bigger example

The same app built for three environments. Wrapping the app in a create_app function makes the switch easy to test without restarting anything.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient

def create_app(environment: str) -> FastAPI:
    show_docs = environment != "production"
    return FastAPI(
        title="Orders API",
        docs_url="/docs" if show_docs else None,
        redoc_url="/redoc" if show_docs else None,
        openapi_url="/openapi.json" if show_docs else None,
    )

for env in ["development", "staging", "production"]:
    client = TestClient(create_app(env))
    print(env, client.get("/docs").status_code, client.get("/openapi.json").status_code)
```

The output is development 200 200 then staging 200 200 then production 404 404. A single environment variable decides whether docs exist.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Public API providers such as Stripe and Razorpay publish a hand written and branded API reference on their own developer sites instead of a raw auto generated page. Many teams follow the same split for FastAPI. The auto generated pages stay internal for developers while a curated reference built from the same OpenAPI schema is published for customers.

---

## 6. Code Implementation

This version adds a description and contact details and a ReDoc logo to the schema and hides an internal route. It also collapses the Swagger UI route list through swagger_ui_parameters.

```python
from fastapi import FastAPI
from fastapi.openapi.utils import get_openapi
from fastapi.testclient import TestClient

app = FastAPI(
    title="Payments API",
    version="2.3.0",
    swagger_ui_parameters={"defaultModelsExpandDepth": -1, "docExpansion": "none"},
)

@app.get("/payments/{payment_id}", tags=["payments"])
def get_payment(payment_id: int):
    return {"payment_id": payment_id, "status": "captured"}

@app.get("/internal/reindex", include_in_schema=False)
def reindex():
    return {"started": True}

def custom_openapi():
    if app.openapi_schema:
        return app.openapi_schema
    schema = get_openapi(
        title=app.title,
        version=app.version,
        description="Payments API for partner merchants. All amounts are in paise.",
        routes=app.routes,
    )
    schema["info"]["x-logo"] = {"url": "https://example.com/logo.png"}
    schema["info"]["contact"] = {"name": "API Support", "email": "api-support@example.com"}
    app.openapi_schema = schema
    return app.openapi_schema

app.openapi = custom_openapi

client = TestClient(app)
spec = client.get("/openapi.json").json()
print(spec["info"]["description"])
print(spec["info"]["x-logo"]["url"])
print(sorted(spec["paths"].keys()))
```

Running it prints the new description then the logo URL then a path list that contains only /payments/{payment_id}. The /internal/reindex route still works but no longer appears in the schema. The if app.openapi_schema check caches the schema so it is built only once.

---

## 7. Libraries & Ecosystem

- FastAPI constructor arguments docs_url redoc_url openapi_url and swagger_ui_parameters.
- fastapi.openapi.utils.get_openapi which builds the schema dictionary you can edit.
- fastapi.openapi.docs.get_swagger_ui_html and get_redoc_html which return the docs pages so you can serve them from your own routes.
- fastapi.security.HTTPBasic from the Authentication module for a simple login in front of the docs.
- Environment variables and settings classes from the Configuration module for the on or off switch.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Full control over whether and where the documentation is reachable.
- The switch uses the same environment variable pattern as the rest of your settings.
- Schema edits such as description contact and logo improve the experience for partner developers without changing any endpoint code.

### 8.2 Limitations

- Setting openapi_url=None also breaks any tool that reads the schema such as the client generators from the previous topic. Export the schema at build time if those tools still need it.
- A custom docs route bypasses the built in pages so you must keep its options in sync yourself.
- Hiding docs is not security. Every endpoint still needs its own authentication because anyone can guess or scan routes.

### 8.3 Alternatives to consider

For an internal API where docs should stay available but private put the docs routes behind authentication as the hands on project does. For customers export openapi.json in CI and publish it on a separate documentation site.

---

## 9. Best Practices

- Decide documentation visibility per environment on purpose and write it down in the settings code.
- Turn off openapi_url along with docs_url when the schema itself is sensitive.
- Use include_in_schema=False for admin or health routes that outsiders do not need to see.
- Compare credentials with secrets.compare_digest when you protect docs with a password.

---

## 10. Real Company Usage

The FastAPI documentation itself has sections on turning off docs and on extending OpenAPI with a custom function and on serving Swagger UI assets yourself. These are the official patterns used in this lesson.

ReDoc supports vendor extensions such as x-logo and x-tagGroups in the schema. Teams use them to brand the reference page without touching any HTML.

Internal tooling teams often keep docs on a private network or behind single sign on instead of turning them off. That keeps the docs useful for new joiners while keeping them off the public internet.

---

## 11. Hands-on Project

This project combines everything. Docs exist only outside production. In staging they sit behind HTTP Basic login. The schema carries a logo and Swagger UI starts collapsed. Save it as cd11.py.

```python
import os
import secrets
from fastapi import Depends, FastAPI, HTTPException, status
from fastapi.openapi.docs import get_redoc_html, get_swagger_ui_html
from fastapi.openapi.utils import get_openapi
from fastapi.security import HTTPBasic, HTTPBasicCredentials

ENVIRONMENT = os.getenv("ENVIRONMENT", "development")
DOCS_USER = os.getenv("DOCS_USER", "team")
DOCS_PASSWORD = os.getenv("DOCS_PASSWORD", "change-me")

app = FastAPI(title="Internal Payments API", version="1.0.0", docs_url=None, redoc_url=None, openapi_url=None)
security = HTTPBasic()

def check_docs_access(credentials: HTTPBasicCredentials = Depends(security)):
    user_ok = secrets.compare_digest(credentials.username.encode(), DOCS_USER.encode())
    password_ok = secrets.compare_digest(credentials.password.encode(), DOCS_PASSWORD.encode())
    if not (user_ok and password_ok):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Wrong docs credentials",
            headers={"WWW-Authenticate": "Basic"},
        )

@app.get("/health")
def health_check():
    return {"status": "ok"}

if ENVIRONMENT != "production":

    @app.get("/openapi.json", include_in_schema=False, dependencies=[Depends(check_docs_access)])
    def openapi_json():
        schema = get_openapi(title=app.title, version=app.version, routes=app.routes)
        schema["info"]["x-logo"] = {"url": "/static/logo.png"}
        return schema

    @app.get("/docs", include_in_schema=False, dependencies=[Depends(check_docs_access)])
    def swagger_docs():
        return get_swagger_ui_html(
            openapi_url="/openapi.json",
            title="Payments API Docs",
            swagger_ui_parameters={"docExpansion": "none", "persistAuthorization": True},
        )

    @app.get("/redoc", include_in_schema=False, dependencies=[Depends(check_docs_access)])
    def redoc_docs():
        return get_redoc_html(openapi_url="/openapi.json", title="Payments API Reference")
```

Run it with uvicorn cd11:app and open /docs. The browser asks for a username and password. Wrong details get a 401 and team with change-me opens the branded page. Restart with ENVIRONMENT=production and /docs and /openapi.json now return 404 while /health still returns status ok. Set DOCS_USER and DOCS_PASSWORD to real values before you deploy.

---

## 12. Production Tips & Debugging

- If a client generator suddenly fails check whether openapi_url was turned off in that environment.
- If your schema edits do not show up remember the schema is cached in app.openapi_schema. Restart the server after changing custom_openapi.
- If the logo does not appear on /docs that is expected. x-logo is read only by ReDoc.

> **Common mistake**
> 
> Setting docs_url=None and redoc_url=None but forgetting openapi_url=None. The pages are gone yet the full schema with every route is still public at /openapi.json.

---

## 13. Summary

FastAPI lets you hide or protect the docs per environment and edit the generated schema and change the docs pages using only constructor arguments and a few helper functions.

- docs_url redoc_url and openapi_url control which documentation routes exist.
- A custom openapi function adds description contact and logo details to the schema.
- Protect staging docs with a login and turn them off in production through one environment variable.
- This completes Module 31. The next module covers Testing which checks that an application actually behaves correctly.

