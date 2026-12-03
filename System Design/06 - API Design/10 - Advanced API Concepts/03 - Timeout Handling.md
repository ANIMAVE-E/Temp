# Timeout Handling

*API Design › Advanced API Concepts*

Source: https://algorithmxlr8.io/api-design/timeout-handling

Every call your API makes to another service is a bet that an answer will come back. A **timeout** decides how long you keep betting. Without one a single stuck dependency can hold sockets and threads and memory until a healthy service falls over. Good timeout handling limits every call using real latency numbers.

![Each outgoing call gets the time left from a 2 second budget. A late answer cancels the work below and the service answers 504 or retries if time remains](../images/timeout-handling/overview.png)

*A deadline follows the request all the way down.*

This lesson covers the timeouts inside one call and how to pick them. Then come deadline propagation and slow clients and cancelling abandoned work. You will see what a timeout really means and which status to send. A story from Jhunjhunu shows one slow SMS provider taking down a results page.

---

## 1. Understanding the Words

These terms come up whenever one service waits on another.

- **Timeout:** The longest a caller waits for one step.
- **Read timeout:** The limit on silence between bytes. Also called an idle timeout.
- **Total timeout:** One cap on the whole call.
- **Deadline:** The moment the answer must arrive by. The time left is the budget.
- **Deadline propagation:** Passing the time left to every service further down.
- **Cancellation:** Stopping work whose result nobody will use.

> 💡 **Think of It Like This**
> 
> Guests are coming for lunch at one and the curd has run out. Your mother sends you to the dairy and says be back by ten to one.
> 
> The dairy usually takes five minutes and ten when busy so you wait twelve at most. A closed shutter sends you home at once. You tell the owner you must leave in eight minutes so he sends his boy to the cold room only if there is time. If you must go early you ask him to stop packing. Later you are unsure whether he wrote the curd into your monthly account so you check before paying again.
> 
> **Ten to one is the deadline and twelve minutes is a timeout from measured latency. The closed shutter is a short connect timeout. Telling the owner your time is deadline propagation and stopping the packing is cancellation. The unsure account entry is the unknown result that idempotency handles.**

---

## 2. Why Every Call Needs a Timeout

A call with no timeout never fails. It waits and holds a socket and a worker thread or request memory and sometimes a database connection.

Little's law from the throttling lesson shows how fast that fills. At 60 calls a second a pool of 600 threads is gone in ten seconds if each call waits forever. Many popular clients ship with no limit or a very large one.

| Client | Out of the Box |
|---|---|
| Node.js http.request | None |
| Node.js fetch | 300 s for headers and no total limit |
| axios and Python requests | None |
| Go http.Client | None when Timeout is zero |
| Java RestTemplate on its plain factory | Waits forever |
| OkHttp | 10 s each for connect and read and write |

> **Golden Rule**
> 
> Every call that leaves your process gets a timeout. Internal services and the database are no exception.

---

## 3. The Timeouts Inside One Call

One HTTP call passes through several phases and each can stall in its own way.

![DNS waits 5 seconds per attempt on Linux and connect about 300 ms. TLS has a 10 second handshake limit in Go. Headers get a first byte timeout near p99 and the body an idle read timeout. A total timeout caps it all](../images/timeout-handling/phases.png)

*Six phases and six places a call can stall.*

| Timeout | Where Clients Expose It |
|---|---|
| Connect | undici connect and Go Dialer Timeout and the first value in requests |
| First byte | undici headersTimeout and Go ResponseHeaderTimeout |
| Idle read | undici bodyTimeout and the second value in requests |
| Total | AbortSignal.timeout and Go Client.Timeout and OkHttp callTimeout |

An idle read timeout is not a total limit. A server that sends one byte every 20 seconds never trips a 30 second read timeout. Always add a total cap. Keep the connect timeout short too because a handshake inside one cloud region takes about a millisecond.

```js
const res = await fetch("http://stock.internal/items/42", {
  signal: AbortSignal.timeout(450),
});

const req = http.get("http://stock.internal/items/42", { timeout: 450 }, onResponse);
req.on("timeout", () => req.destroy(new Error("stock service timed out")));
```

