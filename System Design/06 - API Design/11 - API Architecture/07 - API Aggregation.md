# API Aggregation

*API Design › API Architecture*

Source: https://algorithmxlr8.io/api-design/api-aggregation

A bus trip screen needs the ticket and the bus and its live location and the meal stop. Each lives in a different service. If the phone asks each one itself it pays for every trip over a slow mobile network. **API aggregation** moves that work to the server. One endpoint calls the services at the same time and merges what they send into one response.

![The passenger app sends one request to the aggregator which calls booking and fleet and tracking and meal stops together and returns one merged JSON at 90 ms](../images/api-aggregation/overview.png)

*Four calls inside the data centre and one trip over the phone network.*

This lesson covers where an aggregator lives and how parallel calls change the latency math. Then come timeout budgets and partial failure and the response shape. Last come caching each part and limits on fan out and monitoring. A bus company in Tadepalligudem shows what one slow vendor did on its busiest night.

---

## 1. Understanding the Words

These words come up in every aggregation design.

- **API aggregation:** One endpoint calls several independent services and returns their results merged.
- **Fan out:** The downstream calls that one incoming request starts.
- **Scatter and gather:** Send every call at once and then collect the replies.
- **Required part:** A section the response cannot go out without.
- **Optional part:** A section the client can manage without for some time.
- **Partial response:** A success that lacks an optional part or holds an older copy of it.
- **Timeout budget:** The total time for a request split into a limit for each downstream call.

> 💡 **Think of It Like This**
> 
> Think about an annual health checkup at a hospital. You hand one form to the front desk coordinator. She sends your blood sample to the lab and your file to the ECG room and the eye clinic at the same moment. Your summary is ready when the slowest room reports and every room must report by noon.
> 
> Without sugar and cholesterol the summary cannot go out. When the eye machine is down the summary goes out with eye test pending stamped on top. Your blood group is copied from last year's file. The coordinator never reads the ECG herself and she notes which room held up the most summaries.
> 
> **The coordinator is the aggregator and the form is one request. Sending to every room at once is scatter and gather and noon is the timeout budget. Sugar is a required part and the eye check is optional. The pending stamp is the partial flag and the blood group is a part with a long TTL. Not reading the ECG keeps business rules out and her notes are metrics for each downstream.**

---

## 2. Why Aggregate on the Server

The phone network is the slowest link in the path.

On a highway or in a village one round trip on 4G often costs 300 to 600 ms. A call between two servers in one data centre costs about a millisecond.

| Way to Load the Screen | Phone Trips | Time at 400 ms per Trip |
|---|---|---|
| Four calls in a row from the phone | 4 | About 1,600 ms |
| Four calls at once from the phone | 4 | 400 ms at best on a shared weak link |
| One call to an aggregator | 1 | About 400 ms plus the slowest part |

The **Backend for Frontend (BFF)** lesson merged two calls for one screen. This lesson looks closely at the fan out itself.

---

## 3. Where the Aggregator Lives

Three places are common and each suits a different owner.

![A gateway route and a BFF and an aggregator service compared by what they merge and who owns them and their main risk](../images/api-aggregation/where.png)

*Put the merge with the team that changes the screen most often.*

KrakenD can merge several backends from config and adds `X-KrakenD-Completed: false` when one fails. Ocelot for .NET has request aggregation too. These suit two or three GET calls with no rules. Once a screen needs its own fallbacks and caches move the merge into code its team owns.

---

## 4. Parallel Calls and the Latency Math

Aggregated calls do not need each other's results. So they can all run together.

![In a row booking and fleet and tracking and stops take 225 ms in all. Started together they take 90 ms which is the slowest call](../images/api-aggregation/seq-par.png)

*Sequential time is the sum. Parallel time is the slowest call.*

Adding a fast part to a parallel fan out costs almost nothing. Adding a slow one moves the whole screen.

```js
const results = await Promise.all(
  parts.map((part) =>
    fetch(part.url, { signal: AbortSignal.timeout(part.timeoutMs) })
      .then((res) => (res.ok ? res.json() : Promise.reject(new Error(`status ${res.status}`))))
      .then((data) => ({ name: part.name, status: "ok", data }))
      .catch((err) => ({ name: part.name, status: "failed", reason: err.name })),
  ),
);
```

