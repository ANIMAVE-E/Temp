# API Logging

*API Design › Production API Engineering*

Source: https://algorithmxlr8.io/api-design/api-logging

A user says checkout failed at 9 PM. Without good logs you can only guess what happened.

![Middleware reads or creates a request id and every call carries it. One masked JSON line per request goes to a central store and the id returns to the client](../images/api-logging/glance.png)

*One id follows the request from start to finish.*

This lesson covers structured logs and the access log line. It also covers log levels and request ids and redaction and debugging a failure from the logs.

---

## 1. Understanding the Words

Four terms carry this topic.

- **Structured log:** A log line written as JSON with named fields.
- **Access log:** One line per request with its outcome and timing.
- **Request id:** A unique value that tags every line of one request. Also called a correlation id.
- **Redaction:** Hiding secrets and personal data before a line is written.

> 💡 **Think of It Like This**
> 
> A dhobi in Mandvi writes a small ink mark on the collar of every shirt he collects. The shirt passes through washing and drying and ironing. When a customer says one shirt came back torn he reads the mark and asks each worker about it. He never writes the house key number on the cloth.
> 
> **The ink mark is the request id. Each worker is a service that sees it. Asking about one mark is filtering logs by that id. Leaving the key number off is redacting secrets.**

---

## 2. Structured Logs and the Access Line

Machines search logs far more often than people read them.

![A plain text line needs fragile regex and has no id to join lines. A JSON line can be filtered on any field and its requestId ties lines together](../images/api-logging/format.png)

*JSON lines turn logs into searchable data.*

Write exactly one access line when each request ends.

```json
{"level":"error","requestId":"req_0002","method":"GET","route":"/orders/42","status":500,"durationMs":37,"userId":"u_17"}
```

| Level | What goes in it |
|---|---|
| error | Failed requests and 5xx responses that need action. |
| warn | Client errors and retries and slow calls worth a look. |
| info | The access line and key business events like order placed. |
| debug | Detailed values for local work. Off in production by default. |

---

## 3. Request Ids and Safe Logging

Read X-Request-Id from the incoming request or create one if it is missing. Pass it to every downstream call and return it in the response header and in error bodies. The next topic extends this idea across many services.

> **Golden Rule**
> 
> Never log passwords or tokens or full card numbers. Mask emails and phone numbers before the line is written.

- **Sampling**
- **Central storage**

---

## 4. A Real Story: The Torn Order

A wooden dhow model shop in Mandvi sells online across India.

> 💡 **Step by Step**
> 
> - Founder Rukhsana Khatri got an angry mail about a failed order of ₹4,800.
> - Developer Viren Gohil asked for the requestId shown on the error screen.
> - One filter in Loki showed the payment call timing out after 3 seconds.
> - The logs held only masked card digits so the search was safe to share.

---

## 5. Logging and Searching in Code

The demo logs three requests with a fixed duration. Then it filters the logs by the id from an error.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const logs = [];
let counter = 0;
const nextId = () => `req_${String(++counter).padStart(4, "0")}`;

const redact = (obj) => {
  const out = {};
  for (const [k, v] of Object.entries(obj)) {
    if (["authorization", "cookie"].includes(k.toLowerCase())) out[k] = "[REDACTED]";
    else if (k === "password") out[k] = "***";
    else if (k === "email") out[k] = v.replace(/^(.).*@/, "$1***@");
    else out[k] = v;
  }
  return out;
};

const routes = {
  "POST /login": (req, body) => ({ status: 200, data: { ok: true } }),
  "GET /orders/42": () => ({ status: 500, data: { error: "Order service failed" } }),
  "GET /health": () => ({ status: 200, data: { ok: true } }),
};

