# Authentication

*AI Engineer › LangGraph › APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/authentication-2

Every endpoint built in this module so far (FastAPI and Flask and REST and WebSockets and Server-Sent Events) can be called by anyone who knows its URL. Authentication means checking who is calling before a request reaches the graph. It is the missing piece that makes these endpoints safe to put on the internet.

This closes Module 23 on APIs. The graph and the earlier endpoints do not change. You add one check in front of them. Module 25 on Security later goes deeper into key management and authorization and rate limiting.

![Authentication verifies who is calling the API before any request reaches the graph](../images/authentication-2/1786092432447-700275057.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A student team in Bengaluru shared the REST API from earlier in this module in a public demo. A week later their LLM bill had jumped to several thousand rupees. Someone had found the open endpoint and was calling it from a script. Adding an API key check in front of every route stopped it the same day. The graph and the route logic did not change.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Every call to a LangGraph endpoint can trigger paid LLM calls and tool calls. An endpoint that anyone can reach turns your API key into a free service for strangers. Without user identity one user can also read another user's conversations.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Authentication answers who is calling. It blocks unknown callers before any cost is spent and it gives each request a user ID that later checks can use to decide which conversations that user may see.

---

## 2. Core Concepts

### 2.1 Authentication versus authorization

Authentication checks identity. Is this really user asha or a known client app? Authorization checks permission. May asha read conversation 123? This topic focuses on authentication and adds the simplest authorization check that every chat API needs which is that users only touch their own threads. Module 25 covers authorization in depth.

### 2.2 API keys the simplest layer

An API key is a long random secret that the client sends in a header such as X-API-Key on every request. The server compares it with the expected value. It suits server to server calls and internal tools with a few trusted clients. It identifies a client app and not an individual person. Never put a shared API key in browser or mobile app code because anyone can read it there.

### 2.3 JWTs for per user identity

A JSON Web Token (JWT) is a signed piece of JSON that usually comes from your login system or an identity provider such as Auth0 or Clerk or Supabase Auth or Amazon Cognito. It carries claims such as sub (the user ID) and exp (the expiry time). The client sends it as Authorization: Bearer . The server checks the signature and the expiry and then trusts the sub claim. No database lookup is needed for each request.

A JWT is signed and not encrypted. Anyone can decode and read its claims so never put secrets in it. Always pass the allowed algorithms list when decoding so an attacker cannot switch the algorithm.

### 2.4 A dependency checked before the route runs

In FastAPI authentication is a dependency that runs before the route handler. If the check fails it raises HTTPException with status 401 and the handler never runs so graph.invoke is never called. Classes such as APIKeyHeader and HTTPBearer from fastapi.security read the credential and also document it in the /docs page.

### 2.5 Applying it across every endpoint in this module

REST and SSE endpoints are normal HTTP requests so the same dependency works for both. WebSockets are different. Browsers cannot set an Authorization header when opening a WebSocket so the token usually travels as a query parameter or a cookie and is checked before accepting the connection.

| Approach | Best fit | Identifies |
|---|---|---|
| API key | Server to server calls and internal tools | A client app |
| JWT bearer token | Multi user web and mobile products | A specific user |
| Session cookie | Classic server rendered web apps on one domain | A specific user |

| Status code | Meaning |
|---|---|
| 401 Unauthorized | No credential or a bad or expired one. The client should log in again |
| 403 Forbidden | The caller is known but not allowed to do this action |
| 404 Not Found | Often returned for another user's resource so its existence is not revealed |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow authenticating a request before it reaches the graph**
> 
> - The request carries an API key header or an Authorization Bearer token.
> - A FastAPI dependency reads and checks that credential before the route runs.
> - A missing or invalid or expired credential is rejected with 401.
> - For a valid JWT the dependency returns the user ID from the sub claim.
> - The route checks that the thread belongs to that user before calling graph.invoke.

![An incoming request having its API key or JWT checked reaching graph.invoke only once valid](../images/authentication-2/1786092435454-369418355.png)

---

## 4. Architecture & System Design

### 4.1 A gate in front of every endpoint in this module

Authentication sits as one shared layer in front of every endpoint style. In FastAPI you can attach it to the whole app with FastAPI(dependencies=[...]) or to a router or to single routes. Behind the gate each conversation record stores its owner's user ID so every read or write can be checked against the caller.

Keep secrets such as the API key and the JWT signing key outside the code. Read them from environment variables locally and from a secret manager in production. When you use an identity provider it signs tokens with its private key and your API verifies them with the provider's public keys so your server never holds a signing secret.

---

## 5. Examples

### 5.1 A simple example

The code in section 6 protects a whole app with one API key dependency. It reads the key from an environment variable and compares it with secrets.compare_digest which takes the same time whether the first or the last character is wrong. That avoids leaking the key through timing differences.

### 5.2 A slightly bigger example

For WebSockets the token arrives in the query string and is checked before accept. A failed check closes the socket with code 1008 which means policy violation. This snippet extends the hands-on project in section 11.

```python
from fastapi import WebSocket, status

@app.websocket("/ws/chat/{thread_id}")
async def chat_websocket(websocket: WebSocket, thread_id: str, token: str = ""):
    try:
        user_id = jwt.decode(token, JWT_SECRET, algorithms=["HS256"])["sub"]
    except jwt.InvalidTokenError:
        await websocket.close(code=status.WS_1008_POLICY_VIOLATION)
        return
    if owners.get(thread_id) != user_id:
        await websocket.close(code=status.WS_1008_POLICY_VIOLATION)
        return
    await websocket.accept()
    await websocket.send_json({"hello": user_id})
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> LangGraph's Agent Server supports custom authentication handlers. You register a function that checks each request and returns the user identity and then add authorization rules so a user can only see their own threads. It is the same gate and ownership idea in this lesson packaged inside the platform.

---

## 6. Code Implementation

Here is a FastAPI app where every route requires a valid X-API-Key header. With auto_error set to False a missing header reaches our function as None and gets the same clear 401 as a wrong key. Set CHAT_API_KEY in the environment before starting the app.

```python
import os
import secrets
from fastapi import FastAPI, HTTPException, Security
from fastapi.security import APIKeyHeader

API_KEY = os.environ["CHAT_API_KEY"]
api_key_header = APIKeyHeader(name="X-API-Key", auto_error=False)

def verify_api_key(api_key: str | None = Security(api_key_header)) -> None:
    if api_key is None or not secrets.compare_digest(api_key, API_KEY):
        raise HTTPException(status_code=401, detail="Invalid or missing API key")

app = FastAPI(dependencies=[Security(verify_api_key)])

@app.get("/health")
def health():
    return {"status": "ok"}
```

A request without the header or with a wrong key gets 401. A request with the right key gets {"status": "ok"}. Avoid declaring the key as a plain required Header parameter. A missing header then fails validation and returns 422 instead of 401 which confuses clients.

---

## 7. Libraries & Ecosystem

- fastapi.security with APIKeyHeader and HTTPBearer for reading credentials and documenting them in OpenAPI.
- fastapi.Security and fastapi.Depends for running the check before each route.
- PyJWT imported as jwt for encoding and decoding JSON Web Tokens.
- secrets from the standard library for compare_digest and for generating keys with secrets.token_urlsafe.
- python-dotenv for loading secrets from a .env file during local development only.
- Identity providers such as Auth0 or Clerk or Supabase Auth or Amazon Cognito when you do not want to build login yourself.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Blocks unknown callers before any LLM cost is spent which prevents the incident in this topic's story.
- Works the same across REST and SSE routes with no change to the graph.
- JWTs give a user ID on every request without a database lookup which makes per user ownership checks easy.

### 8.2 Limitations

- A shared API key has no per user identity. Everyone holding it looks the same to the server.
- A JWT stays valid until it expires even if the user logs out so keep expiry short and use refresh tokens.
- WebSocket authentication needs a separate path because browsers cannot send the Authorization header.
- Authentication alone does not stop a real user from abusing the API. Rate limiting in Module 25 handles that.

### 8.3 Alternatives to consider

For internal tools with a few trusted callers a simple API key is enough. For a product with many users prefer an identity provider that issues JWTs over building password storage and login yourself. An API gateway or a platform such as LangGraph's Agent Server can also handle authentication in front of your code.

---

## 9. Best Practices

- Never hardcode an API key or signing secret in source code. Load it from the environment or a secret manager.
- Compare keys with secrets.compare_digest and decode JWTs with an explicit algorithms list.
- Apply the check once at the app or router level so a new route cannot be left open by accident.
- Return 401 for missing or bad credentials and 404 for threads owned by someone else.
- Always serve authenticated APIs over HTTPS so tokens are not sent in plain text.

---

## 10. Real Company Usage

The OpenAI and Anthropic APIs authenticate every request with a secret API key in a header and tell developers not to expose keys in client side code. This is the same server to server pattern as section 6.

Consumer apps usually sign users in through an identity provider and send a short lived JWT on each API call. Auth0 and Clerk and Supabase Auth and Amazon Cognito all issue tokens this way.

LangGraph's Agent Server lets teams plug in their own auth handler and scope threads per user. That shows that per user thread ownership is a core requirement for agent backends and not an optional extra.

---

## 11. Hands-on Project

Here is the REST design from earlier in this module protected with JWTs. Each conversation remembers its owner. The make_token helper stands in for your login system so the test at the bottom can create tokens for two users.

```python
import os
import uuid
from datetime import datetime, timedelta, timezone
import jwt
from fastapi import FastAPI, HTTPException, Security
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from fastapi.testclient import TestClient
from pydantic import BaseModel
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.checkpoint.memory import InMemorySaver

JWT_SECRET = os.environ.get("JWT_SECRET", "dev-only-secret-change-me-in-production")
bearer = HTTPBearer(auto_error=False)

def respond(state: MessagesState) -> dict:
    return {"messages": [AIMessage(content=f"You said: {state['messages'][-1].content}")]}

builder = StateGraph(MessagesState)
builder.add_node("respond", respond)
builder.add_edge(START, "respond")
builder.add_edge("respond", END)
graph = builder.compile(checkpointer=InMemorySaver())

app = FastAPI()
owners: dict[str, str] = {}

class MessageRequest(BaseModel):
    message: str

def make_token(user_id: str, minutes: int = 30) -> str:
    expires = datetime.now(timezone.utc) + timedelta(minutes=minutes)
    return jwt.encode({"sub": user_id, "exp": expires}, JWT_SECRET, algorithm="HS256")

def current_user(credentials: HTTPAuthorizationCredentials | None = Security(bearer)) -> str:
    if credentials is None:
        raise HTTPException(status_code=401, detail="Missing token", headers={"WWW-Authenticate": "Bearer"})
    try:
        payload = jwt.decode(credentials.credentials, JWT_SECRET, algorithms=["HS256"])
    except jwt.ExpiredSignatureError:
        raise HTTPException(status_code=401, detail="Token expired", headers={"WWW-Authenticate": "Bearer"})
    except jwt.InvalidTokenError:
        raise HTTPException(status_code=401, detail="Invalid token", headers={"WWW-Authenticate": "Bearer"})
    return payload["sub"]

def owned_thread(thread_id: str, user_id: str) -> dict:
    if owners.get(thread_id) != user_id:
        raise HTTPException(status_code=404, detail="Conversation not found")
    return {"configurable": {"thread_id": thread_id}}

@app.post("/conversations", status_code=201)
def create_conversation(user_id: str = Security(current_user)):
    thread_id = str(uuid.uuid4())
    owners[thread_id] = user_id
    return {"thread_id": thread_id}

@app.post("/conversations/{thread_id}/messages")
def send_message(thread_id: str, request: MessageRequest, user_id: str = Security(current_user)):
    config = owned_thread(thread_id, user_id)
    result = graph.invoke({"messages": [("user", request.message)]}, config=config)
    return {"reply": result["messages"][-1].content}

client = TestClient(app)
asha = {"Authorization": f"Bearer {make_token('asha')}"}
ravi = {"Authorization": f"Bearer {make_token('ravi')}"}
expired = {"Authorization": f"Bearer {make_token('asha', minutes=-1)}"}

thread_id = client.post("/conversations", headers=asha).json()["thread_id"]
print("no token:", client.post("/conversations").status_code)
print("expired token:", client.post("/conversations", headers=expired).json())
print("owner:", client.post(f"/conversations/{thread_id}/messages", json={"message": "hi"}, headers=asha).json())
print("other user:", client.post(f"/conversations/{thread_id}/messages", json={"message": "hi"}, headers=ravi).status_code)
```

Running it prints the following. No token and an expired token are both rejected with 401. The owner gets a reply. Another logged in user gets 404 for the same thread and never learns that it exists.

```text
no token: 401
expired token: {'detail': 'Token expired'}
owner: {'reply': 'You said: hi'}
other user: 404
```

---

## 12. Production Tips & Debugging

- Store the API key or JWT signing secret in environment variables or a secret manager and never commit it.
- Apply authentication consistently to REST and WebSocket and SSE endpoints. A test that calls every route without credentials and expects 401 catches forgotten ones.
- Log rejected attempts with the IP and route but never log the token itself.
- If every request suddenly gets 401 check the server clock and token expiry first. A wrong clock makes valid tokens look expired.
- Rotate keys by accepting both the old and the new key for a short period then removing the old one.

> **Common mistake**
> 
> Securing the REST endpoints but forgetting the WebSocket or SSE endpoint added later. Global dependencies do run for WebSocket routes too but a header based check will then block every browser client. So teams often skip the socket route and leave an open door into the same graph.

---

## 13. Summary

Authentication checks who is calling before a request reaches the graph. It protects against strangers running up LLM costs and gives each request a user ID for ownership checks.

- API keys suit server to server calls while JWTs give per user identity for multi user products.
- In FastAPI the check is a dependency that returns 401 before the route runs.
- Each thread stores its owner and other users get 404.
- WebSockets need the token in the query string or a cookie and a check before accept.
- The next module Deployment starts with Docker which packages this whole API into a container.

