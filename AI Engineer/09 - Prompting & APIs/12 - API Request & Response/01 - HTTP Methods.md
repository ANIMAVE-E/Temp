# HTTP Methods

*AI Engineer › Prompting & APIs › API Request & Response* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/http-methods

This lesson starts a new module on API Request & Response. It goes deeper into the HTTP mechanics you met in the REST APIs lesson of the previous module. It begins with HTTP methods. These are the standard verbs that tell the server what kind of action a request performs.

![An action being requested like create or fetch matched to the correct standard HTTP method resulting in request behavior predictable from the method alone](../images/http-methods/1785910286540-367223145.png)

*This is exactly what HTTP methods provide: a standard way to signal what kind of action a request performs making behavior predictable from the method alone.*

---

## 1. Introduction

### 1.1 What is it?

An HTTP method is the verb at the start of every HTTP request line. It tells the server what you want to do with the resource at that URL. GET reads it. POST sends data to create something or start processing. PUT replaces it. PATCH changes part of it. DELETE removes it. The methods are defined in RFC 9110.

### 1.2 Why does it exist?

Without a shared vocabulary every API would invent its own way to say read or delete. Standard methods let servers proxies caches and SDKs all understand a request the same way. A cache knows it may store a GET response. A retry library knows a PUT is safe to repeat while a POST may not be.

### 1.3 Why should you learn it?

Every LLM API call you make is an HTTP request with a method. The SDK hides it. But a 405 Method Not Allowed error or a debugging session with curl or a safe retry rule all need you to know which method an endpoint expects and why.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A labeled mailbox slot for "outgoing mail" versus one for "package pickup" clearly signals what action is expected at each rather than one generic slot for everything. HTTP methods provide that same clear signal for what kind of action an API request performs.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A developer at a Bengaluru startup wrote a quick script that called a chat endpoint with GET instead of POST. The API replied 405 Method Not Allowed and the team lost an hour checking the API key. A second bug was worse. Their retry wrapper retried every failed POST that uploaded files and they ended up with duplicate files. Knowing what each method means fixes both mistakes.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The REST APIs lesson in the previous module introduced methods briefly. This lesson goes deeper. It covers which method fits each action and what safe and idempotent mean. It also shows how methods affect caching and retries in a real LLM integration.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| HTTP method | The verb at the start of a request such as GET or POST that says what action to perform |
| Resource | The thing a URL points to such as a model list a file or a batch job |
| Safe method | A method that only reads and does not change server state. GET HEAD and OPTIONS are safe |
| Idempotent method | A method where sending the same request many times leaves the server in the same state as sending it once. GET HEAD OPTIONS PUT and DELETE are idempotent |
| 405 Method Not Allowed | The status a server returns when the URL exists but does not accept that method |

### 3.2 Fundamental principles

A request with the wrong method or an unclear one gives the server no reliable signal about intent. The correct method tells the server and every proxy in between what is about to happen. Safe methods can be cached and retried freely. Idempotent methods can be retried after a timeout. POST and PATCH need extra care.

![A generic request giving no signal about what kind of action is happening compared with the correct HTTP method immediately signaling the intended action](../images/http-methods/1785910288805-381990025.png)

*This comparison shows exactly why using the correct HTTP method matters: it communicates intent clearly to both the server and anyone reading the code.*

### 3.3 Important components

- GET for reading information without changing anything such as listing models.
- POST for sending data such as a prompt or a file. Each call can create a new result.
- PUT for replacing a resource completely and PATCH for changing part of it.
- DELETE for removing a resource such as an uploaded file or a fine-tuned model.

| Method | Typical LLM API use | Safe | Idempotent |
|---|---|---|---|
| GET | List models or fetch a batch job status | Yes | Yes |
| POST | Send a prompt or upload a file or create a batch | No | No |
| PUT | Replace a whole stored resource such as a saved prompt | No | Yes |
| PATCH | Update a few fields of a resource | No | Not guaranteed |
| DELETE | Delete an uploaded file or a fine-tuned model | No | Yes |
| HEAD and OPTIONS | Check headers only or ask which methods are allowed (CORS preflight) | Yes | Yes |

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify what kind of action the request performs.
> - Choose the matching standard HTTP method.
> - Send the request using that method.
> - The server and any intermediary understand the intent correctly.

