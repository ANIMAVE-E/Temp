# Handling Slow and Flaky Networks

*System Design For Frontend Engineers › Client Side Data Fetching*

Source: https://algorithmxlr8.io/frontend-system-design/handling-slow-and-flaky-networks

Everything works on the office WiFi. Then a real user opens the app on a train entering a forest or in a lift or on station WiFi that wants a login first. The spinner never stops and the form empties itself. The order says failed and the meal arrives anyway. A good data layer expects all of it. It limits every wait and sends less on a thin link and never loses what the user typed.

![Long trips need fewer calls. Thin links need smaller replies. Silent links need limits. A dropped write needs a status check](../images/handling-slow-and-flaky-networks/overview.png)

*What the network does and what a good app answers.*

This lesson shows how real networks fail and why office WiFi hides it. Then come timeouts and adapting to the link and protecting typed text and the write nobody can confirm. A train meal startup in Bilaspur lives through all of it and a demo replays it on three networks.

---

## 1. Understanding Slow and Flaky Networks

These words describe how connections misbehave.

- **Packet loss:** Pieces of data that vanish and must be resent.
- **Lie fi:** A connection that looks fine while almost no data moves.
- **Captive portal:** WiFi that blocks traffic until you pass its login page.
- **Attempt limit:** The longest one try may run.
- **Total budget:** The longest all tries together may run.
- **Unknown write:** A write with no reply that may or may not have landed.

> 💡 **Think of It Like This**
> 
> Your mother calls from a bus on a ghat road. The call timer keeps running and you hear nothing. Full bars prove nothing.
> 
> You do not hold the phone for an hour. You wait a few seconds and say you are still there. She keeps her sentences short.
> 
> The call cuts just after she says pay the electricity bill. She cannot tell if you heard. Paying it herself might pay it twice so she calls back and asks.
> 
> **The silent timer is lie fi. Your few seconds are a timeout and saying you are there is the still working note. Short sentences are small replies. Calling back is a status check on an unknown write.**

---

## 2. What Real Networks Do

A network rarely just works or fails. It goes wrong in several different ways.

| Problem | What Happens | What the User Sees |
|---|---|---|
| High latency | Round trips take 300 ms to 2 s | Even tiny calls feel late |
| Low bandwidth | A 500 KB reply takes many seconds | Photos and lists crawl |
| Packet loss | Lost pieces are resent and data behind them waits | Random pauses |
| Signal drop | A train or lift cuts the link | Calls hang or die halfway |
| Captive portal | Station WiFi blocks traffic until a login | Full bars and every call failing |
| Lie fi | Connected but data barely moves | A spinner that never ends |

The last two are cruel because `navigator.onLine` stays true through both. A portal cannot fake your HTTPS certificate so those calls just fail. A plain HTTP call can return a 200 with a login page so treat a reply that is not JSON as a network problem.

Office WiFi hides all of it. A fresh HTTPS call needs about four round trips and at 10 ms you never feel them.

![Four round trips cost 40 ms on office WiFi and 2,000 ms on weak 3G](../images/handling-slow-and-flaky-networks/cold-call.png)

*Same code and same server. Only the round trips changed.*

Nothing drops in the office either. So the code for timeouts and lost replies first runs in a customer's hand. Server dashboards stay green the whole time.

---

## 3. Timeouts That Fit the Request

A plain `fetch` has no limit of its own and can hang for minutes. **Request Deduplication, Cancellation and Retry** taught the retry rules and the tools. Here we pick the numbers.

| Request | Attempt Limit | Total Budget | Why |
|---|---|---|---|
| Search suggestion | 3 s | 3 s | A late answer is useless |
| List with cached rows | 8 s | 20 s | Old rows stay on screen |
| Detail with nothing cached | 10 s | 25 s | Nothing else to read |
| Order or payment | 20 s | 45 s | A false failure costs the most |
| Photo upload | When bytes stop for 15 s | None | Long is normal here |
| Analytics | None | None | Never block on it |

