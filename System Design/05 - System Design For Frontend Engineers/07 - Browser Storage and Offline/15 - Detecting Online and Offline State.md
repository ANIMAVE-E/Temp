# Detecting Online and Offline State

*System Design For Frontend Engineers › Browser Storage and Offline*

Source: https://algorithmxlr8.io/frontend-system-design/detecting-online-and-offline-state

A tablet shows full WiFi bars and a green Online dot while every save spins and fails. The browser is not lying. `navigator.onLine` answers a much smaller question than the one your app is asking. It says whether the device has a network link. Your app needs to know whether it can reach its own server and no browser property can tell you that.

![Four steps from phone to server. The browser property sees only the first](../images/detecting-online-and-offline-state/overview.png)

*The browser sees one step. Real calls see all four.*

This lesson shows what the browser really knows and why real requests are the better signal. Then come a small health check and a four state store read through one hook. After that we cover the screen and the service worker and testing. A container yard in Thoothukudi lives through all of it and a Node demo replays the timeline.

---

## 1. Understanding Connectivity State

These words carry the whole lesson.

- **Device link:** A connection from the device to a router or a cell tower. It says nothing about what lies beyond.
- **Reachability:** Whether your server can actually be reached from here right now.
- **Health check:** A tiny request sent only to confirm a suspicion.
- **Backoff:** A growing wait between checks.
- **Hysteresis:** Asking for more proof to change state than to stay in it. It stops a status from flipping back and forth.
- **Connectivity store:** One place that holds the app's best guess about the connection.

> 💡 **Think of It Like This**
> 
> Think about a village bus stop on a state transport route. The road outside is clear. That tells you nothing about whether a bus will come today. Only a bus that arrives proves the service is running.
> 
> One late bus is not a strike so nobody worries. After two missed buses you phone the depot once. If nobody picks up you call again after ten minutes and then after twenty. You also call when a neighbour hears a horn. After a strike you wait for two buses in a row before you tell the family it is over. Meanwhile the kitchen runs on what is in the house.
> 
> **The clear road is `navigator.onLine`. A bus that arrives is a real request. Phoning the depot is a health check and the longer gaps are backoff. The horn is the online event. Waiting for two buses is hysteresis and the kitchen stock is your cached data.**

---

## 2. What the Browser Really Knows

The browser gives you one property and two events.

```js
console.log(navigator.onLine);
window.addEventListener("offline", () => console.log("link lost"));
window.addEventListener("online", () => console.log("link back"));
```

| Situation | `navigator.onLine` | Server Reachable |
|---|---|---|
| Flight mode | `false` | No |
| WiFi with no internet | `true` | No |
| Captive portal before login | `true` | No |
| VPN adapter up with a dead tunnel | `true` | No |
| Server down | `true` | No |
| Everything fine | `true` | Yes |

So the value is reliable in one direction only. A `false` is a strong sign because a device with no link reaches nothing. Even that can be wrong on Windows where a firewall or VPN can block the system's own check. A `true` proves almost nothing. Virtual network adapters count as a link and so does a router with a cut cable.

The events fire only when the link changes. A dead server or a cut fibre fires nothing because the link never moved. So read the property as a hint and never refuse to send a request because of it. **Handling Slow and Flaky Networks** covered lie fi and timeouts.

---

## 3. Real Requests Are the Signal

Your app already sends requests. Each reply is a free and honest test of the exact path that matters. So the API layer reports every result.

```js
const readReply = (res) => {
  if (res.headers.has("X-From-Cache")) return "network";
  if (res.status >= 500) return "server";
  const type = res.headers.get("Content-Type") ?? "";
  if (res.status === 200 && !type.includes("json")) return "portal";
  return "good";
};

export async function api(path, options) {
  try {
    const res = await fetch(path, options);
    connectivity.report(readReply(res));
    return res;
  } catch (err) {
    if (err.name !== "AbortError") connectivity.report("network");
    throw err;
  }
}
```

| What Came Back | What It Proves | Signal |
|---|---|---|
| 2xx with JSON | The whole path works | good |
| 4xx with JSON | The server answered and disliked this request | good |
| 5xx | The link works and the server has trouble | server |
| 200 with HTML | Something else answered | portal |
| Network error or timeout | No usable path | network |
| Your own abort | Nothing | Ignored |

