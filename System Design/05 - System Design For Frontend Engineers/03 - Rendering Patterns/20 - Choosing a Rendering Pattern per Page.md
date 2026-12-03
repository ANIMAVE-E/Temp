# Choosing a Rendering Pattern per Page

*System Design For Frontend Engineers › Rendering Patterns*

Source: https://algorithmxlr8.io/frontend-system-design/choosing-a-rendering-pattern-per-page

This module has covered close to twenty ways to build and deliver a page. A real product is never one page though. It has a home page and listing pages and detail pages and a checkout and a dashboard. Each one has different visitors and different data. Choosing a rendering pattern per page means walking through the product route by route and writing down how each route is built. The result is a **rendering map**. It is one of the most useful things you can draw in a frontend design round. It shows the interviewer that you treat the patterns as tools and not as camps to join.

![List the route types and note their traits. Pick a base pattern and plan the holes. Check the seams and the result is a rendering map](../images/choosing-a-rendering-pattern-per-page/overview.png)

*Four steps turn a product into a rendering map.*

This lesson gives you a four step method for building that map. You will take an inventory of routes and read their traits. Then you will plan what happens inside each page and check the seams where pages meet. A wedding marketplace in Gurugram shows the method on a real product and a demo builds the same map in code.

---

## 1. Understanding the Rendering Map

A few words make the method easy to talk about.

- **Route type:** A group of URLs built from one template. Every vendor profile is one route type even when there are eighteen thousand of them.
- **Page inventory:** A list of every route type with the facts that matter for rendering.
- **Traits:** Those facts. Who sees the route and where visitors come from and how fresh its data must be.
- **Base pattern:** How the first HTML of the route is produced. It is CSR or SSR or SSG or ISR.
- **Hole:** A part of a page that arrives in a different way from the base. A streamed section or a widget fetched in the browser is a hole.
- **Seam:** A place where two routes or two patterns meet. The shared header is a seam. So is a price shown on two different pages.
- **Rendering map:** The inventory with a base pattern and its holes and a caching choice written against every route.

> 💡 **Think of It Like This**
> 
> Think about the flooring in a new flat. A good contractor does not lay one material everywhere. Bathrooms get rough tiles that do not slip when wet. Granite goes on the kitchen counter because it takes heat and oil. Bedrooms get plain vitrified tiles because comfort matters more there and the balcony gets tiles that survive rain and sun.
> 
> A contractor who lays polished marble in every room saves himself a few decisions. The family then slips in the bathroom every morning. The rooms also have to meet. A careful contractor checks each doorway where two floors join so nobody trips on a raised edge.
> 
> **Each room is a route. How the room is used decides its floor just as the traits of a route decide its pattern. The doorways are the seams. That means the shared header and the login state and the price that must match on two pages.**

---

## 2. Step One: Take a Page Inventory

Start with routes and not with patterns. Group URLs by template so even a site with a million URLs fits in eight to fifteen rows.

| Column | Example | Where to Find It |
|---|---|---|
| Route type | /vendor/:slug | The router config or the sitemap |
| Visits per day | 121,000 | Your analytics tool |
| How people arrive | Search and links shared in chats | Referrer data in analytics |
| Who sees it | Everyone or one signed in user | The product spec |
| How often data changes | Daily when a vendor edits a profile | The backend team or the CMS |
| Values that must be exact | Price and date at payment | The product spec |

Visits tell you where effort pays off. A route with forty percent of all traffic deserves more care than a settings screen. Where visitors come from matters just as much. A route opened cold from Google or a chat needs real HTML in the first response. A route reached by tapping around inside the app already has a loaded bundle.

---

## 3. Step Two: Let the Traits Pick the Pattern

Each trait pushes a route toward a certain technique. Read the traits row by row and let them decide instead of your favourite framework.

![Six traits and the technique each one pushes toward. Search traffic needs server HTML. Shared pages are built ahead. Personal app screens use CSR. Slow parts are streamed and widgets become islands. Likely next pages are prefetched](../images/choosing-a-rendering-pattern-per-page/traits.png)

*Every trait points at a technique from this module.*

The top three rows pick the base pattern. The previous comparison lesson covered that choice in detail and its four questions apply here unchanged. Rows four to six do not change the base. They decide the holes inside the page and how the next page loads. Rarer tools such as edge rendering need a trait of their own. Reach for them only when that trait is really there.

---

## 4. Step Three: Plan the Holes Inside Each Page

A base pattern only decides the first HTML. Most real pages then mix two or three techniques. Take a vendor profile on a wedding marketplace.

![On a vendor profile the name and photos and packages and reviews come from one ISR file on the CDN. Free dates are fetched in the browser after load. The shortlist heart is a small island and the gallery is an island that wakes when it scrolls in](../images/choosing-a-rendering-pattern-per-page/layers.png)

