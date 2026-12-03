# State Hydration from the Server

*System Design For Frontend Engineers › State Management*

Source: https://algorithmxlr8.io/frontend-system-design/state-hydration-from-the-server

With server rendering the server does the hard work before the browser sees anything. It fetches the user and the list and the cart and turns them into HTML. Then the JavaScript bundle loads and the client store starts empty. The app asks for the same data again and the page can flash a logged out header while it waits. **State hydration** means sending the data the server used along with the HTML and loading it into the client store before the app renders its first frame.

![The server creates a store for the request and fetches data and renders HTML. Allowed state goes into a JSON script. The browser parses it first so the client store starts filled and the first render matches with no extra calls](../images/state-hydration-from-the-server/overview.png)

*The store in the browser starts where the server's store finished.*

This is not the same thing as DOM hydration from the earlier lessons. That attaches event handlers to server HTML. State hydration fills the store those handlers read from and the two must agree. This lesson covers how the data travels and how stores and query caches accept it. It explains what to leave out and why each request needs its own store on the server. It also covers dates and freshness. A school supplies store in Dharwad shows each mistake in turn.

---

## 1. Understanding State Hydration

These words come up whenever server data seeds a client store.

- **Initial state:** The data a store holds before any action runs. Redux calls it preloaded state.
- **Dehydrate:** Turning a store or a query cache into plain data that can be written into HTML.
- **Hydrate the store:** Reading that data in the browser and starting the store with it.
- **Bootstrap data:** Data the server writes into the HTML shell of a client rendered app so startup needs fewer requests.
- **Per request store:** A fresh store created on the server for each incoming request.
- **Fetched at:** The time the server fetched a piece of data. The client uses it to decide when that data is stale.

> 💡 **Think of It Like This**
> 
> Think about checking in at a hotel you booked online. At a good hotel the front desk has already printed your registration card from the booking. Your name and dates and room type are filled in. You check it and sign and reach the lift in two minutes.
> 
> At a careless hotel the clerk hands you a blank form and asks for everything you typed into the booking site last week. Worse is a card printed from a shared template that still shows the last guest's name. A good card also leaves out the rate the travel agent paid and the staff notes about the room. It shows the time it was printed so the clerk knows to recheck a booking changed after that.
> 
> **The booking system is the server and the printed card is the hydrated store. The blank form is an empty store that fetches everything again. The last guest's name is a store shared between requests. Leaving out the agent rate is the allowlist and the print time is the fetched at stamp.**

---

## 2. What Goes Wrong With an Empty Store

Picture the browser starting the app with nothing in its store while the server HTML is already on screen.

![With an empty client store the header flashes the Login button and the kit list drops to a skeleton. API calls repeat what the server did and the first render differs from the server HTML. With a hydrated store the name stays and the list stays with zero calls and a matching first render](../images/state-hydration-from-the-server/empty-vs-hydrated.png)

*The same page started two ways.*

- **Repeated requests.** Every call the server just made runs again from a slower phone on a slower network.
- **Flashes.** The header shows Login and the list drops to a skeleton until the data returns.
- **Mismatch.** The first client render differs from the server HTML. React reports a hydration error and renders that part again in the browser. The lesson on hydration mismatch covers this in depth.

So the client store must start with exactly the data the server rendered from. It has to be ready before the app calls `hydrateRoot`.

---

## 3. How the Data Travels

The usual path is a JSON script tag in the HTML. The browser does not run it. The app parses it before creating the store.

```js
app.get("/", async (req, res) => {
  const store = createAppStore();
  await store.dispatch(loadHome(req.user.id));
  const markup = renderToString(<Provider store={store}><App /></Provider>);
  const state = JSON.stringify(toClientState(store.getState())).replace(/</g, "\\u003c");
  res.send(`<!doctype html>
<div id="root">${markup}</div>
<script id="initial-state" type="application/json">${state}</script>
<script type="module" src="/app.js"></script>`);
});
```

In the browser the order of three lines is the whole trick. Parse first and then build the store and only then hydrate.

```js
const preloadedState = JSON.parse(document.getElementById("initial-state").textContent);
const store = configureStore({ reducer, preloadedState });
hydrateRoot(document.getElementById("root"), <Provider store={store}><App /></Provider>);
```

