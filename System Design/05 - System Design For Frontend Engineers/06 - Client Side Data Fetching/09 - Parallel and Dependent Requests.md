# Parallel and Dependent Requests

*System Design For Frontend Engineers › Client Side Data Fetching*

Source: https://algorithmxlr8.io/frontend-system-design/parallel-and-dependent-requests

A phone page in a shopping app needs the phone and the shop selling it and similar phones and an EMI offer and a delivery date. Some of these requests need nothing from each other and can go out together. Others need a value from an earlier answer. You cannot ask for the seller until the listing says who the seller is. Getting this split right decides whether the buyer sees the phone in 400 ms or a blank page for over two seconds.

![The listing and the buyer profile start at once. Seller details and similar phones and EMI wait for the listing. Delivery waits for the seller and the profile](../images/parallel-and-dependent-requests/overview.png)

*Two requests start at once. Four wait for an answer.*

This lesson covers the dependency graph of a screen and the four promise combinators and what one failed call should cost. Then come dependent queries in TanStack Query and SWR and starting requests in the route loader and limiting how many run at once. A refurbished phone store from Jhansi runs through it.

---

## 1. Understanding Parallel and Dependent Requests

These words come up whenever a screen loads data from more than one place.

- **Independent request:** Needs nothing from any other answer. It can start the moment the screen opens.
- **Dependent request:** Needs a value from an earlier answer such as the seller id inside the listing.
- **Sequential requests:** Each one starts after the previous one ends so the waits add up.
- **Parallel requests:** Several in flight together so the screen waits only for the slowest.
- **Dependency graph:** A sketch of which request needs which answer.
- **Fan out:** One answer that leads to many requests such as one per saved phone.
- **Concurrency limit:** The most requests allowed in flight at once.

> 💡 **Think of It Like This**
> 
> Think about admission day at an engineering college. A student arrives with her father and brother to find counters for fees and the hostel and the bus pass and the library card.
> 
> The family splits up. Her father joins the fee queue while her brother takes the bus pass queue. The hostel counter wants the fee receipt so that queue waits for the father. If the library counter shuts for lunch the admission still goes through.
> 
> **Each counter is a request. Two queues at once are parallel requests. The hostel waiting for the fee receipt is a dependent request. Finishing without the library card is allSettled. Having only three people is a concurrency limit. One person walking from counter to counter is a screen that awaits every request in a row.**

---

## 2. Which Requests Can Run Together

Before writing fetch code list every request on the screen and what it needs.

| Request | Needs | Starts |
|---|---|---|
| Phone listing | Only the id in the URL | At once |
| Buyer profile | Only the session cookie | At once |
| Seller details | The seller id | After the listing |
| Similar phones | The model id | After the listing |
| EMI offer | The price | After the listing |
| Delivery date | Both pincodes | After the seller and the profile |

Only the first two rows can start when the page opens. Everything else starts the moment its own input lands. The usual bug is an `await` that waits for something the next line does not need.

```js
const me = await api.me();
const listing = await api.listing(id);
const seller = await api.seller(listing.sellerId);
const similar = await api.similar(listing.modelId);
const emi = await api.emi(listing.price);
const delivery = await api.delivery(seller.pincode, me.pincode);
```

Each line waits for the one above it. The listing waits for a profile it never uses. Start each promise early and await it only where its value is needed.

```js
const me = api.me();
const listing = api.listing(id);

const seller = listing.then((l) => api.seller(l.sellerId));
const similar = listing.then((l) => api.similar(l.modelId));
const emi = listing.then((l) => api.emi(l.price));
const delivery = Promise.all([seller, me]).then(([s, m]) => api.delivery(s.pincode, m.pincode));
```

Now the listing and the profile go out at zero and the rest go out the instant their inputs land. A middle path runs one `Promise.all` per level. It beats one by one but each wave still waits for its slowest member.

> **Golden Rule**
> 
> Await a value only on the line that needs it. Every extra await makes the next request wait for an answer it does not use.

---

## 3. Four Ways to Wait for Many Promises

JavaScript has four ways to wait on a group of promises. They differ in when they settle and what one failure does.