*One page and three ways for its parts to arrive.*

Since everyone sees the same profile it is built ahead and served from the CDN. Free dates change every hour and a couple must never book a taken date. So that one block is fetched live after the page loads. The heart belongs to one user and cannot sit in a file that everyone shares. Gallery code loads only when someone scrolls to it.

- **One Pattern per Page**: The whole vendor page is SSR because the free dates are live. Every visit now costs a server render. The page is only as fast as the slowest data call.
- **A Base Plus Holes**: The page is an ISR file and only the free dates are fetched live. Visits cost a small API call instead of a render. A slow dates call delays one block and not the whole page.

Keep the number of holes small. Every hole is one more request and one more loading state to design. Two or three holes per page is common. Ten is a sign the base pattern is wrong.

---

## 5. Step Four: Check the Seams Between Pages

Most rendering bugs in a mixed product live where two choices meet. Check these four seams before you call the map finished.

- **The shared layout.** If the header greets the user by name on the server then every page under that layout becomes personal. None of them can be cached as a shared file any more.
- **The same fact on two pages.** A listing built ten minutes ago may show an old price. The payment step must ask the server for the current price and date before it charges anyone.
- **Moving between patterns.** A tap from a static listing into a client rendered shortlist has to load the app code. Prefetch it while the user is still reading.
- **Cache rules.** Shared files go on the CDN. Personal pages rendered on the server need `Cache-Control: private, no-store` so no proxy ever hands one user's page to another.

The first seam is the one teams miss most often. It looks like a tiny header detail and quietly turns the whole site into per request rendering.

![If the layout reads the login cookie on the server to show a name then every page renders on every visit. If a header island reads the login state in the browser the pages stay files on the CDN](../images/choosing-a-rendering-pattern-per-page/seams.png)

*One greeting in the header can decide how every page renders.*

In the Next.js App Router for example reading cookies inside a layout makes every route under it render on each request. Other frameworks behave much the same way. The fix is to keep the layout identical for every visitor and let a small island fill in the name after load.

> **Golden Rule**
> 
> A shared page must never carry personal data in its HTML. Fetch the personal parts in the browser and keep the file the same for every visitor.

---

## 6. A Real Story: The Wedding Marketplace That Rendered Every Visit

Gurugram has many startups that serve the wedding business of North India. One of them runs a marketplace where couples find photographers and decorators. Most couples arrive from Google or from vendor links that relatives drop into family chats.

The first version was fully client rendered and barely showed up in search. Founder Ritu Khurana asked for a rebuild and the team moved every route to SSR. Search traffic came back within months. Then the winter wedding season arrived and the server bill tripled. Category pages took more than two seconds to show anything during the evening rush.

Frontend lead Ishaan Sehgal noticed that even the ideas articles were rendered on every visit although they changed once a month. The shared layout read the session cookie to greet the user and show a shortlist count. That one read made every page personal. His quick first map had five problems that growth lead Deepak Chawla caught in review. The demo below reproduces that draft. Ishaan then rebuilt the map step by step.

> 💡 **Step by Step**
> 
> - He listed eight route types with their daily visits and where couples came from.
> - The greeting and the shortlist count moved into a small header island so the layout stopped reading the cookie.
> - Home and the ideas articles became SSG and were rebuilt whenever the content team published.
> - City category pages and vendor profiles became ISR with on demand revalidation whenever a vendor edited a profile or a price.
> - Shortlist hearts and free dates were fetched in the browser so the shared files stayed identical for everyone.
> - The enquiry thread stayed SSR because couples opened it cold from an email. Its slow similar vendors block was streamed in last.
> - Shortlist and payment and the vendor dashboard became CSR behind the login. Payment checked the live price and date before charging.

![Home and ideas use SSG. Category pages and vendor profiles use ISR with personal and live parts fetched. The enquiry thread uses SSR with a streamed block. Shortlist and payment and the dashboard use CSR](../images/choosing-a-rendering-pattern-per-page/story.png)

*Six groups of routes and the plan for each one.*

Server renders dropped from about 406,000 a day to about 13,000. Category pages now came straight from the CDN so the evening slowdown disappeared. Search traffic did not dip because every public route still sent full HTML.

---

## 7. Build and Check a Rendering Map in Code

This demo turns the method into code. It describes the eight route types of the marketplace and plans each one. Then it runs a seam check on Ishaan's quick draft and on the planned map and compares the daily server work.

The code needs Node.js 18 or newer and uses no packages.

