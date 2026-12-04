# Deploying Agent APIs

*AI Engineer › AI Agent Development › Deploying AI Agents to Production* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-deploying-agent-apis

Most agents are reached through an API. A mobile app or a website or another service sends a question and gets an answer. On a laptop a simple development server is enough. In production the API must handle many callers at once and long agent runs and bad inputs and people who should not be calling at all. **Deploying an agent API** means running it on a production server with several workers behind a load balancer. Every request needs a key and passes size and rate and input checks. Timeouts line up from the model call to the load balancer. Health and version endpoints tell the platform the API is alive and which build is running.

![A client app sends a request with an API key. A load balancer handles HTTPS. The agent API runs several workers. It checks the key and size and rate and input. It answers with a request id](../images/aad-deploying-agent-apis/overview.png)

*A front door built for real traffic.*

This lesson covers what a production agent API needs and how to set timeouts for long runs. It also covers keys and limits and the endpoints platforms expect. A Python example then runs a small agent API and calls it with good and bad requests.

---

## 1. Understanding Agent APIs in Production

These words describe how an agent is served.

- **Production server:** A server built for many requests such as uvicorn or gunicorn with workers.
- **Worker:** A process or thread that handles requests.
- **Load balancer:** The public entry that spreads requests across copies.
- **API key:** A secret that identifies the calling app.
- **Rate limit:** A cap on requests per caller in a time window.
- **Health endpoint:** A URL the platform calls to see if the API is alive.

> 💡 **Think of It Like This**
> 
> Think of the seva counter at a busy temple near Sullia. On a quiet day one priest at one window can manage. On festival days there are several windows and a queue manager at the gate.
> 
> Each devotee shows a token and forms longer than a page go to the office. Each window closes its line before the gate closes so nobody is left halfway.
> 
> **The windows are workers. The queue manager is the load balancer. The token is the API key and the closing times are lined up timeouts.**

---

## 2. A Real Story: Festival Day

Sullia is a town in Dakshina Kannada district of Karnataka near the Kodagu border. Pilgrims pass through it on the way to the Kukke Subramanya temple.

### 2.1 The Setup

A travel desk in Sullia ran an agent API that answered pilgrims about seva bookings and slots. Manager Jayarama Gowda wanted travel apps and the temple desk to call it. Developer Pavithra Kodialbail deployed it with the same development server she used on her laptop.

### 2.2 What Went Wrong

On a festival day hundreds of requests arrived. The development server handled one at a time so a few long runs blocked everyone. The load balancer cut requests after 60 seconds while some agent runs took longer so users saw errors after waiting. The endpoint had no key and a scraper sent thousands of requests that ran up the model bill.

Pilgrims saw timeouts on the busiest day of the year.

![A dev server with one thread was used. Long runs blocked every request. The endpoint was open with no key. Pilgrims saw timeouts on festival day](../images/aad-deploying-agent-apis/devserver.png)

*A laptop server met festival traffic.*

### 2.3 A Production API

Pavithra rebuilt the deployment.

> 💡 **Step by Step**
> 
> - The API ran on a production server with several workers.
> - Every caller got its own API key and a rate limit.
> - Requests over a size limit or with empty questions were refused early.
> - Timeouts were set so each layer ended before the one outside it.
> - Long bookings returned a job id instead of holding the connection.
> - A health URL and a version URL were added and every reply carried a request id.

---

## 3. What a Production Agent API Needs

Each check stops a different kind of trouble before it reaches the model.

| Check | Status When It Fails | Stops |
|---|---|---|
| API key | 401 | Strangers and scrapers |
| Rate limit | 429 | One caller using all capacity |
| Body size | 413 | Huge inputs and high token bills |
| Input shape | 422 | Empty or broken requests |
| Version in path | 404 for old paths | Silent breaking changes |

> **Golden Rule**
> 
> Check keys and limits and input before calling the model. A refused request costs nothing while a model call on junk costs tokens.

---

## 4. Lining Up Timeouts

Each layer should give up a little before the layer outside it.

![A model call times out at 30 seconds. The agent run at 45 seconds. The app server at 50 seconds. The load balancer at 60 seconds](../images/aad-deploying-agent-apis/timeouts.png)

*Inner layers stop first.*

- **Inner first:** The agent can then return a clean error instead of a cut connection.
- **Long runs:** Return a job id and let the client poll or stream progress.
- **Idle timeouts:** Streaming responses need the load balancer to allow quiet gaps.

---

## 5. Endpoints Platforms Expect

A few small endpoints make the API easy to run.

