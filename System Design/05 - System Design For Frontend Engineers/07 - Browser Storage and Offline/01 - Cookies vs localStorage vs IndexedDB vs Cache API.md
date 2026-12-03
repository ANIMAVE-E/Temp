# Cookies vs localStorage vs IndexedDB vs Cache API

*System Design For Frontend Engineers › Browser Storage and Offline*

Source: https://algorithmxlr8.io/frontend-system-design/cookies-vs-localstorage-vs-indexeddb-vs-cache-api

Every real web app keeps something on the device. A login session and a dark theme and a half written form and a catalogue for the hours when the signal drops. Browsers offer several places to put these things and from a distance they look alike. They are not. One travels to the server on every request. One stops the main thread while it works. One holds gigabytes and one stores whole HTTP responses. **Choosing a browser store** means matching each piece of data to the place built for it.

![Cookies are tiny strings that travel with each request. localStorage holds small strings. IndexedDB holds large records and the Cache API keeps HTTP responses](../images/cookies-vs-localstorage-vs-indexeddb-vs-cache-api/overview.png)

*Four stores and four very different jobs.*

This lesson compares the stores side by side and gives you four questions for choosing. It maps real data to the right store and covers what every store shares and how one app combines them. A silver jewellery maker in Cuttack shows the cost of choosing by habit and a demo sorts an app's data. Later lessons go deep on each store. This one is the map.

---

## 1. Understanding Browser Storage

These names come up through this whole module.

- **Origin:** The scheme and host and port of a site. Most storage belongs to one origin.
- **Cookie:** A small named string that the browser attaches to matching requests.
- **localStorage:** String keys and values shared by all tabs of an origin and kept until cleared.
- **sessionStorage:** The same API kept per tab and gone when that tab closes.
- **IndexedDB:** An async database in the browser for objects and blobs with indexes for lookups.
- **Cache API:** An async store of Request and Response pairs. Service workers use it to answer requests offline.
- **Quota and eviction:** How much one origin may keep on the device and the browser removing data when space runs low.

> 💡 **Think of It Like This**
> 
> Think about a family on a long overnight train journey. The ticket stays in a shirt pocket because the TTE asks for it on every round. It is small and it goes wherever you go.
> 
> A small pouch by the window holds glasses and a charger. It is quick to reach and it holds very little. The newspaper on your seat is yours only until you get off.
> 
> The big trunk chained under the berth holds a lot in labelled bags and takes a moment to pull out. The tiffin carrier from home holds ready food so nobody needs to call the pantry car.
> 
> **The ticket is a cookie. The pouch is localStorage and the newspaper is sessionStorage. IndexedDB is the trunk. The tiffin is the Cache API because it serves a saved answer without asking the kitchen.**

---

## 2. The Stores Side by Side

Here is every store on one page. Sizes are typical values and browsers differ.

| Property | Cookies | localStorage | sessionStorage | IndexedDB | Cache API |
|---|---|---|---|---|---|
| Size | About 4 KB each | About 5 MB per origin | About 5 MB per origin | A large share of the disk | Same pool as IndexedDB |
| Calls | Sync | Sync | Sync | Async | Async |
| Web workers | No | No | No | Yes | Yes |
| Service workers | Only through the Cookie Store API | No | No | Yes | Yes |
| Sent to the server | Yes and automatically | No | No | No | No |
| Data types | Strings | Strings | Strings | Objects and dates and blobs | Request and Response pairs |
| Lifetime | One session or a set expiry | Until cleared | Until the tab closes | Until cleared or evicted | Until cleared or evicted |
| JavaScript can read it | Yes unless HttpOnly | Yes | Yes | Yes | Yes |

Two more places finish the list. The **Origin Private File System** gives a site private files for very large data. **In memory** means plain variables and state stores. They are the fastest of all and vanish on reload.

Three rows in that table drive most decisions.

- **Sent to the server:** Only cookies have a network cost. Each byte rides on every matching request and that includes image requests.
- **Sync or async:** localStorage stops the main thread until the call ends. A few short strings cost nothing. A 4 MB string makes a cheap phone stutter.
- **Workers:** A service worker cannot touch localStorage. Whatever an offline handler must read belongs in IndexedDB or the Cache API.

![Cookies ride on page and API and photo requests to the server. Other stores reach it only through your code](../images/cookies-vs-localstorage-vs-indexeddb-vs-cache-api/wire.png)

