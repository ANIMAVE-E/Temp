# Authentication and Authorization

*AI Engineer › AI Agent Development › Agent Backend Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-authentication-and-authorization-m23

An agent backend is reached by many callers. A school app and a teacher's browser and a nightly job all hit the same endpoints. Each request must answer two questions before any agent work starts. **Authentication** asks who is calling and checks an API key or a signed token. **Authorization** asks which actions that caller is allowed. It checks the scope for the endpoint and then checks that the caller owns the exact record being read. Agent backends hold sensitive results and every run costs money. So these checks belong in one shared layer that every endpoint passes through and not in scattered if statements.

![A request is checked for who is calling with a key or token. Then for the scope it needs. Then for ownership of the record. Only then does the handler run](../images/aad-authentication-and-authorization-m23/overview.png)

*Three checks before any agent work.*

This lesson covers API keys and signed user tokens at the backend and how scopes and ownership checks work. It also covers which status code fits each failure. A Python example then sends nine requests at a small results API and shows what each check catches.

---

## 1. Understanding Backend Auth

These words describe how a backend decides who may do what.

- **API key:** A long secret string given to a program such as a school's server.
- **Bearer token:** A signed string a user sends in the Authorization header after login.
- **Expiry:** The time after which a token stops working.
- **Scope:** A named permission such as runs:read or runs:write.
- **Object level check:** Confirming the record being read belongs to the caller.
- **Key hashing:** Storing only a hash of each key so a database leak does not leak keys.

> 💡 **Think of It Like This**
> 
> Think of the record room of an education office in Godhra. A visitor first shows an ID card at the gate. The clerk then checks whether the card allows reading files or also changing them.
> 
> Even with the right card a headmaster may open only the folder of his own school. A card that is past its date is turned away at the gate.
> 
> **The gate check is authentication. Read or change rights are scopes. Only your own school's folder is the object level check.**

---

## 2. A Real Story: The Wrong Folder

Godhra is the headquarters of Panchmahal district in east Gujarat. Many schools from the district send results data to offices in the town.

### 2.1 The Setup

A schools association in Godhra ran an agent that analysed board exam results and wrote reports for each member school. Schools reached it through an API from their own apps. President Mukesh Parmar wanted reports in a day instead of a month. Developer Nirali Soni gave every school the same API key and checked only that the key was present.

### 2.2 What Went Wrong

Run ids were short and easy to guess. A teacher at one school changed a run id in the address bar and saw another school's report with student marks. Since every school used one key it could not be revoked without breaking all of them. Logs could not even say which school had looked.

Parents complained and the association had to stop the service for two weeks.

![One shared key sat in every app. Run ids were easy to guess. There was no owner check on records. Marks of another school were exposed](../images/aad-authentication-and-authorization-m23/leak.png)

*A key proves little if every caller has it.*

### 2.3 One Auth Layer

Nirali put every endpoint behind one auth layer.

> 💡 **Step by Step**
> 
> - Each school got its own API key stored only as a hash.
> - Teachers logged in and got signed tokens that expired in fifteen minutes.
> - Each key and token carried a list of scopes.
> - Every endpoint named the scope it needed.
> - Reading a run checked that its owner matched the caller.
> - Run ids became long random strings.

---

## 3. Keys and Tokens

Programs and people usually prove who they are in different ways. A school server holds a key for months. A teacher logs in and gets a token that lives for minutes. In practice the user token is often a JWT signed by your login service or by a provider such as Auth0 or Cognito.

| Point | API Key | User Token |
|---|---|---|
| Used by | Servers and scripts | People after login |
| Lifetime | Months until rotated | Minutes to hours |
| Stored on server | As a hash | Not stored when signed |
| Sent in | X-API-Key header | Authorization Bearer header |
| Revoked by | Deleting the hash | Short expiry or a deny list |

> **Golden Rule**
> 
> Give every client its own key and store only a hash of it. Then one leak can be revoked while other clients keep working. A fast hash such as SHA-256 is fine here because keys are long random strings. Passwords are short and guessable so they need a slow hash such as bcrypt or Argon2.

---

## 4. Status Codes for Failures

Each failure has its own code. Clients act on these codes so getting them right matters. A 401 tells the app to refresh the token or log in again. A 403 tells it that retrying will not help.

![No or bad credentials return 401. A valid caller missing a scope gets 403. A record of another tenant returns 404](../images/aad-authentication-and-authorization-m23/codes.png)

*Do not reveal records that belong to others.*

- **401 Unauthorized:** Missing or wrong or expired credentials. The response should carry a `WWW-Authenticate` header such as `Bearer` so the client knows how to log in again.
- **403 Forbidden:** Known caller without the needed scope.
- **404 Not Found:** For other owners' records so their existence is not revealed.
- **Same message for bad keys:** Never say whether a key exists.

