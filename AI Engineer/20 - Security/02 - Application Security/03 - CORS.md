# CORS

*AI Engineer › Security › Application Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/security/cors

Sanitization covered in the previous lesson made untrusted content safe to use. This lesson covers CORS Cross-Origin Resource Sharing the browser rule set that decides when JavaScript on one website may read responses from your API on another origin.

![A browser page from one website trying to call an API on a different website CORS rules deciding whether the browser should allow that cross-site request only explicitly trusted websites can successfully call your API](../images/cors/1785975883453-698044372.png)

*This is exactly what CORS controls: whether a browser should allow a request from one website to reach an API on a different website.*

---

## 1. Introduction

### 1.1 What is it?

Browsers follow the Same-Origin Policy: by default JavaScript on one origin cannot read responses from a different origin. CORS Cross-Origin Resource Sharing is a set of HTTP headers that lets your server relax that rule for chosen origins such as your own frontend on app.example.com calling api.example.com.

### 1.2 Why does it exist?

Sanitization covered in the previous lesson cleaned the content of input. CORS exists for a different reason. Modern apps often put the frontend and the API on different origins. The Same-Origin Policy would block the frontend from reading API responses so CORS gives the server a safe and explicit way to say which other origins it trusts.

### 1.3 Why should you learn it?

Almost every AI product has a browser frontend calling a backend API so you will configure CORS early. A wrong setting either breaks your own app with confusing browser errors or lets any website read your users' private data. You also need to know what CORS does not do: it does not stop requests from being sent and it does not protect against curl or server side scripts.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of the browser as a careful office assistant. When a page from one company asks it to fetch a letter from another company's office the assistant will fetch it but will hand it over only if that office has written "you may give this to them" on the envelope. CORS headers are that note written by your API.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's API read the Origin header of each request and copied it back into Access-Control-Allow-Origin with credentials allowed. That meant any website a logged-in user visited could read that user's chat history from the API. Replacing the copy back with a fixed allowlist of their own frontends closed the gap.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Sanitization covered in the previous lesson cleans content you have already received. CORS works at a different layer: it controls whether a script running on another website is allowed to read your API's response inside the user's browser.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Origin | The combination of scheme host and port such as https://app.example.com:443 |
| Same-Origin Policy | The browser default that blocks a page from reading responses from a different origin |
| Access-Control-Allow-Origin | The response header naming the origin allowed to read the response or * for any origin |
| Preflight request | An automatic OPTIONS request the browser sends before non-simple requests such as JSON POSTs or requests with an Authorization header |
| Credentials | Cookies or HTTP authentication sent with a cross-origin request. Allowed only when the server sends Access-Control-Allow-Credentials: true with an exact origin |

### 3.2 Fundamental principles

CORS does not add protection. The Same-Origin Policy is the protection and CORS is a controlled way to relax it. Every CORS rule you add widens who can read your responses in a browser so allow only the origins you actually need. Enforcement happens in the browser: the server only sends headers.

![Sanitization covered in the previous lesson cleaning dangerous content inside input compared with CORS controlling which external websites are even allowed to call your API at all](../images/cors/1785975885628-430626678.png)

*This comparison shows exactly how CORS addresses access control a distinct concern from content cleaning.*

### 3.3 Important components

- The Origin request header sent automatically by the browser.
- Response headers: Access-Control-Allow-Origin Allow-Methods Allow-Headers Allow-Credentials and Max-Age.
- The preflight OPTIONS request that asks permission before non-simple requests.
- Vary: Origin so caches do not serve one origin's CORS headers to another.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - JavaScript on https://app.example.com calls https://api.example.com and the browser adds an Origin header.
> - For a non-simple request such as a JSON POST the browser first sends an OPTIONS preflight asking which methods and headers are allowed.
> - The server replies with CORS headers listing the allowed origin methods and headers.
> - If the headers match the browser sends the real request and lets the page read the response. If not the browser blocks the page from reading it and shows a CORS error in the console.

### 4.2 Internal processing

The browser compares the Origin of the calling page with the CORS headers returned by the API. Simple requests such as a plain GET are sent straight away and the browser only hides the response if the headers do not match. Non-simple requests wait for a successful preflight first. The server itself never blocks anything because of CORS unless you add separate checks.