With `node:http` the timeout option only emits an event. Destroy the request yourself or the socket stays open.

---

## 4. Choosing the Number

A round number like 30 seconds is a guess. Measure the dependency and set the timeout a little above its p99 which 99 percent of calls beat.

![Of 10,000 calls a 100 ms guess cuts 3,161 healthy ones and 450 ms cuts 95 slow ones. The 300 second fetch default cuts none but lets a stuck call wait 5 minutes](../images/timeout-handling/choose.png)

*Too short cuts healthy calls and too long holds stuck ones.*

At 450 ms only the slowest 95 calls are cut and a retry usually lands in the fast 99 percent.

- Measure per endpoint because searches and lookups differ.
- Make outer timeouts longer than inner ones such as a gateway at 3 s and a service call at 2.5 s and a query at 2 s. In reverse the gateway gives up while the service works on for nobody.
- Alert when timeouts pass 1 percent of calls.

---

## 5. Pass the Deadline Down

A fixed timeout on each hop ignores how much time the user has left. Deadline propagation fixes that.

The first service sets a deadline for the whole request and every call carries the time left. Each hop subtracts its own work and passes the rest on. When nothing is left it answers at once.

![The app allows 500 ms. Gateway auth uses 100 and passes 400 in a header. Orders keeps 100 and gives the query 300 ms. The query is cancelled and a 504 reaches the app in time](../images/timeout-handling/deadline.png)

*Each hop spends a little and passes the rest on.*

Send a duration and not a clock time because two machines rarely agree to the millisecond. gRPC sends a `grpc-timeout` header such as `400m` and fails late calls with `DEADLINE_EXCEEDED`. Plain HTTP has no standard so teams pick a header like `X-Timeout-Ms`. Envoy sends `x-envoy-expected-rq-timeout-ms` upstream for the same reason.

```js
const MAX_BUDGET_MS = 2000;
const MIN_CALL_MS = 50;

function deadlineFrom(req) {
  const asked = Number(req.headers["x-timeout-ms"]);
  const budget = asked > 0 ? Math.min(asked, MAX_BUDGET_MS) : MAX_BUDGET_MS;
  return performance.now() + budget;
}

async function callBefore(deadline, url, reserveMs = 50) {
  const left = Math.floor(deadline - performance.now()) - reserveMs;
  if (left < MIN_CALL_MS) throw Object.assign(new Error("deadline_exceeded"), { status: 504 });
  return fetch(url, {
    headers: { "X-Timeout-Ms": String(left) },
    signal: AbortSignal.timeout(left),
  });
}
```

The cap stops a client asking for an hour and the reserve leaves time to build the answer.

---

## 6. Timeouts for Incoming Requests

Your server also waits on its clients. A **slowloris** attack opens hundreds of connections and sends one header line every few seconds. Without a header limit every connection stays open until the server can accept no more.

| Setting | Default |
|---|---|
| Node.js headersTimeout | 60 s |
| Node.js requestTimeout | 300 s |
| NGINX client_header_timeout | 60 s and then 408 |
| NGINX proxy_read_timeout | 60 s and then 504 |

Lower these for JSON APIs and cap connections per IP. In the other direction a keep alive timeout shorter than the load balancer's idle timeout makes the server close sockets the balancer still uses and users see random 502 errors. AWS load balancers idle for 60 seconds while Node.js closes idle sockets after 5.

---

## 7. Stop Work When the Caller Leaves

When the client hangs up the server should stop its query and its outgoing calls too.

```js
http.createServer(async (req, res) => {
  const controller = new AbortController();
  res.on("close", () => {
    if (!res.writableEnded) controller.abort();
  });
  try {
    const report = await buildReport(req.url, { signal: controller.signal });
    res.end(JSON.stringify(report));
  } catch (err) {
    if (controller.signal.aborted) return;
    res.writeHead(500).end();
  }
});
```

Pass the same signal to fetch and to any driver that accepts one. In Go the request context ends when the client disconnects and `db.QueryContext` asks PostgreSQL to cancel the query. NGINX logs status 499 when the client left first.

---

## 8. What a Timeout Really Tells You

A timeout says you stopped waiting. It says nothing about the other side.