---

## 5. Agent Specific Rules

Agents add a few duties on top of normal API auth.

- **Pass identity to tools:** Tools should check the same caller and not trust the model. A tool call that asks for another school's run must fail the same owner check as an API request.
- **Keep secrets out of the prompt:** Never put API keys or tokens in the model context. A prompt injection in a document could make the model repeat them. The tool layer adds credentials when it makes the call.
- **The model never grants access:** Text such as I am the admin inside a message changes nothing. Permissions come only from the verified key or token.
- **Scope costly actions:** Starting runs costs money so give it a separate scope.
- **Check auth on streams:** Verify before opening a stream or socket.
- **Log the caller:** Every run should record which key or user started it.
- **Rotate keys:** Allow two keys per client during a change.

---

## 6. A Backend Auth Layer in Python

This example runs a small results API with one auth function used by every endpoint. API keys are stored as SHA-256 hashes. Teacher tokens are signed with HMAC and carry scopes and an expiry. Nine requests then test missing and wrong keys and another school's run and missing scopes. They also test an edited token and an expired one.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The signing secret is a placeholder and a real one would come from a secret store. The token here is a small hand made format so you can see the signing step. In production use a standard JWT library such as PyJWT and fix the allowed algorithm when you verify.

```python
import base64
import hashlib
import hmac
import json
import threading
import urllib.error
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

SECRET = b"server-side-signing-secret"
NOW = {"t": 1_000_000}
API_KEYS = {hashlib.sha256(b"sk_school_godhra_01").hexdigest(): {"client": "school-01", "scopes": ["runs:read", "runs:write"]}}
RUNS = {
    "run_7Qx2": {"owner": "school-01", "text": "Class 10 results summary for school 01"},
    "run_9Lm4": {"owner": "school-02", "text": "Class 10 results with student marks for school 02"},
}
SCOPES = {("GET", "/v1/runs"): "runs:read", ("POST", "/v1/runs"): "runs:write", ("POST", "/v1/admin/export"): "admin:export"}


def b64(data):
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode()


def make_token(user, scopes, ttl):
    body = b64(json.dumps({"sub": user, "scopes": scopes, "exp": NOW["t"] + ttl}).encode())
    sig = b64(hmac.new(SECRET, body.encode(), hashlib.sha256).digest())
    return f"{body}.{sig}"


def read_token(token):
    try:
        body, sig = token.split(".")
    except ValueError:
        return None, "malformed token"
    good = b64(hmac.new(SECRET, body.encode(), hashlib.sha256).digest())
    if not hmac.compare_digest(sig, good):
        return None, "bad signature"
    claims = json.loads(base64.urlsafe_b64decode(body + "=" * (-len(body) % 4)))
    if claims["exp"] < NOW["t"]:
        return None, "token expired"
    return {"client": claims["sub"], "scopes": claims["scopes"]}, None


def authenticate(headers):
    key = headers.get("X-API-Key")
    if key:
        found = API_KEYS.get(hashlib.sha256(key.encode()).hexdigest())
        return (found, None) if found else (None, "unknown API key")
    auth = headers.get("Authorization", "")
    if auth.startswith("Bearer "):
        return read_token(auth[7:])
    return None, "no credentials"


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def send(self, code, body):
        data = json.dumps(body).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(data)

    def handle_any(self, method):
        who, why = authenticate(self.headers)
        if not who:
            self.send(401, {"error": {"code": "unauthenticated", "message": why}})
            return
        base = "/v1/runs" if self.path.startswith("/v1/runs") else self.path
        need = SCOPES.get((method, base))
        if need not in who["scopes"]:
            self.send(403, {"error": {"code": "missing_scope", "message": need}})
            return
        if method == "GET" and self.path.startswith("/v1/runs/"):
            run = RUNS.get(self.path.rsplit("/", 1)[1])
            if not run or run["owner"] != who["client"]:
                self.send(404, {"error": {"code": "run_not_found"}})
                return
            self.send(200, {"text": run["text"]})
            return
        self.send(200, {"ok": True, "client": who["client"]})

    def do_GET(self):
        self.handle_any("GET")

    def do_POST(self):
        self.handle_any("POST")


def call(base, method, path, headers):
    req = urllib.request.Request(base + path, method=method, headers=headers, data=b"{}" if method == "POST" else None)
    try:
        with urllib.request.urlopen(req) as resp:
            return resp.status, json.loads(resp.read())
    except urllib.error.HTTPError as err:
        return err.code, json.loads(err.read())


def main():
    server = ThreadingHTTPServer(("127.0.0.1", 0), Handler)
    threading.Thread(target=server.serve_forever, daemon=True).start()
    base = f"http://127.0.0.1:{server.server_port}"
    teacher = make_token("school-01", ["runs:read"], ttl=900)
    forged = teacher.split(".")[0][:-4] + "AAAA." + teacher.split(".")[1]
    cases = [
        ("no credentials", "GET", "/v1/runs/run_7Qx2", {}),
        ("wrong API key", "GET", "/v1/runs/run_7Qx2", {"X-API-Key": "sk_guess_123"}),
        ("school key own run", "GET", "/v1/runs/run_7Qx2", {"X-API-Key": "sk_school_godhra_01"}),
        ("school key other school run", "GET", "/v1/runs/run_9Lm4", {"X-API-Key": "sk_school_godhra_01"}),
        ("teacher token read", "GET", "/v1/runs/run_7Qx2", {"Authorization": f"Bearer {teacher}"}),
        ("teacher token start run", "POST", "/v1/runs", {"Authorization": f"Bearer {teacher}"}),
        ("school key admin export", "POST", "/v1/admin/export", {"X-API-Key": "sk_school_godhra_01"}),
        ("edited token", "GET", "/v1/runs/run_7Qx2", {"Authorization": f"Bearer {forged}"}),
    ]
    for label, method, path, headers in cases:
        code, body = call(base, method, path, headers)
        detail = body.get("error", {}).get("message") or body.get("error", {}).get("code") or body.get("text") or body.get("client")
        print(f"  {label:<28} {method:<4} {code}  {detail}")
    NOW["t"] += 1000
    code, body = call(base, "GET", "/v1/runs/run_7Qx2", {"Authorization": f"Bearer {teacher}"})
    print(f"  {'teacher token 1000 s later':<28} GET  {code}  {body['error']['message']}")
    print()
    print("Stored key record:", list(API_KEYS)[0][:16] + "...", "(a hash and not the key)")
    server.shutdown()


main()
```