*Cookies leave the device by themselves. Everything else needs your code.*

---

## 3. Four Questions That Decide

Ask these in order and stop at the first yes.

![Four questions in order lead to a cookie or localStorage or the Cache API or IndexedDB. Anything else stays in memory](../images/cookies-vs-localstorage-vs-indexeddb-vs-cache-api/decide.png)

*Four questions cover nearly every piece of data in an app.*

The HTTP question comes before the size question on purpose. A 3 MB photo is large and it still belongs in the Cache API because it is already a response. The last branch matters too. Data that need not outlive the page needs no store at all.

> **Golden Rule**
> 
> Choose a store by how the data is used. Ask who reads it and how big it gets and how long it must last.

---

## 4. Real Data and the Right Store

Run real data through those questions and a pattern appears.

| Data | Store | Why |
|---|---|---|
| Session token | HttpOnly cookie | The server reads it on each call and scripts should never see it |
| Theme | localStorage | Tiny and needed by every tab |
| Draft form | sessionStorage for one tab. IndexedDB when long or with attachments | Short drafts are small strings and files are not |
| Product catalogue | IndexedDB | Thousands of records that you filter and update one by one |
| Offline images | Cache API | They are responses that a service worker can replay |
| Feature flags | localStorage with a short age | Small and refreshed often |
| API responses | Cache API. IndexedDB when you search inside them | Replay needs a response and queries need records |

Server rendering changes two rows. If the server must send dark HTML or a flagged layout in the first response it has to know the value. Then a tiny cookie is the right store. Flags are hints for the screen and never a permission check because users can edit them.

---

## 5. What Every Store Has in Common

The stores differ in shape and share the same weaknesses.

- **Same origin rules:** `https://shop.example.in` cannot read what `https://example.in` saved. Cookies are looser and can span subdomains.
- **Users can clear them:** One tap in settings wipes everything and DevTools lets anyone edit values.
- **Private windows behave differently:** They start empty and forget everything on close. Quotas can be smaller and service workers may be off.
- **Safari's 7 day rule:** Safari can remove script written data such as localStorage and IndexedDB after 7 days of browser use with no visit to your site. Server set cookies are outside this rule and home screen web apps keep their own count.
- **No store is safe from XSS:** An injected script runs as your page and reads all of them. Only an HttpOnly cookie hides a value from JavaScript.

That last point is the classic interview trade off.

- **Token in localStorage**: Injected script reads the token and sends it away. The attacker uses it from another machine until it expires.
- **Token in an HttpOnly Cookie**: Injected script cannot read it. It can still send requests from the open page so stopping XSS remains the real fix.

Cookies add a risk of forged requests which **CSRF and SameSite Cookies** covers.

> **Golden Rule**
> 
> Treat every browser store as a cache that can vanish. Work the user cannot afford to lose must reach the server.

---

## 6. How One App Combines Them

Real apps use several stores and each one has a small clear job.

![A cookie holds the session and localStorage holds theme and flags. IndexedDB holds products and the Cache API keeps photos. Each store has a plan for failure](../images/cookies-vs-localstorage-vs-indexeddb-vs-cache-api/combine.png)

*One job for each store and one plan for each failure.*

Picture a normal start. The theme comes from localStorage before the first paint. The cookie joins API calls with no code at all. Saved products from IndexedDB show at once and a background fetch refreshes them. The service worker answers photo requests from the Cache API.

Logout is the step teams forget. One function must clear user records from IndexedDB and personal replies from the Cache API and user keys from localStorage. The server ends the cookie.

---

## 7. When a Store Is Full, Blocked or Missing

Storage calls fail more often than people expect and in different ways.

| Failure | What You See | Where It Happens |
|---|---|---|
| Full | setItem throws QuotaExceededError. IndexedDB and Cache writes reject | Low disk or a store that grew too big |
| Cookie too big | Nothing. The browser drops it with no error | Any cookie above about 4 KB |
| Blocked | Just reading window.localStorage can throw a SecurityError | User blocked site data or a sandboxed iframe |
| Missing | undefined or null | Server rendering and some Android WebViews. Plain HTTP pages have no caches object |

So feature code should never call a store directly. Put a small wrapper in between that catches every failure and keeps the app alive.

![If the wrapper cannot reach the store or the write fails the value stays in memory and the failure is reported](../images/cookies-vs-localstorage-vs-indexeddb-vs-cache-api/fallback.png)

