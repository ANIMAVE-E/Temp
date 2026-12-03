# Global Exception Handling

*API Design › Request & Response Design*

Source: https://algorithmxlr8.io/api-design/global-exception-handling

An API fails in many places. A lot is missing or the database times out. When every handler catches its own errors each endpoint fails in its own style and some leak internals. **Global exception handling** sends every thrown error to one handler that always replies in the Problem Details format.

![Handlers and unmatched requests send errors to one central handler. Known app errors become Problem Details with their own status. Anything else becomes a safe 500 that is logged in full and alerted](../images/global-exception-handling/overview.png)

*Every error takes the same road out.*

This lesson covers the central handler in four frameworks and a small family of error classes. You will split known errors from bugs and catch async errors and late failures and route misses. Then you will decide what to log and alert on and how to survive a crash. A story from Bodinayakanur shows a cardamom auction that restarted 46 times.

---

## 1. Understanding the Words

These terms come up in every error handling design.

- **Central error handler:** The one function every thrown error reaches. It writes the error reply.
- **Application error:** An error class you define for an expected failure such as a missing lot. It carries a status and code.
- **Unexpected error:** Anything else such as a TypeError or a database timeout. It means a bug or an outage.
- **Unhandled rejection:** A rejected promise that no code awaited or caught.
- **Graceful shutdown:** Stopping a process in order so open requests finish first.

> 💡 **Think of It Like This**
> 
> Think about a big railway junction. A train runs late or moves platform or gets cancelled. Porters do not shout their own versions to the crowd. They phone one announcement room.
> 
> The announcer reads known problems from fixed templates. When the cause is unknown she only says the train is delayed while the control room logs the full cause and calls the station master. If a fire alarm rings the station stops selling tickets and lets waiting trains leave before it shuts.
> 
> **Porters are route handlers and the phone call is a thrown error. The announcement room is the central handler and its templates are Problem Details. That vague delay line is the safe 500. Its log is your error log and the call is an alert. Closing in order is a graceful shutdown.**

---

## 2. Why a Catch Block in Every Handler Fails

Most APIs start with each handler catching its own errors. It looks careful.

```js
app.get("/lots/:id", async (req, res) => {
  try {
    const lot = await db.lots.findById(req.params.id);
    if (!lot) return res.status(404).json({ msg: "Lot not found" });
    res.json(lot);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});
```

Copy that into fifty handlers written by three people and four problems appear.

- **Many shapes.** One handler sends msg and another sends error. The client needs a parser for each.
- **Leaks.** `err.message` often holds a host name or SQL and goes straight to the client.
- **Gaps.** One missed catch in an async handler lets the error escape. The request hangs or the process dies.
- **Uneven logs.** Some blocks log and others stay silent. Few record the request id.

![Catch blocks everywhere give five shapes and leak err.message. Async failures hang or kill the process. One central handler gives Problem Details and a safe 500 and a log line for every error](../images/global-exception-handling/scattered.png)

*Five concerns handled two ways.*

---

## 3. One Central Error Handler

Move every error reply into one place. Handlers throw and the last middleware answers.

In Express that is error middleware. It takes four arguments and goes after every route.

