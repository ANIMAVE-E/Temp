# Designing Agent APIs

*AI Engineer › AI Agent Development › Agent Backend Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-designing-agent-apis

Sooner or later an agent has to serve other programs. A mobile app or a website or another team's service sends a request and expects a reply it can use. The easy first version is one endpoint called ask that takes a question and returns whatever text the model wrote. It works in a demo and breaks in production. Apps end up reading numbers out of sentences and the model changes its wording. Retries create duplicate work and errors arrive as friendly sentences that no program can check. **Designing an agent API** means treating each agent run as a resource with an id and a status. Replies come as JSON with named fields. Errors carry fixed codes and the path carries a version so old clients keep working.

![A client app sends POST /v1/runs with an idempotency key. The server creates a run record with an id. The reply is JSON output with named fields. A client can GET the run by id later](../images/aad-designing-agent-apis/overview.png)

*Runs are resources with ids and fields.*

This lesson covers the shape of a good agent API and how runs map to HTTP. It also covers error design and versions. A Python example then serves the same agent through a plain text endpoint and a designed API and changes the model wording.

---

## 1. Understanding Agent APIs

These words come up whenever an agent is offered to other programs.

- **API:** The agreed way other programs send requests and read replies.
- **Endpoint:** One path and method such as POST /v1/runs.
- **Resource:** A thing the API manages with its own id such as a run.
- **Contract:** The fields and codes that clients are allowed to rely on.
- **API version:** A label like v1 that lets the contract change without breaking old clients.
- **Idempotency key:** A client chosen id that makes a repeated request safe.

> 💡 **Think of It Like This**
> 
> Think of a diamond grading office in Palanpur that answers traders by letter. A careless clerk writes a friendly paragraph each time. A careful clerk fills a printed form with boxes for certificate number and carat and status.
> 
> Traders who copy numbers into their books want the form. When the careless clerk changes his writing style their books go wrong.
> 
> **The printed form is the contract. Its boxes are the named fields. The form number printed in the corner is the API version.**

---

## 2. A Real Story: Blank Screens

Palanpur is the headquarters of Banaskantha district in north Gujarat. Many families in the diamond trade of Surat and Mumbai and Antwerp trace their roots to it.

### 2.1 The Setup

A diamond traders association in Palanpur ran an agent that checked grading certificates. Their mobile app sent a question to an endpoint called ask and showed the status to traders. Secretary Jignesh Mehta wanted quick checks on the trading floor. Developer Hetal Shah wrote the app to pull the status out of the reply text after the word Status.

### 2.2 What Went Wrong

The team switched to a newer model that wrote fuller sentences. Its reply no longer started with Status. The app could not find the status and showed blank screens. On a busy day the app also retried slow requests so some checks ran twice and were billed twice.

Traders went back to phoning the office for a week while the app was fixed.

![The app read plain text from /ask. The model changed its wording. The app could not find the status. Traders saw blank screens](../images/aad-designing-agent-apis/broke.png)

*Sentences are not a contract.*

### 2.3 A Designed API

Hetal replaced the ask endpoint with a small versioned API.

> 💡 **Step by Step**
> 
> - POST /v1/runs created a run and returned its id and status.
> - Output came as JSON with certificate id and carat and status fields.
> - The model text was kept in its own field for display only.
> - GET /v1/runs/id returned any run again later.
> - Errors came with codes like certificate_not_found.
> - An Idempotency-Key header stopped retries from making new runs.

---

## 3. Parts of a Good Agent API

A few design choices cover most needs.

![An agent API rests on a version in the path and runs as resources and structured output and error codes and keys](../images/aad-designing-agent-apis/parts.png)

*Small choices that save clients from breaking.*

| Choice | Example | Why |
|---|---|---|
| Version in path | /v1/runs | Old clients keep working after changes |
| Runs as resources | run_001 with a status | Clients can check and fetch later |
| Structured output | certificate_status field | Apps never parse sentences |
| Display text apart | output.text | Wording can change freely |
| Error codes | certificate_not_found | Programs can branch on errors |
| Idempotency key | Idempotency-Key header | Retries do not repeat work |

> **Golden Rule**
> 
> Never make clients read facts out of model text. Put every value an app needs in its own named field.

---

## 4. Mapping Runs to HTTP

Plain HTTP methods fit agent runs well.

| Request | Meaning | Typical Reply |
|---|---|---|
| POST /v1/runs | Start a run | 201 with run id or 202 for a long run |
| GET /v1/runs/id | Read a run | 200 with status and output |
| POST /v1/runs/id/cancel | Stop a run | 200 with status cancelled |
| GET /v1/runs?user=u1 | List runs | 200 with a page of runs |
| Unknown id | Nothing found | 404 with an error code |

### 4.1 Long Runs