*A failed save should never cost the page.*

Fall back by feature. A lost theme means defaults. Missing IndexedDB means fetching on each visit. If offline mode cannot run then turn it off and tell the user. `navigator.storage.estimate()` shows roughly how much room is left and **Storage Quotas and Eviction** explains the rest.

---

## 8. A Real Story: The Cookies That Stopped the Silver Catalogue

Cuttack in Odisha is famous for silver filigree, jewellery woven from wire as thin as thread. A maker there sells to about 600 jewellers through a web ordering app. Its agents carry tablets through market lanes where the signal fades between shops.

Over three years each developer had stored things wherever felt quick. The session token sat in localStorage. Cookies held the cart and recent designs because one page rendered them on the server. A single 4.6 MB localStorage string held all 6,000 designs.

Founder Manas Routray first heard from his busiest agent Biswajit Swain. After a long day every page failed while newer agents were fine. His cookies had passed 8 KB and the proxy answered 431 to each request. Those cookies also rode on every photo request so a page of 32 requests sent 266 KB up a weak link before anything came back.

Then the new festive collection pushed the catalogue past the localStorage limit. The save threw an error that nobody caught and the app stopped opening. An audit found that a chat widget could read the token. An agent on an iPad came back from two weeks of leave and found his saved catalogue gone.

Frontend developer Ipsita Senapati ran every stored item through the four questions.

> 💡 **Step by Step**
> 
> - The session moved to an HttpOnly cookie. Only that and a language cookie stayed.
> - The cart and recent designs moved to IndexedDB and carts synced to the server when a signal returned.
> - The catalogue became one IndexedDB record per design so a new design wrote one record instead of 4.6 MB.
> - A service worker kept viewed photos in the Cache API so they opened with no signal.
> - Theme and flags stayed in localStorage behind a safe wrapper.
> - Agents added the app to their home screens and the app refetched anything missing at start.

![Each item moved to a better store and the cookie header fell from 8,521 bytes to 245 bytes](../images/cookies-vs-localstorage-vs-indexeddb-vs-cache-api/story.png)

*Each item moved to the store that fits it.*

Those 431 errors stopped the same day and viewed designs opened even in lanes with no signal.

---

## 9. Sort an App's Data in JavaScript

This demo models each store with its limit and runs real app data through a chooser. Then it counts what each request carries and breaks localStorage in three ways. You need Node.js 18 or newer and no packages.