The escape on the server matters. The lesson on server side rendering showed how a closing script tag inside data can break out of the JSON. Escaping every less than sign closes that hole. Popular tools follow the same pattern.

| Tool | How Server Data Reaches the Client |
|---|---|
| Redux | State embedded in the page is passed as preloadedState to configureStore |
| TanStack Query | The dehydrate helper runs on the server and a HydrationBoundary takes that state in the browser |
| Next.js pages router | Props from getServerSideProps travel in a JSON script with the id __NEXT_DATA__ |
| Client rendered app | The server writes bootstrap data such as the user and feature flags into the HTML shell |

The last row matters even without server rendering. An app that fetches the user and then the flags and then the first list builds a waterfall of round trips. Writing the user and flags into the HTML shell removes the first two.

---

## 4. What to Send and What to Keep Back

Anyone can open view source and read everything in that script.

![Send visible fields and selling prices and the cart and fetch times for this user only. Keep tokens and session ids and cost prices and internal flags and hidden personal data and data for screens not yet open on the server](../images/state-hydration-from-the-server/send-keep.png)

*The embedded state is a public response. Build it from an allowlist.*

Write one function that builds the client state from the server store. Make it an allowlist so a field added to the server store later stays on the server unless someone adds it on purpose.

```js
const toClientState = (s) => ({
  parent: { firstName: s.parent.firstName },
  kit: {
    child: s.kit.child,
    className: s.kit.className,
    deliveryBy: s.kit.deliveryBy.toISOString(),
    items: s.kit.items.map(({ sku, name, price }) => ({ sku, name, price })),
  },
  cart: { count: s.cart.count },
  fetchedAt: s.fetchedAt,
});
```

- **Secrets and personal data.** Tokens and session ids and other users' data never go in. A phone number goes in only when the page displays it.
- **Size.** The data travels twice as the hydration lessons noted. Once as HTML and once as JSON. Send what the first screen renders and load the rest later.
- **Shape.** If the client store is normalized send the data normalized so no conversion runs at startup.

> **Golden Rule**
> 
> Treat the embedded state as a public API response. If you would not return a field from an endpoint do not write it into the page.

---

## 5. One Store per Request

On the server a store is not a singleton. One server process handles many requests at the same time.

![With one store for the server Imran's request overwrites Savita's name so her page says Hi Imran. When every request gets its own store each page shows its own parent](../images/state-hydration-from-the-server/per-request.png)

*A store created at module level is shared by every user.*

A store created once at the top of a module is shared by every request. While one request waits for its data another overwrites the user. The first page then renders with someone else's name. The bug rarely shows in development because only one person is testing. Create the store and the query client inside the request handler. The Redux and TanStack Query docs both give this advice.

---

## 6. Dates and Freshness After Hydration

Two details decide whether hydrated data behaves like data the client fetched itself.

- **Types That JSON Loses**: JSON turns a Date into a string and a Map or Set into an empty object. Undefined fields disappear and a BigInt makes stringify fail with an error. Keep store values plain or use a serializer such as superjson or devalue. Rebuild dates in one selector.
- **Freshness**: Send the time each slice was fetched. Give the client cache a stale time above zero so it does not refetch the moment it starts. The TanStack Query docs recommend this for server rendering. After that the usual focus and reconnect rules take over.

Client only state joins last. Preferences saved in storage the way the previous lesson showed are read after hydration. They never overwrite data the server owns.

---

## 7. A Real Story: The Kit Page That Greeted the Wrong Parent

Dharwad in north Karnataka has a large number of schools and colleges. A startup there sells complete book and stationery kits for every class of every school nearby. Parents log in and the home page shows their child's kit with a cart and a delivery date. Most orders arrive in the few weeks before schools reopen.

Founder Prasanna Kattimani moved the site to server rendering to make the first load faster on budget phones. The HTML arrived quickly but the client store still started empty. The header flashed Login and the kit list dropped to a skeleton for a second. Then the browser repeated the three calls the server had just made. A developer patched it by writing the whole server store into `window.__STATE__` and the flashes stopped. Two weeks later a parent posted a screenshot in a school WhatsApp group. View source showed the cost price of every item next to its selling price. Then on the busiest day of the rush a mother saw another child's name and kit on her home page for a few seconds.

