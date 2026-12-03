# Throttling

*API Design › API Security*

Source: https://algorithmxlr8.io/api-design/throttling

A rate limit refuses one caller who goes over a quota. It does not help when thousands of honest clients arrive together and the server itself is the bottleneck. Throttling keeps the server working under pressure. It slows or queues or drops the least important work so the important calls still finish in time.

![A call with a free slot runs at full speed. Otherwise it waits in a bounded queue and a full queue means 503 at once](../images/throttling/overview.png)

*Accept what fits and refuse the rest quickly.*

This lesson covers throttling against rate limiting and the leaky bucket as a queue. It explains concurrency limits and load shedding and priority classes and adaptive limits. Then come backpressure and slow providers and polite clients. A story from Malegaon shows an iftar rush that buried a food app. Then you will simulate an overloaded server on a fake clock.

---

## 1. Understanding the Words

These terms come up whenever a system is under pressure.

- **Throttling:** Controlling how fast work is accepted so the server keeps up.
- **Concurrency limit:** The most requests a server or endpoint works on at one moment. These are the calls in flight.
- **Bounded queue:** A waiting line with a fixed size that refuses new work when full.
- **Load shedding:** Dropping some work on purpose when the whole service is overloaded.
- **Backpressure:** A full stage pushing back on the stage before it.
- **AIMD:** Additive increase and multiplicative decrease. Raise a limit slowly and cut it fast.

> 💡 **Think of It Like This**
> 
> Think about lunch at a big wedding in a small town. The hall seats 120 and guests eat in batches. An uncle at the door lets people in only as seats free up. The lobby holds 60 and when it fills he says the next round starts in twenty minutes.
> 
> Elders sit first and the caterer's boys eat last. Puris come from two pans at a fixed pace and servers carry them out no faster. If the kitchen slows the uncle lets in smaller batches. Guests pushing at the door only slow everyone down.
> 
> **The 120 seats are the concurrency limit and the lobby is the bounded queue. Twenty minutes is a 503 with Retry-After. Elders first is priority. The pace of the pans is a leaky bucket before a slow dependency. Smaller batches are adaptive throttling. The pushing guests are clients that retry too fast.**

---

## 2. Rejecting Versus Slowing Down

The two ideas protect different things and treat extra calls differently.

- **Rate Limiting**: Protects fairness between callers. Calls over a key's quota get 429 even when the server is idle.
- **Throttling**: Protects the server. It watches current load and slows or queues or sheds work so accepted calls still finish.

| Response to Pressure | What Happens | Good For |
|---|---|---|
| Delay or queue | The call waits briefly for a free slot | Bursts that pass in seconds |
| Degrade | The call gets cached or cheaper data | Feeds and search |
| Shed | The call is refused at once with 503 | Low priority work |

**The leaky bucket as a queue.** The last lesson used it to count calls. As a throttle it is a real queue of fixed size that leaks calls to the backend at a fixed rate. A burst waits in the bucket and comes out as a steady stream.

![Twelve calls arrive together. Up to 10 wait in the bucket and leak out one every 200 ms. Extra calls are refused or parked in a job queue](../images/throttling/leaky-bucket.png)

*The bucket turns a spike into an even flow.*

NGINX does this with `limit_req`. The burst value is the bucket size and extra calls are delayed to match the rate. Keyed by the server name it throttles the endpoint as a whole.

```plaintext
limit_req_zone $server_name zone=checkout:1m rate=200r/s;

location /api/checkout {
    limit_req zone=checkout burst=400;
    limit_req_status 503;
}
```

---

## 3. Concurrency Limits and Little's Law

A rate limit counts calls per second. A concurrency limit counts calls open right now and under pressure that matters more.

Little's law says calls in flight equal arrival rate times time per call. If each call takes 0.1 seconds then 40 arrivals a second keep about 4 open. If the database slows to 2 seconds a call the same rate keeps 80 open and each holds memory and a socket and a connection.

![At 0.1 seconds per call the arrival rate keeps 4 calls open. At 2 seconds per call the same rate keeps 80 open](../images/throttling/littles-law.png)

*The rate stayed the same while open work grew twenty times.*