```js
const KB = 1024;
const MB = 1024 * KB;
const COOKIE_LIMIT = 4 * KB;
const PROXY_HEADER_LIMIT = 8 * KB;
const SMALL = 4 * KB;
const REQUESTS_PER_PAGE = 32;

const size = (bytes) => {
  if (bytes >= MB) return `${(bytes / MB).toFixed(1)} MB`;
  if (bytes >= KB) return `${(bytes / KB).toFixed(1)} KB`;
  return `${bytes} B`;
};

const fail = (name) => Object.assign(new Error(name), { name });

function createStore(name, { maxItem = Infinity, maxTotal = Infinity, onEveryRequest = false } = {}) {
  const items = new Map();
  const used = () => [...items.values()].reduce((sum, bytes) => sum + bytes, 0);
  return {
    name,
    onEveryRequest,
    items,
    put(key, bytes) {
      if (key.length + bytes > maxItem) return false;
      if (used() + bytes > maxTotal) throw fail("QuotaExceededError");
      items.set(key, bytes);
      return true;
    },
  };
}

const createStores = () => ({
  cookie: createStore("cookie", { maxItem: COOKIE_LIMIT, onEveryRequest: true }),
  localStorage: createStore("localStorage", { maxTotal: 5 * MB }),
  sessionStorage: createStore("sessionStorage", { maxTotal: 5 * MB }),
  indexedDB: createStore("IndexedDB", { maxTotal: 800 * MB }),
  cacheAPI: createStore("Cache API", { maxTotal: 800 * MB }),
  memory: createStore("memory"),
});

const appData = [
  { key: "session", label: "Session token", bytes: 220, serverNeedsIt: true, secret: true },
  { key: "lang", label: "Language", bytes: 2, serverNeedsIt: true },
  { key: "theme", label: "Theme", bytes: 5, preference: true },
  { key: "flags", label: "Feature flags", bytes: 300, preference: true },
  { key: "filters", label: "Filters in this tab", bytes: 180, preference: true, oneTab: true },
  { key: "cart", label: "Draft order", bytes: 3900, records: true },
  { key: "recent", label: "Recent designs", bytes: 3800, records: true },
  { key: "dialog", label: "Open dialog", bytes: 40 },
  { key: "catalogue", label: "Design catalogue", bytes: Math.round(4.6 * MB), records: true },
  { key: "prices", label: "Price list reply", bytes: 90 * KB, httpResponse: true },
  { key: "photos", label: "Design photos", bytes: 180 * MB, httpResponse: true },
];

function choose(item) {
  if (item.serverNeedsIt) return { store: "cookie", why: item.secret ? "server needs it and scripts must not read it" : "server needs it to build the page" };
  if (item.preference && item.bytes <= SMALL) return item.oneTab ? { store: "sessionStorage", why: "small and belongs to one tab" } : { store: "localStorage", why: "small preference for every tab" };
  if (item.httpResponse) return { store: "cacheAPI", why: "already an HTTP response" };
  if (item.records || item.bytes > SMALL) return { store: "indexedDB", why: "structured records or large data" };
  return { store: "memory", why: "no need to outlive this page" };
}

function cookieHeaderBytes(stores) {
  const riding = Object.values(stores).filter((store) => store.onEveryRequest).flatMap((store) => [...store.items]);
  if (!riding.length) return 0;
  const pairs = riding.map(([key, bytes]) => key.length + 1 + bytes);
  return "Cookie: ".length + pairs.reduce((sum, n) => sum + n, 0) + 2 * (pairs.length - 1);
}

function proxyAnswer(headerBytes) {
  return headerBytes > PROXY_HEADER_LIMIT ? "431 Request Header Fields Too Large" : "200 OK";
}

function reportRequests(stores) {
  const header = cookieHeaderBytes(stores);
  console.log(`  ${"Kept in cookies".padEnd(36)}${[...stores.cookie.items.keys()].join(" ")}`);
  console.log(`  ${"Cookie header on each request".padEnd(36)}${header.toLocaleString("en-IN")} bytes`);
  console.log(`  ${`Sent up for a page of ${REQUESTS_PER_PAGE} requests`.padEnd(36)}${size(header * REQUESTS_PER_PAGE)}`);
  console.log(`  ${"Proxy answers".padEnd(36)}${proxyAnswer(header)}`);
}

console.log("Part 1: where each piece of data goes");
const chosen = createStores();
for (const item of appData) {
  const { store, why } = choose(item);
  chosen[store].put(item.key, item.bytes);
  console.log(`  ${item.label.padEnd(20)} ${size(item.bytes).padStart(8)}  ${chosen[store].name.padEnd(15)} ${why}`);
}

console.log("\nPart 2: everything in cookies");
const naive = createStores();
const dropped = appData.filter((item) => !naive.cookie.put(item.key, item.bytes));
reportRequests(naive);
console.log(`  ${"Dropped with no error".padEnd(36)}${dropped.map((item) => item.key).join(" ")}`);

console.log("\nPart 3: chosen stores");
reportRequests(chosen);

function safeStorage(getStorage, report) {
  const memory = new Map();
  let storage = null;
  try {
    storage = getStorage() ?? null;
    if (!storage) report("missing");
  } catch (err) {
    report(err.name);
  }
  return {
    set(key, value) {
      memory.set(key, value);
      try {
        storage?.setItem(key, value);
      } catch (err) {
        report(err.name);
      }
    },
    get(key) {
      if (memory.has(key)) return memory.get(key);
      try {
        return storage?.getItem(key) ?? null;
      } catch {
        return null;
      }
    },
  };
}

function fakeLocalStorage(alreadyUsed) {
  const store = createStore("localStorage", { maxTotal: 5 * MB });
  const text = new Map();
  store.put("catalogue", alreadyUsed);
  return {
    setItem(key, value) {
      store.put(key, value.length);
      text.set(key, value);
    },
    getItem: (key) => text.get(key) ?? null,
  };
}

console.log("\nPart 4: a store that fails");
const cases = [
  ["healthy", () => fakeLocalStorage(0)],
  ["full", () => fakeLocalStorage(5 * MB)],
  ["blocked", () => { throw fail("SecurityError"); }],
  ["missing", () => undefined],
];
for (const [label, getStorage] of cases) {
  const problems = [];
  const prefs = safeStorage(getStorage, (problem) => problems.push(problem));
  prefs.set("theme", "dark");
  console.log(`  ${label.padEnd(8)} theme reads ${prefs.get("theme")}  reported: ${problems.join(" ") || "nothing"}`);
}
```

