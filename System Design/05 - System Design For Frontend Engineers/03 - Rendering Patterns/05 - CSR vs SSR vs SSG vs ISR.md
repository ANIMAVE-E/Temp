# CSR vs SSR vs SSG vs ISR

*System Design For Frontend Engineers › Rendering Patterns*

Source: https://algorithmxlr8.io/frontend-system-design/csr-vs-ssr-vs-ssg-vs-isr

The last four lessons each covered one way to produce a page. A design round will not ask you to recite them. It asks which one you would use for this page and why. All four answer the same question in different ways. **When is the HTML built and who builds it?** Client side rendering builds it in the browser after the code arrives. Server side rendering builds it on the server for every request. Static site generation builds it once during the deploy. Incremental static regeneration builds it once and builds it again when it gets old or its data changes.

![CSR is built by the user's browser after the bundle runs. SSR is built by your server on every request. SSG is built by the build once per deploy. ISR is built by your server once and again when it is old](../images/csr-vs-ssr-vs-ssg-vs-isr/overview.png)

*Four patterns. One question about who builds the HTML and when.*

This lesson puts the four side by side on the measures interviewers care about. It gives you four questions that pick a pattern for any page and shows where each pattern breaks. You will read how a mango brand in Ratnagiri nearly moved its whole store to one pattern and chose per page instead. A demo then replays one product page for a full day under all four patterns.

---

## 1. Understanding the Comparison

Comparing the patterns needs a few shared words.

- **Render moment:** When the HTML for a page is produced. It can happen in the browser or per request or at build time or on a schedule.
- **First content:** The moment the user sees real text and images instead of a blank page or a spinner.
- **Freshness:** How old the data on the page can be when a visitor sees it.
- **Personal page:** A page whose HTML differs for each visitor such as an order status or a cart.
- **Server work per visit:** What your own servers must do each time someone opens the page.
- **Crawlable HTML:** Content that sits in the HTML itself so bots that skip JavaScript can still read it.

> 💡 **Think of It Like This**
> 
> Think about how tea reaches people in a busy office. There are four common ways.
> 
> Some offices hand every person a kettle and a box of tea bags. Handing them out is quick and cheap. Each person then makes their own cup and whoever has the oldest kettle waits the longest. Other offices have a pantry helper who makes every cup fresh to order with exactly the sugar you like. It is perfect for you. At four in the evening though a long queue forms at the pantry.
> 
> Some offices brew one big flask at nine in the morning. Pouring a cup is instant and costs nothing extra. Everyone gets the same tea and at noon it is still the nine o'clock tea. The last kind of office keeps the flask but writes the brewing time on it. When someone finds the flask more than an hour old they still pour a cup at once. Then they ask the pantry to brew a fresh flask for the next person.
> 
> **The kettle at every desk is CSR because each device does its own work. The cup made to order is SSR. The morning flask is SSG. The flask with a time on it is ISR. Most offices mix them. Guests get a fresh cup and the team drinks from the flask.**

---

## 2. The Four Patterns Side by Side

Here is how the four compare on the measures that come up in every design round.

| Measure | CSR | SSR | SSG | ISR |
|---|---|---|---|---|
| HTML is built | In the browser | Per request | During the build | Ahead and again when old |
| First byte | Fast from a CDN | Waits for data and the render | Fast from a CDN | Fast from the cache |
| First real content | After the bundle and an API call | When the HTML arrives | With the file | With the file |
| Freshness | Live | Live | Frozen until the next build | Up to the revalidate time old |
| Personal data in the HTML | No. The browser fetches it | Yes | No | No |
| Server work per visit | One API call | Fetching and a render | None | None on most visits |
| Bots that run no scripts | An empty shell | Everything | Everything | Everything |
| Hosting | Any static host | A running server | Any static host | A server or a platform that supports it |

Two pairs stand out. CSR and SSR are always live and can show personal data. SSG and ISR serve visits from a file without running your code. Most real choices trade one pair against the other.

---

## 3. A Line From Early to Late

Another way to see the four is to line them up by how early the HTML is built.

![SSG and ISR on the left are cheaper and faster for each visit. SSR and CSR on the right give fresher and more personal content](../images/csr-vs-ssr-vs-ssg-vs-isr/spectrum.png)

*The earlier the build the cheaper each visit. The later the build the fresher the page.*

An early build makes each visit cheap. A late build knows more about this moment and this visitor. ISR sits next to SSG because it builds ahead but rebuilds later. CSR sits at the far end because it builds last and on the user's own device.

- **Built Ahead: SSG and ISR**: Every visit gets a ready file from a CDN or a cache. Pages are fast and cheap and survive traffic spikes. Everyone sees the same page and it can be a little old.
- **Built on Demand: SSR and CSR**: Every visit builds the page from live data. Pages can be personal and always current. Someone pays for each build. In SSR it is your server and in CSR it is the user's phone.

---

## 4. Four Questions That Pick the Pattern

You do not need a long checklist. Four questions settle most pages and you can ask them out loud in an interview.

1. **Is the HTML the same for every visitor?** A product page is shared. An order status page is personal.
2. **Does the data change between deploys?** A guide edited once a week does not. A price that moves three times a day does.
3. **Can a visitor live with slightly old data?** A list of reviews can lag. A seat count at checkout cannot.
4. **For personal pages does the first visit need to be fast or show up in search?** A tracking page opened from an SMS does. A settings page opened daily by a logged in user does not.

![Shared pages whose data stays put between deploys use SSG. Shared pages that change use ISR when slightly old data is fine and SSR when it is not. Personal pages use SSR when the first visit or search matters and CSR otherwise](../images/csr-vs-ssr-vs-ssg-vs-isr/decision.png)

*Four questions. Ask them for each page and not once for the whole site.*

One escape hatch keeps this path short. A shared page with one live detail does not have to become SSR. It can stay SSG or ISR and fetch that one detail from an API in the browser.

> **Golden Rule**
> 
> Pick a pattern per page and not per site. A store home page and a logged in orders screen have different users and different needs.

---

## 5. Where Each Pattern Breaks

Knowing where a pattern fails is as useful as knowing where it shines. Interviewers love to ask about it.

| Pattern | Breaks When | What Users Notice | Usual Fix |
|---|---|---|---|
| CSR | First time visitors arrive on budget phones | A blank or spinning screen for seconds | A skeleton in the shell and an early data request and a smaller bundle |
| SSR | Traffic spikes or backend calls are slow | A long wait before anything appears | Parallel fetches and cached shared data and less HTML per request |
| SSG | Pages number in the thousands or data changes hourly | Old content and slow fixes after every edit | Rebuild hooks or a move to ISR for the busy pages |
| ISR | An action depends on an exact value | A price or stock count that has already changed | On demand revalidation and a live check at the moment of action |

Each fix borrows from a neighbour on the line. CSR borrows an early start. SSG borrows per page refresh from ISR. ISR borrows a live check from SSR for the one moment that must be exact.

---

## 6. A Real Story: The Mango Store That Wanted One Pattern

Ratnagiri on the Konkan coast is famous for its Alphonso mangoes. A brand there ships boxes from a group of orchards to buyers across India. The season is short and most of the year's sales happen in a few weeks of summer.

The store was one client rendered app. Buyers from Instagram ads stared at a spinner on their phones. Links shared in family groups showed a bare title with no photo or price. Before the next season developer Omkar Bhide proposed moving the whole store to SSR. Founder Aniket Sawant liked it because it sounded like one clean fix.

Frontend lead Gauri Patwardhan asked for one day before anyone wrote code. She listed every type of page and asked the same four questions about each one.

> 💡 **Step by Step**
> 
> - The home page and the guides on spotting a real Alphonso were the same for everyone and changed about once a week. She made them SSG with a rebuild hook from the CMS.
> - The box pages were shared but price and stock moved during the day. She made them ISR with a ten minute timer and on demand revalidation whenever the orchard updated stock.
> - The payment step asked the server for the live price and stock so a slightly old page could never charge the wrong amount.
> - The order tracking page was personal and buyers opened it cold from an SMS link. She made it SSR so the status arrived in the first response.
> - My orders and saved addresses sat behind a login and buyers opened them again and again. She left them as CSR.

![Home and guides use SSG. Box pages use ISR. Order tracking uses SSR. My orders and saved addresses use CSR. Each row gives the reason](../images/csr-vs-ssr-vs-ssg-vs-isr/story.png)

*One store and four patterns. Each page got the pattern its users needed.*

On the first day of the season box pages showed their photo and price almost at once and shared links finally carried both. Only the tracking pages and the payment check reached the server on each visit. Omkar's plan would have rendered every visit to every page during the busiest week of the year.

---

## 7. Compare the Four in Code

This demo replays one box page for a full day under each pattern. A visitor arrives every 90 seconds and the price or stock changes four times. It counts server renders and API calls and visitors who saw data that had already changed. The first content times are fixed assumptions for a budget phone.

The code needs Node.js 18 or newer and uses no packages.

```js
const DEPLOY = 5 * 3600;
const OPEN = 6 * 3600;
const CLOSE = 23 * 3600;
const GAP_S = 90;
const REVALIDATE_S = 600;
const REBUILD_S = 2;

const MS = { cdnFile: 120, bundle: 1600, apiCall: 350, network: 150, serverData: 220, serverRender: 40 };

const CHANGES = [
  { at: 9 * 3600 + 600, what: "price cut to ₹1,349" },
  { at: 13 * 3600 + 2400, what: "price back to ₹1,499" },
  { at: 18 * 3600 + 1200, what: "only 40 boxes left" },
  { at: 21 * 3600 + 300, what: "sold out" },
];

const clock = (s) => `${String(Math.floor(s / 3600)).padStart(2, "0")}:${String(Math.floor((s % 3600) / 60)).padStart(2, "0")}`;
const versionAt = (t) => CHANGES.filter((c) => c.at <= t).length;
const visits = [];
for (let t = OPEN; t <= CLOSE; t += GAP_S) visits.push(t);

function simulate(pattern) {
  const r = { renders: 0, apiCalls: 0, stale: 0, worstS: 0, firstMs: [] };
  let cached = pattern === "SSG" || pattern.startsWith("ISR") ? { version: versionAt(DEPLOY), builtAt: DEPLOY } : null;
  let pending = null;
  let nextChange = 0;

  for (const t of visits) {
    while (nextChange < CHANGES.length && CHANGES[nextChange].at <= t) {
      const at = CHANGES[nextChange++].at;
      if (pattern === "ISR on demand") {
        pending = { version: versionAt(at), builtAt: at + REBUILD_S };
        r.renders++;
      }
    }
    if (pending && pending.builtAt <= t) [cached, pending] = [pending, null];

    let served = versionAt(t);
    if (pattern === "CSR") {
      r.apiCalls++;
      r.firstMs.push(MS.cdnFile + MS.bundle + MS.apiCall);
    } else if (pattern === "SSR") {
      r.renders++;
      r.firstMs.push(MS.network + MS.serverData + MS.serverRender);
    } else {
      served = cached.version;
      r.firstMs.push(MS.cdnFile);
      if (pattern.startsWith("ISR") && !pending && t - cached.builtAt >= REVALIDATE_S) {
        pending = { version: versionAt(t), builtAt: t + REBUILD_S };
        r.renders++;
      }
    }

    if (served < versionAt(t)) {
      r.stale++;
      r.worstS = Math.max(r.worstS, t - CHANGES[served].at);
    }
  }
  return r;
}

const duration = (s) => (s === 0 ? "0" : s >= 3600 ? `${(s / 3600).toFixed(1)} h` : `${Math.round(s / 60)} min`);

console.log(`One product page from ${clock(OPEN)} to ${clock(CLOSE)} with a visit every ${GAP_S} s (${visits.length} visits)`);
console.log(`Data changes: ${CHANGES.map((c) => `${clock(c.at)} ${c.what}`).join(" | ")}\n`);
console.log("Pattern           First content  Server renders  API calls  Visits with old data  Most out of date by");
for (const pattern of ["CSR", "SSR", "SSG", "ISR timer", "ISR on demand"]) {
  const r = simulate(pattern);
  const label = pattern === "ISR timer" ? `ISR ${REVALIDATE_S} s` : pattern;
  console.log(`${label.padEnd(18)}${`${r.firstMs[0]} ms`.padStart(9)}${String(r.renders).padStart(16)}${String(r.apiCalls).padStart(11)}${String(r.stale).padStart(18)}${duration(r.worstS).padStart(21)}`);
}

function pick({ sameForAll, changesBetweenDeploys, fineIfMinutesOld, firstVisitMatters }) {
  if (sameForAll && !changesBetweenDeploys) return ["SSG", "one file for everyone that rarely changes"];
  if (sameForAll && fineIfMinutesOld) return ["ISR", "shared page that may be a few minutes old"];
  if (sameForAll || firstVisitMatters) return ["SSR", "must be live and complete on the first screen"];
  return ["CSR", "personal screen that people open again and again"];
}

const PAGES = [
  ["/", { sameForAll: true, changesBetweenDeploys: false }],
  ["/guides/spot-real-alphonso", { sameForAll: true, changesBetweenDeploys: false }],
  ["/boxes/dozen-premium", { sameForAll: true, changesBetweenDeploys: true, fineIfMinutesOld: true }],
  ["/track/ORD-58213", { sameForAll: false, firstVisitMatters: true }],
  ["/account/orders", { sameForAll: false, firstVisitMatters: false }],
];

console.log("\nFour questions applied to each page of the store");
for (const [path, traits] of PAGES) {
  const [pattern, why] = pick(traits);
  console.log(`  ${path.padEnd(28)} ${pattern.padEnd(5)} ${why}`);
}
```

Save the file as compare_patterns.mjs and run `node compare_patterns.mjs` in a terminal.

```plaintext
One product page from 06:00 to 23:00 with a visit every 90 s (681 visits)
Data changes: 09:10 price cut to ₹1,349 | 13:40 price back to ₹1,499 | 18:20 only 40 boxes left | 21:05 sold out

Pattern           First content  Server renders  API calls  Visits with old data  Most out of date by
CSR                 2070 ms               0        681                 0                    0
SSR                  410 ms             681          0                 0                    0
SSG                  120 ms               0          0               554               13.8 h
ISR 600 s            120 ms              98          0                19               10 min
ISR on demand        120 ms              99          0                 0                    0

Four questions applied to each page of the store
  /                            SSG   one file for everyone that rarely changes
  /guides/spot-real-alphonso   SSG   one file for everyone that rarely changes
  /boxes/dozen-premium         ISR   shared page that may be a few minutes old
  /track/ORD-58213             SSR   must be live and complete on the first screen
  /account/orders              CSR   personal screen that people open again and again
```

Here is what each part of the code does.

1. **MS.** Assumed times for a CDN file and the bundle and an API call and the server's own work.
2. **CHANGES.** The four moments the data changed during the day.
3. **simulate.** Walks through every visit. CSR calls the API and SSR renders. SSG serves the deploy build. ISR serves its cache and queues a rebuild when the page is too old or the data changed.
4. **pick.** The four questions from section 4 written as code and applied to each page of the store.

CSR and SSR never show old data but each pays on every visit. CSR makes 681 API calls and the phone waits about two seconds for content. SSR renders 681 times. SSG does no work at all but 554 visitors saw data up to 13.8 hours old. ISR on a timer cut that to 19 visitors and at most ten minutes. ISR with on demand revalidation brought it to zero and still served every visit from the cache.

Try these changes yourself.

1. Set GAP_S to 10 for a sale day and watch the SSR renders climb while ISR stays almost flat.
2. Set REVALIDATE_S to 60 and compare the renders and the old data visits with the 600 second run.
3. Add a page for the cart to PAGES and decide which traits it has.

---

## 8. Common Mistakes

These mistakes come from picking a pattern before looking at the page.

- Choosing one pattern for the whole site because it worked on one page.
- Calling SSR the fast option without asking what happens to the first byte under load.
- Putting personal data into SSG or ISR pages that every visitor shares.
- Trusting a cached price at the moment of payment.
- Moving a shared page to SSR when only one small part of it is live.
- Forgetting that CSR pages give empty link previews and bare shells to most bots.

---

## 9. Interview Questions

These questions check whether you can compare the patterns and defend a choice.

| Question | Short Answer |
|---|---|
| What single question separates the four patterns? | Where and when the page gets its HTML. |
| Which patterns can put personal data in the HTML? | SSR puts it in the server HTML. CSR builds it in the browser. SSG and ISR share one file so they cannot. |
| Which patterns serve every visit without running your code? | SSG always and ISR on most visits. |
| How would you render a product page whose price moves during the day? | ISR with a short timer and on demand revalidation plus a live price check at payment. |
| When is CSR the right choice? | Personal screens behind a login that users open often on the same device. |
| A shared page has one live number. Must it be SSR? | No. Keep it static and fetch that number in the browser. |
| Why might SSR be the wrong answer for a big sale? | Every visit costs a render so a traffic spike becomes a queue on the server. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- All four patterns answer when the HTML is built and who builds it.
- SSG and ISR serve files. CSR and SSR build on every visit.
- Earlier builds are cheaper. Later builds are fresher and can be personal.
- Ask four questions for each page.
- Static pages can fetch one live detail in the browser.
- Exact values at payment always come from a live check.

The next lesson **Virtual DOM and Reconciliation** moves inside the browser and shows how a framework works out which parts of the page to change after the first render.
