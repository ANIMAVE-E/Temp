# Uvicorn

*AI Engineer › FastAPI › Introduction* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/uvicorn

The previous topic covered ASGI the interface standard FastAPI is built on. This topic covers Uvicorn the actual ASGI server most commonly used to run a FastAPI application in practice.

Writing a FastAPI application alone is not enough. Something has to run it and listen for incoming requests on a network port. Uvicorn is that piece.

![The uvicorn command starting running your FastAPI app now ready to accept requests](../images/uvicorn/1786049535670-589200993.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer new to FastAPI wrote a complete application with several endpoints and models but was confused about how to actually start it since running the Python file directly did not do anything useful on its own. Learning that a separate ASGI server Uvicorn is what actually loads and runs a FastAPI application solved the confusion immediately one simple command later the application was live and accepting real requests.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A FastAPI application by itself is just Python code describing what should happen for each request. It needs a separate server process to actually listen on a network port and handle real incoming traffic.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Uvicorn is the ASGI server that actually runs your FastAPI application listening for real requests and passing them into your code and understanding it clearly is essential before you can run anything in FastAPI at all.

---

## 2. Core Concepts

### 2.1 What Uvicorn actually is

Uvicorn is a lightweight fast ASGI server built to run async Python web applications like FastAPI. It speaks HTTP to the outside world and the ASGI contract from the previous topic to your app. Installing `uvicorn[standard]` adds uvloop and httptools for a faster event loop and HTTP parser plus watchfiles for smarter reloading. uvloop is skipped on Windows where the standard asyncio loop is used.

### 2.2 Running a basic application

You run Uvicorn from the command line with `uvicorn main:app`. The part before the colon is the module to import so `main` means the file `main.py` in the current folder. The part after the colon is the variable holding your FastAPI instance. For a file at `app/main.py` you would write `uvicorn app.main:app` from the project root.

### 2.3 The reload flag for development

The `--reload` flag tells Uvicorn to watch your code files and restart the server whenever you save a change. It is very useful during active development. Uvicorn uses WatchFiles for this when it is installed. Reload and multiple workers do not mix. If you pass both Uvicorn runs in reload mode with a single process.

### 2.4 Workers for handling more traffic

The `--workers` flag starts several separate worker processes that share one listening socket. Each worker has its own memory so a Python variable changed in one worker is not visible in the others. Since Uvicorn 0.30 the parent process also watches the workers and starts a new one if a worker dies.

### 2.5 Uvicorn in production

In production you can run `uvicorn --workers` directly or run Uvicorn workers under Gunicorn. For Gunicorn use the separate `uvicorn-worker` package because the old `uvicorn.workers.UvicornWorker` module is deprecated. In container setups like Kubernetes teams often run one Uvicorn process per container and scale the number of containers instead. The Deployment module covers these options in depth.

| Flag | What It Does |
|---|---|
| --reload | Restarts the server automatically when code changes for development |
| --workers | Runs multiple worker processes for handling more traffic |
| --host | Sets which network address the server listens on (default 127.0.0.1 so use 0.0.0.0 inside Docker) |
| --port | Sets which port the server listens on (default 8000) |
| --env-file | Loads environment variables from a file (needs python-dotenv) |
| --log-level | Sets how much Uvicorn logs such as info or debug |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow running a FastAPI application with Uvicorn**
> 
> - Write your FastAPI application in a Python file creating an app instance.
> - Open a terminal and run uvicorn pointing it at your file and app instance.
> - Uvicorn starts listening for requests on the address and port you configured.
> - Add the reload flag during development so changes take effect automatically.

![Editing a file watched by the reload flag causing the server to restart automatically](../images/uvicorn/1786049137687-161980971.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Running Uvicorn with several workers spreads incoming requests across all of them letting your application handle more concurrent traffic than a single worker alone.

![Uvicorn started with four workers requests spread across all of them together](../images/uvicorn/1786049142151-757251002.png)

Development and production setups differ. Development typically uses the reload flag for convenience while production runs Uvicorn with multiple workers sometimes behind another tool entirely covered further in the deployment module.

![Development running uvicorn with reload production running uvicorn behind Gunicorn or with multiple workers](../images/uvicorn/1786049537708-953422865.png)

---

## 5. Examples

### 5.1 A simple example

Inside the folder that holds `main.py` run the command below. Uvicorn prints where it is listening and confirms the app finished its startup.

```bash
uvicorn main:app

# INFO:     Started server process [65945]
# INFO:     Waiting for application startup.
# INFO:     Application startup complete.
# INFO:     Uvicorn running on http://127.0.0.1:8000 (Press CTRL+C to quit)
```

### 5.2 A slightly bigger example

During development add `--reload`. Uvicorn now runs a small reloader process that watches your files. When you save `main.py` it shuts the server down and starts a fresh one with your new code.

```bash
uvicorn main:app --reload

# INFO:     Will watch for changes in these directories: ['/home/priya/shop']
# INFO:     Started reloader process [66282] using WatchFiles
# INFO:     Started server process [66285]
# ... you save main.py ...
# WARNING:  WatchFiles detected changes in 'main.py'. Reloading...
# INFO:     Shutting down
# INFO:     Started server process [66435]
# INFO:     Application startup complete.
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A company running a high traffic API starts Uvicorn with several worker processes roughly matched to the number of CPU cores on each server. One Python process can only run Python code on one core at a time so extra workers let the server use every core. The team then measures latency under load and adjusts the count rather than trusting a formula.

---

## 6. Code Implementation

A simple FastAPI application and the commands used to run it with Uvicorn. The second command uses a host of `0.0.0.0` so other machines can reach it.

```python
# main.py
from fastapi import FastAPI

app = FastAPI()

@app.get("/")
def read_root():
    return {"message": "Running with Uvicorn"}
```

```bash
# Run for development, with automatic reload on file changes.
uvicorn main:app --reload

# Run for production, with four worker processes.
uvicorn main:app --host 0.0.0.0 --port 8000 --workers 4
```

You can also start Uvicorn from Python. This is handy when you want `python main.py` to work or when you debug inside an IDE. The app must be passed as an import string like `"main:app"` for reload or workers to work.

```python
# run.py
import uvicorn

if __name__ == "__main__":
    uvicorn.run("main:app", host="127.0.0.1", port=8000, reload=True)
```

If you installed `fastapi[standard]` you also get the `fastapi` command. `fastapi dev main.py` starts Uvicorn with reload on and `fastapi run main.py` starts it in production mode on 0.0.0.0. Both are thin wrappers around Uvicorn.

---

## 7. Libraries & Ecosystem

- Hypercorn is an alternative ASGI server with HTTP/2 support.
- Gunicorn can manage Uvicorn worker processes in production through the `uvicorn-worker` package.
- fastapi-cli gives you the `fastapi dev` and `fastapi run` commands that start Uvicorn for you.
- watchfiles powers efficient reloading and python-dotenv lets Uvicorn read an `--env-file` at startup.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Uvicorn is fast and lightweight well suited for running async applications.
- The reload flag makes local development noticeably smoother and faster.
- Multiple workers let a single application handle meaningfully more concurrent traffic.

### 8.2 Limitations

- The reload flag is meant for development only and should never be used in production.
- Uvicorn restarts a dead worker but if the parent process itself stops nothing brings it back. In production run it under systemd Docker or Kubernetes so the whole server restarts after a crash or a reboot.
- Choosing the right number of workers takes some understanding of your server hardware and traffic. More workers also means more memory because each one loads its own copy of the app.

### 8.3 Alternatives to consider

Hypercorn is a reasonable alternative ASGI server. It is worth considering if a project needs HTTP/2 or HTTP/3 support or the trio async library which Uvicorn does not focus on.

---

## 9. Best Practices

- Use the reload flag only during local development never in a real production deployment.
- Configure a sensible number of workers in production generally related to your available CPU cores.
- Keep your host and port settings configurable rather than hardcoded so they can change between environments.

---

## 10. Real Company Usage

Most teams running FastAPI in production use Uvicorn either directly with workers or under Gunicorn for process management. The official FastAPI deployment docs describe both approaches.

Startups commonly begin with a single Uvicorn process and add workers as traffic grows.

Companies with strict uptime needs often run Uvicorn behind a load balancer distributing traffic across several separate server instances too.

---

## 11. Hands-on Project

Use this `main.py` and the `run.py` from section 6 to see reload and workers in action.

```python
# main.py
from fastapi import FastAPI

app = FastAPI()

@app.get("/")
def read_root():
    return {"message": "Hello from Uvicorn"}
```

```bash
# 1. Development: start with reload, then edit the message and save.
python run.py

# 2. Production style: stop it with Ctrl+C, then start two workers.
uvicorn main:app --host 127.0.0.1 --port 8000 --workers 2

# 3. In a second terminal:
curl http://127.0.0.1:8000/
```

```text
INFO:     Uvicorn running on http://127.0.0.1:8000 (Press CTRL+C to quit)
INFO:     Started parent process [65930]
INFO:     Started server process [65945]
INFO:     Waiting for application startup.
INFO:     Application startup complete.
INFO:     Started server process [65944]
INFO:     Waiting for application startup.
INFO:     Application startup complete.
INFO:     127.0.0.1:65487 - "GET / HTTP/1.1" 200 OK
```

In step 1 change the message text and save. The terminal prints a WatchFiles reload line and curl returns the new message without a manual restart. In step 2 the log shows one parent process and two server processes each running its own application startup. Your process ids will differ. Try passing both `--reload` and `--workers 2` and notice that only one server process starts because reload mode wins.

## 12. Production Tips & Debugging

- If a running application does not reflect a recent code change confirm the reload flag is enabled and that you saved the file inside the watched folder.
- If the application seems slow under real load consider whether more worker processes might actually help.
- Always double check the reload flag is removed before deploying to production.
- If the app works on your laptop but not from another machine or a Docker container check the host. The default 127.0.0.1 only accepts local connections.

> **Common mistake**
> 
> Leaving the reload flag enabled in a production deployment adding real unnecessary overhead and unintended behavior since it is meant purely for local development convenience.

---

## 13. Summary

Uvicorn is the ASGI server most commonly used to actually run a FastAPI application listening for real requests and passing them into your code.

- The reload flag is useful for development restarting automatically on code changes.
- Multiple workers let an application handle meaningfully more concurrent traffic in production.
- The next topic covers installing FastAPI and Uvicorn properly inside a virtual environment so every command in this lesson works on your machine.

