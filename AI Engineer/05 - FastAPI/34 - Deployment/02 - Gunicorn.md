# Gunicorn

*AI Engineer › FastAPI › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/gunicorn

The previous topic showed that Uvicorn can run several worker processes on its own. Gunicorn is an older and more configurable process manager from the Python world. It can run Uvicorn workers underneath it and adds timeouts and recycling rules and server hooks that a busy production service sometimes needs.

This topic explains what Gunicorn actually adds and how to configure it for a FastAPI app. It also covers when you can skip it altogether because Uvicorn workers or a container platform already do the same job.

![Gunicorn as a master process supervising Uvicorn workers with crash recovery and worker management](../images/gunicorn/1786061617856-348781610.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team ran a single Uvicorn process for their FastAPI service on a VM with no supervisor at all. One night a memory spike killed the process and the API stayed down until someone checked the next morning. They moved to Gunicorn managing four Uvicorn workers under systemd. Later the same kind of crash killed one worker. Gunicorn logged that the worker was sent SIGKILL and booted a replacement within a second while the other three workers kept serving traffic.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Worker processes die for many reasons such as out of memory kills or a native library crash or a request that blocks the event loop forever. Without something watching them a crash quietly removes serving capacity and a hung worker keeps accepting connections it will never answer.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Gunicorn acts as a master process that watches every worker. It replaces dead ones and kills hung ones and recycles workers after a set number of requests. It also restarts all workers gracefully during a deploy.

---

## 2. Core Concepts

### 2.1 The master and worker model

Gunicorn uses a pre fork model. The master process opens the listening socket and then forks the worker processes. The master never handles requests itself. It only watches the workers and reacts to signals. When a worker exits unexpectedly the master starts a new one to keep the configured count.

### 2.2 The Uvicorn worker class

Gunicorn was built for WSGI apps such as Flask and Django. To run an ASGI app like FastAPI each worker must run an event loop and speak ASGI. The standard way is the UvicornWorker class from the uvicorn-worker package: --worker-class uvicorn_worker.UvicornWorker. The older path uvicorn.workers.UvicornWorker still works but is deprecated and prints a warning. Recent Gunicorn releases also ship their own asgi worker class (--worker-class asgi) though the Uvicorn worker remains the most documented choice for FastAPI.

### 2.3 Crash recovery and hung workers

Each worker sends a heartbeat to the master. If a worker dies the master logs it and boots a replacement. If a worker stays silent for longer than timeout seconds (30 by default) the master kills it and starts a fresh one. With Uvicorn workers the heartbeat runs on the event loop so a blocking call that freezes the loop longer than timeout gets the worker restarted. graceful_timeout sets how long workers get to finish running requests during a restart or shutdown.

### 2.4 Worker count and recycling

The Gunicorn docs suggest (2 x CPU cores) + 1 workers as a starting point but that rule was written for synchronous workers. Async Uvicorn workers already handle many requests each so one worker per core is the usual starting point. max_requests restarts a worker after it has served that many requests and max_requests_jitter adds a random offset so all workers do not restart at the same moment. This contains slow memory leaks while you find the real cause.

| Setup | Crash recovery | Extra controls |
|---|---|---|
| A single Uvicorn process | None unless systemd or Docker restarts the whole process | None |
| uvicorn --workers N (0.30 or newer) | Parent replaces dead or hung workers | SIGHUP restart and request limits |
| Gunicorn with Uvicorn workers | Master replaces dead workers and kills workers silent past timeout | Python config file and server hooks and graceful timeout and request limits |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow running Gunicorn with Uvicorn workers**
> 
> - Install gunicorn and uvicorn-worker.
> - Write a gunicorn.conf.py with bind and workers and worker_class set to uvicorn_worker.UvicornWorker.
> - Add timeout and graceful_timeout and max_requests with jitter.
> - Start it with gunicorn main:app -c gunicorn.conf.py.
> - Send SIGHUP to the master during a deploy to restart every worker gracefully.

![A worker crashing and Gunicorn detecting it and automatically starting a replacement worker](../images/gunicorn/1786061619667-247957497.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The diagram shows the difference supervision makes. A single unsupervised Uvicorn process stays down after a crash. Gunicorn as a master notices the dead worker and boots a new one while the remaining workers keep serving requests. Uvicorn --workers now gives the same basic recovery while Gunicorn adds more control on top.

![A single unsupervised Uvicorn process staying down after a crash while Gunicorn restarts the crashed worker automatically](../images/gunicorn/1786061621387-110007581.png)

---

## 5. Examples

### 5.1 A simple example

The shortest command that runs a FastAPI app under Gunicorn with four Uvicorn workers.

```bash
pip install gunicorn uvicorn-worker
gunicorn main:app --workers 4 --worker-class uvicorn_worker.UvicornWorker --bind 0.0.0.0:8000
```

### 5.2 A slightly bigger example

A gunicorn.conf.py that sets worker count and timeouts and recycling and logging and adds a hook that runs in every new worker. It was run with Gunicorn 27 and uvicorn-worker 0.4.

```python
import multiprocessing

bind = "0.0.0.0:8000"
workers = multiprocessing.cpu_count()
worker_class = "uvicorn_worker.UvicornWorker"
timeout = 60
graceful_timeout = 30
keepalive = 75
max_requests = 2000
max_requests_jitter = 200
accesslog = "-"
errorlog = "-"


def post_fork(server, worker):
    server.log.info("Worker %s started", worker.pid)
```

Start it with gunicorn main:app -c gunicorn.conf.py. Each worker prints its Worker started line from the hook right after it boots.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team running FastAPI on virtual machines behind an AWS Application Load Balancer saw a few 502 errors every hour. Gunicorn's default keepalive is only 2 seconds while the load balancer keeps idle connections for 60 seconds. The balancer sometimes reused a connection the worker had already closed. Setting keepalive to 75 in gunicorn.conf.py (the Uvicorn worker passes it on as its keep-alive timeout) made the errors stop.

---

## 6. Code Implementation

The command line version and the config file version of the same setup. Keeping settings in the file means they are reviewed and versioned with the code.

```python
# Command line:
# gunicorn main:app --workers 4 --worker-class uvicorn_worker.UvicornWorker --bind 0.0.0.0:8000

# gunicorn.conf.py
import multiprocessing

bind = "0.0.0.0:8000"
workers = multiprocessing.cpu_count()
worker_class = "uvicorn_worker.UvicornWorker"
timeout = 60
graceful_timeout = 30
keepalive = 75
max_requests = 2000
max_requests_jitter = 200
forwarded_allow_ips = "127.0.0.1"
accesslog = "-"
errorlog = "-"
loglevel = "info"


def post_fork(server, worker):
    server.log.info("Worker %s started", worker.pid)
```

---

## 7. Libraries & Ecosystem

- Gunicorn which is a mature WSGI server and process manager for Unix systems. It does not run on Windows.
- uvicorn-worker which provides uvicorn_worker.UvicornWorker so Gunicorn can run ASGI apps. It replaced the deprecated uvicorn.workers module.
- systemd or Docker restart policies or Kubernetes which supervise the Gunicorn master itself one level higher.
- The fastapi CLI and plain Uvicorn --workers which cover the same basic needs with fewer moving parts.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Automatic replacement of dead workers and killing of hung workers that stop sending heartbeats.
- max_requests with jitter recycles workers to contain slow memory leaks without restarting them all at once.
- Server hooks such as post_fork and worker_exit let you run code at each stage of a worker's life.
- A Python config file keeps production settings organized and versioned with the code.

### 8.2 Limitations

- Adds one more package and one more layer between the request and your code.
- Since Uvicorn 0.30 plain uvicorn --workers already restarts dead workers so the gain is smaller than it used to be.
- Automatic restarts hide crashes. Repeated restarts still point to a real bug that needs fixing.
- Gunicorn is Unix only so Windows developers need WSL or Docker to run it locally.

### 8.3 Alternatives to consider

For a simple service plain uvicorn --workers is often enough. On Kubernetes or ECS the FastAPI documentation suggests running one Uvicorn process per container and letting the platform restart and scale containers. In that setup Gunicorn adds little.

---

## 9. Best Practices

- Use uvicorn_worker.UvicornWorker and not the deprecated uvicorn.workers path.
- Start with one worker per CPU core for async apps and adjust after a load test.
- Set timeout high enough for your slowest legitimate request but low enough to catch a frozen worker.
- Set keepalive longer than the idle timeout of any load balancer in front.
- Keep every setting in a version controlled gunicorn.conf.py instead of a long command line.

---

## 10. Real Company Usage

Gunicorn with Uvicorn workers was the setup the FastAPI documentation recommended for years and it still appears in many production guides and Docker images.

Since Uvicorn gained its own worker supervisor the FastAPI docs mainly show fastapi run --workers or one Uvicorn process per container on platforms like Kubernetes.

Many Python teams still keep Gunicorn because they already run Django or Flask apps under it and want the same tooling and the same max_requests and timeout settings across every service.

---

## 11. Hands-on Project

Run a FastAPI app under Gunicorn and watch the master replace a killed worker and restart everything on SIGHUP.

```python
from fastapi import FastAPI

app = FastAPI()


@app.get("/")
def read_root():
    return {"message": "Hello, World"}

# pip install gunicorn uvicorn-worker
# Run with:
# gunicorn main:app --workers 2 --worker-class uvicorn_worker.UvicornWorker --bind 0.0.0.0:8000
```

Start the app with the command shown and open localhost:8000. The log prints Booting worker with pid twice. Kill one worker with kill -9 and its PID. The master logs Worker was sent SIGKILL! Perhaps out of memory? and boots a new worker straight away. Now send kill -HUP to the master PID and watch it boot fresh workers before shutting down the old ones.

---

## 12. Production Tips & Debugging

- If the log shows Perhaps out of memory? check the container or VM memory limit and the memory used per worker.
- If workers are killed with a WORKER TIMEOUT message some code is blocking the event loop or a request is slower than timeout allows.
- If a DeprecationWarning about uvicorn.workers appears switch to uvicorn_worker.UvicornWorker.
- If you see random 502 errors behind a load balancer raise keepalive above the balancer idle timeout.

> **Common mistake**
> 
> Running a single Uvicorn process with no supervision at all (no Gunicorn and no --workers and no systemd or Docker restart policy). One crash leaves the service down until someone notices.

---

## 13. Summary

Gunicorn is a master process that supervises Uvicorn workers. It replaces dead workers and kills hung ones and recycles workers and restarts them gracefully during deploys.

- Use uvicorn_worker.UvicornWorker and keep settings in gunicorn.conf.py.
- Plain uvicorn --workers or one process per container is often enough today so add Gunicorn when you need its extra controls.
- The next topic covers Docker which packages the app and its server into one image that runs the same everywhere.

