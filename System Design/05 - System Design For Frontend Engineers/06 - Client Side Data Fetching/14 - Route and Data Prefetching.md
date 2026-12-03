# Route and Data Prefetching

*System Design For Frontend Engineers › Client Side Data Fetching*

Source: https://algorithmxlr8.io/frontend-system-design/route-and-data-prefetching

Most apps start work for the next screen only after the tap. The chunk downloads and the API call goes out while the user watches a spinner. Yet the app often has a good idea of what comes next. A pointer rests on a row. A cart leads to checkout. **Prefetching** fetches what the next screen needs before the user goes there so the wait happens while they are still deciding.

![With no prefetch the downloads start after the tap. With prefetch on hover they run before it and the screen appears at once](../images/route-and-data-prefetching/overview.png)

*The same downloads happen. Only their place on the timeline moves.*

This lesson splits prefetching into route code and route data and compares five triggers in real code. Then come the costs and the guards and how to measure the result. A stay booking site in Ujjain learns those costs the hard way and a demo times each trigger on a simulated clock.

---

## 1. Understanding Route and Data Prefetching

These words come up whenever a team tries to make taps feel instant.

- **Prefetch:** Fetching something for a screen the user has not opened yet.
- **Route code:** The lazy chunk that holds the next screen's components.
- **Route data:** The API reply that screen needs, placed in the client cache.
- **Trigger:** The signal that starts a prefetch.
- **Lead time:** The gap between the trigger and the tap.
- **Dwell:** A short wait to confirm the signal lasts.
- **Hit rate:** Prefetches that got used divided by all prefetches sent.
- **Waste:** Bytes and server work spent on prefetches nobody used.

> 💡 **Think of It Like This**
> 
> Think about the compounder at a busy family clinic in a small town. Forty patients sit on the benches. When the doctor starts writing for the current patient the compounder pulls the next file from the rack. The BP machine was laid out once in the morning. So the next patient sits down and the doctor begins at once.
> 
> He never pulls all forty files at eight o'clock because some people leave and each unused file must go back. He never writes a fee slip early because a slip records a visit that has not happened.
> 
> **The BP machine is the route code and the patient file is the route data. The doctor starting to write is the trigger. Files pulled for people who left are waste. The fee slip is a request that changes state.**

---

## 2. The Two Things to Prefetch

A screen needs code and data before it can appear. They behave very differently as guesses.

![A trigger starts the route code and the route data. Code lands in the module cache and data lands in the client cache so the tap needs no network](../images/route-and-data-prefetching/parts.png)

*One trigger and two downloads. Each one lands in its own cache.*

| Question | Route Code | Route Data |
|---|---|---|
| How many to fetch | One chunk serves every row | One reply per row |
| Can it go stale | Not until the next deploy | Yes so it needs a time limit |
| Can it be personal | No | Often |
| Cost of a wrong guess | Paid once | Paid again on every row |

So code is a cheap guess and can go early while data needs a stronger signal. One function serves every trigger.

```js
const loadStayPage = () => import("./StayPage");
const StayPage = lazy(loadStayPage);

function prefetchStay(id) {
  loadStayPage();
  queryClient.prefetchQuery(stayQuery(id));
}
```

Calling `import()` early downloads the chunk and also runs it. On a budget phone keep that away from busy moments.

Some neighbours live in other lessons. **Prerendering and Speculation Rules** prepares whole pages for full navigations and does nothing for a route change inside a single page app. **Request Waterfalls** used preload hints for files the current page needs. **Code Splitting, Lazy Loading and Tree Shaking** shows later how chunks are cut. **Resource Hints** covers `link rel="prefetch"` in depth.

---

## 3. Picking a Trigger

A trigger is a bet. The earlier it fires the more lead time you gain and the more often you lose.

| Trigger | Lead Time Gained | Waste | When to Use It |
|---|---|---|---|
| Hover or focus | About 300 ms | Low | Lists and menus on laptops |
| Touchstart or pointerdown | About 90 ms | Very low | Phones where no hover exists |
| Link enters the viewport | Seconds | High | A few links with small replies |
| Browser is idle | Seconds or minutes | Medium | The one screen most users open next |
| Prediction from analytics | Seconds or minutes | Depends on the model | A next step with a high measured chance |