The example in this lesson finishes each run before it replies. Real agent runs often take many seconds or even minutes because they call the model and several tools in a loop. Holding one HTTP request open that long is fragile. Load balancers and mobile networks drop idle connections and then the client cannot tell whether the work happened. Long runs follow a different pattern.

- **Accept fast:** POST /v1/runs saves the run and replies 202 Accepted with the run id and status queued.
- **Work in the background:** A worker picks up the run and moves its status to in_progress and then to completed or failed or cancelled.
- **Pause for people:** A run that needs human approval waits in a status such as waiting_for_approval until someone acts.
- **Let clients check:** The client polls GET /v1/runs/id every few seconds or the server calls a webhook URL that the client registered.
- **Stream when people are watching:** A chat screen can show progress live. The Streaming Responses lesson later in this module covers that.

> **Golden Rule**
> 
> Keep the list of run statuses small and write it down in the docs. Tell clients to treat a status they do not know as still running. Then adding a new status later does not crash old apps.

---

## 5. Designing Errors and Versions

Clients judge an API by how it fails and how it changes.

- **Use status codes:** 400 for bad input and 401 when the caller is not signed in and 403 when it is not allowed. Use 404 for missing things and 429 for too many requests and 500 or 503 when the server itself failed.
- **Add a stable code:** A short name like run_not_found that never changes.
- **Use one error shape:** Every error body has the same error object with code and message so clients write one handler.
- **Add a message:** Words for people reading logs and not for programs.
- **Add fields freely:** New fields do not break clients that ignore them.
- **New version for breaking changes:** Renaming or removing a field needs v2.
- **Scope idempotency keys:** Store each key with the caller and a hash of the request body and expire it after a day or so. The same key sent with a different body should get an error such as 422 and never the old result.

---

## 6. An Agent API in Python

This example runs a small HTTP server with two ways to reach the same certificate agent. The ask endpoint returns plain text. The v1 runs endpoint returns a run record with structured output. A client reads the status from each while the model wording changes from short sentences to long ones. The example then asks for an unknown certificate and fetches a run by id. Finally it sends one request twice with the same idempotency key.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The server listens on a free local port and stops at the end.

```python
import json
import threading
import urllib.error
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

CERTS = {"PL-7781": {"carat": 0.52, "status": "verified"}, "PL-7782": {"carat": 1.10, "status": "on hold"}}
STYLE = {"wording": "old"}
RUNS = {}
KEYS = {}


def agent_answer(cert):
    info = CERTS[cert]
    if STYLE["wording"] == "old":
        return f"Status: {info['status']}. Carat: {info['carat']}"
    return f"The stone {cert} weighs {info['carat']} carat and its certificate is {info['status']}"


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def send(self, code, body, kind="application/json"):
        data = body if isinstance(body, bytes) else json.dumps(body).encode()
        self.send_response(code)
        self.send_header("Content-Type", kind)
        self.end_headers()
        self.wfile.write(data)

    def read_json(self):
        size = int(self.headers.get("Content-Length", 0))
        return json.loads(self.rfile.read(size) or b"{}")

    def do_POST(self):
        body = self.read_json()
        if self.path == "/ask":
            self.send(200, agent_answer(body["q"]).encode(), "text/plain")
            return
        if self.path == "/v1/runs":
            key = self.headers.get("Idempotency-Key")
            if key in KEYS:
                self.send(200, RUNS[KEYS[key]])
                return
            cert = body.get("certificate_id")
            if cert not in CERTS:
                self.send(404, {"error": {"code": "certificate_not_found", "message": f"No certificate {cert}"}})
                return
            run_id = f"run_{len(RUNS) + 1:03d}"
            info = CERTS[cert]
            RUNS[run_id] = {
                "id": run_id,
                "status": "completed",
                "output": {"text": agent_answer(cert), "certificate_id": cert, "carat": info["carat"], "certificate_status": info["status"]},
            }
            if key:
                KEYS[key] = run_id
            self.send(201, RUNS[run_id])
            return
        self.send(404, {"error": {"code": "not_found", "message": self.path}})

    def do_GET(self):
        if self.path.startswith("/v1/runs/"):
            run = RUNS.get(self.path.rsplit("/", 1)[1])
            if run:
                self.send(200, run)
            else:
                self.send(404, {"error": {"code": "run_not_found", "message": self.path}})
            return
        self.send(404, {"error": {"code": "not_found", "message": self.path}})


def call(base, method, path, body=None, headers=None):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(base + path, data=data, method=method, headers=headers or {})
    try:
        with urllib.request.urlopen(req) as resp:
            return resp.status, resp.read().decode()
    except urllib.error.HTTPError as err:
        return err.code, err.read().decode()


def old_app_reads_status(text):
    try:
        return text.split("Status: ")[1].split(".")[0]
    except IndexError:
        return "PARSE ERROR"


def main():
    server = ThreadingHTTPServer(("127.0.0.1", 0), Handler)
    threading.Thread(target=server.serve_forever, daemon=True).start()
    base = f"http://127.0.0.1:{server.server_port}"

    for wording in ("old", "new"):
        STYLE["wording"] = wording
        print(f"Model wording: {wording}")
        code, text = call(base, "POST", "/ask", {"q": "PL-7781"})
        print(f"  POST /ask         -> {code} {text!r}")
        print(f"     app reads status: {old_app_reads_status(text)}")
        code, text = call(base, "POST", "/v1/runs", {"certificate_id": "PL-7781"})
        run = json.loads(text)
        print(f"  POST /v1/runs     -> {code} id {run['id']} status {run['status']}")
        print(f"     app reads status: {run['output']['certificate_status']}")
        print()

    code, text = call(base, "POST", "/v1/runs", {"certificate_id": "PL-9999"})
    print(f"Unknown certificate -> {code} {text}")
    code, text = call(base, "GET", "/v1/runs/run_001")
    print(f"GET /v1/runs/run_001 -> {code} status {json.loads(text)['status']}")
    print()
    headers = {"Idempotency-Key": "app-4410"}
    first = json.loads(call(base, "POST", "/v1/runs", {"certificate_id": "PL-7782"}, headers)[1])["id"]
    second = json.loads(call(base, "POST", "/v1/runs", {"certificate_id": "PL-7782"}, headers)[1])["id"]
    print(f"Same Idempotency-Key twice -> {first} and {second}")
    print(f"Runs stored: {len(RUNS)}")
    server.shutdown()


main()
```