Frontend developer Rekha Belagali took over the startup path.

> 💡 **Step by Step**
> 
> - She moved store creation inside the request handler so each request got its own store and query client.
> - She wrote a toClientState allowlist with the parent's first name and the child's class and the kit with selling prices and the cart count.
> - She embedded it in a JSON script with every less than sign escaped. The browser read it before the store was built.
> - A delivery date line had crashed on a string. She sent dates as ISO strings and rebuilt them in one selector.
> - She stamped each slice with its fetch time and set a sixty second stale time so nothing refetched at startup.
> - She dropped item details and other classes from the payload. Those loaded when a parent opened them.

![Before the fix the store started empty with three repeat calls and cost prices showed in view source. One store was shared by every request and dates arrived as strings. After it the store is hydrated with zero calls and an allowlist. Every request gets a new store and dates are rebuilt in one selector](../images/state-hydration-from-the-server/story.png)

*Four startup bugs and the fix for each.*

The home page made no API calls at startup and showed no flashes. The embedded state shrank to a few kilobytes and no parent saw another family's data again.

---

## 8. Hydrate a Store in JavaScript

This demo runs a pretend server and a pretend browser in one file. It starts the client with an empty store and with hydrated state. Then it compares what each page carries and follows a date through JSON. Last it serves two parents at once and checks freshness.

The code needs Node.js 18 or newer and uses no packages.

