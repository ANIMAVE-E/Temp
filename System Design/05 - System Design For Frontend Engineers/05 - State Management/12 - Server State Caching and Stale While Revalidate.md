# Server State Caching and Stale While Revalidate

*System Design For Frontend Engineers › State Management*

Source: https://algorithmxlr8.io/frontend-system-design/server-state-caching-and-stale-while-revalidate

Harbour prices and a user profile and a list of alerts all belong to the server. The browser only holds a copy and that copy starts to age the moment it arrives. Many apps fetch this data inside each component and keep it in component state. Every visit then shows a spinner and the same request goes out many times and data that changed on the server never refreshes. A **server state cache** stores each answer under a key along with the time it arrived. **Stale while revalidate** is the rule it follows. Show the cached copy at once and fetch a fresh one in the background and swap it in when it lands.

![A screen asks for harbour prices. With no copy in the cache it fetches with a spinner. A copy that exists is shown at once. When that copy is stale it is refetched in the background and the fresh answer is swapped in. Otherwise nothing more happens](../images/server-state-caching-and-stale-while-revalidate/overview.png)

*The user sees data at once. Freshness is fixed quietly behind the screen.*

This lesson explains why server state needs its own cache and how stale while revalidate works from the HTTP header to a client library. It covers fresh and stale and inactive entries and the settings that control them in TanStack Query. A fishing harbour app in Kollam shows the cost of fetching inside components. The demo runs the same morning through a naive app and a cached one.

---

## 1. Understanding Server State Caching

These words come up in every query library.

- **Server state:** Data the server owns and the client borrows. It can change without the client knowing.
- **Cache entry:** One stored answer with its key and data and the time it was fetched.
- **Fresh:** An entry young enough to use without asking the server.
- **Stale:** An entry old enough that the next trigger should refetch it. It is still shown while that happens.
- **Revalidate:** Fetch the data again to confirm or replace the cached copy.
- **Deduplication:** Many components asking for the same key at the same time share one request.
- **Garbage collection:** Removing entries that no screen has used for some minutes.
- **Pending and fetching:** Pending means there is no data yet. Fetching means a request is running even if old data is on screen.

> 💡 **Think of It Like This**
> 
> Your cousin is coming home on the overnight train and the family asks your father when it reaches. He answers at once. Around seven forty he says and adds that he checked twenty minutes ago. Then he opens the running status app to check again. A minute later he tells everyone it is now fifteen minutes late.
> 
> If your mother and your sister ask at the same moment he checks once and tells them both. Once the cousin is home nobody asks again and he soon forgets the number. When he wakes up from a nap he checks again before he answers because his old answer is probably out of date.
> 
> **His memory is the cache and twenty minutes is the age of the entry. Answering at once and then checking is stale while revalidate. Checking once for two people is deduplication. Forgetting the number after the cousin arrives is garbage collection. Checking after the nap is a refetch when the window gets focus again.**

---

## 2. Why Server State Needs Its Own Cache

Client state and server state behave differently. Treating them the same is where most data bugs start.

| Question | Client State | Server State |
|---|---|---|
| Who owns it? | The browser | The server |
| Can it change behind your back? | No | Yes. Other users and jobs change it |
| Does it need loading and error states? | No | Yes. Every read can be slow or fail |
| Do many screens read the same value? | Sometimes | Very often |
| Does it go out of date? | No | Yes. From the moment it arrives |

Here is the common pattern that ignores those differences.

```js
function PricesCard() {
  const [prices, setPrices] = useState(null);
  useEffect(() => {
    fetch("/api/harbour/prices").then((r) => r.json()).then(setPrices);
  }, []);
  if (!prices) return <Spinner />;
  return <PriceList items={prices} />;
}
```

The data lives inside the component and dies with it. Open the tab again and the spinner returns. Put three components that need the same data on one screen and three identical requests go out. Leave the tab open for an hour and it still shows what it fetched an hour ago.

![Three cards that each fetch the profile send three requests for the same answer. Three cards that read one cache entry share one request](../images/server-state-caching-and-stale-while-revalidate/dedupe.png)

*One key and one entry and one request.*

---

## 3. How Stale While Revalidate Works

The idea started in HTTP. RFC 5861 added a `stale-while-revalidate` directive to the Cache-Control header.

```plaintext
Cache-Control: max-age=60, stale-while-revalidate=300
```

For the first 60 seconds the browser uses its cached response without asking. For the next 300 seconds it may still use the old response at once while it fetches a new one in the background. After that it must wait for the network. The user gets speed and the data catches up a moment later.

Query libraries apply the same rule to data held in JavaScript memory. Each entry moves through a short life.