Start from field data. Find the time that 99 in 100 successful calls stay under on your weakest common network and add a margin.

- **Fast Failure**: A 3 s limit on a call that needs 4.7 s dies every time and the server works for nothing.
- **Slow Success**: An 8 s limit lands the same call at 4.7 s and the user has the menu.

Retries need a ceiling too. Three tries of 20 s pass a minute. A budget counts clock time across all tries so the last try gets only what is left.

![Attempts die at 8 s and 17 s and Try again appears at 20 s over the cached menu](../images/handling-slow-and-flaky-networks/budget.png)

*One read with an 8 s limit and a 20 s budget.*

```js
export async function getJson(url, { attemptMs, budgetMs, signal }) {
  const deadline = performance.now() + budgetMs;
  for (let attempt = 1; ; attempt++) {
    const limit = Math.min(attemptMs, deadline - performance.now());
    const timeout = AbortSignal.timeout(limit);
    const started = performance.now();
    try {
      const res = await fetch(url, { signal: signal ? AbortSignal.any([signal, timeout]) : timeout });
      if (!res.ok) throw Object.assign(new Error("HTTP error"), { status: res.status });
      const data = await res.json();
      meter.record(performance.now() - started);
      return data;
    } catch (err) {
      if (err.name === "TimeoutError") meter.record(limit);
      const wait = Math.random() * 500 * 2 ** attempt;
      if (!canRetry(err) || deadline - performance.now() - wait < 1000) throw err;
      await sleep(wait);
    }
  }
}
```

`canRetry` holds the rules from that lesson. The signal also covers `res.json()` so a stalled body still hits the limit. When the meter below says the link is weak, double `attemptMs`.

---

## 4. Saying Something While It Runs

A spinner says nothing about time. After a few seconds it looks broken even when the call is healthy. So let the message grow.

| Wait | What the User Sees |
|---|---|
| First second | Cached data or a skeleton |
| After about 4 s | Still working. Your connection looks slow. |
| Budget spent | Old data stays with a Try again button |

```js
function useSlowHint(pending, afterMs = 4000) {
  const [slow, setSlow] = useState(false);
  useEffect(() => {
    setSlow(false);
    if (!pending) return;
    const timer = setTimeout(() => setSlow(true), afterMs);
    return () => clearTimeout(timer);
  }, [pending, afterMs]);
  return slow;
}

function WaitNote({ pending }) {
  const slow = useSlowHint(pending);
  return <p role="status">{slow ? "Still working. Your connection looks slow." : null}</p>;
}
```

The `role="status"` line lets screen readers hear it. Failure screens belong to **Loading, Error and Empty States**.

A slow connection hint helps only when it explains a wait the user can feel or changes what they do next. So show it during a wait and never as a banner on every page. Ask for three slow calls in a row first so it does not flicker.

---

## 5. Adapting to the Network

On a thin link the answer is fewer bytes and fewer calls with the urgent ones first.

| Lever | Good Link | Weak Link |
|---|---|---|
| Page size | 30 rows | 10 rows |
| Photos | 480 px | 160 px at lower quality |
| Secondary calls | After first paint | After the main data lands |

Three habits pay on every link. Ask only for the fields the screen draws. Check `Content-Encoding` in the Network panel to confirm JSON leaves the server with Brotli or gzip. Show the last good copy at once with its age and swap it when the reply lands. The Save-Data guard from **Route and Data Prefetching** applies too.

So how do you know the link is weak? `navigator.connection` looks like the answer but it has limits.

- It exists only in Chromium browsers so iPhones get nothing.
- `effectiveType` is a coarse bucket. A value of 4g only means better than about 700 kbps and 270 ms round trips.
- It describes the recent past and cannot see a tunnel coming.
- `rtt` and `downlink` are rounded on purpose and know nothing about your server.

