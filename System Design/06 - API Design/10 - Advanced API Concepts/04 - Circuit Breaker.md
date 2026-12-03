# Circuit Breaker

*API Design › Advanced API Concepts*

Source: https://algorithmxlr8.io/api-design/circuit-breaker

When a service your API depends on goes down your code keeps calling it. Each call waits out its timeout and often its retries. Threads and connections pile up and users wait seconds for an error. A **circuit breaker** notices the failures and stops calling for a time. Callers then fail in milliseconds with a clear error or a fallback.

![Calls go through while the breaker is closed. When too many fail or run slow it opens and calls fail fast with a fallback. After the wait it turns half open and trial calls either close it or open it again](../images/circuit-breaker/overview.png)

*Three states and four moves between them.*

This lesson covers the states and their rules and what counts as a failure. Then come fallbacks and bulkheads and stacking with retries and timeouts plus monitoring and libraries. A story from Rajapalayam shows a hung freight service taking down checkout.

---

## 1. Understanding the Words

These terms come up whenever a breaker guards a call.

- **Closed:** The normal state where calls go through.
- **Open:** The tripped state where calls fail at once without reaching the dependency.
- **Half open:** A test state where trial calls check whether the dependency has recovered.
- **Sliding window:** The recent calls being judged such as the last 20.
- **Slow call:** A success that took longer than a set limit.
- **Fallback:** The answer served in place of the real one.
- **Bulkhead:** A cap on how many calls one dependency may run at once.

> 💡 **Think of It Like This**
> 
> A hotel near a busy railway station books cabs for its guests by ringing a taxi stand down the road.
> 
> One evening the stand stops picking up or sends cabs an hour late. The receptionist does not quit after one missed call. When half of her last ten bookings go wrong she stops ringing for half an hour and sends guests straight to the prepaid auto counter.
> 
> Then she books two cabs as a test. If both come on time she goes back to normal and if one fails she waits again. Her airport shuttle tally is kept apart. Only one bellboy works the cab phone so the rest keep carrying bags.
> 
> **The stand is the dependency and the late cab is a slow call. Ten bookings are the window and not quitting after one miss is the minimum. Half an hour of silence is the open state and the auto counter is the fallback. The two test cabs are half open. The separate shuttle tally is a breaker per dependency and the lone bellboy is a bulkhead.**

---

## 2. The Problem a Breaker Solves

A timeout stops one call from waiting forever. It does not stop the next thousand calls from waiting too.

Say an API gets 50 requests a second and each calls a provider that has stopped answering. With a 2 second limit Little's law says 100 workers are stuck at any moment. Three attempts with backoff push it past 300. Users wait for an error and the provider gets three times its usual traffic.

- **Without a Breaker**: Every call waits out its timeout and retries. Workers pile up and the provider keeps getting hit.
- **With a Breaker**: After enough failures calls fail in under a millisecond. The provider gets quiet time and only a handful of test calls.

Michael Nygard named the pattern in his 2007 book Release It after the electrical breaker that cuts power before a fault spreads.

---

## 3. Three States and the Rules Between Them

A breaker is a small state machine with three states.

| State | Calls | How It Leaves |
|---|---|---|
| Closed | Go through and fill the window | The failure or slow rate crosses its threshold |
| Open | Fail at once with the fallback | The wait time ends |
| Half open | Trials go through and the rest fail fast | All trials pass so it closes. One fails so it opens |

Six settings drive every move.

- **Window.** Count based judges the last N calls and time based the last N seconds.
- **Minimum calls.** No verdict until enough calls are in. Two failures out of three at midnight should not trip it.
- **Failure rate.** Often 50 percent.
- **Slow limit and slow rate.** Calls above say 1.5 s count as slow. A high slow rate opens the breaker before real failures start.
- **Open wait.** How long to reject before testing. 30 seconds is common.
- **Trial calls.** How many half open lets through. Any failure reopens it.

![Ten calls hold 4 healthy answers including a 404 and 6 timeouts or 503 errors. 60 percent passes the 50 percent threshold so the breaker opens](../images/circuit-breaker/window.png)