A per second rule lets all 80 pile up because the rate never changed. A limit of 8 in flight refuses the extra work as soon as calls slow down. Set it per server or per endpoint so one slow route cannot take every slot.

```js
function concurrencyLimit({ max, queueMax, waitMs }) {
  let inFlight = 0;
  const waiting = [];
  const release = () => {
    const next = waiting.shift();
    if (next) {
      clearTimeout(next.timer);
      next.resolve(true);
    } else inFlight--;
  };
  return async function acquire() {
    if (inFlight < max) {
      inFlight++;
      return release;
    }
    if (waiting.length >= queueMax) return null;
    const ok = await new Promise((resolve) => {
      const entry = { resolve };
      entry.timer = setTimeout(() => {
        waiting.splice(waiting.indexOf(entry), 1);
        resolve(false);
      }, waitMs);
      waiting.push(entry);
    });
    return ok ? release : null;
  };
}

const checkoutSlots = concurrencyLimit({ max: 64, queueMax: 128, waitMs: 2000 });

async function handleCheckout(req, res) {
  const release = await checkoutSlots();
  if (!release) {
    res.writeHead(503, { "Retry-After": "5", "Content-Type": "application/json" });
    return res.end(JSON.stringify({ error: "busy", retryAfter: 5 }));
  }
  try {
    await placeOrder(req, res);
  } finally {
    release();
  }
}
```

A finished call hands its slot straight to the next waiter. A call that waits past `waitMs` gets a fast 503 instead of hanging.

---

## 4. Load Shedding and Priority Classes

When every server is full the goal is to fail cheap and unimportant calls so valuable ones still pass.

| Class | Examples | Under Pressure |
|---|---|---|
| Critical | Checkout and payment callbacks | Shed last |
| Normal | Menus and search and tracking | Serve cached data or shed |
| Low | Reports and CSV exports | Shed first |

Tag each request at the edge from its route and the caller's plan so paid customers can sit above free ones. When a queue is full a critical call can push out a waiting low one.

![Normal load refuses nothing. High load refuses exports and bulk reports. Severe load adds search and browsing. Critical load keeps only checkout and payment callbacks](../images/throttling/shedding.png)

*Each level of load gives up the next least valuable work.*

A shed call should fail fast and say when to come back. Use 429 when one caller passed its own quota and 503 when the service is overloaded for everyone.

```plaintext
HTTP/1.1 503 Service Unavailable
Retry-After: 900
Content-Type: application/json

{"error":"overloaded","detail":"Exports are paused during the evening rush.","retryAfter":900}
```

> **Golden Rule**
> 
> Shed early and cheaply. A refusal in 2 ms costs nothing while a timeout after 30 seconds costs a slot and a socket and the user's patience.

---

## 5. Adaptive Throttling

A fixed limit is a guess. Adaptive throttling watches latency and errors and moves the limit by itself.

The usual rule is AIMD which TCP uses to share networks. While calls come back fast the limit grows by one. When latency crosses a target or errors rise it is cut in half.

| Limit Now | Latency Seen | Rule With a 150 ms Target | Next Limit |
|---|---|---|---|
| 6 | 150 ms | At the target so add 1 | 7 |
| 7 | 175 ms | Over the target so halve | 3 |
| 3 | 100 ms | Under again so add 1 | 4 |

Little's law shows where it settles. Four cores at 100 ms a call finish 40 calls a second so about 4 can be open before calls wait. Netflix open sourced `concurrency-limits` for Java and Envoy has an adaptive concurrency filter.

---

## 6. Backpressure Through the System

Backpressure means every stage refuses work it cannot finish instead of quietly piling it up.

- **Bound every queue.** An unbounded one moves the overload into memory until the process crashes.
- **Time out every wait.** A call older than its client's timeout is wasted work.
- **Pass the deadline along.** gRPC sends the time left so later services can skip dead work.
- **Reject at the front.** Refusing at the gateway is far cheaper than after the query.
- **Match the pools.** 500 calls in flight over 20 database connections just queue in the pool.

---

## 7. Throttling Calls to a Slow Provider

Payment and SMS providers have their own limits and bad days.