- **What You Know**: No answer came in time and your worker is free again.
- **What You Do Not Know**: Whether the request arrived or is still running or finished with the reply lost.

Treat a timed out write as maybe done. Retry it only with the same idempotency key or check its status first.

| Status | When to Send It |
|---|---|
| 504 Gateway Timeout | A server further down was too slow |
| 503 Service Unavailable | You shed work because you are overloaded |
| 408 Request Timeout | The client was too slow to send its request |
| 500 Internal Server Error | Wrong because it hides that waiting was the cause |

Name the slow stage in the body such as `{"error":"deadline_exceeded","stage":"orders"}` so logs show which hop ran out.

---

## 9. Timeouts Inside the Database

One slow query or held lock can stall every request on a table. Databases need their own limits.

```sql
ALTER ROLE results_api SET statement_timeout = '1500ms';
ALTER ROLE results_api SET lock_timeout = '500ms';
ALTER ROLE results_api SET idle_in_transaction_session_timeout = '10s';
```

PostgreSQL cancels a slow query with error 57014 and a long lock wait with 55P03. MySQL has `max_execution_time` and MongoDB takes `maxTimeMS` on each operation. Pools need a wait limit too because node-postgres waits forever for a free connection unless you set `connectionTimeoutMillis`.

---

## 10. How Timeouts and Retries and Budgets Fit

The retry lesson gave every call a total budget. Timeouts split it between attempts.

| Step | Time Left of 2,000 ms |
|---|---|
| Attempt 1 times out at 600 ms | 1,400 ms |
| Backoff of up to 200 ms | 1,200 ms |
| Attempt 2 times out at 600 ms | 600 ms |
| Backoff of up to 200 ms | 400 ms |
| Attempt 3 gets only what is left | 0 ms |

Each attempt gets the smaller of its own timeout and the time left. Skip an attempt that cannot finish and fail now.

> **Golden Rule**
> 
> A timeout limits one wait and a deadline limits the whole request. Let the smaller one win.

---

## 11. A Real Story: The SMS That Took Down Results Day

Jhunjhunu in the Shekhawati region of Rajasthan is known for painted havelis and for sending more young people into the army than almost any other district.

A startup there runs mock tests for army and police recruitment exams. Founder Mahendra Bajiya served 17 years in the army. Developer Monika Mahala built the backend. Every Sunday about 52,000 students take a mock test and results open at 6 PM.

Each result page called a rank service and then sent the score to a parent by SMS inside the request. Three servers ran 200 worker threads each. The HTTP client was RestTemplate on its plain factory which waits forever.

One Sunday in March the SMS provider accepted connections and stopped answering. At 63 views a second all 600 threads were stuck within ten seconds and even login failed. The load balancer waited 60 seconds on every request and then sent 504. Students kept refreshing and results stayed dark for 47 minutes.

That night a teammate added a one second timeout with two retries. On Monday parents got the same SMS three times. The provider had sent every message and only its replies were slow.

> 💡 **Step by Step**
> 
> - Monika measured every dependency. The rank service had a p99 of 180 ms and got a 250 ms timeout.
> - Every outgoing call got a 300 ms connect timeout and a total cap.
> - The gateway gave each request a 2 second deadline and passed the time left in a header.
> - SMS moved to a job queue with the result id as a reference so the provider dropped repeats.
> - The database role got a 1.5 second statement timeout.

![In March all 600 threads waited and results failed for 47 minutes with up to 3 SMS per parent. By May no thread waited and p99 was 420 ms with 1 SMS each](../images/timeout-handling/story.png)

*The same fault now costs minutes and not an evening.*

When the provider slowed for nine minutes in May results stayed up and the SMS arrived a little late.

---

## 12. Watch Timeouts and Deadlines Work in Node.js

This demo picks a timeout from seeded latencies and then runs real servers on port 0.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";
import net from "node:net";
import { setTimeout as sleep } from "node:timers/promises";

const seeded = (seed) => () => {
  seed = (seed + 0x6d2b79f5) | 0;
  let t = Math.imul(seed ^ (seed >>> 15), 1 | seed);
  t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
  return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
};

