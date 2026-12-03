# Incremental Static Regeneration

*System Design For Frontend Engineers › Rendering Patterns*

Source: https://algorithmxlr8.io/frontend-system-design/incremental-static-regeneration

The last lesson ended with a problem. Static pages are fast and cheap but a full build renders every page again even when one word changed. A site with tens of thousands of pages cannot rebuild every time a price moves. **Incremental static regeneration** or ISR keeps pages as static files in a cache and refreshes them one at a time. Each page gets a time limit. Once it passes the next visitor still gets the cached page at once while the server builds a fresh copy in the background. Pages skipped at deploy are built when first requested and then cached. The name comes from Next.js. Other frameworks offer the same idea under other names.

![A request arrives for a listing page. If the page is not in the cache it is rendered now and cached. If it is cached and younger than the revalidate time the cached page is served. If it is older the cached page is served and rebuilt in the background](../images/incremental-static-regeneration/overview.png)

*Every visitor gets a cached page at once. Old pages refresh behind the scenes.*

This lesson explains how ISR answers each request and how pages get built on their first visit. It covers on demand revalidation and the traps that come with serving a page that may be old. You will read how a used bike marketplace in Patna cut a two and a half hour build to six minutes and stopped showing sold bikes. A demo then replays a day of visits and edits with and without on demand revalidation.

---

## 1. Understanding Incremental Static Regeneration

These terms come up whenever a team talks about refreshing static pages.

- **Incremental static regeneration:** Serving pages as cached static files and regenerating each one on its own when it gets old or when its data changes.
- **Revalidate time:** How many seconds a generated page counts as fresh. In Next.js it is set with a `revalidate` value.
- **Stale page:** A cached page past its revalidate time. It is still served while a fresh copy is built.
- **Background regeneration:** Building the fresh copy after the response has gone out so no visitor waits for it.
- **On demand revalidation:** Telling the framework that one page is out of date right after its data changes instead of waiting for the timer.
- **First request generation:** Building a page that was skipped at deploy when someone first asks for it and then caching it.

> 💡 **Think of It Like This**
> 
> Think about a busy darshini in Bengaluru at breakfast time. Idlis are steamed in batches and kept in a hot box at the counter. Every plate comes straight from the box so nobody waits.
> 
> The cook follows one rule. A batch older than twenty minutes should be replaced. When an order comes in after that the counter man still hands over a plate from the box at once. Then he shouts to the kitchen and a fresh batch goes into the steamer for the next customers. In the quiet hours after lunch nobody orders so nothing is steamed at all.
> 
> If the owner changes the chutney recipe he does not wait twenty minutes. He asks for a fresh batch right away. A dish nobody has ordered yet today is made only when the first person asks for it.
> 
> **The hot box is the ISR cache and each batch is a generated page. Twenty minutes is the revalidate time. The plate from an old batch is the stale page served while a fresh one is built. The new chutney is on demand revalidation. The first order of a new dish is a page built on its first request.**

---

## 2. How a Request Is Answered

Every request for an ISR page follows the same short path.

![At deploy the page is built with a price of Rs 68,000. At 120 s the seller cuts the price to Rs 64,000. At 200 s a visitor still gets the cached page with the old price. At 330 s a visitor gets the old page and starts a rebuild. At 340 s the next visitor gets the fresh page with Rs 64,000](../images/incremental-static-regeneration/timeline.png)

*One listing with a revalidate time of 300 seconds.*

The important detail is who pays for the rebuild. Nobody does. The visitor who finds an old page still gets an instant response with the old content. The fresh copy is ready for whoever comes next.

One more thing follows. The timer only starts a rebuild when a request arrives. A page with no visitors is never rebuilt by the timer and can be far older than its revalidate time when someone finally opens it.

---

## 3. Building Pages on First Visit

ISR does not need every page at deploy. A common split is to build the most visited pages ahead and leave the long tail for its first visitor.

![The 1,000 most viewed listings are built at deploy. The other 24,000 listings are built when someone first opens them. Any page past ten minutes is rebuilt in the background on its next visit. A page the seller edited is rebuilt right after the edit](../images/incremental-static-regeneration/paths.png)

*Deploys stay small because most pages are built only when someone needs them.*