```js
app.use((err, req, res, next) => {
  if (res.headersSent) return next(err);
  const known = err instanceof AppError;
  const status = known ? err.status : 500;
  const code = known ? err.code : "INTERNAL_ERROR";
  logger[known ? "info" : "error"]({ requestId: req.id, route: req.route?.path, status, code, err });
  res.status(status).type("application/problem+json").json({
    type: `https://docs.podlot.in/errors/${code.toLowerCase().replaceAll("_", "-")}`,
    title: known ? err.title : "Something went wrong on our side",
    status,
    detail: known ? err.message : `Quote reference ${req.id} if this keeps happening.`,
    instance: req.originalUrl,
    code,
    requestId: req.id,
    ...(known ? err.extra : {}),
  });
});
```

Every major framework has the same idea under another name.

| Framework | Where the Handler Lives | Problem Details |
|---|---|---|
| Express | Middleware with four arguments after all routes | Build the body yourself |
| Spring Boot | @RestControllerAdvice class with @ExceptionHandler methods | ProblemDetail since Spring 6 |
| ASP.NET Core | UseExceptionHandler with an IExceptionHandler from .NET 8 | AddProblemDetails service |
| FastAPI | @app.exception_handler for each error class | JSONResponse with problem+json |

---

## 4. A Small Family of Application Errors

The central handler needs the right status for each error. A small set of classes carries it.

```js
class AppError extends Error {
  constructor(status, code, title, detail, extra = {}) {
    super(detail);
    Object.assign(this, { status, code, title, extra });
  }
}
class NotFoundError extends AppError {
  constructor(what, id) { super(404, "NOT_FOUND", "Not found", `${what} ${id} does not exist.`); }
}
class ValidationError extends AppError {
  constructor(errors) { super(422, "VALIDATION_FAILED", "Some fields need attention", "Fix the fields listed in errors.", { errors }); }
}
class ConflictError extends AppError {
  constructor(code, detail) { super(409, code, "Conflicts with the lot", detail); }
}
class ForbiddenError extends AppError {
  constructor(code, detail) { super(403, code, "Not allowed", detail); }
}
```

![AppError carries a status and a code and a title. Its four children map to 404 and 422 and 409 and 403. Any other error such as a TypeError ends as a plain 500](../images/global-exception-handling/hierarchy.png)

*Four children cover most expected failures.*

| Class | Status | Example Code | Thrown When |
|---|---|---|---|
| NotFoundError | 404 | NOT_FOUND | The lot or dealer does not exist |
| ValidationError | 422 | VALIDATION_FAILED | The body breaks a field rule |
| ConflictError | 409 | LOT_CLOSED or BID_TOO_LOW | The request clashes with current state |
| ForbiddenError | 403 | DEALER_SUSPENDED | The caller is known but not allowed |

Add a class only when you need a new status. Codes such as BID_TOO_LOW ride on an existing one. Translate library errors in one place too so a MongoDB duplicate key error becomes a ConflictError.

A try/catch still belongs where code can act. It can retry a flaky call or fall back to a cached price or add context with `new Error("bid save failed", { cause: err })`. Never catch an error only to format a reply.

---

## 5. Known Errors and Unexpected Ones

The handler sorts every error into two groups.

- **Known Errors**: Instances of AppError such as a missing lot. Send their own status and detail. Log at info with no stack.
- **Unexpected Errors**: A TypeError or a database timeout. Send a safe 500 with the request id. Log the message and stack and cause at error level.

An unexpected error is a bug or an outage that the client cannot fix. The reply gives only a reference and the log keeps the rest with every cause.

> **Golden Rule**
> 
> Trust only your own error classes. Treat every other error as a bug that earns a safe 500 even when its message looks harmless.

---

## 6. Async Errors That Escape

An error reaches the central handler only when something passes it along. Async code breaks that chain.

Express 4 ignores the promise your handler returns. By default Node.js 15 and newer crash the process on an unhandled rejection. If a listener swallows it the request hangs instead. Express 5 forwards rejected promises to next on its own. On Express 4 wrap every async handler.

```js
const asyncHandler = (fn) => (req, res, next) => Promise.resolve(fn(req, res, next)).catch(next);

app.get("/lots/:id/report", asyncHandler(async (req, res) => {
  const report = await reports.build(req.params.id);
  res.json(report);
}));
```

![An async handler rejects. On Express 4 the rejection goes unhandled and the process crashes or the request hangs. With Express 5 or a wrapper the error middleware sends a 500](../images/global-exception-handling/async.png)

*The router decides whether a rejection reaches your handler.*

A promise nobody awaits escapes even Express 5. Fire and forget SMS calls are the classic example because a try/catch around them ends before the rejection arrives. Give such a call a catch that logs with the request id or use a queue.

---

## 7. Errors After the Headers Are Sent

Some responses start before the work ends. A CSV export sends 200 and the first rows early.

If the database fails halfway the status cannot become 500 because it already left. The handler checks `res.headersSent` and then logs the error and closes the connection. In Express passing it to next does the same. The client sees a body that ends without its final chunk. A clean ending would make a broken file look whole.

---

## 8. Unknown Routes and Wrong Methods

Requests that match no route never reach a handler. They still deserve the same format.

| Case | Status | What to Send |
|---|---|---|
| No route matches the path | 404 | A ROUTE_NOT_FOUND problem instead of an HTML page |
| The path exists but not for this method | 405 | A METHOD_NOT_ALLOWED problem with an Allow header |

Express answers both with an HTML page that says Cannot GET. Add a catch all middleware after the routes that raises a 404 error and a helper per path for 405. Spring and ASP.NET Core send 405 on their own. RFC 9110 requires an Allow header on every 405.

```plaintext
HTTP/1.1 405 Method Not Allowed
Allow: GET
Content-Type: application/problem+json

{"type":"https://docs.podlot.in/errors/method-not-allowed","title":"Method not allowed","status":405,
 "detail":"DELETE is not allowed here.","code":"METHOD_NOT_ALLOWED","requestId":"req_0009"}
