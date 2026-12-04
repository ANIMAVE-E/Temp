# Authentication

*AI Engineer › LangGraph › Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/authentication-3

Module 23's Authentication topic checked a simple API key or JWT to decide whether a caller may reach the endpoint at all. That is enough for an internal tool or a single trusted client. This topic goes one level deeper and verifies which individual end user is calling. In practice this means OpenID Connect (OIDC) login through a provider like Google or through a company's single sign-on (SSO) system. You need it as soon as a product has many real human users instead of one shared client.

The difference is in the question being answered. Module 23 answered "is this caller allowed to call the API at all". This topic answers "which specific person is this". A multi-user agent needs both answers because every thread and every memory and every tool call must belong to someone.

![OAuth/SSO verifies a genuine end user beyond Module 23 simple API key check](../images/authentication-3/1786094309902-726089272.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A product that started with Module 23's single API key grew into a real multi-user application. The team soon realised that one shared key told them nothing about which of their thousands of users sent a given request. They added Sign in with Google. Every request now carried a verified user identity. They tied that identity to Module 11's thread IDs so each user's conversation history belonged to that user alone.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A shared API key from Module 23 cannot tell individual end users apart. Without per-user identity you cannot keep one customer's conversations away from another. You also cannot bill or audit or support anyone individually.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> User authentication verifies which specific person is making a request. Every later control in this module depends on it. Authorization needs to know who the user is. Per-user rate limits need it too.

---

## 2. Core Concepts

### 2.1 An identity provider issues the proof

Instead of a key that your own service issues (Module 23's approach) the user proves who they are to a trusted identity provider (IdP). Common IdPs are Google and Microsoft Entra ID and Okta and Auth0 and Keycloak. The user types their password or passkey only on the IdP's page. Your service never sees or stores it.

### 2.2 Verifying the identity provider's token

After login the IdP hands your app a signed ID token. This is a JWT. Your backend verifies it on every request. It checks the signature against the IdP's public keys (published at a JWKS URL). It also checks the iss claim (who issued it) and the aud claim (it was issued for your app) and exp (it has not expired). Only then does it read the user's identity from the sub or email claim.

### 2.3 Tying identity to Module 11's thread IDs

Once a user is identified their conversations can carry that identity. Module 11's thread IDs are stored against the user. Module 23's REST endpoints then list only that user's own threads. Any request for a thread owned by someone else is refused.

### 2.4 When Module 23's simpler approach remains enough

For an internal tool with a handful of trusted callers Module 23's API key check is still enough. OIDC login adds real moving parts. It is worth that cost once a product has distinct human users.

### 2.5 OAuth 2.0 versus OpenID Connect

People often say "OAuth login" but the two are different. OAuth 2.0 was designed for delegated access. It gives an app an access token to call some API on the user's behalf. It says nothing reliable about who the user is. OpenID Connect is a thin layer on top of OAuth 2.0 that adds the ID token. The ID token is what proves identity. So when this lesson says "verify the identity token" it means the OIDC ID token or an access token your own IdP issues for your API. It never means a random OAuth access token meant for some other service.

### 2.6 Passing the identity into the graph

The graph itself should not parse tokens. The API layer verifies the token and then passes only the user ID into the run through config. A node reads it from config["configurable"]["user_id"]. Never put the raw token into graph state. State is saved by the checkpointer from Module 11. A token stored there would sit in your database long after the request ends.

| Approach | Answers |
|---|---|
| Module 23's API key or JWT | "Is this caller allowed to call the API at all" |
| OIDC login or company SSO (this topic) | "Which specific person is making this request" |
| Authorization (next topic) | "What is this person allowed to do" |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow authenticating an individual user**
> 
> - The frontend sends the user to the identity provider's login page (the authorization code flow with PKCE).
> - The identity provider returns a signed ID token or an access token for your API.
> - The frontend sends that token in the Authorization header on every API call.
> - The backend verifies the signature and the iss and aud and exp claims before doing anything else.
> - The backend passes the verified user ID into the graph config and checks that the requested thread ID belongs to that user.

![A user logging in via Google the identity provider issuing a token the service verifying it then tying identity to their thread ID](../images/authentication-3/1786094317607-637976036.png)

---

## 4. Architecture & System Design

### 4.1 An identity layer above Module 23's API layer

User authentication sits at the API edge in front of the graph. Module 23's caller-level checks can stay in place underneath. Machine clients such as a cron job can still use an API key while human users log in through the IdP.

A useful rule is that the graph trusts only what the API layer has already verified. The API layer turns a token into a plain user ID. The graph receives that user ID in config. It uses it to choose the thread and to scope any memory or data lookups. This keeps security code in one place and keeps every node easy to test.

---

## 5. Examples

### 5.1 A simple example

This example plays both roles locally. A fake identity provider signs tokens with its RSA private key. The service verifies them with the matching public key and checks issuer and audience. A token signed by an attacker's own key and an expired token are both rejected.

```python
import time
import jwt
from cryptography.hazmat.primitives.asymmetric import rsa

idp_private_key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
idp_public_key = idp_private_key.public_key()

ISSUER = "https://login.example-idp.com"
AUDIENCE = "langgraph-support-app"

def idp_issue_token(email: str) -> str:
    now = int(time.time())
    claims = {"iss": ISSUER, "aud": AUDIENCE, "sub": "user-101", "email": email, "iat": now, "exp": now + 3600}
    return jwt.encode(claims, idp_private_key, algorithm="RS256")

def verify_identity(token: str) -> str:
    claims = jwt.decode(token, idp_public_key, algorithms=["RS256"], audience=AUDIENCE, issuer=ISSUER)
    return claims["email"]

good_token = idp_issue_token("priya@example.com")
print(verify_identity(good_token))

attacker_key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
forged = jwt.encode({"iss": ISSUER, "aud": AUDIENCE, "email": "admin@example.com", "exp": int(time.time()) + 3600}, attacker_key, algorithm="RS256")
try:
    verify_identity(forged)
except jwt.InvalidTokenError as e:
    print("rejected:", type(e).__name__)

expired = jwt.encode({"iss": ISSUER, "aud": AUDIENCE, "email": "priya@example.com", "exp": int(time.time()) - 60}, idp_private_key, algorithm="RS256")
try:
    verify_identity(expired)
except jwt.InvalidTokenError as e:
    print("rejected:", type(e).__name__)
```

```text
priya@example.com
rejected: InvalidSignatureError
rejected: ExpiredSignatureError
```

### 5.2 A slightly bigger example

Here the verified email becomes the owner of Module 11 thread IDs. The user ID travels into the graph through config. A second user who guesses the first user's thread ID is blocked before the graph runs.

```python
import uuid
from typing import TypedDict
from langchain_core.runnables import RunnableConfig
from langgraph.checkpoint.memory import InMemorySaver
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    question: str
    answer: str

def answer_node(state: State, config: RunnableConfig) -> dict:
    user_id = config["configurable"]["user_id"]
    return {"answer": f"Hello {user_id}, you asked: {state['question']}"}

builder = StateGraph(State)
builder.add_node("answer", answer_node)
builder.add_edge(START, "answer")
builder.add_edge("answer", END)
graph = builder.compile(checkpointer=InMemorySaver())

thread_owner: dict[str, str] = {}

def start_thread(user_id: str) -> str:
    thread_id = str(uuid.uuid4())
    thread_owner[thread_id] = user_id
    return thread_id

def ask(user_id: str, thread_id: str, question: str) -> str:
    if thread_owner.get(thread_id) != user_id:
        raise PermissionError("thread does not belong to this user")
    config = {"configurable": {"thread_id": thread_id, "user_id": user_id}}
    return graph.invoke({"question": question, "answer": ""}, config)["answer"]

priya_thread = start_thread("priya@example.com")
print(ask("priya@example.com", priya_thread, "What is my plan?"))
try:
    ask("rahul@example.com", priya_thread, "Show me her chats")
except PermissionError as e:
    print("blocked:", e)
```

```text
Hello priya@example.com, you asked: What is my plan?
blocked: thread does not belong to this user
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A company built an internal AI assistant on LangGraph and reused its existing corporate SSO through Microsoft Entra ID. Every request already carried the employee's verified identity. The assistant showed each employee only their own conversation history. The team never had to build a separate account system or store a single password.

---

## 6. Code Implementation

Verifying a Google ID token in a FastAPI dependency. The audience argument is the important part. Without it the check accepts an ID token that Google issued for any other app. That would let a token from some unrelated website log in to yours. Install google-auth and requests first.

```python
import os
from fastapi import Header, HTTPException
from google.oauth2 import id_token
from google.auth.transport import requests as google_requests

GOOGLE_CLIENT_ID = os.environ["GOOGLE_CLIENT_ID"]
google_request = google_requests.Request()

def verify_google_token(authorization: str = Header(...)) -> str:
    if not authorization.startswith("Bearer "):
        raise HTTPException(status_code=401, detail="Missing bearer token")
    token = authorization.removeprefix("Bearer ")
    try:
        claims = id_token.verify_oauth2_token(token, google_request, audience=GOOGLE_CLIENT_ID)
    except ValueError:
        raise HTTPException(status_code=401, detail="Invalid identity token")
    if not claims.get("email_verified"):
        raise HTTPException(status_code=401, detail="Email not verified")
    return claims["email"]
```

---

## 7. Libraries & Ecosystem

- google-auth for verifying Google ID tokens with verify_oauth2_token.
- PyJWT with its PyJWKClient class for verifying tokens from any OIDC provider through its JWKS URL.
- Authlib for running the full OAuth 2.0 and OIDC login flow in FastAPI or Flask.
- Auth0 or Okta or Microsoft Entra ID or Keycloak as hosted or self-hosted identity providers.
- langgraph_sdk.Auth for LangGraph Platform deployments. A function decorated with @auth.authenticate receives the request headers and returns the user identity.
- fastapi.Depends from Module 23 reused here for the verification dependency.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Identifies the individual user which Module 23's shared API key cannot do.
- Leaves passwords and MFA to the identity provider so your service never stores credentials.
- Scopes conversations to the user who owns them through Module 11's thread IDs.

### 8.2 Limitations

- Adds integration work such as redirect URLs and token refresh and key rotation.
- Makes the identity provider a dependency. If its JWKS endpoint is unreachable new keys cannot be fetched so cache keys sensibly.

### 8.3 Alternatives to consider

For an internal tool with a small fixed set of trusted callers Module 23's API key or JWT check is still sufficient. For machine-to-machine calls the OAuth 2.0 client credentials flow gives each service its own identity without a human login.

---

## 9. Best Practices

- Adopt OIDC login or SSO once a product has real distinct end users.
- Always verify the token signature on the server and check iss and aud and exp. Never trust an email or user ID that the client simply sends.
- Pin the allowed algorithms (for example RS256) when decoding so an attacker cannot switch the token to a weaker one.
- Pass only the verified user ID into the graph config and never store raw tokens in graph state.

---

## 10. Real Company Usage

Google's Sign in with Google documentation tells backends to verify each ID token's signature and its aud and iss and exp claims before trusting it. The google-auth helper used in section 6 performs exactly those checks.

LangGraph Platform (deployed through LangSmith) has a built-in custom auth hook. Its documentation shows a function decorated with @auth.authenticate that reads the Authorization header and returns the user's identity. The platform then attaches that identity to every thread and run. It is the managed version of what this lesson builds by hand.

Consumer chat products such as ChatGPT let people log in with Google or Microsoft or Apple accounts. Every conversation in the sidebar belongs to that one verified account. That is the same per-user thread scoping this lesson adds to a LangGraph service.

---

## 11. Hands-on Project

Here is a complete FastAPI service that runs without any network access. A local fake identity provider issues RS256 tokens. The service verifies them properly and scopes conversations by the verified email. FastAPI's TestClient sends requests as two users and as an attacker who simply puts an email in the header.

```python
import time
import uuid
import jwt
from cryptography.hazmat.primitives.asymmetric import rsa
from fastapi import FastAPI, Depends, HTTPException, Header
from fastapi.testclient import TestClient

ISSUER = "https://login.example-idp.com"
AUDIENCE = "langgraph-support-app"
idp_private_key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
idp_public_key = idp_private_key.public_key()

def idp_issue_token(email: str) -> str:
    now = int(time.time())
    claims = {"iss": ISSUER, "aud": AUDIENCE, "email": email, "iat": now, "exp": now + 3600}
    return jwt.encode(claims, idp_private_key, algorithm="RS256")

app = FastAPI()
user_conversations: dict[str, list[str]] = {}

def get_current_user(authorization: str = Header(...)) -> str:
    if not authorization.startswith("Bearer "):
        raise HTTPException(status_code=401, detail="Missing identity token")
    token = authorization.removeprefix("Bearer ")
    try:
        claims = jwt.decode(token, idp_public_key, algorithms=["RS256"], audience=AUDIENCE, issuer=ISSUER)
    except jwt.InvalidTokenError:
        raise HTTPException(status_code=401, detail="Invalid identity token")
    return claims["email"]

@app.post("/conversations")
def create_conversation(user_email: str = Depends(get_current_user)):
    thread_id = str(uuid.uuid4())
    user_conversations.setdefault(user_email, []).append(thread_id)
    return {"thread_id": thread_id}

@app.get("/conversations")
def list_conversations(user_email: str = Depends(get_current_user)):
    return {"user": user_email, "count": len(user_conversations.get(user_email, []))}

client = TestClient(app)
priya = {"Authorization": f"Bearer {idp_issue_token('priya@example.com')}"}
rahul = {"Authorization": f"Bearer {idp_issue_token('rahul@example.com')}"}

client.post("/conversations", headers=priya)
client.post("/conversations", headers=priya)
client.post("/conversations", headers=rahul)

print(client.get("/conversations", headers=priya).json())
print(client.get("/conversations", headers=rahul).json())
fake = client.get("/conversations", headers={"Authorization": "Bearer priya@example.com"})
print(fake.status_code, fake.json())
```

Running it prints the output below. Priya sees her two conversations and Rahul sees his one. The forged header is rejected with a 401 because it is not a validly signed token. In production you would replace idp_issue_token with your real IdP and verify against its JWKS URL.

```text
{'user': 'priya@example.com', 'count': 2}
{'user': 'rahul@example.com', 'count': 1}
401 {'detail': 'Invalid identity token'}
```

---

## 12. Production Tips & Debugging

- Always verify the token's signature on the server. Never decode it and trust its claims without verification.
- Cache the identity provider's public keys. PyJWKClient caches them for you and refetches when it sees a new key ID after rotation.
- Allow a small clock skew (leeway of a few seconds) so tokens are not rejected because two servers disagree slightly on time.
- Never log full tokens. Log the user ID instead.
- Keep Module 23's API key check for internal machine clients that do not need per-user identity.

> **Common mistake**
> 
> Decoding an ID token to read its claims without verifying the signature or the audience. Anyone can then forge a token claiming to be any user. A token issued for some other app is also accepted.

---

## 13. Summary

User authentication verifies which specific person is making a request. It builds on Module 23's caller-level API key check and is the base for every other control in this module.

- A trusted identity provider issues a signed token. The service verifies signature and issuer and audience and expiry before trusting any identity.
- The verified user ID is passed into the graph config and owns Module 11's thread IDs. Raw tokens never go into graph state.
- The next topic Authorization covers what an authenticated user is actually allowed to do.

