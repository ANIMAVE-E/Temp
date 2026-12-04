# Authentication in MCP

*AI Engineer › Deployment & LLMOps › Security & Governance* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/authentication

The previous lesson walked through the layers behind an LLM API. The very first thing the gateway layer does with your request is authentication. This lesson explains how LLM providers check who is calling and what you must send so they accept your request.

![A client proving its identity and a server verifying and allowing access](../images/authentication/1785830195637-303976541.png)

*This is exactly what authentication is: a client proving its identity before a server grants any access.*

---

## 1. Introduction

### 1.1 What is it?

Authentication is how your code proves to an LLM provider which account or project is making a request. Every call to OpenAI or Anthropic or Gemini carries a credential. Usually it is a secret API key placed in an HTTP header. The provider's gateway checks that credential before your prompt reaches any model.

If the credential is valid the request continues and the usage is billed to your account. If it is missing or wrong the gateway answers with HTTP status 401 and the model never runs.

### 1.2 Why does it exist?

Running a large model costs real money for every token. The provider must know whose account to charge and whose rate limits to apply. It also must stop strangers from using your paid account. Authentication ties each request to an account so billing and limits and abuse checks all work.

### 1.3 Why should you learn it?

Authentication errors are the first errors most beginners hit. Knowing which header each provider expects and how the SDKs find your key saves a lot of confused debugging. It also matters for security. A key that leaks through a GitHub commit or a mobile app can be used by anyone to run up a large bill on your account.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a prepaid metro card. The gate does not care what your name is. It only checks that the card is valid and then deducts the fare from that card's balance. An API key works the same way. Whoever holds it can ride and the cost lands on the owner's account.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A startup in Pune put its OpenAI key inside a React frontend so the browser could call the API directly. Anyone who opened the browser developer tools could copy the key. Within days strangers were running their own workloads on it and the monthly bill jumped. The fix was to keep the key only on the backend and make users authenticate with the startup's own login instead.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Every other topic in this module depends on knowing who is calling. Rate limits and quotas are counted per account or per project. Usage dashboards and invoices are grouped by key. Without authentication none of that could work.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Authentication | Proving who is calling the API |
| Credential | The proof you send with a request such as an API key or an access token |
| API key | A long secret string issued by the provider that identifies your account or project |
| Bearer token | A credential sent as Authorization: Bearer followed by the secret. Whoever bears it gets access |
| Access token | A short lived token issued by an identity system such as Google Cloud or Microsoft Entra ID instead of a long lived key |
| 401 Unauthorized | The HTTP status a provider returns when the credential is missing or invalid |

### 3.2 Fundamental principles

Authentication answers who are you. Authorization answers what are you allowed to do. A valid key passes authentication but it may still be refused with 403 if that key or project is not allowed to use a model or endpoint. Some providers let you create restricted keys that can only call certain endpoints.

![Authentication as who are you compared with authorization as what are you allowed to do](../images/authentication/1785830198977-95936797.png)

*This distinction is exactly the foundation this entire module builds on and getting it clear now makes every subsequent lesson easier to follow.*

A second principle is that the credential must stay secret on a machine you control. LLM API keys are meant for servers and scripts. They should never be shipped inside a web page or a mobile app.

### 3.3 Important components

- The credential itself which is usually an API key from the provider dashboard.
- The header that carries it. The name differs by provider.
- An environment variable or secrets manager that stores the key outside your source code.
- The provider's gateway that verifies the key and links the request to your account and project.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - You create an API key in the provider console and store it in an environment variable.
> - Your code or SDK reads the variable and adds it to a request header.
> - The request travels over HTTPS so the header is encrypted on the way.
> - The provider gateway looks up the key and finds your account and project.
> - If the key is valid the request moves on to rate limiting and then the model. If not it returns 401 at once.

### 4.2 Internal processing

Different providers expect the credential in different places. This table covers the most common ones.