- **/health:** Returns ok quickly without calling the model.
- **/version:** Returns the build and prompt version.
- **Versioned paths such as /v1/ask:** Lets you change the API without breaking old clients.
- **Request ids:** Returned in a header so support can find the trace.

---

## 6. An Agent API in Python

This example runs a small agent API with the standard library threaded HTTP server. It answers health and version checks and has a versioned ask endpoint. The ask endpoint checks the API key and a rate limit of three calls per key and the body size and the question. A client then sends eight requests and prints each status and request id.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. In production you would use a framework such as FastAPI on uvicorn but the checks are the same.

```python
import json
import threading
import time
import urllib.error
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

VERSION = "seva-agent 2.1.0"
API_KEYS = {"key-temple-desk": "temple-desk", "key-travel-app": "travel-app"}
MAX_BODY = 2000
RATE_LIMIT = 3
SEVAS = {"sarpa samskara": "booked for 14 December", "ashlesha bali": "booked for 9 December"}

counts = {}
counter_lock = threading.Lock()
request_ids = iter(range(1001, 9999))


def agent_answer(question):
    q = question.lower()
    for seva, slot in SEVAS.items():
        if seva in q:
            return f"{seva.title()} {slot}"
    return "Please ask the temple office for this seva"


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def reply(self, status, body):
        data = json.dumps(body).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("X-Request-Id", str(next(request_ids)))
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        if self.path == "/health":
            self.reply(200, {"status": "ok"})
        elif self.path == "/version":
            self.reply(200, {"version": VERSION})
        else:
            self.reply(404, {"error": "not found"})

    def do_POST(self):
        if self.path != "/v1/ask":
            return self.reply(404, {"error": "not found"})
        client = API_KEYS.get(self.headers.get("Authorization", "").removeprefix("Bearer "))
        if client is None:
            return self.reply(401, {"error": "missing or wrong API key"})
        with counter_lock:
            counts[client] = counts.get(client, 0) + 1
            used = counts[client]
        if used > RATE_LIMIT:
            return self.reply(429, {"error": "rate limit reached", "retry_after_s": 60})
        size = int(self.headers.get("Content-Length", 0))
        if size > MAX_BODY:
            return self.reply(413, {"error": f"body over {MAX_BODY} bytes"})
        body = json.loads(self.rfile.read(size) or b"{}")
        question = body.get("question")
        if not isinstance(question, str) or not question.strip():
            return self.reply(422, {"error": "question must be a non empty string"})
        self.reply(200, {"answer": agent_answer(question), "version": VERSION})


def call(port, method, path, key=None, body=None):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(f"http://127.0.0.1:{port}{path}", data=data, method=method)
    if key:
        req.add_header("Authorization", f"Bearer {key}")
    if data is not None:
        req.add_header("Content-Type", "application/json")
    try:
        with urllib.request.urlopen(req, timeout=5) as resp:
            return resp.status, resp.headers["X-Request-Id"], json.loads(resp.read())
    except urllib.error.HTTPError as err:
        return err.code, err.headers["X-Request-Id"], json.loads(err.read())


def main():
    server = ThreadingHTTPServer(("127.0.0.1", 0), Handler)
    port = server.server_address[1]
    threading.Thread(target=server.serve_forever, daemon=True).start()
    time.sleep(0.1)
    calls = [
        ("GET", "/health", None, None),
        ("GET", "/version", None, None),
        ("POST", "/v1/ask", None, {"question": "Book sarpa samskara"}),
        ("POST", "/v1/ask", "key-temple-desk", {"question": "Book sarpa samskara"}),
        ("POST", "/v1/ask", "key-temple-desk", {"question": ""}),
        ("POST", "/v1/ask", "key-temple-desk", {"question": "x" * 3000}),
        ("POST", "/v1/ask", "key-temple-desk", {"question": "Ashlesha bali slot?"}),
        ("POST", "/v1/ask", "key-travel-app", {"question": "Ashlesha bali slot?"}),
    ]
    for method, path, key, body in calls:
        status, rid, data = call(port, method, path, key, body)
        who = API_KEYS.get(key, "no key")
        print(f"{method:<4} {path:<9} {who:<12} -> {status}  id {rid}  {data}")
    server.shutdown()


main()
```

### 6.2 What You Will See

Save the file as agent_api.py and run `python agent_api.py`.

