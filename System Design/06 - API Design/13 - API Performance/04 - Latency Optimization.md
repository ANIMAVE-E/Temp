# Latency Optimization

*API Design › API Performance*

Source: https://algorithmxlr8.io/api-design/latency-optimization

Caching and pooling remove big costs. Yet some requests still feel slow while the average looks fine.

![Measure percentiles and find where time goes. Then apply parallel calls and remove N+1 queries and cache and trim payloads and queue slow work. Measure again after each step](../images/latency-optimization/glance.png)

*Measure first and then fix in order.*

This lesson covers percentiles and a fix order. It also covers payload size and how Node.js handles many requests at once.

---

## 1. Understanding the Words

Four terms carry this topic.

- **Latency:** Time from request sent to response received.
- **p95:** 95 percent of requests finish at or below this time.
- **Tail latency:** The slowest few percent shown by p95 and p99.
- **Event loop:** The single thread in Node.js that runs your JavaScript.

> 💡 **Think of It Like This**
> 
> A puchka stall at a Pasighat mela fetches water and chutney and shells one by one. Three helpers sent at once finish when the slowest returns. Most plates take a minute but one customer in twenty waits five. When the owner stops to count a pile of coins every plate waits.
> 
> **The helpers are parallel calls and the slowest helper sets the total. The customer who waits five minutes is p95. Counting coins is CPU work that blocks the event loop.**

---

## 2. Measure the Tail

An average mixes fast and slow requests and hides the pain.

| Metric | What it tells you |
|---|---|
| Average | One slow call barely moves it. |
| p50 | The typical user. |
| p95 and p99 | The users who complain. Set your targets here. |

Then trace one slow request and split its time into network and database and external calls and serialisation.

> **Golden Rule**
> 
> Never optimise from a guess. Measure p95 and p99 and fix the largest slice of time.

---

## 3. Fixes in Order

Run independent calls in parallel. This is the same idea as API Aggregation inside one service.

```js
const [weather, slots, guide] = await Promise.all([
  getWeather(tripId),
  getSlots(tripId),
  getGuide(tripId),
]);
```

![Three calls one after another add up to 260 ms while Promise.all starts them together and finishes in 120 ms with the slowest call](../images/latency-optimization/parallel.png)

*Parallel calls cost only the slowest one.*

Next work down this list.

1. **Cut N+1 queries:** Load 50 orders and their items in two queries with an IN list instead of 51.
2. **Cache and pool:** Response Caching and Redis Caching skip repeat work. Connection Pooling skips handshakes.
3. **Smaller payloads:** Return only requested fields and paginate long lists. Turn on gzip or brotli compression.
4. **Queue slow work:** Send emails and reports to a queue and return 202 as in Asynchronous APIs.
5. **Move closer:** Serve static and cacheable responses from a CDN and run the API in regions near users.

---

## 4. Concurrency in Node.js

Node.js serves thousands of requests on one thread because IO does not block it.

![IO waits happen off the event loop thread so other requests keep running. CPU heavy work blocks the loop until it moves to worker threads or a queue](../images/latency-optimization/eventloop.png)

*IO is cheap for the event loop but CPU work is not.*

- **Safe on the loop**
- **Blocks every request**

---

## 5. A Real Story: The Slow Trip Page

A Siang river boat trip startup in Pasighat runs its booking API in Node.js.

> 💡 **Step by Step**
> 
> - Founder Debojit Pegu heard the trip page felt slow with a 170 ms average.
> - Developer Bitupan Tayeng found p99 at 1.4 seconds.
> - Three awaited calls ran in turn and a PDF ticket was drawn inside the request.
> - Promise.all and a worker thread for the PDF brought p99 under 300 ms.

---

## 6. Measuring Both Ideas

Fake calls cost a fixed 120 and 80 and 60 ms. Then 20 fixed latencies show the tail.

The code needs Node.js 18 or newer and uses no packages.

```js
const COSTS = { weather: 120, slots: 80, guide: 60 };

const fakeCall = (name) => Promise.resolve({ name, cost: COSTS[name] });

async function sequential() {
  let total = 0;
  for (const name of Object.keys(COSTS)) {
    const r = await fakeCall(name);
    total += r.cost;
  }
  return total;
}

async function parallel() {
  const results = await Promise.all(Object.keys(COSTS).map(fakeCall));
  return Math.max(...results.map((r) => r.cost));
}

console.log(`sequential: ${await sequential()} ms`);
console.log(`parallel:   ${await parallel()} ms`);

const latencies = [42, 45, 47, 48, 50, 51, 52, 53, 55, 56, 58, 60, 61, 63, 65, 68, 70, 74, 900, 1400];

const percentile = (list, p) => {
  const sorted = [...list].sort((a, b) => a - b);
  return sorted[Math.ceil((p / 100) * sorted.length) - 1];
};

const avg = latencies.reduce((a, b) => a + b, 0) / latencies.length;
console.log(`average:    ${avg.toFixed(1)} ms`);
for (const p of [50, 95, 99]) console.log(`${`p${p}:`.padEnd(12)}${percentile(latencies, p)} ms`);
const slow = latencies.filter((x) => x > avg).length;
console.log(`requests slower than average: ${slow} of ${latencies.length}`);
```

Save the file as latency_optimization.mjs and run `node latency_optimization.mjs` in a terminal.

```plaintext
sequential: 260 ms
parallel:   120 ms
average:    165.9 ms
p50:        56 ms
p95:        900 ms
p99:        1400 ms
requests slower than average: 2 of 20
```

Here is what each part does.

1. **sequential** awaits each call in turn and adds the costs.
2. **parallel** starts all three with Promise.all and keeps the largest cost.
3. **percentile** sorts the list and picks the value at that rank.
4. The last line counts requests above the average.

Notice the average of 165.9 ms sits far above the typical 56 ms and far below the 1400 ms worst request.

Try these changes yourself.

1. Add a fourth call of 200 ms and compare both totals.
2. Replace 1400 with 70 and watch p99 fall.
3. Make slots depend on weather and chain only those two.

---

## 7. Interview Questions

These come up in backend rounds.

| Question | Short Answer |
|---|---|
| Why track p99 and not the average? | The average hides the slow tail where real users suffer. |
| An endpoint makes three independent calls. How do you speed it up? | Run them with Promise.all so the total equals the slowest call. |
| One CPU heavy route slows every route in Node.js. Why? | It blocks the single event loop. Move it to worker_threads or a queue. |

---

## 8. Quick Revision

Here is the lesson in five lines.

- Measure p50 and p95 and p99 and fix the biggest slice of time.
- Run independent calls in parallel and cut N+1 queries.
- Cache and pool and send smaller compressed payloads.
- Queue slow work with 202 and serve users from nearby.
- IO never blocks the event loop but CPU heavy work does.

This completes Module 13. The next lesson **API Logging** records what every request did so you can find the slow ones later.