*A 404 is a healthy answer and stays blue.*

Resilience4j for Spring Boot takes those settings as YAML.

```plaintext
resilience4j.circuitbreaker:
  instances:
    freightQuotes:
      slidingWindowType: COUNT_BASED
      slidingWindowSize: 20
      minimumNumberOfCalls: 10
      failureRateThreshold: 50
      slowCallDurationThreshold: 1500ms
      slowCallRateThreshold: 80
      waitDurationInOpenState: 30s
      permittedNumberOfCallsInHalfOpenState: 3
```

Its defaults react far more slowly with 100 calls judged and a 60 second wait.

---

## 4. What Counts as a Failure

Open when the dependency is unwell and never because callers sent bad input.

| Result | Failure? | Why |
|---|---|---|
| Timeout or refused connection | Yes | No answer came |
| 500 and 502 and 503 and 504 | Yes | The service failed |
| 429 and 408 | Usually yes | It wants less traffic |
| 400 and 404 and 422 | No | A correct answer about bad input |
| Card declined | No | A valid business answer |
| Slow success | Slow rate only | Slowness often comes first |

If 404 counted then a bot probing random pincodes could open the freight breaker for every buyer. Resilience4j has ignoreExceptions and opossum has errorFilter for that job.

---

## 5. Fail Fast With a Clear Error or a Fallback

An open breaker answers in microseconds. What it answers decides what users see.

With no fallback send 503 and a Retry-After equal to the time left open. A 500 would be wrong because nothing in your code broke.

```json
{
  "error": "dependency_unavailable",
  "feature": "freight_quote",
  "message": "Freight quotes are paused for a moment. Your cart is saved.",
  "retryAfterSeconds": 22
}
```

Better still serve one of four fallbacks.

- **Cached Data**: The last good answer with its age shown such as a zone freight rate.
- **Safe Default**: A fixed value such as an empty row of suggestions.
- **Degraded Feature**: Switch off one part such as live tracking and keep ordering open.
- **Queue It for Later**: Accept the work now with 202 Accepted and finish it when the dependency returns.

> **Golden Rule**
> 
> A fallback may show less but must never lie. A payment fallback never says paid.

---

## 6. Isolate Each Dependency

A breaker helps only when one sick service cannot drag the others down.

Give every dependency its own breaker. A global one opens for everything when one provider fails. Go per endpoint when paths fail apart such as slow quotes and healthy tracking.

Breakers need a few seconds to open and slow calls can grab every connection meanwhile. A **bulkhead** caps how many calls each dependency runs at once. Like the walls in a ship's hull it keeps one leak in one compartment.

![A shared pool of 16 lets hanging freight calls take every connection and serves 40 of 500 catalog calls. Bulkheads cap freight at 4 and serve all 500](../images/circuit-breaker/bulkhead.png)

*Walls between pools keep the catalog alive.*

```js
function bulkhead(limit) {
  let running = 0;
  return async (fn, fallback) => {
    if (running >= limit) return fallback(new Error("bulkhead_full"));
    running++;
    try {
      return await fn();
    } finally {
      running--;
    }
  };
}

const freightSlots = bulkhead(4);
const paymentSlots = bulkhead(12);
```

A separate `http.Agent` per dependency with its own `maxSockets` builds the same wall for connections.

---

## 7. Stacking Breakers With Retries and Timeouts

Each layer guards something different. In the right order they help each other.

![A cart call passes a fallback and the breaker and a retry of 3 attempts. Each attempt has a 2 s timeout and a bulkhead slot before it reaches the freight service](../images/circuit-breaker/stack.png)

*Timeout inside retry inside breaker.*

- **Timeout inside.** A hang becomes a quick failure.
- **Retry around it.** A short blip gets another try with backoff.
- **Breaker around both.** It records one result per call. When open it skips every attempt and pause.
- **Fallback outside.** It catches an open circuit and calls that used up their attempts.

