# Server Side Composition

*System Design For Frontend Engineers › Micro Frontends*

Source: https://algorithmxlr8.io/frontend-system-design/server-side-composition

**Web Components as Integration Layer** joined team apps inside the browser. Server side composition joins them earlier. A server or edge layer fetches an HTML fragment from each team service and stitches one page. The browser gets finished HTML.

![The browser asks for a page and a composer reads a layout template then pulls fragments from the product team and the reviews team and sends one stitched page](../images/server-side-composition/overview.png)

*Teams send fragments and the composer stitches one page.*

This lesson covers where stitching happens and how fragments bring their own scripts. Then timeouts and streaming and caching. Then the honest trade offs.

---

## 1. Understanding the Terms

A few words appear again and again in this pattern.

- **Fragment:** A piece of HTML that one team renders and serves from its own endpoint.
- **Layout template:** The page skeleton with named slots where fragments go.
- **Composer:** The service that fetches fragments and fills the slots.
- **ESI:** Edge Side Includes. A markup tag that a CDN replaces with fetched content.
- **Fallback:** Small HTML used when a fragment is late or broken.
- **TTL:** How long a cached fragment stays fresh.

> 💡 **Think of It Like This**
> 
> Think of a sweet shop in an Indian market during Diwali. One karigar makes kaju katli and another fries jalebi and a third makes peda.
> 
> The counter man packs one box from all three trays before handing it over. If the jalebi batch is late he adds an extra peda and does not keep you waiting.
> 
> **Each karigar is a team service. The counter man is the composer and the box is the stitched page.**

---

## 2. Where the Stitching Happens

The idea is old and has four common homes.

![A two column grid pairing Server Side Includes and Edge Side Includes and a layout server and an edge worker with the way each one stitches fragments](../images/server-side-composition/where.png)

*Stitching can run on a web server or a CDN or a layout service or an edge worker.*

Server Side Includes is the oldest form. Nginx reads an include directive and pulls in another response. ESI moves this to a CDN like Varnish or Akamai.

```html
<div class="reviews-slot">
  <esi:include src="https://reviews.internal/fragment?sku=VASE-07" />
</div>
```

A layout server is a small Node service. Zalando built Tailor and Finn.no built Podium for this job. Edge workers on Cloudflare use an `HTMLRewriter` API that streams the template and swaps each slot element as it passes.

---

## 3. Fragments Bring Their Own Assets

A fragment is more than markup.

Each fragment response also lists the CSS and JS files it needs. Podium calls this a manifest. Tailor reads a Link header. The composer moves the styles into the head and the scripts to the end of the body. In the browser each fragment script hydrates only its own slot. The **How Server Side Rendering Works** lesson explained hydration and it now applies per fragment.

| Fragment part | Who owns it |
|---|---|
| HTML markup | The team service renders it on each request. |
| CSS file link | The team ships it and the composer places it in the head. |
| JS file link | The team ships it and it hydrates only its slot. |
| Fallback HTML | The team writes it and the composer stores it. |

---

## 4. Timeouts and Fallbacks per Fragment

One slow team must never hold the whole page.

The composer starts every fragment call at once. Each call gets its own deadline such as 300 ms. A fragment that misses it is replaced with its fallback. The product block may get a longer deadline.

![The composer starts all calls and checks if each fragment returns before its timeout then inserts either the real HTML or a fallback and ships the page](../images/server-side-composition/timeout.png)

*Each fragment gets a deadline and a fallback.*

> **Golden Rule**
> 
> Golden Rule: Every fragment has a timeout and a fallback. The page waits for the slowest fragment it cannot live without and no longer.

---

## 5. Streaming in Order of Importance

Waiting for every fragment before sending a byte wastes time.

The **Streaming SSR and Suspense** lesson showed HTML flushing in chunks. A composer does the same. It flushes the head and header first so the browser starts fetching CSS. Then it sends the product block. Reviews and recommendations stream last.

---

## 6. Caching Each Fragment

Fragments change at different speeds so each one gets its own TTL.

![A two column grid pairing the header and product details and reviews and the cart with cache rules from many minutes down to never shared](../images/server-side-composition/cache.png)

*Shared fragments are cached and personal ones are fetched for each user.*

A cart or a greeting is personal and must never land in a shared cache. Keep personal fragments small so most of the page stays cacheable.

---

## 7. A Real Story: The Bidriware Page That Waited for Reviews

Bidar in north Karnataka is known for Bidriware. Craftsmen inlay silver wire on blackened metal. A local startup sells these pieces online.

Founder Irfan Quadri split the store between three teams. Developer Shweta Kamthane built a layout server that stitched product and reviews and cart fragments. During a festival sale the reviews service slowed and every page took almost two seconds.

> 💡 **Step by Step**
> 
> - Lead Santosh Nagmarpalli gave each fragment a 300 ms timeout.
> - Shweta wrote a fallback that said reviews would load shortly.
> - Santosh then spotted one buyer's name in another buyer's cart.
> - Shweta marked the cart fragment private and moved shared ones to the CDN.
> - The team noticed React loading three times and moved it into one shared file.

![The Bidriware store added a timeout for reviews and made the cart private and loaded one shared copy of React](../images/server-side-composition/story.png)

*Three fixes made the stitched page fast and safe.*

Product pages dropped back under 400 ms and the cart leak never returned.

---

## 8. Simulating a Composer in Node