1. Pace outgoing calls with a leaky bucket just under the provider's limit.
2. Give each provider its own slots so a slow one cannot take every worker. This is a bulkhead.
3. Send work that can wait such as an order SMS through a background job queue.
4. Read the provider's 429 and Retry-After instead of retrying in a loop.
5. Set short timeouts. Module 10 covers timeouts and circuit breakers.

```js
function paced(perSecond, maxWaiting) {
  const gap = 1000 / perSecond;
  let nextFree = 0;
  return async (task) => {
    const now = Date.now();
    const start = Math.max(now, nextFree);
    if ((start - now) / gap >= maxWaiting) throw new Error("provider_busy");
    nextFree = start + gap;
    await new Promise((r) => setTimeout(r, start - now));
    return task();
  };
}

const viaPaymentProvider = paced(18, 54);
const order = await viaPaymentProvider(() => provider.createOrder(cart));
```

The provider allows 20 calls a second so the pacer sends 18. With at most 54 waiting no call waits more than about 3 seconds.

---

## 8. Client Side Throttling and Retries

Clients can make an overload better or much worse.

A search box that calls the API on every keystroke sends 8 calls for one word. Debouncing waits until typing stops for 300 ms and sends one. Throttling a scroll event sends at most one call per interval.

```js
function debounce(fn, waitMs) {
  let timer;
  return (...args) => {
    clearTimeout(timer);
    timer = setTimeout(() => fn(...args), waitMs);
  };
}

const searchMenu = debounce((text) => fetch(`/api/menu/search?q=${encodeURIComponent(text)}`), 300);
```

Retries can turn a slowdown into an outage. Slow calls pass the client timeout and every client retries at once.

![A slow server makes calls time out. Clients retry together and the load triples which slows the server further. The fix is honouring Retry After with a cap and jitter](../images/throttling/retry-storm.png)

*Retries without manners feed the overload that caused them.*

Module 10 covers retries in depth. The short version is below.

- Honour Retry-After on 429 and 503.
- Cap retries at two or three with growing waits and random jitter.
- Retry at one layer only because layers multiply.
- Keep a retry budget such as 10 percent of calls.

The Google SRE book adds client side adaptive throttling. A client that sees accepts fall behind its requests refuses some calls locally.

---

## 9. A Real Story: The Iftar Rush That Buried the Servers

Malegaon in Nashik district is a powerloom town whose old lanes fill with food stalls every Ramzan evening.

A startup there runs a food ordering app for about 120 restaurants and home kitchens. Founder Aafreen Bagwan saw orders jump from 25 a minute to 420 in the 40 minutes before iftar. Developer Junaid Inamdar ran two Node.js servers with no limit on calls in flight and 20 database connections each. The payment provider allowed 20 order creation calls a second. Restaurant owners also pulled 4 second CSV exports right before iftar.

On the first Friday of Ramzan it all arrived together. Calls in flight per server passed 900 and checkout p95 went from 400 ms to 19 seconds. The app retried three times at once after a 10 second timeout so servers saw 3.1 times the real traffic. The provider answered 38 percent of order calls with 429 and the server retried those in a tight loop. About 2,100 checkouts failed in 35 minutes.

> 💡 **Step by Step**
> 
> - Junaid capped each server at 64 calls in flight with a queue of 128 and a 2 second wait cap.
> - The gateway tagged classes. Checkout came first and reports and exports came last.
> - Under pressure exports got a 503 and a Retry-After header and the dashboard offered to email the file after iftar.
> - Order calls went through a leaky bucket at 18 a second.
> - SMS moved to a job queue drained at 8 a second.
> - AIMD tuned the checkout limit against an 800 ms p95 target.
> - The app honoured Retry-After with two jittered retries and a 300 ms search debounce.

![Before and after at the peak. Open calls on each server fell from over 900 to 64. Checkout p95 fell from 19 s to 1.2 s and traffic from 3.1 to 1.1 times real orders. Provider 429s fell to 0 and failed checkouts from 2,100 to 90](../images/throttling/story.png)

*Saying no early to cheap work kept checkout fast.*

Aafreen spent the rest of Ramzan reading thank you notes from restaurant owners.

---

## 10. Simulate an Overloaded Server in Node.js