| Method | Settles When | If One Fails | Good Client Use |
|---|---|---|---|
| Promise.all | All fulfil or the first one rejects | Rejects at once and the others keep running | Data the screen cannot draw without |
| Promise.allSettled | Every promise has settled | Never rejects and marks each result | Independent sections |
| Promise.race | The first one settles either way | A fast failure wins | A time limit on a slow optional call |
| Promise.any | The first one fulfils | Rejects with AggregateError only if all fail | Two sources for the same data |

Each `allSettled` entry carries a status and then a value or a reason. The screen turns each entry into its own section.

```js
const [seller, similar, emi] = await Promise.allSettled([sellerP, similarP, emiP]);

const emiText = emi.status === "fulfilled"
  ? `₹${emi.value.monthly} a month for ${emi.value.months} months`
  : "EMI offers are not available right now";
```

Race and any behave very differently when the first answer is a failure.

```js
const timeLimit = (ms, value) => new Promise((resolve) => setTimeout(resolve, ms, value));

const deliveryText = await Promise.race([
  api.delivery(from, to).then((d) => `Delivery by ${d.by}`, () => "Delivery in 2 to 4 days"),
  timeLimit(300, "Delivery in 2 to 4 days"),
]);

const specSheet = await Promise.any([
  getJson("https://cdn-a.example.com/specs/m31.json"),
  getJson("https://cdn-b.example.com/specs/m31.json"),
]);
```

The race shows a default when the estimate is slow and the call carries its own fallback because a fast failure would also win. A slow request keeps running after the race and cancelling it belongs to the lesson on deduplication and cancellation. Here `any` takes the first mirror that works.

---

## 4. When One Parallel Call Fails

A screen built on one `Promise.all` is only as reliable as its weakest call.

![With Promise.all the EMI failure rejects the group and the page says Could not load. With allSettled two sections draw and the EMI box shows a note](../images/parallel-and-dependent-requests/settle.png)

*One failure should cost one section and not the page.*

A 503 from the EMI partner rejects the whole group and the page shows one big error. The other requests do not stop either. They finish and their answers are thrown away. The fix starts with sorting data into two kinds.

- **Required Data**: The screen means nothing without it. On a phone page that is the listing and its failure is a page error.
- **Optional Data**: Useful but not why the buyer came. EMI and the delivery date each fail alone with a note in their own box.

In plain JavaScript await the required data and pass the rest through `allSettled`. In React give each section its own query so it draws as soon as its result lands. The lesson on loading and error states covered what a failed section draws.

> **Golden Rule**
> 
> Decide which data is required before you pick a combinator. Required data may fail the page. Optional data should only ever fail its own section.

---

## 5. Dependent Queries in TanStack Query and SWR

In React data libraries a dependent query stays switched off until its input exists.

```js
function PhonePage({ id }) {
  const listing = useQuery({ queryKey: ["listing", id], queryFn: () => api.listing(id) });
  const me = useQuery({ queryKey: ["me"], queryFn: api.me });

  const sellerId = listing.data?.sellerId;
  const seller = useQuery({
    queryKey: ["seller", sellerId],
    queryFn: () => api.seller(sellerId),
    enabled: Boolean(sellerId),
  });

  const from = seller.data?.pincode;
  const to = me.data?.pincode;
  const delivery = useQuery({
    queryKey: ["delivery", from, to],
    queryFn: () => api.delivery(from, to),
    enabled: Boolean(from && to),
  });

  return <PhoneLayout listing={listing} seller={seller} delivery={delivery} />;
}
```

The seller query waits with `enabled` off and starts once the listing lands. Its id sits in the query key so each seller gets its own cache entry. TanStack Query v5 also accepts `skipToken` in place of `queryFn` for cleaner TypeScript types.

Watch one trap. A disabled query keeps `isPending` on. If the listing fails the seller query never starts and a section that checks only `isPending` shows a skeleton forever. Check the parent's error as well.

SWR uses the key instead. A `null` key or a key function that throws means do not fetch yet.