| Provider | How you authenticate | Header or method |
|---|---|---|
| OpenAI API | API key | Authorization: Bearer YOUR_KEY |
| Anthropic Claude API | API key | x-api-key: YOUR_KEY plus an anthropic-version header |
| Gemini Developer API | API key | x-goog-api-key: YOUR_KEY |
| Gemini on Vertex AI | Google Cloud access token from a service account or your login | Authorization: Bearer ACCESS_TOKEN |
| Azure OpenAI | Azure resource key or a Microsoft Entra ID token | api-key: YOUR_KEY or Authorization: Bearer TOKEN |
| Amazon Bedrock | AWS IAM credentials that sign each request with Signature Version 4. Bedrock API keys are also offered | Handled by boto3 or the AWS SDK |

![API keys OAuth and mutual TLS as authentication methods](../images/authentication/1785830200763-104954657.png)

*These are exactly the practical authentication methods this module covers individually starting with the underlying concept here.*

Mutual TLS where both sides present certificates is rare for public LLM APIs but appears inside private company networks and gateways.

### 4.3 Data flow

The key travels in a header and never in the JSON body. HTTPS encrypts headers in transit so the key is safe on the wire. The weak points are the ends. A key printed in logs or committed to Git or embedded in a frontend bundle is exposed even though the network was secure.

Official SDKs hide the header details. OpenAI() reads OPENAI_API_KEY and Anthropic() reads ANTHROPIC_API_KEY from the environment and the Google Gen AI SDK reads GEMINI_API_KEY or GOOGLE_API_KEY. If the variable is missing the client raises an error when it is created or when the first call is made.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a real product there are two separate authentication steps. Your users log in to your app with your own login system. Your backend then calls the LLM provider with your secret API key. The user never sees the provider key.

![A client presenting authentication credentials to a server that verifies before processing requests](../images/authentication/1785830202384-4256846.png)

*This end-to-end view is exactly where authentication fits within the broader client-server architecture covered throughout this course.*

### 5.2 Component interaction

- The previous lesson API Architecture showed that authentication happens at the gateway layer before routing and serving.
- The next lesson API Keys covers creating and storing and rotating keys safely.
- Rate Limiting and Quotas later in this module are both counted per authenticated account or project.

### 5.3 Scalability considerations

As a team grows one shared key becomes a problem. You cannot tell which service used how many tokens and revoking it breaks everything at once. Use a separate key per service and per environment. OpenAI organises keys under projects and Anthropic under workspaces so usage and limits can be tracked separately.

### 5.4 Where it fits in production

In production the provider key lives in a secrets manager such as AWS Secrets Manager or as an environment variable on the server. Only backend code reads it. Browsers and mobile apps talk to your backend using your own user sessions. For realtime voice apps that must connect from the browser some providers offer short lived ephemeral tokens that your backend creates on demand.

---

## 6. Examples

### 6.1 Beginner example

The quickest way to see authentication in action is to call the API with a wrong key on purpose. The SDK raises AuthenticationError and the status code is 401. This needs network access so the output is described rather than shown.

```python
from openai import AuthenticationError, OpenAI

client = OpenAI(api_key="sk-this-key-is-wrong")

try:
    client.models.list()
except AuthenticationError as error:
    print("status:", error.status_code)
    print("request id:", error.request_id)
```

With a wrong key this prints status: 401 followed by the request ID. No tokens are billed because the request stopped at the gateway.

### 6.2 Intermediate example

In normal code you never pass the key as a string. Set the environment variables once and let the SDK find them.

```bash
export OPENAI_API_KEY="sk-proj-..."
export ANTHROPIC_API_KEY="sk-ant-..."
```

```python
from anthropic import Anthropic
from openai import OpenAI

openai_client = OpenAI()
anthropic_client = Anthropic()

reply = anthropic_client.messages.create(
    model="claude-sonnet-4-5",
    max_tokens=200,
    messages=[{"role": "user", "content": "Explain authentication in one line"}],
)
print(reply.content[0].text)
```