const server = http.createServer((req, res) => {
  let raw = "";
  req.on("data", (c) => (raw += c));
  req.on("end", () => {
    const requestId = req.headers["x-request-id"] || nextId();
    const body = raw ? JSON.parse(raw) : {};
    const route = routes[`${req.method} ${req.url}`];
    const { status, data } = route(req, body);
    if (status >= 500) data.requestId = requestId;
    res.setHeader("X-Request-Id", requestId);
    res.writeHead(status, { "Content-Type": "application/json" }).end(JSON.stringify(data));
    const level = status >= 500 ? "error" : status >= 400 ? "warn" : "info";
    const line = { level, requestId, method: req.method, route: req.url, status, durationMs: 37, userId: req.headers["x-user-id"] || null };
    if (Object.keys(body).length) line.body = redact(body);
    if (level !== "info") line.headers = redact({ authorization: req.headers.authorization || "" });
    logs.push(JSON.stringify(line));
  });
});

server.listen(0, async () => {
  const base = `http://localhost:${server.address().port}`;
  const send = (method, path, headers = {}, body) =>
    fetch(base + path, { method, headers: { "Content-Type": "application/json", ...headers }, body: body && JSON.stringify(body) });
  await send("POST", "/login", { "x-user-id": "u_17" }, { email: "rukhsana@shop.in", password: "Dhow@2026" });
  await send("GET", "/health", { "x-request-id": "lb_9001" });
  const bad = await send("GET", "/orders/42", { "x-user-id": "u_17", authorization: "Bearer <token>" });
  const err = await bad.json();
  console.log("client sees:", bad.status, JSON.stringify(err));
  console.log("header X-Request-Id:", bad.headers.get("x-request-id"));
  console.log("\nall logs:");
  logs.forEach((l) => console.log(l));
  console.log(`\nfilter by ${err.requestId}:`);
  logs.filter((l) => JSON.parse(l).requestId === err.requestId).forEach((l) => console.log(l));
  server.close();
});
```

Save the file as api_logging.mjs and run `node api_logging.mjs` in a terminal.

```plaintext
client sees: 500 {"error":"Order service failed","requestId":"req_0002"}
header X-Request-Id: req_0002

all logs:
{"level":"info","requestId":"req_0001","method":"POST","route":"/login","status":200,"durationMs":37,"userId":"u_17","body":{"email":"r***@shop.in","password":"***"}}
{"level":"info","requestId":"lb_9001","method":"GET","route":"/health","status":200,"durationMs":37,"userId":null}
{"level":"error","requestId":"req_0002","method":"GET","route":"/orders/42","status":500,"durationMs":37,"userId":"u_17","headers":{"authorization":"[REDACTED]"}}

filter by req_0002:
{"level":"error","requestId":"req_0002","method":"GET","route":"/orders/42","status":500,"durationMs":37,"userId":"u_17","headers":{"authorization":"[REDACTED]"}}
```

Here is what each part does.

1. **nextId** creates an id only when the client sent none.
2. **redact** hides the authorization header and the password and masks the email.
3. The handler picks the level from the status and pushes one JSON line.
4. Error bodies and the X-Request-Id header carry the same id back.
5. The last step filters the collected lines by that id.

![The user reports an error and shares the requestId from the response. Filtering central logs by it shows every line for that request and the root cause](../images/api-logging/debug.png)

*Debugging starts with the id the user already has.*

Notice the health check kept lb_9001 from its caller instead of a fresh id.

Try these changes yourself.

1. Add a cardNumber field and mask all but the last four digits.
2. Skip info lines for /health to mimic sampling.
3. Return 404 for an unknown route and log it at warn.

---

## 6. Interview Questions

These come up in backend rounds.

| Question | Short Answer |
|---|---|
| Why prefer JSON logs over plain text? | Every field becomes searchable and lines join on the request id. |
| How does a request id help in debugging? | The user shares it from the error and one filter shows that whole request. |
| What must never appear in logs? | Passwords and tokens and full card numbers. Personal data is masked. |

---

## 7. Quick Revision

Here is the lesson in five lines.

- Write one JSON access line per request with status and duration and ids.
- Use error and warn and info and debug for their own purpose.
- Read or create X-Request-Id and pass it on and send it back.
- Redact secrets and mask personal data before writing.
- Sample high volume lines and search them in one central store.

The next lesson **Distributed Tracing** follows that same id across every service a request touches.