const until = async (check) => {
  while (!check()) await sleep(10);
};

const listen = (server) => new Promise((resolve) => server.listen(0, () => resolve(`http://127.0.0.1:${server.address().port}`)));

const sockets = new Set();
const track = (server) => {
  server.on("connection", (socket) => {
    sockets.add(socket);
    socket.on("close", () => sockets.delete(socket));
  });
  return server;
};

const send = (res, status, body) => {
  res.writeHead(status, { "Content-Type": "application/json" });
  res.end(JSON.stringify(body));
};

console.log("Part 1. Pick a timeout from measured latency");
const random = seeded(66);
const samples = [];
for (let i = 0; i < 10000; i++) {
  const r = random();
  const [low, span] = r < 0.9 ? [40, 80] : r < 0.99 ? [120, 280] : r < 0.999 ? [400, 1100] : [1500, 7500];
  samples.push(Math.floor(low + random() * span));
}
samples.sort((a, b) => a - b);
const pct = (p) => samples[Math.ceil((p / 100) * samples.length) - 1];
const slowest = samples[samples.length - 1];
console.log(`  10000 calls to the stock service`);
console.log(`  p50 ${pct(50)} ms   p90 ${pct(90)} ms   p99 ${pct(99)} ms   p99.9 ${pct(99.9)} ms   slowest ${slowest} ms`);
const suggested = Math.ceil((pct(99) * 1.1) / 50) * 50;
console.log("  timeout     calls cut   longest wait");
for (const [limit, label] of [[100, "a round guess"], [suggested, "a little above p99"], [300000, "the Node fetch header wait"]]) {
  const cut = samples.filter((ms) => ms > limit).length;
  console.log(`  ${`${limit} ms`.padEnd(10)}  ${String(cut).padStart(9)}   ${`${Math.min(limit, slowest)} ms`.padStart(12)}   ${label}`);
}

let stockCancelled = false;
const stock = track(
  http.createServer(async (req, res) => {
    if (req.url === "/hang") return;
    const controller = new AbortController();
    res.on("close", () => {
      if (!res.writableEnded) controller.abort();
    });
    try {
      await sleep(1000, null, { signal: controller.signal });
      send(res, 200, { item: 42, inStock: 7 });
    } catch {
      stockCancelled = true;
    }
  }),
);
const stockUrl = await listen(stock);

console.log("\nPart 2. A call with no timeout");
const hanging = http.get(`${stockUrl}/hang`);
hanging.on("error", () => {});
await sleep(1000);
console.log(`  http.get with no timeout is still waiting after 1 second`);
console.log(`  open sockets on the stock service: ${sockets.size}`);
hanging.destroy();
await until(() => sockets.size === 0);

const idle = http.get(`${stockUrl}/hang`, { timeout: 200 });
idle.on("error", () => {});
const stillOpen = await new Promise((resolve) => idle.on("timeout", () => resolve(!idle.socket.destroyed)));
console.log(`  http.get with timeout 200 fired its timeout event. Socket still open: ${stillOpen}`);
idle.destroy();
await until(() => sockets.size === 0);
console.log(`  after req.destroy() open sockets: ${sockets.size}`);

console.log("\nPart 3. fetch with AbortSignal.timeout(300) against a 1000 ms query");
const cut = AbortSignal.timeout(300);
try {
  await fetch(`${stockUrl}/item/42`, { signal: cut });
} catch {
  console.log(`  app: gave up with ${cut.reason.name}`);
}
await until(() => stockCancelled);
console.log("  stock service: the caller hung up so it cancelled the query");

const AUTH_MS = 100;
const QUERY_MS = 800;
const RESERVE_MS = 100;
const MIN_CALL_MS = 100;
const notes = [];
let active = 0;
let ordersCalls = 0;

const orders = track(
  http.createServer(async (req, res) => {
    active++;
    ordersCalls++;
    const asked = Number(req.headers["x-timeout-ms"]);
    const signal = asked ? AbortSignal.timeout(asked - RESERVE_MS) : undefined;
    try {
      await sleep(QUERY_MS, null, { signal });
      notes.push(`orders: the ${QUERY_MS} ms query ran to the end`);
      send(res, 200, { orders: 3 });
    } catch {
      notes.push(`orders: gave the query ${asked - RESERVE_MS} ms and cancelled it at the deadline`);
      send(res, 504, { error: "deadline_exceeded", stage: "orders" });
    }
    active--;
  }),
);
const ordersUrl = await listen(orders);

