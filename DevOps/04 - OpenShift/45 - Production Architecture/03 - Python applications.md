# Python applications

*OpenShift › Production Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-python-applications

Anvi worked on the routing team of a logistics startup in Hyderabad. Their FastAPI service predicted delivery times for about 2.5 lakh parcels a day, using a 700 MB scikit learn model loaded with joblib. When the company moved to OpenShift, Anvi copied the old start command into a Dockerfile, set a 2 GiB memory limit because that felt generous, and shipped it.

At 7 PM on the first weekday, when evening orders peaked, the pods restarted 14 times in one hour. Delivery agents saw "ETA unavailable" on about 9% of parcels. Worse, when Anvi ran `oc logs` to debug, the debug lines the app printed were missing for minutes at a time. The service had run for a year on a VM without trouble. It needed three small changes to run well on OpenShift, and this lesson walks through all of them.

![Map of this topic. In the centre is Python applications. Around it are six parts: pick the server, Gunicorn or Uvicorn. S2I or Dockerfile, using ubi9/python-312. Logs and users, unbuffered output and a random UID. Workers and memory, where model copies add up. Probes and settings, covering startup probes, proxy headers and migrations. And interview questions, what they really ask.](../images/openshift-python-applications/1796022787524-193817038.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Running Python on OpenShift Means

> 💡 **In one line**
> 
> Running a Python app on OpenShift means building it on a Python image such as ubi9/python-312, serving it with a production server like Gunicorn or Uvicorn on port 8080, and sizing workers, memory and probes so the pod survives a random user ID, rolling updates and real traffic.

Django, Flask and FastAPI all run on OpenShift the same way they run anywhere else. What changes is the environment around them. The pod runs as a random UID, logs must go to stdout, the router sits in front and adds `X-Forwarded` headers, and the platform kills any container that goes past its memory limit.

Red Hat ships free Python images on UBI, such as `registry.access.redhat.com/ubi9/python-312`. They contain a virtual environment at `/opt/app-root`, put your code in `/opt/app-root/src`, run as user 1001 and expose port 8080.

---

## 2. Pick the Right Server First

The development server that comes with your framework is single process and not built for production. Pick the server that matches the type of app.

| Framework | Interface | Production server | Example command |
|---|---|---|---|
| Django | WSGI (ASGI optional) | Gunicorn | gunicorn myproject.wsgi |
| Flask | WSGI | Gunicorn | gunicorn app:app |
| FastAPI | ASGI | Uvicorn | uvicorn app.main:app --workers 2 |
| Django with channels or async views | ASGI | Uvicorn or Daphne | uvicorn myproject.asgi:application |
| Any framework, dev only | Built in | Do not use in production | flask run, manage.py runserver |

Both Gunicorn and Uvicorn can run several worker processes. Each worker is a full copy of your app in memory, and that detail caused Anvi's restarts.

---

## 3. Building With S2I

The `openshift` namespace has a `python` ImageStream with tags such as `3.12-ubi9`. The S2I assemble step installs `requirements.txt` into the virtual environment.

```bash
oc new-project routing
oc new-app python:3.12-ubi9~https://github.com/example/eta-api.git --name=eta-api \
  -e APP_MODULE=app.wsgi:application -e WEB_CONCURRENCY=2
oc set env buildconfig/eta-api PIP_INDEX_URL=https://nexus.internal.example.com/repository/pypi/simple
oc start-build eta-api --follow
```

*Build with the Python 3.12 builder, set the app module and worker count, and install packages from an internal mirror.*

At run time the S2I image decides how to start your app by checking a few things in order.

![Decision flow of the S2I Python run step, top to bottom. First check: does the APP_SCRIPT file exist, app.sh by default. If yes, it runs your script, highlighted in yellow. If no, it checks whether gunicorn is installed. If yes, it runs gunicorn with APP_MODULE or a detected wsgi module, shown in black. If no, it checks for a Django manage.py. If yes, it runs the Django development server, shown in grey, to avoid in production. If no, it runs python app.py, set by APP_FILE.](../images/openshift-python-applications/1796022788348-938704274.png)

*How the S2I Python image picks a start command. Add gunicorn to requirements.txt so it never falls back to a dev server.*

- **APP_MODULE:** the WSGI callable for Gunicorn, such as `app.wsgi:application`.
- **WEB_CONCURRENCY:** the number of Gunicorn workers. Set it explicitly instead of trusting a CPU based default.
- **APP_CONFIG:** path to a Gunicorn config file in the repo.
- **PIP_INDEX_URL:** where pip downloads packages from, useful when the cluster cannot reach PyPI.
- **DISABLE_MIGRATE and DISABLE_COLLECTSTATIC:** stop the image running Django migrations and collectstatic automatically.

---

## 4. A Production Dockerfile

Anvi's FastAPI service needed Uvicorn, so a Dockerfile gave clearer control over the start command.

```dockerfile
FROM registry.access.redhat.com/ubi9/python-312:1
WORKDIR /opt/app-root/src
ENV PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1 PIP_NO_CACHE_DIR=1
COPY --chown=1001:0 requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt
COPY --chown=1001:0 app ./app
COPY --chown=1001:0 models ./models
EXPOSE 8080
USER 1001
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8080", "--workers", "2", "--proxy-headers", "--forwarded-allow-ips", "*"]
```

*Dependencies first so the pip layer is cached, then the code and model. Files belong to group 0.*

- **PYTHONUNBUFFERED=1:** sends print and log output straight to stdout instead of holding it in a buffer.
- **PYTHONDONTWRITEBYTECODE=1:** stops Python trying to write `.pyc` files into folders the random UID may not own.
- **--proxy-headers with --forwarded-allow-ips:** makes Uvicorn trust the X-Forwarded-For and X-Forwarded-Proto headers from the OpenShift router, so redirects use https and logs show real client IPs.

For a Django or Flask app on Gunicorn, keep the settings in a `gunicorn.conf.py` file. Gunicorn reads it automatically from the working directory.

```python
import os

bind = "0.0.0.0:8080"
workers = int(os.environ.get("WEB_CONCURRENCY", "2"))
threads = int(os.environ.get("GUNICORN_THREADS", "2"))
timeout = 60
graceful_timeout = 25
keepalive = 5
accesslog = "-"
errorlog = "-"
worker_tmp_dir = "/dev/shm"
max_requests = 1000
max_requests_jitter = 100
```

*gunicorn.conf.py: logs to stdout, a graceful timeout under the 30 second grace period and worker recycling.*

`worker_tmp_dir = "/dev/shm"` keeps the worker heartbeat files in memory, which avoids slow or read only disks. `max_requests` restarts each worker after about 1,000 requests, a simple guard against slow memory leaks.

---

## 5. Logs, Users and Files

When Python writes to a pipe instead of a terminal, it buffers output. In a container that means `print()` lines can sit in memory and appear late or never if the process crashes. That was the missing log problem Anvi hit. `PYTHONUNBUFFERED=1` fixes it, and the `logging` module with a stream handler is better still.

```bash
oc exec deployment/eta-api -- id
oc exec deployment/eta-api -- python -c 'import sys; print(sys.version)'
```

*Check the user the pod runs as and the Python version inside it.*

On an OpenShift 4.18 cluster the output looks like this; your UID will differ.

```plaintext
uid=1000720000(1000720000) gid=0(root) groups=0(root),1000720000
3.12.9 (main, Feb 14 2026, 00:00:00) [GCC 11.5.0 20240719 (Red Hat 11.5.0-5)]
```

The `restricted-v2` SCC ignores the image user and picks a UID from the project range, always in group 0. Anything your app writes must go to `/tmp`, an `emptyDir` volume or a folder made group writable at build time. Uploaded files belong on a PersistentVolumeClaim or in object storage, never in the image.

---

## 6. Workers, Memory and Probes

Anvi's old command started 4 Uvicorn workers. Each worker loaded the 700 MB model plus about 200 MB for Python and libraries, so the pod needed around 3.6 GB at peak inside a 2 GiB limit. The kernel killed it every time traffic rose.

![Request path and memory, top to bottom. The Route and Service send traffic from the router to eta-api on port 8080. It reaches the Uvicorn parent process that manages workers, highlighted in yellow. The parent starts worker 1 and worker 2, each with its own model copy. Both feed into the pod total, about 1.8 GB of a 2.5 GiB limit, shown in black.](../images/openshift-python-applications/1796022789126-775480750.png)

*Every worker holds its own copy of the app and the model, so memory grows with the worker count.*

The fix was 2 workers per pod, a 2.5 GiB limit and more pods instead of more workers. The model also takes about 40 seconds to load, so a `startupProbe` gives it time before the liveness probe starts counting.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: eta-api
  labels:
    app: eta-api
spec:
  replicas: 4
  selector:
    matchLabels:
      app: eta-api
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxUnavailable: 0
      maxSurge: 1
  template:
    metadata:
      labels:
        app: eta-api
    spec:
      containers:
        - name: eta-api
          image: image-registry.openshift-image-registry.svc:5000/routing/eta-api:2.3.0
          ports:
            - name: http
              containerPort: 8080
          env:
            - name: MODEL_PATH
              value: /opt/app-root/src/models/eta.joblib
            - name: DATABASE_URL
              valueFrom:
                secretKeyRef:
                  name: eta-api-secrets
                  key: DATABASE_URL
          resources:
            requests:
              cpu: 500m
              memory: 2Gi
            limits:
              memory: 2560Mi
          startupProbe:
            httpGet:
              path: /healthz
              port: http
            periodSeconds: 5
            failureThreshold: 24
          readinessProbe:
            httpGet:
              path: /ready
              port: http
            periodSeconds: 10
          livenessProbe:
            httpGet:
              path: /healthz
              port: http
            periodSeconds: 15
            failureThreshold: 3
          volumeMounts:
            - name: tmp
              mountPath: /tmp
      volumes:
        - name: tmp
          emptyDir: {}
```

*deployment.yaml: 2 workers per pod, a startup probe that allows up to 2 minutes, and a writable /tmp.*

The app loads the model in FastAPI's lifespan handler. Uvicorn does not accept connections until that finishes, so the startup probe simply fails until the model is ready.

```python
import os
from contextlib import asynccontextmanager

import joblib
from fastapi import FastAPI

state = {}


@asynccontextmanager
async def lifespan(app: FastAPI):
    state["model"] = joblib.load(os.environ["MODEL_PATH"])
    print("model loaded", flush=True)
    yield
    state.clear()


app = FastAPI(lifespan=lifespan)


@app.get("/healthz")
def healthz():
    return {"status": "ok"}


@app.get("/ready")
def ready():
    return {"status": "ready", "model": "model" in state}
```

*app/main.py: load the model once per worker at startup and expose two health endpoints.*

---

## 7. Framework Settings That Trip People Up

| Setting | Problem on OpenShift | Fix |
|---|---|---|
| Django ALLOWED_HOSTS | 400 Bad Request on the Route hostname | Read it from an env var with the Route host |
| Django CSRF_TRUSTED_ORIGINS | 403 on forms behind HTTPS | Add https://your-route-host |
| Django migrations on every start | Several pods race on the same migration | Run them once in a Job or pre deploy step |
| Flask or FastAPI behind the router | Redirects go to http and break | Trust proxy headers: ProxyFix or --proxy-headers |
| Secrets in settings.py | Leaked in Git and the image | Use a Secret and read it from os.environ |

> 💡 **The real cause**
> 
> Anvi's code was never the problem. The service failed because 4 workers each held a 700 MB model inside a 2 GiB limit, and because buffered output hid the logs. Both are environment facts, and both took one line each to fix.

---

## 8. Anvi's Service, Replayed Properly

1. **Set PYTHONUNBUFFERED=1** and switch prints to the logging module, so every line reaches `oc logs` at once.
2. **Measure one worker**: about 900 MB with the model loaded.
3. **Pick workers per pod**: 2 workers, so about 1.8 GB, with a 2.5 GiB limit for headroom.
4. **Add a startupProbe** that allows 2 minutes for the model to load.
5. **Scale with pods**: `oc autoscale deployment/eta-api --min=4 --max=12 --cpu-percent=65`.
6. **Watch real usage** with `oc adm top pods` during the evening peak.

```bash
oc apply -f deployment.yaml
oc rollout status deployment/eta-api
oc adm top pods -l app=eta-api
```

*Apply the new Deployment, wait for it and check CPU and memory at peak.*

Example output at 7 PM on the next weekday; your numbers will differ.

```plaintext
deployment.apps/eta-api configured
deployment "eta-api" successfully rolled out
NAME                       CPU(cores)   MEMORY(bytes)
eta-api-6d9c7b8f4d-2kqzt   412m         1843Mi
eta-api-6d9c7b8f4d-8wtnx   398m         1838Mi
eta-api-6d9c7b8f4d-jx4pl   455m         1851Mi
eta-api-6d9c7b8f4d-r7m2d   430m         1846Mi
eta-api-6d9c7b8f4d-vb9hs   389m         1840Mi
```

The autoscaler added a fifth pod at peak, memory stayed near 1.8 GiB per pod, and restarts dropped from 14 an hour to zero. "ETA unavailable" fell from 9% of parcels to under 0.1%, and those were real timeouts from a slow mapping API that now showed up clearly in the logs.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: more workers per pod means more memory per pod; scaling pods is usually cleaner.
- Reality: the framework dev server is for laptops; production needs Gunicorn or Uvicorn.
- Reality: Python buffers stdout in containers unless you turn it off.
- Reality: migrations should run once per release, not once per pod start.

**❌ Cons**

- Myth: more workers always means more throughput.
- Myth: flask run or runserver is fine if traffic is low.
- Myth: print statements always show up in oc logs right away.
- Myth: running migrate in the container entrypoint is the simple safe choice.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Listening on 127.0.0.1:8000 | Service gets connection refused | Bind 0.0.0.0:8080 |
| Worker count copied from a big VM | OOMKilled at peak | Measure one worker, then size workers and limit together |
| No startupProbe for slow boots | Liveness kills the pod while the model loads | Add a startupProbe with enough failureThreshold |
| Writing files into the app folder | Permission denied under a random UID | Use /tmp, an emptyDir or a PVC |
| Gunicorn graceful_timeout above the grace period | Workers get SIGKILL mid request | Keep graceful_timeout under terminationGracePeriodSeconds |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you run Django in production on OpenShift? | Gunicorn, port 8080, settings from env and Secrets, migrations in a Job |
| Gunicorn or Uvicorn? | WSGI apps on Gunicorn, ASGI apps like FastAPI on Uvicorn |
| Why are my logs missing or late? | stdout buffering, PYTHONUNBUFFERED, logging to stdout |
| How do you size workers? | Memory per worker times workers under the limit, scale pods for more |
| Pod restarts while loading an ML model. Why? | Liveness fires too early; add a startupProbe |

#### A weak answer and a strong one

> I would use the Python S2I image, push the code and increase workers if it gets slow.

> I build on ubi9/python-312 and run Uvicorn or Gunicorn on 0.0.0.0:8080 with PYTHONUNBUFFERED set. I measure one worker's memory, then pick workers so the total stays under the limit, and scale pods with an HPA. Slow model loads get a startupProbe. In one service that took restarts from 14 an hour to zero.

The strong answer shows the candidate knows each worker is a copy of the app and sizes memory from a measurement, not a guess.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local on your laptop.

- **Build with S2I:** run `oc new-app python:3.12-ubi9~https://github.com/sclorg/django-ex.git --name=hello` and read which start command the build log and pod log show.
- **See buffering:** deploy a script that prints a line every second without flush, watch `oc logs -f`, then set `PYTHONUNBUFFERED=1` with `oc set env` and compare.
- **Measure workers:** change `WEB_CONCURRENCY` from 1 to 4 and watch memory with `oc adm top pods`.

---

## 12. Key Takeaways

- Serve WSGI apps with Gunicorn and ASGI apps with Uvicorn on 0.0.0.0:8080, never the framework dev server.
- Set PYTHONUNBUFFERED=1 so logs reach oc logs immediately, and write files only to /tmp, an emptyDir or a PVC.
- Every worker is a full copy of the app, so size workers and memory limits together and scale with pods.
- Use a startupProbe for slow boots and run Django migrations once per release in a Job.
- Trust the router's X-Forwarded headers so redirects and client IPs are correct.
- Next up is **React frontend + OpenShift backend**, which shows how to serve a React build and connect it to APIs like these on the same cluster.