Phones are the hard case in India because most users have no hover at all. A press gives little lead and a viewport trigger fires for rows nobody wants. Three questions settle the choice and `matchMedia("(hover: hover)")` answers the second.

![One clear next step means idle or prediction. Otherwise hover devices use hover and focus. Without hover a short light list can use the viewport and the rest use pointer down](../images/route-and-data-prefetching/pick.png)

*Ask these three questions in order.*

In code the short delay ignores a pointer that only passes over a row.

```js
function watchIntent(link, id) {
  let timer;
  link.addEventListener("mouseenter", () => {
    timer = setTimeout(() => prefetchStay(id), 80);
  });
  link.addEventListener("mouseleave", () => clearTimeout(timer));
  link.addEventListener("focus", () => prefetchStay(id));
  link.addEventListener("pointerdown", () => prefetchStay(id));
}
```

A finger that starts a scroll on a row also fires pointerdown so expect a little waste.

The viewport trigger needs a dwell. A fast scroll passes dozens of rows and none of them deserve a fetch.

```js
const timers = new Map();

const watcher = new IntersectionObserver((entries) => {
  for (const { target, isIntersecting } of entries) {
    clearTimeout(timers.get(target));
    if (!isIntersecting) continue;
    timers.set(target, setTimeout(() => {
      watcher.unobserve(target);
      prefetchStay(target.dataset.id);
    }, 400));
  }
});

document.querySelectorAll("[data-id]").forEach((row) => watcher.observe(row));
```

Idle and prediction pair well. If 62 percent of people on the cart page go to checkout then warm checkout once the cart settles. A cutoff stops weak guesses.

```js
const NEXT_ROUTE = { "/cart": { load: loadCheckout, chance: 0.62 } };
const whenIdle = window.requestIdleCallback ?? ((fn) => setTimeout(fn, 2000));

whenIdle(() => {
  const next = NEXT_ROUTE[location.pathname];
  if (next && next.chance >= 0.4) next.load();
});
```

---

## 4. Prefetching in Real Code

Query libraries and routers do much of this for you. In TanStack Query the pair to get right is `prefetchQuery` and `staleTime`.

```js
const stayQuery = (id) => queryOptions({
  queryKey: ["stay", id],
  queryFn: ({ signal }) => api.stay(id, { signal }),
  staleTime: 60_000,
});

queryClient.prefetchQuery(stayQuery(id));

function StayDetails({ id }) {
  const { data } = useQuery(stayQuery(id));
  return <Details stay={data} />;
}
```

The default `staleTime` is zero. The page would show the prefetched reply and then fetch it again on mount so you pay twice. One shared options object keeps the prefetch and the page in agreement. A tap during a prefetch joins the running request.

The route loader from **Request Waterfalls** stays as the safety net. Its `prefetchQuery` call does nothing while the reply is fresh and starts the request when no trigger fired.

| Tool | Default | How to Change It |
|---|---|---|
| Next.js Link in the App Router | Prefetches in production when the link enters the viewport. A dynamic route stops at the nearest `loading.js` | `prefetch={false}` turns it off and `prefetch={true}` fetches the full route |
| React Router Link in framework mode | No prefetch | `prefetch="intent"` waits for hover or focus. `viewport` and `render` start earlier |

So a long list in Next.js sends many requests with no code from you. Switch it off until the pointer arrives.

```js
function StayLink({ id, children }) {
  const [warm, setWarm] = useState(false);
  return (
    <Link href={`/stays/${id}`} prefetch={warm ? null : false} onMouseEnter={() => setWarm(true)}>
      {children}
    </Link>
  );
}
```

A list page also holds part of the next screen already. Show the row's name and photo and price at once and let the rest fill in.

![Photo and name and price and distance show at once from the list row. Gallery and rooms left and rules and reviews fill in later](../images/route-and-data-prefetching/warm.png)

*The list already paid for the left column.*

```js
function useStay(id) {
  const queryClient = useQueryClient();
  return useQuery({
    ...stayQuery(id),
    placeholderData: () =>
      queryClient.getQueryData(["stays", "list"])?.rows.find((row) => row.id === id),
  });
}
```

Use `placeholderData` for a partial row. `initialData` enters the cache as the real record so a half filled row would pass as complete until it goes stale. Keep it for rows that have every field. Warming from the list costs no extra bytes so it still works when prefetching is off.