Both clients are created without an api_key argument. Each reads its own environment variable. If ANTHROPIC_API_KEY were missing the Anthropic client would fail when the request is built and say that no API key was found.

### 6.3 Real-world production example

A production chat app keeps the provider key on the server and authenticates its own users. The code below uses FastAPI from the earlier FastAPI sub course. call_llm is a stand in for the real SDK call so the example runs without a key.

```python
import os

from fastapi import Depends, FastAPI, Header, HTTPException
from fastapi.testclient import TestClient

APP_USERS = {"token-asha": "asha", "token-ravi": "ravi"}
PROVIDER_KEY = os.environ.get("OPENAI_API_KEY", "sk-proj-demo-not-a-real-key")

app = FastAPI()


def current_user(authorization: str = Header(default="")):
    token = authorization.removeprefix("Bearer ").strip()
    user = APP_USERS.get(token)
    if user is None:
        raise HTTPException(status_code=401, detail="Invalid or missing token")
    return user


def call_llm(prompt, provider_key):
    return f"(model reply to '{prompt}' using key {provider_key[:8]}****)"


@app.post("/ask")
def ask(payload: dict, user: str = Depends(current_user)):
    return {"user": user, "answer": call_llm(payload["prompt"], PROVIDER_KEY)}


if __name__ == "__main__":
    client = TestClient(app)
    ok = client.post("/ask", json={"prompt": "What is RAG?"}, headers={"Authorization": "Bearer token-asha"})
    bad = client.post("/ask", json={"prompt": "What is RAG?"})
    print(ok.status_code, ok.json())
    print(bad.status_code, bad.json())
```

Output:

```text
200 {'user': 'asha', 'answer': "(model reply to 'What is RAG?' using key sk-proj-****)"}
401 {'detail': 'Invalid or missing token'}
```

The user only ever holds token-asha which is issued by your app. The provider key stays inside the backend process.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script builds the exact URL and headers that the OpenAI and Anthropic and Gemini APIs expect. It does not send anything so it runs without network access. Secrets are masked before printing which is a good habit in any log.

```python
import json
import os


def read_key(name, demo_value):
    return os.environ.get(name, demo_value)


def openai_request(prompt):
    key = read_key("OPENAI_API_KEY", "sk-proj-demo-not-a-real-key")
    url = "https://api.openai.com/v1/chat/completions"
    headers = {"Authorization": f"Bearer {key}", "Content-Type": "application/json"}
    body = {"model": "gpt-5-mini", "messages": [{"role": "user", "content": prompt}]}
    return url, headers, body


def anthropic_request(prompt):
    key = read_key("ANTHROPIC_API_KEY", "sk-ant-demo-not-a-real-key")
    url = "https://api.anthropic.com/v1/messages"
    headers = {"x-api-key": key, "anthropic-version": "2023-06-01", "content-type": "application/json"}
    body = {"model": "claude-sonnet-4-5", "max_tokens": 200, "messages": [{"role": "user", "content": prompt}]}
    return url, headers, body


def gemini_request(prompt):
    key = read_key("GEMINI_API_KEY", "AIza-demo-not-a-real-key")
    url = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent"
    headers = {"x-goog-api-key": key, "Content-Type": "application/json"}
    body = {"contents": [{"parts": [{"text": prompt}]}]}
    return url, headers, body


def mask(value):
    scheme = "Bearer " if value.startswith("Bearer ") else ""
    secret = value.removeprefix(scheme)
    return scheme + secret[:8] + "****"


def show(name, request):
    url, headers, body = request
    print(name, "->", url)
    for header, value in headers.items():
        secret = header.lower() in {"authorization", "x-api-key", "x-goog-api-key"}
        print("  ", header + ":", mask(value) if secret else value)
    print("   body bytes:", len(json.dumps(body)))


if __name__ == "__main__":
    for name, builder in [("OpenAI", openai_request), ("Anthropic", anthropic_request), ("Gemini", gemini_request)]:
        show(name, builder("Namaste"))
```

