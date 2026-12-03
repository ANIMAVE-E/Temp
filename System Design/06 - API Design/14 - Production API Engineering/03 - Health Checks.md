# Health Checks

*API Design › Production API Engineering*

Source: https://algorithmxlr8.io/api-design/health-checks

A platform cannot guess if your API is healthy. It asks a small endpoint every few seconds and acts on the answer.

![Startup asks if booting is done. Liveness asks if the process is alive and failure means restart. Readiness asks if it can serve traffic and failure removes it from the pool](../images/health-checks/glance.png)

*Three probes ask three different questions.*

This lesson covers liveness and readiness and startup probes. It also covers what each one should check and a good response shape and graceful shutdown.

---

## 1. Understanding the Words

Three probes and one signal matter here.

- **Liveness:** Is the process alive or stuck? If not the platform restarts it.
- **Readiness:** Can it serve traffic right now? If not the load balancer skips it.
- **Startup probe:** Gives a slow booting app time before liveness starts judging it.
- **SIGTERM:** The polite signal a platform sends before it stops a container.

> 💡 **Think of It Like This**
> 
> A xerox shop near a college has an owner and one machine. If the owner has fainted the neighbours call for help. If the owner is fine but the toner is empty he tells students to go to the next shop. At closing time he flips the board to Closed and finishes the copies already in his hand before locking up.
> 
> **The fainted owner is a failed liveness check and help is a restart. Empty toner is a failed readiness check. Flipping the board while finishing pending copies is graceful shutdown.**

---

## 2. What Each Probe Should Check

Kubernetes runs these probes against your pod. A cloud load balancer runs its own health check on a path like /readyz and keeps only passing targets.

| Endpoint | Checks | Never checks |
|---|---|---|
| /livez | The event loop answers at all | Database or cache or other services |
| /readyz | Database and cache reachable with a 500 ms timeout | Slow full queries or third party APIs |
| Startup | Migrations or warm up are done | Anything after boot |

```plaintext
livenessProbe:
  httpGet: { path: /livez, port: 8080 }
  periodSeconds: 10
  failureThreshold: 3
readinessProbe:
  httpGet: { path: /readyz, port: 8080 }
  periodSeconds: 5
  timeoutSeconds: 1
```

Liveness must stay dumb. If it pings the database then one short database blip fails liveness on every pod together.

![A 20 second database failover makes liveness fail so every pod restarts together. With the check in readiness pods leave the pool and return](../images/health-checks/cascade.png)

*Same blip with two very different outcomes.*

> **Golden Rule**
> 
> **Golden Rule:** Liveness checks only the process. Dependencies belong in readiness.

---

## 3. The Response Shape

Return 200 when ready and 503 when not. Add one status per dependency so a human can see what broke.

```json
{ "status": "not ready", "checks": { "db": "down", "cache": "ok" } }
```

- **Keep it cheap**
- **Keep it safe**

For API monitoring an outside uptime checker hits the same endpoint and alerts you when it fails.

---

## 4. Graceful Shutdown

A deploy sends SIGTERM to old pods. Killing them at once drops requests that are still running.

![SIGTERM arrives and readiness returns 503. The load balancer stops new requests and the server finishes running ones then closes and exits](../images/health-checks/shutdown.png)

*Fail readiness first and exit last.*

---

## 5. A Real Story: The Morning Restart Storm

A tea garden wage app in Karimganj pays 9,000 workers every Saturday.

> 💡 **Step by Step**
> 
> - Founder Ranjeeta Hembrom saw the app go down for 3 minutes during a routine database failover.
> - Developer Anupriya Kujur found that /livez ran a database query so all 6 pods restarted together.
> - She moved the query to /readyz with a 500 ms timeout and the next failover caused zero errors.

---

## 6. Health Checks in Code

The demo serves /livez and /readyz with a fake database flag. It calls a SIGTERM handler as a plain function while one order is still running.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const state = { dbUp: true, shuttingDown: false, inFlight: 0 };
const wait = (ms) => new Promise((r) => setTimeout(r, ms));