### 4.2 Internal processing

On the wire the method is the first word of the request line. An example is POST /v1/chat/completions HTTP/1.1. The server's router matches both the path and the method. If the path exists but the method does not match it returns 405 with an Allow header that lists the methods it accepts.

![Identifying what kind of action the request performs choosing the matching standard HTTP method sending the request server and intermediaries understanding the intent correctly](../images/http-methods/1785910290224-732761564.png)

*This flow is exactly the practical process behind using HTTP methods correctly for any given API action.*

### 4.3 Data flow

Most LLM API traffic is POST. Generation embeddings file uploads and batch creation all send a JSON body or a file. GET is used to list models or read the status of a job. DELETE removes stored files or fine-tuned models.

![Common HTTP methods for LLM APIs including POST for sending a prompt to generate a response GET for retrieving information and DELETE for removing a resource](../images/http-methods/1785910291756-772747889.png)

*Recognizing these common methods and their typical use is exactly what a developer needs to correctly construct any LLM API request.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application talks to several endpoints of one provider. Each action uses the method the provider documents. Gateways caches and retry logic in between all read the method to decide what they may do. That keeps behaviour predictable across every request type.

![An application making different kinds of API requests each action using the correct matching HTTP method server handling requests according to standard conventions predictable behavior across every request type](../images/http-methods/1785910293370-489620687.png)

*This end-to-end view is exactly how correct HTTP method use keeps a real API application predictable and easy to understand.*

### 5.2 Component interaction

- The next lesson covers headers. They are the metadata sent with every HTTP request.
- This builds on the REST APIs lesson in the previous module and goes deeper into one of its core building blocks.
- It also connects to idempotency later in this module. That lesson shows how idempotency keys make a POST safe to retry.

### 5.3 Scalability considerations

GET is safe. So CDNs and gateways can cache GET responses such as a model list. POST responses are not cached by default. So a prompt sent with POST always reaches the model.

### 5.4 Where it fits in production

Production LLM APIs use POST for generation for two reasons. Each call can produce a different and billed result so it is not safe. The prompt also needs a large JSON body which GET is not meant to carry. GET is kept for simple reads such as model lists and job status.

---

## 6. Examples

### 6.1 Beginner example

Build two requests offline with httpx and look at their method and body. The chat request is a POST with a JSON body. The model list is a GET with no body. Nothing is sent over the network.

```python
import httpx

chat = httpx.Request(
    "POST",
    "https://api.openai.com/v1/chat/completions",
    json={"model": "gpt-5-mini", "messages": [{"role": "user", "content": "Hi"}]},
)
models = httpx.Request("GET", "https://api.openai.com/v1/models")

for req in [chat, models]:
    print(req.method, req.url.path, "body bytes:", len(req.content))
```

Output: the first line is POST /v1/chat/completions body bytes: 66 and the second is GET /v1/models body bytes: 0.

### 6.2 Intermediate example

Call a small local FastAPI endpoint with the right and the wrong method. FastAPI's TestClient runs the app in memory so no server or network is needed.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()


@app.post("/v1/chat")
def chat(payload: dict):
    return {"reply": f"You said {payload['prompt']}"}


client = TestClient(app)
ok = client.post("/v1/chat", json={"prompt": "namaste"})
wrong = client.get("/v1/chat")
print(ok.status_code, ok.json())
print(wrong.status_code, wrong.json(), "Allow:", wrong.headers["allow"])
```

Output: the first line is 200 {'reply': 'You said namaste'}. The second is 405 {'detail': 'Method Not Allowed'} Allow: POST. The Allow header tells you which method the endpoint really wants.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A document Q&A product uses POST /v1/files to upload a PDF and POST to ask questions about it. It uses GET to poll a batch job's status and DELETE to remove the file once the user closes the chat. Its retry wrapper retries GET and DELETE on timeouts. It only retries POST when the request carries an idempotency key.

---

## 7. Code Implementation

### 7.1 Complete implementation

This mini API mimics an LLM provider with GET POST PUT and DELETE endpoints. It then calls each method twice to show which ones are idempotent. It needs fastapi and httpx installed.

```python
from fastapi import FastAPI, HTTPException
from fastapi.testclient import TestClient

