# Building an Agent Backend Service

*AI Engineer › AI Agent Development › Agent Backend Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-building-an-agent-backend-service

Each lesson in this module covered one part of the backend around an agent. A real service needs all of them working together. Requests arrive from many clients and must be checked and limited. Runs must be saved so nothing is lost or repeated. Long work must move to workers while the client gets a quick reply. Results must reach only the right customer. **Building an agent backend service** means joining these parts in a clear order. Authenticate the caller and apply its rate limit. Save the run with an idempotency key in a database with constraints. Put the run on a queue for workers. Return 202 with a Location so the client can fetch the status and result by run id.

![A client sends a request with an API key. The service checks auth and the rate limit. It saves the run with an idempotency key. It queues the run for workers. The client reads status and result by run id](../images/aad-building-an-agent-backend-service/overview.png)

*All the parts in one request path.*

This lesson joins the module into one design. It covers the layers and the request path and a checklist for launch. A Python example then runs a complete small service for a pilgrim room booking agent with auth and limits and a database and workers.

---

## 1. Understanding the Whole Service

These words describe a complete agent backend.

- **Request path:** The ordered checks and steps every request passes through.
- **Control plane:** The API that starts and reads runs.
- **Data plane:** The workers that do the agent work.
- **Source of truth:** The database that holds every run.
- **Launch checklist:** The tests a service must pass before real users arrive.
- **Run id:** The random id that ties the request and the work and the result together.

> 💡 **Think of It Like This**
> 
> Think of the enquiry office of a pilgrim trust in Nathdwara. A guard checks each visitor's pass at the gate and lets only so many in each hour. A clerk writes each request in the register with a slip number.
> 
> The slip goes into a tray for the back office to handle. The visitor keeps a copy of the slip and checks back later. Only the holder of that slip can collect the reply.
> 
> **The gate is auth and rate limiting. Its register is the database. A tray is the queue. Each slip is a run id.**

---

## 2. A Real Story: Patches on Patches

Nathdwara is a temple town in Rajsamand district of Rajasthan. Pilgrims come all year to the Shrinathji temple and fill its guesthouses at festival time.

### 2.1 The Setup

A pilgrim trust in Nathdwara ran an agent that answered room and darshan questions for guesthouses and travel agents. Secretary Girdhari Purohit wanted partners to book rooms through it before the year end rush. Developer Bhumika Paliwal had built a single sync endpoint with one shared key and runs held in memory.

### 2.2 What Went Wrong

In December slow model calls made requests time out and partners retried. Each retry started a new run and some rooms were held twice. A restart lost every run in progress. One travel agent's script sent bursts that slowed everyone and with one shared key nobody could tell who it was.

Pilgrims arrived to find no room or two rooms in their name.

![A shared key and sync requests. Runs were held in server memory. Timeouts started duplicate runs. Pilgrims got wrong or missing answers](../images/aad-building-an-agent-backend-service/patched.png)

*Separate fixes never made a service.*

### 2.3 One Service

Bhumika rebuilt the backend with every part in place.

> 💡 **Step by Step**
> 
> - Each partner got its own API key stored as a hash.
> - Each key got its own bucket of tokens for costly runs.
> - Every new run needed an Idempotency-Key and was saved in a database with a UNIQUE rule.
> - Runs went to a queue served by two workers.
> - Clients got 202 with a Location and Retry-After.
> - Reads checked that the run belonged to the caller.

---

## 3. The Layers

Each layer handles one kind of concern.

![The service rests on an API with auth and limits and a database with constraints and a queue and workers and pools and sessions](../images/aad-building-an-agent-backend-service/layers.png)

*Four layers joined by the run id.*

| Concern | Layer That Handles It |
|---|---|
| Who is calling | API keys and tokens with scopes |
| Too many requests | Token bucket per key with weighted cost |
| Retries and duplicates | Idempotency key with a UNIQUE rule |
| Long work | Queue and background workers |
| Lost state | Database as the source of truth |
| Scarce connections | Pools borrowed only for queries |

> **Golden Rule**
> 
> Design the request path once and send every endpoint through it. A single endpoint that skips auth or limits is where problems start.

---

## 4. Order of the Request Path

The order of checks matters for safety and cost.

