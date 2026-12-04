# Cookies

*AI Engineer › FastAPI › Request & Response* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/cookies

Cookies let a server store a small piece of data in the browser sent back automatically on every future request to that same site. This topic covers reading and setting them in FastAPI.

Session identifiers are the most common use. The server gives the browser a random id after login and the browser sends it back on every request so the server knows who is calling without asking for the password again.

![response.set_cookie storing a value in the browser sent back automatically on future requests](../images/cookies/1786056036307-131062077.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a login flow needed the browser to stay recognised across page loads without sending the password every time. On successful login the server created a random session id stored it in its session table and set it as an httponly cookie. The browser then sent it back on every request and each endpoint read it with a Cookie parameter to find the logged in user. On logout the server deleted the session row and the cookie.

### 1.2 The business problem

> 💡 **The business problem**
> 
> HTTP is stateless. Each request arrives on its own and without cookies or a token the server has no built in way to know that two requests came from the same browser.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Cookies let a server store small pieces of state in the browser read back automatically on future requests commonly used for sessions.

---

## 2. Core Concepts

### 2.1 Setting a cookie

response.set_cookie(key value) on the Response parameter writes a Set-Cookie header. Optional settings control its behavior. max_age sets lifetime in seconds and a cookie without max_age or expires is a session cookie that the browser forgets when it closes. path and domain decide which URLs it is sent to.

### 2.2 Reading a cookie

A parameter whose default is Cookie() reads an incoming cookie by name. It works like Query or Header with defaults and validation. The value always comes from the browser so treat it as untrusted input. A user can edit or delete any cookie in their own browser.

### 2.3 httponly secure and samesite

httponly stops JavaScript in the page from reading the cookie so a cross site scripting bug cannot steal it. secure tells the browser to send it only over HTTPS. samesite controls whether the cookie goes along with requests started from other sites. lax is the Starlette default and blocks it on most cross site requests except normal link clicks. strict blocks it on all cross site requests. none allows it everywhere and browsers accept none only together with secure.

### 2.4 Expiring a cookie

response.delete_cookie(key) sends the same cookie with an empty value and Max-Age=0 so the browser removes it. Pass the same path domain secure and samesite values used when setting it or some browsers keep the old cookie. Deleting the cookie does not end a server side session so remove that too.

| Setting | Purpose |
|---|---|
| httponly | Blocks JavaScript from reading the cookie |
| secure | Only sent over HTTPS |
| samesite | Restricts sending the cookie with cross site requests. lax is the default |
| max_age | Lifetime in seconds. Without it the cookie ends with the browser session |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using cookies**
> 
> - On a successful action like login call response.set_cookie with the value and security settings.
> - The browser stores it and sends it back automatically on future requests.
> - Read it in later endpoints using a Cookie parameter.
> - On logout call response.delete_cookie to remove it.

![Reading a cookie via a Cookie parameter writing one via response.set_cookie](../images/cookies/1786056038310-469633541.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

httponly secure and samesite are three important security settings worth applying deliberately on every session cookie.

![set_cookie carrying httponly secure and samesite as its key security settings](../images/cookies/1786056040005-368219737.png)

---

## 5. Examples

### 5.1 A simple example

A login endpoint sets a session cookie with httponly enabled and a one hour max_age. The output shows the exact Set-Cookie header the browser receives. TestClient keeps a cookie jar like a browser so a cookie set by one call is sent on the next. It runs the app inside the same Python process and the Testing module covers it in depth.

```python
from fastapi import FastAPI, Response
from fastapi.testclient import TestClient

app = FastAPI()

@app.post("/login")
def login(response: Response):
    response.set_cookie(key="session_id", value="abc123", httponly=True, max_age=3600)
    return {"message": "Logged in"}

client = TestClient(app)
r = client.post("/login")
print(r.json())
print(r.headers["set-cookie"])
print(client.cookies.get("session_id"))

# {'message': 'Logged in'}
# session_id=abc123; HttpOnly; Max-Age=3600; Path=/; SameSite=lax
# abc123
```

### 5.2 A slightly bigger example

A protected endpoint reads that session cookie back and rejects the request with 401 if it is missing. The first call has no cookie. The second call comes after login so the cookie jar sends it automatically.

```python
from fastapi import Cookie, FastAPI, HTTPException, Response
from fastapi.testclient import TestClient

app = FastAPI()

@app.post("/login")
def login(response: Response):
    response.set_cookie(key="session_id", value="abc123", httponly=True)
    return {"message": "Logged in"}

@app.get("/profile")
def profile(session_id: str | None = Cookie(default=None)):
    if session_id is None:
        raise HTTPException(status_code=401, detail="Please log in first")
    return {"session": session_id}

client = TestClient(app)
print(client.get("/profile").status_code)
client.post("/login")
print(client.get("/profile").json())

# 401
# {'session': 'abc123'}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> OWASP guidance for session management recommends exactly this combination. The session cookie should be httponly so scripts cannot read it secure so it never travels over plain HTTP and samesite so cross site request forgery is harder. The value itself must be a long random id with no user data inside and the server must expire it on logout and after a period of inactivity.

---

## 6. Code Implementation

A login logout and profile flow with all three security settings and a one day max_age. The client uses an https base URL because a browser never sends a secure cookie over plain http and the TestClient follows the same rule.

```python
from fastapi import Cookie, FastAPI, HTTPException, Response
from fastapi.testclient import TestClient

app = FastAPI()

@app.post("/login")
def login(response: Response):
    response.set_cookie(
        key="session_id",
        value="abc123",
        httponly=True,
        secure=True,
        samesite="lax",
        max_age=60 * 60 * 24,
    )
    return {"message": "Logged in"}

@app.get("/profile")
def get_profile(session_id: str | None = Cookie(default=None)):
    if session_id != "abc123":
        raise HTTPException(status_code=401, detail="Not authenticated")
    return {"username": "priya"}

@app.post("/logout")
def logout(response: Response):
    response.delete_cookie(key="session_id", httponly=True, secure=True, samesite="lax")
    return {"message": "Logged out"}

client = TestClient(app, base_url="https://testserver")
print(client.post("/login").headers["set-cookie"])
print(client.get("/profile").json())
gone = client.post("/logout").headers["set-cookie"]
print(gone.split(";")[0], "Max-Age=0" in gone)
print(client.get("/profile").status_code)

# session_id=abc123; HttpOnly; Max-Age=86400; Path=/; SameSite=lax; Secure
# {'username': 'priya'}
# session_id="" True
# 401
```

---

## 7. Libraries & Ecosystem

- Starlette Response providing set_cookie and delete_cookie.
- FastAPI Cookie the typed parameter for reading incoming cookie values.
- Python secrets module for generating long random session ids with token_urlsafe.
- Starlette SessionMiddleware which stores signed session data in a cookie when you do not want your own session table.
- Browsers that store cookies and send them back on matching requests on their own.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets a server recognise the same browser across requests without the client sending credentials again.
- Security settings like httponly secure and samesite reduce common attack risks.
- Reading cookies uses the same typed parameter pattern as other input sources.

### 8.2 Limitations

- Browsers limit each cookie to about 4 KB so cookies are unsuitable for storing large data.
- Mobile apps scripts and other non browser clients must handle cookies themselves.
- Cookie based sessions need server side expiry and logout handling to stay secure.
- Cookies are sent automatically which is why cross site request forgery protection such as samesite is needed.

### 8.3 Alternatives to consider

For mobile apps or other non browser clients token based authentication in an Authorization header covered in the Authentication module is often a better fit than cookies.

---

## 9. Best Practices

- Always set httponly on session cookies since blocking JavaScript access removes a real attack surface.
- Set secure on any cookie carrying session data so it only travels over HTTPS.
- Choose samesite deliberately. lax suits most sites and none needs secure.
- Store only a random id in the cookie and keep user data on the server.
- On logout delete both the cookie and the server side session.

---

## 10. Real Company Usage

The OWASP Session Management Cheat Sheet recommends httponly secure and samesite on session cookies and is the usual reference for security reviews.

Django and Rails both use a session id cookie by default for logged in users and the same pattern is easy to build in FastAPI.

Online shops commonly use a cookie to remember the cart of a visitor who has not logged in yet.

---

## 11. Hands-on Project

This project builds real sessions. Login checks a password creates a random session id and stores it in a dictionary that stands in for a database table. Profile looks the id up. Logout removes both the server side session and the cookie.

```python
import secrets
from fastapi import Cookie, FastAPI, HTTPException, Response
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

USERS = {"priya": "s3cret"}
SESSIONS: dict[str, str] = {}
COOKIE = {"httponly": True, "secure": True, "samesite": "lax"}

class LoginIn(BaseModel):
    username: str
    password: str

@app.post("/login")
def login(data: LoginIn, response: Response):
    if USERS.get(data.username) != data.password:
        raise HTTPException(status_code=401, detail="Wrong username or password")
    session_id = secrets.token_urlsafe(32)
    SESSIONS[session_id] = data.username
    response.set_cookie(key="session_id", value=session_id, max_age=3600, **COOKIE)
    return {"message": f"Welcome {data.username}"}

@app.get("/profile")
def profile(session_id: str | None = Cookie(default=None)):
    username = SESSIONS.get(session_id or "")
    if username is None:
        raise HTTPException(status_code=401, detail="Not authenticated")
    return {"username": username}

@app.post("/logout")
def logout(response: Response, session_id: str | None = Cookie(default=None)):
    SESSIONS.pop(session_id or "", None)
    response.delete_cookie(key="session_id", **COOKIE)
    return {"message": "Logged out"}

client = TestClient(app, base_url="https://testserver")

print(client.post("/login", json={"username": "priya", "password": "wrong"}).status_code)
print(client.post("/login", json={"username": "priya", "password": "s3cret"}).json())
old_session = client.cookies.get("session_id")
print(len(old_session), len(SESSIONS))
print(client.get("/profile").json())
print(client.post("/logout").json(), len(SESSIONS))
print(client.get("/profile").status_code)

client.cookies.set("session_id", old_session, domain="testserver")
print(client.get("/profile").status_code)

plain = TestClient(app)
plain.post("/login", json={"username": "priya", "password": "s3cret"})
print(plain.get("/profile").status_code)

# 401
# {'message': 'Welcome priya'}
# 43 1
# {'username': 'priya'}
# {'message': 'Logged out'} 0
# 401
# 401
# 401
```

Read the output line by line. A wrong password gets 401. A correct login creates one session with a 43 character random id. After logout the session table is empty and profile fails. Putting the old cookie back by hand still fails because the server forgot that session. The last line uses a plain http TestClient. The login works but the secure cookie is never sent back over http so profile returns 401. This is the same thing a browser does on a site without HTTPS.

---

## 12. Production Tips & Debugging

- If a cookie is not sent back check the secure flag against whether the site is actually served over HTTPS.
- If a cookie set by an API on another domain is ignored check samesite and the CORS credentials settings covered in the Middleware module.
- Always set httponly on any cookie carrying a session identifier.
- Check cookie behavior in a real browser through the developer tools Application tab as well as in code.

> **Common mistake**
> 
> Setting a session cookie without httponly so JavaScript in the page can read it. One cross site scripting bug is then enough to steal every logged in user session.

---

## 13. Summary

Cookies let a server store small state in the browser read back automatically on future requests commonly for session management.

- httponly secure and samesite are important security settings to apply deliberately.
- Reading a cookie uses the same Cookie typed parameter pattern and its value is untrusted input.
- The next topic covers Client Information which is about reading details of who is making the request.