In the Next.js App Router a page sets its revalidate time and lists the pages to build ahead. Any other id is rendered on its first request and then cached because `dynamicParams` is on unless you turn it off.

```js
import { notFound } from "next/navigation";

export const revalidate = 600;

export async function generateStaticParams() {
  const popular = await api.getMostViewedListings(1000);
  return popular.map((bike) => ({ id: bike.id }));
}

export default async function BikePage({ params }) {
  const { id } = await params;
  const bike = await api.getListing(id);
  if (!bike) notFound();
  return <Listing bike={bike} />;
}
```

The first visitor to a page that was not built ahead waits for one server render. Every visitor after that gets the cached file.

---

## 4. On Demand Revalidation

A timer is a guess about how often data changes. When your own system knows the moment data changed it can say so directly.

![The seller marks the bike sold. The listings API saves the change and calls the revalidate endpoint. The cached page is marked out of date and the next visitor sees the bike as sold](../images/incremental-static-regeneration/ondemand.png)

*The system that changed the data tells the cache at once.*

```js
import { revalidatePath } from "next/cache";

export async function POST(request) {
  const { id, secret } = await request.json();
  if (secret !== process.env.REVALIDATE_SECRET) {
    return new Response("Forbidden", { status: 403 });
  }
  revalidatePath(`/bikes/${id}`);
  return Response.json({ revalidated: true });
}
```

The secret stops strangers from forcing rebuilds of your pages. Next.js also offers `revalidateTag` to refresh every page that used data with a given tag. Keep the timer as a safety net in case an on demand call is ever missed.

---

## 5. What to Watch Out For

Serving a page that may be old is a deliberate trade. These are the places where it bites.

| Trap | What Happens | What to Do |
|---|---|---|
| A quiet page gets a visitor | The first visitor after days of silence sees a page that is days old | Revalidate on demand when the data changes |
| An action relies on the page | A buyer acts on a price or status that has since changed | Check live data on the server when the action happens |
| Personal content | The cached page is shared by every visitor | Load personal parts in the browser |
| A rebuild fails | The old page keeps being served | Log and alert on failed regenerations |
| Several servers | Each one can keep its own cache when you host it yourself | Use a shared cache or a platform that handles it |
| A plain static export | Files on a bucket cannot regenerate themselves | Run ISR on a Node server or a platform that supports it |

> **Golden Rule**
> 
> Treat an ISR page as a fast and slightly old picture of the data. Anything that costs the user money must check live data at the moment of action.

---

## 6. A Real Story: The Sold Bikes That Kept Getting Calls

Patna is the largest city in Bihar and a busy market for used motorcycles and scooters. A startup there lists bikes from dealers and owners across the state. At any time it has about twenty five thousand live listings. Most buyers arrive from search and browse on their phones.

The site began as a fully static build that ran every night. At about a third of a second per page the build took close to two and a half hours. A bike sold in the morning stayed on the site all day and sellers got calls about bikes they no longer had. New listings appeared only the next morning. The team then tried rendering every page on the server. Listings were always fresh but the evening rush pushed response times up and the server bill nearly tripled.

Founder Rakesh Ranjan asked frontend developer Shivani Jha to find a middle path.

> 💡 **Step by Step**
> 
> - She built only the thousand most viewed listings at deploy and let every other listing build on its first visit.
> - She set a revalidate time of ten minutes as a safety net for every listing page.
> - She made the listings API call a revalidate endpoint whenever a seller changed a price or marked a bike sold.
> - She kept the seller's phone number off the cached page. The call button asked the API for live status first and showed the number only if the bike was still for sale.
> - She logged every failed regeneration so a broken page would not sit unnoticed.

![With a nightly full build deploys took about 2.5 hours and new listings went live the next morning. Sold bikes disappeared after the nightly build and the number was printed on the page. With ISR deploys take about 6 minutes and new listings go live the first time someone opens them. Sold bikes disappear within seconds and the call button checks live status before the number shows](../images/incremental-static-regeneration/story.png)

*Fresh where it matters and static for the rest.*

Deploys now take about six minutes. A new listing is live the moment someone opens it. A bike marked sold changes on its page within seconds. Most visits are still served from the cache so the evening rush barely moves the servers. Calls about sold bikes fell to almost nothing.

---

## 7. Replay a Day of Visits in Code

