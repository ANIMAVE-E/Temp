# Managing Long-Running Requests

*AI Engineer › AI Agent Development › Agent Backend Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-managing-long-running-requests

Some agent requests take minutes. Planning a three day tour can mean checking hotels and booking guides and mapping routes. Clients and gateways usually give up after thirty or sixty seconds. If the server keeps the request open the client times out and often retries. The retry starts the same costly work again. **Managing long-running requests** means choosing a pattern that does not depend on one long open connection. The server can stream progress to a screen. It can also accept the request with 202 and a Location to check. A webhook can call the client when the work is done. Each pattern respects deadlines and shows progress and offers a way to cancel. Clients are told how often to check so polling does not flood the server.

![The client posts the request. The server replies 202 with an address and a wait hint. Its status shows the step and progress. The client waits for a webhook or polls at the hinted pace. Then it fetches the result](../images/aad-managing-long-running-requests/overview.png)

*Accept now and deliver later.*

This lesson covers the three patterns for long work and when each fits. It also covers deadlines and progress and cancellation. A Python example then serves a tour planning agent through each pattern.

---

## 1. Understanding Long Requests

These words describe work that outlasts a normal HTTP request.

- **202 Accepted:** A reply that says the work has started and will finish later.
- **Location header:** The address where the client can check the status.
- **Polling:** The client asking for the status again and again.
- **Webhook:** The server calling the client's address when the work is done.
- **Deadline:** The latest time the client will wait for an answer.
- **Signature:** An HMAC of the webhook body that proves it came from the server.

> 💡 **Think of It Like This**
> 
> Think of the tourism office in Bundi planning a custom heritage tour. The clerk does not keep a visitor standing at the counter for two hours. She gives a token and says check back in half an hour.
> 
> Hotels that work with the office leave a phone number so she can call them when the plan is ready. A visitor who changes plans can cancel with the token.
> 
> **The token is the 202 with a Location. Check back in half an hour is Retry-After. Calling the hotel is the webhook.**

---

## 2. A Real Story: The Double Holds

Bundi is a town in Rajasthan known for its old stepwells and the Taragarh fort. Tourists come for its painted palaces and quiet lanes.

### 2.1 The Setup

A tourism cooperative in Bundi ran an agent that built custom tour plans for travel agencies. It checked hotels and booked guide slots and planned routes. Manager Lokesh Hada wanted agencies to request plans from their own booking systems. Developer Sakshi Sharma served each plan inside one request that took about two minutes.

### 2.2 What Went Wrong

The agencies' systems waited thirty seconds and then retried. Every retry started a new plan and placed new hotel holds. One agency ended up with four holds for the same group in three hotels. Another polled for results ten times a second and slowed the server for everyone.

Hotels complained about holds that were never used.

![The agency system waited 30 seconds for a reply. The itinerary needed two minutes. A timeout led to an automatic retry. There were duplicate hotel holds and angry partners](../images/aad-managing-long-running-requests/retry.png)

*Long work in a short request repeats itself.*

### 2.3 Accept and Deliver Later

Sakshi changed the API shape.

> 💡 **Step by Step**
> 
> - POST returned 202 at once with a status address and a wait hint.
> - The status showed the current step and percent done.
> - Agencies that could receive calls gave a webhook address.
> - Webhooks carried an HMAC signature.
> - A deadline header let the server refuse sync requests it could not finish.
> - A cancel endpoint stopped work and released holds.

---

## 3. Choosing a Pattern

Each pattern suits a different client.

![Streaming suits a user watching a screen. Polling with Retry-After suits simple clients and scripts. Webhooks suit partner servers that can listen](../images/aad-managing-long-running-requests/patterns.png)

*Match the pattern to the caller.*

| Pattern | Strength | Cost |
|---|---|---|
| Stream | Live progress on a screen | Connection open the whole time |
| Poll | Works with any client | Extra requests |
| Webhook | No wasted checks | Client must run a server and verify signatures |
| Sync with deadline | Simple for short work | Fails if the work is slow |

> **Golden Rule**
> 
> Return 202 with a Location for any work that may outlast the client's timeout. Holding the request open only invites timeouts and retries.

---

## 4. Deadlines and Progress

Clients deserve to know what is happening.

- **Accept a deadline:** Read the client's time budget from a header.
- **Refuse early:** If the work cannot finish in time say so before starting.
- **Show progress:** Current step and percent and an estimate.
- **Hint the pace:** Retry-After on every status reply.
- **Keep results:** Store them for a set time so late clients can fetch them.

---

## 5. Webhooks and Cancellation

Both need care to be safe.

