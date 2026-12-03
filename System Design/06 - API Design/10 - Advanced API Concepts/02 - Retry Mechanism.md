# Retry Mechanism

*API Design › Advanced API Concepts*

Source: https://algorithmxlr8.io/api-design/retry-mechanism

A call fails and the easy fix is to send it again. Most network failures are brief such as a reset connection or a database switching to a new primary. A second try often works. The same habit can also charge a buyer twice or turn a 30 second blip into a long outage. A good **retry mechanism** answers three questions. Should this call be tried again? How long should it wait? When should it stop?

![A failed call is retried only if the failure can clear and the call is safe to repeat and limits remain. It then waits for Retry After or a jittered backoff and resends under one request id](../images/retry-mechanism/overview.png)

*Three checks stand between a failure and a retry.*

This lesson covers safe calls and retryable failures and compares full and equal jitter. It then covers Retry-After and limits and retry budgets and amplification across layers and queue consumers. A story from Machilipatnam shows a 30 second failover that became a 26 minute outage.

---

## 1. Understanding the Words

These terms come up whenever a client tries again.

- **Transient failure:** A failure that clears on its own such as a reset connection.
- **Backoff:** Waiting longer after each failed attempt.
- **Jitter:** A random part of the wait so clients do not return together.
- **Retry budget:** A cap on retries as a share of normal traffic.
- **Retry amplification:** Retries at several layers multiplying into many calls.
- **Dead letter queue:** Where a consumer parks messages it gave up on.

> 💡 **Think of It Like This**
> 
> Think about a leaking tap on a Sunday. The plumber does not pick up so you call again after ten minutes and then after half an hour. You avoid ringing at ten o'clock sharp because the whole street had that idea.
> 
> His phone says he is busy until four so you wait. A wrong number means you stop for good. After three tries or by evening you call a different plumber.
> 
> In a joint family the grandmother asks the mother three times. Each time the mother asks her son three times and each time he asks a friend who dials three times. The plumber's phone rings 81 times and he switches it off.
> 
> **The unanswered call is a transient failure. Longer gaps are backoff and dodging ten o'clock is jitter. Busy until four is Retry-After and a wrong number is a 4xx. Three tries or evening are the limits. The family chain is retry amplification and the cure is letting only the mother call.**

---

## 2. When a Retry Is Safe

First ask whether sending the call twice can do harm.

A timeout hides what happened. The request may never have arrived or the work may be done with the reply lost. A retry is safe only when two runs leave the same result as one.

| Method | Retry After a Timeout? |
|---|---|
| GET and HEAD and OPTIONS | Yes |
| PUT and DELETE | Yes because both are idempotent |
| POST | Only with an Idempotency-Key |
| PATCH | Only with a key or an If-Match check |

- **Safe to Retry**: Reads and PUT and DELETE. A POST resending its Idempotency-Key. A call refused before any byte left.
- **Dangerous to Retry**: A POST with no key after a timeout. A PATCH that adds 1 to a counter. Any charge or SMS without its own reference.

`ECONNREFUSED` means the server never saw the request. `ECONNRESET` after the body left means it may have acted.

---

## 3. Which Failures to Retry

Retry only failures that can clear by themselves. A request rejected for its content fails the same way every time.

| Failure | Retry? | Why |
|---|---|---|
| Network error or timeout | Yes if safe | A blip or a slow server |
| 429 | Yes after Retry-After | A limit that resets |
| 502 and 504 | Yes if safe | The upstream was down or slow |
| 503 | Yes and honour Retry-After | Overload or a failover |
| 500 | Rarely and once | Usually a bug that repeats |
| 400 and 422 | Never | The body stays wrong |
| 401 and 403 | Never as is | Refresh the token or ask the user |
| 404 and 409 | Never as is | Missing or in conflict until state changes |

One 409 differs. A key store sends 409 with Retry-After while the first request with that key still runs and a later retry gets the saved answer.

Servers can remove the guessing with a `retryable` flag or a header such as Stripe's `Stripe-Should-Retry`.

---

## 4. Exponential Backoff With Jitter

A fixed short pause keeps hitting a server that needs room. Exponential backoff doubles the wait after each failure up to a cap.

```plaintext
ceiling(n)    = min(cap, base * 2^(n - 1))     n is the retry number

no jitter     wait = ceiling(n)
full jitter   wait = random(0, ceiling(n))
equal jitter  wait = ceiling(n) / 2 + random(0, ceiling(n) / 2)
```