```text
GET  /health   no key       -> 200  id 1001  {'status': 'ok'}
GET  /version  no key       -> 200  id 1002  {'version': 'seva-agent 2.1.0'}
POST /v1/ask   no key       -> 401  id 1003  {'error': 'missing or wrong API key'}
POST /v1/ask   temple-desk  -> 200  id 1004  {'answer': 'Sarpa Samskara booked for 14 December', 'version': 'seva-agent 2.1.0'}
POST /v1/ask   temple-desk  -> 422  id 1005  {'error': 'question must be a non empty string'}
POST /v1/ask   temple-desk  -> 413  id 1006  {'error': 'body over 2000 bytes'}
POST /v1/ask   temple-desk  -> 429  id 1007  {'error': 'rate limit reached', 'retry_after_s': 60}
POST /v1/ask   travel-app   -> 200  id 1008  {'answer': 'Ashlesha Bali booked for 9 December', 'version': 'seva-agent 2.1.0'}
```

### 6.3 How the Code Works

1. **ThreadingHTTPServer.** Handles each request on its own thread.
2. **Handler.do_GET.** Serves health and version without touching the agent.
3. **Handler.do_POST.** Checks key and rate and size and input in that order.
4. **reply.** Sends JSON with a request id header.
5. **call.** A small client that returns status and id and body.

Look at the replies. The call with no key got 401. The temple desk got one answer and then 422 for an empty question and 413 for a huge one. Its fourth call hit the rate limit with 429. The refused calls still counted because the rate check runs before the size and input checks. That is on purpose since a caller sending junk in a loop should also be slowed down. The travel app has its own limit so its call still worked. Each reply carried its own request id.

### 6.4 Try These Changes Yourself

1. Reset rate counts every minute using the clock.
2. Add a /v1/jobs endpoint that returns a job id for long bookings.
3. Return the request id inside the JSON body as well.

### 6.5 The Same API in FastAPI

In a real deployment the standard library server gives way to FastAPI on uvicorn. Pydantic checks the input shape and returns 422 by itself. The agent run gets its own timeout that is shorter than the load balancer's. This sketch keeps the agent as a stub.

```python
import asyncio
import os

from fastapi import FastAPI, Header, HTTPException
from pydantic import BaseModel, Field

app = FastAPI()
API_KEYS = {os.environ.get("TEMPLE_DESK_KEY", "key-temple-desk"): "temple-desk"}
VERSION = os.environ.get("APP_VERSION", "seva-agent 2.1.0")


class Ask(BaseModel):
    question: str = Field(min_length=1, max_length=2000)


async def run_agent(question: str) -> str:
    await asyncio.sleep(0.01)
    return f"Answer for: {question}"


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/version")
def version():
    return {"version": VERSION}


@app.post("/v1/ask")
async def ask(body: Ask, authorization: str = Header(default="")):
    client = API_KEYS.get(authorization.removeprefix("Bearer "))
    if client is None:
        raise HTTPException(status_code=401, detail="missing or wrong API key")
    try:
        answer = await asyncio.wait_for(run_agent(body.question), timeout=45)
    except TimeoutError:
        raise HTTPException(status_code=504, detail="agent took too long")
    return {"answer": answer, "version": VERSION}
```

Save it as app.py and start it with several worker processes. The keep alive timeout is set a little above the load balancer idle timeout so the load balancer always closes idle connections first.

```bash
uvicorn app:app --host 0.0.0.0 --port 8000 --workers 4 --timeout-keep-alive 65
```

Each worker is a separate process with its own memory. A rate counter kept in a Python dictionary would give every worker its own count so a caller could get four times the limit. With several workers or several machines keep rate counts in a shared store such as Redis or let the API gateway enforce them. Body size limits are also usually set at the load balancer or gateway so huge requests never reach Python.

---

## 7. Common Mistakes

These mistakes show up on the first busy day.

### 7.1 Mistakes Teams Make

- Using a development server in production.
- No API keys or one key shared by all callers.
- No size limits on input.
- Load balancer timeouts shorter than agent runs.
- Health checks that call the model.
- No request ids for support.

> **Golden Rule**
> 
> Make health checks cheap and fast. A health check that calls the model costs money every few seconds and fails whenever the model is slow.

---

## 8. Interview Questions

These questions check whether you can deploy an agent API.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why not use a development server? | It handles few requests and lacks production features. |
| What status means rate limited? | 429. |
| How should timeouts be ordered? | Inner layers stop before outer ones. |
| What do you do with long agent runs? | Return a job id and let the client poll or stream. |
| What should a health check avoid? | Calling the model. |
| Why return a request id? | So support can find the trace for that call. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Run a production server with workers.
- Check key and rate and size and input first.
- Line up timeouts from inside out.
- Use job ids for long runs.
- Add a health URL and a version URL and request ids.

### 9.2 What Comes Next

Long work belongs away from the API. The next lesson **Deploying Background Workers** covers running workers in the cloud.