---

## 5. What Prefetching Costs

Every guess is a real request and somebody pays for it. Your server pays in load. In India the user pays too. Most phones run on prepaid packs with a daily limit and speed falls to a crawl once it is gone. A reply nobody opens spends their money on your guess.

| Risk | Guard |
|---|---|
| Wasted bandwidth and server load | Prefetch small replies and never photo galleries |
| Mobile data on prepaid packs | Skip when Save-Data is on or the connection is slow |
| Too many requests at once | Run two at a time and queue the rest |
| Slowing the current screen | Start after it loads and use low priority |
| Old work after a route change | Drop the queue and abort all but the target |
| Personal or sensitive data | Skip statements and health reports and private messages |
| Hidden state changes | Prefetch only reads with no side effects |

![A trigger is skipped on Save-Data or 2g or for an unsafe request or a reply already held. The rest queue and fetch at low priority](../images/route-and-data-prefetching/guards.png)

*A prefetch has to earn its place at every step.*

```js
const queue = [];
let running = 0;

function canPrefetch() {
  const net = navigator.connection;
  if (!net) return true;
  return !net.saveData && !net.effectiveType.includes("2g");
}

function prefetchSafely(id) {
  if (canPrefetch() && !queue.includes(id)) queue.push(id);
  pump();
}

function pump() {
  while (running < 2 && queue.length) {
    const id = queue.shift();
    running += 1;
    queryClient
      .prefetchQuery({
        ...stayQuery(id),
        queryFn: ({ signal }) => api.stay(id, { signal, priority: "low" }),
      })
      .finally(() => {
        running -= 1;
        pump();
      });
  }
}

function onNavigate(targetId) {
  queue.length = 0;
  queryClient.cancelQueries({
    queryKey: ["stay"],
    predicate: (query) => query.queryKey[1] !== targetId,
  });
}
```

`navigator.connection` exists only in Chromium browsers so Safari and Firefox rely on the limits. Keep the prefetch for the screen the user is entering because the tap needs it.

State needs the hardest line. A GET is safe only when the server treats it that way. View counters and read receipts and one time links all hide behind plain GETs. Prefetching the checkout code is fine. Creating the order is not.

> **Golden Rule**
> 
> Prefetch only what is safe to fetch and cheap to throw away. If either part is false wait for the tap.

---

## 6. Measuring Hit Rate

A prefetch nobody measures stays forever. Track each one from its trigger to the tap.

```js
const sent = new Map();
const totals = { taps: 0, helped: 0 };

function trackPrefetch(id, trigger, bytes) {
  sent.set(id, { trigger, bytes, used: false });
}

function trackTap(id) {
  totals.taps += 1;
  if (!sent.has(id)) return;
  sent.get(id).used = true;
  totals.helped += 1;
}

document.addEventListener("visibilitychange", () => {
  if (document.visibilityState !== "hidden") return;
  navigator.sendBeacon("/metrics/prefetch", JSON.stringify({ totals, sent: [...sent.values()] }));
});
```

- **Hit Rate**: Prefetched and used divided by all prefetches. It shows how good your guesses are. Prefetching less always raises it.
- **Coverage**: Taps that found a prefetch divided by all taps. It shows how many people got help. Prefetching more always raises it.

Read the two together and split them by trigger. Add wasted bytes per visit and compare tap to content with and without prefetching. As a rough guide worry when fewer than one in five get used. Keep a remote flag too so a sale day can switch it all off.

---

## 7. A Real Story: The Rooms That Sold Out With Nobody in Them

Ujjain sits on the Shipra river in Madhya Pradesh and crowds at the Mahakaleshwar temple peak in the month of Shravan. A startup there lists dharamshalas and guest houses near the temple. Most visitors book from budget phones.

Opening a stay took about 2.4 s on weak 4G. Product lead Sanskriti Kothari wanted it instant before Shravan. Frontend developer Devesh Patidar added an IntersectionObserver that prefetched the full reply for every row in view. In the office each tap felt instant.

Within days the bills arrived. Each prefetch pulled the photo gallery too so a visit grew from 3 MB to 26 MB. Pilgrim Mohanlal Gurjar from Ratlam wrote that four visits had eaten his last 100 MB. After a fast scroll some taps took 3 s behind rows nobody wanted.