```js
const SERVER_NOW = Date.UTC(2026, 5, 2, 4, 30);
const STALE_MS = 60 * 1000;
const tick = async (n) => {
  for (let i = 0; i < n; i++) await Promise.resolve();
};

const details = "Supplier batch notes and packing rules and the full return policy text that only the product page shows. ".repeat(3);
const kitItems = (extra) =>
  [
    { sku: "NB-12", name: "Notebooks pack of 12", price: 540, costPrice: 402 },
    { sku: "GEO-1", name: "Geometry box", price: 180, costPrice: 121 },
    { sku: "ATL-4", name: "School atlas", price: 260, costPrice: 188 },
    ...extra,
  ].map((item) => ({ ...item, details }));

const db = {
  parents: {
    p1: { id: "p1", firstName: "Savita", phone: "90000 00001", address: "14 Station Road", resetToken: "rt_91f2c7" },
    p2: { id: "p2", firstName: "Imran", phone: "90000 00002", address: "3 Market Cross", resetToken: "rt_4be019" },
  },
  kits: {
    p1: { child: "Arnav", className: "Class 4", deliveryBy: new Date(Date.UTC(2026, 5, 12)), items: kitItems([{ sku: "CRY-24", name: "Crayons set of 24", price: 120, costPrice: 77 }]) },
    p2: { child: "Diya", className: "Class 7", deliveryBy: new Date(Date.UTC(2026, 5, 14)), items: kitItems([]) },
  },
  carts: { p1: { count: 2 }, p2: { count: 0 } },
};

let calls = 0;
const api = {
  async me(id) {
    calls++;
    await tick(2);
    return structuredClone(db.parents[id]);
  },
  async kit(id) {
    calls++;
    await tick(3);
    return structuredClone(db.kits[id]);
  },
  async cart(id) {
    calls++;
    await tick(1);
    return structuredClone(db.carts[id]);
  },
};

function createStore(preloaded) {
  let state = preloaded ?? { parent: null, kit: null, cart: null, fetchedAt: {} };
  return {
    getState: () => state,
    set: (patch) => (state = { ...state, ...patch }),
  };
}

async function loadInto(store, parentId, now) {
  const parent = await api.me(parentId);
  store.set({ parent });
  const [kit, cart] = await Promise.all([api.kit(parentId), api.cart(parentId)]);
  store.set({ kit, cart, fetchedAt: { kit: now, cart: now } });
}

const view = (s) => (s.parent ? `Hi ${s.parent.firstName} | ${s.kit.child} ${s.kit.className} | ${s.kit.items.length} items | cart ${s.cart.count}` : "Login | 0 items | cart 0");

const toClientState = (s) => ({
  parent: { firstName: s.parent.firstName },
  kit: {
    child: s.kit.child,
    className: s.kit.className,
    deliveryBy: s.kit.deliveryBy.toISOString(),
    items: s.kit.items.map(({ sku, name, price }) => ({ sku, name, price })),
  },
  cart: s.cart,
  fetchedAt: s.fetchedAt,
});

const safeJson = (value) => JSON.stringify(value).replace(/</g, "\\u003c");
const wholeStorePage = (body, s) => `<div id="root">${body}</div><script>window.__STATE__ = ${JSON.stringify(s)}</script>`;
const allowlistPage = (body, s) => `<div id="root">${body}</div><script id="state" type="application/json">${safeJson(toClientState(s))}</script>`;

async function serverRender(parentId, makePage, store = createStore()) {
  await loadInto(store, parentId, SERVER_NOW);
  const body = view(store.getState());
  return makePage(body, store.getState());
}

function readState(html) {
  const match = html.match(/<script id="state" type="application\/json">([\s\S]*?)<\/script>/);
  return match ? JSON.parse(match[1]) : undefined;
}

async function clientStart(html, hydrate) {
  const before = calls;
  const store = createStore(hydrate ? readState(html) : undefined);
  const firstPaint = view(store.getState());
  const matches = html.includes(`<div id="root">${firstPaint}</div>`);
  if (!store.getState().parent) await loadInto(store, "p1", SERVER_NOW + 3000);
  return { firstPaint, calls: calls - before, matches };
}

const yesNo = (b) => (b ? "yes" : "no ");

console.log("1. The browser starts the app after the server rendered it");
{
  const html = await serverRender("p1", allowlistPage);
  for (const hydrate of [false, true]) {
    const r = await clientStart(html, hydrate);
    const label = hydrate ? "hydrated store" : "empty store   ";
    console.log(`   ${label}  first paint "${r.firstPaint}"`);
    console.log(`                   API calls at start ${r.calls}  matches server HTML ${r.matches ? "yes" : "no"}`);
  }
}

console.log("\n2. What the page carries to the browser");
{
  for (const [label, makePage] of [["whole server store", wholeStorePage], ["allowlisted state ", allowlistPage]]) {
    const html = await serverRender("p1", makePage);
    const script = html.slice(html.indexOf("<script"));
    const has = (text) => yesNo(script.includes(text));
    console.log(`   ${label}  ${script.length.toLocaleString("en-IN").padStart(5)} characters  phone ${has("90000")}  cost prices ${has("costPrice")}  reset token ${has("rt_91f2c7").trim()}`);
  }
}

console.log("\n3. Dates after the trip through JSON");
{
  const state = readState(await serverRender("p1", allowlistPage));
  console.log(`   type of deliveryBy        ${typeof state.kit.deliveryBy}`);
  try {
    state.kit.deliveryBy.getTime();
  } catch (err) {
    console.log(`   calling a Date method     ${err.message}`);
  }
  const deliveryDate = (s) => new Date(s.kit.deliveryBy);
  console.log(`   one selector rebuilds it  Delivery by ${deliveryDate(state).toLocaleDateString("en-IN", { day: "numeric", month: "short", timeZone: "UTC" })}`);
}

console.log("\n4. Two parents open the home page at the same moment");
{
  const shared = createStore();
  const [a, b] = await Promise.all([serverRender("p1", (body) => body, shared), serverRender("p2", (body) => body, shared)]);
  console.log(`   one store for the server   Savita sees "${a.split(" | ").slice(0, 2).join(" | ")}"`);
  console.log(`                              Imran sees  "${b.split(" | ").slice(0, 2).join(" | ")}"`);
  const [c, d] = await Promise.all([serverRender("p1", (body) => body), serverRender("p2", (body) => body)]);
  console.log(`   one store per request      Savita sees "${c.split(" | ").slice(0, 2).join(" | ")}"`);
  console.log(`                              Imran sees  "${d.split(" | ").slice(0, 2).join(" | ")}"`);
}

console.log("\n5. Fresh enough to skip a refetch");
{
  const state = readState(await serverRender("p1", allowlistPage));
  for (const [label, now] of [["3 s after the server render ", SERVER_NOW + 3000], ["90 s later the tab regains focus", SERVER_NOW + 93000]]) {
    const age = Math.round((now - state.fetchedAt.kit) / 1000);
    console.log(`   ${label.padEnd(33)} kit age ${String(age).padStart(2)} s  stale after ${STALE_MS / 1000} s  refetch ${now - state.fetchedAt.kit > STALE_MS ? "yes" : "no"}`);
  }
}
```