![An answer arrives and is stored. A fresh copy is served with no request. After staleTime passes the stale copy is served and refetched. When no screen uses it the inactive copy is kept in memory. After gcTime passes the entry is removed from the cache](../images/server-state-caching-and-stale-while-revalidate/lifecycle.png)

*Fresh then stale then inactive then gone.*

| Entry State | What a Screen Sees | Request Sent? |
|---|---|---|
| Missing | A loading state | Yes and the screen waits |
| Fresh | The cached data | No |
| Stale | The cached data with a quiet refresh | Yes in the background on mount or focus or reconnect |
| Inactive | Nothing because no screen uses it | No. It waits in memory for gcTime |

Stale does not mean hidden. A stale entry is still shown at once. Stale only means the next trigger will refetch it. The library named SWR from Vercel takes its name from this pattern.

---

## 4. Tuning the Cache in TanStack Query

TanStack Query is a widely used server state library for React. A query has a key and a function that fetches and a few settings.

```js
import { useQuery } from "@tanstack/react-query";

function PricesCard() {
  const { data, isPending, isFetching, dataUpdatedAt } = useQuery({
    queryKey: ["harbour-prices", "kollam"],
    queryFn: () => fetch("/api/harbour/prices?port=kollam").then((r) => r.json()),
    staleTime: 30_000,
  });
  if (isPending) return <Spinner />;
  return <PriceList items={data} refreshing={isFetching} updatedAt={dataUpdatedAt} />;
}
```

`isPending` is true only when there is no data yet. That is the one moment for a spinner. `isFetching` is true during background refetches too so it should drive a small indicator and not a full screen loader. `dataUpdatedAt` lets the screen say how old the numbers are.

| Setting | Default | Meaning |
|---|---|---|
| staleTime | 0 | Data counts as stale as soon as it arrives |
| gcTime | 5 minutes | An entry no screen uses is removed after this long |
| refetchOnWindowFocus | true | Stale queries refetch when the tab or app gets focus |
| refetchOnReconnect | true | Stale queries refetch when the network comes back |
| retry | 3 | Failed requests are retried with a growing delay |

A staleTime of zero still puts the cached copy on screen straight away. It only means every new mount and every focus refetches in the background. Raise staleTime for data that changes slowly so the app stops asking for nothing.

Two more behaviours come for free. Queries with the same key share one request while it is running. When a refetch returns data equal to the old data the library keeps the old object references. That is the structural sharing from the lesson on immutable updates so memoized rows do not redraw.

> **Golden Rule**
> 
> Show cached data at once and fetch fresh data quietly. Choose staleTime per kind of data based on how fast it changes and how much an old value can hurt.

---

## 5. A Real Story: Morning Prices at Nine

Kollam on the Kerala coast is known for its cashew factories and its busy fishing harbours. A startup there runs an app for boat owners and fish traders. It shows harbour auction prices and sea alerts and each boat's catch log and payments. Most users open it on budget phones near the harbour where the signal comes and goes.

Every screen fetched its own data in an effect and kept it in component state. Traders who switched between prices and alerts saw a full screen spinner every time. The home screen sent the same profile request three times because three cards needed it. Worst of all a trader who opened the prices tab at six and checked again at nine still saw the six o'clock prices until he pulled to refresh. One morning several traders quoted sardine at an old rate and lost money on the day's first deals.

Founder Anil Fernandez asked frontend developer Reshma Nair to fix data loading across the app and not one screen at a time.

![Harbour prices get a staleTime of 30 seconds because they move during the auction. Sea alerts get 0 seconds so they are checked on every open. The boat profile gets 10 minutes because it changes once in months. The catch log gets 1 minute because the harbour clerk adds entries](../images/server-state-caching-and-stale-while-revalidate/story.png)

*Each kind of data got a freshness rule that matched how fast it changes.*

> 💡 **Step by Step**
> 
> - Reshma moved every server call into TanStack Query. Components stopped keeping server data in their own state.
> - Each piece of data got one key. The three home cards that needed the boat profile now shared one entry and one request.
> - She agreed on a staleTime for each kind of data with the product team. Prices got 30 seconds and the boat profile got 10 minutes. Sea alerts stayed at zero so they refetched whenever a screen opened.
> - Refetch on focus and on reconnect stayed on. A trader who took out his phone at nine saw the new prices within two seconds.
> - Screens opened on the cached copy with an updated time and a thin bar during background refetches. Sea alerts showed that time in bold so nobody mistook an old alert for a new one.
> - The full screen spinner now appeared only on the very first load of each screen.

Tab switches felt instant on the same phones. The home screen sent one profile request instead of three. Nobody quoted from six o'clock prices again because the screen refreshed itself the moment the app came back to the front.

---

## 6. One Morning Through Two Apps