Backoff alone has a flaw. Clients that failed together wait the same time and return together. Jitter breaks that lockstep.

![100 clients fail together and retry twice. With no jitter all fire at 200 ms and again at 600 ms. Full jitter spreads them over 0 to 599 ms. Equal jitter bunches the first retries in 100 to 199 ms](../images/retry-mechanism/jitter.png)

*No jitter makes two spikes and full jitter flattens them.*

Full jitter picks any wait up to the ceiling and spreads clients the most. Equal jitter fixes half the ceiling and randomises the rest so every client pauses at least that half. In Marc Brooker's 2015 AWS comparison no jitter was the clear loser and equal jitter did slightly more work than full jitter. Use full jitter unless you need a minimum pause.

```js
function backoffDelay(retry, { base = 200, cap = 5000, mode = "full" } = {}) {
  const ceiling = Math.min(cap, base * 2 ** (retry - 1));
  if (mode === "equal") return ceiling / 2 + Math.random() * (ceiling / 2);
  return Math.random() * ceiling;
}
```

---

## 5. Honour Retry-After and Know When to Stop

A server's own wait beats your formula. Every loop also needs exits.

Retry-After holds seconds or an HTTP date. Treat a past date as zero. Seconds are safer because a date depends on two clocks agreeing.

```plaintext
HTTP/1.1 503 Service Unavailable
Retry-After: 5

HTTP/1.1 429 Too Many Requests
Retry-After: Wed, 14 Jan 2026 04:30:04 GMT
```

- **Attempt limit.** Three attempts suit calls a user waits on. AWS SDKs use three in standard mode.
- **Time budget.** The call gets a deadline such as 10 seconds and each wait must fit inside it.
- **Attempt timeout.** Each attempt has its own timeout so one hang cannot eat the budget.
- **Cancel on exit.** An AbortSignal drops pending retries when the user leaves the screen.

This loop puts it together for calls that are safe to repeat.

```js
const RETRY_STATUS = new Set([429, 502, 503, 504]);

function retryAfterMs(value) {
  if (!value) return null;
  if (/^\d+$/.test(value)) return Number(value) * 1000;
  const at = Date.parse(value);
  return Number.isNaN(at) ? null : Math.max(0, at - Date.now());
}

async function fetchWithRetry(url, options = {}, { attempts = 3, budgetMs = 10000, base = 300 } = {}) {
  const started = Date.now();
  const requestId = crypto.randomUUID();
  for (let attempt = 1; ; attempt++) {
    let res;
    let error;
    try {
      res = await fetch(url, {
        ...options,
        headers: { ...options.headers, "X-Request-Id": requestId, "X-Attempt": String(attempt) },
        signal: AbortSignal.timeout(3000),
      });
      if (!RETRY_STATUS.has(res.status)) return res;
    } catch (e) {
      error = e;
    }
    const wait = retryAfterMs(res?.headers.get("retry-after")) ?? Math.random() * Math.min(5000, base * 2 ** (attempt - 1));
    const left = budgetMs - (Date.now() - started);
    if (attempt >= attempts || wait > left) {
      if (res) return res;
      throw error;
    }
    console.log(JSON.stringify({ requestId, attempt, status: res?.status ?? error.name, waitMs: Math.round(wait) }));
    await new Promise((r) => setTimeout(r, wait));
  }
}
```

---

## 6. Retry Budgets

Attempt limits cap one call but not the total. When everything fails three attempts per call triple the load at the worst moment.

A retry budget caps retries as a share of traffic. The Google SRE book suggests each client retry only while retries stay under 10 percent of its requests. Outage load then rises to 1.1 times instead of 3 times. A token bucket works well. Each first attempt adds 0.1 token and each retry spends one.

```js
function retryBudget({ ratio = 0.1, max = 20 } = {}) {
  let tokens = max;
  return {
    onFirstAttempt() {
      tokens = Math.min(max, tokens + ratio);
    },
    allowRetry() {
      if (tokens < 1) return false;
      tokens -= 1;
      return true;
    },
  };
}
```

![Retrying at once pushes load from 100 to 300 a second during the outage and none of it succeeds afterwards. With jitter and the budget load stays near 110 and every call succeeds from second 15](../images/retry-mechanism/budget.png)

*The same outage ends on time or never ends.*