Your own calls are more honest. They measure this user on this route to your server right now. Keep the last ten small JSON calls and read the median so one bad call does not flip the app.

```js
const samples = [];

export const meter = {
  record(ms) {
    samples.push(ms);
    if (samples.length > 10) samples.shift();
  },
  isWeak() {
    if (samples.length < 3) return /2g|3g/.test(navigator.connection?.effectiveType ?? "");
    const sorted = [...samples].sort((a, b) => a - b);
    return sorted[Math.floor(sorted.length / 2)] > 1500;
  },
};

export function menuUrl(station) {
  const weak = meter.isWeak();
  const query = new URLSearchParams({ station, limit: weak ? 10 : 30, photo: weak ? 160 : 480, fields: "id,name,price,photo" });
  return `/api/menu?${query}`;
}
```

`effectiveType` only makes the first guess. Timeouts are recorded too because a meter that counts only successes never sees the worst link.

---

## 6. Never Lose What the User Typed

A lost address hurts more than any slow load. Treat typed text as the most valuable data on the screen.

- Keep the form mounted on failure and show the error beside it.
- Save a draft on each pause because a phone can kill a background tab.
- Clear the draft only after a confirmed reply.
- Key the draft by user and never store passwords or OTPs or card numbers in it.

```js
function useDraft(key, form, restore) {
  useEffect(() => {
    const saved = localStorage.getItem(key);
    if (saved) restore(JSON.parse(saved));
  }, [key]);

  useEffect(() => {
    const timer = setTimeout(() => localStorage.setItem(key, JSON.stringify(form)), 400);
    return () => clearTimeout(timer);
  }, [key, form]);
}
```

Disable the button from the first tap until the outcome is known and change its label to Placing your order. That stops the second tap and the idempotency key covers every other repeat.

---

## 7. The Write That May Have Landed

Silence after a write is the hardest problem. It has three causes and the browser cannot tell them apart.

![A lost request and a lost reply and a busy server all look the same. A new tap can make two orders](../images/handling-slow-and-flaky-networks/three-cases.png)

*Three different truths behind one timeout.*

So a write has three results and not two. It is confirmed or rejected or unknown. A timeout and a network error and a 5xx are all unknown. Showing them as failed invites the tap that buys two meals.

![A 2xx confirms and a 4xx rejects. Anything else goes to a status check by key](../images/handling-slow-and-flaky-networks/write-flow.png)

*Show unknown and check the status and then decide.*

```js
async function sendOrder(cart) {
  try {
    const res = await fetch("/api/orders", {
      method: "POST",
      headers: { "Content-Type": "application/json", "Idempotency-Key": cart.key },
      body: JSON.stringify(cart.items),
      signal: AbortSignal.timeout(20000),
    });
    if (res.ok) return "confirmed";
    return res.status < 500 ? "rejected" : "unknown";
  } catch {
    return "unknown";
  }
}

async function checkOrder(key) {
  try {
    const res = await fetch(`/api/orders/by-key/${key}`, { signal: AbortSignal.timeout(5000) });
    if (res.ok) return "confirmed";
    return res.status === 404 ? "missing" : "unknown";
  } catch {
    return "unknown";
  }
}

async function placeOrder(cart, show) {
  const stopAt = performance.now() + 45000;
  show("sending");
  let status = await sendOrder(cart);
  while (status === "unknown" && performance.now() < stopAt) {
    show("unknown");
    status = await checkOrder(cart.key);
    if (status === "missing") status = await sendOrder(cart);
    if (status === "unknown") await sleep(5000);
  }
  show(status);
}
```

The key is created when the cart opens and saved with the draft so a reload can still ask. And a 404 proves little because the order may still sit in a slow pipe. So the status check tells the user the truth and the same key keeps the resend safe.

When the budget runs out the screen stays on unknown and checks again on the next open. Queueing writes for later belongs to the offline module.

