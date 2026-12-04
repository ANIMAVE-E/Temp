# ASGI

*AI Engineer › FastAPI › Introduction* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/asgi

The last two topics compared FastAPI against Flask and Django. This topic covers ASGI. It is the interface underneath FastAPI that makes its async concurrency possible in the first place.

Understanding ASGI even at a conceptual level explains exactly why FastAPI can handle many requests concurrently a capability referenced throughout the earlier topics in this module.

![Many clients sending requests together handled by an ASGI server running your FastAPI app all concurrently](../images/asgi/1786048936354-25047952.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a chat feature needed their backend to keep a connection open with each user so new messages could be pushed to them instantly rather than the user constantly asking is there anything new. An older purely synchronous interface could not support this kind of persistent two way connection well. ASGI built specifically to support this kind of scenario alongside regular requests made building that live chat feature directly on top of FastAPI straightforward.

### 1.2 The business problem

> 💡 **The business problem**
> 
> An older interface standard built only around simple request and response cannot support WebSockets and ties up a whole thread or process for every request even while that request is only waiting.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> ASGI is the modern interface standard that lets a Python web application like one built with FastAPI handle many requests concurrently and support things like WebSockets that an older purely synchronous interface could not.

---

## 2. Core Concepts

### 2.1 What ASGI actually is

ASGI stands for Asynchronous Server Gateway Interface. It is a standard contract between a Python web application like FastAPI and the server that runs it like Uvicorn covered in the next topic. In code an ASGI application is simply an async function that takes three arguments. `scope` is a dictionary describing the connection such as its type path and headers. `receive` is an awaitable that gives you incoming messages like the request body. `send` is an awaitable you call to send messages back like the response status and body. FastAPI builds this function for you when you write `app = FastAPI()`.

### 2.2 ASGI versus the older WSGI standard

WSGI is the older standard used by frameworks like Flask and classic Django. A WSGI app is a plain synchronous function so each request holds a worker thread or process until it finishes. WSGI servers like Gunicorn get concurrency by running more threads or processes. ASGI apps are async so while one request waits on a database or another service the same worker can make progress on other requests.

### 2.3 A shared standard not tied to one server

ASGI is a standard not a specific product meaning FastAPI can run on any ASGI compatible server like Uvicorn or Hypercorn without changing your actual application code at all.

### 2.4 Support for more than just HTTP

ASGI was designed to support more than simple HTTP requests including WebSocket connections and lifespan events code that runs once when the application starts up or shuts down.

### 2.5 How concurrency actually happens under the hood

When your code hits an `await` (covered in more depth in the Async Programming module) it hands control back to the event loop. The loop works on other requests then resumes your function exactly where it left off once the awaited task finishes. FastAPI also accepts plain `def` path functions. It runs those in a thread pool so a blocking call inside them does not freeze the event loop.

| Standard | Concurrency Model | Common Use |
|---|---|---|
| WSGI | Each request holds a thread or process until it finishes | Traditional synchronous frameworks like Flask |
| ASGI | Many requests share one event loop and overlap while they wait | FastAPI Starlette and Django in ASGI mode |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow a request handled through ASGI**
> 
> - An ASGI server like Uvicorn receives an incoming request.
> - It passes that request to your FastAPI application following the shared ASGI standard.
> - If your code hits an await like waiting on a database call it hands control back to the server temporarily.
> - The server uses that time to handle other requests.
> - Once the awaited task finishes your original request resumes exactly where it paused.

![WSGI handling one request at a time per worker ASGI handling many requests concurrently per worker](../images/asgi/1786049529172-622564700.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

WSGI ties up a thread or process for the whole life of each request while ASGI lets many waiting requests share one worker. That is what gives FastAPI its edge when it handles many simultaneous requests that spend most of their time waiting.

![A FastAPI application running on the shared ASGI standard compatible with either Uvicorn or Hypercorn](../images/asgi/1786049531001-459316347.png)

Because ASGI is a shared open standard your FastAPI application can run on any ASGI compatible server like Uvicorn or Hypercorn without changing your application code.

![A FastAPI application running on the shared ASGI standard compatible with either Uvicorn or Hypercorn](../images/asgi/1786048940109-680561743.png)

ASGI supports more than just regular HTTP requests. It was designed from the start to also handle WebSocket connections and lifespan events for startup and shutdown.

![A request hitting await handing control back so the server can handle other requests then resuming once ready](../images/asgi/1786049532846-787441151.png)

---

## 5. Examples

### 5.1 A simple example

Every FastAPI app is an ASGI app. To see the contract without any framework here is a complete ASGI application written by hand. The test at the bottom plays the role of the server. It builds a scope and passes in receive and send functions just like Uvicorn would.

```python
import asyncio


async def app(scope, receive, send):
    assert scope["type"] == "http"
    body = f"You asked for {scope['path']}".encode()
    await send({
        "type": "http.response.start",
        "status": 200,
        "headers": [(b"content-type", b"text/plain")],
    })
    await send({"type": "http.response.body", "body": body})


async def main():
    scope = {"type": "http", "method": "GET", "path": "/hello", "headers": []}

    async def receive():
        return {"type": "http.request", "body": b"", "more_body": False}

    async def send(message):
        print(message)

    await app(scope, receive, send)


asyncio.run(main())
```

```text
{'type': 'http.response.start', 'status': 200, 'headers': [(b'content-type', b'text/plain')]}
{'type': 'http.response.body', 'body': b'You asked for /hello'}
```

The response goes out as two messages. First the status and headers then the body. FastAPI and Starlette do exactly this for you behind `return {...}`.

### 5.2 A slightly bigger example

An application with a regular HTTP endpoint a WebSocket endpoint for live updates and a lifespan function for startup and shutdown work. All three travel through the same ASGI interface with scope types `http` `websocket` and `lifespan`.

```python
from contextlib import asynccontextmanager

from fastapi import FastAPI, WebSocket
from fastapi.testclient import TestClient


@asynccontextmanager
async def lifespan(app: FastAPI):
    print("startup: open the database pool here")
    yield
    print("shutdown: close the database pool here")


app = FastAPI(lifespan=lifespan)


@app.get("/price")
def latest_price():
    return {"symbol": "TCS", "price": 4100}


@app.websocket("/ws/prices")
async def price_feed(websocket: WebSocket):
    await websocket.accept()
    for price in [4100, 4105, 4098]:
        await websocket.send_json({"symbol": "TCS", "price": price})
    await websocket.close()


with TestClient(app) as client:
    print(client.get("/price").json())
    with client.websocket_connect("/ws/prices") as ws:
        for _ in range(3):
            print(ws.receive_json())
```

```text
startup: open the database pool here
{'symbol': 'TCS', 'price': 4100}
{'symbol': 'TCS', 'price': 4100}
{'symbol': 'TCS', 'price': 4105}
{'symbol': 'TCS', 'price': 4098}
shutdown: close the database pool here
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A stock trading platform needing to push live price updates to thousands of connected users simultaneously relies directly on the ability of ASGI to handle many concurrent long lived connections efficiently something a purely synchronous WSGI based system could not do at that same scale.

---

## 6. Code Implementation

A simple FastAPI application already running on ASGI with no extra configuration needed.

```python
from fastapi import FastAPI

app = FastAPI()

@app.get("/")
async def read_root():
    # This function is already running through the ASGI interface.
    return {"message": "This request is handled through ASGI"}

# Run with an ASGI server, like Uvicorn, covered in the next topic:
# uvicorn main:app --reload
```

---

## 7. Libraries & Ecosystem

- Uvicorn is the most commonly used ASGI server for running FastAPI and is covered in the next topic.
- Hypercorn is an alternative ASGI server that also supports HTTP/2 and is fully compatible with FastAPI.
- Daphne is the ASGI server that came out of the Django Channels project.
- Starlette is the toolkit FastAPI is built on and it implements the ASGI standard directly.
- httpx can call an ASGI app in memory through `ASGITransport` which the hands-on project uses.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- ASGI enables handling many requests concurrently within a single worker.
- It supports WebSockets and lifespan events for startup and shutdown beyond simple request and response.
- Being an open standard it keeps your application portable across different ASGI compatible servers.

### 8.2 Limitations

- Getting the full concurrency benefit requires async aware code all the way down to the database driver.
- Blocking libraries such as `requests` or `time.sleep` freeze the whole event loop if you call them inside an `async def` endpoint.
- The event loop model is a new concept for developers coming purely from synchronous code.

### 8.3 Alternatives to consider

For a simple application with very low traffic where concurrency does not matter much in practice a traditional WSGI based framework can still be a perfectly reasonable choice.

---

## 9. Best Practices

- Use `async def` when the function awaits async libraries such as httpx or an async database driver.
- Use plain `def` when the function calls blocking libraries so FastAPI runs it in its thread pool.
- Choose an ASGI server like Uvicorn to run your FastAPI application in production.
- Remember that ASGI is a standard not a product so you can switch servers without changing your application code.

---

## 10. Real Company Usage

ASGI itself came out of the Django world. Andrew Godwin designed it while building Django Channels which added WebSockets to Django. Django has shipped an ASGI entry point since version 3.0.

High traffic APIs that mostly wait on databases and other services choose ASGI frameworks like FastAPI so each worker can keep many requests in flight.

Chat live notifications and collaborative editing all need long lived WebSocket connections which ASGI supports and WSGI does not.

---

## 11. Hands-on Project

This app has three endpoints that each wait two seconds in a different way. The script sends two requests at the same moment to each endpoint and times them. httpx calls the app in memory through ASGI so you do not need to start a server.

```python
import asyncio
import time

import httpx
from fastapi import FastAPI

app = FastAPI()


@app.get("/slow")
async def slow_endpoint():
    await asyncio.sleep(2)
    return {"message": "Done waiting"}


@app.get("/blocking")
async def blocking_endpoint():
    time.sleep(2)
    return {"message": "Blocked the loop"}


@app.get("/threaded")
def threaded_endpoint():
    time.sleep(2)
    return {"message": "Ran in a thread"}


async def hit_twice(path):
    transport = httpx.ASGITransport(app=app)
    async with httpx.AsyncClient(transport=transport, base_url="http://test") as client:
        start = time.perf_counter()
        await asyncio.gather(client.get(path), client.get(path))
        return time.perf_counter() - start


for path in ["/slow", "/blocking", "/threaded"]:
    seconds = asyncio.run(hit_twice(path))
    print(f"{path:10} two requests took {seconds:.1f} s")
```

```text
/slow      two requests took 2.0 s
/blocking  two requests took 4.0 s
/threaded  two requests took 2.0 s
```

`/slow` awaits so the event loop runs both requests together and they finish in about two seconds total. `/blocking` calls `time.sleep` inside `async def` which freezes the loop so the second request waits for the first and the total doubles to four seconds. `/threaded` is a plain `def` so FastAPI runs each call in its thread pool and they overlap again. If you test with a real server use two terminals with curl rather than two browser tabs because browsers often hold back a second identical request until the first one finishes.

## 12. Production Tips & Debugging

- If concurrent requests seem to be blocking each other unexpectedly check whether a specific endpoint is doing blocking synchronous work inside an async function.
- Choose a well maintained ASGI server like Uvicorn for production rather than running a development only setup.
- Use lifespan events for setup and cleanup like opening and closing a database pool. In FastAPI pass a `lifespan` function to `FastAPI()` as in section 5.2. The older `@app.on_event` decorators are deprecated.

> **Common mistake**
> 
> Writing blocking synchronous code inside an async function. That defeats the whole purpose of ASGI concurrency since that blocking call still holds up the entire worker while it runs.

---

## 13. Summary

ASGI is the modern interface standard underneath FastAPI letting it handle many requests concurrently and supporting WebSockets and lifespan events beyond what the older WSGI standard could do.

- It is a shared open standard letting FastAPI run on any compatible server like Uvicorn or Hypercorn.
- Benefiting from ASGI concurrency requires writing your own code in an async aware way.
- The next topic covers Uvicorn directly the ASGI server most commonly used to actually run a FastAPI application.