gRPC ships `retryThrottling` with `maxTokens` and `tokenRatio`. Envoy and Linkerd have retry budgets and AWS SDKs keep a retry quota.

---

## 7. Retry Amplification Across Layers

Retries hide beyond the app. Gateways retry upstream calls and services wrap queries in helpers and drivers retry quietly.

![One tap sends 3 calls to the gateway and the service gets 9. The driver gets 27 and the database gets 81 queries](../images/retry-mechanism/amplification.png)

*Attempts multiply at every layer that retries.*

Three attempts at four layers make 3 × 3 × 3 × 3 = 81 queries against a failing database. The user waits through all of them for an error.

| Layer | Hidden Retry |
|---|---|
| API gateway | Kong retries an upstream 5 times by default and NGINX tries the next server |
| Service code | A helper that retries each query |
| Database driver | MongoDB drivers retry a read or write once after a primary change |

Choose one layer to retry. It should know whether the call is safe and how long the user will wait and it should hold the idempotency key. That is often the outermost client. Lower layers fail fast and signal do not retry once they give up.

> **Golden Rule**
> 
> Only one layer retries. Every other layer returns the error at once and says whether another try could help.

---

## 8. Retries in Message Consumers

Queues retry on their own. An unacknowledged message comes back and a consumer that always fails on it can loop forever.

![Success acknowledges a message. A transient error brings it back after a longer delay up to 5 deliveries. A permanent error or the fifth failure parks it for a person to fix and replay](../images/retry-mechanism/dlq.png)

*Every message ends done or parked.*

- **Cap deliveries.** SQS uses `maxReceiveCount` and RabbitMQ a dead letter exchange.
- **Back off.** Stretch the visibility timeout or use delay queues.
- **Park permanent errors at once.** A bad pincode fails on delivery five as on delivery one.
- **Alert on parked messages** and let people replay them.
- **Stay idempotent.** A redelivered message may already have worked.

---

## 9. Logging Attempts and What Libraries Do

Invisible retries hide a sick dependency until it falls over.

Keep one request id across every attempt and add an attempt number. One search then finds them all. Alert when the share of retries climbs. AWS SDKs send a fixed `amz-sdk-invocation-id` and `amz-sdk-request` such as `attempt=2; max=3`.

```plaintext
{"requestId":"req_81f","attempt":1,"status":503,"waitMs":216}
{"requestId":"req_81f","attempt":2,"status":503,"waitMs":23}
{"requestId":"req_81f","attempt":3,"status":503,"gaveUp":true}
```

| Library | Out of the Box | Worth Knowing |
|---|---|---|
| AWS SDKs | 3 attempts | Jitter and a retry quota |
| Stripe libraries | Set maxNetworkRetries | Adds idempotency keys |
| gRPC | Needs a retry policy | Full jitter and throttling |
| got for Node.js | 2 retries | Idempotent methods and Retry-After |

Read these defaults before stacking your own loop on top.

---

## 10. A Real Story: The Sankranti Sale That Retried Itself Down

Machilipatnam on the Krishna district coast is known for Kalamkari prints and rolled gold jewellery from hundreds of small workshops.

A startup there sells jewellery from 300 workshops to 5,200 fancy stores across South India through an app. Founder Bhavani Kolluri grew up polishing bangles in her father's workshop and developer Vineeth Chalasani built the backend. At the Sankranti sale the database served 1,800 queries a second.

At 10:04 AM the primary failed and a replica took over in 30 seconds. The outage lasted 26 minutes. The app and the gateway and a query helper and the driver each tried three times so one tap could reach 81 queries. The new primary met about 21,000 a second and fell behind at once.

The order consumer also retried each failed message in place. Thirty seven orders with bad pincodes blocked the good ones behind them. Sales resumed only after Vineeth turned off gateway retries by hand. About 2,000 orders worth roughly ₹1.4 crore were lost.

![At Sankranti one tap could reach 81 database calls and orders stopped for 26 minutes. At Ugadi a tap reached 3 calls and orders stopped for 41 seconds](../images/retry-mechanism/story.png)

*A longer failover now costs seconds instead of half an hour.*

> 💡 **Step by Step**
> 
> - Vineeth found four layers that retried.
> - He turned off retries in the gateway and the driver and deleted the query helper.
> - Only the app retried with full jitter on a 300 ms base and three attempts inside 10 seconds.
> - It got a retry budget of 10 percent of first attempts.
> - During a failover the API answered 503 with Retry-After: 5 at once.
> - Every attempt logged one shared request id and its attempt number.
> - The consumer allowed five delayed deliveries and parked permanent failures at once.

