# API Key Authentication

*AI Engineer › FastAPI › Authentication* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/api-key-authentication

This module is about authentication which means checking who is making a request. API key authentication is the simplest common approach. The caller sends one long secret string with every request and the server checks it against the keys it has issued.

An API key usually identifies an application or service rather than a person. That makes it a good fit for server to server calls such as a cron job calling your reporting API or a partner company pulling data from you.

![A client sending an API key verified against known keys the request allowed or rejected](../images/api-key-authentication/1786057326891-266467419.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team in Hyderabad built an internal analytics API used by three other services. None of them were humans so a login page and passwords made no sense. They gave each service its own API key stored in that service's environment settings. When the billing service was moved to a new server and its key was accidentally pasted in a chat group they revoked only that key and issued a new one. The other two services kept working without any change.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Many APIs do not need full user login. They only need to know which application is calling and whether it is allowed to. Building usernames and passwords and sessions for programs is extra work and extra risk.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> API keys give a simple way to say which application is calling and to block unknown callers. One key per caller also lets you track usage and apply limits and revoke a single caller without touching anyone else.

---

## 2. Core Concepts

### 2.1 What an API key represents

An API key is a long random secret such as `sk_6fJ2...`. Whoever holds it can call the API. It identifies the calling application or account. It does not prove which human is sitting at the keyboard which is why user facing apps use the login flows covered later in this module.

### 2.2 Where a key is sent

The usual place is a request header such as `X-API-Key` or `Authorization: Bearer ...`. Some APIs accept it as a query parameter like `?api_key=...` but that is risky. URLs end up in server access logs and proxy logs and browser history. FastAPI offers `APIKeyHeader` and `APIKeyQuery` and `APIKeyCookie` in `fastapi.security`. These classes read the key and also show a lock button in the Swagger docs at `/docs`.

### 2.3 Verifying the key

A dependency reads the key and checks it against the issued keys. If the header is missing `APIKeyHeader` itself returns 401 with the detail Not authenticated. Your own check returns 401 when the key is present but wrong. When comparing against one fixed secret use `secrets.compare_digest` instead of `==` so the comparison time does not leak how many characters matched.

### 2.4 Key storage and rotation

Treat API keys like passwords. Never hard code real keys in source code. Generate them with `secrets.token_urlsafe` and show the raw key to the caller only once. Store only a SHA-256 hash of it in the database so a leaked database does not leak working keys. Rotation means issuing a new key while the old one still works then revoking the old one once the caller has switched. This avoids any downtime.

| Location | Security Consideration |
|---|---|
| Header such as X-API-Key | Not written into URL logs or browser history. The preferred choice |
| Query parameter | Appears in access logs and browser history and shared links |
| Cookie | Sent automatically by browsers so it needs CSRF protection. Rarely used for API keys |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using API key authentication**
> 
> - Generate a unique random key for each calling application and store only its hash.
> - Give the raw key to the caller once over a safe channel.
> - The client sends the key on every request in a header.
> - A dependency hashes the received key and looks it up.
> - A known key that is not revoked lets the request through and tells the endpoint who is calling. Otherwise the API returns 401.

![An API key sent via a header or sometimes a query parameter headers generally preferred](../images/api-key-authentication/1786057329175-101939626.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

An API key identifies a calling application. A user login identifies an individual person. Many products use both. People log in to a dashboard and from there they create API keys for their scripts.

![An API key identifying a calling application a user login identifying an individual person](../images/api-key-authentication/1786057330755-903269735.png)

In larger systems the key check often happens at an API gateway such as AWS API Gateway or Kong before the request reaches FastAPI. The gateway also counts usage per key. Doing it in FastAPI as shown here is perfectly fine for small and medium services.

---

## 5. Examples

### 5.1 A simple example

An internal analytics endpoint protected by one shared key read from an environment variable. The dependency is attached with `dependencies=[...]` because the endpoint does not need any value back from it.

```python
import os
import secrets

from fastapi import Depends, FastAPI, HTTPException
from fastapi.security import APIKeyHeader
from fastapi.testclient import TestClient

os.environ.setdefault("ANALYTICS_API_KEY", "dev-key-change-me")

app = FastAPI()
api_key_header = APIKeyHeader(name="X-API-Key")


def require_api_key(api_key: str = Depends(api_key_header)) -> None:
    expected = os.environ["ANALYTICS_API_KEY"]
    if not secrets.compare_digest(api_key, expected):
        raise HTTPException(status_code=401, detail="Invalid API key")


@app.get("/analytics/daily", dependencies=[Depends(require_api_key)])
def daily_stats():
    return {"visits": 1520}


client = TestClient(app)
print(client.get("/analytics/daily", headers={"X-API-Key": "dev-key-change-me"}).json())
wrong = client.get("/analytics/daily", headers={"X-API-Key": "guess"})
print(wrong.status_code, wrong.json())
missing = client.get("/analytics/daily")
print(missing.status_code, missing.json(), missing.headers.get("www-authenticate"))

```

Output:

```text
{'visits': 1520}
401 {'detail': 'Invalid API key'}
401 {'detail': 'Not authenticated'} APIKey
```

The second 401 came from APIKeyHeader itself because the header was missing. It also set the WWW-Authenticate header.

### 5.2 A slightly bigger example

A public weather API with one key per developer. Keys are stored as hashes and each key carries a plan with a request limit. The free plan developer gets 429 Too Many Requests after three calls while the pro developer keeps working.

```python
import hashlib
from collections import Counter

from fastapi import Depends, FastAPI, HTTPException
from fastapi.security import APIKeyHeader
from fastapi.testclient import TestClient

app = FastAPI()
api_key_header = APIKeyHeader(name="X-API-Key")


def hash_key(raw_key: str) -> str:
    return hashlib.sha256(raw_key.encode()).hexdigest()


DEVELOPERS = {
    hash_key("wx_live_priya_7f3k"): {"developer": "priya", "plan": "free", "limit": 3},
    hash_key("wx_live_rahul_9q2m"): {"developer": "rahul", "plan": "pro", "limit": 1000},
}
usage = Counter()


def current_developer(api_key: str = Depends(api_key_header)) -> dict:
    record = DEVELOPERS.get(hash_key(api_key))
    if record is None:
        raise HTTPException(status_code=401, detail="Invalid API key")
    if usage[record["developer"]] >= record["limit"]:
        raise HTTPException(status_code=429, detail=f"{record['plan']} plan limit reached")
    usage[record["developer"]] += 1
    return record


@app.get("/weather/{city}")
def weather(city: str, dev: dict = Depends(current_developer)):
    return {"city": city, "temp_c": 31, "served_to": dev["developer"]}


client = TestClient(app)
for _ in range(4):
    r = client.get("/weather/indore", headers={"X-API-Key": "wx_live_priya_7f3k"})
    print(r.status_code, r.json())
print(client.get("/weather/pune", headers={"X-API-Key": "wx_live_rahul_9q2m"}).json())
print(dict(usage))

```

Output:

```text
200 {'city': 'indore', 'temp_c': 31, 'served_to': 'priya'}
200 {'city': 'indore', 'temp_c': 31, 'served_to': 'priya'}
200 {'city': 'indore', 'temp_c': 31, 'served_to': 'priya'}
429 {'detail': 'free plan limit reached'}
{'city': 'pune', 'temp_c': 31, 'served_to': 'rahul'}
{'priya': 3, 'rahul': 1}
```

A real service keeps the usage counter in Redis or a database with a time window such as per day. The in memory Counter here resets when the app restarts.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Weather and maps APIs such as OpenWeatherMap and Google Maps Platform give each developer a key. The key decides which plan applies and how many calls are allowed. Stripe goes further. It has separate test and live keys with prefixes like `sk_test_` and `sk_live_` so a developer can see at a glance which kind of key they are using.

---

## 6. Code Implementation

An endpoint protected by a reusable API key dependency. Only SHA-256 hashes of the keys are kept in the server and the dependency returns the caller name to the endpoint.

```python
import hashlib

from fastapi import FastAPI, HTTPException, Security
from fastapi.security import APIKeyHeader

app = FastAPI()

api_key_header = APIKeyHeader(name="X-API-Key")

KEY_HASHES = {
    hashlib.sha256(b"key-abc123").hexdigest(): "internal-service-1",
    hashlib.sha256(b"key-def456").hexdigest(): "internal-service-2",
}


def verify_api_key(api_key: str = Security(api_key_header)) -> str:
    key_hash = hashlib.sha256(api_key.encode()).hexdigest()
    caller = KEY_HASHES.get(key_hash)
    if caller is None:
        raise HTTPException(status_code=401, detail="Invalid API key")
    return caller


@app.get("/analytics")
def get_analytics(caller: str = Security(verify_api_key)):
    return {"caller": caller, "data": []}

```

`Security` works like `Depends` but also lets you declare OAuth2 scopes which later topics use. For a plain API key either one is fine. In a real project load the hashes from a database or a secrets manager instead of writing them in code.

---

## 7. Libraries & Ecosystem

- FastAPI security classes APIKeyHeader and APIKeyQuery and APIKeyCookie which read the key and add it to the OpenAPI docs.
- Python `secrets` for generating keys and constant time comparison and `hashlib` for hashing them.
- Secrets managers such as AWS Secrets Manager or environment variables for storing the keys a service uses to call others.
- Rate limiting tools such as slowapi or a Redis counter keyed by the same API key.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Simple to implement and to explain to API users.
- Fits server to server calls where a human login makes no sense.
- One key per caller makes usage tracking and limits and revocation easy.

### 8.2 Limitations

- A leaked key gives the holder access until it is revoked.
- Keys usually do not expire on their own unlike short lived tokens.
- It does not identify an individual human so it is a poor fit for user login.
- Keys must be sent over HTTPS or anyone on the network can read them.

### 8.3 Alternatives to consider

For user login flows the later topics cover HTTP Basic Auth and JWT and the OAuth2 password flow. For calls between your own services inside a private network mutual TLS or short lived tokens from a cloud identity system are stronger than long lived keys.

---

## 9. Best Practices

- Send API keys in headers and never in query parameters.
- Issue a unique key per calling application and never share one key for everything.
- Generate keys with the secrets module and store only their hashes.
- Use a recognisable prefix so leaked keys can be spotted by secret scanners.
- Support two active keys per caller so rotation causes no downtime.

---

## 10. Real Company Usage

Public data APIs such as OpenWeatherMap give every developer a key and apply plan limits per key.

Stripe and OpenAI issue secret API keys with clear prefixes and let users create and revoke several keys from their dashboards.

GitHub secret scanning looks for known key formats pushed to public repositories and alerts the provider so leaked keys can be revoked quickly.

---

## 11. Hands-on Project

Build a small key management flow. Keys are generated with the secrets module and stored only as hashes. The test issues a key and then rotates it by issuing a second one. Both work during the overlap and after the old one is revoked only the new one works.

```python
import hashlib
import secrets
from datetime import datetime, timezone

from fastapi import Depends, FastAPI, HTTPException
from fastapi.security import APIKeyHeader
from fastapi.testclient import TestClient

app = FastAPI()
api_key_header = APIKeyHeader(name="X-API-Key")

key_store: dict[str, dict] = {}


def hash_key(raw_key: str) -> str:
    return hashlib.sha256(raw_key.encode()).hexdigest()


def issue_key(service: str) -> str:
    raw_key = "sk_" + secrets.token_urlsafe(32)
    key_store[hash_key(raw_key)] = {
        "service": service,
        "prefix": raw_key[:7],
        "created": datetime.now(timezone.utc),
        "revoked": False,
    }
    return raw_key


def revoke_key(raw_key: str) -> None:
    key_store[hash_key(raw_key)]["revoked"] = True


def verify_api_key(api_key: str = Depends(api_key_header)) -> str:
    record = key_store.get(hash_key(api_key))
    if record is None or record["revoked"]:
        raise HTTPException(status_code=401, detail="Invalid API key")
    return record["service"]


@app.get("/reports")
def reports(service: str = Depends(verify_api_key)):
    return {"service": service, "reports": ["sales", "traffic"]}


client = TestClient(app)

old_key = issue_key("billing-service")
print("old key works:", client.get("/reports", headers={"X-API-Key": old_key}).status_code)

new_key = issue_key("billing-service")
print("both work during rotation:",
      client.get("/reports", headers={"X-API-Key": old_key}).status_code,
      client.get("/reports", headers={"X-API-Key": new_key}).status_code)

revoke_key(old_key)
print("after revoke:",
      client.get("/reports", headers={"X-API-Key": old_key}).status_code,
      client.get("/reports", headers={"X-API-Key": new_key}).status_code)

print("no key:", client.get("/reports").status_code)
print("stored values are hashes:", old_key not in str(key_store))

```

Output:

```text
old key works: 200
both work during rotation: 200 200
after revoke: 401 200
no key: 401
stored values are hashes: True
```

As an extra step add a POST /keys endpoint that only an admin key can call and that returns a freshly issued key once.

---

## 12. Production Tips & Debugging

- If a key that looks valid fails check for extra spaces or a newline copied from an environment file.
- If every request returns 401 Not authenticated check the header name. It must match the name given to APIKeyHeader.
- Never log raw API keys even in error messages. Log the short prefix instead.
- Revoke a key the moment you suspect it leaked and then issue a replacement.

> **Common mistake**
> 
> Hard coding real API keys in the source code and pushing them to Git. Anyone with access to the repository or its history can then call the API. Keep keys in environment variables or a secrets manager and store only hashes on the server.

---

## 13. Summary

API key authentication checks that the calling application holds a valid secret and tells your endpoint who it is.

- Send keys in headers and issue one per caller.
- Generate keys with secrets and store only their hashes and support rotation.
- It fits server to server communication and not user login flows.
- The next topic covers HTTP Basic Auth which is a simple standard scheme that sends a username and password.

