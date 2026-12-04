# Health Checks

*AI Engineer › AI Agent Development › Deploying AI Agents to Production* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-health-checks

A platform running many copies of an agent needs to know which copies work. It asks each copy a simple question every few seconds. Is it alive? Can it take requests? The answers decide whether a copy is restarted or taken out of the load balancer. Getting these checks wrong is common and costly. A check that is too shallow keeps a broken copy in service. A check that is too deep restarts healthy copies whenever a shared service is slow. **Health checks** come in kinds. A liveness check asks whether the process is stuck. A readiness check asks whether it can serve right now. A startup check gives slow starting copies time to load.

![The platform asks every few seconds. Liveness asks if the process is stuck. Readiness asks if it can serve now. The platform restarts a copy or removes it from traffic. Healthy copies serve users](../images/aad-health-checks/overview.png)

*Two questions with two different responses.*

This lesson covers the kinds of checks and what each should test. It also covers thresholds and common traps for agents. A Python example then runs three copies of an agent through a slow model and a broken database with three styles of check.

---

## 1. Understanding Health Checks

These words describe how platforms judge a running service.

- **Health check:** A request the platform sends to see if a copy works.
- **Liveness check:** Tells the platform whether to restart the copy.
- **Readiness check:** Tells the load balancer whether to send traffic.
- **Startup check:** Holds other checks until the copy has finished loading.
- **Failure threshold:** How many failed checks in a row before acting.
- **Restart storm:** Many copies restarting at once because of a shared problem.

> 💡 **Think of It Like This**
> 
> Think of the parcel office at Arsikere railway junction with three counters. The supervisor walks past every few minutes. If a clerk has fainted he calls for a replacement. If a clerk is fine but his weighing scale is broken he puts up a closed sign at that counter.
> 
> He does not replace all three clerks just because the train is late.
> 
> **Checking the clerk is liveness. Checking the scale is readiness. Replacing everyone for a late train is a restart storm.**

---

## 2. A Real Story: Everyone Restarted

Arsikere is a town in Hassan district of Karnataka. It is a busy railway junction and a market for coconut.

### 2.1 The Setup

A parcel service at Arsikere ran three copies of an agent that booked parcels and answered senders. Manager Chandrashekar Gowda wanted bookings open all day. Developer Nayana Prasad wrote one health check that sent a test question to the model and returned ok if it answered.

### 2.2 What Went Wrong

One afternoon the model provider slowed down for about thirty seconds. The health check timed out on all three copies together. The platform restarted every copy and each took half a minute to start. On another day one copy lost its database connection. Its trivial check still said ok and it kept getting a third of the traffic and failing it.

The parcel desk was fully offline during the restarts. Senders got errors for an hour on the second day.

![The health check called the model. The model slowed for half a minute. The platform restarted every copy. The parcel desk was offline while all rebooted](../images/aad-health-checks/storm.png)

*A shared slowdown looked like three dead copies.*

### 2.3 Separate Checks

Nayana split the check into kinds.

> 💡 **Step by Step**
> 
> - Liveness only checked that the process could answer a simple request.
> - Readiness also checked the copy's own database connection.
> - Neither check called the model.
> - A startup check gave each copy a minute to load before other checks began.
> - The platform acted only after three failed checks in a row.
> - Model health was watched by metrics and alerts and not by restarts.

---

## 3. Kinds of Checks

Each kind of check leads to a different action.

![A startup check waits until the copy is loaded. A liveness check restarts the copy if it is stuck. A readiness check stops traffic until it is ready](../images/aad-health-checks/probes.png)

*Different checks and different actions.*

| Check | Should Test | Should Not Test |
|---|---|---|
| Startup | Prompts and config loaded | Outside services |
| Liveness | The process responds | Database or model or other shared services |
| Readiness | Its own connections and warm up | Optional services the agent can work without |

> **Golden Rule**
> 
> Never call the model or other shared services from a liveness check. A slowdown there restarts every copy at once and turns a small problem into an outage.