The worst came on the first Monday of Shravan. The stay reply placed a ten minute hold on a room so the price stayed fixed while a guest filled the form. Every row that scrolled past held a room for nobody. Stays near the temple showed sold out with their beds empty.

> 💡 **Step by Step**
> 
> - Devesh tagged each prefetch and saw only 5 in every 100 get opened.
> - The hold moved to a POST sent when a guest presses Book This Room.
> - A 6 KB summary replaced the full reply and galleries stopped prefetching.
> - A row now had to rest in view for 400 ms and only the top three rows qualified.
> - Prefetches ran two at a time at low priority and honoured Save-Data.
> - The stay page showed the name and photo from the list row at once.

![Prefetching every row cost 26 MB a visit with a 5 percent hit rate and hundreds of empty holds. Guards cut that to 3 MB with a 40 percent hit rate and none](../images/route-and-data-prefetching/story.png)

*The tap stayed fast. Everything around it got cheaper.*

The rooms came back the same evening. Sanskriti put hit rate on the weekly dashboard so a new trigger has to prove itself.

---

## 8. Measure Each Trigger in Code

This demo replays one visit to a list of 30 stays with three taps. A simulated clock drives a fake network that carries one reply at a time so prefetches can get in the way. You need Node.js 18 or newer and no packages.