At the Ugadi sale in March a 35 second failover raised load to only 1.1 times normal. Orders resumed six seconds after the new primary came up.

---

## 11. Build Retries With Jitter and a Budget in Node.js

This demo prints seeded backoff waits and retry decisions. Then it runs a retry storm against a budget on a simulated server and counts amplification through real HTTP servers.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const seeded = (seed) => () => {
  seed = (seed + 0x6d2b79f5) | 0;
  let t = Math.imul(seed ^ (seed >>> 15), 1 | seed);
  t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
  return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
};

const pad = (v, n) => String(v).padStart(n);
const BASE = 200;
const CAP = 5000;
const ceiling = (retry, base = BASE, cap = CAP) => Math.min(cap, base * 2 ** (retry - 1));
const jitter = {
  none: (retry) => ceiling(retry),
  full: (retry, random, base, cap) => Math.floor(random() * ceiling(retry, base, cap)),
  equal: (retry, random) => {
    const half = ceiling(retry) / 2;
    return Math.floor(half + random() * half);
  },
};

console.log(`Part 1. Wait before each retry with base ${BASE} ms and cap ${CAP} ms`);
console.log("  retry  ceiling  no jitter  full jitter  equal jitter");
const fullRandom = seeded(42);
const equalRandom = seeded(42);
for (let n = 1; n <= 6; n++) {
  console.log(`  ${pad(n, 5)}  ${pad(ceiling(n), 7)}  ${pad(jitter.none(n), 9)}  ${pad(jitter.full(n, fullRandom), 11)}  ${pad(jitter.equal(n, equalRandom), 12)}`);
}

console.log("\n  100 clients fail at the same moment. Retries 1 and 2 sent in each 100 ms window");
const windows = 7;
const histogram = {};
for (const name of ["none", "full", "equal"]) {
  const random = seeded(7);
  const counts = Array(windows).fill(0);
  for (let c = 0; c < 100; c++) {
    const first = jitter[name](1, random);
    const second = first + jitter[name](2, random);
    for (const at of [first, second]) counts[Math.min(windows - 1, Math.floor(at / 100))]++;
  }
  histogram[name] = counts;
}
console.log("  window ms   no jitter  full jitter  equal jitter");
for (let w = 0; w < windows; w++) {
  const label = `${w * 100} to ${w * 100 + 99}`;
  console.log(`  ${label.padEnd(10)}  ${pad(histogram.none[w], 9)}  ${pad(histogram.full[w], 11)}  ${pad(histogram.equal[w], 12)}`);
}

const NOW = Date.UTC(2026, 0, 14, 4, 30, 0);
const IDEMPOTENT = new Set(["GET", "HEAD", "OPTIONS", "PUT", "DELETE"]);
const RETRY_STATUS = new Set([429, 502, 503, 504]);
const MAX_ATTEMPTS = 3;
const BUDGET_MS = 10000;

const retryAfterMs = (value, now) => {
  if (/^\d+$/.test(value)) return Number(value) * 1000;
  const at = Date.parse(value);
  return Number.isNaN(at) ? null : Math.max(0, at - now);
};

const decide = (c, random) => {
  if (c.status && !RETRY_STATUS.has(c.status)) return `stop   ${c.status} will fail the same way again`;
  const safe = IDEMPOTENT.has(c.method) || Boolean(c.key);
  if (!safe && c.error !== "ECONNREFUSED") return "stop   a POST with no key may already have run";
  if (c.attempt >= MAX_ATTEMPTS) return `stop   all ${MAX_ATTEMPTS} attempts used`;
  const hinted = c.retryAfter ? retryAfterMs(c.retryAfter, NOW) : null;
  const wait = hinted ?? jitter.full(c.attempt, random);
  if (c.elapsed + wait > BUDGET_MS) return `stop   a ${wait} ms wait passes the ${BUDGET_MS / 1000} s budget`;
  return `retry  after ${wait} ms ${hinted === null ? "of full jitter" : "as the server asked"}`;
};