- **Sign webhooks:** HMAC with a shared secret so receivers can verify.
- **Add a timestamp:** Sign the send time together with the body and reject calls older than a few minutes. A copied webhook then cannot be replayed later.
- **Retry delivery:** Try again with backoff if the receiver is down.
- **Include an id:** Receivers ignore repeats by id.
- **Cancel endpoint:** Stop work at the next step boundary.
- **Clean up:** Release holds and bookings made before the cancel.

---

## 6. Long Requests in Python

This example runs a tour planning API where each plan takes about 120 seconds in five steps. A sync request with a 30 second deadline is refused at once. An async request returns 202 and is polled every two seconds and then at the pace of Retry-After. A third plan uses a signed webhook and a fourth is cancelled during the second step.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Time is scaled by SCALE so the whole example takes about fifteen seconds.

```python
import hashlib
import hmac
import json
import threading
import time
import urllib.error
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

SCALE = 0.03
STEPS = ["read request", "check hotels", "book guide slots", "plan routes", "write itinerary"]
STEP_SECONDS = 24
WEBHOOK_SECRET = b"shared-webhook-secret"
JOBS = {}
RECEIVED = []


def work(job_id, webhook):
    job = JOBS[job_id]
    for i, step in enumerate(STEPS, 1):
        if job["status"] == "cancelled":
            return
        job["step"] = step
        time.sleep(STEP_SECONDS * SCALE)
        job["progress"] = round(i / len(STEPS) * 100)
    job["status"] = "done"
    job["result"] = "3 day Bundi heritage tour with Taragarh fort and Raniji ki Baori"
    if webhook:
        body = json.dumps({"id": job_id, "status": "done"}).encode()
        sig = hmac.new(WEBHOOK_SECRET, body, hashlib.sha256).hexdigest()
        req = urllib.request.Request(webhook, data=body, method="POST", headers={"X-Signature": sig})
        urllib.request.urlopen(req).read()


class Api(BaseHTTPRequestHandler):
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

    def do_POST(self):
        size = int(self.headers.get("Content-Length", 0))
        body = json.loads(self.rfile.read(size) or b"{}")
        if self.path == "/v1/itineraries":
            budget = int(self.headers.get("X-Deadline-Seconds", 10_000))
            if budget < len(STEPS) * STEP_SECONDS and body.get("mode") == "sync":
                self.send(422, {"error": {"code": "deadline_too_short", "needs_seconds": len(STEPS) * STEP_SECONDS}})
                return
            job_id = f"it_{len(JOBS) + 1}"
            JOBS[job_id] = {"status": "running", "progress": 0, "step": None}
            threading.Thread(target=work, args=(job_id, body.get("webhook")), daemon=True).start()
            self.send(202, {"id": job_id, "status": "running"}, {"Location": f"/v1/itineraries/{job_id}", "Retry-After": 25})
        elif self.path.endswith("/cancel"):
            job = JOBS[self.path.split("/")[3]]
            job["status"] = "cancelled"
            self.send(200, {"status": "cancelled"})

    def do_GET(self):
        job = JOBS.get(self.path.rsplit("/", 1)[1])
        headers = {"Retry-After": 25} if job["status"] == "running" else {}
        self.send(200, job, headers)


class Receiver(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def do_POST(self):
        body = self.rfile.read(int(self.headers["Content-Length"]))
        good = hmac.new(WEBHOOK_SECRET, body, hashlib.sha256).hexdigest()
        RECEIVED.append((json.loads(body), hmac.compare_digest(good, self.headers["X-Signature"])))
        self.send_response(204)
        self.end_headers()


def call(base, method, path, body=None, headers=None):
    req = urllib.request.Request(base + path, method=method, data=json.dumps(body or {}).encode() if method == "POST" else None, headers=headers or {})
    try:
        with urllib.request.urlopen(req) as resp:
            return resp.status, dict(resp.headers), json.loads(resp.read())
    except urllib.error.HTTPError as err:
        return err.code, dict(err.headers), json.loads(err.read())


def poll(base, path, every=None):
    count = 0
    while True:
        status, headers, job = call(base, "GET", path)
        count += 1
        if job["status"] != "running":
            return count, job
        wait = every if every is not None else int(headers["Retry-After"])
        time.sleep(wait * SCALE)


def main():
    api = ThreadingHTTPServer(("127.0.0.1", 0), Api)
    rec = ThreadingHTTPServer(("127.0.0.1", 0), Receiver)
    for s in (api, rec):
        threading.Thread(target=s.serve_forever, daemon=True).start()
    base = f"http://127.0.0.1:{api.server_port}"
    print(f"An itinerary takes about {len(STEPS) * STEP_SECONDS} s and the agency gateway allows 30 s")
    print()
    code, _, body = call(base, "POST", "/v1/itineraries", {"mode": "sync"}, {"X-Deadline-Seconds": "30"})
    print(f"Sync request with a 30 s deadline -> {code} {body['error']}")
    print()
    code, headers, body = call(base, "POST", "/v1/itineraries", {})
    print(f"Async request -> {code} Location {headers['Location']} Retry-After {headers['Retry-After']}")
    count, job = poll(base, headers["Location"], every=2)
    print(f"  polling every 2 s: about {round(count, -1)} status calls  result: {job['result']}")
    code, headers, body = call(base, "POST", "/v1/itineraries", {})
    count, job = poll(base, headers["Location"])
    print(f"  polling as Retry-After says: {count} status calls  progress {job['progress']}%")
    print()
    hook = f"http://127.0.0.1:{rec.server_port}/hooks/itinerary"
    code, headers, body = call(base, "POST", "/v1/itineraries", {"webhook": hook})
    while not RECEIVED:
        time.sleep(5 * SCALE)
    event, valid = RECEIVED[0]
    print(f"Webhook mode -> 0 status calls  callback {event}  signature valid {valid}")
    print()
    code, headers, body = call(base, "POST", "/v1/itineraries", {})
    time.sleep(30 * SCALE)
    call(base, "POST", f"{headers['Location']}/cancel")
    time.sleep(60 * SCALE)
    _, _, job = call(base, "GET", headers["Location"])
    print(f"Cancelled during '{job['step']}' -> status {job['status']}  progress {job['progress']}%")
    api.shutdown()
    rec.shutdown()


main()
```