```

---

## 9. What to Log and What to Alert On

The central handler sees every failure so it is the right place for logs and alerts.

- Request id and method and the route template such as `/lots/:id`.
- Status and error code plus message and stack and causes for unexpected errors.
- User id but never passwords or tokens or card or Aadhaar numbers.

| Event | Log Level | Alert? |
|---|---|---|
| 404 or 422 from a client | info | No. Watch the trend |
| A jump in 401 or 403 | warn | Yes when far above normal |
| Unexpected 500 | error | Yes above about 1 percent for five minutes |
| Process crash | fatal | Yes on every one |

Page people only for what a person must fix. Paging for every 404 teaches the team to ignore alerts.

---

## 10. When the Whole Process Fails

Some errors escape every request. A throw inside a timer or a stray rejection reaches the process itself.

Node.js emits `uncaughtException` and `unhandledRejection` for these. Its docs warn that the process is in an unknown state after an uncaught exception. So log it and shut down in order and let a process manager start a fresh copy.

```js
const shutdown = (reason, err) => {
  logger.fatal({ reason, err });
  server.close(() => process.exit(1));
  server.closeIdleConnections();
  setTimeout(() => process.exit(1), 10_000).unref();
};
process.on("uncaughtException", (err) => shutdown("uncaughtException", err));
process.on("unhandledRejection", (err) => shutdown("unhandledRejection", err));
process.on("SIGTERM", () => server.close(() => process.exit(0)));
```

1. Log the error with full details.
2. Stop taking new connections with `server.close()`.
3. Let open requests finish within about ten seconds.
4. Exit with code 1 so PM2 or systemd or Kubernetes starts a new process.

Run at least two processes behind a load balancer so one restart never takes the API down. Kubernetes sends SIGTERM before it stops a pod. Handle it the same way but exit with code 0.

---

## 11. A Real Story: The Auction That Restarted 46 Times

Bodinayakanur at the foot of the Western Ghats in Theni district is a major trading town for small cardamom.

A startup there ran online auctions so dealers in Kochi and Mumbai could bid from home. A morning session sold about 220 lots at around ₹2,300 a kg. Founder Malarvizhi Pandiyan grew up on her father's cardamom estate. Developer Vasanth Ramar built the Express 4 API alone with a catch block in each of its 52 handlers.

In August the SMS gateway started timing out. After each bid the handler texted the planter and never awaited the call. Every timeout became an unhandled rejection and Node.js 18 crashed the process. PM2 restarted it in three seconds but each restart dropped the open bids. In one 90 minute session it restarted 46 times. About 1,900 bids were lost and 63 lots closed with a single bid.

That week a dealer posted a reply in a traders' group that showed the database host and a stack line. Finding one failed bid took 30 minutes because no handler logged a request id.

![Before there were 46 restarts and 1,900 lost bids and five error shapes and a leaked host. After there were no crashes and one shape with a safe 500. Finding a bid fell from 30 to 2 minutes](../images/global-exception-handling/story.png)

*The bids were fine. The errors around them were not.*

Vasanth spent a week on errors alone.

> 💡 **Step by Step**
> 
> - He moved to Express 5 so rejected promises reach the error middleware.
> - He wrote AppError with four subclasses and swapped 52 catch blocks for thrown errors.
> - One middleware now returns Problem Details and logs unknown errors with the request id.
> - The SMS call got a catch that logs a warning and queues a retry.
> - Route misses got proper 404 and 405 replies.
> - Crash handlers stop new connections and wait for open bids. Two processes run behind Nginx.
> - An alert fires on every restart and when unexpected errors pass 1 percent.

The server did not crash again that season. Vasanth now finds a failed bid in under two minutes from the reference on the dealer's screen.

---

## 12. Build a Central Error Handler in Node.js

This demo runs an old auction API beside a new one. Every failure is fake so the output never changes.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const DOCS = "https://docs.podlot.in/errors";
let seq = 0;
let inFlight = 0;
const logs = [];
const escaped = [];
process.on("unhandledRejection", (reason) => escaped.push(reason.message));

class AppError extends Error {
  constructor(status, code, title, detail, extra = {}, headers = {}) {
    super(detail);
    this.name = new.target.name;
    Object.assign(this, { status, code, title, extra, headers });
  }
}
class NotFoundError extends AppError {
  constructor(what, id) { super(404, "NOT_FOUND", "Not found", `${what} ${id} does not exist.`); }
}
class ValidationError extends AppError {
  constructor(errors) { super(422, "VALIDATION_FAILED", "Some fields need attention", "Fix the fields listed in errors.", { errors }); }
}
class ConflictError extends AppError {
  constructor(code, detail) { super(409, code, "Conflicts with the lot", detail); }
}
class ForbiddenError extends AppError {
  constructor(code, detail) { super(403, code, "Not allowed", detail); }
}
class RouteNotFoundError extends AppError {
  constructor(path) { super(404, "ROUTE_NOT_FOUND", "No such endpoint", `Nothing lives at ${path}.`); }
}
class MethodNotAllowedError extends AppError {
  constructor(method, allowed) { super(405, "METHOD_NOT_ALLOWED", "Method not allowed", `${method} is not allowed here.`, {}, { Allow: allowed.join(", ") }); }
}

const rupees = (n) => n.toLocaleString("en-IN");
const lots = {
  LOT_101: { grade: "8 mm bold", kg: 420, topBid: 2310, open: true },
  LOT_102: { grade: "7 mm green", kg: 380, topBid: 2190, open: false },
};
const dealers = { D_7: { suspended: false }, D_9: { suspended: true } };
const db = {
  dealer: () => { throw new Error("connect ETIMEDOUT pg-auction.internal:5432"); },
  report: async () => ({ soldKg: 0 }),
  rows: async function* () {
    yield "LOT_101,8 mm bold,420,2310";
    yield "LOT_102,7 mm green,380,2190";
    throw new Error("cursor lost: pg-auction.internal reset the connection");
  },
};
const sms = { send: () => new Promise((_, reject) => setImmediate(() => reject(new Error("SMS gateway timed out")))) };
const pause = (ms) => new Promise((r) => setTimeout(r, ms));

const send = (res, status, body, headers = {}) => {
  res.writeHead(status, { "Content-Type": "application/json", ...headers });
  res.end(typeof body === "string" ? body : JSON.stringify(body));
};

const v1 = [
  ["GET", "/v1/lots/:id", async (req, res, [id]) => {
    try {
      if (!lots[id]) return send(res, 404, { msg: "Lot not found" });
      send(res, 200, lots[id]);
    } catch (err) { send(res, 500, { error: err.message }); }
  }],
  ["POST", "/v1/lots/:id/bids", async (req, res, [id], body) => {
    try {
      const lot = lots[id];
      if (typeof body.pricePerKg !== "number") return send(res, 400, { errors: ["pricePerKg must be a number"] });
      if (!lot.open) return send(res, 400, { success: false, message: "Lot is closed" });
      lot.topBid = body.pricePerKg;
      sms.send(body.dealerId, id);
      send(res, 200, { ok: true });
    } catch (err) { send(res, 500, { error: err.message }); }
  }],
  ["GET", "/v1/dealers/:id", async (req, res) => {
    try { send(res, 200, db.dealer()); } catch (err) { send(res, 500, { error: err.message }); }
  }],
  ["GET", "/v1/lots/:id/report", async (req, res, [id]) => {
    const report = await db.report(id);
    send(res, 200, { lot: id, buyer: report.buyer.name });
  }],
];

const v2 = [
  ["GET", "/v2/lots/:id", async ({ params: [id] }) => {
    if (!lots[id]) throw new NotFoundError("Lot", id);
    return [200, lots[id]];
  }],
  ["POST", "/v2/lots/:id/bids", async ({ params: [id], body, ctx }) => {
    const lot = lots[id];
    if (!lot) throw new NotFoundError("Lot", id);
    if (dealers[body.dealerId]?.suspended) throw new ForbiddenError("DEALER_SUSPENDED", `Dealer ${body.dealerId} is suspended from bidding.`);
    if (!Number.isInteger(body.pricePerKg)) throw new ValidationError([{ pointer: "#/pricePerKg", detail: "must be a whole number of rupees" }]);
    if (!lot.open) throw new ConflictError("LOT_CLOSED", `Lot ${id} closed at the last bell.`);
    if (body.pricePerKg <= lot.topBid) throw new ConflictError("BID_TOO_LOW", `Bid must beat ₹${rupees(lot.topBid)} a kg.`);
    lot.topBid = body.pricePerKg;
    sms.send(body.dealerId, id).catch((err) => logs.push({ level: "warn", requestId: ctx.requestId, code: "SMS_FAILED", message: err.message }));
    return [201, { lot: id, pricePerKg: body.pricePerKg }];
  }],
  ["GET", "/v2/dealers/:id", async () => [200, db.dealer()]],
  ["GET", "/v2/lots/:id/report", async ({ params: [id] }) => {
    const report = await db.report(id);
    return [200, { lot: id, buyer: report.buyer.name }];
  }],
  ["GET", "/v2/lots/:id/history", async ({ params: [id] }) => {
    await pause(100);
    return [200, { lot: id, bids: 14 }];
  }],
  ["GET", "/v2/lots.csv", async ({ res }) => {
    res.writeHead(200, { "Content-Type": "text/csv" });
    res.write("lot,grade,kg,topBid\n");
    for await (const row of db.rows()) {
      res.write(`${row}\n`);
      await new Promise((r) => setImmediate(r));
    }
    res.end();
  }],
];

const compile = (list) => list.map(([method, pattern, handler]) => ({ method, pattern, handler, re: new RegExp(`^${pattern.replace(/:\w+/g, "([^/]+)")}$`) }));
const V1 = compile(v1);
const V2 = compile(v2);

const oldRouter = (req, res, path, body) => {
  const hit = V1.find((r) => r.method === req.method && r.re.test(path));
  if (!hit) return send(res, 404, `<pre>Cannot ${req.method} ${path}</pre>`, { "Content-Type": "text/html" });
  hit.handler(req, res, hit.re.exec(path).slice(1), body);
};

const errorHandler = (err, req, res, ctx) => {
  const known = err instanceof AppError;
  const entry = { level: known ? "info" : "error", requestId: ctx.requestId, route: `${req.method} ${ctx.route}`, status: known ? err.status : 500, code: known ? err.code : "INTERNAL_ERROR" };
  if (!known) Object.assign(entry, { message: err.message, stack: err.stack.split("\n")[0] });
  if (res.headersSent) {
    logs.push({ ...entry, status: res.statusCode, headersSent: true });
    return res.destroy();
  }
  logs.push(entry);
  const body = known
    ? { type: `${DOCS}/${err.code.toLowerCase().replaceAll("_", "-")}`, title: err.title, status: err.status, detail: err.message, instance: ctx.path, code: err.code, requestId: ctx.requestId, ...err.extra }
    : { type: `${DOCS}/internal-error`, title: "Something went wrong on our side", status: 500, detail: `Quote reference ${ctx.requestId} if this keeps happening.`, instance: ctx.path, code: "INTERNAL_ERROR", requestId: ctx.requestId };
  send(res, body.status, body, { "Content-Type": "application/problem+json", "X-Request-Id": ctx.requestId, ...(known ? err.headers : {}) });
};

const newRouter = async (req, res, path, body) => {
  const ctx = { requestId: `req_${String(++seq).padStart(4, "0")}`, path, route: "unmatched" };
  try {
    const matches = V2.filter((r) => r.re.test(path));
    if (!matches.length) throw new RouteNotFoundError(path);
    const hit = matches.find((r) => r.method === req.method);
    if (!hit) throw new MethodNotAllowedError(req.method, matches.map((r) => r.method));
    ctx.route = hit.pattern;
    const out = await hit.handler({ params: hit.re.exec(path).slice(1), body, res, ctx });
    if (out) send(res, out[0], out[1], { "X-Request-Id": ctx.requestId });
  } catch (err) {
    errorHandler(err, req, res, ctx);
  }
};

const server = http.createServer(async (req, res) => {
  inFlight++;
  res.on("close", () => inFlight--);
  const path = new URL(req.url, "http://localhost").pathname;
  let raw = "";
  for await (const chunk of req) raw += chunk;
  const body = raw ? JSON.parse(raw) : {};
  if (path.startsWith("/v1/")) oldRouter(req, res, path, body);
  else await newRouter(req, res, path, body);
});
await new Promise((r) => server.listen(0, "127.0.0.1", r));
const { port } = server.address();
const base = `http://127.0.0.1:${port}`;

