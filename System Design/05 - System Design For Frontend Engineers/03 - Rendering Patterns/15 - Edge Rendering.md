# Edge Rendering

*System Design For Frontend Engineers › Rendering Patterns*

Source: https://algorithmxlr8.io/frontend-system-design/edge-rendering

Server side rendering usually happens in one place. Every request travels to one cloud region such as Mumbai for its HTML. That trip is short for someone in Pune and long for someone in New York because the request crosses an ocean and back. **Edge rendering** runs the same rendering code in many cities and answers each request from the location nearest the visitor. Whether the page really shows up sooner depends on where its data lives.

![One region builds HTML next to the data but far from the visitor. The edge builds it next to the visitor but its data calls may cross an ocean](../images/edge-rendering/overview.png)

*Edge rendering moves the renderer closer to the visitor. It does not move the data.*

This lesson places edge rendering among the other spots where a page can be built. It shows why distance to the data matters as much as distance to the visitor and what an edge runtime can run. You will read how a tour company in Agra made its page slower before making it faster. A demo then times three rendering plans for visitors in three cities.

---

## 1. Understanding Edge Rendering

These words come up in every discussion about rendering at the edge.

- **Edge location:** A small data centre in a city close to users.
- **Origin region:** The one cloud region where the main servers and the database live.
- **Edge rendering:** Running server side rendering at the edge location nearest each visitor instead of in the origin region.
- **Round trip:** The time for a message to reach a place and for the answer to come back.
- **Edge runtime:** The smaller JavaScript environment that edge platforms offer. It has web standard APIs but not everything that Node.js has.
- **Data locality:** How close the data a page needs sits to the code that renders it.
- **Request context:** What the request itself carries such as the URL and cookies and the language and country headers.

> 💡 **Think of It Like This**
> 
> Think about a biryani brand with one central kitchen and a dozen small cloud kitchens across a big city. Each cloud kitchen is ten minutes from your home and stocks rice and spices and the standard chicken biryani. Order the standard plate and it reaches you hot.
> 
> Now order the special mutton biryani. The marinated mutton is kept only at the central kitchen. If your nearby kitchen sends a rider there three times in a row your food comes later than if the central kitchen had cooked it. A smart cloud kitchen packs your rice and salad at once and asks for everything special in one trip.
> 
> **The cloud kitchen is the edge location and the central kitchen is the origin region with your data. Stocked rice and spices are the request context and deploy time data. Three rider trips are three data calls in a row. Packing what you can and making one trip is sending the shell first with one combined call.**

---

## 2. Where the HTML Gets Built

Every rendering pattern in this module answers one question. Where and when is the HTML made?

![The build machine gives static generation and the origin region gives classic SSR. The edge location gives edge rendering and the browser gives client rendering. Each knows different things when it runs](../images/edge-rendering/where.png)

*Four places to build HTML. Each one knows different things at the moment it runs.*

Edge rendering is still server side rendering. The same components produce the same HTML and hydration works the same way. Only the city where the HTML is built changes along with what that city can reach quickly.

| Place | When It Runs | Near the Visitor | Near the Data |
|---|---|---|---|
| Build machine | Once per deploy | Yes when the files are served from many cities | Only data known at build time |
| Origin region | On every request | Only for visitors close to that region | Yes |
| Edge location | On every request | Yes | Only data stored near the edge |
| Browser | After the JavaScript loads | It is the visitor's own device | No and every call crosses the network |

---

## 3. Why Distance Shows Up on the Page

A request and its answer both have to travel. The farther away the renderer sits the later the first byte arrives.

Mumbai and New York are about 12,500 km apart and light in optical fibre covers roughly 200,000 km each second. So a round trip between them cannot take less than about 125 ms even in theory. Real routes take longer.

Until that first byte arrives the visitor sees a blank tab or the old page. The preload scanner has nothing to scan and no CSS or image can be requested. Every later milestone sits on top of that wait. Cutting the distance to the renderer moves all of them earlier together.

A visitor near the region gains almost nothing from the edge. Someone on another continent can gain a lot. A page that is the same for everyone gains little because a prebuilt file is already fast.

---

## 4. The Data Is Still Far Away

Moving the renderer does not move the database. This is where most first attempts at edge rendering go wrong.

Say a page needs three pieces of data and fetches them one after another. In the region each call is a short hop to a database next door. At an edge location in London each call crosses back to Mumbai and returns. Three long trips in a row cost more than the one long trip the visitor saved.