A 404 is good news for this store. One broken feature belongs to the error state on that screen and **Loading, Error and Empty States** covered that. Only a pattern across calls is a connection problem.

Why check the shape of a 200? A portal cannot fake your HTTPS certificate so most portals just make the call fail. HTML still reaches you through a company gateway whose certificate sits on the device or a plain HTTP call or a hosting rule that answers every path with `index.html`.

> **Golden Rule**
> 
> Treat `navigator.onLine` as a hint. Replies from your own server are the only proof.

---

## 4. A Small Health Check

Real calls stop when the user stops. So one extra tool helps but only once something already looks wrong.

```js
export async function ping() {
  try {
    const res = await fetch("/api/ping", {
      method: "HEAD",
      cache: "no-store",
      signal: AbortSignal.timeout(3000),
    });
    if (res.status >= 500) return "server";
    return res.status === 204 ? "good" : "portal";
  } catch {
    return "network";
  }
}
```

- **Same origin.** It tests the route your API uses and needs no CORS. A big public site says nothing about your server. If the API lives on another host then ping that host.
- **No caching.** An old stored reply must never pass the test.
- **Short timeout.** A check that hangs counts as a bad check.
- **Exact reply.** The endpoint returns an empty 204. A login page answers 200 and fails. Android uses the same trick to spot portals.

Never run this on a tight timer.

- **Fixed 5 Second Ping**: 720 requests an hour from every open tab. Each one wakes the radio and costs battery and data. Ten thousand tabs send your server 2,000 empty requests a second.
- **Check on Suspicion**: No checks on a good day. Real calls do the watching for free and a check runs only when they start failing.

While offline the checks spread out so a phone in a pocket stays quiet. In production add a little jitter so every tab does not return at once.

![Gaps grow from 5 s to 60 s. The online event or tab focus skips the wait](../images/detecting-online-and-offline-state/backoff.png)

*Long gaps while nothing changes. Instant checks when something might have.*

Three moments beat the schedule. The `online` event means the link came back so it checks now and resets the gap. Tab focus means someone is looking. A real call that succeeds is the best hint of all and starts the way back.

---

## 5. Four States and One Store

The app needs one answer and that answer should not change on a whim. Four states are enough.

![Four states in a loop. The banner needs repeated failures to appear and more proof to clear](../images/detecting-online-and-offline-state/states.png)

*The banner appears only in offline and recovering.*

| Signal | From | To |
|---|---|---|
| Two failed calls in a row | online | checking |
| Good sign | checking | online |
| Two bad checks in a row | checking | offline |
| `offline` event | Any state | offline at once |
| Good sign | offline | recovering |
| Good sign | recovering | online |
| Any failure | recovering | offline |
| `online` event or tab focus | offline | Stays offline and checks now |

A good sign is a passed check or a real call that works. Offline here means the app cannot use its server. A `reason` field holds the cause as device or network or portal or server so the banner can tell the truth.

This table is hysteresis in plain words. Leaving online takes two failures and two bad checks. Coming back takes two good signs. Only the `offline` event skips the line because it is the one browser signal worth believing.

![A one strike banner flips four times while the store banner stays hidden](../images/detecting-online-and-offline-state/flicker.png)

*One failure is noise. A pattern is news.*

Every screen reads this through one hook.

![Three inputs feed one store and one hook passes it to the banner and buttons](../images/detecting-online-and-offline-state/wiring.png)

*Three inputs. One answer. Any number of readers.*

```js
const FIRST_VIEW = { state: "online", reason: null };
const listeners = new Set();
let view = FIRST_VIEW;

const rules = createRules({
  ping,
  schedule(seconds, run) {
    const id = setTimeout(() => {
      if (!document.hidden) run();
    }, seconds * 1000);
    return () => clearTimeout(id);
  },
  publish({ state, reason }) {
    view = { state, reason };
    listeners.forEach((listener) => listener());
  },
});

export const connectivity = {
  ...rules,
  read: () => view,
  subscribe(listener) {
    listeners.add(listener);
    return () => listeners.delete(listener);
  },
};

export const useConnectivity = () =>
  useSyncExternalStore(connectivity.subscribe, connectivity.read, () => FIRST_VIEW);

export function startConnectivity() {
  window.addEventListener("online", connectivity.linkUp);
  window.addEventListener("offline", connectivity.linkDown);
  document.addEventListener("visibilitychange", () => {
    if (!document.hidden && navigator.onLine) connectivity.tabFocus();
  });
  if (!navigator.onLine) connectivity.linkDown();
}
```

