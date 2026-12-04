# Trusted Host

*AI Engineer › FastAPI › Middleware* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/trusted-host

Every HTTP request carries a Host header that says which domain the client wants. The client fills in this header itself so an attacker can put any value there. Code that trusts it blindly can be tricked. TrustedHostMiddleware checks the Host header against an allow list and rejects every request whose host is not on it.

The previous topic HTTPS Redirect made sure requests arrive over HTTPS. This topic closes a quieter gap called Host header injection. It matters most when your app builds full URLs such as password reset links from the incoming request.

![A request carrying a Host header TrustedHostMiddleware only accepting genuinely allowed hosts](../images/trusted-host/1786057183872-48658149.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A security review of a FastAPI app found that password reset emails used `request.base_url` to build the link. The reviewer sent a reset request for a real user with the header `Host: attacker.net`. The email that reached the user said `http://attacker.net/reset?token=...`. If the user clicked it the secret token would go straight to the attacker. Adding TrustedHostMiddleware with an explicit list of real domains made the server answer such requests with 400 before any email was sent.

### 1.2 The business problem

> 💡 **The business problem**
> 
> The client controls the Host header. Any code that copies it into links or redirects or cache keys can be steered to an attacker domain. This leads to stolen reset tokens and poisoned caches and phishing links that come from your own trusted email address.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> TrustedHostMiddleware limits accepted Host values to a short known list. Anything else gets a 400 response so your endpoint code never sees a fake host.

---

## 2. Core Concepts

### 2.1 Why the Host header is client-controlled

HTTP/1.1 requires a Host header so one server can host many domains on one IP address. The server does not verify it. A browser sends the domain from the address bar but a script or curl can send anything. For example `curl -H "Host: attacker.net" https://your-api.com/` reaches your server with a fake host.

### 2.2 What can go wrong

In FastAPI `request.base_url` and `request.url` and `request.url_for()` are all built from the Host header. If you put them into password reset emails or redirect responses or cache keys an attacker can make those values point to their own domain. This class of bug is known as Host header injection.

### 2.3 allowed_hosts configuration

TrustedHostMiddleware takes `allowed_hosts` as a list of domain names. Any port in the Host header is ignored during the check so `localhost:8000` matches `localhost`. A request whose host is not in the list gets a plain text 400 response that says Invalid host header. The default value is `["*"]` which allows everything so adding the middleware without a list protects nothing.

### 2.4 Wildcard subdomains

A pattern that starts with `*.` such as `*.example.com` allows every subdomain at any depth. It matches `acme.example.com` and `beta.acme.example.com`. It does not match the bare `example.com` so list that separately if you need it. A star anywhere else in the pattern raises an error when the app starts.

### 2.5 The www redirect

The middleware has a `www_redirect` option that is on by default. If `www.example.com` is allowed and a request arrives for plain `example.com` the middleware does not reject it. It answers with a redirect to the www version instead.

| Host Header Value | TrustedHostMiddleware Behaviour |
|---|---|
| Exactly matches an allowed host (port ignored) | Request proceeds normally |
| Subdomain of a *. pattern | Request proceeds normally |
| Bare domain whose www version is allowed | 307 redirect to the www host when www_redirect is on |
| Anything else or a missing Host | 400 Invalid host header |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow restricting trusted hosts**
> 
> - List every domain the application should answer to including local development hosts.
> - Add TrustedHostMiddleware with that explicit allowed_hosts list.
> - For each request the middleware reads the Host header and drops the port.
> - A matching host passes through to your routes.
> - Any other host gets a 400 response before your endpoint code runs.

![TrustedHostMiddleware configured with an allowed_hosts list any other Host header rejected](../images/trusted-host/1786057187819-638508689.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Without this middleware an attacker can send a fake Host header and the application builds links and redirects with the wrong domain.

![An attacker sending a fake Host header with no trusted host check the app genuinely trusting the wrong host](../images/trusted-host/1786057186016-712163064.png)

In production the request usually passes through a load balancer or Nginx first. The proxy must forward the original Host header. In Nginx that means `proxy_set_header Host $host;`. Otherwise your app sees an internal name such as `127.0.0.1` and the middleware rejects every real request. Health checks from a load balancer often use the server IP as the host so they need to be allowed too or sent with the real domain.

---

## 5. Examples

### 5.1 A simple example

An app that answers only to `shop.example.com`. The test client sends one request with the real host and one with a fake host.

```python
from fastapi import FastAPI
from fastapi.middleware.trustedhost import TrustedHostMiddleware
from fastapi.testclient import TestClient

app = FastAPI()
app.add_middleware(TrustedHostMiddleware, allowed_hosts=["shop.example.com"])


@app.get("/")
def home():
    return {"message": "hello"}


client = TestClient(app, base_url="http://shop.example.com")
print(client.get("/").status_code, client.get("/").json())

evil = client.get("/", headers={"Host": "evil.com"})
print(evil.status_code, evil.text)

```

Output:

```text
200 {'message': 'hello'}
400 Invalid host header
```

### 5.2 A slightly bigger example

A multi tenant app where every customer gets a subdomain. The wildcard pattern allows all tenant subdomains and the endpoint reads the tenant name from the host. A tricky host such as `example.com.evil.net` is still rejected because it does not end with `.example.com`.

```python
from fastapi import FastAPI, Request
from fastapi.middleware.trustedhost import TrustedHostMiddleware
from fastapi.testclient import TestClient

app = FastAPI()
app.add_middleware(
    TrustedHostMiddleware,
    allowed_hosts=["example.com", "*.example.com"],
)


@app.get("/whoami")
def whoami(request: Request):
    host = request.url.hostname
    tenant = host.removesuffix(".example.com") if host != "example.com" else None
    return {"host": host, "tenant": tenant}


client = TestClient(app)
for host in ["example.com", "acme.example.com", "beta.acme.example.com", "example.com.evil.net"]:
    r = client.get("/whoami", headers={"Host": host})
    print(host, r.status_code, r.text)

```

Output:

```text
example.com 200 {"host":"example.com","tenant":null}
acme.example.com 200 {"host":"acme.example.com","tenant":"acme"}
beta.acme.example.com 200 {"host":"beta.acme.example.com","tenant":"beta.acme"}
example.com.evil.net 400 Invalid host header
```

Notice that `beta.acme.example.com` also passed. Wildcards match nested subdomains so check the tenant value before you use it.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Django has a built in ALLOWED_HOSTS setting for exactly this attack and refuses to run in production with an empty list. OWASP lists Host header injection in its Web Security Testing Guide. Many SaaS apps go one step further. They add TrustedHostMiddleware and they also build email links from a fixed `PUBLIC_BASE_URL` setting instead of from the request. A broken middleware list then cannot leak a reset token.

---

## 6. Code Implementation

An application that restricts accepted hosts and then builds a link from `request.base_url`. Because the middleware runs first the base URL can only contain one of the allowed hosts.

```python
from fastapi import FastAPI, Request
from fastapi.middleware.trustedhost import TrustedHostMiddleware

app = FastAPI()

app.add_middleware(
    TrustedHostMiddleware,
    allowed_hosts=["example.com", "*.example.com", "localhost"],
)


@app.get("/reset-link")
def build_reset_link(request: Request):
    return {"reset_url": f"{request.base_url}reset?token=abc123"}

```

FastAPI re-exports the middleware from `fastapi.middleware.trustedhost`. Importing it from `starlette.middleware.trustedhost` gives the same class.

---

## 7. Libraries & Ecosystem

- Starlette provides TrustedHostMiddleware and FastAPI re-exports it.
- Django has the same idea built in as the ALLOWED_HOSTS setting.
- Nginx and cloud load balancers can also drop requests for unknown hosts with a default server block or host based routing rules.
- Security scanners such as OWASP ZAP and Burp Suite test for Host header injection.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Closes Host header injection for everything built from request.url and request.base_url.
- Simple explicit configuration with one allow list.
- Rejects bad requests early before any database work or email sending happens.

### 8.2 Limitations

- The list must be updated every time a new domain or subdomain goes live.
- Behind a reverse proxy the original Host must be forwarded or every real request is rejected.
- Broad wildcard patterns cover more hosts than you may expect including nested subdomains.
- It does not check other headers like X-Forwarded-Host that some code may read.

### 8.3 Alternatives to consider

A reverse proxy can reject unknown hosts before they reach Python by using a default server that returns 444 or 400. Building links from a configured base URL instead of the request removes the risk at the source. Use these together with the middleware as layers of defence.

---

## 9. Best Practices

- Always pass an explicit allowed_hosts list because the default allows everything.
- Keep the list short and avoid wildcards you do not need.
- Load the list from environment settings so staging and production can differ.
- Build email and payment callback links from a fixed base URL setting.
- Add local hosts such as localhost and testserver only in development settings.

---

## 10. Real Company Usage

Django projects must set ALLOWED_HOSTS before they run with DEBUG turned off which shows how standard this protection is.

Multi tenant SaaS apps often use a wildcard subdomain pattern to cover all customer subdomains in one rule.

Penetration testers routinely try fake Host headers on password reset forms and report Host header injection when the reset email uses the fake domain.

---

## 11. Hands-on Project

Build the reset link endpoint and test four cases. A real API host and a local host with a port and an attacker host and a bare domain that should redirect to www. The test client has `follow_redirects=False` so you can see the redirect itself.

```python
from fastapi import FastAPI, Request
from fastapi.middleware.trustedhost import TrustedHostMiddleware
from fastapi.testclient import TestClient

app = FastAPI()

app.add_middleware(
    TrustedHostMiddleware,
    allowed_hosts=["www.example.com", "api.example.com", "localhost"],
)


@app.get("/reset-link")
def build_reset_link(request: Request):
    return {"reset_url": f"{request.base_url}reset?token=abc123"}


client = TestClient(app, follow_redirects=False)

ok = client.get("/reset-link", headers={"Host": "api.example.com"})
print(ok.status_code, ok.json())

local = client.get("/reset-link", headers={"Host": "localhost:8000"})
print(local.status_code, local.json())

attack = client.get("/reset-link", headers={"Host": "attacker.net"})
print(attack.status_code, attack.text)

bare = client.get("/reset-link", headers={"Host": "example.com"})
print(bare.status_code, bare.headers["location"])

```

Output:

```text
200 {'reset_url': 'http://api.example.com/reset?token=abc123'}
200 {'reset_url': 'http://localhost:8000/reset?token=abc123'}
400 Invalid host header
307 http://www.example.com/reset-link
```

Now run the app with uvicorn and try `curl -H "Host: attacker.net" http://localhost:8000/reset-link` to see the 400 from a real HTTP client.

---

## 12. Production Tips & Debugging

- If every request returns 400 after a deploy check which Host value reaches the app. A proxy that does not forward Host is the usual cause.
- If tests fail with 400 remember that TestClient sends `testserver` as the host unless you set base_url.
- If load balancer health checks fail add the host they send or make them send the real domain.
- Search the code for request.base_url and request.url and url_for and check each place where they end up in a link.

> **Common mistake**
> 
> Adding TrustedHostMiddleware without an allowed_hosts list. The default is a star that allows every host so the app looks protected but is not.

---

## 13. Summary

TrustedHostMiddleware restricts accepted Host header values to an explicit allow list and blocks Host header injection.

- The Host header is client controlled and request.base_url is built from it.
- Unknown hosts get 400 and a bare domain can be redirected to its www version.
- Wildcards start with *. and match nested subdomains but not the bare domain.
- The next topic covers Custom Middleware where you build your own middleware for application specific needs.

