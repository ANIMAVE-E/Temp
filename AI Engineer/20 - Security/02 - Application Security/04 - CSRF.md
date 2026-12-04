# CSRF

*AI Engineer › Security › Application Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/security/csrf

CORS covered in the previous lesson controlled which origins can read a response. This lesson covers CSRF protection Cross-Site Request Forgery confirming a state-changing request genuinely reflects a logged-in user's real intent not a hidden trick from a malicious page.

![A malicious site secretly submitting a request using a logged-in user's own browser CSRF protection stopping that hidden unwanted action from ever succeeding every real action confirmed to genuinely come from the user's own intent](../images/csrf/1785975981386-759025595.png)

*This is exactly what CSRF protection prevents: a hidden unauthorized action being secretly submitted using a logged-in user's own browser.*

---

## 1. Introduction

### 1.1 What is it?

Cross-Site Request Forgery (CSRF) is an attack where a malicious page makes the user's browser send a state-changing request to your site. The browser attaches the user's session cookie automatically so the request looks genuine. CSRF protection confirms that such a request really came from your own pages.

### 1.2 Why does it exist?

CORS covered in the previous lesson controls which origins can read a response. CSRF protection exists for a related but distinct risk a state-changing request submitted without the browser needing to read anything back at all.

### 1.3 Why should you learn it?

Any app that keeps users logged in with cookies is exposed to CSRF. That includes AI products where one forged request could change an account email delete chat history or spend paid credits. Defences such as SameSite cookies CSRF tokens and Origin checks are simple once you understand why the attack works.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A signed verified check requires a genuine signature before a bank will process it rather than accepting any request just because it came from an account holder's address. CSRF protection requires that same genuine verifiable proof of intent for every state-changing request.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's logged-in users could have their accounts silently changed by visiting an unrelated malicious page in another browser tab since the site trusted any request carrying a valid session cookie. Adding CSRF tokens closed that gap.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> CORS covered in the previous lesson primarily protects against reading a response. CSRF protection is needed separately since a malicious page can submit a state-changing request without ever needing to read the response back.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| CSRF token | A secret unpredictable value tied to the user's session that your pages include in forms or headers and an attacker's page cannot read |
| State-changing request | An action that modifies data like a password change payment or delete. These should never use GET |
| Forged request | A request sent by the user's browser because another site told it to without the user's intent |
| SameSite cookie attribute | Tells the browser whether to send a cookie on requests started by other sites. Lax and Strict block most cross-site POSTs |
| Origin and Sec-Fetch-Site headers | Headers the browser adds that reveal where a request came from. Pages cannot fake them |

### 3.2 Fundamental principles

CSRF works because browsers attach cookies to every request to a site no matter which page started it. The attacker cannot read the response because of the Same-Origin Policy from the CORS lesson but they do not need to: the damage is done when the server processes the request. So the defence must make the server able to tell its own requests apart from forged ones.

![CORS covered in the previous lesson controlling which origins can read a response compared with CSRF protection confirming a state-changing request genuinely reflects user intent](../images/csrf/1785975983510-69955662.png)

*This comparison shows exactly how CSRF protection addresses a distinct risk from CORS focused on genuine intent rather than response visibility.*

### 3.3 Important components

- The CSRF token a secret value tied to the session that only your own pages can read and send back.
- SameSite cookies that stop the browser from sending the session cookie on most cross-site requests.
- Origin or Fetch Metadata checks that reject state-changing requests coming from other sites.
- State-changing requests that use POST PUT PATCH or DELETE and never GET.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A logged-in user's browser visits a malicious page in another tab.
> - The malicious page secretly submits a request to your site using the user's existing session.
> - The request is checked for whether it includes a valid unique CSRF token proving real user intent.
> - A valid token lets the request proceed a missing or invalid token gets rejected.

### 4.2 Internal processing

A malicious page attempts a hidden request using an active session and the presence or absence of a valid CSRF token determines whether that request proceeds or gets rejected.

![A logged-in user's browser visits a malicious page in another tab the malicious page secretly submitting a request to your site using the user's existing session checking if the request includes a valid unique CSRF token proving real user intent the request proceeding since a genuine trusted page included the token if yes the request getting rejected since only your own trusted page knows the token if no](../images/csrf/1785975985651-175125122.png)