`createRules` is the table above in code and section 10 shows it in full. A hidden tab skips its checks and focus starts them again. The hook in **Custom Hooks for Shared Logic** passed on the browser's answer. This one passes on yours.

---

## 6. What the Screen Should Say

A dropped connection is normal on a phone so the screen stays calm. It says what happened and what still works.

```js
const OFFLINE_TEXT = {
  device: "You are offline. Today's list is still here.",
  network: "Cannot reach the server. Your WiFi looks connected.",
  portal: "This WiFi may need a login.",
  server: "Our server is having trouble. Your connection is fine.",
};

function ConnectionBanner() {
  const { state, reason } = useConnectivity();
  const [text, setText] = useState("");

  useEffect(() => {
    if (state === "offline") setText(OFFLINE_TEXT[reason]);
    if (state === "recovering") setText("Reconnecting");
    if (state !== "online") return;
    setText((old) => (old ? "Back online" : ""));
    const timer = setTimeout(() => setText(""), 4000);
    return () => clearTimeout(timer);
  }, [state, reason]);

  return <div aria-live="polite" className="banner">{text}</div>;
}
```

- **Keep the data.** Cached rows stay on screen with a label such as Updated 12 minutes ago.
- **Disable only what needs the server.** Reading never does. Put a short reason beside any greyed button.
- **Announce it.** A polite `aria-live` region waits for a pause in speech. Keep the element mounted and change only its text or screen readers stay silent.
- **Close the story.** Show Back online for a few seconds and refresh the data.

- **Do This**: A thin neutral banner above readable cached rows. One greyed button says why.
- **Not This**: A full screen modal over data the user could read. A red bar that flickers with each failed call. Every button disabled.

---

## 7. The Service Worker and Other Tabs

A service worker has no window and it sleeps between events. It can read `navigator.onLine` with the same blind spot. The spec also fires the two events on worker scopes but support is limited and nothing wakes a stopped worker for them. Inside the worker a failed `fetch` is the true signal.

```js
const networkFirst = async (request) => {
  try {
    return await fetch(request);
  } catch {
    const cached = await caches.match(request);
    if (!cached) return Response.error();
    const reply = new Response(cached.body, cached);
    reply.headers.set("X-From-Cache", "1");
    return reply;
  }
};

self.addEventListener("fetch", (event) => {
  const { pathname } = new URL(event.request.url);
  if (pathname === "/api/ping") return;
  if (pathname.startsWith("/api/")) event.respondWith(networkFirst(event.request));
});
```

Two details matter. A cached reply looks like a success to the page so the header tells the API layer that the real fetch failed. And `no-store` does not stop a worker so the ping route must skip it or a cached reply could fake a pass. **Background Sync** wakes the worker on its own and does not need this store.

Each tab keeps its own store. One tab can run the checks and post the result as **Cross Tab State Sync** showed.

---

## 8. A Real Story: The Green Dot at the Container Yard

Thoothukudi on the Gulf of Mannar is a busy container port in Tamil Nadu. A yard company there stores boxes for coir and garment exporters. About 40 checkers walk the rows with tablets on the yard WiFi and record seal numbers and damage.

The first version trusted `navigator.onLine` for its green dot. One morning road work cut the fibre to the yard. The access points stayed up so every tablet stayed green and every save spun until it failed. Operations head Xavier Fernando heard that the app was broken.

Frontend developer Jenifer Machado added a ping every 5 s and a red bar on the first failure. Steel stacks block WiFi so a checker lost a call or two in every row. The bar flipped about 30 times a shift and soon nobody read it. A modal hid the cached list of the day. About 1 tablet in 4 died before the shift ended.

Then the yard firewall joined in. Its certificate sat on every tablet and its WiFi login lapsed after 12 hours. It answered every call with a 200 login page. The ping checked only `res.ok` and stayed happy while the list screen crashed on `res.json()`.

> 💡 **Step by Step**
> 
> - Every API reply now reported to one store.
> - The timer went away and a 204 check ran only after two failed calls.
> - A banner replaced the red bar and appeared only after repeated failures.
> - The modal went away. The list stayed with an Updated label and only Release Gate Pass needed the server.
> - A reply that was not JSON now showed This WiFi may need a login.