This demo runs a server on a fake clock in 10 ms ticks where four cores share their time among calls in flight. It compares no limits with a bounded queue and then adds priority and retries and a leaky bucket and AIMD.

The code needs Node.js 18 or newer and uses no packages.

```js
const TICK = 10;

const steady = (perSecond, fromMs, toMs, cls, work, timeout) => {
  const list = [];
  for (let i = 0; fromMs + (i * 1000) / perSecond < toMs; i++) {
    list.push({ at: Math.round(fromMs + (i * 1000) / perSecond), cls, work, timeout });
  }
  return list;
};

const RANK = { checkout: 0, report: 1 };

const simulate = ({ requests, cores = 4, limit = Infinity, queueMax = Infinity, priority = false, retryDelay }) => {
  let pending = requests.map((r, user) => ({ ...r, user, tries: 1 }));
  const active = [];
  const queue = [];
  const s = { seen: 0, ok: 0, timeout: 0, rejected: 0, wasted: 0, slowest: 0, peak: 0, served: new Set(), byClass: {} };
  const tally = (r, key) => {
    s.byClass[r.cls] ??= { total: 0, ok: 0, timeout: 0, rejected: 0 };
    s.byClass[r.cls][key]++;
  };
  const fail = (r, now, key) => {
    s[key]++;
    tally(r, key);
    if (retryDelay && r.tries < 4) pending.push({ ...r, at: now + retryDelay(r), tries: r.tries + 1, gaveUp: false });
  };
  for (let now = 0; now <= 12000; now += TICK) {
    const due = pending.filter((r) => r.at <= now);
    pending = pending.filter((r) => r.at > now);
    for (const r of due) {
      s.seen++;
      if (r.tries === 1) tally(r, "total");
      r.left = r.work;
      if (active.length < limit) active.push(r);
      else if (queue.length < queueMax) queue.push(r);
      else {
        const victim = priority ? queue.findLastIndex((q) => RANK[q.cls] > RANK[r.cls]) : -1;
        if (victim === -1) fail(r, now, "rejected");
        else {
          fail(queue.splice(victim, 1)[0], now, "rejected");
          queue.push(r);
        }
      }
      if (priority) queue.sort((a, b) => RANK[a.cls] - RANK[b.cls]);
    }
    for (let i = queue.length - 1; i >= 0; i--) {
      if (now - queue[i].at >= queue[i].timeout) fail(queue.splice(i, 1)[0], now, "timeout");
    }
    const share = Math.min(TICK, (cores * TICK) / Math.max(1, active.length));
    for (let i = active.length - 1; i >= 0; i--) {
      const r = active[i];
      r.left -= share;
      if (r.gaveUp) s.wasted += share;
      if (!r.gaveUp && now + TICK - r.at >= r.timeout && r.left > 0) {
        r.gaveUp = true;
        fail(r, now, "timeout");
      }
      if (r.left <= 0) {
        active.splice(i, 1);
        if (!r.gaveUp) {
          s.ok++;
          tally(r, "ok");
          s.served.add(r.user);
          s.slowest = Math.max(s.slowest, now + TICK - r.at);
        }
      }
    }
    while (active.length < limit && queue.length) active.push(queue.shift());
    s.peak = Math.max(s.peak, active.length + queue.length);
  }
  return s;
};

const line = (name, s) => {
  const cols = [
    `seen ${String(s.seen).padStart(3)}`,
    `ok ${String(s.ok).padStart(3)}`,
    `timed out ${String(s.timeout).padStart(3)}`,
    `503 ${String(s.rejected).padStart(3)}`,
    `slowest ok ${String(s.slowest).padStart(4)} ms`,
    `peak in flight ${String(s.peak).padStart(3)}`,
  ];
  console.log(`${name.padEnd(22)}${cols.join("  ")}`);
};

console.log("== Checkout at 60 a second for 3 s on 4 cores (each call needs 100 ms of CPU)");
const rush = steady(60, 0, 3000, "checkout", 100, 1000);
const open = simulate({ requests: rush });
line("no limits", open);
console.log(`${"".padEnd(22)}CPU spent on calls the client had already abandoned ${Math.round(open.wasted)} ms`);
line("4 in flight + queue 8", simulate({ requests: rush, limit: 4, queueMax: 8 }));

console.log("\n== Checkout at 30 a second plus reports at 10 a second (each report needs 300 ms)");
const mixed = [...steady(30, 0, 3000, "checkout", 100, 1000), ...steady(10, 0, 3000, "report", 300, 3000)].sort((a, b) => a.at - b.at);
for (const [name, priority] of [["one shared queue", false], ["checkout first", true]]) {
  const s = simulate({ requests: mixed, limit: 4, queueMax: 8, priority });
  const parts = Object.entries(s.byClass).map(([cls, c]) => `${cls} ok ${c.ok} of ${c.total} (503 ${c.rejected})`);
  console.log(`${name.padEnd(22)}${parts.join("   ")}`);
}

console.log("\n== The same rush when clients retry a 503 or a timeout up to 3 times");
const retryRuns = [
  ["no limits, retry now", { requests: rush, retryDelay: () => TICK }],
  ["limited, retry now", { requests: rush, limit: 4, queueMax: 8, retryDelay: () => TICK }],
  ["limited, Retry-After", { requests: rush, limit: 4, queueMax: 8, retryDelay: (r) => 1000 + ((r.user * 137) % 1000) }],
];
for (const [name, opts] of retryRuns) {
  const s = simulate(opts);
  console.log(`${name.padEnd(22)}requests seen ${String(s.seen).padStart(3)}   users served ${String(s.served.size).padStart(3)} of ${rush.length}   wasted CPU ${String(Math.round(s.wasted)).padStart(5)} ms`);
}

const leakyBucket = (perSecond, size) => {
  const gap = 1000 / perSecond;
  let nextFree = 0;
  return (now) => {
    const start = Math.max(now, nextFree);
    if ((start - now) / gap >= size) return null;
    nextFree = start + gap;
    return start;
  };
};

const smsProvider = (perSecond) => {
  const used = new Map();
  return (at) => {
    const second = Math.floor(at / 1000);
    used.set(second, (used.get(second) ?? 0) + 1);
    return used.get(second) <= perSecond ? 200 : 429;
  };
};

const count = (codes, code) => codes.filter((c) => c === code).length;

console.log("\n== 12 order SMS at once to a provider that allows 5 a second");
const direct = smsProvider(5);
const directCodes = Array.from({ length: 12 }, () => direct(0));
console.log(`send directly         provider 200 x${count(directCodes, 200)}  429 x${count(directCodes, 429)}`);
const paced = smsProvider(5);
const bucket = leakyBucket(5, 10);
const slots = Array.from({ length: 12 }, () => bucket(0));
const sent = slots.filter((t) => t !== null);
const pacedCodes = sent.map((t) => paced(t));
console.log(`leaky bucket          sent at ${sent.join(" ")} ms`);
console.log(`${"".padEnd(22)}provider 200 x${count(pacedCodes, 200)}  429 x${count(pacedCodes, 429)}  held back ${slots.length - sent.length} for the job queue`);

console.log("\n== AIMD: add 1 while latency is under 150 ms and halve when it is over");
let limit = 1;
const rows = { window: [], cores: [], limit: [], latency: [] };
for (let w = 1; w <= 16; w++) {
  const cores = w <= 8 ? 4 : 2;
  const latency = Math.round(100 * Math.max(1, limit / cores));
  for (const [k, v] of [["window", w], ["cores", cores], ["limit", limit], ["latency", latency]]) rows[k].push(String(v).padStart(4));
  limit = latency <= 150 ? limit + 1 : Math.max(1, Math.floor(limit / 2));
}
for (const [k, v] of Object.entries(rows)) console.log(`${k.padEnd(8)}${v.join("")}`);
```