const call = async (method, path, body) => {
  try {
    const r = await fetch(base + path, { method, headers: body ? { "Content-Type": "application/json" } : {}, body: body ? JSON.stringify(body) : undefined, signal: AbortSignal.timeout(300) });
    return { status: r.status, type: r.headers.get("content-type"), allow: r.headers.get("allow"), text: await r.text() };
  } catch {
    return { hung: true };
  }
};
const settle = () => new Promise((r) => setTimeout(r, 20));

console.log("== 1. Old server with a try/catch in every handler ==");
const oldCalls = [
  ["GET", "/v1/lots/LOT_999"],
  ["POST", "/v1/lots/LOT_101/bids", { dealerId: "D_7", pricePerKg: "2400" }],
  ["POST", "/v1/lots/LOT_102/bids", { dealerId: "D_7", pricePerKg: 2400 }],
  ["GET", "/v1/dealers/D_7"],
  ["GET", "/v1/lots/LOT_101/report"],
  ["GET", "/v1/lotz"],
  ["DELETE", "/v1/lots/LOT_101"],
  ["POST", "/v1/lots/LOT_101/bids", { dealerId: "D_7", pricePerKg: 2400 }],
];
const shapes = new Set();
let leaks = 0;
let hung = 0;
for (const [method, path, body] of oldCalls) {
  const r = await call(method, path, body);
  const label = `${method.padEnd(6)} ${path.padEnd(24)}`;
  if (r.hung) {
    hung++;
    console.log(`${label} no reply until the client gave up`);
    continue;
  }
  if (r.status >= 400) shapes.add(r.type.includes("html") ? "html page" : Object.keys(JSON.parse(r.text)).join("+"));
  if (r.text.includes(".internal")) leaks++;
  console.log(`${label} ${r.status}  ${r.text}`);
}
await settle();
console.log(`error shapes ${shapes.size} (${[...shapes].join(" | ")})`);
console.log(`replies that leak internals ${leaks}   hung requests ${hung}`);
console.log(`promises that escaped every handler ${escaped.length}`);
for (const m of escaped) console.log(`  ${m}`);