![Five measures compared before and after the fix](../images/detecting-online-and-offline-state/story.png)

*Same WiFi and same steel stacks. An honest status.*

Checker Esakki Muthu started reading the banner again because it now appeared only when something was really wrong.

---

## 9. Testing the Bad Cases

The DevTools Offline switch covers only the simplest failure.

| Test | How | What Should Happen |
|---|---|---|
| Clean cut | DevTools Offline | Banner at once and cached rows stay |
| Very slow link | Custom throttling with 20 s latency | `navigator.onLine` stays true and calls time out into the banner |
| Dead server | A mock that returns 503 | Text blames the server and not the WiFi |
| Login page | A mock that returns 200 with HTML | Portal text and no crash |
| Flicker | Fail one call and pass the next | No banner at all |

```js
test.use({ serviceWorkers: "block" });

test("a login page does not crash the list", async ({ page }) => {
  await page.goto("/yard");
  await page.route("**/api/**", (route) =>
    route.fulfill({ status: 200, contentType: "text/html", body: "<h1>WiFi login</h1>" }),
  );
  const refresh = page.getByRole("button", { name: "Refresh" });
  await refresh.click();
  await refresh.click();
  await expect(page.getByText("This WiFi may need a login")).toBeVisible({ timeout: 10000 });
  await expect(page.getByRole("row").first()).toBeVisible();
});
```

---

## 10. Replay the Timeline in JavaScript

This demo feeds the same rules a scripted network on a simulated clock. You need Node.js 18 or newer and no packages.