This demo uses a fake clock and a fake server with a two second delay. A trader opens the home screen and the prices tab and goes back and forth. At four minutes past six the server price changes and the trader picks the phone up again at five past. The naive app fetches in every component and the cached app follows stale while revalidate.

The code needs Node.js 18 or newer and uses no packages.

```js
const SEC = 1000;
const MIN = 60 * SEC;
const START = 6 * 60 * MIN;
let now = START;
let timers = [];

const later = (ms, fn) => timers.push({ at: now + ms, fn });
function advanceTo(time) {
  for (;;) {
    timers.sort((a, b) => a.at - b.at);
    if (!timers.length || timers[0].at > time) break;
    const job = timers.shift();
    now = job.at;
    job.fn();
  }
  now = time;
}
const clock = (t) => {
  const s = Math.floor(t / SEC);
  return `${Math.floor(s / 3600)}:${String(Math.floor(s / 60) % 60).padStart(2, "0")}:${String(s % 60).padStart(2, "0")}`;
};

const server = { profile: "boat St Antony", alerts: "sea calm", prices: "sardine ₹180" };
const fetchFromServer = (key, done) => later(2 * SEC, () => done(server[key]));

const SCREENS = { home: ["profile", "profile", "profile", "alerts"], prices: ["prices"] };

function naiveApp() {
  let requests = 0;
  let spinners = 0;
  let cards = [];
  return {
    open(screen) {
      cards = SCREENS[screen].map((key) => {
        const card = { key, data: null };
        requests++;
        fetchFromServer(key, (d) => (card.data = d));
        return card;
      });
      spinners++;
    },
    focus() {},
    view: () => cards.map((c) => c.data ?? "spinner"),
    totals: () => ({ requests, spinners }),
    keys: () => "none",
  };
}

function cachedApp({ staleTime, gcTime }) {
  const entries = new Map();
  let requests = 0;
  let spinners = 0;
  let keys = [];
  const entry = (key) => {
    if (!entries.has(key)) entries.set(key, { data: null, updatedAt: 0, fetching: false, observers: 0, gcToken: 0 });
    return entries.get(key);
  };
  const fetchKey = (key) => {
    const e = entry(key);
    if (e.fetching) return;
    e.fetching = true;
    requests++;
    fetchFromServer(key, (d) => Object.assign(e, { data: d, updatedAt: now, fetching: false }));
  };
  const stale = (key) => now - entry(key).updatedAt >= staleTime[key];
  const release = (key) => {
    const e = entry(key);
    e.observers--;
    if (e.observers > 0) return;
    const token = ++e.gcToken;
    later(gcTime, () => e.observers === 0 && e.gcToken === token && entries.delete(key));
  };
  return {
    open(screen) {
      keys.forEach(release);
      keys = SCREENS[screen];
      keys.forEach((key) => {
        const e = entry(key);
        e.observers++;
        e.gcToken++;
        if (!e.data || stale(key)) fetchKey(key);
      });
      if (keys.some((key) => !entry(key).data)) spinners++;
    },
    focus() {
      new Set(keys).forEach((key) => stale(key) && fetchKey(key));
    },
    view: () => keys.map((key) => {
      const e = entry(key);
      if (!e.data) return "spinner";
      return e.fetching ? `${e.data} (refreshing)` : e.data;
    }),
    totals: () => ({ requests, spinners }),
    keys: () => [...entries.keys()].join(" and "),
  };
}

const summary = (view) => {
  const spinners = view.filter((v) => v === "spinner").length;
  if (spinners) return `${spinners} spinner${spinners > 1 ? "s" : ""}`;
  const price = view.find((v) => v.startsWith("sardine"));
  if (price) return price;
  const refreshing = view.filter((v) => v.includes("refreshing")).length;
  return refreshing ? `${view.length} cards and ${refreshing} refreshing` : `${view.length} cards shown`;
};

const naive = naiveApp();
const cached = cachedApp({ staleTime: { profile: 10 * MIN, alerts: 0, prices: 30 * SEC }, gcTime: 5 * MIN });
const apps = [naive, cached];

const script = [
  [0, "opens the home screen", (a) => a.open("home")],
  [2 * SEC, "replies arrive", () => {}],
  [20 * SEC, "opens harbour prices", (a) => a.open("prices")],
  [22 * SEC, "replies arrive", () => {}],
  [40 * SEC, "goes back to home", (a) => a.open("home")],
  [70 * SEC, "opens prices again", (a) => a.open("prices")],
  [4 * MIN, "server price changes", () => (server.prices = "sardine ₹210")],
  [5 * MIN, "picks the phone up again", (a) => a.focus()],
  [5 * MIN + 2 * SEC, "replies arrive", () => {}],
];

console.log(`${"time".padEnd(8)} ${"what happened".padEnd(26)} ${"naive screen".padEnd(28)} cached screen`);
for (const [offset, label, act] of script) {
  advanceTo(START + offset);
  if (label === "server price changes") act();
  else apps.forEach(act);
  console.log(`${clock(now).padEnd(8)} ${label.padEnd(26)} ${summary(naive.view()).padEnd(28)} ${summary(cached.view())}`);
}

advanceTo(START + 7 * MIN);
console.log(`\nkeys in the cache at ${clock(now)}   ${cached.keys()}`);
for (const [label, app] of [["naive", naive], ["cached", cached]]) {
  const t = app.totals();
  console.log(`${label.padEnd(7)} requests ${String(t.requests).padStart(2)}   screens that opened on a spinner ${t.spinners}`);
}
```