const cases = [
  ["GET  catalogue   connection reset", { method: "GET", error: "ECONNRESET", attempt: 1, elapsed: 300 }],
  ["POST order       timed out, no key", { method: "POST", error: "ETIMEDOUT", attempt: 1, elapsed: 2000 }],
  ["POST order       timed out, key", { method: "POST", key: "k-77", error: "ETIMEDOUT", attempt: 1, elapsed: 2000 }],
  ["POST order       refused, no key", { method: "POST", error: "ECONNREFUSED", attempt: 1, elapsed: 40 }],
  ["GET  catalogue   429 after 3", { method: "GET", status: 429, retryAfter: "3", attempt: 1, elapsed: 120 }],
  ["GET  catalogue   503 date 4 s on", { method: "GET", status: 503, retryAfter: new Date(NOW + 4000).toUTCString(), attempt: 2, elapsed: 900 }],
  ["GET  catalogue   503 third try", { method: "GET", status: 503, attempt: 3, elapsed: 1400 }],
  ["GET  catalogue   503 after 30", { method: "GET", status: 503, retryAfter: "30", attempt: 1, elapsed: 2000 }],
  ["GET  item        404", { method: "GET", status: 404, attempt: 1, elapsed: 80 }],
  ["PUT  cart        401", { method: "PUT", status: 401, attempt: 1, elapsed: 60 }],
  ["PUT  stock       409 old version", { method: "PUT", status: 409, attempt: 1, elapsed: 90 }],
  ["POST order       422, key", { method: "POST", key: "k-79", status: 422, attempt: 1, elapsed: 70 }],
];

console.log(`\nPart 2. Should the client retry? At most ${MAX_ATTEMPTS} attempts inside ${BUDGET_MS / 1000} s`);
const decideRandom = seeded(5);
for (const [label, c] of cases) console.log(`  ${label.padEnd(36)}${decide(c, decideRandom)}`);

const simulate = ({ delay, budget }) => {
  const random = seeded(11);
  const due = new Map();
  const later = (second, item) => {
    if (!due.has(second)) due.set(second, []);
    due.get(second).push(item);
  };
  const capacity = (s) => (s >= 10 && s < 15 ? 0 : 150);
  let tokens = budget ? budget.max : 0;
  const result = { load: [], ok: [], sent: 0, served: 0, dropped: 0, normalAt: null };
  for (let s = 0; s < 40; s++) {
    const fresh = Array.from({ length: 100 }, (_, i) => ({ user: s * 100 + i, attempt: 1 }));
    const batch = [...fresh, ...(due.get(s) ?? [])];
    for (let i = batch.length - 1; i > 0; i--) {
      const j = Math.floor(random() * (i + 1));
      [batch[i], batch[j]] = [batch[j], batch[i]];
    }
    const cap = capacity(s);
    const good = batch.length <= cap ? batch.length : Math.max(0, 2 * cap - batch.length);
    if (budget) tokens = Math.min(budget.max, tokens + fresh.length * budget.ratio);
    batch.forEach((item, i) => {
      if (i < good) return result.served++;
      if (item.attempt >= MAX_ATTEMPTS) return result.dropped++;
      if (budget && tokens < 1) return result.dropped++;
      if (budget) tokens -= 1;
      later(s + 1 + Math.floor(delay(item.attempt, random) / 1000), { ...item, attempt: item.attempt + 1 });
    });
    result.sent += batch.length;
    result.load.push(batch.length);
    result.ok.push(good);
    if (result.normalAt === null && s >= 15 && good === batch.length) result.normalAt = s;
  }
  return result;
};

console.log("\nPart 3. 100 new calls a second. The server handles 150 a second and is down from second 10 to 14");
console.log("  Above 150 a second every extra call wastes the time of one good call");
const marks = [8, 10, 11, 12, 14, 15, 16, 18, 20, 30, 39];
console.log(`  ${"second".padEnd(26)}${marks.map((m) => pad(m, 5)).join("")}`);
const runs = [
  ["retry at once", { delay: () => 0 }],
  ["full jitter only", { delay: (n, random) => jitter.full(n, random, 1000, 8000) }],
  ["jitter + 10% budget", { delay: (n, random) => jitter.full(n, random, 1000, 8000), budget: { ratio: 0.1, max: 20 } }],
];
for (const [name, opts] of runs) {
  const r = simulate(opts);
  console.log(`  ${name.padEnd(22)}load${marks.map((m) => pad(r.load[m], 5)).join("")}`);
  console.log(`  ${"".padEnd(22)}  ok${marks.map((m) => pad(r.ok[m], 5)).join("")}`);
  const back = r.normalAt === null ? "never" : `at second ${r.normalAt}`;
  console.log(`  ${"".padEnd(22)}sent ${r.sent}  users served ${r.served} of 4000  back to normal ${back}`);
}

