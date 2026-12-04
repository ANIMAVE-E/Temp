# Request Headers

*AI Engineer › FastAPI › Headers & Cookies* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/request-headers

This topic focuses purely on reading incoming request headers well covering multi-value headers and a handful of standard ones worth knowing by name.

Beyond the basics headers can repeat and FastAPI quietly renames parameters for you. Knowing a handful of standard headers by name goes a long way in real applications.

![An Accept-Language header read through a Header parameter used to pick a response language](../images/request-headers/1786056676675-993806945.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a localized API read the Accept-Language header to decide which language to respond in. Their first version took only the text before the first comma. It broke for browsers that send a list such as fr-FR,hi;q=0.9 because French was not supported and Hindi was never considered. Parsing the q weights and falling back to English only when nothing matched fixed it without adding a separate language query parameter.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Standard HTTP headers already carry useful client information. Reinventing that through custom parameters duplicates what the protocol provides and every client then has to learn your custom rule.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Reading request headers correctly including ones that can repeat lets an API respond appropriately to real client context.

---

## 2. Core Concepts

### 2.1 Standard headers worth knowing

Authorization carries credentials such as a Bearer token. Accept-Language lists the languages the client prefers. User-Agent names the calling software such as a browser or curl/8.7.1. X-Request-ID is a widely used custom header for tracing one request across services.

### 2.2 Headers that can repeat

Some headers can appear several times in one request. Typing the parameter as list[str] collects every value in order. Typed as a plain str FastAPI gives you only the first value. A header sent once with commas such as X-Tag: python, fastapi stays one string in the list and you split it yourself if needed.

### 2.3 Case insensitivity and underscore conversion

HTTP header names are case insensitive so Content-Type and content-type are the same header. Python names cannot contain hyphens so FastAPI converts underscores in the parameter name to hyphens. The parameter user_agent reads User-Agent and x_request_id reads X-Request-ID. Pass convert_underscores=False to Header only in the rare case where the header really contains an underscore.

### 2.4 Optional versus required headers

A default value makes a header optional exactly like any other typed parameter. Leaving out the default makes it required and a request without it gets a 422 error naming the missing header.

| Header | Common Use |
|---|---|
| Authorization | Carries a token or credentials such as Bearer abc123 |
| Accept-Language | Client preferred languages with optional q weights |
| User-Agent | Identifies the calling client software |
| X-Request-ID | Custom id used to trace one request through logs |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow reading request headers well**
> 
> - Identify which standard or custom headers the endpoint needs.
> - Declare each as a Header parameter using the snake_case form of its name.
> - Give a default to optional headers and type repeating headers as list[str].
> - Parse structured values such as Accept-Language in a small helper.
> - Use the value to shape the response and fall back safely when it is missing.

![A header sent multiple times list of str collecting every value](../images/request-headers/1786056678647-55631123.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Authorization and Accept-Language and User-Agent are three common headers an API frequently reads.

![Common request headers Authorization Accept-Language and User-Agent](../images/request-headers/1786056680330-503776126.png)

---

## 5. Examples

### 5.1 A simple example

An endpoint reading User-Agent and a custom X-Request-ID header. The second call sends user-agent in lower case and no request id to show case insensitivity and the None default.

```python
from fastapi import FastAPI, Header
from fastapi.testclient import TestClient

app = FastAPI()


@app.get("/whoami")
def whoami(
    user_agent: str | None = Header(default=None),
    x_request_id: str | None = Header(default=None),
):
    return {"user_agent": user_agent, "request_id": x_request_id}


client = TestClient(app)
print(client.get("/whoami", headers={"User-Agent": "MyApp/2.1", "X-Request-ID": "req-42"}).json())
print(client.get("/whoami", headers={"user-agent": "curl/8.7.1"}).json())

# Output:
# {'user_agent': 'MyApp/2.1', 'request_id': 'req-42'}
# {'user_agent': 'curl/8.7.1', 'request_id': None}
```

### 5.2 A slightly bigger example

A greeting endpoint with a proper Accept-Language parser that respects q weights plus a repeating X-Tag header. The extra first-tag endpoint shows what a plain str parameter does with the same repeated header.

```python
from fastapi import FastAPI, Header
from fastapi.testclient import TestClient

app = FastAPI()

SUPPORTED_LANGUAGES = {"en", "hi", "ta"}


def pick_language(accept_language: str | None) -> str:
    if not accept_language:
        return "en"
    choices = []
    for part in accept_language.split(","):
        tag, _, params = part.strip().partition(";")
        weight = 1.0
        if params.strip().startswith("q="):
            try:
                weight = float(params.strip()[2:])
            except ValueError:
                weight = 0.0
        choices.append((weight, tag.split("-")[0].lower()))
    for weight, lang in sorted(choices, key=lambda c: c[0], reverse=True):
        if weight > 0 and lang in SUPPORTED_LANGUAGES:
            return lang
    return "en"


@app.get("/greeting")
def get_greeting(accept_language: str | None = Header(default=None)):
    greetings = {"en": "Hello", "hi": "Namaste", "ta": "Vanakkam"}
    return {"greeting": greetings[pick_language(accept_language)]}


@app.get("/tags")
def get_tags(x_tag: list[str] = Header(default=[])):
    return {"tags": x_tag}


@app.get("/first-tag")
def first_tag(x_tag: str | None = Header(default=None)):
    return {"tag": x_tag}


client = TestClient(app)
print(client.get("/greeting", headers={"Accept-Language": "fr-FR,ta;q=0.8,hi;q=0.9"}).json())
print(client.get("/greeting", headers={"Accept-Language": "de"}).json())
print(client.get("/greeting").json())

repeated = [("X-Tag", "python"), ("X-Tag", "fastapi"), ("X-Tag", "india")]
print(client.get("/tags", headers=repeated).json())
print(client.get("/first-tag", headers=repeated).json())
print(client.get("/tags", headers={"X-Tag": "python, fastapi"}).json())

# Output:
# {'greeting': 'Namaste'}
# {'greeting': 'Hello'}
# {'greeting': 'Hello'}
# {'tags': ['python', 'fastapi', 'india']}
# {'tag': 'python'}
# {'tags': ['python, fastapi']}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A multilingual news site used Accept-Language to choose a default language for a first visit and then let the user override it with an explicit setting. The header is a hint about preference and not a command so a saved user choice always wins over it.

---

## 6. Code Implementation

The greeting and tags endpoints on their own without the test calls.

```python
from fastapi import FastAPI, Header

app = FastAPI()

SUPPORTED_LANGUAGES = {"en", "hi", "ta"}


def pick_language(accept_language: str | None) -> str:
    if not accept_language:
        return "en"
    choices = []
    for part in accept_language.split(","):
        tag, _, params = part.strip().partition(";")
        weight = 1.0
        if params.strip().startswith("q="):
            try:
                weight = float(params.strip()[2:])
            except ValueError:
                weight = 0.0
        choices.append((weight, tag.split("-")[0].lower()))
    for weight, lang in sorted(choices, key=lambda c: c[0], reverse=True):
        if weight > 0 and lang in SUPPORTED_LANGUAGES:
            return lang
    return "en"


@app.get("/greeting")
def get_greeting(accept_language: str | None = Header(default=None)):
    greetings = {"en": "Hello", "hi": "Namaste", "ta": "Vanakkam"}
    return {"greeting": greetings[pick_language(accept_language)]}


@app.get("/tags")
def get_tags(x_tag: list[str] = Header(default=[])):
    return {"tags": x_tag}
```

---

## 7. Libraries & Ecosystem

- FastAPI Header the core mechanism for reading any incoming header standard or custom.
- Starlette request.headers a case insensitive mapping with getlist() for reading headers by hand inside middleware.
- RFC 9110 the HTTP Semantics standard defining headers like Accept-Language and its q weights.
- The automatically generated docs listing every declared header parameter.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Uses standard HTTP headers instead of reinventing the same information as custom parameters.
- Handles repeating headers cleanly with a simple list type.
- Case insensitivity and underscore conversion match how HTTP works and avoid subtle bugs.

### 8.2 Limitations

- Parsing complex standard headers like Accept-Language weighted values needs manual logic beyond simple reading.
- Not every client sends every standard header reliably always plan a sensible fallback.
- Custom headers need clear documentation since they are not universally recognized like standard ones.

### 8.3 Alternatives to consider

For complex header parsing like full Accept-Language negotiation keep the logic in a small helper function or use a tested parser such as parse_accept_header from the werkzeug package. Since FastAPI 0.115 you can also group related headers into a Pydantic model declared with Annotated[Model, Header()].

---

## 9. Best Practices

- Prefer standard headers over custom ones whenever a standard one already covers the need.
- Always provide a sensible default or fallback for optional headers.
- Use hyphens and not underscores in custom header names. Proxies such as nginx drop headers that contain underscores by default.
- Document any custom header clearly including its expected format.

---

## 10. Real Company Usage

Multilingual sites commonly read Accept-Language to choose the language of a first visit.

APIs that use Bearer tokens such as the GitHub and OpenAI APIs read credentials from the Authorization header.

Analytics and bot detection systems inspect User-Agent for basic client identification while treating it as easy to fake.

---

## 11. Hands-on Project

Here is a working greeting endpoint using Accept-Language and a tags endpoint reading a repeating header.

```python
from fastapi import FastAPI, Header

app = FastAPI()

SUPPORTED_LANGUAGES = {"en", "hi", "ta"}


def pick_language(accept_language: str | None) -> str:
    if not accept_language:
        return "en"
    choices = []
    for part in accept_language.split(","):
        tag, _, params = part.strip().partition(";")
        weight = 1.0
        if params.strip().startswith("q="):
            try:
                weight = float(params.strip()[2:])
            except ValueError:
                weight = 0.0
        choices.append((weight, tag.split("-")[0].lower()))
    for weight, lang in sorted(choices, key=lambda c: c[0], reverse=True):
        if weight > 0 and lang in SUPPORTED_LANGUAGES:
            return lang
    return "en"


@app.get("/greeting")
def get_greeting(accept_language: str | None = Header(default=None)):
    greetings = {"en": "Hello", "hi": "Namaste", "ta": "Vanakkam"}
    return {"greeting": greetings[pick_language(accept_language)]}


@app.get("/tags")
def get_tags(x_tag: list[str] = Header(default=[])):
    return {"tags": x_tag}


# Run with: uvicorn main:app --reload
# curl -H "Accept-Language: hi-IN,en;q=0.5" http://127.0.0.1:8000/greeting
# curl -H "X-Tag: a" -H "X-Tag: b" -H "X-Tag: c" http://127.0.0.1:8000/tags
```

Run the app and send the first curl command. Hindi is the top choice so the reply is Namaste. Change the header to fr-FR and confirm you get the English fallback. Then send the second command with X-Tag repeated three times and confirm all three values appear in the response.

---

## 12. Production Tips & Debugging

- If a header seems to capture only one value when several were sent confirm the parameter is typed as list[str].
- If a custom header never arrives behind a proxy check whether its name contains an underscore.
- Always test header reading with a missing header and not just a present one.
- Remember header name matching is case insensitive so do not depend on a specific casing.

> **Common mistake**
> 
> Typing a header parameter as a plain str when the client sends it several times. FastAPI silently keeps only the first value and drops the rest.

---

## 13. Summary

Reading request headers well means leveraging standard headers handling repeating values correctly and always planning a sensible fallback.

- list[str] collects every value for a header sent multiple times.
- Header names are case insensitive and FastAPI maps user_agent to User-Agent for you.
- The next topic covers Response Headers focused on setting outgoing headers well.