```js
const quote = await freightBreaker.call(
  () => withRetry(() => fetch(`${FREIGHT_URL}/quotes/${pincode}`, { signal: AbortSignal.timeout(2000) })),
  () => zoneRate(pincode),
);
```

Out of the box Resilience4j on Spring Boot and the .NET standard resilience handler put retry outside the breaker. The breaker then counts each attempt and the retry must stop on an open circuit. Both orders work when two rules hold.

> **Golden Rule**
> 
> Every attempt has a timeout. No retry ever fires against an open circuit.

---

## 8. Watch Every State Change

A breaker that opens quietly can hide an outage behind fallbacks for days.

- Log every change with the dependency and both states and the rate that tripped it.
- Export state and rejected calls per breaker. Resilience4j publishes `resilience4j.circuitbreaker.state` through Micrometer.
- Page when a money path opens or any breaker stays open past five minutes. Several opens an hour usually means the window is too small.
- Track the share of fallback answers and keep a switch to force a breaker open for planned maintenance.

```plaintext
{"event":"breaker_state","breaker":"freight-quotes","from":"closed","to":"open","failureRate":60,"calls":20}
{"event":"breaker_state","breaker":"freight-quotes","from":"open","to":"half_open","waitedSeconds":30}
{"event":"breaker_state","breaker":"freight-quotes","from":"half_open","to":"closed","trialsPassed":3}
```

---

## 9. Libraries and Service Meshes

You rarely hand write a breaker in production.

| Tool | Where | Worth Knowing |
|---|---|---|
| Resilience4j | Java | Count or time windows and slow call rates |
| Polly | .NET | FailureRatio and BreakDuration in a pipeline with retry |
| opossum | Node.js | Own timeout and fallback and open events |
| Envoy and Istio | Service mesh | Outlier detection ejects a host after 5 straight 5xx |

```js
import CircuitBreaker from "opossum";

const breaker = new CircuitBreaker(getFreightQuote, {
  timeout: 2000,
  errorThresholdPercentage: 50,
  volumeThreshold: 10,
  resetTimeout: 30000,
  errorFilter: (err) => err.status >= 400 && err.status < 500 && err.status !== 429,
});

breaker.fallback((pincode) => ({ rupees: zoneRate(pincode), estimate: true }));
breaker.on("open", () => alertTeam("freight-quotes breaker opened"));

const quote = await breaker.fire(pincode);
```

A mesh sidecar does similar work with no code change.

```plaintext
apiVersion: networking.istio.io/v1
kind: DestinationRule
metadata:
  name: freight
spec:
  host: freight.internal
  trafficPolicy:
    connectionPool:
      tcp:
        maxConnections: 20
      http:
        http1MaxPendingRequests: 10
    outlierDetection:
      consecutive5xxErrors: 5
      interval: 10s
      baseEjectionTime: 30s
      maxEjectionPercent: 50
```

Envoy's circuit breaker limits such as max_connections are really bulkheads. Outlier detection ejects one bad host for a while but cannot help when every host is down. Keep an app breaker for fallbacks.

---

## 10. A Real Story: The Freight Quotes That Froze Checkout

Rajapalayam in Virudhunagar district of Tamil Nadu is known for its cotton mills and its gauze and bandage cloth.

A startup there sells gauze and bandages from about 70 mills to 3,400 hospitals and pharmacies across South India. Founder Karpagam Gurusamy grew up beside her father's gauze looms and developer Balamurugan Nagarajan built the ordering API.

The cart page fetched a freight quote from a courier aggregator on every view with a 2 second timeout and two retries. Each of two servers shared one pool of 40 connections across freight and payments and GST invoices.

One October morning in the dengue season the aggregator stopped answering. Each cart view spent 6.6 seconds on attempts and backoff before an error. At 12 views a second freight held all 80 connections within a minute and payment confirmations failed for want of one. Checkout was down for 48 minutes and about 610 orders worth ₹38 lakh went to phone calls or rivals. The retries also hit the aggregator 36 times a second instead of 12.