![From the London edge three calls in a row to Mumbai push the HTML to about 505 ms. From the Mumbai region three local calls let it start at about 271 ms](../images/edge-rendering/waterfall.png)

*Three long trips from the edge cost more than the one long trip the edge saved.*

So a page should move to the edge only when its HTML can be built from things that are already close. These patterns help.

1. **Build from the request.** Language and country and a logged in flag and an experiment bucket arrive with the request for free.
2. **Use deploy time data.** Content that changes once a day can ship with the code or sit in a key value store the platform keeps near the edge.
3. **Send the shell first.** Stream the parts that need no far data straight away and let the slow part follow in the same response.
4. **Make one call instead of many.** Ask a small API in the origin region for everything in a single request so the long trip is paid once.
5. **Pin the route to the region.** Most platforms let a data heavy route run in a chosen region near its data.

![The London edge builds the shell from headers and deploy data and sends it at 25 ms. One combined call to Mumbai streams the slot times in at 190 ms](../images/edge-rendering/shell.png)

*The shell needs nothing far away so it leaves first.*

> **Golden Rule**
> 
> Render at the edge only what the edge can build from the request and from nearby data. Anything that needs the database belongs in one call or in the region.

---

## 5. What Code Can Run at the Edge

Edge platforms give up some power so that code can start fast in many cities. Their runtime is smaller than Node.js.

- It offers web standard APIs such as `fetch` and `Request` and `Response` and `URL` and streams and `crypto.subtle`.
- There is no file system. Packages that read files or need native Node.js modules often fail to build or fail at run time.
- Database drivers that open raw TCP connections may not work while clients that talk over HTTP usually work fine.
- Platforms cap the code size and the CPU time of each request.

This edge handler uses only web standard APIs. It sends the top of the page with the visitor's language and currency at once. Then it makes one call to the region and streams the slot list after it.

```js
import { CURRENCIES, TOUR, renderTop, renderSlots, renderBottom } from "./page.js";

export default {
  async fetch(request) {
    const country = request.headers.get("x-visitor-country") ?? "IN";
    const lang = (request.headers.get("accept-language") ?? "en-IN").split(",")[0];
    const money = CURRENCIES[country] ?? CURRENCIES.IN;
    const encoder = new TextEncoder();

    const stream = new ReadableStream({
      async start(controller) {
        controller.enqueue(encoder.encode(renderTop({ lang, money, tour: TOUR })));
        const res = await fetch(`https://api.example.com/slots?tour=sunrise&country=${country}`);
        const slots = await res.json();
        controller.enqueue(encoder.encode(renderSlots(slots, lang) + renderBottom()));
        controller.close();
      },
    });

    return new Response(stream, {
      headers: { "content-type": "text/html; charset=utf-8", "cache-control": "private, no-store" },
    });
  },
};
```

The header that carries the country depends on the platform. Vercel sends `x-vercel-ip-country` and Cloudflare exposes `request.cf.country`. Frameworks such as Next.js let a single route choose the edge runtime in its config. Notice the `cache-control` header too. The HTML now differs by country so no shared cache should store one copy for everyone.

- **A Good Fit for the Edge**: Pages built from the request and from deploy time data. A language or currency or experiment bucket picked per visitor.
- **Better Left in the Region**: Pages that need many database calls in a row. Routes that use Node.js only packages such as a PDF generator.

---

## 6. A Real Story: The Taj Tour Page That Got Slower Before It Got Faster

Agra receives visitors from all over the world for the Taj Mahal. A small tour company there sells sunrise tours and day trips with a guide and a car. Most bookings come from people in the United States and the United Kingdom who plan their trip weeks ahead on their phones.

The booking page was rendered with React in the Mumbai region. Founder Sameer Qureshi kept hearing that it sat blank for a long time in America. Prices also showed in rupees and then flashed to dollars because the page converted the currency in the browser after hydration.

Frontend developer Nupur Goyal moved the whole page to the edge runtime. Visitors in New York got a slower page than before. The page still made three calls in a row to the Mumbai API and each one now crossed the ocean. The route that built a PDF itinerary also failed because its package needed the Node.js file system.

> 💡 **Step by Step**
> 
> - She sorted the page into what needs live data and what does not. Only the sunrise slot times were truly live.
> - Tour text and seasonal prices moved into deploy time data that a scheduled build refreshed every morning with a currency table.
> - The edge read the country and language headers and wrote the price in the right currency straight into the HTML.
> - The page passed the same currency to the browser so hydration produced the same text and the flash disappeared.
> - She replaced the three calls with one small slots API in Mumbai. Its answer streamed into a section that kept a fixed height while it waited.
> - The PDF itinerary route stayed on Node.js in the Mumbai region.
> - She measured every change from test machines in London and New York.

![For a New York visitor first paint went from about 1.9 s in the region to about 2.4 s at the first edge attempt and then to about 0.9 s with the shell sent first](../images/edge-rendering/story.png)

*The edge helped only after the page stopped calling Mumbai three times in a row.*

Reading the country on the server would have fixed the currency flash in the region too. At the edge it became part of a shell that left at once. Bookings from the United States rose the next season. Sameer could not say how much of that came from speed alone but the complaints about a blank screen stopped.

---

## 7. Time Three Plans in Code

This demo models visitors in Mumbai and London and New York. It builds the edge shell from request headers alone and then times three plans for the tour page.

The code needs Node.js 18 or newer and uses no packages.

```js
const VISITORS = [
  { city: "Mumbai", country: "IN", lang: "en-IN", toRegionMs: 20, toEdgeMs: 15, edgeToRegionMs: 5 },
  { city: "London", country: "GB", lang: "en-GB", toRegionMs: 120, toEdgeMs: 15, edgeToRegionMs: 115 },
  { city: "New York", country: "US", lang: "en-US", toRegionMs: 210, toEdgeMs: 15, edgeToRegionMs: 200 },
];