```js
const { data: listing } = useSWR(`/api/listings/${id}`, fetcher);
const { data: seller } = useSWR(listing ? `/api/sellers/${listing.sellerId}` : null, fetcher);
const { data: similar } = useSWR(() => `/api/similar?model=${listing.modelId}`, fetcher);
```

For a fan out such as one query per saved phone TanStack Query offers `useQueries`.

---

## 6. Start Requests Before the Component Renders

Where a request starts matters as much as what it waits on.

![With fetch on render the request starts after the code downloads and the component renders. With a loader the tap starts it while the code downloads](../images/parallel-and-dependent-requests/early.png)

*Start the request on the tap and not after the render.*

A query inside a component starts only after the route code downloads and the component renders. A route loader runs on the tap itself.

```js
const listingQuery = (id) => queryOptions({ queryKey: ["listing", id], queryFn: () => api.listing(id) });
const sellerQuery = (id) => queryOptions({ queryKey: ["seller", id], queryFn: () => api.seller(id) });
const meQuery = () => queryOptions({ queryKey: ["me"], queryFn: api.me });

export const phoneRoute = {
  path: "/phones/:id",
  loader: async ({ params }) => {
    queryClient.prefetchQuery(meQuery());
    const listing = await queryClient.ensureQueryData(listingQuery(params.id));
    queryClient.prefetchQuery(sellerQuery(listing.sellerId));
    return null;
  },
  lazy: () => import("./PhonePage"),
};
```

The loader awaits only the listing because the page needs it. The profile and seller requests start but are never awaited so they cannot hold up the page. When `PhonePage` renders its queries find them cached or in flight.

The opposite habit is a parent that fetches and then renders a child that fetches only after it mounts. That chain is called a request waterfall and it gets the whole next lesson.

---

## 7. Limiting How Many Run at Once

Parallel is not always faster for the user. Too many requests on one weak link all finish late.

![With all twelve wishlist cards at once the first screen arrives at 4,620 ms. With four at a time it arrives at 1,740 ms and the last card at 5,220 ms](../images/parallel-and-dependent-requests/limit.png)

*Fewer requests at once put the visible cards first.*

Take a wishlist of twelve phones that loads each card on its own. With no limit the first four cards appear only when the last one does. Four at a time brings the visible cards almost three seconds sooner and the full list ends a little later where nobody is looking.

- **Bandwidth.** Requests in flight split the link so each one is slower.
- **Connections.** Over HTTP/1.1 browsers open six connections per host and queue the rest. HTTP/2 lifts the cap so nothing stops forty at once.
- **CPU.** Twelve answers landing together mean one long burst of parsing and rendering.
- **Rate limits.** A burst from one screen can come back as 429.

A limiter runs tasks in order with only a few in flight.

```js
function createLimiter(max) {
  let running = 0;
  const queue = [];
  const next = () => {
    if (running >= max || !queue.length) return;
    running++;
    const { task, resolve, reject } = queue.shift();
    task().then(resolve, reject).finally(() => {
      running--;
      next();
    });
  };
  return (task) => new Promise((resolve, reject) => {
    queue.push({ task, resolve, reject });
    next();
  });
}

const limit = createLimiter(navigator.connection?.effectiveType === "4g" ? 6 : 3);
const cards = savedIds.map((id) => limit(() => api.listing(id)));
```

Queue the visible items first and use a lower limit on slow links. Chromium browsers report the link type through `navigator.connection` and others get the fallback. A list that needs one request per item often wants a batch endpoint and batching has its own lesson in this module.

---

## 8. A Real Story: The EMI Box That Blanked the Phone Page

Jhansi in Uttar Pradesh is known for its hilltop fort and Rani Lakshmibai. A startup there sells refurbished phones to buyers in small towns across Bundelkhand. Each listing shows the grade and battery health and an EMI offer. Most buyers browse on budget phones over 3G.

Founder Vaibhav Tiwari saw village buyers leave the phone page far more often. Developer Anurag Parihar found that the page awaited six requests in a row and stayed blank for 2.4 seconds on 3G.

Anurag grouped the requests into waves with `Promise.all` and the page dropped to 1.25 seconds. Then in the Diwali sale the EMI partner returned 503 for many calls and each failure rejected a whole wave. Buyers saw Could not load this phone in the busiest week of the year.