> 💡 **Step by Step**
> 
> - Each dependency got its own breaker. Freight judged the last 20 calls after 10 and opened at 50 percent failures or 80 percent calls above 1.5 seconds.
> - The breaker wrapped the retry and each attempt kept its timeout.
> - An open freight breaker served a nightly zone rate table marked as an estimate. The invoice used the real rate.
> - Invoice requests queued when their breaker opened. Payments got a clear message to try again and no pretend fallback.
> - Each server gave freight its own pool of 15 and payments 30.
> - State changes posted to the team chat and a breaker open past five minutes paged the person on call.

![October carts waited 6.6 seconds while freight held all 80 connections and checkout was down 48 minutes. January carts showed instant estimates with freight capped at 30 and checkout never stopped](../images/circuit-breaker/story.png)

*Same provider failure and a far smaller bill.*

The aggregator failed again in January for 22 minutes. The breaker opened eight seconds in and checkout never stopped. Estimates missed the final freight by ₹14 an order on average.

---

## 11. Build a Circuit Breaker in Node.js

This demo builds a breaker with a fake clock so every run prints the same output. A freight service hangs from second 10 to second 31 while 100 calls arrive 500 ms apart.

The code needs Node.js 18 or newer and uses no packages.

```js
const clock = { ms: 0 };
const secs = (ms) => `${(ms / 1000).toFixed(1)} s`;

class CircuitOpenError extends Error {
  constructor(name) {
    super(`${name} circuit is open`);
    this.code = "CIRCUIT_OPEN";
  }
}

const isFailure = (o) => o.error !== undefined || o.status >= 500 || o.status === 429 || o.status === 408;

class CircuitBreaker {
  constructor(name, options = {}) {
    this.name = name;
    this.windowSize = options.windowSize ?? 10;
    this.minimumCalls = options.minimumCalls ?? 5;
    this.failureRate = options.failureRate ?? 50;
    this.slowCallMs = options.slowCallMs ?? 600;
    this.slowCallRate = options.slowCallRate ?? 80;
    this.openMs = options.openMs ?? 8000;
    this.trialCalls = options.trialCalls ?? 3;
    this.onChange = options.onChange ?? (() => {});
    this.state = "closed";
    this.window = [];
    this.trialsStarted = 0;
    this.trialsPassed = 0;
    this.openedAt = 0;
    this.rejected = 0;
  }

  moveTo(state, reason) {
    const from = this.state;
    this.state = state;
    this.window = [];
    this.trialsStarted = 0;
    this.trialsPassed = 0;
    if (state === "open") this.openedAt = clock.ms;
    this.onChange({ name: this.name, from, to: state, at: clock.ms, reason });
  }

  allow() {
    if (this.state === "open" && clock.ms - this.openedAt >= this.openMs) this.moveTo("half_open", `waited ${secs(this.openMs)}`);
    if (this.state === "open") return false;
    if (this.state === "half_open") {
      if (this.trialsStarted >= this.trialCalls) return false;
      this.trialsStarted++;
    }
    return true;
  }

  record(outcome) {
    const failed = isFailure(outcome);
    const slow = !failed && outcome.ms >= this.slowCallMs;
    if (this.state === "half_open") {
      if (failed || slow) return this.moveTo("open", `trial call ${failed ? "failed" : "was slow"}`);
      this.trialsPassed++;
      if (this.trialsPassed === this.trialCalls) this.moveTo("closed", `${this.trialCalls} trial calls passed`);
      return;
    }
    this.window.push({ failed, slow });
    if (this.window.length > this.windowSize) this.window.shift();
    if (this.window.length < this.minimumCalls) return;
    const n = this.window.length;
    const failRate = Math.round((100 * this.window.filter((c) => c.failed).length) / n);
    const slowRate = Math.round((100 * this.window.filter((c) => c.slow).length) / n);
    if (failRate >= this.failureRate) this.moveTo("open", `failure rate ${failRate}% of last ${n} calls`);
    else if (slowRate >= this.slowCallRate) this.moveTo("open", `slow call rate ${slowRate}% of last ${n} calls`);
  }

  async call(fn, fallback) {
    if (!this.allow()) {
      this.rejected++;
      return fallback(new CircuitOpenError(this.name));
    }
    let outcome;
    try {
      outcome = await fn();
    } catch (error) {
      outcome = { error: error.code, ms: error.ms ?? 0 };
    }
    this.record(outcome);
    return isFailure(outcome) ? fallback(outcome) : outcome;
  }
}

const TIMEOUT_MS = 1000;
const stats = { sickAttempts: 0, waitedMs: 0 };

const freightService = (pincode) => {
  if (clock.ms >= 10000 && clock.ms < 31000) {
    stats.sickAttempts++;
    return { hang: true };
  }
  if (pincode === "000000") return { status: 404, ms: 40 };
  return { status: 200, ms: 80, rupees: 380 };
};

const withTimeout = async (pincode) => {
  const answer = freightService(pincode);
  if (answer.hang || answer.ms > TIMEOUT_MS) {
    stats.waitedMs += TIMEOUT_MS;
    throw Object.assign(new Error("timeout"), { code: "TIMEOUT", ms: TIMEOUT_MS });
  }
  return answer;
};

const withRetry = async (pincode) => {
  const pauses = [100, 200];
  for (let attempt = 1; ; attempt++) {
    try {
      return await withTimeout(pincode);
    } catch (error) {
      if (attempt === 3) throw error;
      stats.waitedMs += pauses[attempt - 1];
    }
  }
};

const zoneRate = () => ({ status: 200, ms: 0, rupees: 420, estimate: true });
const pincodes = ["626117", "600001", "560001", "641001", "682001", "625001", "000000"];

console.log("Part 1. What counts as a failure");
const samples = [
  ["200 in 80 ms", { status: 200, ms: 80 }],
  ["200 in 900 ms", { status: 200, ms: 900 }],
  ["404 Not Found", { status: 404, ms: 40 }],
  ["422 Unprocessable", { status: 422, ms: 30 }],
  ["429 Too Many Requests", { status: 429, ms: 20 }],
  ["503 Unavailable", { status: 503, ms: 15 }],
  ["timeout at 1000 ms", { error: "TIMEOUT", ms: 1000 }],
  ["ECONNREFUSED", { error: "ECONNREFUSED", ms: 2 }],
];
for (const [label, o] of samples) {
  const verdict = isFailure(o) ? "failure" : o.ms >= 600 ? "slow call" : "healthy answer";
  console.log(`  ${label.padEnd(22)} ${verdict}`);
}

console.log("");
console.log("Part 2. One breaker against a freight service that hangs from 10 s to 31 s");
const run = { kind: null, from: 0, to: 0, count: 0 };
const flush = () => {
  if (!run.count) return;
  const when = run.from === run.to ? secs(run.from).padStart(6) : `${secs(run.from)} to ${secs(run.to)}`;
  console.log(`  ${when.padStart(15)}  ${String(run.count).padStart(2)} ${run.count === 1 ? "call " : "calls"} ${run.kind}`);
  run.count = 0;
};
const note = (kind) => {
  if (run.kind !== kind) flush();
  if (!run.count) Object.assign(run, { kind, from: clock.ms });
  run.to = clock.ms;
  run.count++;
};
const freight = new CircuitBreaker("freight", {
  onChange: (e) => {
    flush();
    console.log(`  ${secs(e.at).padStart(15)}  ${e.from} -> ${e.to}   ${e.reason}`);
  },
});
let answered = 0;
let fallbacks = 0;
for (let i = 0; i < 100; i++) {
  clock.ms = i * 500;
  const pincode = pincodes[i % pincodes.length];
  const quote = await freight.call(
    () =>
      withTimeout(pincode).then(
        (ok) => (note("answered by the service"), ok),
        (error) => (note("timed out after 1000 ms and got the zone rate"), Promise.reject(error)),
      ),
    (why) => {
      fallbacks++;
      if (why.code === "CIRCUIT_OPEN") note("rejected in 0 ms and got the ₹420 zone rate");
      return zoneRate();
    },
  );
  if (!quote.estimate) answered++;
}
flush();
console.log(`  calls 100   reached the service ${100 - freight.rejected}   rejected by the breaker ${freight.rejected}`);
console.log(`  real answers ${answered}   zone rate fallbacks ${fallbacks}   errors shown to buyers 0`);

console.log("");
console.log("Part 3. The same 100 calls stacked four ways");
console.log("  stack                                  calls to the sick service   time lost to timeouts");
const stacks = [
  ["timeout only", false, withTimeout],
  ["retry around timeout", false, withRetry],
  ["breaker around timeout", true, withTimeout],
  ["breaker around retry around timeout", true, withRetry],
];
for (const [label, useBreaker, inner] of stacks) {
  Object.assign(stats, { sickAttempts: 0, waitedMs: 0 });
  const breaker = new CircuitBreaker("freight");
  for (let i = 0; i < 100; i++) {
    clock.ms = i * 500;
    const pincode = pincodes[i % pincodes.length];
    if (useBreaker) await breaker.call(() => inner(pincode), zoneRate);
    else await inner(pincode).catch(zoneRate);
  }
  console.log(`  ${label.padEnd(37)}  ${String(stats.sickAttempts).padStart(25)}   ${secs(stats.waitedMs).padStart(21)}`);
}

console.log("");
console.log("Part 4. Ten seconds of a hanging freight service with 16 pooled connections");
const runPool = (limits) => {
  const busy = { freight: [], catalog: [] };
  const result = { freight: [0, 0], catalog: [0, 0] };
  const inUse = (kind, now) => busy[kind].filter((end) => end > now).length;
  for (let now = 0; now < 10000; now += 10) {
    const arrivals = [];
    if (now % 50 === 0) arrivals.push(["freight", 1000]);
    if (now % 20 === 0) arrivals.push(["catalog", 20]);
    for (const [kind, holdMs] of arrivals) {
      result[kind][1]++;
      const total = inUse("freight", now) + inUse("catalog", now);
      const own = limits.shared ? total : inUse(kind, now);
      const cap = limits.shared ? limits.shared : limits[kind];
      if (own >= cap) continue;
      busy[kind].push(now + holdMs);
      result[kind][0]++;
    }
  }
  return result;
};
console.log("  pool setup                     catalog calls served   freight calls let in");
for (const [label, limits] of [["one shared pool of 16", { shared: 16 }], ["freight 4 and catalog 12", { freight: 4, catalog: 12 }]]) {
  const r = runPool(limits);
  console.log(`  ${label.padEnd(29)}  ${`${r.catalog[0]} of ${r.catalog[1]}`.padStart(20)}   ${`${r.freight[0]} of ${r.freight[1]}`.padStart(20)}`);
}
```

