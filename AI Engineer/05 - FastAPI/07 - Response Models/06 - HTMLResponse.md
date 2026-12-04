# HTMLResponse

*AI Engineer › FastAPI › Response Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/htmlresponse

Not every endpoint needs to return JSON. HTMLResponse lets an endpoint send back an actual HTML page that a browser renders directly.

FastAPI is primarily used for JSON APIs but real cases still exist like a simple status page or a rendered email preview where HTML fits better.

![An HTML string returned through HTMLResponse a browser rendering it as a page](../images/htmlresponse/1786054298302-315834703.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building an internal admin tool wanted a simple health status page a human could open directly in a browser and read at a glance not another JSON endpoint meant for machines. Returning HTMLResponse with a small styled HTML string gave them exactly that a readable page without needing a separate frontend framework for something this small.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some endpoints are meant to be viewed directly by a human in a browser not consumed by other software and JSON is not the right format for that.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> HTMLResponse sends back real HTML with the correct content type so a browser renders it as a page instead of showing raw text.

---

## 2. Core Concepts

### 2.1 Setting the right content type

HTMLResponse sets the Content-Type header to text/html; charset=utf-8 which tells the browser to render the body as a page instead of showing raw text.

### 2.2 Content is a plain string

The content passed to HTMLResponse is a plain Python string containing HTML markup built however you choose. There are two ways to use it. Set response_class=HTMLResponse on the decorator and return the string or return HTMLResponse(content=page) yourself when you also want to choose the status code or headers. The decorator form also tells the generated docs that the endpoint returns text/html.

### 2.3 Not a templating engine by itself

HTMLResponse alone does not do templating. It just sends whatever string you give it. Jinja2 is the usual partner for dynamic pages and FastAPI ships a Jinja2Templates helper in fastapi.templating once you have a folder of template files.

### 2.4 When HTML fits

Status pages simple internal dashboards and preview endpoints are common real cases for HTMLResponse in an otherwise JSON-focused API.

| Response Type | Content-Type |
|---|---|
| JSONResponse | application/json |
| HTMLResponse | text/html |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow returning HTML**
> 
> - Build the HTML content as a plain string or render it from a template.
> - Pass that string as content to HTMLResponse.
> - Return the HTMLResponse instance from the endpoint.
> - A browser visiting that URL renders it as an actual page.

![JSONResponse setting Content-Type to application/json HTMLResponse setting it to text/html](../images/htmlresponse/1786054300475-710695543.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A small status page and an email content preview are two common uses for HTMLResponse inside a mostly JSON API.

![HTMLResponse used for a status page and for an email preview endpoint](../images/htmlresponse/1786054302112-997354043.png)

---

## 5. Examples

### 5.1 A simple example

A minimal status page endpoint returning a small HTML string with the current service state.

```python
import html
from fastapi import FastAPI
from fastapi.responses import HTMLResponse
from fastapi.testclient import TestClient

app = FastAPI()

service_state = {"database": "up", "payments": "degraded"}

@app.get("/status")
def status_page(note: str = ""):
    rows = "".join(f"<li>{name}: {state}</li>" for name, state in service_state.items())
    safe_note = html.escape(note)
    page = f"<html><body><h1>Service status</h1><ul>{rows}</ul><p>{safe_note}</p></body></html>"
    return HTMLResponse(content=page, status_code=200)

client = TestClient(app)
r = client.get("/status", params={"note": "<script>alert(1)</script>"})
print(r.headers["content-type"])
print(r.text)
```

Output

```text
text/html; charset=utf-8
<html><body><h1>Service status</h1><ul><li>database: up</li><li>payments: degraded</li></ul><p>&lt;script&gt;alert(1)&lt;/script&gt;</p></body></html>
```

The page is built from live data and returned with HTMLResponse directly. The note comes from the query string so html.escape turns the script tag into harmless text before it reaches the browser. TestClient from fastapi.testclient calls the app in process without starting a server. The Testing module covers it fully.

### 5.2 A slightly bigger example

An email preview endpoint returning the exact HTML content that would be sent in a real email for internal review.

```python
from fastapi import FastAPI
from fastapi.responses import HTMLResponse
from fastapi.testclient import TestClient
from jinja2 import Environment

app = FastAPI()
env = Environment(autoescape=True)

email_template = env.from_string(
    "<html><body>"
    "<p>Hi {{ name }},</p>"
    "<p>Your order {{ order_id }} of Rs {{ amount }} has been shipped.</p>"
    "</body></html>"
)

@app.get("/preview/shipping-email", response_class=HTMLResponse)
def preview_shipping_email(name: str = "Sneha"):
    return email_template.render(name=name, order_id="ORD-2041", amount=1299)

client = TestClient(app)
print(client.get("/preview/shipping-email").text)
print(client.get("/preview/shipping-email", params={"name": "<b>Raj</b>"}).text)
```

Output

```text
<html><body><p>Hi Sneha,</p><p>Your order ORD-2041 of Rs 1299 has been shipped.</p></body></html>
<html><body><p>Hi &lt;b&gt;Raj&lt;/b&gt;,</p><p>Your order ORD-2041 of Rs 1299 has been shipped.</p></body></html>
```

A Jinja2 Environment with autoescape=True fills the template and escapes every value for you. That is why the bold tag in the second name shows up as text and not as markup. Install Jinja2 with pip install jinja2 if it is not already present.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A marketing team at a SaaS company built an internal endpoint returning HTMLResponse with a rendered preview of an email campaign before it went out. This let non-technical team members open a link directly in their browser and review the exact HTML the email would contain without needing a separate preview tool.

---

## 6. Code Implementation

A simple status page endpoint returning HTML directly.

```python
from fastapi import FastAPI
from fastapi.responses import HTMLResponse

app = FastAPI()

@app.get("/status", response_class=HTMLResponse)
def status_page():
    return """
    <html>
        <head><title>Service Status</title></head>
        <body>
            <h1>All systems operational</h1>
        </body>
    </html>
    """
```

---

## 7. Libraries & Ecosystem

- Starlette providing the HTMLResponse class FastAPI builds on.
- Jinja2 commonly paired with HTMLResponse for dynamic template-driven HTML.
- fastapi.responses the module exposing HTMLResponse for import.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets a mostly JSON API still serve useful human-facing pages when needed.
- Sets the correct content type automatically so browsers render it properly.
- Simple to use for small static pages with no extra dependencies.

### 8.2 Limitations

- Not a templating engine on its own dynamic content needs manual string building or a separate templating tool.
- Manually building HTML strings does not scale well for complex pages.
- A full frontend application is a much better fit than growing HTMLResponse usage for anything beyond simple pages.

### 8.3 Alternatives to consider

For anything beyond a few simple pages a proper templating engine like Jinja2 or a separate dedicated frontend fits better than hand-built HTML strings.

---

## 9. Best Practices

- Reserve HTMLResponse for small simple human-facing pages inside an otherwise JSON API.
- Use a templating engine once HTML content grows beyond a few static lines.
- Keep HTML endpoints clearly separate from the JSON API surface to avoid confusing API consumers.

---

## 10. Real Company Usage

Internal admin tools commonly use HTMLResponse for simple status and health check pages.

Marketing and communications teams use HTMLResponse endpoints for previewing email or notification content.

Documentation and onboarding tools occasionally use HTMLResponse for small self-contained internal pages.

---

## 11. Hands-on Project

Here is a working status page endpoint returning HTML directly viewable in a browser.

```python
from fastapi import FastAPI
from fastapi.responses import HTMLResponse
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/status", response_class=HTMLResponse)
def status_page():
    return """
    <html>
        <head><title>Service Status</title></head>
        <body>
            <h1>All systems operational</h1>
        </body>
    </html>
    """

@app.get("/status-json")
def status_json():
    return {"status": "All systems operational"}

client = TestClient(app)
print(client.get("/status").headers["content-type"])
print(client.get("/status-json").headers["content-type"])
print(list(app.openapi()["paths"]["/status"]["get"]["responses"]["200"]["content"]))
```

Output

```text
text/html; charset=utf-8
application/json
['text/html']
```

The two content types show the whole difference between the endpoints. The last line shows that response_class also tells the generated docs this route returns text/html. Now run the app with uvicorn and open /status and /status-json in a browser. The first renders as a page and the second shows raw JSON.

---

## 12. Production Tips & Debugging

- If HTML shows up as raw text instead of rendering confirm HTMLResponse or response_class is being used.
- Escape any user-provided data inserted into an HTML string with html.escape or an autoescaping template to block injected markup and scripts.
- Move to a proper templating engine the moment string building starts feeling unwieldy.

> **Common mistake**
> 
> Inserting raw unescaped user input directly into an HTML string creating a real risk of injecting unintended markup or scripts into the rendered page.

---

## 13. Summary

HTMLResponse returns real HTML with the correct content type letting a browser render it as a page rather than displaying raw text.

- It fits small human-facing pages inside a mostly JSON API.
- Pair it with a templating engine once content grows beyond simple static strings.
- The next topic covers PlainTextResponse for returning plain unformatted text.