This demo models the ISR cache for two listings with a virtual clock and a revalidate time of 300 seconds. The first listing is built at deploy and the second waits for its first visitor. The same day of visits and edits runs twice.

The code needs Node.js 18 or newer and uses no packages.

```js
const REVALIDATE_S = 300;
const RENDER_S = 1;
const DAY = 86400;

const rupees = (n) => `₹${n.toLocaleString("en-IN")}`;
const clock = (s) => (s >= DAY ? `${Math.floor(s / DAY)}d ${s % DAY}s` : `${s}s`);
const age = (s) => (s >= DAY ? `${(s / DAY).toFixed(1)} days` : `${s}s`).padStart(8);

function run(title, onDemand) {
  const db = {
    "/bikes/101": { name: "Pulsar 150 from 2021", price: 68000, sold: false },
    "/bikes/2077": { name: "Activa 6G from 2022", price: 54000, sold: false },
  };
  const cache = new Map();
  const pending = [];

  const render = (path) => {
    const bike = db[path];
    return bike.sold ? `${bike.name} SOLD` : `${bike.name} ${rupees(bike.price)}`;
  };
  const regenerate = (path, now) => pending.push({ path, html: render(path), readyAt: now + RENDER_S });
  const settle = (now) => {
    for (const job of pending.splice(0)) {
      if (job.readyAt <= now) cache.set(job.path, { html: job.html, builtAt: job.readyAt });
      else pending.push(job);
    }
  };

  const visit = (now, path) => {
    settle(now);
    const entry = cache.get(path);
    if (!entry) {
      const html = render(path);
      cache.set(path, { html, builtAt: now + RENDER_S });
      return `${path.padEnd(12)} MISS   built on this visit ${html}`;
    }
    const old = now - entry.builtAt;
    if (old < REVALIDATE_S) return `${path.padEnd(12)} HIT    page ${age(old)} old   ${entry.html}`;
    regenerate(path, now);
    return `${path.padEnd(12)} STALE  page ${age(old)} old   ${entry.html} and a rebuild starts`;
  };

  const edit = (now, path, change, note) => {
    settle(now);
    Object.assign(db[path], change);
    if (onDemand) regenerate(path, now);
    return `${path.padEnd(12)} EDIT   ${note}${onDemand ? " and revalidatePath runs" : ""}`;
  };

  cache.set("/bikes/101", { html: render("/bikes/101"), builtAt: 0 });

  const timeline = [
    [60, (t) => visit(t, "/bikes/101")],
    [120, (t) => edit(t, "/bikes/101", { price: 64000 }, "seller cuts the price to ₹64,000")],
    [200, (t) => visit(t, "/bikes/101")],
    [330, (t) => visit(t, "/bikes/101")],
    [340, (t) => visit(t, "/bikes/101")],
    [400, (t) => visit(t, "/bikes/2077")],
    [500, (t) => edit(t, "/bikes/2077", { sold: true }, "owner marks the scooter sold")],
    [520, (t) => visit(t, "/bikes/2077")],
    [3 * DAY + 600, (t) => visit(t, "/bikes/2077")],
    [3 * DAY + 610, (t) => visit(t, "/bikes/2077")],
  ];

  console.log(title);
  console.log("  deploy       /bikes/101 is built ahead and /bikes/2077 waits for its first visitor");
  for (const [t, step] of timeline) console.log(`  ${clock(t).padEnd(11)}  ${step(t)}`);
  console.log("");
}

run(`A. Timer only with revalidate set to ${REVALIDATE_S} seconds`, false);
run("B. Timer plus on demand revalidation whenever a seller edits", true);
```

Save the file as isr_day.mjs and run `node isr_day.mjs` in a terminal.