Save the file as swr_cache.mjs and run `node swr_cache.mjs` in a terminal.

```plaintext
time     what happened              naive screen                 cached screen
6:00:00  opens the home screen      4 spinners                   4 spinners
6:00:02  replies arrive             4 cards shown                4 cards shown
6:00:20  opens harbour prices       1 spinner                    1 spinner
6:00:22  replies arrive             sardine ₹180                 sardine ₹180
6:00:40  goes back to home          4 spinners                   4 cards and 1 refreshing
6:01:10  opens prices again         1 spinner                    sardine ₹180 (refreshing)
6:04:00  server price changes       sardine ₹180                 sardine ₹180
6:05:00  picks the phone up again   sardine ₹180                 sardine ₹180 (refreshing)
6:05:02  replies arrive             sardine ₹180                 sardine ₹210

keys in the cache at 6:07:00   prices
naive   requests 10   screens that opened on a spinner 4
cached  requests  6   screens that opened on a spinner 2
```

Here is what each part of the code does.

1. **later and advanceTo.** A fake clock so the output is the same on every run.
2. **naiveApp.** Every card fetches on open and keeps the answer only while it is on screen.
3. **cachedApp.** One entry per key with the time it was fetched. It skips a request already running and refetches stale keys on open and focus.
4. **release.** When no screen uses a key a timer removes it after gcTime unless a screen comes back first.
5. **summary.** Turns each screen into one short line for the table.

Going back to home shows four spinners in the naive app and four cards at once in the cached one with only the alerts refreshing. Opening prices again shows the old price at once while it refreshes. When the phone is picked up the naive app keeps ₹180 and the cached app moves to ₹210 two seconds later. Profile and alerts were removed after five idle minutes. In total the naive app sent ten requests and opened four screens on a spinner while the cached app sent six and opened two.

Try these changes yourself.

1. Set the prices staleTime to 10 minutes and see the focus refetch disappear.
2. Make the server fail once and add a retry with a growing delay.
3. Set gcTime to zero and watch home open on a spinner when the trader comes back.

---

## 7. Common Mistakes

These mistakes keep server state slow or wrong even with a library in place.

- Copying query data into component state or a global store.
- Showing a full screen spinner for background refetches.
- Leaving staleTime at zero for data that changes once a month.
- Setting a long staleTime on data where an old value causes harm.
- Turning off refetch on focus and then wondering why tabs show old data.

- **Short staleTime**: Data stays close to the server. More background requests and more data used on mobile plans. Good for prices and alerts and anything users act on quickly.
- **Long staleTime**: Fewer requests and a calmer network. Users may see an older value for longer. Good for profiles and settings and reference lists.

---

## 8. Interview Questions

These questions check whether server state caching is clear.

| Question | Short Answer |
|---|---|
| How is server state different from client state? | The server owns it and it can change without the client knowing. It needs loading and error states and goes stale. |
| What is stale while revalidate? | Show the cached copy at once and fetch a fresh copy in the background and swap it in. |
| Where does the name come from? | From the stale-while-revalidate directive of the HTTP Cache-Control header defined in RFC 5861. |
| What is the difference between staleTime and gcTime? | staleTime decides when data needs a refetch. gcTime decides how long an unused entry stays in memory. |
| What is the difference between isPending and isFetching? | isPending means no data yet. isFetching means any request is running including background refetches. |
| Why deduplicate requests? | Many components need the same data. One shared request saves data and keeps every card in step. |
| When does a stale query refetch? | On a new mount and on window focus and on reconnect and on an interval if one is set. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- Server state is borrowed and starts to age the moment it arrives.
- Keep it in a cache keyed by request and not inside components.
- Put the cached copy on screen first and refetch stale data in the background.
- Entries move from fresh to stale to inactive to removed.
- Tune staleTime per kind of data and keep refetch on focus and reconnect.
- Use pending for the first spinner and fetching for a quiet indicator.

The next lesson **Query Keys and Cache Invalidation** shows how to name cache entries well and how to refresh them after the user changes data.