Save the file as breaker.mjs and run `node breaker.mjs` in a terminal.

```plaintext
Part 1. What counts as a failure
  200 in 80 ms           healthy answer
  200 in 900 ms          slow call
  404 Not Found          healthy answer
  422 Unprocessable      healthy answer
  429 Too Many Requests  failure
  503 Unavailable        failure
  timeout at 1000 ms     failure
  ECONNREFUSED           failure

Part 2. One breaker against a freight service that hangs from 10 s to 31 s
   0.0 s to 9.5 s  20 calls answered by the service
  10.0 s to 12.0 s   5 calls timed out after 1000 ms and got the zone rate
           12.0 s  closed -> open   failure rate 50% of last 10 calls
  12.5 s to 19.5 s  15 calls rejected in 0 ms and got the ₹420 zone rate
           20.0 s  open -> half_open   waited 8.0 s
           20.0 s   1 call  timed out after 1000 ms and got the zone rate
           20.0 s  half_open -> open   trial call failed
  20.5 s to 27.5 s  15 calls rejected in 0 ms and got the ₹420 zone rate
           28.0 s  open -> half_open   waited 8.0 s
           28.0 s   1 call  timed out after 1000 ms and got the zone rate
           28.0 s  half_open -> open   trial call failed
  28.5 s to 35.5 s  15 calls rejected in 0 ms and got the ₹420 zone rate
           36.0 s  open -> half_open   waited 8.0 s
  36.0 s to 37.0 s   3 calls answered by the service
           37.0 s  half_open -> closed   3 trial calls passed
  37.5 s to 49.5 s  25 calls answered by the service
  calls 100   reached the service 55   rejected by the breaker 45
  real answers 48   zone rate fallbacks 52   errors shown to buyers 0

Part 3. The same 100 calls stacked four ways
  stack                                  calls to the sick service   time lost to timeouts
  timeout only                                                  42                  42.0 s
  retry around timeout                                         126                 138.6 s
  breaker around timeout                                         7                   7.0 s
  breaker around retry around timeout                           21                  23.1 s

Part 4. Ten seconds of a hanging freight service with 16 pooled connections
  pool setup                     catalog calls served   freight calls let in
  one shared pool of 16                     40 of 500             160 of 200
  freight 4 and catalog 12                 500 of 500              40 of 200
```