---

## 4. Thresholds and Timing

Checks need sensible timing to avoid false alarms.

- **Interval:** Every five to ten seconds is common.
- **Timeout:** Short such as two seconds since checks should be cheap.
- **Failure threshold:** Act after three failures in a row and not one.
- **Startup grace:** Long enough for the slowest normal start.
- **Separate port or path:** So checks are not blocked behind user traffic.

Here is how Nayana wrote the two endpoints in FastAPI. SQLite stands in for the real database so the file runs on its own. The `TestClient` block at the end calls both endpoints and then breaks the database connection to show readiness failing while liveness stays green. It needs the `fastapi` and `httpx` packages.

```python
import sqlite3
from contextlib import asynccontextmanager

from fastapi import FastAPI, Response
from fastapi.testclient import TestClient


@asynccontextmanager
async def lifespan(app: FastAPI):
    app.state.db = sqlite3.connect(":memory:", check_same_thread=False)
    yield
    app.state.db.close()


app = FastAPI(lifespan=lifespan)


@app.get("/livez")
def livez():
    return {"status": "alive"}


@app.get("/readyz")
def readyz(response: Response):
    try:
        app.state.db.execute("SELECT 1")
    except sqlite3.Error:
        response.status_code = 503
        return {"status": "not ready", "reason": "database"}
    return {"status": "ready"}


if __name__ == "__main__":
    with TestClient(app) as client:
        for path in ("/livez", "/readyz"):
            r = client.get(path)
            print(path, r.status_code, r.json())
        app.state.db.close()
        print("database connection lost")
        for path in ("/livez", "/readyz"):
            r = client.get(path)
            print(path, r.status_code, r.json())
```

```text
/livez 200 {'status': 'alive'}
/readyz 200 {'status': 'ready'}
database connection lost
/livez 200 {'status': 'alive'}
/readyz 503 {'status': 'not ready', 'reason': 'database'}
```

Neither endpoint calls the model. Liveness only proves the process can answer. Readiness runs one cheap query on the copy's own connection and returns 503 so the load balancer stops sending traffic. On Kubernetes the three checks are probes on the container. The startup probe below allows twelve tries five seconds apart which gives each copy a minute to load.

```yaml
containers:
  - name: parcel-agent
    image: parcel-agent:2.3.0
    ports:
      - containerPort: 8000
    startupProbe:
      httpGet:
        path: /livez
        port: 8000
      periodSeconds: 5
      failureThreshold: 12
    livenessProbe:
      httpGet:
        path: /livez
        port: 8000
      periodSeconds: 10
      timeoutSeconds: 2
      failureThreshold: 3
    readinessProbe:
      httpGet:
        path: /readyz
        port: 8000
      periodSeconds: 5
      timeoutSeconds: 2
      failureThreshold: 3
```

---

## 5. Agent Specific Traps

Agents add a few traps of their own.

- **Model calls in checks:** Costly and tied to a shared service.
- **Busy workers:** A worker in a long run should still answer liveness.
- **Warm up:** Loading embeddings or tools belongs in startup and not in readiness forever.
- **Degraded mode:** If the agent can serve cached answers it should stay ready.

---

## 6. Health Checks in Python

This example runs three copies of the parcel agent for ninety seconds with six requests each second. The model is slow from second 20 to 50. Copy two loses its database from second 10 to 70. Three check styles are compared. One calls the model in liveness. One is trivial. One uses a shallow liveness check and a readiness check on the database.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Restarts take thirty seconds and the platform acts after three failed checks.