### 6.2 What You Will See

Save the file as long_requests.py and run `python long_requests.py`.

```text
An itinerary takes about 120 s and the agency gateway allows 30 s

Sync request with a 30 s deadline -> 422 {'code': 'deadline_too_short', 'needs_seconds': 120}

Async request -> 202 Location /v1/itineraries/it_1 Retry-After 25
  polling every 2 s: about 60 status calls  result: 3 day Bundi heritage tour with Taragarh fort and Raniji ki Baori
  polling as Retry-After says: 6 status calls  progress 100%

Webhook mode -> 0 status calls  callback {'id': 'it_3', 'status': 'done'}  signature valid True

Cancelled during 'check hotels' -> status cancelled  progress 40%
```

### 6.3 How the Code Works

1. **work.** Runs the five steps and checks for cancel and sends a signed webhook at the end.
2. **Api.do_POST.** Refuses short sync deadlines and returns 202 with Location and Retry-After.
3. **Api.do_GET.** Returns status and progress and a Retry-After while running.
4. **Receiver.** Checks the webhook signature with the shared secret.
5. **poll.** Checks at a fixed pace or at the pace the server suggests.

Look at the sync request. The server refused it in advance because 120 seconds could not fit in 30. Polling every two seconds took about sixty status calls while following Retry-After took six. The webhook needed no status calls and its signature checked out. The cancel came while the plan was checking hotels. The worker finished that step at 40 percent and stopped at the next step boundary before booking guide slots.

### 6.4 Try These Changes Yourself

1. Send a webhook with a wrong signature and reject it.
2. Add an estimated seconds left field to the status.
3. Make the webhook receiver fail once and add a retry.

---

## 7. Common Mistakes

These mistakes make long work fragile.

### 7.1 Mistakes Teams Make

- Holding long work inside one request.
- No Retry-After so clients poll too fast.
- Unsigned webhooks.
- No cancel endpoint.
- Results deleted before slow clients fetch them.
- Starting work that cannot meet the client's deadline.

> **Golden Rule**
> 
> Sign every webhook and verify the signature on the receiving side. An unsigned callback can be faked by anyone who learns the address.

---

## 8. Interview Questions

These questions check whether you can manage long requests.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does 202 Accepted mean? | Work has started and will finish later. |
| What is the Location header for? | Where to check the status. |
| How do you stop clients polling too fast? | Send Retry-After on status replies. |
| Why sign webhooks? | So receivers know the call is genuine. |
| Why read a client deadline? | To refuse work that cannot finish in time. |
| What should cancel do? | Stop at the next step and release holds. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Accept with 202 and a Location.
- Hint polling with Retry-After.
- Offer signed webhooks.
- Show progress and respect deadlines.
- Support cancel and clean up.

### 9.2 What Comes Next

All these parts fit into one service. The last lesson of this module **Building an Agent Backend Service** brings them together.