```js
const ROUTES = [
  { path: "/", visits: 42000, from: "search", audience: "everyone", changes: "weekly", widgets: ["city picker"], personal: ["shortlist count"] },
  { path: "/photographers/:city", visits: 168000, edits: 3000, from: "search", audience: "everyone", changes: "hourly", widgets: ["filters"], personal: ["shortlist hearts"], next: "/vendor/:slug" },
  { path: "/vendor/:slug", visits: 121000, edits: 1200, from: "shared links", audience: "everyone", changes: "daily", widgets: ["gallery"], personal: ["shortlist heart"], live: ["free dates"] },
  { path: "/ideas/:slug", visits: 38000, from: "search", audience: "everyone", changes: "rarely", widgets: ["save button"] },
  { path: "/enquiry/:id", visits: 9000, from: "email links", audience: "one user", changes: "live", widgets: ["reply box"], slow: "similar vendors" },
  { path: "/shortlist", visits: 11000, from: "inside app", audience: "one user", changes: "live", next: "/book/:id/pay" },
  { path: "/book/:id/pay", visits: 700, from: "inside app", audience: "one user", changes: "live", exact: ["price", "date"] },
  { path: "/dashboard/*", visits: 16000, from: "inside app", audience: "one user", changes: "live" },
];

const DRAFT = [
  { path: "/", base: "SSG", inside: ["islands city picker"] },
  { path: "/photographers/:city", base: "ISR", inside: ["browser fetch shortlist hearts", "islands filters"] },
  { path: "/vendor/:slug", base: "CSR", inside: ["skeleton shell"] },
  { path: "/ideas/:slug", base: "SSG", inside: [] },
  { path: "/enquiry/:id", base: "CSR", inside: ["skeleton shell"] },
  { path: "/shortlist", base: "CSR", inside: ["skeleton shell"] },
  { path: "/book/:id/pay", base: "ISR", inside: [] },
  { path: "/dashboard/*", base: "CSR", inside: ["skeleton shell"] },
];

const routeOf = (path) => ROUTES.find((r) => r.path === path);
const isFile = (base) => base === "SSG" || base === "ISR";

function plan(r) {
  const shared = r.audience === "everyone";
  const base = shared ? (["rarely", "weekly"].includes(r.changes) ? "SSG" : "ISR") : r.from === "inside app" ? "CSR" : "SSR";
  const inside = [];
  if (base === "CSR") inside.push("skeleton shell");
  if (r.slow) inside.push(base === "SSR" ? `stream ${r.slow}` : `browser fetch ${r.slow}`);
  for (const part of [...(r.personal ?? []), ...(r.live ?? [])]) inside.push(`browser fetch ${part}`);
  if (r.exact) inside.push(`live check ${r.exact.join(" and ")}`);
  if (base !== "CSR" && r.widgets) inside.push(`islands ${r.widgets.join(" and ")}`);
  if (r.next) inside.push(`prefetch ${r.next}`);
  const cache = shared ? "public CDN" : base === "SSR" ? "private no-store" : "shell public";
  return { path: r.path, base, inside, cache };
}

function check(map) {
  const problems = [];
  for (const m of map) {
    const r = routeOf(m.path);
    if (r.from !== "inside app" && m.base === "CSR") problems.push(`${m.path} opens cold from ${r.from} but its first HTML is an empty shell`);
    if (isFile(m.base) && r.audience !== "everyone") problems.push(`${m.path} is personal but sits in a shared cache`);
    for (const part of r.personal ?? []) {
      if (isFile(m.base) && !m.inside.includes(`browser fetch ${part}`)) problems.push(`${m.path} bakes the ${part} into a file every visitor gets`);
    }
    if (r.exact && !m.inside.some((s) => s.startsWith("live check"))) problems.push(`${m.path} shows ${r.exact.join(" and ")} from a page that may be old`);
  }
  return problems;
}

function cost(map) {
  let renders = 0;
  let calls = 0;
  for (const m of map) {
    const r = routeOf(m.path);
    if (m.base === "SSR") renders += r.visits;
    if (m.base === "ISR") renders += r.edits;
    const fetches = m.inside.filter((s) => s.startsWith("browser fetch") || s.startsWith("live check")).length;
    calls += r.visits * (fetches + (m.base === "CSR" ? 1 : 0));
  }
  return { renders, calls };
}

const n = (x) => x.toLocaleString("en-US");
const MAP = ROUTES.map(plan);

console.log("Rendering map");
for (const m of MAP) {
  console.log(`  ${m.path.padEnd(22)}${m.base.padEnd(5)}${m.cache.padEnd(18)}${m.inside.join(" | ")}`);
}

for (const [name, map] of [["Quick draft", DRAFT], ["Rendering map", MAP]]) {
  const problems = check(map);
  console.log(`\nSeam check on the ${name.toLowerCase()}: ${problems.length} problems`);
  for (const p of problems) console.log(`  ${p}`);
}

const allSsr = cost(ROUTES.map((r) => ({ path: r.path, base: "SSR", inside: [] })));
const mapped = cost(MAP);
console.log(`\nVisits per day       ${n(ROUTES.reduce((s, r) => s + r.visits, 0))}`);
console.log(`                     server renders   browser API calls`);
console.log(`SSR on every route   ${n(allSsr.renders).padStart(14)}   ${n(allSsr.calls).padStart(17)}`);
console.log(`Rendering map        ${n(mapped.renders).padStart(14)}   ${n(mapped.calls).padStart(17)}`);
console.log(`Renders cut by about ${Math.round(allSsr.renders / mapped.renders)} times`);
```