const QUERY_MS = 40;
const LOCAL_HOP_MS = 2;
const FULL_RENDER_MS = 25;
const SHELL_RENDER_MS = 10;
const COMBINED_CALL_MS = 50;

const DEPLOY_DATA = {
  tour: "Sunrise tour with guide and car",
  priceInr: 4400,
  perInr: { IN: { code: "INR", symbol: "₹", rate: 1 }, GB: { code: "GBP", symbol: "£", rate: 1 / 110 }, US: { code: "USD", symbol: "$", rate: 1 / 88 } },
};

function renderShell(request) {
  const country = request.headers["x-visitor-country"] ?? "IN";
  const lang = request.headers["accept-language"].split(",")[0];
  const money = DEPLOY_DATA.perInr[country] ?? DEPLOY_DATA.perInr.IN;
  const price = Math.round(DEPLOY_DATA.priceInr * money.rate);
  return `<html lang="${lang}"> ${DEPLOY_DATA.tour} from ${money.symbol}${price} ${money.code}`;
}

function planRegion(v) {
  const work = 3 * (LOCAL_HOP_MS + QUERY_MS) + FULL_RENDER_MS;
  const firstByte = v.toRegionMs + work;
  return { firstByte, slots: firstByte };
}

function planEdgeInARow(v) {
  const work = 3 * (v.edgeToRegionMs + QUERY_MS) + FULL_RENDER_MS;
  const firstByte = v.toEdgeMs + work;
  return { firstByte, slots: firstByte };
}

function planEdgeShellFirst(v) {
  const firstByte = v.toEdgeMs + SHELL_RENDER_MS;
  const slots = firstByte + v.edgeToRegionMs + COMBINED_CALL_MS;
  return { firstByte, slots };
}

const PLANS = [
  ["A. Render in the Mumbai region with 3 data calls in a row", planRegion],
  ["B. Render at the edge with the same 3 calls going back to Mumbai", planEdgeInARow],
  ["C. Render the shell at the edge and stream one combined call", planEdgeShellFirst],
];

console.log("What the edge puts in the HTML before any data call");
for (const v of VISITORS) {
  const request = { headers: { "x-visitor-country": v.country, "accept-language": `${v.lang},en;q=0.8` } };
  console.log(`  ${v.city.padEnd(9)} ${renderShell(request)}`);
}
console.log();

const results = new Map();
for (const [label, plan] of PLANS) {
  console.log(label);
  for (const v of VISITORS) {
    const r = plan(v);
    results.set(`${label[0]}:${v.city}`, r);
    console.log(`  ${v.city.padEnd(9)} first byte ${String(r.firstByte).padStart(4)} ms   slot times on screen ${String(r.slots).padStart(4)} ms`);
  }
  console.log();
}