```plaintext
A. Timer only with revalidate set to 300 seconds
  deploy       /bikes/101 is built ahead and /bikes/2077 waits for its first visitor
  60s          /bikes/101   HIT    page      60s old   Pulsar 150 from 2021 ₹68,000
  120s         /bikes/101   EDIT   seller cuts the price to ₹64,000
  200s         /bikes/101   HIT    page     200s old   Pulsar 150 from 2021 ₹68,000
  330s         /bikes/101   STALE  page     330s old   Pulsar 150 from 2021 ₹68,000 and a rebuild starts
  340s         /bikes/101   HIT    page       9s old   Pulsar 150 from 2021 ₹64,000
  400s         /bikes/2077  MISS   built on this visit Activa 6G from 2022 ₹54,000
  500s         /bikes/2077  EDIT   owner marks the scooter sold
  520s         /bikes/2077  HIT    page     119s old   Activa 6G from 2022 ₹54,000
  3d 600s      /bikes/2077  STALE  page 3.0 days old   Activa 6G from 2022 ₹54,000 and a rebuild starts
  3d 610s      /bikes/2077  HIT    page       9s old   Activa 6G from 2022 SOLD

B. Timer plus on demand revalidation whenever a seller edits
  deploy       /bikes/101 is built ahead and /bikes/2077 waits for its first visitor
  60s          /bikes/101   HIT    page      60s old   Pulsar 150 from 2021 ₹68,000
  120s         /bikes/101   EDIT   seller cuts the price to ₹64,000 and revalidatePath runs
  200s         /bikes/101   HIT    page      79s old   Pulsar 150 from 2021 ₹64,000
  330s         /bikes/101   HIT    page     209s old   Pulsar 150 from 2021 ₹64,000
  340s         /bikes/101   HIT    page     219s old   Pulsar 150 from 2021 ₹64,000
  400s         /bikes/2077  MISS   built on this visit Activa 6G from 2022 ₹54,000
  500s         /bikes/2077  EDIT   owner marks the scooter sold and revalidatePath runs
  520s         /bikes/2077  HIT    page      19s old   Activa 6G from 2022 SOLD
  3d 600s      /bikes/2077  STALE  page 3.0 days old   Activa 6G from 2022 SOLD and a rebuild starts
  3d 610s      /bikes/2077  HIT    page       9s old   Activa 6G from 2022 SOLD
```

Here is what each part of the code does.

1. **render.** Builds the page text from the current data.
2. **visit.** Builds a missing page on the spot. It serves a fresh page as a HIT and an old page as STALE with a rebuild queued.
3. **regenerate and settle.** A rebuild takes one second. It lands in the cache only once it has finished.
4. **edit.** Changes the data. In version B it also queues a rebuild right away like an on demand call.

In version A the price cut at 120 s stays hidden until the visit at 330 s starts a rebuild. The scooter is worse. Nobody opens its page for three days so the first visitor after that sees it for sale long after it sold. In version B both edits show up on the very next visit. The day three visit is still marked STALE because of the timer but its content is already correct.

Try these changes yourself.

1. Set REVALIDATE_S to 60 and see how version A changes.
2. Remove the visit at 330 s and see how long the old price survives.
3. Make one rebuild fail and confirm the old page keeps being served.

---

## 8. Common Mistakes

These mistakes come from forgetting that every ISR page may be a little old.

- Picking a revalidate time without asking how fast the data really changes.
- Relying on the timer alone for data that must update quickly.
- Letting a cached page decide a price or a stock level at checkout.
- Baking personal data into pages that every visitor shares.
- Leaving the revalidate endpoint open without a secret.
- Expecting ISR to work on a plain static export.

---

## 9. Interview Questions

These questions check whether you can explain ISR and its trade offs.

| Question | Short Answer |
|---|---|
| What is incremental static regeneration? | Static pages in a cache that are regenerated one at a time when they get old or when their data changes. |
| What does a visitor get when a page is past its revalidate time? | The old page at once. A fresh copy is built in the background for later visitors. |
| How are pages that were not built at deploy handled? | They are rendered on the first request and then cached. |
| Why add on demand revalidation? | Data changes show up right away instead of waiting for the timer and a visit. |
| Can an ISR page be older than its revalidate time? | Yes. The rebuild only starts when someone visits so a quiet page can be days old. |
| How do you stop a stale page causing a wrong action? | Check live data on the server at the moment of the action. |
| How does ISR help a site with many pages? | Deploys build only a small set of pages and the rest are built and refreshed when needed. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- ISR serves cached static pages and refreshes them one at a time.
- An old page is served once more while a fresh copy builds in the background.
- Pages skipped at deploy are built on their first visit.
- On demand revalidation refreshes a page when its data changes.
- A quiet page can be much older than its revalidate time.
- Live checks protect actions such as calls and payments.

The next lesson **CSR vs SSR vs SSG vs ISR** puts all four patterns side by side so you can pick the right one for each page in a design round.