- **Cap the body:** Refuse bodies over a set size with 413 so a huge upload cannot waste memory before the cheap checks run.
- **Authenticate:** Reject unknown callers with 401.
- **Rate limit:** Reject over limit callers with 429 before any work.
- **Validate:** Reject bad input with 400 and a code.
- **Save then queue:** Write the run first so the queue never holds unknown ids.
- **Reply fast:** 202 with a Location and a wait hint.

---

## 5. Launch Checklist

Test the service the way production will treat it.

- **Wrong and missing keys:** Get 401 every time.
- **Other tenants' runs:** Get 404 every time.
- **Repeated requests:** Return the first run.
- **Bursts:** Get 429 with Retry-After.
- **Worker restarts:** Lose no runs.
- **Load test:** Many sessions with model latency switched on.

---

## 6. A Complete Service in Python

This example runs a full small service for a pilgrim room agent. It has hashed API keys and a bucket of tokens for each key and a sqlite database with CHECK and UNIQUE rules. A small connection pool and a queue with two worker threads sit behind it. The script tries a request with no key and starts a run and repeats it with the same key. Another customer then tries to read the run. The script polls until it is done and asks about a full date. Last a burst of runs shows the limit and the database holds the final counts.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The database lives in a temporary folder and the agent is a stand in that reads a room table.