```js
const RTT_MS = 200;
const SERVER_MS = 100;
const KB_PER_MS = 0.1;
const RENDER_MS = 40;
const CHUNK_KB = 80;
const REPLY_KB = 20;

const rows = (from, to) => Array.from({ length: to - from + 1 }, (_, i) => from + i);

const SESSION = [
  { at: 0, type: "view", rows: rows(1, 6) },
  { at: 1500, type: "hover", row: 2 },
  { at: 2600, type: "hover", row: 4 },
  { at: 2810, type: "press", row: 4 },
  { at: 2900, type: "tap", row: 4 },
  { at: 8000, type: "press", row: 9, scroll: true },
  { at: 8000, type: "view", rows: rows(7, 12) },
  { at: 8200, type: "view", rows: rows(13, 18) },
  { at: 8400, type: "view", rows: rows(19, 24) },
  { at: 9000, type: "hover", row: 22 },
  { at: 9300, type: "hover", row: 20 },
  { at: 9510, type: "press", row: 20 },
  { at: 9600, type: "tap", row: 20 },
  { at: 14000, type: "view", rows: rows(25, 30) },
  { at: 15200, type: "hover", row: 27 },
  { at: 15410, type: "press", row: 27 },
  { at: 15500, type: "tap", row: 27 },
];
const LAPTOP = SESSION.filter((event) => !event.scroll);
const PHONE = SESSION.filter((event) => event.type !== "hover");

const PLANS = [
  { name: "no prefetch" },
  { name: "on hover", on: "hover" },
  { name: "on press", on: "press" },
  { name: "in viewport", on: "view" },
  { name: "viewport guarded", on: "view", dwellMs: 400, maxInFlight: 2, lane: "low", dropOnTap: true },
];
const FAST_LINK = { saveData: false, effectiveType: "4g" };
const SAVE_DATA = { saveData: true, effectiveType: "4g" };

function canPrefetch(connection) {
  if (connection.saveData) return false;
  return !connection.effectiveType.includes("2g");
}

function createClock() {
  const tasks = [];
  let now = 0;
  let seq = 0;
  return {
    now: () => now,
    at: (time, fn) => tasks.push({ time, seq: seq++, fn }),
    run() {
      while (tasks.length) {
        tasks.sort((a, b) => a.time - b.time || a.seq - b.seq);
        const task = tasks.shift();
        now = task.time;
        task.fn();
      }
    },
  };
}

function createLink(clock) {
  const lanes = { normal: [], low: [] };
  let busy = false;
  const pump = () => {
    if (busy) return;
    const job = lanes.normal.shift() ?? lanes.low.shift();
    if (!job) return;
    busy = true;
    clock.at(clock.now() + job.kb / KB_PER_MS, () => {
      busy = false;
      job.done();
      pump();
    });
  };
  return {
    send(kb, waitMs, lane, done) {
      clock.at(clock.now() + waitMs, () => {
        lanes[lane].push({ kb, done });
        pump();
      });
    },
  };
}

function createLoader(link, plan) {
  const items = new Map();
  const waiting = [];
  let inFlight = 0;
  const start = (key, by, lane) => {
    const isChunk = key === "chunk";
    const item = { by, kb: isChunk ? CHUNK_KB : REPLY_KB, ready: false, used: false, listeners: [] };
    items.set(key, item);
    if (by === "prefetch") inFlight += 1;
    link.send(item.kb, isChunk ? RTT_MS : RTT_MS + SERVER_MS, lane, () => {
      item.ready = true;
      item.listeners.splice(0).forEach((fn) => fn());
      if (by === "prefetch") inFlight -= 1;
      startNext();
    });
  };
  const startNext = () => {
    while (waiting.length && inFlight < (plan.maxInFlight ?? Infinity)) {
      start(waiting.shift(), "prefetch", plan.lane ?? "normal");
    }
  };
  return {
    items,
    prefetch(key) {
      if (items.has(key) || waiting.includes(key)) return;
      waiting.push(key);
      startNext();
    },
    need(key, then) {
      if (waiting.includes(key)) waiting.splice(waiting.indexOf(key), 1);
      if (!items.has(key)) start(key, "tap", "normal");
      const item = items.get(key);
      item.used = true;
      if (item.ready) then();
      else item.listeners.push(then);
    },
    dropQueue: () => waiting.splice(0),
  };
}

function run(session, plan, connection) {
  const clock = createClock();
  const loader = createLoader(createLink(clock), plan);
  const taps = [];
  let visible = new Set();

  const warm = (row) => {
    if (!canPrefetch(connection)) return;
    loader.prefetch("chunk");
    loader.prefetch(`stay ${row}`);
  };
  const handlers = {
    view(event) {
      visible = new Set(event.rows);
      if (plan.on !== "view") return;
      for (const row of event.rows) {
        if (!plan.dwellMs) warm(row);
        else clock.at(clock.now() + plan.dwellMs, () => visible.has(row) && warm(row));
      }
    },
    hover(event) {
      if (plan.on === "hover") warm(event.row);
    },
    press(event) {
      if (plan.on === "press") warm(event.row);
    },
    tap(event) {
      const tappedAt = clock.now();
      if (plan.dropOnTap) loader.dropQueue();
      let missing = 2;
      const arrived = () => {
        missing -= 1;
        if (missing === 0) taps.push(clock.now() + RENDER_MS - tappedAt);
      };
      loader.need("chunk", arrived);
      loader.need(`stay ${event.row}`, arrived);
    },
  };

  for (const event of session) clock.at(event.at, () => handlers[event.type](event));
  clock.run();

  const prefetched = [...loader.items.values()].filter((item) => item.by === "prefetch");
  const used = prefetched.filter((item) => item.used);
  const wastedKb = prefetched.filter((item) => !item.used).reduce((sum, item) => sum + item.kb, 0);
  return { taps, prefetched: prefetched.length, used: used.length, wastedKb };
}

const ms = (value) => `${Math.round(value)} ms`.padStart(8);
const num = (value) => String(value).padStart(7);

function printHeader(title) {
  console.log(`\n${title}`);
  console.log(`${"plan".padEnd(18)}${"tap 1".padStart(8)}${"tap 2".padStart(8)}${"tap 3".padStart(8)}${"average".padStart(9)}${"sent".padStart(7)}${"used".padStart(7)}${"hit".padStart(7)}${"waste KB".padStart(10)}`);
}

function printRow(name, result) {
  const average = result.taps.reduce((sum, tap) => sum + tap, 0) / result.taps.length;
  const hit = result.prefetched ? `${Math.round((result.used / result.prefetched) * 100)}%` : "none";
  console.log(`${name.padEnd(18)}${result.taps.map(ms).join("")} ${ms(average)}${num(result.prefetched)}${num(result.used)}${hit.padStart(7)}${String(result.wastedKb).padStart(10)}`);
}

printHeader("Laptop: 30 stays seen and 3 opened");
for (const plan of PLANS) printRow(plan.name, run(LAPTOP, plan, FAST_LINK));

printHeader("Phone: same visit with no hover and one scroll that starts on a row");
for (const plan of PLANS) printRow(plan.name, run(PHONE, plan, FAST_LINK));

printHeader("Phone with Save-Data on");
printRow("in viewport", run(PHONE, PLANS[3], SAVE_DATA));
```