const listen = (handler) =>
  new Promise((resolve) => {
    const server = http.createServer(handler);
    server.listen(0, "127.0.0.1", () => resolve(server));
  });
const address = (server) => `http://127.0.0.1:${server.address().port}`;

const send = async (url, id) => {
  const res = await fetch(url, { headers: { "x-request-id": id } });
  await res.text();
  return res.status;
};

const withRetries = async (attempts, call, onFail = () => {}) => {
  let status;
  for (let attempt = 1; attempt <= attempts; attempt++) {
    status = await call(attempt);
    if (status < 500) return status;
    onFail(attempt, status);
  }
  return status;
};

const chain = async (tries) => {
  const seen = { gateway: 0, service: 0, driver: 0, database: 0 };
  const ids = new Set();
  const reply = (res, status) => {
    res.writeHead(status);
    res.end();
  };
  const database = await listen((req, res) => {
    seen.database++;
    ids.add(req.headers["x-request-id"]);
    reply(res, 503);
  });
  const service = await listen(async (req, res) => {
    seen.service++;
    const id = req.headers["x-request-id"];
    const status = await withRetries(tries.service, () => {
      seen.driver++;
      return withRetries(tries.driver, () => send(address(database), id));
    });
    reply(res, status);
  });
  const gateway = await listen(async (req, res) => {
    seen.gateway++;
    const status = await withRetries(tries.gateway, () => send(address(service), req.headers["x-request-id"]));
    reply(res, status);
  });
  const random = seeded(3);
  const log = [];
  let waited = 0;
  const status = await withRetries(tries.client, () => send(address(gateway), "req_81f"), (attempt, code) => {
    if (attempt === tries.client) return log.push(`req_81f attempt ${attempt} of ${tries.client} got ${code} and the app gave up after ${waited} ms of waiting`);
    const wait = jitter.full(attempt, random, 300, 5000);
    waited += wait;
    log.push(`req_81f attempt ${attempt} of ${tries.client} got ${code} and waited ${wait} ms on a fake clock`);
  });
  for (const server of [gateway, service, database]) {
    server.closeAllConnections?.();
    server.close();
  }
  return { seen, ids, status, log };
};

console.log("\nPart 4. One tap while the database answers 503 to everything");
for (const [name, tries] of [
  ["every layer tries 3 times", { client: 3, gateway: 3, service: 3, driver: 3 }],
  ["only the app retries", { client: 3, gateway: 1, service: 1, driver: 1 }],
]) {
  const { seen, ids, status, log } = await chain(tries);
  console.log(`  ${name}`);
  console.log(`    gateway saw ${seen.gateway}  service saw ${seen.service}  driver calls ${seen.driver}  database saw ${seen.database}  final status ${status}`);
  console.log(`    request ids in the database log: ${[...ids].join(" ")} on all ${seen.database} lines`);
  if (tries.gateway === 1) for (const line of log) console.log(`    ${line}`);
}
```

Save the file as retry.mjs and run `node retry.mjs` in a terminal.

```plaintext
Part 1. Wait before each retry with base 200 ms and cap 5000 ms
  retry  ceiling  no jitter  full jitter  equal jitter
      1      200        200          120           160
      2      400        400          179           289
      3      800        800          681           740
      4     1600       1600         1071          1335
      5     3200       3200          559          1879
      6     5000       5000         2632          3816

  100 clients fail at the same moment. Retries 1 and 2 sent in each 100 ms window
  window ms   no jitter  full jitter  equal jitter
  0 to 99             0           56             0
  100 to 199          0           68           100
  200 to 299        100           17             0
  300 to 399          0           20            24
  400 to 499          0           28            38
  500 to 599          0           11            38
  600 to 699        100            0             0

Part 2. Should the client retry? At most 3 attempts inside 10 s
  GET  catalogue   connection reset   retry  after 137 ms of full jitter
  POST order       timed out, no key  stop   a POST with no key may already have run
  POST order       timed out, key     retry  after 154 ms of full jitter
  POST order       refused, no key    retry  after 43 ms of full jitter
  GET  catalogue   429 after 3        retry  after 3000 ms as the server asked
  GET  catalogue   503 date 4 s on    retry  after 4000 ms as the server asked
  GET  catalogue   503 third try      stop   all 3 attempts used
  GET  catalogue   503 after 30       stop   a 30000 ms wait passes the 10 s budget
  GET  item        404                stop   404 will fail the same way again
  PUT  cart        401                stop   401 will fail the same way again
  PUT  stock       409 old version    stop   409 will fail the same way again
  POST order       422, key           stop   422 will fail the same way again