```js
const FAILS_TO_CHECK = 2;
const BAD_CHECKS_TO_OFFLINE = 2;
const CHECK_GAP = 5;
const RECOVER_GAP = 3;
const BACKOFF = [5, 10, 20, 40, 60];

const createRules = ({ publish, ping, schedule }) => {
  let state = "online";
  let reason = null;
  let fails = 0;
  let badChecks = 0;
  let step = 0;
  let latest = 0;
  let cancelCheck = () => {};

  const move = (next, why) => {
    state = next;
    publish({ state, reason, why });
  };

  const setReason = (signal) => {
    if (signal === reason) return;
    reason = signal;
    if (state === "offline") publish({ state, reason, why: "the reason changed" });
  };

  const stopChecks = () => {
    cancelCheck();
    latest += 1;
  };

  const planCheck = (seconds) => {
    stopChecks();
    const mine = latest;
    cancelCheck = schedule(seconds, async () => {
      const signal = await ping();
      if (mine === latest) afterCheck(signal);
    });
  };

  const planBackoff = () => {
    planCheck(BACKOFF[Math.min(step, BACKOFF.length - 1)]);
    step += 1;
  };

  const goodSign = (why) => {
    fails = 0;
    if (state === "offline") {
      move("recovering", why);
      planCheck(RECOVER_GAP);
    } else if (state !== "online") {
      stopChecks();
      reason = null;
      move("online", why);
    }
  };

  const afterCheck = (signal) => {
    if (signal === "good") return goodSign("a health check passed");
    setReason(signal);
    if (state === "checking") {
      badChecks += 1;
      if (badChecks < BAD_CHECKS_TO_OFFLINE) return planCheck(CHECK_GAP);
      step = 0;
      move("offline", `${badChecks} bad checks in a row`);
    } else if (state === "recovering") {
      move("offline", "the second check failed");
    }
    planBackoff();
  };

  return {
    report(signal) {
      if (signal === "good") return goodSign("a real call worked");
      if (state === "recovering") {
        reason = signal;
        move("offline", "a real call failed");
        return planBackoff();
      }
      if (state === "offline" && reason !== "device") return setReason(signal);
      if (state !== "online") return;
      fails += 1;
      if (fails < FAILS_TO_CHECK) return;
      reason = signal;
      badChecks = 0;
      move("checking", `${fails} failed calls in a row`);
      planCheck(0);
    },
    linkDown() {
      stopChecks();
      reason = "device";
      if (state !== "offline") move("offline", "the offline event fired");
    },
    linkUp() {
      step = 0;
      if (state === "offline") planCheck(0);
    },
    tabFocus() {
      if (state !== "online") planCheck(0);
    },
  };
};

let now = 0;
let jobCount = 0;
const jobs = [];

const stamp = () => `${String(Math.floor(now / 60)).padStart(2, "0")}:${String(now % 60).padStart(2, "0")}`;
const say = (text) => console.log(`${stamp()}  ${text}`);

const at = (when, run) => {
  jobCount += 1;
  const job = { when, run, id: jobCount, live: true };
  jobs.push(job);
  jobs.sort((a, b) => a.when - b.when || a.id - b.id);
  return job;
};

const runTo = async (end) => {
  while (jobs.length && jobs[0].when < end) {
    const job = jobs.shift();
    now = job.when;
    if (job.live) await job.run();
  }
  now = end;
};

const world = { link: true, path: "good", calling: true };
const count = { checks: 0, flips: 0, oneStrikeFlips: 0, fixedPings: 0, fooled: 0 };
const STRAY_CALLS = new Set([45, 90, 120]);
const END = 900;

const send = (kind) => {
  if (!world.link || world.path === "dead") return { failed: true };
  if (world.path === "portal") return { status: 200, type: "text/html" };
  if (world.path === "busy") return { status: 503, type: "application/json" };
  return kind === "ping" ? { status: 204, type: "" } : { status: 200, type: "application/json" };
};

const readCall = (reply) => {
  if (reply.failed) return "network";
  if (reply.status >= 500) return "server";
  if (reply.status === 200 && !reply.type.includes("json")) return "portal";
  return "good";
};

const readPing = (reply) => {
  if (reply.failed) return "network";
  if (reply.status >= 500) return "server";
  return reply.status === 204 ? "good" : "portal";
};

let shownState = "online";
let banner = false;

const rules = createRules({
  publish({ state, reason, why }) {
    shownState = state;
    const bannerNow = state === "offline" || state === "recovering";
    if (bannerNow !== banner) count.flips += 1;
    banner = bannerNow;
    say(`STATE ${state} with reason ${reason} because ${why}`);
  },
  async ping() {
    count.checks += 1;
    const signal = readPing(send("ping"));
    say(`health check ${count.checks} says ${signal}`);
    return signal;
  },
  schedule(seconds, run) {
    const job = at(now + seconds, run);
    return () => {
      job.live = false;
    };
  },
});

let oneStrikeBanner = false;

const realCall = () => {
  if (world.calling) {
    const signal = STRAY_CALLS.has(now) ? "network" : readCall(send("call"));
    const bannerNow = signal !== "good";
    if (bannerNow !== oneStrikeBanner) count.oneStrikeFlips += 1;
    if (shownState === "online" && signal !== "good") say(`real call failed with ${signal}`);
    if (shownState === "online" && signal === "good" && oneStrikeBanner) say("real call worked so the count resets");
    oneStrikeBanner = bannerNow;
    rules.report(signal);
  }
  at(now + 15, realCall);
};

const fixedPing = () => {
  count.fixedPings += 1;
  if (send("ping").status === 200) count.fooled += 1;
  at(now + 5, fixedPing);
};

const part = (when, title, changes, event = () => {}) => at(when, () => {
  Object.assign(world, changes);
  console.log(`\n${title}`);
  say(`navigator.onLine is ${world.link}`);
  event();
});

part(0, "Part 1: Stray failures on a good day", {});
part(180, "Part 2: The link is up and the server returns 503", { path: "busy" });
part(300, "Part 3: The WiFi session ends and a login page answers 200", { path: "portal" });
part(390, "Part 4: The login is done and the server is back", { path: "good" });
part(480, "Part 5: A real outage drops the link", { link: false, calling: false }, rules.linkDown);
part(600, "Part 6: The link returns but the fibre is still cut", { link: true, path: "dead" }, rules.linkUp);
part(660, "Part 7: The user comes back to the tab", {}, rules.tabFocus);
part(700, "Part 8: The fibre is repaired and nobody touches the app", { path: "good" });

at(0, fixedPing);
at(0, realCall);

await runTo(END);

console.log("\nSummary for 15 minutes");
console.log(`banner flips with this store: ${count.flips}`);
console.log(`banner flips with a one strike rule: ${count.oneStrikeFlips}`);
console.log(`health checks sent: ${count.checks}`);
console.log(`fixed 5 second pings sent: ${count.fixedPings}`);
console.log(`fixed pings fooled by the login page: ${count.fooled}`);
```

Save it as connectivity_model.mjs and run `node connectivity_model.mjs` in a terminal.