Frontend lead Neelam Kushwaha took over the fix.

> 💡 **Step by Step**
> 
> - She drew the dependency graph and marked the listing as the only required piece.
> - Each section got its own query and dependent ones waited with `enabled`.
> - The listing request moved into the route loader so it started on the tap.
> - A failed EMI call showed a small note in its own box.
> - The delivery estimate raced a 300 ms limit and fell back to Delivery in 2 to 4 days.
> - The wishlist loaded four cards at a time until a batch endpoint was ready.

![Six awaits showed a blank page until 2,400 ms. Waves showed one big error when EMI failed. One query per section showed the phone at 400 ms. Wishlist top cards moved from 4,620 ms to 1,740 ms](../images/parallel-and-dependent-requests/story.png)

*Same API and same network. The requests just started at the right moments.*

The phone now appeared at 400 ms. In the next sale the EMI partner went down for an hour and buyers saw a note in the EMI box and kept ordering.

---

## 9. Parallel and Dependent Requests in Code

This demo replays the phone page on a simulated clock. It compares three loading orders and breaks the EMI call. Then it tries race and any and loads the wishlist with different limits. You need Node.js 18 or newer and no packages.

```js
const clock = { now: 0, tasks: [] };
const later = (ms, fn) => clock.tasks.push({ at: clock.now + ms, fn });
const settle = async () => {
  for (let i = 0; i < 200; i++) await null;
};

async function run(start) {
  clock.now = 0;
  clock.tasks = [];
  let outcome = null;
  start().then((value) => (outcome = { value, at: clock.now }), (error) => (outcome = { error, at: clock.now }));
  await settle();
  while (clock.tasks.length) {
    clock.tasks.sort((a, b) => a.at - b.at);
    const task = clock.tasks.shift();
    clock.now = task.at;
    task.fn();
    await settle();
  }
  return outcome;
}

const ROUTES = {
  me: [300, () => ({ id: "u_51", pincode: "284403" })],
  listing: [400, (id) => ({ id, model: "Galaxy M31 6 GB 128 GB", modelId: "m31", grade: "A", battery: 91, price: 8499, sellerId: "s_14" })],
  seller: [350, (id) => ({ id, name: "Bundela Mobile Care", rating: 4.6, pincode: "284001" })],
  similar: [500, () => ["Redmi Note 11 ₹7,299", "Realme 9 ₹8,199", "Moto G52 ₹8,799"]],
  emi: [600, (price) => ({ months: 6, monthly: Math.ceil(price / 6) })],
  delivery: [250, () => ({ by: "Sat 8 Nov" })],
};

function createApi(change = {}) {
  const log = [];
  const api = {};
  for (const [name, [ms, reply]] of Object.entries(ROUTES)) {
    api[name] = (...args) => new Promise((resolve, reject) => {
      const entry = { name, start: clock.now };
      log.push(entry);
      later(change[name]?.ms ?? ms, () => {
        entry.end = clock.now;
        if (change[name]?.status) reject(new Error(`${name} returned ${change[name].status}`));
        else resolve(reply(...args));
      });
    });
  }
  return { api, log };
}

async function oneByOne(api) {
  const me = await api.me();
  const listing = await api.listing("ph_812");
  const seller = await api.seller(listing.sellerId);
  const similar = await api.similar(listing.modelId);
  const emi = await api.emi(listing.price);
  const delivery = await api.delivery(seller.pincode, me.pincode);
  return { listing, seller, similar, emi, delivery };
}

async function inWaves(api) {
  const [me, listing] = await Promise.all([api.me(), api.listing("ph_812")]);
  const [seller, similar, emi] = await Promise.all([api.seller(listing.sellerId), api.similar(listing.modelId), api.emi(listing.price)]);
  const delivery = await api.delivery(seller.pincode, me.pincode);
  return { listing, seller, similar, emi, delivery };
}

function whenReady(api, shown) {
  const me = api.me();
  const listing = api.listing("ph_812");
  const sections = {
    listing,
    seller: listing.then((l) => api.seller(l.sellerId)),
    similar: listing.then((l) => api.similar(l.modelId)),
    emi: listing.then((l) => api.emi(l.price)),
  };
  sections.delivery = Promise.all([sections.seller, me]).then(([s, m]) => api.delivery(s.pincode, m.pincode));
  for (const [name, p] of Object.entries(sections)) p.then(() => (shown[name] = clock.now), () => (shown[name] = clock.now));
  return Promise.allSettled(Object.values(sections)).then((results) => Object.keys(sections).map((name, i) => [name, results[i]]));
}

const DRAW = {
  listing: (l) => `${l.model} grade ${l.grade} battery ${l.battery}% ₹${l.price.toLocaleString("en-IN")}`,
  seller: (s) => `${s.name} rated ${s.rating}`,
  similar: (list) => list.join("  "),
  emi: (e) => `₹${e.monthly.toLocaleString("en-IN")} a month for ${e.months} months`,
  delivery: (d) => `Delivery by ${d.by}`,
};
const FALLBACK = { emi: "EMI offers are not available right now", similar: "Similar phones are not available right now" };

const ms = (n) => `${n.toLocaleString("en-IN")} ms`;
const mostInFlight = (log) => Math.max(...log.map((a) => log.filter((b) => b.start <= a.start && a.start < b.end).length));
const starts = (log) => [...new Set(log.map((e) => e.start))].map((t) => `${ms(t).padStart(8)}  ${log.filter((e) => e.start === t).map((e) => e.name).join(" ")}`);

console.log("1. The phone page on a weak 3G link");
for (const [label, load] of [["one await after another", oneByOne], ["Promise.all in waves", inWaves]]) {
  const { api, log } = createApi();
  const out = await run(() => load(api));
  console.log(`   ${label.padEnd(25)} whole page at ${ms(out.at).padEnd(9)} most in flight ${mostInFlight(log)}`);
}
{
  const { api, log } = createApi();
  const shown = {};
  const out = await run(() => whenReady(api, shown));
  console.log(`   ${"each starts when ready".padEnd(25)} whole page at ${ms(out.at).padEnd(9)} most in flight ${mostInFlight(log)}`);
  console.log(`   sections appear at        ${Object.entries(shown).map(([k, v]) => `${k} ${v.toLocaleString("en-IN")}`).join("  ")}`);
  console.log("   requests started at");
  for (const line of starts(log)) console.log(`   ${line}`);
}

console.log("\n2. The EMI partner fails with 503 after 200 ms");
{
  const { api, log } = createApi({ emi: { ms: 200, status: 503 } });
  const out = await run(() => inWaves(api));
  console.log(`   Promise.all in waves      rejected at ${ms(out.at)} with "${out.error.message}"`);
  for (const e of log.filter((e) => e.end > out.at)) console.log(`   ${e.name} still answered at ${ms(e.end)} and nobody used it`);
  console.log("   screen: Could not load this phone [Try again]");
}
{
  const { api } = createApi({ emi: { ms: 200, status: 503 } });
  const out = await run(() => whenReady(api, {}));
  console.log("\n   Promise.allSettled returned");
  for (const [name, r] of out.value) {
    const json = JSON.stringify(r.value ?? null);
    const body = r.status === "fulfilled" ? `value ${json.length > 44 ? `${json.slice(0, 44)}...` : json}` : `reason Error: ${r.reason.message}`;
    console.log(`     ${name.padEnd(9)} ${r.status.padEnd(10)} ${body}`);
  }
  console.log("   screen:");
  for (const [name, r] of out.value) console.log(`     ${name.padEnd(9)} ${r.status === "fulfilled" ? DRAW[name](r.value) : FALLBACK[name]}`);
}

console.log("\n3. Promise.race and Promise.any");
const wait = (t, value) => new Promise((resolve) => later(t, () => resolve(value)));
const failAfter = (t, message) => new Promise((_, reject) => later(t, () => reject(new Error(message))));
for (const deliveryMs of [250, 900]) {
  const { api } = createApi({ delivery: { ms: deliveryMs } });
  const out = await run(() => Promise.race([api.delivery("284001", "284403").then((d) => `by ${d.by}`), wait(300, "in 2 to 4 days")]));
  console.log(`   race with a 300 ms limit   estimate takes ${ms(deliveryMs).padEnd(7)} shows "Delivery ${out.value}" at ${ms(out.at)}`);
}
const mirrors = () => [failAfter(80, "mirror A returned 502"), wait(220, "spec sheet from mirror B")];
const race = await run(() => Promise.race(mirrors()));
console.log(`   race of two mirrors        rejected at ${ms(race.at)} with "${race.error.message}"`);
const any = await run(() => Promise.any(mirrors()));
console.log(`   any of two mirrors         fulfilled at ${ms(any.at)} with "${any.value}"`);
const none = await run(() => Promise.any([failAfter(80, "mirror A returned 502"), failAfter(220, "mirror B timed out")]));
console.log(`   any when both fail         ${none.error.name} at ${ms(none.at)} holding ${none.error.errors.length} errors`);

function createLink({ latencyMs, bytesPerMs }) {
  let active = [];
  let last = 0;
  let version = 0;
  const drain = () => {
    const share = ((clock.now - last) * bytesPerMs) / Math.max(active.length, 1);
    for (const t of active) t.left -= share;
    last = clock.now;
  };
  const plan = () => {
    const v = ++version;
    if (!active.length) return;
    const soonest = Math.min(...active.map((t) => t.left));
    later((soonest * active.length) / bytesPerMs, () => {
      if (v !== version) return;
      drain();
      active.filter((t) => t.left < 0.001).forEach((t) => t.resolve(clock.now));
      active = active.filter((t) => t.left >= 0.001);
      plan();
    });
  };
  return (bytes) => new Promise((resolve) => later(latencyMs, () => {
    drain();
    active.push({ left: bytes, resolve });
    plan();
  }));
}

function createLimiter(max) {
  let running = 0;
  const queue = [];
  const next = () => {
    if (running >= max || !queue.length) return;
    running++;
    const { task, resolve, reject } = queue.shift();
    task().then(resolve, reject).finally(() => {
      running--;
      next();
    });
  };
  return (task) => new Promise((resolve, reject) => {
    queue.push({ task, resolve, reject });
    next();
  });
}

async function wishlist(max) {
  const get = createLink({ latencyMs: 300, bytesPerMs: 50 });
  const limit = createLimiter(max);
  const done = [];
  await Promise.all(Array.from({ length: 12 }, (_, i) => limit(() => get(18000)).then((at) => (done[i] = at))));
  return { firstScreen: Math.max(...done.slice(0, 4)), all: Math.max(...done) };
}

console.log("\n4. Twelve wishlist cards of 18 KB each on a 50 KB per second link");
console.log("   limit      first 4 cards on screen   all 12 cards");
for (const max of [12, 6, 4, 2]) {
  const out = await run(() => wishlist(max));
  console.log(`   ${String(max === 12 ? "none" : `${max} at once`).padEnd(10)} ${ms(out.value.firstScreen).padEnd(25)} ${ms(out.value.all)}`);
}
```