### 6.2 What You Will See

Save the file as agent_api.py and run `python agent_api.py`.

```text
Model wording: old
  POST /ask         -> 200 'Status: verified. Carat: 0.52'
     app reads status: verified
  POST /v1/runs     -> 201 id run_001 status completed
     app reads status: verified

Model wording: new
  POST /ask         -> 200 'The stone PL-7781 weighs 0.52 carat and its certificate is verified'
     app reads status: PARSE ERROR
  POST /v1/runs     -> 201 id run_002 status completed
     app reads status: verified

Unknown certificate -> 404 {"error": {"code": "certificate_not_found", "message": "No certificate PL-9999"}}
GET /v1/runs/run_001 -> 200 status completed

Same Idempotency-Key twice -> run_003 and run_003
Runs stored: 3
```

### 6.3 How the Code Works

1. **agent_answer.** Stands in for the model and writes short or long text.
2. **Handler.do_POST.** Serves the plain ask endpoint and the v1 runs endpoint with keys and error codes.
3. **Handler.do_GET.** Returns a stored run by id.
4. **old_app_reads_status.** Pulls the status out of text the way the first app did.
5. **call.** Sends a request with urllib and returns the code and body.

The KEYS dictionary in this demo keeps keys forever and ignores the request body. A real service stores each key in Redis or its database with an expiry and checks that the body matches before it replays a run.

Look at the new wording. The plain endpoint still answered but the app got a parse error. Yet the v1 endpoint gave the same certificate_status field both times. The unknown certificate returned 404 with a fixed code. Two requests with one key gave the same run id and only three runs were stored.

### 6.4 Try These Changes Yourself

1. Make POST /v1/runs reply 202 with status queued and finish the run in a background thread. Then poll GET /v1/runs/id until the status is completed.
2. Add a POST /v1/runs/id/cancel endpoint.
3. Return 400 with a code when certificate_id is missing.
4. Add a v2 path that renames carat to weight_carat.

---

## 7. Common Mistakes

These mistakes make agent APIs fragile.

### 7.1 Mistakes Teams Make

- One ask endpoint that returns only model text.
- Clients reading facts out of sentences.
- No run id so nothing can be fetched again.
- Errors as friendly text with status 200.
- No idempotency key on requests that start work.
- Breaking field changes without a new version.

> **Golden Rule**
> 
> Give every request that starts work an idempotency key. Mobile apps and gateways retry on their own and each retry can cost money.

---

## 8. Interview Questions

These questions check whether you can design agent APIs.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why treat runs as resources? | So each has an id and status that clients can fetch. |
| Why structured output? | So apps never depend on model wording. |
| What does an idempotency key do? | Makes a repeated request return the first result. |
| What makes a good error? | A status code and a stable code and a message. |
| When is a new version needed? | When a field is renamed or removed. |
| What should 201 mean for POST /v1/runs? | A new run was created. |
| When should POST /v1/runs return 202? | When the run finishes later and the client must poll or wait for a webhook. |
| What if a known idempotency key comes with a different body? | Reject it with an error and never replay the old run. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Runs are resources with ids.
- Output goes in named fields.
- Errors carry stable codes.
- Versions protect old clients.
- Keys make retries safe.
- Long runs reply 202 and clients poll or get a webhook.

### 9.2 What Comes Next

Agents also call other APIs. The next lesson **REST API Integration** covers how an agent talks to outside services safely.

