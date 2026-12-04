# Read Cookies

*AI Engineer › FastAPI › Headers & Cookies* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/read-cookies

This topic focuses purely on reading incoming cookies well including how to handle a missing one and wrapping the logic into a reusable dependency.

A browser stores cookies it receives and sends them back on later requests to the same site whose domain and path match. No client code is needed to resend them. For a fetch call to a different origin the frontend must ask for it with credentials: "include" and the cookie SameSite setting must allow it.

![A browser automatically sending cookies back a Cookie parameter reading it as a typed value](../images/read-cookies/1786056783601-575420821.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team had session cookie reading logic copy-pasted across a dozen protected endpoints each slightly different in how it handled a missing cookie. Wrapping the read into a single shared dependency reused with Depends everywhere fixed both the duplication and the inconsistency in one change.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Reading the same session cookie separately in every protected endpoint is repetitive and handling a missing cookie inconsistently across them creates confusing bugs.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Wrapping cookie reading into a reusable dependency keeps handling consistent across every endpoint needing it.

---

## 2. Core Concepts

### 2.1 The Cookie parameter type

A parameter declared with Cookie reads one incoming cookie by name. It follows the same pattern as Query or Header and the value is converted to the declared type. Unlike Header there is no underscore to hyphen conversion. The parameter session_id reads a cookie named session_id and a cookie named cart-id needs Cookie(alias="cart-id").

### 2.2 Handling a missing cookie

A default value makes a cookie optional and lets the endpoint decide what to do when it is absent. Without a default a missing cookie makes FastAPI reply with 422 before your code runs. For login checks a 401 from your own code is usually clearer so session cookies are normally declared optional and checked by hand.

### 2.3 Wrapping as a dependency

Reading and validating a session cookie fits naturally as a dependency from the earlier Dependency Injection module reused across every protected endpoint.

### 2.4 Cookies versus headers for reading

Browsers attach cookies automatically while a header such as Authorization must be attached by client code on every request. That convenience is also a risk because the browser sends the cookie even when another site triggers the request. This is why the SameSite setting from the earlier security topic matters.

| Missing Cookie Handling | Result |
|---|---|
| No default set | FastAPI rejects the request with 422 before your code runs |
| Default provided | Your code receives the default and decides what happens next |
| Optional cookie checked in a dependency | A clear 401 from one shared place |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow reading cookies consistently**
> 
> - Declare the cookie as a Cookie parameter with a default if optional.
> - Decide deliberately what happens when it is missing.
> - Wrap this logic into a shared dependency if reused across multiple endpoints.
> - Every endpoint using that dependency handles the cookie consistently.

![A cookie present using its value a cookie missing falling back to a default or being rejected](../images/read-cookies/1786056785946-118108052.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A shared dependency reading the session cookie keeps every protected endpoint consistent without repeating the same logic.

![A read session cookie function wrapped in Depends reused across every protected endpoint](../images/read-cookies/1786056787820-126069626.png)

---

## 5. Examples

### 5.1 A simple example

Reading an optional theme cookie with a default and a cart-id cookie through an alias. The required session_id endpoint shows the 422 that a missing cookie without a default causes. The TestClient keeps cookies in client.cookies just like a browser would.

```python
from fastapi import FastAPI, Cookie
from fastapi.testclient import TestClient

app = FastAPI()


@app.get("/theme")
def read_theme(theme: str = Cookie(default="light")):
    return {"theme": theme}


@app.get("/cart")
def read_cart(cart_id: str | None = Cookie(default=None, alias="cart-id")):
    if cart_id is None:
        return {"cart": "empty"}
    return {"cart": cart_id}


@app.get("/required")
def required(session_id: str = Cookie()):
    return {"session_id": session_id}


client = TestClient(app)
print(client.get("/theme").json())
print(client.get("/required").status_code)

client.cookies.set("theme", "dark")
client.cookies.set("cart-id", "c-981")
print(client.get("/theme").json())
print(client.get("/cart").json())

# Output:
# {'theme': 'light'}
# 422
# {'theme': 'dark'}
# {'cart': 'c-981'}
```

### 5.2 A slightly bigger example

A shared get_current_user dependency reused by two protected endpoints. The calls show that no cookie and a forged cookie both get the same 401 while a valid session works on both endpoints.

```python
from fastapi import FastAPI, Cookie, Depends, HTTPException
from fastapi.testclient import TestClient

app = FastAPI()

fake_sessions = {"abc123": "priya"}


def get_current_user(session_id: str | None = Cookie(default=None)):
    if session_id is None or session_id not in fake_sessions:
        raise HTTPException(status_code=401, detail="Not authenticated")
    return fake_sessions[session_id]


@app.get("/profile")
def get_profile(user: str = Depends(get_current_user)):
    return {"username": user}


@app.get("/settings")
def get_settings(user: str = Depends(get_current_user)):
    return {"username": user, "settings": {}}


client = TestClient(app)
print(client.get("/profile").status_code, client.get("/settings").json())

client.cookies.set("session_id", "forged-value")
print(client.get("/profile").status_code)

client.cookies.set("session_id", "abc123")
print(client.get("/profile").json(), client.get("/settings").json())

# Output:
# 401 {'detail': 'Not authenticated'}
# 401
# {'username': 'priya'} {'username': 'priya', 'settings': {}}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A consumer web application wrapped session cookie reading and user lookup into one shared dependency used across dozens of protected endpoints. A later change to how sessions were validated needed updating in exactly one place. Endpoints that had been copy-pasted before the change would each have needed hunting down and fixing.

---

## 6. Code Implementation

A shared dependency reading a session cookie reused across two protected endpoints.

```python
from fastapi import FastAPI, Cookie, Depends, HTTPException

app = FastAPI()

fake_sessions = {"abc123": "priya"}

def get_current_user(session_id: str | None = Cookie(default=None)):
    if session_id is None or session_id not in fake_sessions:
        raise HTTPException(status_code=401, detail="Not authenticated")
    return fake_sessions[session_id]

@app.get("/profile")
def get_profile(user: str = Depends(get_current_user)):
    return {"username": user}

@app.get("/settings")
def get_settings(user: str = Depends(get_current_user)):
    return {"username": user, "settings": {}}
```

---

## 7. Libraries & Ecosystem

- FastAPI Cookie the typed parameter for reading incoming cookie values with alias for names that are not valid Python identifiers.
- FastAPI Depends the mechanism for reusing cookie reading logic consistently.
- itsdangerous which can sign a cookie value so the server can detect tampering.
- Starlette SessionMiddleware which keeps signed session data in a cookie for you.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A shared dependency guarantees consistent handling of a missing or invalid cookie everywhere.
- Reading cookies uses the same familiar typed parameter pattern as query and header values.
- A change to session validation logic needs updating in exactly one place.

### 8.2 Limitations

- Cookies alone do not work for non-browser clients that do not implement cookie handling.
- A present cookie value is fully controlled by the client so it must be validated and never trusted as is.
- Browsers limit each cookie to about 4 KB so cookies should hold identifiers and not real data.

### 8.3 Alternatives to consider

For non-browser clients or stateless API-only usage token-based authentication in the Authorization header covered in the Authentication module is often a better fit than cookies.

---

## 9. Best Practices

- Wrap session cookie reading into one shared dependency the moment more than one endpoint needs it.
- Store only a random session id in the cookie and look up the user on the server. Never store something like role=admin that the client could edit.
- Always validate a present cookie value and not just check that it exists.
- Provide a clear deliberate default and fallback behaviour for a missing cookie.

---

## 10. Real Company Usage

Web applications that keep login state in a session cookie usually read it in one shared dependency or middleware.

E-commerce sites commonly keep a cart id cookie for visitors who have not logged in yet.

Preference settings such as a saved theme are often kept in small cookies so the server can render the right look on the first request.

---

## 11. Hands-on Project

Here is a working example with a shared cookie-reading dependency across two protected endpoints.

```python
from fastapi import FastAPI, Cookie, Depends, HTTPException

app = FastAPI()

fake_sessions = {"abc123": "priya"}

def get_current_user(session_id: str | None = Cookie(default=None)):
    if session_id is None or session_id not in fake_sessions:
        raise HTTPException(status_code=401, detail="Not authenticated")
    return fake_sessions[session_id]

@app.get("/profile")
def get_profile(user: str = Depends(get_current_user)):
    return {"username": user}

@app.get("/settings")
def get_settings(user: str = Depends(get_current_user)):
    return {"username": user, "settings": {}}
```

Run the app with uvicorn main:app --reload and open http://127.0.0.1:8000/profile in the browser. You get 401 because there is no cookie. Open the browser developer tools and add a cookie named session_id with value abc123 for 127.0.0.1. Reload both /profile and /settings and confirm both now return priya. Change the value to anything else and confirm both are rejected in the same way.

---

## 12. Production Tips & Debugging

- If protected endpoints behave inconsistently on a missing cookie check whether cookie reading is centralized in one dependency.
- If a cookie never reaches the endpoint check its name. Cookie parameters do not convert underscores so cart-id needs an alias.
- If the browser does not send a cookie on a cross-origin fetch check credentials: "include" and the SameSite and Secure settings.
- Test both the missing and the invalid-but-present cookie cases separately.

> **Common mistake**
> 
> Copy-pasting cookie reading logic across several protected endpoints instead of centralizing it in one shared dependency letting handling drift inconsistently between them over time.

---

## 13. Summary

Reading cookies well means handling a missing value deliberately and centralizing the logic into a reusable dependency when shared across endpoints.

- Cookies are sent automatically by browsers unlike headers a client must attach in code.
- A shared dependency keeps session handling consistent everywhere it is needed.
- The next topic covers Set Cookies going deeper into the lifetime and scope options available when writing one.