app = FastAPI()
files = {}
next_id = 1


@app.get("/v1/models")
def list_models():
    return {"data": ["small-model", "large-model"]}


@app.post("/v1/files", status_code=201)
def upload_file(payload: dict):
    global next_id
    file_id = f"file-{next_id}"
    next_id += 1
    files[file_id] = payload["text"]
    return {"id": file_id}


@app.put("/v1/files/{file_id}")
def replace_file(file_id: str, payload: dict):
    files[file_id] = payload["text"]
    return {"id": file_id, "text": files[file_id]}


@app.delete("/v1/files/{file_id}", status_code=204)
def delete_file(file_id: str):
    if file_id not in files:
        raise HTTPException(status_code=404, detail="File not found")
    del files[file_id]


client = TestClient(app)

print("GET    /v1/models  ->", client.get("/v1/models").json())

first = client.post("/v1/files", json={"text": "notes"}).json()
second = client.post("/v1/files", json={"text": "notes"}).json()
print("POST twice         ->", first["id"], second["id"], "| files stored:", len(files))

client.put("/v1/files/file-1", json={"text": "new notes"})
client.put("/v1/files/file-1", json={"text": "new notes"})
print("PUT twice          ->", files["file-1"], "| files stored:", len(files))

print("DELETE file-2      ->", client.delete("/v1/files/file-2").status_code)
print("DELETE file-2 again->", client.delete("/v1/files/file-2").status_code, "| files stored:", len(files))
```

Output: GET returns the model list. POST twice creates file-1 and file-2 so two files are stored. PUT twice leaves file-1 as new notes with still two files. The first DELETE returns 204. The second returns 404 and one file is stored.

### 7.2 Code explanation

- Each route is registered for exactly one method with @app.get @app.post @app.put or @app.delete.
- Calling POST twice with the same body created two files. POST is not idempotent.
- Calling PUT twice left the server in the same state as calling it once. PUT is idempotent.
- The second DELETE returned 404 but the server state did not change. Idempotency is about server state and not about getting the same status code.

### 7.3 Best coding practices

- Use the method the provider's documentation specifies for each endpoint rather than guessing.
- Retry GET PUT and DELETE on timeouts. Retry POST only when the API supports an idempotency key or a duplicate result is harmless.
- Never put prompts keys or personal data in GET query strings.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Provider SDKs such as openai and anthropic. For example client.models.list() sends GET /v1/models and client.files.delete(file_id) sends DELETE /v1/files/{file_id}.
- HTTP clients such as httpx and requests that support every standard method for raw API calls.

### 8.2 Frameworks

Web frameworks such as FastAPI Flask and Express register each route for specific methods. They return 405 automatically when a client uses a method the route does not accept.

### 8.3 Tools

curl uses -X to set the method as in curl -X DELETE. Postman and Bruno and FastAPI's built-in /docs page all show the method next to every endpoint.

### 8.4 When to use each

Use GET to read and POST to create or to run a generation. Use PUT to replace a resource and PATCH to update part of it. Use DELETE to remove it. Always follow the provider's documentation for each endpoint because a wrong method gives a 405 or a 404.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Correct methods make API behaviour predictable for servers proxies and other developers.
- Safe GET requests can be cached by gateways and CDNs.
- Idempotent methods can be retried safely after a timeout.

### 9.2 Drawbacks

- A wrong method gives a 405 error or unexpected behaviour.
- POST is not idempotent so naive retries can create duplicate files jobs or charges.

### 9.3 Trade-offs

Sticking to standard method meanings costs a little upfront learning. In return your caches and retry rules and debugging tools all behave the way other developers expect.

### 9.4 Common mistakes

- Using GET for an action that creates or changes data so caches may store or replay it.
- Retrying a failed POST blindly and creating duplicates.
- Assuming DELETE must return 204 every time. A second DELETE of the same resource often returns 404 and that is fine.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice follows the method meanings in RFC 9110. GET reads. POST creates or processes. PUT replaces. PATCH updates part of a resource. DELETE removes.

### 10.2 Optimization techniques

Cache GET responses that rarely change such as the model list for a few minutes in your own app instead of fetching them before every call.

### 10.3 Performance recommendations

Keep one long-lived HTTP client so connections are reused across GET and POST calls. Check the provider's changelog when moving to a new API version because endpoints and methods can change.

---

## 11. Real Company Usage

### 11.1 Google

The Gemini API sends prompts with POST to a models/{model}:generateContent endpoint and lists models with GET.

### 11.2 OpenAI

OpenAI's API uses POST /v1/chat/completions and POST /v1/responses for generation. It uses GET /v1/models to list models and DELETE /v1/files/{file_id} to delete uploaded files.

### 11.3 Anthropic

Anthropic's API uses POST /v1/messages to generate a reply and GET /v1/models to list available models.

### 11.4 Ollama

Ollama runs models on your own machine and exposes a local REST API. It uses POST /api/chat and POST /api/generate for generation. It uses GET /api/tags to list local models and DELETE /api/delete to remove one.

### 11.5 Amazon

Amazon Bedrock runs a model with POST /model/{modelId}/invoke and lists foundation models with GET /foundation-models.

### 11.6 Microsoft

Azure OpenAI sends chat requests with POST to a deployment URL that ends in /chat/completions with an api-version query parameter.

### 11.7 Production architecture

A typical production setup routes all LLM calls through one internal client or gateway. That layer applies the documented method for each endpoint. It caches safe GET reads and applies stricter retry rules to POST.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a mini LLM style API with FastAPI. Give it endpoints that list models and upload or replace or delete files. Then write a client that calls each one.

### 12.2 Step-by-step implementation

1. Create a FastAPI app with GET /v1/models POST /v1/files PUT /v1/files/{id} and DELETE /v1/files/{id}.
2. Call each endpoint with TestClient and print the status codes.
3. Call each endpoint twice and record which methods change the server state on the second call.
4. Call one endpoint with the wrong method and read the Allow header in the 405 response.
5. Add a retry helper that retries GET PUT and DELETE but refuses to retry POST.

### 12.3 Production-ready approach

A production-ready approach follows the provider's documented method for every endpoint. It retries only idempotent methods by default and adds idempotency keys before retrying POST.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a 405 Method Not Allowed from a hand-written request that used GET instead of POST. Another is duplicate resources caused by retrying POST.

### 13.2 Debugging techniques

When a request fails run it with curl -v to see the exact method and path sent. A 405 means the path is right but the method is wrong. Read the Allow header to see what the server accepts.

### 13.3 Monitoring

Track 405 errors separately. They nearly always point to an integration bug rather than a provider outage.

### 13.4 Logging

Log the method path and status code for every request. Never log the request body with prompts or the Authorization header.

### 13.5 Security

Never put API keys or sensitive data in GET query strings. URLs end up in server logs proxy logs and browser history. Send them in headers or in a POST body over HTTPS.

### 13.6 Cost optimization

Cache GET reads such as model lists in your app. Avoid duplicate POST calls from careless retries because each duplicate generation is billed.

---

## 14. Summary

### 14.1 Key takeaways

- HTTP methods are standard verbs that say what action a request performs.
- POST sends prompts and files. GET reads data. DELETE removes resources.
- Safe methods only read. Idempotent methods leave the same state no matter how many times they run.

### 14.2 Important points to remember

- Follow the provider's documented method for each endpoint.
- Never send sensitive data in GET query strings.
- POST is not idempotent so retry it only with an idempotency key.
- The next lesson covers headers. They are the metadata sent with every HTTP request.

### 14.3 Quick revision

HTTP methods such as GET POST PUT PATCH and DELETE tell the server what action a request performs. LLM APIs use POST for generation and uploads. They use GET for reads and DELETE for clean-up. Knowing which methods are safe and idempotent guides caching and retries. The next lesson covers headers.