```python
import hashlib
import json
import os
import queue
import secrets
import sqlite3
import tempfile
import threading
import time
import urllib.error
import urllib.request
from contextlib import contextmanager
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

SCALE = 0.01
KEYS = {
    hashlib.sha256(b"sk_dharamshala_01").hexdigest(): "dharamshala-01",
    hashlib.sha256(b"sk_travels_02").hexdigest(): "travels-02",
}
ROOMS = {"2026-12-24": 3, "2026-12-25": 0}


class Store:
    def __init__(self, path, size=3):
        setup = sqlite3.connect(path)
        setup.executescript("""
            CREATE TABLE IF NOT EXISTS runs (
                id TEXT PRIMARY KEY, owner TEXT NOT NULL, idem TEXT NOT NULL,
                status TEXT NOT NULL CHECK (status IN ('queued', 'running', 'done', 'failed')),
                input TEXT NOT NULL, output TEXT,
                UNIQUE (owner, idem));
        """)
        setup.commit()
        setup.close()
        self.pool = queue.Queue()
        for _ in range(size):
            self.pool.put(sqlite3.connect(path, check_same_thread=False))

    @contextmanager
    def conn(self):
        c = self.pool.get(timeout=2)
        try:
            yield c
            c.commit()
        except Exception:
            c.rollback()
            raise
        finally:
            self.pool.put(c)


class Buckets:
    def __init__(self, size, per_s):
        self.size, self.rate, self.state, self.lock = size, per_s, {}, threading.Lock()

    def take(self, key, cost):
        with self.lock:
            now = time.perf_counter() / SCALE
            tokens, last = self.state.get(key, (self.size, now))
            tokens = min(self.size, tokens + (now - last) * self.rate)
            if tokens < cost:
                self.state[key] = (tokens, now)
                return int((cost - tokens) / self.rate) + 1
            self.state[key] = (tokens - cost, now)
            return 0


def agent(question):
    time.sleep(3 * SCALE)
    date = question["date"]
    left = ROOMS.get(date, 0)
    if left == 0:
        return f"No rooms on {date}. Suggest the next free date"
    return f"{left} rooms free on {date}. Check in is from 12 noon"


def worker(store, jobs, stop):
    while not stop.is_set():
        try:
            run_id = jobs.get(timeout=0.05)
        except queue.Empty:
            continue
        with store.conn() as c:
            c.execute("UPDATE runs SET status = 'running' WHERE id = ?", (run_id,))
            question = json.loads(c.execute("SELECT input FROM runs WHERE id = ?", (run_id,)).fetchone()[0])
        answer = agent(question)
        with store.conn() as c:
            c.execute("UPDATE runs SET status = 'done', output = ? WHERE id = ?", (answer, run_id))


def make_handler(store, jobs, buckets):
    class Handler(BaseHTTPRequestHandler):
        def log_message(self, *args):
            pass

        def send(self, code, body, headers=None):
            data = json.dumps(body).encode()
            self.send_response(code)
            self.send_header("Content-Type", "application/json")
            for k, v in (headers or {}).items():
                self.send_header(k, str(v))
            self.end_headers()
            self.wfile.write(data)

        def caller(self):
            key = self.headers.get("X-API-Key", "")
            return KEYS.get(hashlib.sha256(key.encode()).hexdigest())

        def do_POST(self):
            body = self.rfile.read(int(self.headers.get("Content-Length", 0)))
            who = self.caller()
            if not who:
                return self.send(401, {"error": {"code": "unauthenticated"}})
            wait = buckets.take(who, 10)
            if wait:
                return self.send(429, {"error": {"code": "rate_limited"}}, {"Retry-After": wait})
            idem = self.headers.get("Idempotency-Key")
            if not idem:
                return self.send(400, {"error": {"code": "idempotency_key_required"}})
            run_id = "run_" + secrets.token_hex(6)
            try:
                with store.conn() as c:
                    c.execute("INSERT INTO runs VALUES (?, ?, ?, 'queued', ?, NULL)", (run_id, who, idem, body.decode()))
            except sqlite3.IntegrityError:
                with store.conn() as c:
                    run_id = c.execute("SELECT id FROM runs WHERE owner = ? AND idem = ?", (who, idem)).fetchone()[0]
                return self.send(200, {"id": run_id, "repeat": True}, {"Location": f"/v1/runs/{run_id}"})
            jobs.put(run_id)
            self.send(202, {"id": run_id, "status": "queued"}, {"Location": f"/v1/runs/{run_id}", "Retry-After": 2})

        def do_GET(self):
            who = self.caller()
            if not who:
                return self.send(401, {"error": {"code": "unauthenticated"}})
            run_id = self.path.rsplit("/", 1)[1]
            with store.conn() as c:
                row = c.execute("SELECT owner, status, output FROM runs WHERE id = ?", (run_id,)).fetchone()
            if not row or row[0] != who:
                return self.send(404, {"error": {"code": "run_not_found"}})
            headers = {"Retry-After": 2} if row[1] in ("queued", "running") else {}
            self.send(200, {"id": run_id, "status": row[1], "output": row[2]}, headers)

    return Handler


def call(base, method, path, key=None, body=None, idem=None):
    headers = {}
    if key:
        headers["X-API-Key"] = key
    if idem:
        headers["Idempotency-Key"] = idem
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(base + path, data=data, method=method, headers=headers)
    try:
        with urllib.request.urlopen(req) as r:
            return r.status, dict(r.headers), json.loads(r.read())
    except urllib.error.HTTPError as e:
        return e.code, dict(e.headers), json.loads(e.read())


def wait_done(base, key, location):
    polls = 0
    while True:
        polls += 1
        code, headers, body = call(base, "GET", location, key)
        if body.get("status") == "done":
            return polls, body["output"]
        time.sleep(int(headers.get("Retry-After", 1)) * SCALE)


def main(path):
    store = Store(path)
    jobs = queue.Queue()
    stop = threading.Event()
    buckets = Buckets(size=30, per_s=0.5)
    workers = [threading.Thread(target=worker, args=(store, jobs, stop), daemon=True) for _ in range(2)]
    for w in workers:
        w.start()
    server = ThreadingHTTPServer(("127.0.0.1", 0), make_handler(store, jobs, buckets))
    threading.Thread(target=server.serve_forever, daemon=True).start()
    base = f"http://127.0.0.1:{server.server_port}"
    k1, k2 = "sk_dharamshala_01", "sk_travels_02"

    code, _, body = call(base, "POST", "/v1/runs", None, {"date": "2026-12-24"}, "a1")
    print(f"no key                     -> {code} {body['error']['code']}")
    code, h, body = call(base, "POST", "/v1/runs", k1, {"date": "2026-12-24"}, "a1")
    print(f"start run                  -> {code} {body['status']}  Retry-After {h['Retry-After']}")
    location = h["Location"]
    code, _, again = call(base, "POST", "/v1/runs", k1, {"date": "2026-12-24"}, "a1")
    print(f"same Idempotency-Key       -> {code} same run {again['id'] == body['id']}")
    code, _, other = call(base, "GET", location, k2)
    print(f"other customer reads it    -> {code} {other['error']['code']}")
    polls, output = wait_done(base, k1, location)
    print(f"poll until done            -> {polls} polls  {output}")
    code, h, body = call(base, "POST", "/v1/runs", k1, {"date": "2026-12-25"}, "a2")
    polls, output = wait_done(base, k1, h["Location"])
    print(f"second date                -> {output}")
    codes = [call(base, "POST", "/v1/runs", k2, {"date": "2026-12-24"}, f"b{n}")[0] for n in range(5)]
    print(f"burst of 5 runs by travels -> {codes}")
    time.sleep(10 * SCALE)
    stop.set()
    server.shutdown()
    with store.conn() as c:
        rows = c.execute("SELECT owner, status, COUNT(*) FROM runs GROUP BY owner, status ORDER BY owner").fetchall()
    print(f"runs in the database       -> {rows}")


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as d:
        main(os.path.join(d, "agent.db"))
```

