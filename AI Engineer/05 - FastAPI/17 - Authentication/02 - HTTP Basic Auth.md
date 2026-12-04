# HTTP Basic Auth

*AI Engineer › FastAPI › Authentication* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/http-basic-auth

HTTP Basic Auth is one of the oldest and simplest authentication schemes on the web. The client sends a username and password on every request and the browser can prompt for them on its own.

The previous topic protected routes with an API key. Basic Auth is just as simple to add but it has real limits worth understanding before you reach for it.

![A browser prompting for username and password sent encoded through HTTPBasic in the Authorization header](../images/http-basic-auth/1786057378732-665115464.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team at a Bengaluru startup built an internal admin dashboard used by five trusted employees over the office VPN. They added HTTP Basic Auth as a quick access barrier because a full login system with sign up and password reset was overkill for such a small low risk tool.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Sometimes a simple access barrier is all you need. Building a full authentication system with sessions and token refresh would cost far more effort than the actual risk justifies.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> HTTPBasic gives you a minimal way to require a username and password. Browsers and FastAPI both support it out of the box with almost no setup.

---

## 2. Core Concepts

### 2.1 How Basic Auth works

The client joins the username and password with a colon like admin:supersecret. It Base64 encodes that string and sends it in the Authorization header as Basic followed by the encoded value. This happens on every single request because the server keeps no session.

### 2.2 Encoding not encryption

Base64 is only an encoding. Anyone who sees the header can decode it in one line of code. It is not encryption. HTTPS is what actually protects the credentials in transit.

### 2.3 Automatic browser prompt

When a browser receives a 401 response with the header WWW-Authenticate set to Basic it shows its own login prompt. You do not need to build a login page. FastAPI's HTTPBasic sends this header automatically when the Authorization header is missing.

### 2.4 When it fits

Low stakes internal tools behind HTTPS fit well. Public facing or sensitive applications need a stronger scheme with real sessions or tokens.

| Scenario | Fit |
|---|---|
| Internal tool low stakes HTTPS enforced | Reasonable simple choice |
| Public sensitive application | Needs a stronger scheme instead |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using HTTP Basic Auth**
> 
> - Declare an HTTPBasic security dependency on a protected endpoint.
> - A request without credentials gets a 401 with WWW-Authenticate Basic so the browser prompts for username and password.
> - The browser resends the request with the credentials Base64 encoded in the Authorization header.
> - Your dependency compares them against the known valid values using a timing safe check.

![username and password joined and Base64 encoded just encoding not encryption](../images/http-basic-auth/1786057380864-643036174.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Whether Basic Auth fits comes down to the real stakes and the audience of the application.

![An internal low-stakes tool where Basic Auth can be enough a public sensitive application needing a stronger scheme](../images/http-basic-auth/1786057382552-801654907.png)

---

## 5. Examples

### 5.1 A simple example

First see how little protection Base64 gives on its own. This plain Python snippet builds the exact header a browser sends and then decodes it back.

```python
import base64

header_value = "Basic " + base64.b64encode(b"admin:supersecret").decode()
print(header_value)

encoded = header_value.removeprefix("Basic ")
print(base64.b64decode(encoded).decode())

```

Output:

```text
Basic YWRtaW46c3VwZXJzZWNyZXQ=
admin:supersecret
```

Anyone who can read this header gets the password back instantly. That is why HTTPS is not optional for this scheme.

### 5.2 A slightly bigger example

Now the comparison itself. Credentials should always be compared with secrets.compare_digest after encoding them to bytes. Encoding matters because compare_digest raises a TypeError when given strings with non ASCII characters such as a name typed in Devanagari.

```python
import secrets

print(secrets.compare_digest("supersecret".encode("utf8"), "supersecret".encode("utf8")))
print(secrets.compare_digest("प्रिया".encode("utf8"), "प्रिया".encode("utf8")))

try:
    secrets.compare_digest("प्रिया", "प्रिया")
except TypeError as error:
    print("TypeError:", error)

```

Output:

```text
True
True
TypeError: comparing strings with non-ASCII characters is not supported
```

The full endpoint in the next section uses exactly this bytes based comparison.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An operations team ran a Grafana style monitoring dashboard that was reachable only over the company VPN. They put HTTP Basic Auth in front of it as a lightweight extra layer. They chose it on purpose over a full login system because the VPN was the real security boundary and this layer only had to stop casual access.

---

## 6. Code Implementation

The full admin endpoint protected with HTTP Basic Auth. It uses a timing safe comparison and reads the real credentials from the environment.

```python
import os
import secrets
from fastapi import FastAPI, Depends, HTTPException, status
from fastapi.security import HTTPBasic, HTTPBasicCredentials

app = FastAPI()
security = HTTPBasic()

ADMIN_USER = os.getenv("ADMIN_USER", "admin").encode("utf8")
ADMIN_PASSWORD = os.getenv("ADMIN_PASSWORD", "supersecret").encode("utf8")

def verify_credentials(credentials: HTTPBasicCredentials = Depends(security)) -> str:
    username_ok = secrets.compare_digest(credentials.username.encode("utf8"), ADMIN_USER)
    password_ok = secrets.compare_digest(credentials.password.encode("utf8"), ADMIN_PASSWORD)
    if not (username_ok and password_ok):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid credentials",
            headers={"WWW-Authenticate": "Basic"},
        )
    return credentials.username

@app.get("/admin")
def admin_panel(username: str = Depends(verify_credentials)):
    return {"message": f"Welcome {username}"}

```

---

## 7. Libraries & Ecosystem

- fastapi.security provides HTTPBasic and HTTPBasicCredentials. HTTPBasic also takes an optional realm shown in the browser prompt.
- The Python secrets module provides compare_digest for timing safe credential comparison.
- Browsers handle the login prompt UI on their own for this scheme.
- Reverse proxies such as Nginx can also enforce Basic Auth before a request ever reaches FastAPI.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Minimal setup built into both browsers and FastAPI with almost no code.
- No custom login page needed because the browser provides its own prompt.
- Works with every HTTP client including curl with the -u flag.

### 8.2 Limitations

- Base64 encoding is trivially reversible so HTTPS is mandatory.
- There is no real logout. The browser caches the credentials and keeps sending them until the browser is closed or the cache is cleared.
- The password travels on every request so a single leaked log line or proxy capture exposes it.
- Not suitable for public or sensitive applications that need sessions or fine grained control.

### 8.3 Alternatives to consider

For anything public facing or sensitive use token based authentication. JWT Authentication and the OAuth2 Password Flow covered in the next topics give you expiring tokens and far more control.

---

## 9. Best Practices

- Never use Basic Auth without HTTPS because the credentials are readable otherwise.
- Use secrets.compare_digest on bytes to avoid a timing attack.
- Keep the real username and password in environment variables or a secrets manager. Never commit them to Git.
- Reserve Basic Auth for low stakes internal use cases.

---

## 10. Real Company Usage

Internal monitoring and admin dashboards especially behind a VPN commonly use HTTP Basic Auth as a lightweight barrier.

Some payment and webhook APIs use the Basic scheme for server to server calls. Stripe for example accepts the secret API key as the Basic Auth username over HTTPS.

Public facing applications with real users almost always use a proper login flow with sessions or tokens instead.

---

## 11. Hands-on Project

Here is the complete project. It adds a public health endpoint next to the protected admin endpoint and tests both with FastAPI's TestClient so you can run it as a plain script.

```python
import os
import secrets
from fastapi import FastAPI, Depends, HTTPException, status
from fastapi.security import HTTPBasic, HTTPBasicCredentials
from fastapi.testclient import TestClient

app = FastAPI()
security = HTTPBasic(realm="Admin area")

ADMIN_USER = os.getenv("ADMIN_USER", "admin").encode("utf8")
ADMIN_PASSWORD = os.getenv("ADMIN_PASSWORD", "supersecret").encode("utf8")

def verify_credentials(credentials: HTTPBasicCredentials = Depends(security)) -> str:
    username_ok = secrets.compare_digest(credentials.username.encode("utf8"), ADMIN_USER)
    password_ok = secrets.compare_digest(credentials.password.encode("utf8"), ADMIN_PASSWORD)
    if not (username_ok and password_ok):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid credentials",
            headers={"WWW-Authenticate": "Basic"},
        )
    return credentials.username

@app.get("/admin")
def admin_panel(username: str = Depends(verify_credentials)):
    return {"message": f"Welcome {username}"}

@app.get("/health")
def health():
    return {"status": "ok"}

client = TestClient(app)

r = client.get("/admin")
print(r.status_code, r.json(), r.headers["www-authenticate"])

r = client.get("/admin", auth=("admin", "wrong"))
print(r.status_code, r.json())

r = client.get("/admin", auth=("admin", "supersecret"))
print(r.status_code, r.json())

r = client.get("/health")
print(r.status_code, r.json())

```

Output:

```text
401 {'detail': 'Not authenticated'} Basic realm="Admin area"
401 {'detail': 'Invalid credentials'}
200 {'message': 'Welcome admin'}
200 {'status': 'ok'}
```

Notice the first request. HTTPBasic itself returned the 401 with the WWW-Authenticate header because no credentials were sent. Now run the same app with uvicorn and open slash admin in a real browser. The native login prompt appears. Enter the correct credentials and confirm access. Then open a private window and try wrong ones to see the prompt again.

---

## 12. Production Tips & Debugging

- Confirm HTTPS is enforced before deploying any Basic Auth endpoint. The HTTPS redirect middleware from the previous module helps here.
- If the browser never shows a prompt check that your 401 response includes the WWW-Authenticate header.
- Document clearly that there is no built in logout for anyone relying on this scheme.

> **Common mistake**
> 
> Comparing credentials with a plain == check instead of secrets.compare_digest. A normal comparison stops at the first wrong character so response time differences can leak how much of the password was correct.

---

## 13. Summary

HTTP Basic Auth offers a minimal way to require credentials. It fits low stakes internal tools well but is too limited for public or sensitive applications.

- HTTPS is mandatory since Base64 encoding offers no real protection on its own.
- A timing safe comparison on bytes avoids a subtle security weakness.
- The next topic covers JWT Authentication a far more capable and widely used token based scheme.

