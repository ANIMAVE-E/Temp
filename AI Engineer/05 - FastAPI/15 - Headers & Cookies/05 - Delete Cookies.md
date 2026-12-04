# Delete Cookies

*AI Engineer › FastAPI › Headers & Cookies* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/delete-cookies

A logout feature has to remove the cookie the browser is holding. Simply ignoring it on the server is not enough. This topic covers response.delete_cookie and one detail that trips up many teams: the delete call must name the same cookie the browser stored.

Getting the path or domain wrong on a delete call is a common mistake. Nothing errors and the original cookie quietly stays in the browser.

![delete_cookie called on a Response the browser removing the stored cookie](../images/delete-cookies/1786056889412-453207171.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a logout endpoint called delete_cookie with only the cookie name. The login cookie had been set with path="/account" while delete_cookie uses path="/" by default. The browser treats a cookie with a different path as a different cookie so the delete did nothing. Passing the same path on the delete call fixed the logout.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A logout that does not clear the session cookie leaves a user who looks logged out in the UI while their session cookie is still stored and still sent on the next request. On a shared or cyber cafe computer the next person can carry on with that session.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> delete_cookie must match the same name path and domain the original cookie was set with. Otherwise the browser treats it as an unrelated cookie and keeps the old one.

---

## 2. Core Concepts

### 2.1 How delete_cookie actually works

There is no special delete instruction in HTTP. delete_cookie sends a Set-Cookie header for the same name with an empty value Max-Age=0 and an Expires set to the current time. The browser sees a cookie that is already expired and removes its stored copy. In Starlette delete_cookie simply calls set_cookie with max_age=0 and expires=0.

### 2.2 Matching path and domain

A browser identifies a stored cookie by three things together: its name its domain and its path. delete_cookie must match all three. If the original cookie had no Domain attribute (a host only cookie) the delete call must also leave domain out. Setting domain="example.com" on the delete creates a different cookie.

### 2.3 A silent failure mode

Calling delete_cookie with mismatched attributes does not raise any error on the server or in the browser. The server sends its header the browser stores or ignores it as a separate cookie and the original stays untouched.

### 2.4 Deleting alongside other logout logic

A complete logout also invalidates the session on the server. Deleting the cookie is only the client side half. If someone copied the cookie value earlier the server must refuse it from now on.

Attributes like secure httponly and samesite are not part of the cookie's identity. It is still good practice to pass the same values you used on set_cookie. A browser rejects a SameSite=None cookie that is not Secure. A cookie whose name starts with __Host- must be Secure with path / and no domain. A delete header that breaks those rules is dropped and the old cookie survives.

| Delete Call | Result |
|---|---|
| Same name path and domain as the original | Cookie removed |
| Path or domain different from the original | Nothing removed and no error |
| Matches but the server session is still valid | Browser copy gone but a copied value still works |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow deleting a cookie correctly**
> 
> - Note the exact path and domain the cookie was originally set with.
> - Call delete_cookie with the same name path and domain.
> - The browser receives an already expired version and discards its stored copy.
> - Also remove the session on the server so the old value is refused if it is ever replayed.

![delete_cookie setting an already-expired cookie the browser discarding it immediately](../images/delete-cookies/1786056891667-371069829.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The original cookie and the delete call must share the same path and domain or the browser treats them as two unrelated cookies.

![An original cookie set with a specific path delete_cookie needing to match that exact same path](../images/delete-cookies/1786056893666-701018286.png)

---

## 5. Examples

### 5.1 A simple example

A logout endpoint deleting a session cookie that was set with the default path and no domain. The test client prints the header FastAPI sends.

```python
from fastapi import FastAPI, Response
from fastapi.testclient import TestClient

app = FastAPI()

@app.post("/logout")
def logout(response: Response):
    response.delete_cookie(key="session_id")
    return {"message": "Logged out"}

client = TestClient(app)
header = client.post("/logout").headers["set-cookie"]
print("; ".join(part for part in header.split("; ") if not part.startswith("expires")))
print("has expires:", "expires=" in header)
```

Output:

```text
session_id=""; Max-Age=0; Path=/; SameSite=lax
has expires: True
```

The Expires part is left out of the printed line because it carries the current time. Max-Age=0 is what tells the browser to drop the cookie right away.

### 5.2 A slightly bigger example

A cookie set with path="/account". The first logout route forgets the path and the cookie survives. The second passes the same path and the cookie is gone.

```python
from fastapi import FastAPI, Response
from fastapi.testclient import TestClient

app = FastAPI()

@app.post("/account/login")
def login(response: Response):
    response.set_cookie(key="account_token", value="t-42", path="/account", httponly=True)
    return {"message": "Logged in"}

@app.post("/account/logout-wrong")
def logout_wrong(response: Response):
    response.delete_cookie(key="account_token")
    return {"message": "Logged out"}

@app.post("/account/logout")
def logout(response: Response):
    response.delete_cookie(key="account_token", path="/account", httponly=True)
    return {"message": "Logged out"}

def stored():
    return [(c.name, c.path) for c in client.cookies.jar]

client = TestClient(app)
client.post("/account/login")
print("after login:", stored())
client.post("/account/logout-wrong")
print("after wrong delete:", stored())
client.post("/account/logout")
print("after matching delete:", stored())
```

Output:

```text
after login: [('account_token', '/account')]
after wrong delete: [('account_token', '/account')]
after matching delete: []
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A security team auditing a logout flow found the session cookie still present after logout. The login cookie had been set with domain=".example.com" so it covered every subdomain while delete_cookie was called without a domain. The fix was to share one dictionary of cookie options between set_cookie and delete_cookie and to delete the session row on the server at the same time.

---

## 6. Code Implementation

A login and logout pair that passes the same attributes to set_cookie and delete_cookie.

```python
from fastapi import FastAPI, Response

app = FastAPI()

@app.post("/login")
def login(response: Response):
    response.set_cookie(
        key="session_id", value="abc123",
        httponly=True, secure=True, samesite="lax",
    )
    return {"message": "Logged in"}

@app.post("/logout")
def logout(response: Response):
    response.delete_cookie(key="session_id", httponly=True, secure=True, samesite="lax")
    return {"message": "Logged out"}
```

---

## 7. Libraries & Ecosystem

- Starlette Response which provides set_cookie and delete_cookie. FastAPI's Response is the same class.
- Browsers which store cookies by name domain and path and drop any cookie that arrives already expired.
- Session stores such as Redis or a database table which hold the server side session that logout must also remove.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A delete_cookie call that matches the original reliably removes the cookie from the browser.
- It takes the same options as set_cookie so one shared options dictionary keeps both in sync.
- It uses the standard expired cookie mechanism that every major browser supports.

### 8.2 Limitations

- A mismatched path or domain fails silently with no error to catch the mistake.
- Deleting the browser cookie alone does not invalidate a server side session. Both are needed for a complete logout.
- A cookie deleted for one domain does not affect a cookie with the same name set for a different domain or subdomain.
- The server cannot force a browser to obey. A modified client or a copied value can keep using the old cookie which is why the server side check matters.

### 8.3 Alternatives to consider

For stronger logout guarantees keep sessions on the server and check them on every request. Then logout removes the session row and any leftover copy of the cookie is useless. With signed tokens such as JWTs that the server does not store you need short expiry times or a deny list to get the same effect.

---

## 9. Best Practices

- Keep the cookie options in one place and pass the same path and domain to set_cookie and delete_cookie.
- Pair cookie deletion with server side session invalidation.
- Test logout by checking the Set-Cookie header in the response for Max-Age=0 and by replaying the old cookie value to confirm the server refuses it.

---

## 10. Real Company Usage

Django's logout function flushes the session on the server and Django's HttpResponse.delete_cookie takes the same path and domain arguments as set_cookie. Starlette and FastAPI follow the same design.

The OWASP Session Management Cheat Sheet says logout must invalidate the session on the server and not only clear the cookie in the browser. Security reviews commonly test logout by replaying the old cookie.

Platforms that share a login across subdomains set the session cookie with a Domain attribute. They must send the same Domain when they delete it or the shared cookie stays behind.

---

## 11. Hands-on Project

Here is a login and logout flow with a small in memory session store. The test client logs in then logs out and finally replays the old cookie to prove the server now refuses it.

```python
import secrets
from fastapi import FastAPI, Response, Cookie, HTTPException
from fastapi.testclient import TestClient

app = FastAPI()
SESSIONS: dict[str, str] = {}

COOKIE_OPTIONS = {"path": "/", "httponly": True, "secure": True, "samesite": "lax"}

@app.post("/login")
def login(response: Response, username: str):
    session_id = secrets.token_urlsafe(16)
    SESSIONS[session_id] = username
    response.set_cookie(key="session_id", value=session_id, max_age=3600, **COOKIE_OPTIONS)
    return {"message": f"Logged in as {username}"}

@app.get("/me")
def me(session_id: str | None = Cookie(default=None)):
    if session_id is None or session_id not in SESSIONS:
        raise HTTPException(status_code=401, detail="Not logged in")
    return {"user": SESSIONS[session_id]}

@app.post("/logout")
def logout(response: Response, session_id: str | None = Cookie(default=None)):
    if session_id:
        SESSIONS.pop(session_id, None)
    response.delete_cookie(key="session_id", **COOKIE_OPTIONS)
    return {"message": "Logged out"}

client = TestClient(app, base_url="https://testserver")
client.post("/login", params={"username": "asha"})
old_id = client.cookies.get("session_id")
print("me:", client.get("/me").json())

r = client.post("/logout")
print("logout header has Max-Age=0:", "Max-Age=0" in r.headers["set-cookie"])
print("cookie left in client:", client.cookies.get("session_id"))
print("server still knows old id:", old_id in SESSIONS)

replay = TestClient(app, base_url="https://testserver", cookies={"session_id": old_id})
print("replay old cookie:", replay.get("/me").status_code)
```

The client uses https://testserver as its base URL because the cookie is Secure and a cookie jar does not send Secure cookies over plain http. Expected output:

```text
me: {'user': 'asha'}
logout header has Max-Age=0: True
cookie left in client: None
server still knows old id: False
replay old cookie: 401
```

---

## 12. Production Tips & Debugging

- If a user looks logged out but their session cookie is still present compare the path and domain on set_cookie and delete_cookie.
- Remove the server side session in the same logout handler that deletes the cookie.
- Check logout in the browser DevTools Application tab or by reading the response headers. The UI state alone can hide a cookie that is still stored.

> **Common mistake**
> 
> Calling delete_cookie with only the cookie name when the original was set with a specific path or domain. The response looks fine and the logout appears to work while the cookie stays in the browser.

---

## 13. Summary

delete_cookie works by sending an already expired version of the same cookie. It must match the original name path and domain to succeed.

- A mismatch silently does nothing with no error raised.
- A complete logout pairs cookie deletion with server side session invalidation.
- This completes Module 15. The next module covers Middleware which is code that runs around every request and response.