### 6.2 What You Will See

Save the file as agent_service.py and run `python agent_service.py`.

```text
no key                     -> 401 unauthenticated
start run                  -> 202 queued  Retry-After 2
same Idempotency-Key       -> 200 same run True
other customer reads it    -> 404 run_not_found
poll until done            -> 3 polls  3 rooms free on 2026-12-24. Check in is from 12 noon
second date                -> No rooms on 2026-12-25. Suggest the next free date
burst of 5 runs by travels -> [202, 202, 202, 429, 429]
runs in the database       -> [('dharamshala-01', 'done', 2), ('travels-02', 'done', 3)]
```

### 6.3 How the Code Works

1. **Store.** Creates the runs table and a small pool of connections with commit or rollback.
2. **Buckets.** Gives each caller a bucket of tokens and returns a wait time when it is empty.
3. **worker.** Takes run ids from the queue and saves running and done states.
4. **Handler.do_POST.** Checks the key and limit and idempotency key and saves then queues.
5. **Handler.do_GET.** Returns a run only to its owner with a wait hint while it runs.

Look at the results. The request with no key got 401. Our first run returned 202 and the repeat with the same key returned the same run. The other customer got 404. Three polls later the answer showed three free rooms and the check in time. The full date got a helpful answer. Next the burst let three runs through and refused two with 429. The database held five finished runs with none repeated.

### 6.4 Try These Changes Yourself

1. Kill a worker after it takes a run and make another worker pick it up.
2. Add a cancel endpoint that marks queued runs as failed.
3. Stream status updates as server sent events.

---

## 7. Common Mistakes

These mistakes undo the work of every other layer.

### 7.1 Mistakes Teams Make

- Endpoints that skip the shared request path.
- Queuing before saving the run.
- Doing model work inside the request.
- No idempotency on run creation.
- Owner checks missing on reads.
- Launching without load and failure tests.

> **Golden Rule**
> 
> Save the run before putting it on the queue. A queued id with no saved run is work nobody can track or show to the user.

---

## 8. Interview Questions

These questions check whether you can design a full agent backend.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is the order of checks? | Auth then rate limit then validation then save then queue. |
| Why save before queuing? | So every queued id has a record. |
| How are duplicate requests handled? | An idempotency key with a UNIQUE rule returns the first run. |
| Why use workers? | Model work is long and must not hold requests. |
| What does the client get back? | 202 with a Location and Retry-After. |
| What proves the service is ready? | Load and failure tests on the launch checklist. |

---

## 9. Quick Revision

Here is the lesson and the module in brief.

### 9.1 Points to Remember From This Lesson

- One request path for every endpoint.
- Auth and limits before any work.
- Save with an idempotency key then queue.
- Workers do the agent work.
- Owners only and test before launch.

### 9.2 Agent Backend Engineering on One Page

| Lesson | Key Idea |
|---|---|
| Designing Agent APIs | Runs as resources with ids and named fields |
| REST API Integration | Careful clients with timeouts and pages |
| Streaming Responses | Send words as the model writes them |
| WebSockets and Server-Sent Events | One way push or messages both ways |
| Authentication and Authorization | Hashed keys and scopes and owner checks |
| Session Management | Shared store with expiry and trimmed history |
| Concurrent Agent Sessions | Async handlers and per session state and caps |
| Background Workers | Long jobs out of the web process |
| Queue-Based Execution | Small messages and fair lanes and backpressure |
| Redis for Caching and Coordination | Caches and locks and counters with expiry |
| PostgreSQL for Persistent State | Transactions and constraints and indexes |
| Multi-Tenant Agent Architecture | Tenant scope on every query and budget |
| API Rate Limiting | Token buckets per key with weighted cost |
| Database Connection Management | Pools borrowed only for queries |
| Managing Long-Running Requests | 202 and polling hints and signed webhooks |
| Building an Agent Backend Service | All the parts in one request path |

### 9.3 What Comes Next

Next comes **Scaling and Cost Optimization**. It starts with **Model Selection for Agents** where teams learn to pick the right model for each job.