Output when none of the three environment variables are set:

```text
OpenAI -> https://api.openai.com/v1/chat/completions
   Authorization: Bearer sk-proj-****
   Content-Type: application/json
   body bytes: 77
Anthropic -> https://api.anthropic.com/v1/messages
   x-api-key: sk-ant-d****
   anthropic-version: 2023-06-01
   content-type: application/json
   body bytes: 103
Gemini -> https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent
   x-goog-api-key: AIza-dem****
   Content-Type: application/json
   body bytes: 48
```

### 7.2 Code explanation

- read_key takes the key from an environment variable and falls back to an obviously fake value so the demo can run.
- OpenAI uses the standard Authorization header with the Bearer scheme.
- Anthropic uses its own x-api-key header and also requires an anthropic-version header on every request.
- Gemini uses x-goog-api-key. It also accepts the key as a key query parameter but a header keeps it out of URLs and server logs.
- mask keeps only the first eight characters of a secret so logs stay useful without exposing the key.

### 7.3 Best coding practices

- Read keys from environment variables or a secrets manager. Never hardcode them in source code.
- Add .env to .gitignore before you create the file.
- Never log full headers. Mask any value that looks like a key.
- Keep provider keys on the server. Clients authenticate to your backend instead.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official openai and anthropic and google-genai Python SDKs read keys from standard environment variables and set the right headers.
- python-dotenv loads a local .env file into environment variables during development.
- google-auth and azure-identity and boto3 fetch short lived cloud credentials for Vertex AI and Azure OpenAI and Bedrock.

### 8.2 Frameworks

Web frameworks like FastAPI provide dependencies and middleware to authenticate your own users before your backend spends money on an LLM call. Your app's login is separate from the provider key.

### 8.3 Tools

Secret scanners such as GitHub secret scanning and gitleaks catch keys that were committed by mistake. OpenAI and Anthropic both take part in GitHub secret scanning so a leaked key in a public repository can be detected and disabled.

### 8.4 When to use each

Use a plain API key for scripts and backend services on the provider's own API. Use cloud identity such as service accounts or IAM roles when you call models through Vertex AI or Azure or Bedrock because those tokens are short lived and need no stored secret. Use ephemeral tokens only for browser or mobile realtime features.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Every request is tied to an account so billing and rate limits work per customer.
- Separate keys per project let you see exactly which service is spending money.
- A leaked key can be revoked without affecting other keys.

### 9.2 Drawbacks

- A plain API key is a long lived bearer secret. Anyone who copies it can use it until it is revoked.
- Each provider uses a different header and setup so switching providers means changing configuration.

### 9.3 Trade-offs

API keys are simple to use but risky if leaked. Cloud identity tokens expire quickly and are safer but need more setup. Most teams start with keys and move to cloud identity as they grow.

### 9.4 Common mistakes

- Calling the LLM API directly from a browser or mobile app with the real key inside.
- Committing a .env file or a notebook that prints the key.
- Sending the Anthropic key in an Authorization header instead of x-api-key or forgetting the anthropic-version header.
- Using one key for development and production so a test script can exhaust the production rate limit.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice is to keep LLM keys server side and store them in a secrets manager and scope them per project and environment. All traffic goes over HTTPS.

### 10.2 Optimization techniques

Create one SDK client per process and reuse it. The client keeps the key and an HTTP connection pool so you do not pay setup costs on every call.

### 10.3 Performance recommendations

Authentication itself is fast. When you use cloud access tokens let the official auth library cache and refresh them instead of fetching a new token for every request.

---

## 11. Real Company Usage

### 11.1 Google

The Gemini Developer API accepts an API key in the x-goog-api-key header. Gemini on Vertex AI instead uses Google Cloud identity and Application Default Credentials so no long lived key is needed on Google Cloud machines.