![A browser page from a different origin tries to call your API the browser checking your API's CORS headers before allowing the request checking if your API's CORS configuration explicitly allows this requesting origin the browser allowing the cross-site request to proceed normally if yes the browser blocking the request before it ever reaches your API if no](../images/cors/1785975887486-215369811.png)

*This flow is exactly the practical process behind letting a browser decide whether a cross-site request should be allowed.*

### 4.3 Data flow

CORS matters because it is the official way to let your own frontend on another origin use your API while keeping other websites out of your users' data. It complements Sanitization covered in the previous lesson by controlling who can read responses rather than what the content is.

![Why CORS matters for controlling cross-site access directly including without CORS rules any website being able to attempt to call your API from a user's browser giving explicit fine-grained control over which external origins are trusted and complementing Sanitization covered in the previous lesson by controlling access rather than content](../images/cors/1785975889425-466052673.png)

*Recognizing these benefits together is exactly why CORS matters as an access-control layer distinct from content sanitization.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A browser page from another origin calls the API. The CORS layer at the server or API gateway compares the Origin header with a configured allowlist. Allowed origins receive matching CORS headers and the browser lets the page read the response. Other origins receive no CORS headers and the browser keeps the response hidden from the page.

![A cross-origin request arriving from a browser running code from another website the server checking the request's origin against its configured allowed list allowed origins receiving permissive CORS headers enabling the request untrusted origins receiving no such permission and the browser blocking the call](../images/cors/1785975891311-986978380.png)

*This end-to-end view is exactly how CORS lets a server explicitly control which external origins can successfully call its API.*

### 5.2 Component interaction

- The next lesson covers CSRF which deals with the requests that still reach your server even when CORS hides the response.
- It complements Sanitization covered in the previous lesson addressing who can read responses rather than content.
- API Authentication in Module 5 decides who the caller is which CORS cannot do.

### 5.3 Scalability considerations

Preflight requests add an extra round trip. Set Access-Control-Max-Age so browsers cache the preflight result for a few minutes and keep frequently called endpoints as simple requests where that is safe.

### 5.4 Where it fits in production

CORS configuration usually sits in the web framework middleware or at the API gateway such as AWS API Gateway or an Nginx proxy. It must also handle OPTIONS requests before authentication checks because browsers do not send credentials on preflights.

---

## 6. Examples

### 6.1 Beginner example

Two URLs share an origin only if scheme host and port all match. The example checks a few pages against an API URL. Only the first one is same origin and every other one would need CORS to read API responses.

```python
from urllib.parse import urlsplit

DEFAULT_PORTS = {"http": 80, "https": 443}

def origin_of(url):
    parts = urlsplit(url)
    return (parts.scheme, parts.hostname, parts.port or DEFAULT_PORTS[parts.scheme])

def same_origin(a, b):
    return origin_of(a) == origin_of(b)

if __name__ == "__main__":
    api = "https://api.example.com/v1/chat"
    for page in ["https://api.example.com/docs",
                 "https://app.example.com/home",
                 "http://api.example.com/docs",
                 "https://api.example.com:8443/docs"]:
        print(f"{page:38} same origin as API: {same_origin(page, api)}")

# Output:
# https://api.example.com/docs           same origin as API: True
# https://app.example.com/home           same origin as API: False
# http://api.example.com/docs            same origin as API: False
# https://api.example.com:8443/docs      same origin as API: False
```

### 6.2 Intermediate example

A quick audit of response headers catches the most common misconfigurations: allowing an untrusted origin to read responses allowing null and forgetting Vary: Origin when the header changes per request.

```python
TRUSTED_ORIGINS = {"https://app.example.com"}

def audit_cors(response_headers):
    allow_origin = response_headers.get("Access-Control-Allow-Origin")
    with_credentials = response_headers.get("Access-Control-Allow-Credentials") == "true"
    problems = []
    if allow_origin == "*" and with_credentials:
        problems.append("browsers reject * together with credentials")
    if allow_origin == "null":
        problems.append("null origin allowed which sandboxed iframes and local files can send")
    elif allow_origin not in (None, "*") and allow_origin not in TRUSTED_ORIGINS:
        problems.append(f"untrusted origin {allow_origin} may read responses")
    if allow_origin not in (None, "*") and "Origin" not in response_headers.get("Vary", ""):
        problems.append("missing Vary: Origin so caches may mix up origins")
    return problems or ["looks fine"]

if __name__ == "__main__":
    reflected = {"Access-Control-Allow-Origin": "https://evil.test",
                 "Access-Control-Allow-Credentials": "true"}
    allowlisted = {"Access-Control-Allow-Origin": "https://app.example.com",
                   "Access-Control-Allow-Credentials": "true", "Vary": "Origin"}
    print("Reflecting server:", audit_cors(reflected))
    print("Allowlist server: ", audit_cors(allowlisted))

# Output:
# Reflecting server: ['untrusted origin https://evil.test may read responses', 'missing Vary: Origin so caches may mix up origins']
# Allowlist server:  ['looks fine']
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In 2016 security researcher James Kettle of PortSwigger showed that many websites including bitcoin exchanges reflected any Origin header back with credentials allowed. Any malicious page could then read logged-in users' private data such as API keys. Checks for these CORS misconfigurations are now a standard part of web security testing.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a real configuration using FastAPI's CORSMiddleware tested with TestClient. It allows only the app's own frontend and shows what the server returns for a trusted and an untrusted origin.

```python
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.testclient import TestClient

app = FastAPI()
app.add_middleware(
    CORSMiddleware,
    allow_origins=["https://app.example.com"],
    allow_credentials=True,
    allow_methods=["GET", "POST"],
    allow_headers=["Authorization", "Content-Type"],
    max_age=600,
)

@app.post("/chat")
def chat(payload: dict):
    return {"reply": f"You said: {payload.get('message', '')}"}

client = TestClient(app)

def preflight(origin):
    response = client.options("/chat", headers={
        "Origin": origin,
        "Access-Control-Request-Method": "POST",
        "Access-Control-Request-Headers": "content-type",
    })
    return response.status_code, response.headers.get("access-control-allow-origin")

if __name__ == "__main__":
    print("Preflight from app:     ", preflight("https://app.example.com"))
    print("Preflight from attacker:", preflight("https://evil.test"))
    response = client.post("/chat", json={"message": "hi"}, headers={"Origin": "https://evil.test"})
    print("Direct POST from attacker origin:", response.status_code, response.json(),
          "| allow-origin header:", response.headers.get("access-control-allow-origin"))

# Output:
# Preflight from app:      (200, 'https://app.example.com')
# Preflight from attacker: (400, None)
# Direct POST from attacker origin: 200 {'reply': 'You said: hi'} | allow-origin header: None
```

### 7.2 Code explanation

- allow_origins lists exact origins. allow_credentials=True lets the browser send cookies which is only valid with explicit origins not *.
- The preflight from the trusted origin gets status 200 and an Access-Control-Allow-Origin header naming it.
- The preflight from the untrusted origin is rejected with 400 and no CORS header so a browser would never send the real request.
- The direct POST shows the key limit of CORS. The server still ran the handler and returned 200. Only the missing header tells a browser to hide the response. A script or curl would see it anyway.

### 7.3 Best coding practices

- Use an explicit allowlist of exact trusted origins rather than * or reflecting the Origin header.
- Never combine credentials with a wildcard or an unchecked reflected origin.
- Send Vary: Origin when the allowed origin changes per request.
- Review and update the allowed origins list as frontends and partners change.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- FastAPI and Starlette CORSMiddleware for Python APIs.
- django-cors-headers for Django and flask-cors for Flask.
- The cors package for Express in Node.js.

### 8.2 Frameworks

API gateways and proxies such as AWS API Gateway Nginx and Cloudflare can add CORS headers in front of any backend. Object storage such as Amazon S3 has its own CORS configuration for files loaded by browsers.

### 8.3 Tools

The browser developer tools Network tab shows the preflight and the CORS headers and the console explains exactly which header was missing. curl with an Origin header is a quick way to check what your server returns.

### 8.4 When to use each

Use Sanitization covered in the previous lesson to clean received content. Use CORS to decide which other origins may read your responses in a browser. Use authentication to decide who the caller is and CSRF protection to stop unwanted state changes.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Lets a frontend on a different origin use your API safely.
- Gives precise control over which origins methods and headers are allowed.
- Keeps other websites from reading logged-in users' data through their browsers.

### 9.2 Drawbacks

- CORS is enforced only by browsers so curl scripts and servers ignore it completely.
- It does not stop a cross-origin request from reaching the server. Simple requests still run even when the response is hidden.
- Misconfiguration is easy and an overly permissive setting removes the Same-Origin Policy's protection.

### 9.3 Trade-offs

CORS trades some configuration effort and an extra preflight round trip for safely sharing an API with chosen browser origins.

### 9.4 Common mistakes

- Using a wildcard or reflecting the Origin header for an API that relies on cookies.
- Treating CORS as authentication and assuming non-browser clients are blocked.
- Allowing the null origin or matching origins with a loose pattern like anything ending in example.com which also matches evil-example.com.

---

## 10. Best Practices

### 10.1 Industry standards

CORS is defined in the WHATWG Fetch standard. Industry practice uses an exact allowlist of trusted origins rather than a wildcard and keeps credentialed CORS to the smallest set of origins.

### 10.2 Optimization techniques

Combine CORS with proper authentication since CORS alone does not verify a request's identity. Cache preflights with Access-Control-Max-Age.

### 10.3 Performance recommendations

Keep the allowed origins list well-maintained and reviewed regularly as trusted partners change.

---

## 11. Real Company Usage

### 11.1 WHATWG Fetch standard

The CORS protocol is specified in the WHATWG Fetch standard which every major browser implements. MDN Web Docs explains it in detail for developers.

### 11.2 PortSwigger

PortSwigger's research on CORS misconfigurations and its free Web Security Academy labs are widely used to learn how origin reflection and null origin bugs are exploited.

### 11.3 Amazon Web Services

AWS lets teams configure CORS rules on S3 buckets and on API Gateway so browser apps can load files and call APIs from other origins.

### 11.4 Anthropic and OpenAI SDKs

Anthropic's API enables browser CORS only when the client sends a header named anthropic-dangerous-direct-browser-access and the OpenAI JavaScript SDK needs a dangerouslyAllowBrowser option. Both names warn that calling an LLM API from the browser exposes your secret key so calls should go through your own backend.

### 11.5 FastAPI

FastAPI documents CORSMiddleware as the standard way to let a separate frontend call a FastAPI backend.

### 11.6 Production architecture

A typical production architecture keeps LLM provider keys on the backend configures an exact origin allowlist at the gateway or framework middleware handles preflights before authentication and uses CSRF protection and authentication for the actual security decisions.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Configure CORS for a FastAPI backend that serves a separate React or Next.js frontend.

### 12.2 Step-by-step implementation

1. List the exact origins that should call your API including local development such as http://localhost:3000.
2. Add CORSMiddleware with those origins and only the methods and headers you use.
3. Test with TestClient or curl sending an allowed Origin an untrusted Origin and a preflight request.
4. Open the frontend in a browser and confirm requests from the allowed origin work while a page served from another port shows a CORS error.

### 12.3 Production-ready approach

A production-ready approach keeps separate allowlists for development and production loads them from configuration and pairs CORS with authentication and CSRF protection.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a wildcard or development origin such as localhost left in the production configuration. Another is an authentication middleware that rejects the OPTIONS preflight which makes every request from the frontend fail.

### 13.2 Debugging techniques

When a legitimate frontend is blocked open the browser console. Check that the origin matches exactly including scheme and port and that the preflight allows the method and every custom header such as Authorization.

### 13.3 Monitoring

Monitor preflight failures and requests with unexpected Origin headers which can reveal a misconfiguration or a probing attacker.

### 13.4 Logging

Log the Origin header for rejected preflights to help debug configuration changes.

### 13.5 Security

Never put LLM provider API keys in frontend code and rely on CORS to protect them. Anyone can read the key from the browser and call the provider directly where CORS does not apply.

### 13.6 Cost optimization

A tight CORS policy prevents other websites from using your users' sessions to read paid AI features or data.

---

## 14. Summary

### 14.1 Key takeaways

- The Same-Origin Policy blocks cross-origin reads and CORS lets your server relax it for chosen origins.
- Browsers enforce CORS. Servers and scripts ignore it and requests can still reach the server.
- Use exact origin allowlists and never combine credentials with a wildcard or reflected origin.

### 14.2 Important points to remember

- Use an explicit allowlist not a wildcard.
- Combine CORS with authentication and CSRF protection for real security.
- The next lesson covers CSRF which stops other websites from triggering unwanted actions with a user's session.

### 14.3 Quick revision

CORS lets your server tell browsers which other origins may read its responses relaxing the Same-Origin Policy only where needed. It is not authentication and it does not stop requests from being sent. The next lesson covers CSRF which stops other websites from triggering unwanted actions with a user's session.