Here is what each part of the code does.

1. **isFailure.** Timeouts and connection errors and 5xx and 429 and 408 fail. Other 4xx answers are healthy.
2. **CircuitBreaker.** Judges the last 10 results once 5 are in. It opens at 50 percent failures or 80 percent slow calls and waits 8 s before 3 trials.
3. **call.** Rejects at once when open and hands the reason to the fallback.
4. **withTimeout and withRetry.** An attempt gives up at 1000 ms and the retry makes 3 attempts.
5. **Part 3.** Sends the same calls through four stacks.
6. **runPool.** A 10 ms tick loop where hung freight calls hold a connection for 1000 ms and catalog calls for 20 ms.

Five timeouts opened the breaker. Two trials failed during the outage and it closed six seconds after recovery. All 100 calls got an answer. Wrapping the retry cut calls to the hung service from 126 to 21 and bulkheads served all 500 catalog calls.

Try these changes yourself.

1. Make the outage answer 200 in 900 ms and watch the slow call rate open the breaker.
2. Set trialCalls to 1 and see how much sooner it closes.
3. Give freight 12 connections and catalog 4 in Part 4.

---

## 12. Common Mistakes

These mistakes leave a breaker that protects nothing.

- One global breaker for every dependency.
- Counting 400 and 404 as failures.
- No minimum number of calls so two failures trip it.
- A fallback that pretends a payment worked.
- Retries that keep firing while the circuit is open.
- No logs or alerts on state changes.
- One shared connection pool for every outgoing call.