*This flow is exactly the practical process behind confirming a state-changing request genuinely reflects user intent.*

### 4.3 Data flow

CSRF protection matters despite a user already being logged in because a valid session alone does not prove a request reflects genuine user intent it stops a hidden unauthorized action from silently succeeding on a user's behalf and it complements CORS covered in the previous lesson addressing state-changing requests specifically.

![Why CSRF protection matters despite a user already being logged in including a valid session alone not proving a request reflects genuine user intent stopping a hidden unauthorized action from silently succeeding on a user's behalf and complementing CORS covered in the previous lesson addressing state-changing requests specifically](../images/csrf/1785975987437-882602794.png)

*Recognizing these benefits together is exactly why CSRF protection matters even for an already authenticated logged-in user.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Your page receives a CSRF token linked to the user's session and sends it back in a hidden form field or a custom header on every state-changing request. The server checks the token with a constant-time comparison and also checks the Origin or Sec-Fetch-Site header. Session cookies are set with SameSite=Lax or Strict as an extra layer. A request that fails these checks is rejected with 403.

![A trusted page including a unique secret CSRF token in every state-changing form the server verifying that token matches the one issued for this user's session a matching token confirming the request genuinely came from the trusted page a missing or mismatched token getting rejected as a likely forged request](../images/csrf/1785975989163-492582166.png)

*This end-to-end view is exactly how CSRF tokens confirm a state-changing request genuinely originated from a trusted page.*

### 5.2 Component interaction

- The next lesson covers Session Security protecting a user's session itself from hijacking or misuse.
- It complements CORS covered in the previous lesson. CORS controls who can read responses and CSRF protection controls which requests are accepted.
- It connects to Authentication covered in Module 1 protecting the session that authentication establishes.

### 5.3 Scalability considerations

Token checks are cheap. A signed token computed with HMAC from the session ID needs no extra storage which makes it easy to scale across many servers.

### 5.4 Where it fits in production

CSRF protection typically runs on every state-changing endpoint verifying a valid token before processing the requested action.

---

## 6. Examples

### 6.1 Beginner example

Store a random token with each session put it in your forms and compare it on submit. Use secrets.compare_digest for the comparison so the time taken does not leak how many characters matched.

```python
import secrets

sessions = {}

def start_session(user):
    session_id = secrets.token_urlsafe(16)
    sessions[session_id] = {"user": user, "csrf": secrets.token_urlsafe(32)}
    return session_id

def verify_csrf_token(session_id, submitted_token):
    expected = sessions.get(session_id, {}).get("csrf")
    if not expected or not submitted_token:
        return False
    return secrets.compare_digest(submitted_token, expected)

if __name__ == "__main__":
    sid = start_session("asha")
    form_token = sessions[sid]["csrf"]
    print("Form from our page:", verify_csrf_token(sid, form_token))
    print("Forged form:", verify_csrf_token(sid, "guessed_token"))
    print("Missing token:", verify_csrf_token(sid, None))

# Output:
# Form from our page: True
# Forged form: False
# Missing token: False
```

### 6.2 Intermediate example

Browsers add Origin and Sec-Fetch-Site headers that a page cannot fake. Checking them on every state-changing request blocks cross-site requests even before token checks and is now a recommended defence. Safe methods like GET are allowed because they must never change state.

```python
TRUSTED_ORIGINS = {"https://app.example.com"}
SAFE_METHODS = {"GET", "HEAD", "OPTIONS"}

def allow_request(method, headers):
    if method in SAFE_METHODS:
        return True, "safe method"
    site = headers.get("Sec-Fetch-Site")
    if site is not None:
        return site in {"same-origin", "none"}, f"Sec-Fetch-Site={site}"
    origin = headers.get("Origin")
    if origin is not None:
        return origin in TRUSTED_ORIGINS, f"Origin={origin}"
    return False, "no Origin or Fetch Metadata header"

if __name__ == "__main__":
    tests = [
        ("POST", {"Sec-Fetch-Site": "same-origin", "Origin": "https://app.example.com"}),
        ("POST", {"Sec-Fetch-Site": "cross-site", "Origin": "https://evil.test"}),
        ("POST", {"Origin": "https://evil.test"}),
        ("GET", {"Sec-Fetch-Site": "cross-site"}),
    ]
    for method, headers in tests:
        allowed, reason = allow_request(method, headers)
        print(f"{method:4} {'allowed' if allowed else 'BLOCKED':7} ({reason})")

# Output:
# POST allowed (Sec-Fetch-Site=same-origin)
# POST BLOCKED (Sec-Fetch-Site=cross-site)
# POST BLOCKED (Origin=https://evil.test)
# GET  allowed (safe method)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In 2008 Princeton researchers William Zeller and Edward Felten reported CSRF flaws in several major sites including ING Direct where a forged request could transfer money from a logged-in customer and YouTube where attackers could perform actions as the user. The sites fixed them with CSRF tokens.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete FastAPI example using a signed token. The token is an HMAC of the session ID so the server can verify it without storing anything. The session cookie uses HttpOnly Secure and SameSite=Lax.

```python
import hashlib
import hmac
import secrets

from fastapi import Cookie, FastAPI, Header, HTTPException, Response
from fastapi.testclient import TestClient

SECRET_KEY = secrets.token_bytes(32)
app = FastAPI()

def csrf_for(session_id: str) -> str:
    return hmac.new(SECRET_KEY, session_id.encode(), hashlib.sha256).hexdigest()

@app.post("/login")
def login(response: Response):
    session_id = secrets.token_urlsafe(16)
    response.set_cookie("session", session_id, httponly=True, secure=True, samesite="lax")
    return {"csrf_token": csrf_for(session_id)}

@app.post("/settings/email")
def change_email(payload: dict, session: str | None = Cookie(default=None),
                 x_csrf_token: str | None = Header(default=None)):
    if session is None:
        raise HTTPException(status_code=401, detail="not logged in")
    if x_csrf_token is None or not hmac.compare_digest(x_csrf_token, csrf_for(session)):
        raise HTTPException(status_code=403, detail="CSRF check failed")
    return {"email": payload["email"]}

if __name__ == "__main__":
    client = TestClient(app, base_url="https://testserver")
    token = client.post("/login").json()["csrf_token"]

    ok = client.post("/settings/email", json={"email": "asha@example.com"},
                     headers={"X-CSRF-Token": token})
    print("Our frontend:", ok.status_code, ok.json())

    forged = client.post("/settings/email", json={"email": "attacker@evil.test"})
    print("Forged request:", forged.status_code, forged.json())

    other = client.post("/settings/email", json={"email": "attacker@evil.test"},
                        headers={"X-CSRF-Token": csrf_for("some-other-session")})
    print("Token from another session:", other.status_code, other.json())

# Output:
# Our frontend: 200 {'email': 'asha@example.com'}
# Forged request: 403 {'detail': 'CSRF check failed'}
# Token from another session: 403 {'detail': 'CSRF check failed'}
```

### 7.2 Code explanation

- login sets the session cookie and returns a CSRF token computed with HMAC from the session ID and a server secret.
- change_email accepts the request only if the X-CSRF-Token header matches the token for the session cookie using hmac.compare_digest.
- The forged request still carries the session cookie just like a browser would send it but has no token so it gets 403.
- A token from a different session also fails because each token is bound to one session.

### 7.3 Best coding practices

- Generate tokens with the secrets module or HMAC and compare them with a constant-time function.
- Bind each token to a session so a stolen token from another account is useless.
- Verify the CSRF token on every state-changing endpoint not just some.
- Set session cookies with SameSite=Lax or Strict plus Secure and HttpOnly.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Django's built-in CsrfViewMiddleware and Rails' protect_from_forgery give CSRF protection by default.
- Flask-WTF adds CSRF tokens to Flask forms.
- FastAPI and Starlette have no built-in CSRF protection so teams add a middleware such as starlette-csrf or write a check like the one above.

### 8.2 Frameworks

Authentication covered in Module 1 establishes the session that CSRF protection then defends. APIs that use a bearer token in the Authorization header instead of cookies are not exposed to classic CSRF because browsers do not attach that header automatically.

### 8.3 Tools

The OWASP CSRF Prevention Cheat Sheet is the standard reference and browser developer tools show the Origin and Sec-Fetch-Site headers on each request.

### 8.4 When to use each

Use CORS covered in the previous lesson to control cross-origin response access. Use CSRF protection to confirm state-changing requests come from your own pages. For cookie based sessions combine SameSite cookies with tokens or Origin checks.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A valid session alone does not prove a request reflects genuine user intent.
- Stops a hidden unauthorized action from silently succeeding on a user's behalf.

### 9.2 Drawbacks

- CSRF protection adds work to every state-changing form or API call.
- Misconfigured token handling can block legitimate requests such as forms left open across a session refresh.
- SameSite alone is not enough because same-site subdomains and older browsers can still send the cookie.

### 9.3 Trade-offs

CSRF protection trades some implementation effort for essential protection against a genuinely dangerous hidden attack.

### 9.4 Common mistakes

- Protecting only some state-changing endpoints while leaving others unprotected.
- Using a predictable or reused token or comparing it with == instead of a constant-time function.
- Changing state with GET requests which can be triggered by a simple image tag.
- Assuming CORS stops CSRF. CORS hides responses but the forged request is still processed.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice following the OWASP CSRF Prevention Cheat Sheet is to use the framework's built-in CSRF protection add SameSite cookies and check Origin or Fetch Metadata headers as defence in depth.

### 10.2 Optimization techniques

Use signed tokens tied to the session so verification needs no database lookup.

### 10.3 Performance recommendations

Keep token verification lightweight since it runs on every state-changing request.

---

## 11. Real Company Usage

### 11.1 Princeton research

Zeller and Felten's 2008 paper Cross-Site Request Forgeries: Exploitation and Prevention showed CSRF flaws in major sites including ING Direct and YouTube.

### 11.2 Google Chrome

In 2020 Chrome started treating cookies without a SameSite attribute as SameSite=Lax by default which blocks many classic CSRF attacks.

### 11.3 Django

Django enables CsrfViewMiddleware by default and requires a csrf_token in every POST form rendered by its templates.

### 11.4 Ruby on Rails

Rails includes protect_from_forgery which adds an authenticity token to forms and checks it on every non-GET request.

### 11.5 OWASP

OWASP's CSRF Prevention Cheat Sheet recommends synchronizer or signed tokens Fetch Metadata checks and SameSite cookies.

### 11.6 Production architecture

A typical production architecture sets session cookies with SameSite=Lax Secure and HttpOnly checks Origin or Sec-Fetch-Site in middleware and requires a session bound CSRF token on every state-changing endpoint.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out a CSRF protection layer for a hypothetical account settings form.

### 12.2 Step-by-step implementation

1. Create a login route that sets a SameSite session cookie and returns a CSRF token.
2. Add a settings route that changes the user's email and checks the token with a constant-time comparison.
3. Test the flow with a valid token a missing token and a token from another session.
4. Add an Origin or Sec-Fetch-Site check and decide what message to show when verification fails.

### 12.3 Production-ready approach

A production-ready approach uses the framework's CSRF support or a small shared middleware so every state-changing endpoint is protected by default rather than one by one.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a state-changing endpoint accidentally left without CSRF protection creating an inconsistent security gap.

### 13.2 Debugging techniques

When a legitimate request unexpectedly fails verify the token is being generated and submitted correctly through the entire flow.

### 13.3 Monitoring

Monitor for repeated CSRF verification failures that could signal either a bug or an active attack attempt.

### 13.4 Logging

Log failed CSRF verifications without logging the token value itself supporting review while protecting the secret.

### 13.5 Security

Combine CSRF protection with XSS prevention. If an attacker can run script on your own origin through XSS they can read the CSRF token and the protection is bypassed.

### 13.6 Cost optimization

Preventing a CSRF exploit avoids the potentially serious cost of unauthorized actions taken on real users' behalf.

---

## 14. Summary

### 14.1 Key takeaways

- CSRF tricks a logged-in user's browser into sending a request it did not intend.
- Cookies are sent automatically so the server needs tokens SameSite cookies or Origin checks to tell real requests apart.
- CORS does not stop CSRF because the forged request is still processed.

### 14.2 Important points to remember

- Protect every state-changing endpoint consistently and never change state with GET.
- Use session bound unpredictable tokens compared in constant time.
- The next lesson covers Session Security protecting a user's session itself from hijacking or misuse.

### 14.3 Quick revision

CSRF protection confirms a state-changing request really came from your own pages using session bound tokens SameSite cookies and Origin checks. The next lesson covers Session Security protecting a user's session itself from hijacking or misuse.