A plain `Promise.all` rejects on the first failure and drops every good result. Catching inside each call or using `Promise.allSettled` keeps them. Java has `CompletableFuture.allOf` for the same job.

---

## 5. A Timeout Budget for Every Part

A parallel screen is as slow as its slowest part. One hung vendor with no limit hangs every screen.

Start from the time the whole response may take and give each part a limit inside it. Required parts get the longest limits. Optional parts get shorter ones so they never stretch the screen. Keep some time back to merge and send.

| Part | Kind | Usual Time | Timeout |
|---|---|---|---|
| Booking | Required | 30 ms | 200 ms |
| Fleet | Required | 60 ms | 200 ms |
| Tracking | Optional | 90 ms | 120 ms |
| Meal stops | Optional | 45 ms | 120 ms |
| Whole screen | Budget | 90 ms | 250 ms with 50 ms to merge |

The **Timeout Handling** lesson picked one number from measured latency. Here one screen budget is split across parts.

---

## 6. When One Part Fails

In a fan out of four something is often a little sick. Decide in advance what the user sees.

![A failed required part gives 502 or 504. A failed optional part sends a stale copy or null and the answer stays 200 with the partial flag on](../images/api-aggregation/partial.png)

*Only a required part can fail the whole response.*

- **Required:** Without the ticket the screen is useless. Send 502 for an error or 504 for a timeout and name the part.
- **Optional:** Send 200 with an older copy or `null`. Never invent a value such as an ETA of zero.
- **Signal it:** Set `partial: true` and give each section a status so the app can show a grey card.

Do not use 206 here. That code answers a Range request for a slice of a file.

> **Golden Rule**
> 
> An optional part must never fail or slow the whole response. Give it a short timeout and a fallback before it goes live.

---

## 7. The Shape of an Aggregated Response

Keep data and status apart so the app draws each section on its own.

```json
{
  "data": {
    "booking": { "pnr": "TPG4471", "seat": "U7", "departs": "21:15" },
    "fleet": { "bus": "AP39 Z 1180", "type": "AC sleeper" },
    "tracking": null,
    "stops": { "meal": "Suryapet at 01:10" }
  },
  "meta": {
    "partial": true,
    "sections": { "booking": "ok", "fleet": "cached", "tracking": "failed", "stops": "cached" }
  }
}
```

- Name sections after what the user sees and never after an internal host.
- Statuses are `ok` or `cached` or `stale` or `failed`. Add the age of a stale copy so the app can say updated two minutes ago.
- Downstream errors stay in your logs and never reach the client.

---

## 8. Cache Each Part on Its Own

Parts change at very different speeds. One cache for the whole screen expires as fast as its fastest part.

| Part | Cache Key | TTL | Stale Copy |
|---|---|---|---|
| Booking | Passenger and PNR | 15 seconds | No |
| Fleet | Trip | 5 minutes | No |
| Tracking | Bus | 10 seconds | Up to 2 minutes |
| Meal stops | Route | 6 hours | Up to a day |

Twenty seconds later a screen calls only booking and tracking. Personal parts carry the user in the key and meal stops are shared per route in Redis. Keep an entry past its TTL until its stale window closes because it is the fallback.

---

## 9. Keep the Fan Out Small and the Aggregator Thin

Every extra part adds risk even in parallel.

Say each downstream is slow on 1 call in 100. A response is slow when any part is slow. Jeff Dean and Luiz Barroso of Google wrote about this in The Tail at Scale in 2013.

| Parts in the Fan Out | Responses That Hit a Slow Call |
|---|---|
| 1 | 1.0% |
| 4 | 3.9% |
| 10 | 9.6% |
| 50 | 39.5% |

Cap the parts per request at about six and give each downstream its own connection pool. Load a screen with twenty sections in pieces as the user scrolls.

- **Aggregator Work**: Call parts at once. Pick and rename fields. Apply timeouts and fallbacks and caches. Add section statuses.
- **Not Aggregator Work**: Decide fares or seat rules. Offer a free meal when a bus runs late. Write to a database. Change a value a service sent.

Business rules in the aggregator turn it into a shared service nobody owns.

---