Save the file as throttling.mjs and run `node throttling.mjs` in a terminal.

```plaintext
== Checkout at 60 a second for 3 s on 4 cores (each call needs 100 ms of CPU)
no limits             seen 180  ok  38  timed out 142  503   0  slowest ok  993 ms  peak in flight 108
                      CPU spent on calls the client had already abandoned 6482 ms
4 in flight + queue 8 seen 180  ok 128  timed out   0  503  52  slowest ok  307 ms  peak in flight  12

== Checkout at 30 a second plus reports at 10 a second (each report needs 300 ms)
one shared queue      checkout ok 75 of 90 (503 15)   report ok 20 of 30 (503 10)
checkout first        checkout ok 90 of 90 (503 0)   report ok 18 of 30 (503 12)

== The same rush when clients retry a 503 or a timeout up to 3 times
no limits, retry now  requests seen 606   users served  38 of 180   wasted CPU 32853 ms
limited, retry now    requests seen 334   users served 129 of 180   wasted CPU     0 ms
limited, Retry-After  requests seen 254   users served 180 of 180   wasted CPU     0 ms

== 12 order SMS at once to a provider that allows 5 a second
send directly         provider 200 x5  429 x7
leaky bucket          sent at 0 200 400 600 800 1000 1200 1400 1600 1800 ms
                      provider 200 x10  429 x0  held back 2 for the job queue

== AIMD: add 1 while latency is under 150 ms and halve when it is over
window     1   2   3   4   5   6   7   8   9  10  11  12  13  14  15  16
cores      4   4   4   4   4   4   4   4   2   2   2   2   2   2   2   2
limit      1   2   3   4   5   6   7   3   4   2   3   4   2   3   4   2
latency  100 100 100 100 125 150 175 100 200 100 150 200 100 150 200 100
```