Part 3. 100 new calls a second. The server handles 150 a second and is down from second 10 to 14
  Above 150 a second every extra call wastes the time of one good call
  second                        8   10   11   12   14   15   16   18   20   30   39
  retry at once         load  100  100  200  300  300  300  300  300  300  300  300
                          ok  100    0    0    0    0    0    0    0    0    0    0
                        sent 9700  users served 1000 of 4000  back to normal never
  full jitter only      load  100  100  200  249  296  302  301  308  291  302  287
                          ok  100    0    0    0    0    0    0    0    9    0   13
                        sent 9539  users served 1142 of 4000  back to normal never
  jitter + 10% budget   load  100  100  120  109  110  110  101  100  100  100  100
                          ok  100    0    0    0    0  110  101  100  100  100  100
                        sent 4060  users served 3511 of 4000  back to normal at second 15

Part 4. One tap while the database answers 503 to everything
  every layer tries 3 times
    gateway saw 3  service saw 9  driver calls 27  database saw 81  final status 503
    request ids in the database log: req_81f on all 81 lines
  only the app retries
    gateway saw 3  service saw 3  driver calls 3  database saw 3  final status 503
    request ids in the database log: req_81f on all 3 lines
    req_81f attempt 1 of 3 got 503 and waited 216 ms on a fake clock
    req_81f attempt 2 of 3 got 503 and waited 23 ms on a fake clock
    req_81f attempt 3 of 3 got 503 and the app gave up after 239 ms of waiting
```

Here is what each part of the code does.

1. **seeded.** A fixed seed so jitter repeats exactly.
2. **jitter.** The formulas from section 4.
3. **decide.** Stops on a repeating status or an unsafe POST and then checks attempts and Retry-After and the budget.
4. **simulate.** A server for 150 calls a second that drops to zero for five seconds. Past capacity each extra call costs one good call.
5. **The budget option.** Each new call adds 0.1 token up to 20 and each retry spends one.
6. **chain.** Three servers on port 0 where each layer wraps the next in withRetries.

No jitter fired all 100 clients in two windows. The refused POST may retry because it never reached the server. Retrying at once and jitter alone both kept about 300 calls a second on the returning server so it served almost nobody. The budget held load near 110 and the server recovered at once. One tap made 81 database calls and only 3 when the app alone retried.

Try these changes yourself.

1. Make each extra call cost half a good call and see if the storm clears.
2. Raise the budget maximum to 200 tokens and watch the burst at second 11.
3. Let the database fail only its first two calls and compare the call counts.

---

## 12. Common Mistakes

These mistakes turn a small failure into a big one.

- Retrying a POST that has no idempotency key.
- Retrying 400 and 401 and 422.
- Fixed delays or backoff with no jitter.
- Ignoring Retry-After.
- Capping attempts but not total retries.
- Retries in the gateway and the service and the driver.
- Retrying poison messages forever.
- A fresh request id on every attempt.

---

## 13. Interview Questions

Retries come up in almost every API and system design round.

| Question | Short Answer |
|---|---|
| When is a retry safe? | When repeating cannot change the result. |
| Which failures do you retry? | Network errors and timeouts and 429 and 502 and 503 and 504. |
| Which do you never retry? | 400 and 401 and 403 and 404 and 409 and 422 as they are. |
| Why add jitter? | Clients that failed together would retry together. |
| Full or equal jitter? | Full spreads the most. Equal keeps a minimum pause. |
| How do retries stop? | An attempt limit and a time budget and a retry budget. |
| What is retry amplification? | Retries at several layers multiply. Three at four layers make 81 calls. |
| How should a consumer retry? | A few delayed deliveries and then a dead letter queue. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- Retry only calls that are safe to repeat.
- Retry network errors and timeouts and 429 and 502 and 503 and 504.
- Use exponential backoff with full jitter and honour Retry-After.
- Stop at an attempt limit or a time budget.
- Cap retries near 10 percent of traffic.
- Let one layer retry and log every attempt under one id.
- Consumers retry a few times and then park messages.

The next lesson **Timeout Handling** shows how long each attempt should wait before it counts as a failure.