## 10. Find the Part That Slowed the Screen

Users feel only the total. Your logs must show which part set it.

```plaintext
HTTP/1.1 200 OK
Content-Type: application/json
Server-Timing: booking;dur=30, fleet;dur=0;desc="cache", tracking;dur=120;desc="timeout", stops;dur=0;desc="cache"
```

- **Server-Timing:** One entry per part. Browser dev tools show it and the edge strips it for public callers.
- **Histogram per part:** `aggregator_part_ms{part="tracking"}` gives each downstream its own p95.
- **Slowest part per request:** Log the part that set the wait and chart it.
- **Trace spans:** OpenTelemetry gives each downstream call a child span.

Watch the share of partial responses too. A jump from 0.2 to 15 percent means a part is sick while every screen still opens.

---

## 11. A Real Story: The Live Location That Froze Sankranti Boarding

Tadepalligudem is a trading town in West Godavari district of Andhra Pradesh. Many of its young people work in Hyderabad and travel home for Sankranti.

A family bus company there runs 42 sleeper buses to Hyderabad. Founder Nookaraju Datla started with two buses in 2009 and developer Mounika Alluri built the passenger app in 2023. In Sankranti week over 4,000 people ride each night.

In mid 2024 Mounika replaced four phone calls with `GET /v1/trips/{pnr}/screen` in the gateway. It called booking and fleet and the GPS vendor and meal stops together. The screen fell from 2.5 seconds to about 600 ms.

She merged them with a plain `Promise.all` and set no timeouts. On 11 January 2025 the GPS vendor slowed to 20 to 40 seconds under festival load. Every trip screen waited until the load balancer sent 504 at 30 seconds. For 75 minutes about 2,900 passengers at boarding points could not see their bus or seat. Nine buses left over 40 minutes late.

![A slow GPS vendor held Promise.all until a 504 hid the bus and seat from 2,900 passengers. The rebuilt aggregator cuts tracking at 120 ms and shows an older location](../images/api-aggregation/story.png)

*The least needed part held back all the others.*

Mounika rebuilt the endpoint that week.

> 💡 **Step by Step**
> 
> - She marked booking and fleet as required and tracking and meal stops as optional.
> - She set a 250 ms screen budget with 200 ms for required parts and 120 ms for optional ones.
> - Optional failures now answer 200 with a stale copy or `null` and the partial flag on.
> - She cached each part with a TTL that matched how fast it changes.
> - She added Server-Timing and a chart of the slowest part per request.

On 10 January 2026 the vendor slowed again for 35 minutes. Screens opened with the last known location marked as old. Within two minutes the chart showed tracking as the slowest part on 96 percent of screens. Every bus left on time.

---

## 12. Build an Aggregator in Node.js

This demo starts four tiny services on port 0 with fixed delays. Each reports its cost in a header so the output never depends on your machine. A fake clock drives the caches.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const PNR = "TPG4471";
const BUDGET_MS = 250;

const PARTS = [
  { name: "booking", required: true, timeout: 200, ttl: 15, stale: 0 },
  { name: "fleet", required: true, timeout: 200, ttl: 300, stale: 0 },
  { name: "tracking", required: false, timeout: 120, ttl: 10, stale: 120 },
  { name: "stops", required: false, timeout: 120, ttl: 21600, stale: 86400 },
];

const SERVICES = {
  booking: { cost: 30, data: { pnr: PNR, seat: "U7", boarding: "RTC bus stand gate 2", departs: "21:15" } },
  fleet: { cost: 60, data: { bus: "AP39 Z 1180", type: "AC sleeper" } },
  tracking: { cost: 90, data: { near: "Bhimadole", etaMin: 25 } },
  stops: { cost: 45, data: { meal: "Suryapet at 01:10" } },
};

const DOWN_COST = 5;
const mode = { booking: "up", fleet: "up", tracking: "up", stops: "up" };
const urls = {};
const servers = [];

const listen = (server) =>
  new Promise((resolve) => server.listen(0, "127.0.0.1", () => resolve(`http://127.0.0.1:${server.address().port}`)));