```plaintext

Part 1: Stray failures on a good day
00:00  navigator.onLine is true
00:45  real call failed with network
01:00  real call worked so the count resets
01:30  real call failed with network
01:45  real call worked so the count resets
02:00  real call failed with network
02:15  real call worked so the count resets

Part 2: The link is up and the server returns 503
03:00  navigator.onLine is true
03:00  real call failed with server
03:15  real call failed with server
03:15  STATE checking with reason server because 2 failed calls in a row
03:15  health check 1 says server
03:20  health check 2 says server
03:20  STATE offline with reason server because 2 bad checks in a row
03:25  health check 3 says server
03:35  health check 4 says server
03:55  health check 5 says server
04:35  health check 6 says server

Part 3: The WiFi session ends and a login page answers 200
05:00  navigator.onLine is true
05:00  STATE offline with reason portal because the reason changed
05:35  health check 7 says portal

Part 4: The login is done and the server is back
06:30  navigator.onLine is true
06:30  STATE recovering with reason portal because a real call worked
06:33  health check 8 says good
06:33  STATE online with reason null because a health check passed

Part 5: A real outage drops the link
08:00  navigator.onLine is false
08:00  STATE offline with reason device because the offline event fired

Part 6: The link returns but the fibre is still cut
10:00  navigator.onLine is true
10:00  health check 9 says network
10:00  STATE offline with reason network because the reason changed
10:05  health check 10 says network
10:15  health check 11 says network
10:35  health check 12 says network

Part 7: The user comes back to the tab
11:00  navigator.onLine is true
11:00  health check 13 says network

Part 8: The fibre is repaired and nobody touches the app
11:40  navigator.onLine is true
12:00  health check 14 says good
12:00  STATE recovering with reason network because a health check passed
12:03  health check 15 says good
12:03  STATE online with reason null because a health check passed

Summary for 15 minutes
banner flips with this store: 4
banner flips with a one strike rule: 8
health checks sent: 15
fixed 5 second pings sent: 180
fixed pings fooled by the login page: 18
```

Here is what each part does.

1. **createRules.** The state table with its clock and ping passed in.
2. **send.** The scripted network.
3. **readCall and readPing.** The shape checks from sections 3 and 4.
4. **realCall and fixedPing.** Normal traffic and the timer it is compared with.

Part 1 loses three calls and stays online. In Part 2 the banner arrives 20 s after the first 503 while `navigator.onLine` keeps saying `true`. In Part 3 the reason turns to portal while 18 fixed pings call that login page healthy. Part 5 sends no checks because the device has no link. Part 6 proves the online event alone is not good news.

Over 15 minutes the store sends 15 checks against 180 fixed pings and flips the banner 4 times against 8.

Try setting FAILS_TO_CHECK to 1 and watch Part 1 send extra checks that the user never sees.

---

## 11. Common Mistakes

Each of these passes on a good office connection.

- Treating `navigator.onLine` as the truth.
- Refusing to send a request because the status says offline.
- Pinging on a fixed timer.
- Flipping state on one failed call.
- Counting your own aborts or a 404 as network failures.
- Checking only `res.ok` on a health check.
- Letting the service worker answer the ping.
- Blocking the whole app with a modal.

---

## 12. Interview Questions

These check that you can defend the design.

| Question | Short Answer |
|---|---|
| Why is `navigator.onLine` not enough? | It reports a device link. Portals and dead servers leave it true. |
| What is your best signal? | Real requests counted in the API layer. |
| When does a health check run? | After failures and on the online event and tab focus. |
| Why not ping every 5 s? | It burns battery and data and server capacity for little news. |
| How do you stop a flickering banner? | Ask for two bad signs to leave and two good signs to return. |
| A 200 arrives with HTML. What now? | Treat it as a portal and show a WiFi login hint. |
| What does the service worker add? | A failed fetch there is the true signal. Mark cached fallbacks and let the ping pass. |
| How does a screen reader hear the change? | A mounted polite live region whose text changes. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- `navigator.onLine` reports a link and not reachability.
- Real calls are the main signal and the API layer reports them.
- Health checks run on suspicion and back off while offline.
- Four states with two signs each way stop the flicker.
- A `reason` field keeps the banner honest.
- Keep cached data visible and block only what needs the server.
- Test a 503 and a 200 login page and not just DevTools Offline.

The next lesson **Queueing Actions While Offline** shows how to hold the user's writes safely until the way is clear.
