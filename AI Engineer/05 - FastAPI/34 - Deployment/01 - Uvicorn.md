# Uvicorn

*AI Engineer › FastAPI › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/uvicorn-2

This module takes a FastAPI application from your laptop to real production. You first met Uvicorn in the Introduction module and it has quietly run every example since. This topic goes deeper into the flags and settings that decide how Uvicorn behaves once real users start sending traffic.

FastAPI only defines what should happen for each request. Uvicorn is the ASGI server that opens the socket and accepts connections. It parses HTTP and runs your async code on an event loop. Many production problems such as wasted CPU or wrong client IPs or requests cut off during a deploy come from how Uvicorn was started and not from the application code.

![A FastAPI app run by Uvicorn an ASGI server actually serving requests](../images/uvicorn-2/1786061564441-819159743.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A small team shipped their first FastAPI service by copying the exact command they used on their laptops: uvicorn main:app --reload. In production the container kept a file watcher running for code that never changed. It ran a single Python process on a 4 core machine so three cores sat idle during CPU heavy requests. Every deploy also cut off requests that were still running. The fix needed no code change at all. They removed --reload and added --workers 4 and a graceful shutdown timeout. The same code then used the whole machine and deploys stopped dropping requests.

### 1.2 The business problem

> 💡 **The business problem**
> 
> The default Uvicorn command is tuned for a developer laptop. It binds to 127.0.0.1 and runs one process and trusts proxy headers only from the same machine. Shipping those defaults to production quietly wastes the CPU you pay for. It can also make the app unreachable from outside a container or blind to the real client IP.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A handful of Uvicorn settings decide whether your app uses the full server and survives deploys cleanly and works correctly behind a reverse proxy or load balancer. Knowing them is the first step of every deployment topic that follows.

---

## 2. Core Concepts

### 2.1 ASGI in one paragraph

ASGI (Asynchronous Server Gateway Interface) is the contract between a Python server and a Python framework. The server calls the application as an async function with three arguments. scope holds details of the connection such as the path and headers. receive and send are async functions for reading the request and writing the response. FastAPI is built on Starlette which implements this contract. That is why any ASGI server such as Uvicorn or Hypercorn or Granian can run a FastAPI app.

### 2.2 --reload for development

--reload starts a small watcher process that restarts the server every time a watched file changes. It uses the watchfiles package when it is installed (it comes with uvicorn[standard]) and falls back to simple polling otherwise. It only works when the app is passed as an import string like main:app. Uvicorn ignores --workers when --reload is on. The flag belongs on a laptop only. In production new code arrives through a fresh deployment and never through a file edit on the server.

### 2.3 --workers for production concurrency

Python executes bytecode on one core at a time per process because of the GIL. One Uvicorn process can juggle thousands of waiting async requests (the Concurrent Requests topic showed this) but it uses only one core for actual Python work. --workers N starts a parent process that spawns N server processes sharing one listening socket. Since Uvicorn 0.30 this parent also supervises its workers. It replaces any worker that dies or stops answering a health check and restarts all workers gracefully when it receives SIGHUP. If the flag is missing Uvicorn reads the WEB_CONCURRENCY environment variable and otherwise uses 1.

### 2.4 Host and port configuration

The default host is 127.0.0.1 which only accepts connections from the same machine. Inside a Docker container that means nothing outside the container can reach the app. --host 0.0.0.0 listens on every network interface and is what containers need. On a bare server with Nginx running on the same machine you can keep 127.0.0.1 on purpose so that only Nginx can reach Uvicorn.

### 2.5 Proxy headers and timeouts

Behind Nginx or a load balancer every request reaches Uvicorn from the proxy and not from the user. The proxy adds X-Forwarded-For and X-Forwarded-Proto headers with the real client IP and scheme. Uvicorn copies them into request.client and request.url only when the request comes from an address listed in --forwarded-allow-ips. The default trusts only 127.0.0.1 and ::1. That works for Nginx on the same machine but not for a load balancer on another host.

Two timeouts matter during deploys. --timeout-graceful-shutdown sets how long Uvicorn waits for running requests after SIGTERM before it closes them. --timeout-keep-alive sets how long an idle connection stays open. If it is shorter than the idle timeout of the load balancer in front then the balancer can reuse a connection Uvicorn has just closed and the user sees a 502 error.

| Flag | Default | Production use |
|---|---|---|
| --reload | Off | Never in production |
| --workers | WEB_CONCURRENCY or 1 | Start near one per CPU core then load test |
| --host | 127.0.0.1 | 0.0.0.0 inside a container |
| --proxy-headers | On | Keep on behind a proxy |
| --forwarded-allow-ips | 127.0.0.1 and ::1 | The address range of your proxy or load balancer |
| --timeout-graceful-shutdown | No limit | A fixed limit such as 20 seconds |
| --timeout-keep-alive | 5 seconds | Longer than the idle timeout of the load balancer in front |
| --limit-max-requests | No limit | Recycle workers that slowly leak memory |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow running Uvicorn correctly**
> 
> - Locally run uvicorn main:app --reload for instant restarts on every save.
> - For any deployed environment drop --reload completely.
> - Inside a container bind with --host 0.0.0.0 so traffic from outside can reach the app.
> - Set --workers from the CPU cores the machine or container really has and confirm the number with a load test.
> - Behind Nginx or a cloud load balancer set --forwarded-allow-ips to the address of that proxy so request.client.host shows the real user.
> - Set --timeout-graceful-shutdown so a deploy lets in flight requests finish before the old process exits.

![FastAPI code defining what to do Uvicorn actually listening and running it](../images/uvicorn-2/1786061566682-541381969.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The diagram contrasts the two modes. With --reload a watcher process restarts a single server process on every file change. With --workers a parent process supervises several server processes that all accept connections from one shared socket. The two modes serve different stages of a project and Uvicorn never runs both at once.

![--reload being genuinely for local development only --workers being genuinely for production concurrency](../images/uvicorn-2/1786061568290-618086311.png)

---

## 5. Examples

### 5.1 A simple example

A raw ASGI app with no framework at all. It shows exactly what Uvicorn calls for every request and what FastAPI does for you behind the scenes.

```python
async def app(scope, receive, send):
    if scope["type"] != "http":
        return
    await send({
        "type": "http.response.start",
        "status": 200,
        "headers": [(b"content-type", b"text/plain")],
    })
    await send({
        "type": "http.response.body",
        "body": f"You asked for {scope['path']}".encode(),
    })
```

Save it as raw_asgi.py and run uvicorn raw_asgi:app --port 8000. Then curl localhost:8000/orders/42 prints You asked for /orders/42. FastAPI builds routing and validation and JSON responses on top of exactly these two send calls.

### 5.2 A slightly bigger example

A FastAPI endpoint that reports the client IP and scheme it sees. Run it twice with different trusted proxy settings to see why --forwarded-allow-ips matters.

```python
from fastapi import FastAPI, Request

app = FastAPI()


@app.get("/whoami")
def whoami(request: Request):
    return {"client_ip": request.client.host, "scheme": request.url.scheme}
```

```bash
uvicorn main:app --port 8000 --forwarded-allow-ips 127.0.0.1
curl -H "X-Forwarded-For: 49.36.12.7" -H "X-Forwarded-Proto: https" localhost:8000/whoami
# {"client_ip":"49.36.12.7","scheme":"https"}

uvicorn main:app --port 8000 --forwarded-allow-ips 10.0.0.9
curl -H "X-Forwarded-For: 49.36.12.7" -H "X-Forwarded-Proto: https" localhost:8000/whoami
# {"client_ip":"127.0.0.1","scheme":"http"}
```

In the first run curl connects from 127.0.0.1 which is trusted so Uvicorn uses the forwarded values. In the second run 127.0.0.1 is not in the trusted list so the headers are ignored. That is the safe behaviour because anyone can send a fake X-Forwarded-For header.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team deployed to production with --reload still enabled and only one worker. The watcher burnt CPU on a server where files never changed and three of the four cores sat idle under load. Their rate limiter also blocked every user at once because all traffic arrived from the load balancer IP. Adding --workers 4 and setting --forwarded-allow-ips to the load balancer subnet fixed both problems without touching the application code.

---

## 6. Code Implementation

The same production settings written two ways. First as a shell command and then as a Python entry point that reads the worker count from the environment.

```python
# Local development:
# uvicorn main:app --reload

# Production:
# uvicorn main:app --host 0.0.0.0 --port 8000 --workers 4 \
#     --forwarded-allow-ips 10.0.0.0/8 --timeout-graceful-shutdown 20

import os

import uvicorn

if __name__ == "__main__":
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=8000,
        workers=int(os.getenv("WEB_CONCURRENCY", "4")),
        forwarded_allow_ips="10.0.0.0/8",
        timeout_graceful_shutdown=20,
    )
```

---

## 7. Libraries & Ecosystem

- The ASGI specification which Uvicorn and FastAPI (through Starlette) both implement.
- uvicorn[standard] which adds uvloop (a faster event loop) and httptools (a faster HTTP parser) and watchfiles (for --reload). Uvicorn picks them up automatically when they are installed.
- The fastapi CLI. fastapi dev main.py runs Uvicorn with reload on and fastapi run main.py runs it in production mode on 0.0.0.0. It is a thin wrapper over the same settings shown here.
- Hypercorn and Granian which are other ASGI servers that can run the same FastAPI app.
- Gunicorn covered in the next topic which can manage Uvicorn workers when you need its extra process management features.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Fast and lightweight. It was built for async Python apps and uses uvloop and httptools when they are installed.
- --reload makes local development quick with no manual restarts.
- --workers gives real parallelism across CPU cores and the parent process restarts workers that crash or hang.
- Production flags for proxies and timeouts and request limits are built in so a small deployment needs no extra tools.

### 8.2 Limitations

- Each worker is a separate process with its own memory. Memory use grows with the worker count and in-memory caches or counters are not shared between workers.
- Leaving --reload on in production wastes resources and silently turns off --workers.
- The right worker count depends on the workload. CPU heavy endpoints benefit from more workers while pure async I/O often needs fewer.
- Its process manager is simpler than Gunicorn. It has no hooks for running code when a worker starts or stops and fewer tuning options.

### 8.3 Alternatives to consider

Gunicorn running Uvicorn workers (next topic) adds hooks and more process tuning. When the app runs on Kubernetes or a managed container platform many teams skip in-process workers entirely. They run one Uvicorn process per container and scale by adding containers.

---

## 9. Best Practices

- Use --reload only on your own machine and never in a deployed environment.
- Start with about one worker per CPU core and adjust after a load test that matches your real traffic.
- Bind to 0.0.0.0 inside containers and to 127.0.0.1 when only a local Nginx should reach the app.
- Set --forwarded-allow-ips to your proxy address range. Never use * unless the app is unreachable except through that proxy.
- Always set --timeout-graceful-shutdown so deploys and scale-downs do not cut off running requests.

---

## 10. Real Company Usage

The official FastAPI documentation uses Uvicorn through the fastapi CLI as its default server. Its deployment guide shows the --workers option and the --proxy-headers settings covered here.

Platforms such as Render and Railway and Heroku set the PORT environment variable and many set WEB_CONCURRENCY too. Uvicorn reads WEB_CONCURRENCY directly while the port must be passed with --port $PORT in the start command.

A common production checklist item is simply to search the start command for --reload before every release. It is one of the most frequent mistakes in first deployments.

---

## 11. Hands-on Project

Run the same FastAPI app first in development mode and then in production mode. Then watch the worker supervisor in action.

```python
from fastapi import FastAPI

app = FastAPI()


@app.get("/")
def read_root():
    return {"message": "Hello, World"}
```

Save this as main.py. Run uvicorn main:app --reload and edit the message to see the server restart by itself. Stop it and run uvicorn main:app --workers 2. The log prints Started parent process followed by two Started server process lines. Find a worker PID with pgrep -P on the parent PID and kill it with kill -9. Within a second the log shows Child process died and a fresh server process starting in its place.

---

## 12. Production Tips & Debugging

- If a production deployment feels slow or busy while idle check whether --reload was left in the start command.
- If the app works inside the container but not from outside check that it binds to 0.0.0.0 and that the port is published.
- If request.client.host shows the proxy IP for every user then --forwarded-allow-ips does not include the proxy address.
- If a cloud load balancer returns random 502 errors make --timeout-keep-alive longer than the idle timeout of the load balancer (60 seconds by default on AWS ALB).
- If memory grows slowly over days use --limit-max-requests with --limit-max-requests-jitter to recycle workers at staggered times while you hunt the leak.

> **Common mistake**
> 
> Deploying with --reload still in the start command. It wastes CPU on file watching that serves no purpose and Uvicorn quietly ignores --workers so the app runs as a single process.

---

## 13. Summary

Uvicorn is the ASGI server that actually runs a FastAPI application. A few flags decide how well it behaves in production: workers and host and trusted proxies and shutdown timeouts.

- --reload fits development and --workers fits production. Uvicorn never runs both at once.
- Bind to 0.0.0.0 in containers and trust only your real proxy addresses for forwarded headers.
- The next topic covers Gunicorn and when its extra process management is still worth adding on top of Uvicorn.