console.log("\n== 2. New server where handlers only throw ==");
const escapedBefore = escaped.length;
const newCalls = [
  ["GET", "/v2/lots/LOT_999"],
  ["POST", "/v2/lots/LOT_101/bids", { dealerId: "D_7", pricePerKg: "2450" }],
  ["POST", "/v2/lots/LOT_102/bids", { dealerId: "D_7", pricePerKg: 2450 }],
  ["POST", "/v2/lots/LOT_101/bids", { dealerId: "D_9", pricePerKg: 2450 }],
  ["POST", "/v2/lots/LOT_101/bids", { dealerId: "D_7", pricePerKg: 2380 }],
  ["GET", "/v2/dealers/D_7"],
  ["GET", "/v2/lots/LOT_101/report"],
  ["GET", "/v2/lotz"],
  ["DELETE", "/v2/lots/LOT_101"],
  ["POST", "/v2/lots/LOT_101/bids", { dealerId: "D_7", pricePerKg: 2450 }],
];
const replies = [];
for (const [method, path, body] of newCalls) {
  const r = await call(method, path, body);
  replies.push(r);
  const out = JSON.parse(r.text);
  const label = `${method.padEnd(6)} ${path.padEnd(24)} ${r.status}`;
  if (r.status < 400) {
    console.log(`${label}  bid accepted at ₹${rupees(out.pricePerKg)} a kg`);
    continue;
  }
  const extra = out.errors ? `${out.errors[0].pointer} ${out.errors[0].detail}` : r.allow ? `${out.detail} Allow: ${r.allow}` : out.detail;
  console.log(`${label}  ${out.code.padEnd(18)} ${extra}`);
}
await settle();
const errorReplies = replies.filter((r) => r.status >= 400);
console.log(`error replies as application/problem+json ${errorReplies.filter((r) => r.type === "application/problem+json").length} of ${errorReplies.length}`);
console.log(`replies that leak internals ${replies.filter((r) => r.text.includes(".internal")).length}   hung requests 0`);
console.log(`new promises that escaped ${escaped.length - escapedBefore}`);

