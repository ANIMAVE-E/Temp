# BackgroundTasks

*AI Engineer › FastAPI › Background Tasks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/backgroundtasks

Some work such as sending a confirmation email does not need to finish before the client gets its response. BackgroundTasks lets you schedule exactly that work to run right after the response is sent.

It is built into FastAPI and needs no extra infrastructure. It also has real limits and knowing them tells you when to reach for a proper task queue instead.

![A response sent immediately BackgroundTasks running its work right after](../images/backgroundtasks/1786058170399-115549115.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A signup endpoint made users wait an extra second or two because it sent a welcome email before returning. Moving that email into a BackgroundTasks call let the response return as soon as the account was created. The email went out right after without adding to the user's waiting time.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Making a client wait for non critical work like sending an email adds needless latency to every request.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> BackgroundTasks schedules work to run right after a response is sent letting the client move on immediately without waiting for it.

---

## 2. Core Concepts

### 2.1 Declaring a BackgroundTasks parameter

Add a parameter typed as BackgroundTasks to an endpoint and FastAPI injects a fresh object for that request. Import it from fastapi. You can also declare it inside a dependency and FastAPI merges every task from the endpoint and its dependencies into one list.

### 2.2 add_task

background_tasks.add_task(func, *args, **kwargs) queues a function with its arguments. The tasks run one after another in the order they were added once the response has been sent. A plain def task runs in the thread pool and an async def task runs on the event loop.

### 2.3 Runs in the same process

BackgroundTasks runs inside the same server process that handled the request. There is no separate worker and no isolation. A slow task uses the same CPU and threads and event loop that new requests need.

### 2.4 Not a durable task queue

Tasks live only in memory. If the process crashes or restarts during a deploy before a task finishes that work is lost. If a task raises an exception the client has already received its success response and the remaining tasks in that request are skipped.

| Fits Well | Does Not Fit Well |
|---|---|
| Quick non-critical work like sending an email | Heavy must-not-lose work needing guaranteed delivery |

A useful rule of thumb is that BackgroundTasks suits work that finishes in a few seconds and that nobody will chase if it occasionally fails. Anything longer or more important belongs in a queue.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using BackgroundTasks**
> 
> - Declare a BackgroundTasks parameter on the endpoint or on a dependency.
> - Call add_task with the function and its arguments.
> - Return the normal response.
> - After the response is sent FastAPI runs the queued functions one by one in the order they were added.

![The endpoint returning the client getting a response immediately the background task running after](../images/backgroundtasks/1786058172401-843153025.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Quick non critical work fits BackgroundTasks well. Heavy work or work that must not be lost needs a dedicated task queue instead.

![Quick non-critical work fitting BackgroundTasks well heavy must-not-lose work fitting a real task queue better](../images/backgroundtasks/1786058174005-438457576.png)

---

## 5. Examples

### 5.1 A simple example

A signup endpoint scheduling a welcome email. The events list shows the order. The endpoint finishes and returns first and the email task runs after it.

```python
from fastapi import FastAPI, BackgroundTasks
from fastapi.testclient import TestClient

app = FastAPI()
events = []

def send_welcome_email(email: str):
    events.append(f"welcome email sent to {email}")

@app.post("/signup")
def signup(email: str, background_tasks: BackgroundTasks):
    events.append("account created")
    background_tasks.add_task(send_welcome_email, email)
    events.append("response returned")
    return {"message": "Account created"}

client = TestClient(app)
print(client.post("/signup", params={"email": "priya@example.com"}).json())
for line in events:
    print(line)
```

```text
{'message': 'Account created'}
account created
response returned
welcome email sent to priya@example.com
```

TestClient waits for background tasks to finish before it returns. A real Uvicorn server sends the response bytes first and then runs the tasks.

### 5.2 A slightly bigger example

An order endpoint that queues an async seller notification and a sync analytics event while a dependency adds an audit log task. FastAPI runs all three after the response and in the order they were added.

```python
import asyncio
from fastapi import FastAPI, BackgroundTasks, Depends
from fastapi.testclient import TestClient

app = FastAPI()
events = []

def write_audit_log(action: str):
    events.append(f"audit: {action}")

def audit(background_tasks: BackgroundTasks):
    background_tasks.add_task(write_audit_log, "order endpoint called")

async def notify_seller(order_id: int):
    await asyncio.sleep(0.1)
    events.append(f"seller notified for order {order_id}")

def track_event(name: str, order_id: int):
    events.append(f"analytics: {name} {order_id}")

@app.post("/orders/{order_id}", dependencies=[Depends(audit)])
async def place_order(order_id: int, background_tasks: BackgroundTasks):
    background_tasks.add_task(notify_seller, order_id)
    background_tasks.add_task(track_event, "order_placed", order_id)
    return {"order_id": order_id, "status": "placed"}

client = TestClient(app)
print(client.post("/orders/42").json())
for line in events:
    print(line)
```

```text
{'order_id': 42, 'status': 'placed'}
audit: order endpoint called
seller notified for order 42
analytics: order_placed 42
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team used BackgroundTasks for quick non critical work like logging analytics events. Anything important such as payment confirmation emails went through a proper task queue with retries. They decided case by case based on how much it would hurt if the work were ever lost.

---

## 6. Code Implementation

A signup endpoint scheduling a welcome email as a background task.

```python
from fastapi import FastAPI, BackgroundTasks

app = FastAPI()
def send_welcome_email(email: str):
    print(f"Sending welcome email to {email}")

@app.post("/signup")
def signup(email: str, background_tasks: BackgroundTasks):
    background_tasks.add_task(send_welcome_email, email)
    return {"message": "Account created"}
```

---

## 7. Libraries & Ecosystem

- Starlette provides the underlying BackgroundTasks class that FastAPI exposes.
- Celery and RQ and Dramatiq are task queues for durable heavier background work with retries.
- Redis or RabbitMQ act as the message broker those queues use.
- Email API clients and SMTP libraries are a common thing to call from a quick background task.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Built into FastAPI with no extra infrastructure for simple cases.
- Reduces latency for the client because the response returns before the work runs.
- Works with both def and async def functions and can be added from dependencies.

### 8.2 Limitations

- Not durable. Work is lost if the process crashes or restarts before it completes.
- Runs in the same process so heavy work competes with handling new requests.
- No built-in retry and an exception skips the remaining tasks for that request.
- No status tracking so the client cannot ask whether the work finished.

### 8.3 Alternatives to consider

For important work that needs guaranteed delivery and retries use a task queue such as Celery or RQ or Dramatiq with workers running in separate processes. The next topic on Long Running Tasks covers that pattern.

---

## 9. Best Practices

- Reserve BackgroundTasks for quick non critical work where an occasional loss is acceptable.
- Use a task queue for anything that needs durability and retries.
- Catch and log exceptions inside each task so one failure does not hide others.
- Pass plain values such as an id or an email to tasks. Do not pass a database session that closes when the request ends.

---

## 10. Real Company Usage

FastAPI's own documentation uses email notifications and log writing as its BackgroundTasks examples and recommends a bigger tool such as Celery for heavy computation.

Analytics event logging and cache warming are common background tasks because losing one occasionally does little harm.

Payment confirmations and order fulfilment are normally handled through durable queues with retries because losing them costs money and trust.

---

## 11. Hands-on Project

This project protects background tasks from each other. A small safe decorator logs any failure so one broken task does not silently stop the next one.

```python
import functools
import logging
import sys
from fastapi import FastAPI, BackgroundTasks
from fastapi.testclient import TestClient

logging.basicConfig(format="%(levelname)s %(message)s", stream=sys.stdout)
logger = logging.getLogger("tasks")
logger.setLevel(logging.INFO)

app = FastAPI()

def safe(func):
    @functools.wraps(func)
    def wrapper(*args, **kwargs):
        try:
            func(*args, **kwargs)
            logger.info("%s finished", func.__name__)
        except Exception as exc:
            logger.error("%s failed: %s", func.__name__, exc)
    return wrapper

@safe
def send_welcome_email(email: str):
    raise ConnectionError("SMTP server not reachable")

@safe
def track_signup(email: str):
    pass

@app.post("/signup")
def signup(email: str, background_tasks: BackgroundTasks):
    background_tasks.add_task(send_welcome_email, email)
    background_tasks.add_task(track_signup, email)
    return {"message": "Account created"}

client = TestClient(app)
response = client.post("/signup", params={"email": "arjun@example.com"})
print(response.status_code, response.json())
```

```text
ERROR send_welcome_email failed: SMTP server not reachable
INFO track_signup finished
200 {'message': 'Account created'}
```

The client gets 200 even though the email task failed. The error is logged with the task name and track_signup still runs. Now remove the safe decorator from send_welcome_email and run it again. The script stops with the ConnectionError because TestClient re-raises server errors by default and track_signup never runs. On a real Uvicorn server the client would already have its 200 and the traceback would only appear in the server log while track_signup is silently skipped.

---

## 12. Production Tips & Debugging

- If background work occasionally disappears remember it is not durable. This is a limitation and not a bug.
- If later tasks never run check the logs for an exception in an earlier task.
- Move important work to a task queue instead of BackgroundTasks.
- Keep background functions fast so they do not slow down request handling.

> **Common mistake**
> 
> Using BackgroundTasks for critical work like a payment confirmation that must not be lost. A process restart or one exception and the work is gone with no retry.

---

## 13. Summary

BackgroundTasks schedules quick non critical work to run right after a response is sent and reduces the time the client waits.

- It is not durable so important work needs a real task queue.
- Tasks run in order after the response and an exception skips the rest.
- It runs in the same process so heavy work competes with request handling.
- The next topic covers Long Running Tasks for work too heavy for this simple pattern.