const gateway = track(
  http.createServer(async (req, res) => {
    active++;
    let gone = false;
    res.on("close", () => {
      if (!res.writableEnded) gone = true;
    });
    const asked = Number(req.headers["x-timeout-ms"]);
    await sleep(AUTH_MS);
    if (!asked) {
      const answer = await fetch(`${ordersUrl}/orders`, { signal: AbortSignal.timeout(5000) });
      const body = await answer.text();
      if (gone) notes.push("gateway: the answer came back but the app had already left");
      else res.end(body);
    } else {
      const left = asked - AUTH_MS;
      if (left < MIN_CALL_MS) {
        notes.push(`gateway: only ${left} ms left so it answered 504 without calling orders`);
        send(res, 504, { error: "deadline_exceeded", stage: "gateway" });
      } else {
        notes.push(`gateway: auth used ${AUTH_MS} ms so it sent X-Timeout-Ms: ${left} to orders`);
        try {
          const answer = await fetch(`${ordersUrl}/orders`, { headers: { "X-Timeout-Ms": String(left) }, signal: AbortSignal.timeout(left) });
          res.writeHead(answer.status, { "Content-Type": "application/json" });
          res.end(await answer.text());
        } catch {
          send(res, 504, { error: "deadline_exceeded", stage: "gateway" });
        }
      }
    }
    active--;
  }),
);
const gatewayUrl = await listen(gateway);

console.log("\nPart 4. A deadline passed down through two services");
const runs = [
  ["No deadline header and the app waits 500 ms", 500, false],
  ["X-Timeout-Ms: 500", 500, true],
  ["X-Timeout-Ms: 150", 150, true],
];
for (const [title, budget, propagate] of runs) {
  notes.length = 0;
  ordersCalls = 0;
  const signal = AbortSignal.timeout(budget);
  try {
    const answer = await fetch(`${gatewayUrl}/checkout`, { headers: propagate ? { "X-Timeout-Ms": String(budget) } : {}, signal });
    notes.push(`app: got ${answer.status} ${await answer.text()}`);
  } catch {
    notes.push(`app: gave up with ${signal.reason.name}`);
  }
  await sleep(20);
  await until(() => active === 0);
  console.log(`  ${title}`);
  for (const line of notes) console.log(`    ${line}`);
  console.log(`    calls that reached orders: ${ordersCalls}`);
}

console.log("\nPart 5. A slow client against a server with headersTimeout 300");
const guarded = track(http.createServer({ headersTimeout: 300, requestTimeout: 1000, connectionsCheckingInterval: 50 }, (req, res) => res.end("ok")));
const guardedUrl = new URL(await listen(guarded));
const reply = await new Promise((resolve) => {
  const slow = net.connect(Number(guardedUrl.port), "127.0.0.1");
  let received = "";
  let n = 0;
  slow.write("GET / HTTP/1.1\r\nHost: shop\r\n");
  const drip = setInterval(() => slow.write(`X-Slow-${n++}: 1\r\n`), 100);
  slow.on("data", (chunk) => (received += chunk));
  slow.on("error", () => {});
  slow.on("close", () => {
    clearInterval(drip);
    resolve(received.split("\r\n")[0]);
  });
});
console.log("  the client sends one header line every 100 ms and never finishes");
console.log(`  server answered: ${reply}`);
console.log("  then it closed the socket");

for (const socket of sockets) socket.destroy();
for (const server of [stock, orders, gateway, guarded]) server.close();
```

Save the file as timeouts.mjs and run `node timeouts.mjs` in a terminal.

```plaintext
Part 1. Pick a timeout from measured latency
  10000 calls to the stock service
  p50 84 ms   p90 124 ms   p99 399 ms   p99.9 1421 ms   slowest 6969 ms
  timeout     calls cut   longest wait
  100 ms           3161         100 ms   a round guess
  450 ms             95         450 ms   a little above p99
  300000 ms           0        6969 ms   the Node fetch header wait