console.log("\n== 3. One unexpected error seen from both sides ==");
console.log(`client  ${replies[5].text}`);
console.log(`log     ${JSON.stringify(logs.find((l) => l.requestId === "req_0006"))}`);
console.log(`log     ${JSON.stringify(logs.find((l) => l.requestId === "req_0007"))}`);

console.log("\n== 4. A failure after the headers went out ==");
const csv = await new Promise((resolve) => {
  http.get(`${base}/v2/lots.csv`, (res) => {
    let text = "";
    res.on("data", (c) => (text += c));
    res.on("error", () => {});
    res.on("close", () => resolve({ status: res.statusCode, type: res.headers["content-type"], rows: text.split("\n").filter(Boolean).length - 1, complete: res.complete }));
  }).on("error", () => {});
});
console.log(`GET /v2/lots.csv  ${csv.status}  ${csv.type}  rows received ${csv.rows}  complete ${csv.complete}`);
await settle();
console.log(`log  ${JSON.stringify(logs.find((l) => l.headersSent))}`);

console.log("\n== 5. What gets logged and what pages someone ==");
const count = (level) => logs.filter((l) => l.level === level).length;
console.log(`log lines  info ${count("info")}  warn ${count("warn")}  error ${count("error")}`);
for (const l of logs) console.log(`  ${l.level.padEnd(5)} ${l.requestId}  ${String(l.status ?? "").padEnd(3)}  ${l.code}`);
const rate = Math.round((count("error") / seq) * 100);
console.log(`unexpected errors ${count("error")} of ${seq} requests = ${rate}%  above the 1% line  page the on call engineer`);
console.log(`client errors ${count("info")}  kept in logs and charts  nobody is paged`);
console.log(`background SMS failures ${count("warn")}  counted on a dashboard  nobody is paged`);