> **Golden Rule**
> 
> No reply is not a failure. Show the write as unknown and check the status and only then decide.

---

## 8. Testing on a Bad Network

Each tool shows something and misses something.

| Tool | Good For | Blind Spot |
|---|---|---|
| DevTools presets and custom profiles | Slow loads at your real speeds | Adds delay only so no loss or stalls |
| DevTools Offline toggle | A clean cut | onLine turns false so lie fi stays untested |
| Network Link Conditioner or tc netem | Packet loss on the whole device | Takes setup |
| Playwright routes | Hung calls and lost replies in CI | Only what you script |
| Field data | What users really get | Arrives after release |

A Playwright route that never answers acts like lie fi. This one saves the order and kills the reply.

```js
test("order survives a lost reply", async ({ page }) => {
  await page.route("**/api/orders", async (route) => {
    await route.fetch();
    await route.abort("connectionreset");
  });
  await page.goto("/checkout");
  await page.getByRole("button", { name: "Place order" }).click();
  await expect(page.getByText("Checking your order")).toBeVisible();
  await expect(page.getByText("Order confirmed")).toBeVisible({ timeout: 30000 });
});
```

Field data ends the guessing. Log each key call with its time and outcome and `effectiveType` and region. Then read the 75th and 95th percentile for each split. An average for all of India hides the district where one call in three times out.

---

## 9. A Real Story: The Thali That Failed and Still Arrived

Bilaspur in Chhattisgarh is a big railway junction. A startup there delivers hot meals to train seats. Founder Kamlesh Dewangan built it for the line through the forest hills around Pendra Road where the signal comes and goes.

On the office WiFi the site felt instant. Then the complaints came. Passenger Hemlata Verma typed her coach and seat three times because a reload emptied the form. Others watched a spinner for two minutes. The worst ones saw Order failed and then a ₹180 thali arrived.

Frontend developer Yamini Kashyap stopped reading logs and bought a ticket. The order POST had a fixed 5 s limit and payment alone took 3.5 s. One weak stretch and the screen said failed while the kitchen was cooking. Passengers tapped again with a fresh id and got two meals. The 480 KB menu had no limit at all. At halts the phone joined station WiFi and every call failed under full bars.

> 💡 **Step by Step**
> 
> - Every call got a limit and a budget.
> - A still working note appeared after 4 s.
> - The menu opened from its cached copy and the reply fell to 60 KB.
> - Checkout saved a draft on every pause.
> - Each cart got a key and silence now showed Checking your order while a status check ran.
> - Failures at halts suggested signing in to the WiFi.

![The menu fell to 60 KB and opens from cache. False failures and double meals fell to none](../images/handling-slow-and-flaky-networks/story.png)

*The trains stayed the same. The app stopped pretending.*

Her dashboard held one more surprise. Rows marked 4g on the forest stretch timed out as often as rows marked 3g. So page size moved to her own meter.

---

## 10. One Menu and One Order on Three Networks

This demo sends the menu read and the order through scripted networks on a simulated clock. You need Node.js 18 or newer and no packages.