for (const [name, svc] of Object.entries(SERVICES)) {
  const server = http.createServer((req, res) => {
    if (mode[name] === "down") {
      res.writeHead(503, { "x-cost-ms": String(DOWN_COST) });
      return res.end();
    }
    const wait = mode[name] === "hang" ? 600 : svc.cost;
    setTimeout(() => {
      if (res.destroyed) return;
      res.writeHead(200, { "Content-Type": "application/json", "x-cost-ms": String(svc.cost) });
      res.end(JSON.stringify(svc.data));
    }, wait);
  });
  servers.push(server);
  urls[name] = await listen(server);
}

const callPart = async (part, finished) => {
  try {
    const res = await fetch(`${urls[part.name]}/${part.name}/${PNR}`, { signal: AbortSignal.timeout(part.timeout) });
    const cost = Number(res.headers.get("x-cost-ms"));
    if (!res.ok) {
      await res.arrayBuffer();
      return { ok: false, reason: `status ${res.status}`, cost };
    }
    return { ok: true, data: await res.json(), cost };
  } catch (err) {
    return { ok: false, reason: err.name === "TimeoutError" ? "timeout" : "error", cost: part.timeout };
  } finally {
    finished?.push(part.name);
  }
};

let clock = 0;
const cache = new Map();

const fetchPart = async (part) => {
  const hit = cache.get(part.name);
  const age = hit ? clock - hit.at : Infinity;
  if (age < part.ttl) return { part, status: "cached", data: hit.data, cost: 0 };
  const res = await callPart(part);
  if (res.ok) {
    cache.set(part.name, { data: res.data, at: clock });
    return { part, status: "ok", data: res.data, cost: res.cost };
  }
  if (!part.required && age <= part.stale) return { part, status: "stale", data: hit.data, cost: res.cost, reason: res.reason, age };
  return { part, status: "failed", data: null, cost: res.cost, reason: res.reason };
};

const timingHeader = (results) =>
  results
    .map((r) => {
      const desc = r.status === "ok" ? "" : `;desc="${r.status === "cached" ? "cache" : r.reason}"`;
      return `${r.part.name};dur=${r.cost}${desc}`;
    })
    .join(", ");

const send = (res, status, headers, body) => {
  res.writeHead(status, { "Content-Type": "application/json", ...headers });
  res.end(JSON.stringify(body));
};

const aggregator = http.createServer(async (req, res) => {
  const results = await Promise.all(PARTS.map(fetchPart));
  const headers = { "Server-Timing": timingHeader(results) };
  const broken = results.find((r) => r.part.required && r.status === "failed");
  if (broken) {
    return send(res, broken.reason === "timeout" ? 504 : 502, headers, {
      error: { code: "TRIP_SCREEN_UNAVAILABLE", part: broken.part.name, reason: broken.reason },
    });
  }
  const data = Object.fromEntries(results.map((r) => [r.part.name, r.data]));
  const sections = Object.fromEntries(results.map((r) => [r.part.name, r.status === "stale" ? `stale ${r.age}s` : r.status]));
  const partial = results.some((r) => r.status === "stale" || r.status === "failed");
  send(res, 200, headers, { data, meta: { partial, sections } });
});
servers.push(aggregator);
const screenUrl = `${await listen(aggregator)}/v1/trips/${PNR}/screen`;

const say = (...lines) => lines.forEach((line) => console.log(line));

const openScreen = async (title, { full = false } = {}) => {
  say("", `${title}  (clock ${clock} s)`);
  const res = await fetch(screenUrl);
  const body = await res.json();
  const timing = res.headers.get("server-timing");
  const durs = timing.split(", ").map((t) => {
    const [name, dur] = t.split(";");
    return { name, ms: Number(dur.slice(4)) };
  });
  const slowest = durs.reduce((a, b) => (b.ms > a.ms ? b : a));
  const calls = timing.split(", ").filter((t) => !t.includes('desc="cache"')).length;
  say(`  status ${res.status}`, `  Server-Timing: ${timing}`);
  say(`  downstream calls ${calls} of ${PARTS.length}   wait set by ${slowest.name} at ${slowest.ms} ms`);
  if (full) say(JSON.stringify(body, null, 2).replace(/^/gm, "  "));
  else if (body.meta) say(`  meta ${JSON.stringify(body.meta)}`, `  tracking ${JSON.stringify(body.data.tracking)}`);
  else say(`  ${JSON.stringify(body)}`);
};