---

## 13. Interview Questions

Breakers come up in almost every round about services calling services.

| Question | Short Answer |
|---|---|
| What problem does a circuit breaker solve? | Callers stop waiting on a failing dependency. They fail fast and it gets room to recover. |
| What are the three states? | Closed lets calls through. Open rejects them. Half open sends trial calls. |
| When does a breaker open? | When failures or slow calls in a sliding window pass a threshold after enough calls. |
| Should a 404 open the breaker? | No. The dependency answered and the caller was wrong. |
| What does a caller get while it is open? | A fast 503 with Retry-After or a fallback. |
| Why not one global breaker? | One sick service would block calls to healthy ones. |
| What is a bulkhead? | A separate pool or limit per dependency so one slow service cannot take every connection. |
| How do you order timeout and retry and breaker? | Timeout per attempt inside the retry and the breaker around both. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- A breaker stops calling a failing dependency so callers fail fast.
- Closed lets calls through and open rejects them and half open tests recovery.
- It opens when failures or slow calls pass a threshold after a minimum number of calls.
- Timeouts and 5xx count and most 4xx answers do not.
- Serve a clear 503 or an honest fallback.
- Give each dependency its own breaker and bulkhead.
- Stack timeout inside retry inside breaker and alert on every state change.

The next lesson **Bulk APIs** shows how to send many records in one request and report which ones failed.