Save it as prefetch_plans.mjs and run `node prefetch_plans.mjs` in a terminal.

```plaintext

Laptop: 30 stays seen and 3 opened
plan                 tap 1   tap 2   tap 3  average   sent   used    hit  waste KB
no prefetch        1240 ms  540 ms  540 ms   773 ms      0      0   none         0
on hover            240 ms  240 ms  240 ms   240 ms      6      4    67%        40
on press           1150 ms  450 ms  450 ms   683 ms      4      4   100%         0
in viewport          40 ms 1540 ms   40 ms   540 ms     31      4    13%       540
viewport guarded     40 ms   40 ms   40 ms    40 ms     16      4    25%       240

Phone: same visit with no hover and one scroll that starts on a row
plan                 tap 1   tap 2   tap 3  average   sent   used    hit  waste KB
no prefetch        1240 ms  540 ms  540 ms   773 ms      0      0   none         0
on hover           1240 ms  540 ms  540 ms   773 ms      0      0   none         0
on press           1150 ms  450 ms  450 ms   683 ms      5      4    80%        20
in viewport          40 ms 1540 ms   40 ms   540 ms     31      4    13%       540
viewport guarded     40 ms   40 ms   40 ms    40 ms     16      4    25%       240

Phone with Save-Data on
plan                 tap 1   tap 2   tap 3  average   sent   used    hit  waste KB
in viewport        1240 ms  540 ms  540 ms   773 ms      0      0   none         0
```

Here is what each part of the code does.

1. **SESSION.** Timed views and hovers and presses and taps. The phone version has no hover.
2. **PLANS.** Five ways to prefetch. Only the guarded plan has a dwell and a limit.
3. **createLink.** One link where normal requests overtake low ones.
4. **createLoader.** Shares one download per key and tracks whether a tap used it.

Hover brings every laptop tap to 240 ms for 40 KB of waste and does nothing on the phone. Press saves only its 90 ms and pays 20 KB when a scroll starts on a row.

Tap 2 under the plain viewport plan is the surprise. It takes 1,540 ms and that is nearly three times worse than no prefetch. The fast scroll queued 18 replies and the wanted row sat near the back. The guarded plan skips rows flung past so every tap takes 40 ms and waste falls to 240 KB. Save-Data gives the no prefetch times with zero waste.

Try these changes yourself.

1. Set dwellMs to 100 and watch tap 2 slip to 540 ms.
2. Raise RTT_MS to 600 and see the limit of two hold back the guarded plan.

---

## 9. Common Mistakes

These habits turn a speed trick into a bill.

- Prefetching every link in view on a long list.
- Leaving `staleTime` at zero and fetching each reply twice.
- Counting on hover for users who only have thumbs.
- Trusting a GET without asking what the server does on it.
- Using `initialData` for a partial list row.
- Shipping prefetching with no hit rate metric.

---

## 10. Interview Questions

These questions check whether you can prefetch without hurting anyone.

| Question | Short Answer |
|---|---|
| What two things do you prefetch for a route? | The lazy chunk and the API reply placed in the client cache. |
| What replaces hover on phones? | Pointerdown for a small lead or a viewport trigger with a dwell. |
| Why pass a staleTime when prefetching? | With the default of zero the page fetches the same reply again on mount. |
| How can a prefetch make a tap slower? | The tap's request queues behind prefetches. Limit them and use low priority. |
| What must you never prefetch? | Anything that changes state and anything private that needs clear user intent. |
| How do you show a detail page with no prefetch? | Reuse the list row as placeholder data and fill in the rest later. |
| How do you prove it works? | Track hit rate and coverage and wasted bytes and compare tap to content. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- Prefetching moves the wait to before the tap.
- Route code is one cheap guess while route data costs one guess per row.
- Earlier triggers gain lead time and waste more.
- Share one query definition so a staleTime stops double fetching.
- Show the list row at once and let the reply fill in the rest.
- Guard with Save-Data checks and limits and low priority and aborts.
- Never prefetch anything that changes state and always measure hit rate.

The next lesson **Handling Slow and Flaky Networks** shows how an app should behave when the network it counts on turns weak or disappears.