Save the file as parallel_requests.mjs and run `node parallel_requests.mjs` in a terminal.

```plaintext
1. The phone page on a weak 3G link
   one await after another   whole page at 2,400 ms  most in flight 1
   Promise.all in waves      whole page at 1,250 ms  most in flight 3
   each starts when ready    whole page at 1,000 ms  most in flight 3
   sections appear at        listing 400  seller 750  similar 900  emi 1,000  delivery 1,000
   requests started at
       0 ms  me listing
     400 ms  seller similar emi
     750 ms  delivery

2. The EMI partner fails with 503 after 200 ms
   Promise.all in waves      rejected at 600 ms with "emi returned 503"
   seller still answered at 750 ms and nobody used it
   similar still answered at 900 ms and nobody used it
   screen: Could not load this phone [Try again]

   Promise.allSettled returned
     listing   fulfilled  value {"id":"ph_812","model":"Galaxy M31 6 GB 128 ...
     seller    fulfilled  value {"id":"s_14","name":"Bundela Mobile Care","r...
     similar   fulfilled  value ["Redmi Note 11 ₹7,299","Realme 9 ₹8,199","M...
     emi       rejected   reason Error: emi returned 503
     delivery  fulfilled  value {"by":"Sat 8 Nov"}
   screen:
     listing   Galaxy M31 6 GB 128 GB grade A battery 91% ₹8,499
     seller    Bundela Mobile Care rated 4.6
     similar   Redmi Note 11 ₹7,299  Realme 9 ₹8,199  Moto G52 ₹8,799
     emi       EMI offers are not available right now
     delivery  Delivery by Sat 8 Nov

3. Promise.race and Promise.any
   race with a 300 ms limit   estimate takes 250 ms  shows "Delivery by Sat 8 Nov" at 250 ms
   race with a 300 ms limit   estimate takes 900 ms  shows "Delivery in 2 to 4 days" at 300 ms
   race of two mirrors        rejected at 80 ms with "mirror A returned 502"
   any of two mirrors         fulfilled at 220 ms with "spec sheet from mirror B"
   any when both fail         AggregateError at 220 ms holding 2 errors

4. Twelve wishlist cards of 18 KB each on a 50 KB per second link
   limit      first 4 cards on screen   all 12 cards
   none       4,620 ms                  4,620 ms
   6 at once  2,460 ms                  4,920 ms
   4 at once  1,740 ms                  5,220 ms
   2 at once  2,040 ms                  6,120 ms
```