```js
const GOOD_4G = { name: "good 4G", rttMs: 80, kbPerSec: 500, drops: [] };
const SLOW_3G = { name: "slow 3G", rttMs: 1500, kbPerSec: 20, drops: [] };
const TRAIN = { name: "train", rttMs: 300, kbPerSec: 100, drops: [[600, 24000]] };
const DEAD_ZONE = { name: "train in a long dead zone", rttMs: 300, kbPerSec: 100, drops: [[600, 90000]] };

const MENU = { upKb: 1, downKb: 60, serverMs: 100 };
const ORDER = { upKb: 2, downKb: 1, serverMs: 3500 };
const STATUS = { upKb: 1, downKb: 1, serverMs: 100 };

const FIXED_READ = { attemptMs: 3000, budgetMs: 12000, hintMs: Infinity };
const TUNED_READ = { attemptMs: 8000, budgetMs: 20000, hintMs: 4000, cached: true };
const OLD_WRITE = { attemptMs: 5000, tapAgainAt: 30000 };
const WRITE = { attemptMs: 20000, budgetMs: 45000, hintMs: 4000, checkMs: 5000, checkGapMs: 5000 };
const BACKOFF_MS = [1000, 2000, 4000];

const seconds = (ms) => `${(ms / 1000).toFixed(1)} s`;
const line = ({ at, text }) => `${seconds(at).padStart(7)}  ${text}`;

function createLink({ rttMs, kbPerSec, drops }) {
  const clear = (from, to) => !drops.some(([start, end]) => from < end && to > start);
  const trip = (kb) => rttMs / 2 + (kb / kbPerSec) * 1000;
  return (at, call, onServer = () => null) => {
    const arrives = at + trip(call.upKb);
    if (!clear(at, arrives)) return { doneAt: Infinity, body: null };
    const body = onServer();
    const sentBack = arrives + call.serverMs;
    const doneAt = sentBack + trip(call.downKb);
    return { doneAt: clear(sentBack, doneAt) ? doneAt : Infinity, body };
  };
}

function createServer() {
  const orders = new Map();
  return {
    save(key) {
      if (!orders.has(key)) orders.set(key, `order ${orders.size + 1}`);
      return orders.get(key);
    },
    find: (key) => orders.get(key) ?? null,
    count: () => orders.size,
  };
}

function createTimeline() {
  const lines = [];
  const sorted = () => [...lines].sort((a, b) => a.at - b.at);
  return {
    say: (at, text) => lines.push({ at, text }),
    last: () => sorted().pop(),
    print: () => sorted().forEach((entry) => console.log(line(entry))),
  };
}

const closer = (say, hintAt) => (at, text) => {
  say(at, text);
  if (at > hintAt) say(hintAt, "still working note appears");
};

function readMenu(send, plan, say) {
  const finish = closer(say, plan.hintMs);
  let now = 0;
  if (plan.cached) say(0, "cached menu on screen");
  for (let attempt = 1; ; attempt++) {
    const limit = Math.min(plan.attemptMs, plan.budgetMs - now);
    say(now, `attempt ${attempt} sent with a limit of ${seconds(limit)}`);
    const { doneAt } = send(now, MENU);
    if (doneAt - now <= limit) return finish(doneAt, "fresh menu on screen");
    now += limit;
    say(now, `attempt ${attempt} timed out`);
    const gap = BACKOFF_MS[attempt - 1];
    if (now + gap >= plan.budgetMs) {
      return finish(now, plan.cached ? "budget spent, cached menu stays with Try again" : `error on a blank screen after ${attempt} attempts`);
    }
    now += gap;
  }
}

function oldPlaceOrder(send, server, say) {
  const tap = (at, id) => {
    say(at, `tap sends ${id}`);
    const { doneAt } = send(at, ORDER, () => server.save(id));
    const answered = doneAt - at <= OLD_WRITE.attemptMs;
    say(answered ? doneAt : at + OLD_WRITE.attemptMs, answered ? "screen says confirmed" : "screen says Order failed");
    return answered;
  };
  if (!tap(0, "id-1")) tap(OLD_WRITE.tapAgainAt, "id-2");
}

function placeOrder(send, server, startAt, say) {
  const key = "cart-41";
  const stopAt = startAt + WRITE.budgetMs;
  const finish = closer(say, startAt + WRITE.hintMs);
  let now = startAt;
  let needsSend = true;
  say(now, `tap sends ${key}`);
  while (now < stopAt) {
    const limit = Math.min(needsSend ? WRITE.attemptMs : WRITE.checkMs, stopAt - now);
    const reply = needsSend ? send(now, ORDER, () => server.save(key)) : send(now, STATUS, () => server.find(key));
    const answered = reply.doneAt - now <= limit;
    if (answered && needsSend) return finish(reply.doneAt, "screen says confirmed");
    if (answered && reply.body) return finish(reply.doneAt, `status check finds ${reply.body}, screen says confirmed`);
    if (answered) {
      now = reply.doneAt;
      needsSend = true;
      say(now, `status check finds nothing, resend with the same key ${key}`);
    } else if (needsSend) {
      now += limit;
      needsSend = false;
      say(now, "no reply, screen says Checking your order");
    } else {
      now += limit;
      say(now, "status check timed out, still unknown");
      now += WRITE.checkGapMs;
    }
  }
  return finish(stopAt, "budget spent, button stays locked, check again on next open");
}

function showOrder(label, drive) {
  console.log(`\n${label}`);
  const server = createServer();
  const { say, print } = createTimeline();
  drive(server, say);
  print();
  console.log(`         orders on the server: ${server.count()}`);
}

console.log("Part 1: read the menu with one fixed 3 s timeout");
for (const profile of [GOOD_4G, SLOW_3G, TRAIN]) {
  const { say, last } = createTimeline();
  readMenu(createLink(profile), FIXED_READ, say);
  console.log(`${profile.name.padEnd(8)}${line(last())}`);
}

console.log("\nPart 2: same read with an 8 s limit and a 20 s budget");
for (const profile of [GOOD_4G, SLOW_3G, TRAIN]) {
  console.log(`\n${profile.name}`);
  const { say, print } = createTimeline();
  readMenu(createLink(profile), TUNED_READ, say);
  print();
}

console.log("\nPart 3: old order button with a 5 s limit and a new id per tap");
for (const profile of [GOOD_4G, SLOW_3G, TRAIN]) {
  showOrder(profile.name, (server, say) => oldPlaceOrder(createLink(profile), server, say));
}

console.log("\nPart 4: order with a 20 s limit and a 45 s budget and one key");
showOrder("good 4G", (server, say) => placeOrder(createLink(GOOD_4G), server, 0, say));
showOrder("slow 3G", (server, say) => placeOrder(createLink(SLOW_3G), server, 0, say));
showOrder("train with the reply lost", (server, say) => placeOrder(createLink(TRAIN), server, 0, say));
showOrder("train with the request lost", (server, say) => placeOrder(createLink(TRAIN), server, 1000, say));
showOrder(DEAD_ZONE.name, (server, say) => placeOrder(createLink(DEAD_ZONE), server, 0, say));
```