This script fakes four fragment services with set latencies and fake time. Reviews are slow on the first call. Node.js 18 is enough.

```js
const template = [
  "<html><body>",
  "  {{header}}",
  "  {{product}}",
  "  {{reviews}}",
  "  {{cart}}",
  "</body></html>",
].join("\n");

const services = {
  header: { latencies: [40, 40], shared: true, ttl: 300000, html: (u) => "<header>Bidri Bazaar</header>" },
  product: { latencies: [120, 120], shared: true, ttl: 60000, html: (u) => "<main>Bidri vase Rs 2400</main>" },
  reviews: { latencies: [900, 180], shared: true, ttl: 120000, html: (u) => "<section>4.6 stars from 212 buyers</section>" },
  cart: { latencies: [60, 60], shared: false, ttl: 0, html: (u) => `<aside>Cart of ${u}: 2 items</aside>` },
};

const fallbacks = {
  reviews: "<section>Reviews are loading later</section>",
};

const TIMEOUT_MS = 300;
const cache = new Map();
const calls = { header: 0, product: 0, reviews: 0, cart: 0 };

function fetchFragment(name, user, now) {
  const svc = services[name];
  const key = svc.shared ? name : `${name}:${user}`;
  const hit = cache.get(key);
  if (hit && hit.expires > now) {
    return { name, html: hit.html, ms: 0, source: "cache" };
  }
  const latency = svc.latencies[calls[name]];
  calls[name] += 1;
  if (latency > TIMEOUT_MS) {
    return { name, html: fallbacks[name] || "", ms: TIMEOUT_MS, source: `fallback after ${TIMEOUT_MS} ms` };
  }
  const html = svc.html(user);
  if (svc.shared) cache.set(key, { html, expires: now + svc.ttl });
  return { name, html, ms: latency, source: "service" };
}

function compose(label, user, now) {
  const results = Object.keys(services).map((name) => fetchFragment(name, user, now));
  let page = template;
  for (const r of results) page = page.replace(`{{${r.name}}}`, r.html);
  const total = Math.max(...results.map((r) => r.ms));
  console.log(`=== ${label} for ${user} at t=${now / 1000}s ===`);
  for (const r of results) {
    console.log(`${r.name.padEnd(8)} ${String(r.ms).padStart(4)} ms  ${r.source}`);
  }
  console.log(`page ready in ${total} ms`);
  console.log(page);
  console.log("");
}

compose("Request 1", "asha", 0);
compose("Request 2", "ravi", 30000);
console.log(`service calls: ${JSON.stringify(calls)}`);
```

Save it as composer.mjs and run `node composer.mjs` to see this output.

```plaintext
=== Request 1 for asha at t=0s ===
header     40 ms  service
product   120 ms  service
reviews   300 ms  fallback after 300 ms
cart       60 ms  service
page ready in 300 ms
<html><body>
  <header>Bidri Bazaar</header>
  <main>Bidri vase Rs 2400</main>
  <section>Reviews are loading later</section>
  <aside>Cart of asha: 2 items</aside>
</body></html>

=== Request 2 for ravi at t=30s ===
header      0 ms  cache
product     0 ms  cache
reviews   180 ms  service
cart       60 ms  service
page ready in 180 ms
<html><body>
  <header>Bidri Bazaar</header>
  <main>Bidri vase Rs 2400</main>
  <section>4.6 stars from 212 buyers</section>
  <aside>Cart of ravi: 2 items</aside>
</body></html>

service calls: {"header":1,"product":1,"reviews":2,"cart":2}
```

The first page shipped at the 300 ms deadline with a fallback. The second reused the cached header and product.

---

## 9. Pros and Cons

This pattern trades browser work for server work.

| Pros | Cons |
|---|---|
| Fast first paint because HTML arrives ready. | A composer or edge setup to run and monitor. |
| Search engines read full content. | Teams are coupled to one shared layout. |
| Content shows even without client JS. | Local development needs every fragment running. |
| Each team deploys its fragment alone. | Duplicate framework code if each fragment hydrates its own. |

---

## 10. Common Mistakes

These mistakes show up in most first attempts.

- **No timeout per fragment.** The slowest team sets the page speed.
- **Caching personal fragments.** One user sees another user's data.
- **One TTL for everything.** Either prices go stale or the cache does nothing.
- **Each fragment bundling React.** The browser downloads the framework many times.
- **No local stub for fragments.** Developers cannot run the page on a laptop.

---

## 11. Interview Questions

These come up when an interviewer asks how teams share one server rendered page.

| Question | Short Answer |
|---|---|
| What is server side composition? | A server or edge layer stitches team fragments into one page. |
| What is ESI? | A CDN tag that is replaced with fetched fragment content. |
| How do you stop one slow fragment? | A timeout per fragment with fallback HTML. |
| How do you cache a page with a cart? | Cache shared fragments and fetch personal ones per user. |
| What is the main cost? | Server infrastructure and coupling to one layout. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- A composer fetches team fragments and stitches one page before the browser sees it.
- SSI and ESI and layout servers and edge workers can all do the stitching.
- Fragments list their own CSS and JS and hydrate only their slot.
- Give every fragment a timeout and a fallback.
- Stream fragments in order of importance.
- Cache shared fragments with their own TTL and never cache personal ones.
- Watch for duplicate framework code across fragments.

The next lesson **App Shell for Micro Frontends** looks at the frame that holds every team app together.