const server = http.createServer(async (req, res) => {
  const send = (status, body) => {
    res.writeHead(status, { "content-type": "application/json" });
    res.end(JSON.stringify(body));
  };
  if (req.url === "/livez") return send(200, { status: "alive" });
  if (req.url === "/readyz") {
    const checks = { db: state.dbUp ? "ok" : "down", shutdown: state.shuttingDown ? "draining" : "no" };
    const ready = state.dbUp && !state.shuttingDown;
    return send(ready ? 200 : 503, { status: ready ? "ready" : "not ready", checks });
  }
  if (req.url === "/slow-order") {
    state.inFlight++;
    await wait(100);
    console.log("order finished while draining");
    state.inFlight--;
    return send(200, { order: "placed" });
  }
  send(404, { error: "not found" });
});

const onSigterm = async () => {
  state.shuttingDown = true;
  console.log("SIGTERM: readiness now fails, in flight =", state.inFlight);
  while (state.inFlight > 0) await wait(10);
  console.log("drained, in flight =", state.inFlight);
  await new Promise((r) => server.close(r));
  console.log("server closed, exit 0");
};

server.listen(0, async () => {
  const base = `http://localhost:${server.address().port}`;
  const hit = async (path) => {
    const r = await fetch(base + path);
    console.log(`GET ${path.padEnd(11)} ${r.status} ${await r.text()}`);
  };
  await hit("/livez");
  await hit("/readyz");
  state.dbUp = false;
  console.log("-- database goes down --");
  await hit("/livez");
  await hit("/readyz");
  state.dbUp = true;
  console.log("-- database back, SIGTERM arrives during an order --");
  const order = fetch(base + "/slow-order");
  await wait(20);
  const shutdown = onSigterm();
  await hit("/readyz");
  await shutdown;
  const r = await order;
  console.log("client got", r.status, await r.text());
});
```

Save the file as health_checks.mjs and run `node health_checks.mjs` in a terminal.

```plaintext
GET /livez      200 {"status":"alive"}
GET /readyz     200 {"status":"ready","checks":{"db":"ok","shutdown":"no"}}
-- database goes down --
GET /livez      200 {"status":"alive"}
GET /readyz     503 {"status":"not ready","checks":{"db":"down","shutdown":"no"}}
-- database back, SIGTERM arrives during an order --
SIGTERM: readiness now fails, in flight = 1
GET /readyz     503 {"status":"not ready","checks":{"db":"ok","shutdown":"draining"}}
order finished while draining
drained, in flight = 0
server closed, exit 0
client got 200 {"order":"placed"}
```

Here is what each part does.

1. **/livez** always answers 200 because a running process is all it proves.
2. **/readyz** reads the database flag and the shutdown flag and returns 200 or 503 with per check status.
3. **/slow-order** counts itself in `inFlight` while it works for 100 ms.
4. **onSigterm** marks the server as draining and waits until nothing is in flight before closing.

Notice liveness stays green while the database is down. Notice the order still completes after readiness turned red.

Try these changes yourself.

1. Add a cache flag and show it in the checks object.
2. Give the drain loop a 5 second cap and exit anyway after it.
3. Make /livez check the database and see why that is wrong.

---

## 7. Interview Questions

These come up in backend and platform rounds.

| Question | Short Answer |
|---|---|
| Liveness or readiness for a database check? | Readiness. In liveness a database blip restarts every pod together. |
| What should a health endpoint return? | 200 or 503 with a status per dependency and no secrets. |
| How do you shut down without dropping requests? | On SIGTERM fail readiness and drain running requests and then exit. |

---

## 8. Quick Revision

Here is the lesson in five lines.

- Liveness failure means restart and readiness failure means no traffic.
- Startup probes protect slow boots from early liveness kills.
- Readiness checks the database and cache with short timeouts.
- Return 200 or 503 with per dependency status and keep it cheap and unauthenticated.
- On SIGTERM fail readiness then drain then exit.

The next lesson **Metrics and Observability** shows how to measure what your API does between those health checks.