### 11.2 OpenAI

OpenAI uses Bearer API keys that belong to a project. Keys can be given restricted permissions and the optional OpenAI-Organization and OpenAI-Project headers pick which organisation and project a request is billed to.

### 11.3 Meta

Meta's Llama models are open weights. When you call them through a hosting provider you authenticate with that provider's credentials such as an AWS identity for Bedrock or a Groq or Together AI API key.

### 11.4 Anthropic

The Claude API reads the key from the x-api-key header and needs an anthropic-version header. Keys are created inside workspaces so teams can separate usage and limits.

### 11.5 Amazon

Amazon Bedrock authenticates with AWS IAM. The AWS SDK signs every request with Signature Version 4 using your IAM credentials or role. Bedrock API keys were added later for quick testing.

### 11.6 Microsoft

Azure OpenAI accepts a resource key in the api-key header or a Microsoft Entra ID token. Microsoft recommends Entra ID with managed identities for production so no key needs to be stored.

### 11.7 Production architecture

A typical production setup has users logging in to the app. The backend checks the user's session and then calls the LLM provider with a key read from a secrets manager or with a cloud identity. Keys are separate per environment and are rotated on a schedule.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small FastAPI backend that authenticates its own users and calls an LLM provider with a key that only the server knows.

### 12.2 Step-by-step implementation

1. Create an API key in the OpenAI or Anthropic console and put it in a .env file that is listed in .gitignore.
2. Load it with python-dotenv and create the SDK client once at startup.
3. Add a dependency that checks a Bearer token issued by your app and returns 401 if it is wrong.
4. Add a POST /ask route that calls the model only for authenticated users.
5. Test it with a valid token and a missing token and a deliberately wrong provider key and note which errors come back.

### 12.3 Production-ready approach

A production ready version stores the key in a secrets manager and uses separate keys for development and production. It masks secrets in logs and turns provider 401 errors into an alert for the team instead of showing them to users.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a key that is set in your terminal but not in the environment where the code actually runs such as a Docker container or a deployed server or a Jupyter kernel started earlier. The SDK then raises a missing key error or the provider returns 401.

### 13.2 Debugging techniques

On a 401 first print whether the variable exists and its first few characters only. Check for extra spaces or quotes copied with the key. Confirm the key belongs to the provider you are calling because an OpenAI key will never work on the Anthropic API. Keep the request ID from the error for support.

### 13.3 Monitoring

Alert on any 401 from a provider in production. It usually means a key was revoked or rotated or expired and every user request is failing.

### 13.4 Logging

Log the status code and request ID and the key's project or a masked prefix. Never log the full key or full request headers.

### 13.5 Security

If a key leaks revoke it in the provider console at once and create a new one. Deleting the commit is not enough because the key may already be copied. Set spending limits and budget alerts so a leaked key cannot cause unlimited cost.

### 13.6 Cost optimization

Separate keys per project make it easy to see which feature or team is spending the most. That is the first step in cutting LLM costs.

---

## 14. Summary

### 14.1 Key takeaways

- Authentication is how your code proves to an LLM provider which account is calling.
- Most providers use an API key in a header. OpenAI uses Authorization Bearer and Anthropic uses x-api-key and Gemini uses x-goog-api-key.
- Cloud platforms like Vertex AI and Azure and Bedrock can use short lived cloud identity instead of a stored key.
- A missing or wrong credential returns 401 before the model runs.

### 14.2 Important points to remember

- Keep provider keys on the server and never in frontend or mobile code.
- Store keys in environment variables or a secrets manager and never in Git.
- Use separate keys per project and environment.
- The next lesson covers API keys in detail including creating and storing and rotating them.

### 14.3 Quick revision

Authentication ties every LLM API request to an account. You send a secret credential in a header and the provider gateway checks it before anything else happens. Wrong or missing credentials give 401. Keep keys server side and out of source code. The next lesson covers API keys in detail.