console.log("\n== 6. A crash outside any request ==");
const shutdown = async (err) => {
  console.log(`fatal   ${err.message}`);
  server.close();
  server.closeIdleConnections();
  console.log(`step 1  stop taking new connections while ${inFlight} request is still open`);
  const fresh = await new Promise((resolve) => {
    http.get({ host: "127.0.0.1", port, path: "/v2/lots/LOT_101", agent: false }, () => resolve("served")).on("error", (e) => resolve(e.code));
  });
  console.log(`step 2  a new request gets ${fresh}`);
  console.log(`step 3  the open request still finishes with ${await history}`);
  while (inFlight > 0) await pause(10);
  console.log("step 4  flush the logs and exit with code 1 so PM2 starts a fresh process");
};
const crashed = new Promise((resolve) => process.once("uncaughtException", (err) => shutdown(err).then(resolve)));
const history = new Promise((resolve) => {
  http.get({ host: "127.0.0.1", port, path: "/v2/lots/LOT_101/history", agent: false }, (res) => {
    let text = "";
    res.on("data", (c) => (text += c));
    res.on("end", () => resolve(`${res.statusCode} ${text}`));
  });
});
while (inFlight < 1) await pause(5);
setImmediate(() => { throw new Error("price cache corrupted by a bad deploy"); });
await crashed;
```

Save the file as global_errors.mjs and run `node global_errors.mjs` in a terminal.

```plaintext
== 1. Old server with a try/catch in every handler ==
GET    /v1/lots/LOT_999         404  {"msg":"Lot not found"}
POST   /v1/lots/LOT_101/bids    400  {"errors":["pricePerKg must be a number"]}
POST   /v1/lots/LOT_102/bids    400  {"success":false,"message":"Lot is closed"}
GET    /v1/dealers/D_7          500  {"error":"connect ETIMEDOUT pg-auction.internal:5432"}
GET    /v1/lots/LOT_101/report  no reply until the client gave up
GET    /v1/lotz                 404  <pre>Cannot GET /v1/lotz</pre>
DELETE /v1/lots/LOT_101         404  <pre>Cannot DELETE /v1/lots/LOT_101</pre>
POST   /v1/lots/LOT_101/bids    200  {"ok":true}
error shapes 5 (msg | errors | success+message | error | html page)
replies that leak internals 1   hung requests 1
promises that escaped every handler 2
  Cannot read properties of undefined (reading 'name')
  SMS gateway timed out

== 2. New server where handlers only throw ==
GET    /v2/lots/LOT_999         404  NOT_FOUND          Lot LOT_999 does not exist.
POST   /v2/lots/LOT_101/bids    422  VALIDATION_FAILED  #/pricePerKg must be a whole number of rupees
POST   /v2/lots/LOT_102/bids    409  LOT_CLOSED         Lot LOT_102 closed at the last bell.
POST   /v2/lots/LOT_101/bids    403  DEALER_SUSPENDED   Dealer D_9 is suspended from bidding.
POST   /v2/lots/LOT_101/bids    409  BID_TOO_LOW        Bid must beat ₹2,400 a kg.
GET    /v2/dealers/D_7          500  INTERNAL_ERROR     Quote reference req_0006 if this keeps happening.
GET    /v2/lots/LOT_101/report  500  INTERNAL_ERROR     Quote reference req_0007 if this keeps happening.
GET    /v2/lotz                 404  ROUTE_NOT_FOUND    Nothing lives at /v2/lotz.
DELETE /v2/lots/LOT_101         405  METHOD_NOT_ALLOWED DELETE is not allowed here. Allow: GET
POST   /v2/lots/LOT_101/bids    201  bid accepted at ₹2,450 a kg
error replies as application/problem+json 9 of 9
replies that leak internals 0   hung requests 0
new promises that escaped 0

== 3. One unexpected error seen from both sides ==
client  {"type":"https://docs.podlot.in/errors/internal-error","title":"Something went wrong on our side","status":500,"detail":"Quote reference req_0006 if this keeps happening.","instance":"/v2/dealers/D_7","code":"INTERNAL_ERROR","requestId":"req_0006"}
log     {"level":"error","requestId":"req_0006","route":"GET /v2/dealers/:id","status":500,"code":"INTERNAL_ERROR","message":"connect ETIMEDOUT pg-auction.internal:5432","stack":"Error: connect ETIMEDOUT pg-auction.internal:5432"}
log     {"level":"error","requestId":"req_0007","route":"GET /v2/lots/:id/report","status":500,"code":"INTERNAL_ERROR","message":"Cannot read properties of undefined (reading 'name')","stack":"TypeError: Cannot read properties of undefined (reading 'name')"}