say(`Trip screen for PNR ${PNR} needs ${PARTS.length} parts`);

say("", "Step 1. One call after another");
const seqOrder = [];
for (const part of PARTS) await callPart(part, seqOrder);
const costs = PARTS.map((p) => SERVICES[p.name].cost);
const sum = costs.reduce((a, b) => a + b, 0);
say(`  finish order: ${seqOrder.join(" ")}`, `  cost: ${costs.join(" + ")} = ${sum} ms`);

say("", "Step 2. All calls at once");
const parOrder = [];
await Promise.all(PARTS.map((part) => callPart(part, parOrder)));
const max = Math.max(...costs);
say(`  finish order: ${parOrder.join(" ")}`, `  cost: slowest of ${costs.join(" ")} = ${max} ms`, `  saved on every screen: ${sum - max} ms`);

say("", "Step 3. A timeout for every part");
say(`  part      kind      cost    timeout`);
for (const p of PARTS) {
  say(`  ${p.name.padEnd(9)} ${(p.required ? "required" : "optional").padEnd(9)} ${`${SERVICES[p.name].cost} ms`.padEnd(7)} ${p.timeout} ms`);
}
const longest = Math.max(...PARTS.map((p) => p.timeout));
say(`  screen budget ${BUDGET_MS} ms = longest timeout ${longest} ms + ${BUDGET_MS - longest} ms to merge and send`);

await openScreen("Step 4. Every part is up", { full: true });

clock = 20;
await openScreen("Step 5. Twenty seconds later each part follows its own TTL");

clock = 50;
mode.tracking = "hang";
await openScreen("Step 6. Tracking hangs and an older copy fills in");

clock = 400;
mode.tracking = "down";
await openScreen("Step 7. Tracking is down and its copy is too old");

clock = 420;
mode.tracking = "up";
mode.booking = "down";
await openScreen("Step 8. Booking is down and booking is required");

for (const s of servers) {
  s.closeAllConnections();
  s.close();
}
```

Save the file as aggregator.mjs and run `node aggregator.mjs` in a terminal.

```plaintext
Trip screen for PNR TPG4471 needs 4 parts

Step 1. One call after another
  finish order: booking fleet tracking stops
  cost: 30 + 60 + 90 + 45 = 225 ms

Step 2. All calls at once
  finish order: booking stops fleet tracking
  cost: slowest of 30 60 90 45 = 90 ms
  saved on every screen: 135 ms

Step 3. A timeout for every part
  part      kind      cost    timeout
  booking   required  30 ms   200 ms
  fleet     required  60 ms   200 ms
  tracking  optional  90 ms   120 ms
  stops     optional  45 ms   120 ms
  screen budget 250 ms = longest timeout 200 ms + 50 ms to merge and send

Step 4. Every part is up  (clock 0 s)
  status 200
  Server-Timing: booking;dur=30, fleet;dur=60, tracking;dur=90, stops;dur=45
  downstream calls 4 of 4   wait set by tracking at 90 ms
  {
    "data": {
      "booking": {
        "pnr": "TPG4471",
        "seat": "U7",
        "boarding": "RTC bus stand gate 2",
        "departs": "21:15"
      },
      "fleet": {
        "bus": "AP39 Z 1180",
        "type": "AC sleeper"
      },
      "tracking": {
        "near": "Bhimadole",
        "etaMin": 25
      },
      "stops": {
        "meal": "Suryapet at 01:10"
      }
    },
    "meta": {
      "partial": false,
      "sections": {
        "booking": "ok",
        "fleet": "ok",
        "tracking": "ok",
        "stops": "ok"
      }
    }
  }

Step 5. Twenty seconds later each part follows its own TTL  (clock 20 s)
  status 200
  Server-Timing: booking;dur=30, fleet;dur=0;desc="cache", tracking;dur=90, stops;dur=0;desc="cache"
  downstream calls 2 of 4   wait set by tracking at 90 ms
  meta {"partial":false,"sections":{"booking":"ok","fleet":"cached","tracking":"ok","stops":"cached"}}
  tracking {"near":"Bhimadole","etaMin":25}