Save it as storage_chooser.mjs and run `node storage_chooser.mjs` in a terminal.

```plaintext
Part 1: where each piece of data goes
  Session token           220 B  cookie          server needs it and scripts must not read it
  Language                  2 B  cookie          server needs it to build the page
  Theme                     5 B  localStorage    small preference for every tab
  Feature flags           300 B  localStorage    small preference for every tab
  Filters in this tab     180 B  sessionStorage  small and belongs to one tab
  Draft order            3.8 KB  IndexedDB       structured records or large data
  Recent designs         3.7 KB  IndexedDB       structured records or large data
  Open dialog              40 B  memory          no need to outlive this page
  Design catalogue       4.6 MB  IndexedDB       structured records or large data
  Price list reply      90.0 KB  Cache API       already an HTTP response
  Design photos        180.0 MB  Cache API       already an HTTP response

Part 2: everything in cookies
  Kept in cookies                     session lang theme flags filters cart recent dialog
  Cookie header on each request       8,521 bytes
  Sent up for a page of 32 requests   266.3 KB
  Proxy answers                       431 Request Header Fields Too Large
  Dropped with no error               catalogue prices photos

Part 3: chosen stores
  Kept in cookies                     session lang
  Cookie header on each request       245 bytes
  Sent up for a page of 32 requests   7.7 KB
  Proxy answers                       200 OK

Part 4: a store that fails
  healthy  theme reads dark  reported: nothing
  full     theme reads dark  reported: QuotaExceededError
  blocked  theme reads dark  reported: SecurityError
  missing  theme reads dark  reported: missing
```

Here is what each part of the code does.

1. **createStore.** A fake store with limits. An oversized cookie returns false and a full store raises an error.
2. **choose.** The four questions from the flowchart as code.
3. **cookieHeaderBytes and proxyAnswer.** Count the real header and refuse anything above 8 KB.
4. **safeStorage.** The wrapper from section 7. It keeps a memory copy and reports each failure.

Part 1 sends only two of eleven items to cookies. In Part 2 three items vanish with no error and the 8,521 byte header gets refused. Part 3 sends 7.7 KB per page instead of 266.3 KB. In Part 4 the theme reads dark all four times because the page keeps working from memory.

These counts are raw bytes. HTTP/2 compresses repeated headers on a connection but servers still check the full size.

Try raising the draft order to 5,000 bytes and watch it disappear from the jar with no error.

---

## 10. Common Mistakes

Each of these starts as a quick shortcut.

- Putting data in a cookie that the server never reads.
- Keeping tokens in localStorage because a tutorial did.
- Parsing a huge JSON string from localStorage at start.
- Saving images as base64 strings instead of blobs or responses.
- Calling storage with no guard around it.
- Leaving personal data in IndexedDB and the Cache API after logout.

---

## 11. Interview Questions

These questions check whether you can defend a storage choice.

| Question | Short Answer |
|---|---|
| Which store reaches the server by itself? | Only cookies. The rest stay on the device unless your code sends them. |
| Why not keep a token in localStorage? | Any script on the page can read it. An HttpOnly cookie hides it from JavaScript. |
| Does an HttpOnly cookie stop XSS? | No. It hides the value but injected script can still send requests. |
| Can a service worker read localStorage? | No. Use IndexedDB or the Cache API for data it needs. |
| Cache API or IndexedDB for images? | Cache API for responses a service worker replays. IndexedDB for blobs tied to records. |
| What if a store is full or blocked? | Wrap every call and fall back to memory and defaults. |
| Is browser storage permanent? | No. Users and Safari and low disk can all clear it so sync what matters. |

---

## 12. Quick Revision

Here is the whole lesson in a few lines.

- Cookies are for the server and every byte travels with each request.
- localStorage and sessionStorage hold small strings and block the main thread.
- IndexedDB holds records and blobs. The Cache API holds HTTP responses.
- Ask four questions in order and stop at the first yes.
- Every store can vanish and only HttpOnly hides a value from scripts.
- Wrap storage calls and fall back so a failed store never breaks the page.

The next lesson **Cookies in Depth** opens the first store and shows what decides where a cookie goes and who can read it.