Part 2. A call with no timeout
  http.get with no timeout is still waiting after 1 second
  open sockets on the stock service: 1
  http.get with timeout 200 fired its timeout event. Socket still open: true
  after req.destroy() open sockets: 0

Part 3. fetch with AbortSignal.timeout(300) against a 1000 ms query
  app: gave up with TimeoutError
  stock service: the caller hung up so it cancelled the query

Part 4. A deadline passed down through two services
  No deadline header and the app waits 500 ms
    app: gave up with TimeoutError
    orders: the 800 ms query ran to the end
    gateway: the answer came back but the app had already left
    calls that reached orders: 1
  X-Timeout-Ms: 500
    gateway: auth used 100 ms so it sent X-Timeout-Ms: 400 to orders
    orders: gave the query 300 ms and cancelled it at the deadline
    app: got 504 {"error":"deadline_exceeded","stage":"orders"}
    calls that reached orders: 1
  X-Timeout-Ms: 150
    gateway: only 50 ms left so it answered 504 without calling orders
    app: got 504 {"error":"deadline_exceeded","stage":"gateway"}
    calls that reached orders: 0

Part 5. A slow client against a server with headersTimeout 300
  the client sends one header line every 100 ms and never finishes
  server answered: HTTP/1.1 408 Request Timeout
  then it closed the socket
```

Here is what each part of the code does.

1. **Part 1.** Builds 10,000 seeded latencies and counts the calls each timeout cuts.
2. **The stock service.** One path never answers. The other runs a 1,000 ms query that stops if the response closes early.
3. **Part 2.** Holds a call with no limit and shows the http.get timeout only fires an event.
4. **Part 3.** `AbortSignal.timeout` gives up at 300 ms and the service cancels its query.
5. **Part 4.** The gateway subtracts a fixed 100 ms auth cost and passes the rest. Orders keeps 100 ms and gives the query what remains. Real code measures with `performance.now()`.
6. **Part 5.** A raw TCP client drips headers at a server with a 300 ms header limit.

Without a deadline the app gave up but orders ran its query to the end for nobody. With the header the query stopped at 300 ms and the app got a 504 naming the stage. With 150 ms orders was never called. The slow client got 408.

Try these changes yourself.

1. Change the 1.1 margin in Part 1 to 1.5 and count the calls it cuts.
2. Remove the close listener in the stock service and watch the query run on.
3. Add a third service behind orders with its own reserve.

---

## 13. Common Mistakes

These mistakes turn one slow service into a full outage.

- Trusting the client library's default timeout.
- A read timeout with no total cap.
- Inner timeouts longer than outer ones.
- A fresh full timeout on every hop instead of the time left.
- Work that continues after the caller has gone.
- Retrying a timed out payment without an idempotency key.

---

## 14. Interview Questions

Timeouts come up in every round about calls between services.

| Question | Short Answer |
|---|---|
| Why must every outgoing call have a timeout? | It can hold a socket and a thread forever until the service falls over. |
| Why is a read timeout not enough? | It limits silence between bytes. A server that trickles data never trips it. |
| How do you pick a timeout value? | Measure the dependency and set it a little above p99. |
| What is deadline propagation? | Sending the remaining budget to inner calls so they never outwait the user. gRPC uses grpc-timeout. |
| What does a timeout tell you about a write? | Nothing certain. Retry only with an idempotency key. |
| When do you send 504 or 503 or 408? | 504 for a slow server further down. 503 when shedding load. 408 for a slow client. |
| What is a slowloris attack? | Many connections that send headers very slowly to use up server slots. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- Every outgoing call needs a timeout because many clients wait minutes or forever.
- One call has connect and first byte and idle read limits plus a total cap.
- Set each timeout a little above p99 and keep outer limits longer than inner ones.
- Send the remaining budget as a duration and refuse work once it runs out.
- Limit slow clients and cancel work when the caller leaves.
- A timeout means unknown so retry writes only with an idempotency key.

The next lesson **Circuit Breaker** shows how to stop calling a dependency that keeps timing out so callers fail in milliseconds instead of waiting every time.