== 4. A failure after the headers went out ==
GET /v2/lots.csv  200  text/csv  rows received 2  complete false
log  {"level":"error","requestId":"req_0011","route":"GET /v2/lots.csv","status":200,"code":"INTERNAL_ERROR","message":"cursor lost: pg-auction.internal reset the connection","stack":"Error: cursor lost: pg-auction.internal reset the connection","headersSent":true}

== 5. What gets logged and what pages someone ==
log lines  info 7  warn 1  error 3
  info  req_0001  404  NOT_FOUND
  info  req_0002  422  VALIDATION_FAILED
  info  req_0003  409  LOT_CLOSED
  info  req_0004  403  DEALER_SUSPENDED
  info  req_0005  409  BID_TOO_LOW
  error req_0006  500  INTERNAL_ERROR
  error req_0007  500  INTERNAL_ERROR
  info  req_0008  404  ROUTE_NOT_FOUND
  info  req_0009  405  METHOD_NOT_ALLOWED
  warn  req_0010       SMS_FAILED
  error req_0011  200  INTERNAL_ERROR
unexpected errors 3 of 11 requests = 27%  above the 1% line  page the on call engineer
client errors 7  kept in logs and charts  nobody is paged
background SMS failures 1  counted on a dashboard  nobody is paged

== 6. A crash outside any request ==
fatal   price cache corrupted by a bad deploy
step 1  stop taking new connections while 1 request is still open
step 2  a new request gets ECONNREFUSED
step 3  the open request still finishes with 200 {"lot":"LOT_101","bids":14}
step 4  flush the logs and exit with code 1 so PM2 starts a fresh process
```

Here is what each part of the code does.

1. **AppError family.** Each class carries a status and code and title.
2. **v1.** Old routes with a catch block each. The report route has none and the SMS call is never awaited.
3. **v2.** New routes that return data or raise an AppError. The SMS call logs its own failure.
4. **errorHandler.** Splits known from unexpected errors and builds Problem Details. It cuts the connection if headers already left.
5. **newRouter.** Awaits each handler like Express 5 and raises 404 and 405 errors.
6. **shutdown.** Refuses new connections after a crash while the open request finishes.

Notice that the old server gave five shapes and leaked a host and hung once. Two promises escaped it and either one would crash a real process. The new server sent all nine failures as problem+json. The cut CSV export still told the client it was incomplete.

Try these changes yourself.

1. Add a PaymentRequiredError with status 402 and raise it from a new route.
2. Remove the catch on the SMS call in v2 and watch the escaped count rise.
3. Raise the alert line to 30 percent and see the page disappear.

---

## 13. Common Mistakes

These mistakes turn one bad request into a leak or a crash.

- Formatting error replies inside every handler.
- Sending `err.message` for errors your code did not make.
- Promises with no await and no catch handler.
- Writing a 500 body after the headers have gone.
- Keeping a process alive after an uncaught exception.
- Paging the team for every 404.

---

## 14. Interview Questions

Interviewers use these to see whether your API fails in one predictable way.

| Question | Short Answer |
|---|---|
| Why use a global handler instead of a try/catch in each handler? | One error format and no leaks and one place to log. |
| How do you separate expected errors from bugs? | Expected ones are AppError subclasses with a status. Anything else gets a safe 500 and a full log. |
| What happens when an async handler rejects in Express 4? | Express never sees it so Node crashes or the request hangs. Use Express 5 or a wrapper. |
| What if an error happens after headers are sent? | Log it and close the connection so the client sees an incomplete body. |
| How should unknown routes and wrong methods be handled? | 404 and 405 in the same format from the central handler. A 405 must carry Allow. |
| What should happen on an uncaught exception? | Log it and stop new connections and let open requests finish. Then exit so a process manager restarts it. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- Handlers throw and one central handler writes every error reply.
- A small AppError family maps known failures to status codes.
- Unexpected errors get a safe 500 and a full log line.
- Async rejections need Express 5 or a wrapper and every promise needs handling.
- After headers leave the only safe move is to close the connection.
- Route misses get 404 and wrong methods get 405 with Allow.
- Alert on unexpected 5xx and crashes and shut down in order.

This completes Module 4. The next lesson **URI Versioning** starts Module 5 by putting the version right in the path such as /v1 and /v2.