```python
MODEL_SLOW = range(20, 50)
DB_BROKEN = {"agent-2": range(10, 70)}
RESTART_SECONDS = 30
FAILS_TO_ACT = 3
SECONDS = 90


class Instance:
    def __init__(self, name):
        self.name = name
        self.down_until = -1
        self.fails = 0
        self.restarts = 0

    def running(self, t):
        return t >= self.down_until

    def db_ok(self, t):
        return t not in DB_BROKEN.get(self.name, ())


def model_ok(t):
    return t not in MODEL_SLOW


def check_ok(style, inst, t):
    if style == "model in liveness":
        return model_ok(t)
    return True


def ready(style, inst, t):
    if style == "liveness plus readiness":
        return inst.db_ok(t)
    return True


def serve(inst, t):
    return inst.db_ok(t)


def simulate(style):
    fleet = [Instance(f"agent-{i}") for i in (1, 2, 3)]
    failed = served = 0
    for t in range(SECONDS):
        for inst in fleet:
            if not inst.running(t):
                continue
            if check_ok(style, inst, t):
                inst.fails = 0
            else:
                inst.fails += 1
                if inst.fails >= FAILS_TO_ACT:
                    inst.down_until = t + RESTART_SECONDS
                    inst.restarts += 1
                    inst.fails = 0
        pool = [i for i in fleet if i.running(t) and ready(style, i, t)]
        for r in range(6):
            if not pool:
                failed += 1
                continue
            inst = pool[(t * 6 + r) % len(pool)]
            if serve(inst, t):
                served += 1
            else:
                failed += 1
    return served, failed, sum(i.restarts for i in fleet)


def main():
    print("Model slow from 20 s to 50 s. agent-2 loses its database from 10 s to 70 s.")
    print(f"{'check style':<26}{'served':>8}{'failed':>8}{'restarts':>10}")
    for style in ("model in liveness", "trivial", "liveness plus readiness"):
        served, failed, restarts = simulate(style)
        print(f"{style:<26}{served:>8}{failed:>8}{restarts:>10}")


main()
```

### 6.2 What You Will See

Save the file as health_checks.py and run `python health_checks.py`.

```text
Model slow from 20 s to 50 s. agent-2 loses its database from 10 s to 70 s.
check style                 served  failed  restarts
model in liveness              300     240         3
trivial                        420     120         0
liveness plus readiness        540       0         0
```

### 6.3 How the Code Works

1. **Instance.** One copy with its restart time and failure count.
2. **check_ok.** The liveness result for each style.
3. **ready.** The readiness result which only one style checks.
4. **serve.** A request fails if the chosen copy has no database.
5. **simulate.** Runs checks and restarts and spreads requests across ready copies.

Look at the first style. The slow model failed every liveness check so all three copies restarted together and 240 requests failed. The trivial check never restarted anything yet copy two kept failing its share of requests. With readiness on the database copy two was taken out of traffic and every request was served.

### 6.4 Try These Changes Yourself

1. Set the failure threshold to one and count restarts.
2. Break the database on all three copies and see what readiness does.
3. Add a startup check that keeps a copy out of traffic for its first ten seconds.

---

## 7. Common Mistakes

These mistakes make health checks cause outages.

### 7.1 Mistakes Teams Make

- Calling the model from a health check.
- One check used for both liveness and readiness.
- Checks so trivial they pass when the copy cannot serve.
- Acting on a single failed check.
- No startup grace for slow loading copies.
- Readiness that fails on optional services.

> **Golden Rule**
> 
> Use readiness to stop traffic and liveness to restart. Mixing them means restarting copies that only needed a short rest from traffic.

---

## 8. Interview Questions

These questions check whether you understand health checks.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does liveness decide? | Whether to restart a copy. |
| What does readiness decide? | Whether to send it traffic. |
| Why not call the model in liveness? | A model slowdown would restart every copy. |
| What is a restart storm? | Many copies restarting together from a shared problem. |
| Why wait for three failures? | To avoid acting on a single blip. |
| What is a startup check for? | Giving slow starting copies time to load. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Keep liveness shallow.
- Check own connections in readiness.
- Never call the model in checks.
- Act after several failures.
- Give startup enough grace.

### 9.2 What Comes Next

Ready copies share traffic through a load balancer. The next lesson **Load Balancing** covers how requests are spread across them.