Here is what each part of the code does.

1. **clock and createApi.** A fake clock and six fake endpoints with fixed times that can be slowed or broken.
2. **oneByOne and inWaves.** Six awaits in a row and three waves of `Promise.all`.
3. **whenReady.** Starts each request once its inputs exist and collects the sections with `allSettled`.
4. **createLink and createLimiter.** A shared weak link and the limiter from this lesson.

Part 1 shows one by one at 2,400 ms and waves at 1,250 ms while starting each request when ready shows the phone at 400 ms. In part 2 two requests answer after `Promise.all` has given up. Part 3 shows race losing to a fast failure. In part 4 four at a time brings the first screen from 4,620 ms to 1,740 ms and costs 600 ms at the end.

Try these changes yourself.

1. Make the listing fail and see which sections still draw.
2. Set bytesPerMs in wishlist to 200 and see whether a limit still helps.

---

## 10. Common Mistakes

These mistakes make a fast API feel slow or let one bad call blank a screen.

- Awaiting independent requests one after another because the code reads nicely.
- One `Promise.all` around required and optional data.
- Assuming `Promise.all` stops the other requests when one fails.
- Using `Promise.race` where `Promise.any` was meant.
- Leaving the input out of a dependent query key.
- Two suspense queries in one component that run one after the other.
- Firing every request in a long list at once on a 3G phone.

