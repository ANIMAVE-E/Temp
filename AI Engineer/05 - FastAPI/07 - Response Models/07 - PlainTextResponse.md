# PlainTextResponse

*AI Engineer › FastAPI › Response Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/plaintextresponse

A plain string returned normally still gets wrapped as JSON quoted like a JSON string value. PlainTextResponse sends it back as raw text instead.

This matters for consumers that read the body as raw text such as an uptime monitor doing an exact keyword match a shell script comparing the body with OK or a legacy integration that does not parse JSON.

![A plain string sent through PlainTextResponse raw text with no JSON quoting](../images/plaintextresponse/1786054349838-571173893.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team had a cron job on an old server that ran curl against their health endpoint and compared the body with the exact text OK. Their FastAPI endpoint returned the string OK normally so the body was actually "OK" with quotes and the check failed every time even though the service was healthy. Switching the endpoint to PlainTextResponse sent the raw two letters and the check passed at once.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some consumers especially simple scripts and monitors expect raw plain text not a JSON encoded string. A quoting mismatch can make a healthy service look broken or hide a real outage behind a check that never matches.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> PlainTextResponse sends content as raw text with the correct content type avoiding any JSON string quoting.

---

## 2. Core Concepts

### 2.1 The JSON quoting difference

A plain string returned normally becomes a JSON string value wrapped in quotes. PlainTextResponse sends the raw text with no quotes at all.

### 2.2 Content type set to text/plain

PlainTextResponse sets Content-Type to text/plain; charset=utf-8 automatically telling any consumer to treat the body as plain text.

### 2.3 When this matters

Exact keyword checks in uptime monitors shell scripts that compare the body and legacy systems expecting unquoted text are the common cases where this distinction matters. Load balancers such as AWS ALB and Kubernetes HTTP probes look only at the status code so for them the status matters more than the body.

### 2.4 Not for structured data

PlainTextResponse fits unstructured text. Structured data even simple still belongs in a JSON response for consistency.

| Response Type | Body for the string OK |
|---|---|
| Normal dict/model return | "OK" (quoted as JSON) |
| PlainTextResponse | OK (raw unquoted) |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow returning plain text**
> 
> - Confirm the consumer expects raw unquoted text.
> - Build the plain string content.
> - Return it wrapped in PlainTextResponse.
> - The consumer receives text/plain content with no JSON quoting.

![OK as JSON coming out quoted OK as plain text coming out with no quotes at all](../images/plaintextresponse/1786054353392-345291940.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

robots.txt style endpoints and simple health check text are two of the most common real uses for PlainTextResponse.

![PlainTextResponse used for robots.txt style endpoints and simple health check text](../images/plaintextresponse/1786054351748-444912394.png)

---

## 5. Examples

### 5.1 A simple example

A health check endpoint returning the raw text OK with 200 or a plain reason with 503 using PlainTextResponse.

```python
from fastapi import FastAPI
from fastapi.responses import PlainTextResponse
from fastapi.testclient import TestClient

app = FastAPI()

state = {"db_connected": True}

@app.get("/health")
def health_check():
    if state["db_connected"]:
        return PlainTextResponse("OK")
    return PlainTextResponse("DB DOWN", status_code=503)

client = TestClient(app)
r = client.get("/health")
print(r.status_code, r.headers["content-type"], repr(r.text))
state["db_connected"] = False
r = client.get("/health")
print(r.status_code, repr(r.text))
```

Output

```text
200 text/plain; charset=utf-8 'OK'
503 'DB DOWN'
```

The endpoint returns PlainTextResponse directly so it can choose 503 when the database is down. Status based checks see the 503 and keyword checks see a body that is no longer OK. TestClient from fastapi.testclient calls the app in process without starting a server. The Testing module covers it fully.

### 5.2 A slightly bigger example

A robots.txt style endpoint returning multi-line plain text rules for web crawlers.

```python
from fastapi import FastAPI
from fastapi.responses import PlainTextResponse
from fastapi.testclient import TestClient

app = FastAPI()

blocked_paths = ["/admin", "/checkout", "/api/internal"]

@app.get("/robots.txt", response_class=PlainTextResponse)
def robots():
    lines = ["User-agent: *"]
    lines += [f"Disallow: {path}" for path in blocked_paths]
    lines.append("Sitemap: https://shop.example.com/sitemap.xml")
    return "\n".join(lines)

client = TestClient(app)
print(client.get("/robots.txt").text)
```

Output

```text
User-agent: *
Disallow: /admin
Disallow: /checkout
Disallow: /api/internal
Sitemap: https://shop.example.com/sitemap.xml
```

The rules are built from a Python list and joined with newlines. A crawler reads this file line by line so the newlines must stay real newlines. A normal JSON return would have sent them as escaped \n characters inside one quoted string.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team running many small services gave every health endpoint the same contract. PlainTextResponse with the body OK and status 200 when healthy and a short plain reason with status 503 when a dependency was down. Their status code based load balancer checks and their keyword based uptime monitor then agreed with each other and one service that had been returning a quoted JSON string stopped raising false alarms in the monitor.

---

## 6. Code Implementation

A health check endpoint and a robots.txt endpoint both using PlainTextResponse.

```python
from fastapi import FastAPI
from fastapi.responses import PlainTextResponse

app = FastAPI()

@app.get("/health", response_class=PlainTextResponse)
def health_check():
    return "OK"

@app.get("/robots.txt", response_class=PlainTextResponse)
def robots():
    return "User-agent: *\nDisallow: /admin"
```

---

## 7. Libraries & Ecosystem

- Starlette providing the PlainTextResponse class FastAPI builds on.
- fastapi.responses the module exposing PlainTextResponse for import.
- Uptime monitors with keyword checks and simple shell or cron scripts which are often the real consumers that compare the raw body.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Avoids a real JSON quoting mismatch for consumers expecting raw text.
- Sets the correct content type automatically for plain text consumers.
- Simple no extra formatting needed for unstructured content.

### 8.2 Limitations

- Not suitable for structured data that should stay as JSON for consistency.
- Easy to overlook when the difference between quoted and unquoted text is not immediately obvious during testing.
- Loses the automatic documentation benefits a typed JSON response gets in the generated docs.

### 8.3 Alternatives to consider

If a consumer can accept JSON a small typed model stays more consistent with the rest of the API than switching to plain text.

---

## 9. Best Practices

- Use PlainTextResponse specifically when a consumer requires raw unquoted text.
- Standardize health check responses across services to avoid this exact quoting mismatch.
- Keep plain text endpoints clearly separate from the structured JSON parts of the API.

---

## 10. Real Company Usage

Health endpoints that answer a plain OK with a 200 or a short reason with a 503 are a common pattern because both status based load balancers and keyword based monitors can read them.

robots.txt and similar crawler-facing endpoints are commonly implemented with PlainTextResponse.

Legacy system integrations sometimes require PlainTextResponse to match an older non-JSON expectation.

---

## 11. Hands-on Project

Here is a working health check and robots.txt endpoint using PlainTextResponse.

```python
from fastapi import FastAPI
from fastapi.responses import PlainTextResponse
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/health", response_class=PlainTextResponse)
def health_check():
    return "OK"

@app.get("/health-json")
def health_check_json():
    return "OK"

@app.get("/robots.txt", response_class=PlainTextResponse)
def robots():
    return "User-agent: *\nDisallow: /admin"

client = TestClient(app)
for path in ("/health", "/health-json"):
    r = client.get(path)
    print(path, r.headers["content-type"], r.content)
print(client.get("/health").text == "OK")
```

Output

```text
/health text/plain; charset=utf-8 b'OK'
/health-json application/json b'"OK"'
True
```

r.content shows the raw bytes on the wire. The plain text endpoint sends two bytes OK while the normal return sends four bytes with the quotes and a JSON content type. The last line is the exact comparison a monitoring script would do and it passes only for the PlainTextResponse version.

---

## 12. Production Tips & Debugging

- If an external tool cannot parse a health check response check whether it is receiving quoted JSON instead of plain text.
- Standardize on PlainTextResponse across every health check endpoint in a fleet of services.
- Test the raw response body directly not just the parsed value to catch a quoting mismatch.

> **Common mistake**
> 
> Returning a plain string normally for a health check endpoint not realizing infrastructure tooling was receiving a quoted JSON string instead of the raw text it expected.

---

## 13. Summary

PlainTextResponse sends content as raw text avoiding the JSON quoting a normal string return would add.

- It fits health checks and other infrastructure-facing endpoints expecting unquoted text.
- Structured data should still stay as JSON for consistency with the rest of the API.
- The next topic covers RedirectResponse for sending a client to a different URL entirely.