console.log("Fastest plan for the slot times");
for (const v of VISITORS) {
  const ranked = ["A", "B", "C"].map((k) => [k, results.get(`${k}:${v.city}`).slots]).sort((x, y) => x[1] - y[1]);
  const a = results.get(`A:${v.city}`).slots;
  const b = results.get(`B:${v.city}`).slots;
  console.log(`  ${v.city.padEnd(9)} plan ${ranked[0][0]} at ${ranked[0][1]} ms   plan B is ${b - a} ms slower than plan A`);
}
```

Save the file as edge_plans.mjs and run `node edge_plans.mjs` in a terminal.

```plaintext
What the edge puts in the HTML before any data call
  Mumbai    <html lang="en-IN"> Sunrise tour with guide and car from ₹4400 INR
  London    <html lang="en-GB"> Sunrise tour with guide and car from £40 GBP
  New York  <html lang="en-US"> Sunrise tour with guide and car from $50 USD

A. Render in the Mumbai region with 3 data calls in a row
  Mumbai    first byte  171 ms   slot times on screen  171 ms
  London    first byte  271 ms   slot times on screen  271 ms
  New York  first byte  361 ms   slot times on screen  361 ms

B. Render at the edge with the same 3 calls going back to Mumbai
  Mumbai    first byte  175 ms   slot times on screen  175 ms
  London    first byte  505 ms   slot times on screen  505 ms
  New York  first byte  760 ms   slot times on screen  760 ms

C. Render the shell at the edge and stream one combined call
  Mumbai    first byte   25 ms   slot times on screen   80 ms
  London    first byte   25 ms   slot times on screen  190 ms
  New York  first byte   25 ms   slot times on screen  275 ms

Fastest plan for the slot times
  Mumbai    plan C at 80 ms   plan B is 4 ms slower than plan A
  London    plan C at 190 ms   plan B is 234 ms slower than plan A
  New York  plan C at 275 ms   plan B is 399 ms slower than plan A
```

Here is what each part of the code does.

1. **VISITORS.** Round trip times from each city to the region and to its edge and from that edge to the region.
2. **DEPLOY_DATA.** Tour text and price and a currency table that ship with the code.
3. **renderShell.** Builds the top of the page from the country and language headers with no data call.
4. **planRegion.** Renders in Mumbai after three short local calls in a row.
5. **planEdgeInARow.** Renders at the edge after the same three calls travel back to Mumbai.
6. **planEdgeShellFirst.** Sends the shell at once and streams the result of one combined call.

In Mumbai plans A and B are almost equal because the edge sits next to the region. Plan B is 234 ms slower than plan A in London and 399 ms slower in New York. Plan C sends its first byte at 25 ms everywhere. Part of its win comes from one combined call and that change would help plan A too. The model leaves out connection setup and download time.

Try these changes yourself.

1. Add a visitor in Sydney with a round trip of 150 ms to Mumbai and compare the plans.
2. Run the three calls in plan B in parallel so it pays the long trip only once.
3. Raise COMBINED_CALL_MS to 300 and see when plan C stops winning for Mumbai.

---

## 8. Common Mistakes

These mistakes turn edge rendering into a slower page.

- Moving a page to the edge while it still makes several database calls in a row.
- Testing only from an office near the origin region where the edge makes no difference.
- Pulling a Node.js only package into a route that runs at the edge.
- Letting a shared cache store HTML that differs by country or by cookie.
- Rendering a page at the edge that is the same for everyone and could be prebuilt.

---

## 9. Interview Questions

These questions check whether you can reason about where the HTML should be built.

| Question | Short Answer |
|---|---|
| What is edge rendering? | Server side rendering that runs in the edge location nearest each visitor instead of one origin region. |
| Does the browser see anything different? | No. It receives normal HTML and hydrates it the same way. |
| When can edge rendering make a page slower? | When the edge must make several calls in a row to data that lives in a far region. |
| What can the edge use at no extra cost? | The request itself such as the URL and cookies and the language and country headers. |
| How do you keep data calls from hurting? | Send the shell first and fetch the live part with one combined call or keep the route in the region. |
| What cannot run in an edge runtime? | Code that needs the file system or native Node.js modules. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Edge rendering is server side rendering done in a city near the visitor.
- Distance to the renderer delays the first byte and everything after it.
- Distance to the data still matters and calls in a row multiply it.
- Build at the edge from the request and from deploy time data.
- Stream the shell first and fetch live data with one call.
- Keep data heavy and Node.js only routes in the region.

The next lesson **Prerendering and Speculation Rules** shows how the browser can build the next page before the user even taps the link.