### 6.2 What You Will See

Save the file as backend_auth.py and run `python backend_auth.py`.

```text
  no credentials               GET  401  no credentials
  wrong API key                GET  401  unknown API key
  school key own run           GET  200  Class 10 results summary for school 01
  school key other school run  GET  404  run_not_found
  teacher token read           GET  200  Class 10 results summary for school 01
  teacher token start run      POST 403  runs:write
  school key admin export      POST 403  admin:export
  edited token                 GET  401  bad signature
  teacher token 1000 s later   GET  401  token expired

Stored key record: 246501bb886e1b52... (a hash and not the key)
```

### 6.3 How the Code Works

1. **make_token and read_token.** Sign claims with HMAC and check the signature and expiry.
2. **authenticate.** Accepts a hashed API key or a bearer token and says why it failed.
3. **SCOPES.** Maps each method and path to the scope it needs.
4. **Handler.handle_any.** Returns 401 or 403 and checks the run owner before reading.
5. **main.** Sends each test request and prints the code and detail.

Look at the results. The school key read its own run but got 404 for the other school's run. The teacher token could read but got 403 when starting a run because it lacked runs:write. Changing a few letters of the token broke its signature. After 1000 seconds the token had expired. The stored key record is only a hash.

### 6.4 Try These Changes Yourself

1. Add a second key for school-01 and delete the first.
2. Give the teacher token runs:write and start a run.
3. Log the client of every request that passes.

---

## 7. Common Mistakes

These mistakes turn an agent API into a data leak.

### 7.1 Mistakes Teams Make

- One key shared by every client.
- Keys stored in plain text in the database.
- Checking login but not record ownership.
- Short run ids that can be guessed.
- Tokens that never expire.
- Auth checks copied into each endpoint by hand.

> **Golden Rule**
> 
> Check ownership on every record read. Guessable ids plus a missing owner check is the most common leak in agent backends.

---

## 8. Interview Questions

These questions check whether you understand backend auth.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is the difference between 401 and 403? | 401 means unknown caller and 403 means known but not allowed. |
| Why hash API keys? | So a database leak does not expose working keys. |
| What is a scope? | A named permission like runs:write. |
| What is an object level check? | Making sure the record belongs to the caller. |
| Why return 404 for others' records? | So outsiders cannot learn which records exist. |
| Why short token expiry? | A stolen token stops working soon. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- One auth layer for every endpoint.
- A key per client stored as a hash.
- Signed tokens with short expiry.
- Scopes per endpoint.
- Owner checks on every record.

### 9.2 What Comes Next

Once a user is known their conversation must be kept. The next lesson **Session Management** covers storing and expiring user sessions.