---

## 11. Interview Questions

These questions check whether you can plan the requests behind a screen.

| Question | Short Answer |
|---|---|
| How do you decide which requests run in parallel? | Draw the dependency graph. Anything that needs only the URL or session starts at once. |
| What does Promise.all do when one promise rejects? | It rejects at once. The other requests keep running and their results are lost. |
| When would you use Promise.allSettled? | For independent sections that should succeed or fail on their own. |
| How are Promise.race and Promise.any different? | Race settles with the first result even a failure. Any waits for the first success. |
| How do you write a dependent query? | Put the input in the key and enable the query once the input exists. |
| Why start requests in the route loader? | They start on the tap instead of after the code downloads and the component renders. |
| Why limit parallel requests on slow phones? | They share bandwidth and CPU. A limit brings visible content first. |

---

## 12. Quick Revision

Here is the whole lesson in a few lines.

- List every request and what it needs before writing fetch code.
- Start independent requests together and dependent ones the moment their input lands.
- Promise.all fails fast and allSettled reports each result.
- Race takes the first to settle and any takes the first success.
- Use enabled in TanStack Query and a null key in SWR.
- Start requests in the route loader and limit how many run on slow links.

The next lesson **Request Waterfalls** shows how requests end up waiting in a long chain and how to spot that chain before your users feel it.