Save it as flaky_network.mjs and run `node flaky_network.mjs` in a terminal.

```plaintext
Part 1: read the menu with one fixed 3 s timeout
good 4G   0.3 s  fresh menu on screen
slow 3G  12.0 s  error on a blank screen after 3 attempts
train    12.0 s  error on a blank screen after 3 attempts

Part 2: same read with an 8 s limit and a 20 s budget

good 4G
  0.0 s  cached menu on screen
  0.0 s  attempt 1 sent with a limit of 8.0 s
  0.3 s  fresh menu on screen

slow 3G
  0.0 s  cached menu on screen
  0.0 s  attempt 1 sent with a limit of 8.0 s
  4.0 s  still working note appears
  4.7 s  fresh menu on screen

train
  0.0 s  cached menu on screen
  0.0 s  attempt 1 sent with a limit of 8.0 s
  4.0 s  still working note appears
  8.0 s  attempt 1 timed out
  9.0 s  attempt 2 sent with a limit of 8.0 s
 17.0 s  attempt 2 timed out
 19.0 s  attempt 3 sent with a limit of 1.0 s
 20.0 s  attempt 3 timed out
 20.0 s  budget spent, cached menu stays with Try again

Part 3: old order button with a 5 s limit and a new id per tap

good 4G
  0.0 s  tap sends id-1
  3.6 s  screen says confirmed
         orders on the server: 1

slow 3G
  0.0 s  tap sends id-1
  5.0 s  screen says Order failed
 30.0 s  tap sends id-2
 35.0 s  screen says Order failed
         orders on the server: 2

train
  0.0 s  tap sends id-1
  5.0 s  screen says Order failed
 30.0 s  tap sends id-2
 33.8 s  screen says confirmed
         orders on the server: 2

Part 4: order with a 20 s limit and a 45 s budget and one key

good 4G
  0.0 s  tap sends cart-41
  3.6 s  screen says confirmed
         orders on the server: 1

slow 3G
  0.0 s  tap sends cart-41
  4.0 s  still working note appears
  5.2 s  screen says confirmed
         orders on the server: 1

train with the reply lost
  0.0 s  tap sends cart-41
  4.0 s  still working note appears
 20.0 s  no reply, screen says Checking your order
 25.0 s  status check timed out, still unknown
 30.4 s  status check finds order 1, screen says confirmed
         orders on the server: 1

train with the request lost
  1.0 s  tap sends cart-41
  5.0 s  still working note appears
 21.0 s  no reply, screen says Checking your order
 26.0 s  status check timed out, still unknown
 31.4 s  status check finds nothing, resend with the same key cart-41
 35.3 s  screen says confirmed
         orders on the server: 1

train in a long dead zone
  0.0 s  tap sends cart-41
  4.0 s  still working note appears
 20.0 s  no reply, screen says Checking your order
 25.0 s  status check timed out, still unknown
 35.0 s  status check timed out, still unknown
 45.0 s  status check timed out, still unknown
 45.0 s  budget spent, button stays locked, check again on next open
         orders on the server: 1
```

