# API Deployment Strategies

*API Design › Production API Engineering*

Source: https://algorithmxlr8.io/api-design/api-deployment-strategies

A bad deploy can break thousands of calls in seconds. The strategy you pick decides how many users feel a bug and how fast you undo it.

![Recreate stops v1 before v2 starts. Rolling swaps servers in small groups. Blue green flips traffic to a full copy. Canary grows a small share](../images/api-deployment-strategies/glance.png)

*Four ways to ship a release.*

This lesson compares the four main strategies and covers feature flags and safe database changes. It ends with one command rollback.

---

## 1. Understanding the Words

A few terms come up in every deploy discussion.

- **Deploy:** Putting v2 code on servers.
- **Release:** Letting users actually hit that code.
- **Rollback:** Sending all traffic back to the last good version.
- **Blast radius:** The share of users a bad release can hurt.

> 💡 **Think of It Like This**
> 
> A city opens a flyover. Closing the old road for a day is crude. Better is to let a few cars onto the flyover while traffic police watch for cracks. If anything looks wrong they wave every car back to the old road.
> 
> **Closing the road is recreate. The few cars are canary traffic and the police watching cracks are your metrics. Waving cars back is rollback and the old road kept open is blue green.**

---

## 2. The Four Strategies

Each one trades money for safety.

| Strategy | Downtime | Rollback speed | Cost | Risk |
|---|---|---|---|---|
| Recreate | Yes | Slow redeploy | Lowest | High |
| Rolling update | None | Minutes as pods roll back | Low | Medium |
| Blue green | None | Instant flip | Double servers | Low |
| Canary | None | Seconds | Small extra | Lowest |

Blue green keeps two full pools and the load balancer points at one.

![Clients reach a load balancer that sends live traffic to the blue pool on v1. After the flip it sends traffic to the green pool on v2](../images/api-deployment-strategies/bluegreen.png)

*Rollback is pointing the balancer back at blue.*

Canary goes further and exposes v2 to a tiny slice first.

![Deploy v2 beside v1 and send 1% to it. Compare error rate and p95 latency. Grow to 10% and 100% when healthy or roll back automatically](../images/api-deployment-strategies/canary.png)

*Each step must pass the metric check.*

> **Golden Rule**
> 
> **Golden Rule:** Rollback must be one command and you must know which metric triggers it before the deploy starts.

```bash
kubectl rollout undo deployment/bookings-api
```

---

## 3. What Must Stay Safe During a Rollout

For a few minutes v1 and v2 run together.

- **Feature flags** decouple deploy from release because code ships dark and turns on later.
- **Database changes** must work with both versions. Expand first and contract later as the Database Design course shows.
- **Graceful shutdown** means an old pod fails its readiness check and finishes requests in flight before exit. Health Checks covered readiness.
- **Old clients** keep calling during the deploy so v2 must still answer them. Backward Compatibility covered the rules.

---

## 4. A Real Story: The Homestay Rush

A homestay booking API in Tawang handles 9,000 bookings a day in winter.

> 💡 **Step by Step**
> 
> - Founder Nima Lhamo wanted a new pricing engine live before the festival weekend.
> - Developer Dorjee Wangchu shipped it as a 1% canary watched on error rate.
> - At 10% the v2 error rate hit 2.4% against 0.7% on v1 and the pipeline rolled back in 40 seconds.
> - Only a tenth of guests ever reached v2 and the fix shipped the next morning.

---

## 5. A Canary in Code

The demo hashes 1,000 request ids per stage to v1 or v2. It checks error rates at 5% and then 25% and rolls back when v2 is more than 1 point worse.

The code needs Node.js 18 or newer and uses no packages.

```js
import { createHash } from "node:crypto";

const bucket = (id) => createHash("sha256").update(`req-${id}`).digest().readUInt32BE(0) % 100;
const v1Fails = (id) => id % 100 === 0;
const v2Fails = (id) => id % 45 === 0;

function runStage(percent, start) {
  const stats = { v1: { total: 0, errors: 0 }, v2: { total: 0, errors: 0 } };
  for (let id = start; id < start + 1000; id++) {
    const version = bucket(id) < percent ? "v2" : "v1";
    const failed = version === "v2" ? v2Fails(id) : v1Fails(id);
    stats[version].total += 1;
    if (failed) stats[version].errors += 1;
  }
  return stats;
}

const rate = (s) => (s.total === 0 ? 0 : (s.errors / s.total) * 100);
const stages = [5, 25, 100];
let start = 1;

for (const percent of stages) {
  const s = runStage(percent, start);
  start += 1000;
  const r1 = rate(s.v1);
  const r2 = rate(s.v2);
  console.log(`stage ${percent}%`);
  console.log(`  v1 ${s.v1.total} requests ${s.v1.errors} errors ${r1.toFixed(2)}%`);
  console.log(`  v2 ${s.v2.total} requests ${s.v2.errors} errors ${r2.toFixed(2)}%`);
  if (r2 - r1 > 1) {
    console.log(`  v2 is ${(r2 - r1).toFixed(2)} points worse so roll back to 0% v2`);
    console.log("rollback done and all traffic is on v1");
    process.exit(0);
  }
  console.log("  gap within 1 point so promote");
}
console.log("v2 now serves 100% of traffic");
```

Save the file as canary.mjs and run `node canary.mjs` in a terminal.

```plaintext
stage 5%
  v1 953 requests 10 errors 1.05%
  v2 47 requests 0 errors 0.00%
  gap within 1 point so promote
stage 25%
  v1 749 requests 5 errors 0.67%
  v2 251 requests 6 errors 2.39%
  v2 is 1.72 points worse so roll back to 0% v2
rollback done and all traffic is on v1
```

Here is what each part does.

1. **bucket** hashes the request id into a number from 0 to 99 so an id always lands on the same version.
2. **v1Fails and v2Fails** are fixed error patterns standing in for real failures.
3. **runStage** routes 1,000 ids and counts requests and errors per version.
4. **The gap check** rolls back when v2 is more than 1 point worse than v1.

Notice that 47 requests at 5% showed zero errors. Small samples hide bugs and the 25% stage exposed it.

Try these changes yourself.

1. Change v2Fails to `id % 200 === 0` and watch it reach 100%.
2. Add a latency check beside the error check.
3. Require at least 200 v2 requests before any stage can promote.

---

## 6. Interview Questions

These come up in backend and platform rounds.

| Question | Short Answer |
|---|---|
| Blue green or canary? | Blue green gives instant rollback at double cost. Canary limits blast radius and catches bugs with real traffic. |
| How do you rename a column with zero downtime? | Add the new column and write both then backfill. Drop the old one after every pod runs v2. |
| What triggers an automatic rollback? | A metric gap such as error rate or p95 latency on v2 compared with v1. |

---

## 7. Quick Revision

Here is the lesson in five lines.

- Recreate causes downtime and rolling updates swap pods a few at a time.
- Blue green flips the load balancer and rolls back instantly.
- Canary grows from 1% to 10% to 100% while watching errors and latency.
- Feature flags split deploy from release and schema changes expand before they contract.
- Rollback is one command tied to a metric you picked in advance.

This completes Module 14 and the API Design course. You can now design and ship an API end to end.