Step 6. Tracking hangs and an older copy fills in  (clock 50 s)
  status 200
  Server-Timing: booking;dur=30, fleet;dur=0;desc="cache", tracking;dur=120;desc="timeout", stops;dur=0;desc="cache"
  downstream calls 2 of 4   wait set by tracking at 120 ms
  meta {"partial":true,"sections":{"booking":"ok","fleet":"cached","tracking":"stale 30s","stops":"cached"}}
  tracking {"near":"Bhimadole","etaMin":25}

Step 7. Tracking is down and its copy is too old  (clock 400 s)
  status 200
  Server-Timing: booking;dur=30, fleet;dur=60, tracking;dur=5;desc="status 503", stops;dur=0;desc="cache"
  downstream calls 3 of 4   wait set by fleet at 60 ms
  meta {"partial":true,"sections":{"booking":"ok","fleet":"ok","tracking":"failed","stops":"cached"}}
  tracking null

Step 8. Booking is down and booking is required  (clock 420 s)
  status 502
  Server-Timing: booking;dur=5;desc="status 503", fleet;dur=0;desc="cache", tracking;dur=90, stops;dur=0;desc="cache"
  downstream calls 2 of 4   wait set by tracking at 90 ms
  {"error":{"code":"TRIP_SCREEN_UNAVAILABLE","part":"booking","reason":"status 503"}}
```

Here is what each part of the code does.

1. **PARTS.** Each section with its kind and timeout and TTL and stale window.
2. **The services.** Each waits its fixed cost. A down one sends 503 and a hanging one waits 600 ms.
3. **callPart.** One call with `AbortSignal.timeout` that returns a result object instead of throwing.
4. **fetchPart.** Uses the cache inside the TTL and falls back to an old copy inside the stale window.
5. **The aggregator.** Runs all parts at once and fails only when a required part has no data.

Notice the finish order in steps 1 and 2. Run together the calls cost 90 ms instead of 225. Step 6 cut tracking at 120 ms and filled in a copy 30 seconds old. By step 7 that copy was too old so tracking came back empty inside a 200. Only booking could turn the answer into a 502.

Try these changes yourself.

1. Answer the 502 as soon as a required part fails and abort the other calls with one shared AbortController.
2. Add a weather part and a `MAX_PARTS` check that refuses to start when the list grows past four.
3. Make booking hang instead of failing and check that the answer becomes a 504.

---

## 13. Common Mistakes

These mistakes turn one sick service into a broken screen.

- Merging with a plain Promise.all that rejects on the first failure.
- Calling independent services one after another.
- Leaving any downstream call without a timeout.
- Failing the whole response when an optional part breaks.
- Sending a fake ETA of zero instead of an empty section.
- Caching the merged response with one TTL for every part.
- Letting fare rules and database writes creep into the aggregator.

---

## 14. Interview Questions

Aggregation comes up in design rounds about app home screens.

| Question | Short Answer |
|---|---|
| What is API aggregation? | One endpoint calls independent services at once and merges the results. |
| Why aggregate on the server? | The phone makes one slow trip. Calls inside a data centre cost about a millisecond. |
| How does parallel change latency? | Sequential time is the sum of all calls. Parallel time is the slowest call plus the merge. |
| How do you set timeouts in an aggregator? | Split one screen budget into a limit per part. Optional parts get the shorter limits. |
| An optional service is down. What do you return? | 200 with that section null or stale and the partial flag on. |
| A required service is down. What then? | 502 for an error or 504 for a timeout with the failed part named. |
| How should aggregated data be cached? | Per part with its own key and TTL so slow changing parts stay cached. |
| Why limit fan out? | Each part adds a chance of a slow call. Fifty parts at 1 in 100 each slow about 40 percent of responses. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- Aggregation turns many phone trips into one and fans out inside the data centre.
- It can live in a gateway route or a BFF or its own service.
- Parallel calls cost the slowest part and not the sum.
- Every part gets a timeout inside one screen budget.
- Required parts fail the response and optional parts fall back with a partial flag.
- Each part has its own cache key and TTL and stale window.
- Keep the fan out small and business rules out.

The next lesson **API Composition** handles calls that depend on each other such as fetching orders first and then the customers behind them.