Here is what each part of the code does.

1. **createLink.** Turns a profile into a send function. Any trip that touches a drop is lost.
2. **readMenu.** Runs attempts inside the budget with growing waits.
3. **oldPlaceOrder and placeOrder.** The 5 s button and the unknown state with one key.

Part 1 kills a call that needs 4.7 s three times. Part 2 lands it just after the note at 4 s and the train keeps its cached menu. Part 3 shows why the office missed it. Good 4G looks perfect while slow 3G says failed twice and holds two orders.

Part 4 always ends with one order. A found order confirms at 30.4 s and a missing one is resent and confirms at 35.3 s. In the long dead zone the screen says unknown at 45 s while the order exists. A failed message there would be a lie.

Try setting attemptMs in FIXED_READ to 5000 and watch slow 3G pass on attempt 1.

---

## 11. Common Mistakes

These habits look fine on a fast link and fall apart on a real one.

- Testing only on office WiFi.
- Leaving a fetch with no limit.
- Using one timeout for every kind of call.
- Limiting each attempt with no total budget.
- Trusting `navigator.onLine` or a 4g label.
- Clearing the form before the reply is confirmed.
- Showing a timeout on a write as a failure.

---

## 12. Interview Questions

These questions check whether your data layer can survive a real network.

| Question | Short Answer |
|---|---|
| What is lie fi? | A connection that looks fine while almost no data moves. Only a time limit catches it. |
| How do you pick a timeout? | Per request type from field data on your weakest common network. |
| Why add a total budget? | Attempt limits add up across retries so the wait needs one ceiling. |
| Why not trust effectiveType? | It is coarse and Chromium only and looks backward. |
| What do you do when a write times out? | Show unknown and check status by key. Then confirm or resend with the same key. |
| How do you test a lost reply? | Let the request reach the server and abort the reply in a Playwright route. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- Give every request type a limit and a total budget.
- A slow success beats a false failure.
- Grow the message with the wait.
- Send less on weak links and judge them with your own timings.
- Keep typed text in a draft until the server confirms.
- A write with no reply is unknown until a status check decides.

The next lesson **Working with Blobs and Streams** shows how to handle files and data that arrive piece by piece.