Save the file as hydrate_store.mjs and run `node hydrate_store.mjs` in a terminal.

```plaintext
1. The browser starts the app after the server rendered it
   empty store     first paint "Login | 0 items | cart 0"
                   API calls at start 3  matches server HTML no
   hydrated store  first paint "Hi Savita | Arnav Class 4 | 4 items | cart 2"
                   API calls at start 0  matches server HTML yes

2. What the page carries to the browser
   whole server store  1,913 characters  phone yes  cost prices yes  reset token yes
   allowlisted state     469 characters  phone no   cost prices no   reset token no

3. Dates after the trip through JSON
   type of deliveryBy        string
   calling a Date method     state.kit.deliveryBy.getTime is not a function
   one selector rebuilds it  Delivery by 12 Jun

4. Two parents open the home page at the same moment
   one store for the server   Savita sees "Hi Imran | Diya Class 7"
                              Imran sees  "Hi Imran | Diya Class 7"
   one store per request      Savita sees "Hi Savita | Arnav Class 4"
                              Imran sees  "Hi Imran | Diya Class 7"

5. Fresh enough to skip a refetch
   3 s after the server render       kit age  3 s  stale after 60 s  refetch no
   90 s later the tab regains focus  kit age 93 s  stale after 60 s  refetch yes
```

Here is what each part of the code does.

1. **db and api.** Fake data with a call counter. Each call waits a few microtasks so requests can overlap.
2. **createStore and loadInto.** A tiny store and the loader that both sides share.
3. **toClientState and safeJson.** The allowlist and the escaped JSON.
4. **serverRender and clientStart.** Render on the server and then start in the browser with or without the embedded state.

The empty store painted Login and made three calls and did not match the server HTML. The hydrated store painted the same line as the server with zero calls. The whole store carried a phone number and cost prices and a reset token in about four times the characters. The date arrived as a string until one selector rebuilt it. With one shared store Savita's page greeted Imran. Last the kit stayed fresh at three seconds and was refetched at ninety three.

Try these changes yourself.

1. Add the phone number to toClientState and watch the phone column in part 2 turn to yes.
2. Set STALE_MS to zero and see the hydrated kit marked for refetch right away.
3. Swap the order of the two requests in part 4. Now Imran's page shows Savita's family.

---

## 9. Common Mistakes

These mistakes show up on the first day a team turns on server rendering.

- Rendering on the server and then starting the client store empty.
- Dumping the whole server store into the page.
- Embedding JSON without escaping less than signs.
- Creating one store or query client at module level on the server.
- Expecting Date and Map values to survive JSON.
- Leaving the stale time at zero so the client refetches everything at once.
- Letting saved preferences overwrite data the server owns.

---

## 10. Interview Questions

These questions check whether you can seed a client store safely.

| Question | Short Answer |
|---|---|
| What is state hydration? | Sending the data the server rendered with and starting the client store with it before the first render. |
| How is it different from DOM hydration? | DOM hydration attaches handlers to server HTML. State hydration fills the store those handlers read. |
| Where does the data usually travel? | In a JSON script tag in the HTML that the app parses first. |
| What should the embedded state contain? | An allowlist of what the first screen shows. No secrets or internal fields. |
| Why one store per request? | A shared server store mixes users when requests overlap. |
| How do you stop an instant refetch after hydration? | Send the fetch time and set a stale time above zero. |
| What happens to dates? | JSON makes them strings. Rebuild them in one place or use a serializer. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- An empty client store after server rendering causes repeat calls and flashes and mismatches.
- Embed the state as escaped JSON and parse it before creating the store.
- Build the embedded state from an allowlist because anyone can read it.
- Create a new store and query client for every request on the server.
- Rebuild dates and other types that JSON loses.
- Send fetch times and use a stale time so hydrated data counts as fresh.

The next lesson **Cross Tab State Sync** shows how several open tabs of the same app keep their stores in agreement.