Here is what each part of the code does.

1. **steady.** Builds calls at a fixed rate with a CPU cost and a client timeout.
2. **simulate.** Each tick admits arrivals and shares 40 ms of CPU among active calls. A full queue means an instant 503.
3. **The priority option.** A checkout pushes the newest waiting report out of a full queue and jumps ahead of reports.
4. **retryDelay.** Retries on the next tick or after one second plus a spread.
5. **leakyBucket.** Gives each SMS the next slot 200 ms apart and refuses when 10 wait.
6. **The AIMD loop.** Adds one while latency stays within 150 ms and halves otherwise.

With no limits the server held 108 calls and served only 38 in time while burning 6.5 seconds of CPU on abandoned calls. Four slots and a queue of eight served 128 within 307 ms and refused 52 instantly. Checkout first kept all 90 checkouts. Instant retries more than tripled the calls and served nobody extra while Retry-After served all 180 users. AIMD settled lower once half the cores were gone.

Try these changes yourself.

1. Raise the queue from 8 to 200 and watch timeouts come back.
2. Add a paid class between checkout and report.
3. Cut the AIMD limit by a quarter instead of a half.

---

## 11. Common Mistakes

These mistakes turn a busy evening into an outage.

- Unbounded queues in memory.
- Limiting per second and never in flight.
- Waiting 30 seconds and then timing out instead of refusing at once.
- Giving exports the same priority as checkout.
- Retrying a provider's 429 in a tight loop.
- Clients that retry instantly with no jitter.

---

## 12. Interview Questions

Overload questions show up in API and system design rounds.

| Question | Short Answer |
|---|---|
| Throttling or rate limiting? | Rate limiting enforces a quota per caller. Throttling controls total load by queueing or slowing or shedding. |
| Why limit calls in flight? | Slow calls hold more open work at the same rate. A concurrency limit reacts and a rate does not. |
| What is Little's law? | In flight equals arrival rate times time per call. |
| What is load shedding? | Refusing low value work during overload so important work finishes. |
| 429 or 503 when overloaded? | 503 with Retry-After. 429 means one caller passed its own limit. |
| Why bound queues? | Unbounded queues grow until every call times out and memory runs out. |
| What is AIMD? | Grow the limit slowly while healthy and halve it when latency or errors rise. |
| How do you call a provider with limits? | Pace under its limit with a leaky bucket and give it its own slots. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- Rate limiting protects fairness and throttling protects the server.
- A leaky bucket queues a burst and drains it steadily.
- Limit calls in flight because slow calls hold slots longer.
- Shed low priority work first with a fast 503.
- AIMD grows limits slowly and cuts them fast.
- Bound every queue and pace calls to providers.
- Clients should debounce and retry with jitter.

The next lesson **CORS** explains how browsers decide which websites may call your API.
