# Set Cookies

*AI Engineer › FastAPI › Headers & Cookies* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/set-cookies

An earlier topic covered the security-related cookie settings httponly secure and samesite. This topic focuses on the remaining set_cookie options controlling lifetime and scope.

max_age and expires decide how long a cookie lives. domain and path decide which requests carry it back. Each one shapes a different part of the cookie.

![set_cookie carrying max_age expires domain and path controlling lifetime and scope](../images/set-cookies/1786056838234-719489034.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a remember-me login found their session cookie disappearing every time the browser was fully closed. They had never set max_age so the browser treated it as a session cookie. Adding max_age of thirty days for users who ticked remember me fixed it. Users who did not tick the box kept the short session cookie.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without an explicit lifetime a cookie is a session cookie that the browser drops when the session ends. That does not fit every use case. A remember-me feature needs the cookie to survive a restart while a banking login should not.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> max_age and expires control how long a cookie persists while domain and path control exactly which requests send it back.

---

## 2. Core Concepts

### 2.1 Session cookies versus persistent cookies

A cookie with no max_age or expires set is a session cookie. The browser deletes it when the browsing session ends which is usually when the browser is fully closed. Browsers with a restore previous tabs setting may keep session cookies across a restart so never rely on this alone for security. The server should also expire the session on its side.

### 2.2 max_age in seconds

max_age sets a lifetime in seconds counted from the moment the browser receives the cookie. It is the simplest way to make a cookie persistent. In Starlette expires also accepts a number of seconds or a timezone aware datetime and writes it as a date in the header. When both are present browsers follow Max-Age. Chrome caps any cookie lifetime at 400 days whatever value you send.

### 2.3 domain and path

With no domain the cookie is host only so it goes back only to the exact host that set it such as app.example.in. Setting domain="example.in" widens it to that domain and every subdomain such as api.example.in. You can never set a cookie for an unrelated domain. path limits which URL paths receive the cookie and Starlette uses / by default which means the whole site.

### 2.4 Choosing a lifetime deliberately

A short-lived session cookie fits a security-sensitive login. A longer remember-me cookie trades some security for convenience. Pick the lifetime by asking how bad it would be if this cookie were stolen.

| Setting | Controls | Default in Starlette |
|---|---|---|
| max_age | How many seconds the cookie persists | None so a session cookie |
| expires | An end date or a number of seconds | None |
| domain | Host only or a domain plus all its subdomains | None so host only |
| path | Which URL paths send the cookie back | / |
| samesite | Whether cross-site requests carry it | lax |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow setting cookie lifetime and scope**
> 
> - Decide whether the cookie should survive a browser restart.
> - If so set max_age to the right number of seconds.
> - Leave domain unset unless subdomains need the cookie and narrow path only when part of the site needs it.
> - Combine with httponly secure and samesite for full deliberate control.

![No max_age set meaning a session cookie gone on browser close max_age set meaning a persistent cookie surviving until it expires](../images/set-cookies/1786056840400-530448895.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Setting path narrows exactly which parts of a site a cookie is sent back to. This is useful for scoping an admin-only cookie.

![A cookie set with path admin only sent back for requests under that specific path](../images/set-cookies/1786056842232-370810912.png)

---

## 5. Examples

### 5.1 A simple example

One login endpoint that sets a session cookie or a thirty day cookie depending on remember_me. The test prints the attributes of each Set-Cookie header so you can see that only the persistent one carries Max-Age. The session token comes from secrets.token_urlsafe so it cannot be guessed.

```python
import secrets

from fastapi import FastAPI, Response
from fastapi.testclient import TestClient

app = FastAPI()
THIRTY_DAYS = 60 * 60 * 24 * 30


@app.post("/login")
def login(response: Response, remember_me: bool = False):
    token = secrets.token_urlsafe(32)
    response.set_cookie(
        key="session_id",
        value=token,
        max_age=THIRTY_DAYS if remember_me else None,
        httponly=True,
        secure=True,
        samesite="lax",
    )
    return {"message": "Logged in"}


client = TestClient(app)
for remember in (False, True):
    header = client.post("/login", params={"remember_me": remember}).headers["set-cookie"]
    print(remember, header.split(";", 1)[1].strip())

# Output:
# False HttpOnly; Path=/; SameSite=lax; Secure
# True HttpOnly; Max-Age=2592000; Path=/; SameSite=lax; Secure
```

### 5.2 A slightly bigger example

An admin cookie scoped to /admin with a fifteen minute lifetime and SameSite strict. A theme preference cookie shared across subdomains with a fixed expiry date passed as a datetime.

```python
from datetime import datetime, timezone

from fastapi import FastAPI, Response
from fastapi.testclient import TestClient

app = FastAPI()


@app.post("/admin/login")
def admin_login(response: Response):
    response.set_cookie(
        key="admin_session",
        value="adm-7f3c",
        max_age=60 * 15,
        path="/admin",
        httponly=True,
        secure=True,
        samesite="strict",
    )
    return {"message": "Admin logged in"}


@app.post("/preferences")
def save_preferences(response: Response):
    response.set_cookie(
        key="theme",
        value="dark",
        domain="example.in",
        expires=datetime(2027, 1, 1, tzinfo=timezone.utc),
    )
    return {"message": "Saved"}


client = TestClient(app)
print(client.post("/admin/login").headers["set-cookie"])
print(client.post("/preferences").headers["set-cookie"])

# Output:
# admin_session=adm-7f3c; HttpOnly; Max-Age=900; Path=/admin; SameSite=strict; Secure
# theme=dark; Domain=example.in; expires=Fri, 01 Jan 2027 00:00:00 GMT; Path=/; SameSite=lax
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Banking apps commonly keep login state in a session cookie with no max_age and also expire the session on the server after a few minutes of inactivity. A browser restoring tabs therefore cannot bring an old login back to life on a shared computer. A separate low-risk preference cookie such as the chosen language can use a much longer max_age because the stakes are lower.

---

## 6. Code Implementation

Two endpoints demonstrating a session-only cookie and a persistent remember-me cookie.

```python
import secrets

from fastapi import FastAPI, Response

app = FastAPI()

@app.post("/login")
def login(response: Response, remember_me: bool = False):
    token = secrets.token_urlsafe(32)
    if remember_me:
        response.set_cookie(
            key="session_id", value=token,
            max_age=60 * 60 * 24 * 30,  # 30 days
            httponly=True, secure=True, samesite="lax",
        )
    else:
        response.set_cookie(
            key="session_id", value=token,
            httponly=True, secure=True, samesite="lax",
        )  # No max_age, a session cookie
    return {"message": "Logged in"}
```

---

## 7. Libraries & Ecosystem

- Starlette Response providing set_cookie with all lifetime and scope options.
- secrets.token_urlsafe from the Python standard library for generating unguessable session tokens.
- Browsers that expire and scope cookies according to these settings.
- RFC 6265 the HTTP cookie standard defining how Max-Age Expires Domain and Path are interpreted.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- max_age gives precise deliberate control over how long a cookie persists.
- domain and path let a cookie scope narrowly to exactly where it is needed.
- Choosing session versus persistent deliberately balances convenience against security risk.

### 8.2 Limitations

- A too-long max_age on a sensitive session cookie increases risk if the cookie is ever stolen.
- Overly narrow path scoping can cause a cookie to be missing on a related endpoint.
- Setting domain widens the cookie to every subdomain which may include ones you do not fully control.
- Browsers cap lifetimes so a cookie can never be truly permanent.

### 8.3 Alternatives to consider

For high-security applications a short-lived session cookie paired with a separate longer-lived refresh mechanism is often safer than one long-lived cookie alone. The server can then revoke the refresh token at any time.

---

## 9. Best Practices

- Choose session versus persistent cookies deliberately based on the security sensitivity of what the cookie unlocks.
- Prefer max_age over expires because a number of seconds does not depend on the client clock.
- Leave domain unset unless subdomains need the cookie and scope path no broader than necessary.
- Generate session values with secrets.token_urlsafe and never use a guessable value.

---

## 10. Real Company Usage

Financial and security-sensitive applications commonly favor short-lived session cookies over long-lived persistent ones.

Consumer platforms widely offer a remember-me option using a longer max_age for user convenience.

Admin panels sometimes scope cookies narrowly with path so they are not sent on unrelated parts of a site.

---

## 11. Hands-on Project

Here is a working login endpoint offering both a session-only and a persistent remember-me cookie option.

```python
import secrets

from fastapi import FastAPI, Response

app = FastAPI()

@app.post("/login")
def login(response: Response, remember_me: bool = False):
    token = secrets.token_urlsafe(32)
    if remember_me:
        response.set_cookie(
            key="session_id", value=token,
            max_age=60 * 60 * 24 * 30,
            httponly=True, secure=True, samesite="lax",
        )
    else:
        response.set_cookie(
            key="session_id", value=token,
            httponly=True, secure=True, samesite="lax",
        )
    return {"message": "Logged in"}

# Run with: uvicorn main:app --reload
# curl -i -X POST "http://127.0.0.1:8000/login?remember_me=true"
# curl -i -X POST "http://127.0.0.1:8000/login?remember_me=false"
```

Run the app and send both curl commands. The first Set-Cookie header contains Max-Age=2592000 which is thirty days. The second has no Max-Age so it is a session-only cookie. Browsers accept Secure cookies on http://localhost during development but on any other plain http address they are ignored so use HTTPS on real servers.

---

## 12. Production Tips & Debugging

- If a cookie disappears unexpectedly after a browser restart check whether max_age was set.
- If a cookie seems missing on a related page check whether path is scoped too narrowly.
- If a cookie is not shared between app.example.in and api.example.in check that domain is set to the parent domain.
- If a Secure cookie is never stored check that the site is served over HTTPS.

> **Common mistake**
> 
> Setting an unnecessarily long max_age on a security-sensitive session cookie increasing the risk window if that cookie were ever stolen or leaked.

---

## 13. Summary

max_age domain and path give deliberate control over how long a cookie persists and exactly where it applies.

- A cookie with no max_age or expires is a session cookie that ends with the browsing session.
- Choose lifetime deliberately balancing convenience against security risk.
- The next topic covers Delete Cookies correctly removing a previously set cookie.