Save the file as rendering_map.mjs and run `node rendering_map.mjs` in a terminal.

```plaintext
Rendering map
  /                     SSG  public CDN        browser fetch shortlist count | islands city picker
  /photographers/:city  ISR  public CDN        browser fetch shortlist hearts | islands filters | prefetch /vendor/:slug
  /vendor/:slug         ISR  public CDN        browser fetch shortlist heart | browser fetch free dates | islands gallery
  /ideas/:slug          SSG  public CDN        islands save button
  /enquiry/:id          SSR  private no-store  stream similar vendors | islands reply box
  /shortlist            CSR  shell public      skeleton shell | prefetch /book/:id/pay
  /book/:id/pay         CSR  shell public      skeleton shell | live check price and date
  /dashboard/*          CSR  shell public      skeleton shell

Seam check on the quick draft: 5 problems
  / bakes the shortlist count into a file every visitor gets
  /vendor/:slug opens cold from shared links but its first HTML is an empty shell
  /enquiry/:id opens cold from email links but its first HTML is an empty shell
  /book/:id/pay is personal but sits in a shared cache
  /book/:id/pay shows price and date from a page that may be old

Seam check on the rendering map: 0 problems

Visits per day       405,700
                     server renders   browser API calls
SSR on every route          405,700                   0
Rendering map                13,200             480,400
Renders cut by about 31 times
```

Here is what each part of the code does.

1. **ROUTES.** The page inventory with visits and traits for each route type.
2. **DRAFT.** The quick first map with a pattern and a few holes for each route.
3. **plan.** Picks the base from the traits and adds holes for personal and live and slow parts and widgets.
4. **check.** Runs the seam rules. Cold routes need server HTML. Personal data stays out of shared files. Exact values need a live check.
5. **cost.** Counts server renders per day and the small API calls the browser makes for the holes.

The draft made vendor profiles CSR because they had the most widgets. The check flags that because couples open those pages cold from shared links. It also catches the payment page sitting in a shared cache. The final map passes every rule. Now look at the trade off in the last lines. Server renders fall by about 31 times while small API calls rise. A JSON call for a heart costs far less than rendering a whole page.

Many frameworks let you write the finished map as config. Here is roughly how it looks in Nuxt. The isr rule needs a host that supports it.

```js
export default defineNuxtConfig({
  routeRules: {
    "/": { prerender: true },
    "/ideas/**": { prerender: true },
    "/photographers/**": { isr: 600 },
    "/vendor/**": { isr: 600 },
    "/shortlist": { ssr: false },
    "/book/**": { ssr: false },
    "/dashboard/**": { ssr: false },
  },
});
```

Try these changes yourself.

1. Change the vendor route so its audience is one user and watch the seam check complain.
2. Give the ideas route ten thousand edits a day and see whether it still deserves SSG.
3. Add a route for vendor search results with a filter in the URL and decide its traits.

---

## 8. Common Mistakes

These mistakes show up when a team picks patterns before it looks at its own routes.

- Choosing one pattern for the whole product because one important page needed it.
- Making a shared page SSR because one small block on it is live.
- Greeting the user by name in a shared layout on the server.
- Letting a CDN cache a page that holds one user's data.
- Trusting a price or a date from a cached page at the moment of payment.

---

## 9. Interview Questions

These questions check whether you can build and defend a rendering map.

| Question | Short Answer |
|---|---|
| What is a rendering map? | A list of route types with a base pattern and its holes and a caching choice. |
| Which traits decide the base pattern? | Who sees the route and how fresh its data must be and whether it is opened cold. |
| A shared page has one live block. What do you do? | Keep the page static or ISR and fetch that block in the browser. |
| Why is a personal greeting in the layout risky? | It makes the layout personal so every page under it must render per request. |
| How do you keep a cached price from causing a wrong charge? | Check the live price and date with the server at the payment step. |
| What cache rule suits a personal SSR page? | Private with no store so no shared cache keeps a copy. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Pick patterns per route type and never once for the whole product.
- Start with an inventory of routes and their traits.
- Who sees a route and how it is reached decide its base pattern.
- Slow parts and personal parts and widgets become holes inside the page.
- Check the seams such as the shared layout and values shown on two pages.
- Write the finished map as route config and a cache rule for each route.

The next lesson **Thinking in Components** starts the module on component architecture and shows how to break a screen into pieces with clear jobs.
