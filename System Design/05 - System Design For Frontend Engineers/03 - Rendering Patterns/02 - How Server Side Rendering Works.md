# How Server Side Rendering Works

*System Design For Frontend Engineers › Rendering Patterns*

Source: https://algorithmxlr8.io/frontend-system-design/how-server-side-rendering-works

In the last lesson the browser built the whole page. **Server side rendering** or SSR moves that first build to the server. On every request the server runs your components with that request's data and sends back finished HTML. The browser can paint real content the moment the HTML arrives. The JavaScript still downloads afterwards and takes over the page so it responds to taps. The user sees content sooner. In exchange the server does real work for every visit and the user waits while it happens.

![The browser asks for a product page. The server fetches the data for this request and renders the components into HTML. The browser paints the full page. The bundle then downloads and hydrates the page and taps start working](../images/how-server-side-rendering-works/overview.png)

*SSR sends finished HTML first and the code that makes it interactive second.*

This lesson follows one SSR request through the server and the browser and compares its timeline with CSR. It explains what SSR costs the server and how to keep the first byte fast. You will read how a jewellery brand in Thrissur moved its product pages to SSR and then nearly fell over on Akshaya Tritiya. A demo then models a rush of requests on one server process.

---

## 1. Understanding Server Side Rendering

These terms come up whenever a team talks about rendering on the server.

- **Server side rendering:** Running the page's components on the server for each request and sending the resulting HTML.
- **Request time data:** Anything that can differ per request such as the URL and cookies and headers. SSR can use all of it.
- **Render to string:** Turning a component tree into an HTML string on the server. React does this with `renderToString` and with newer streaming functions.
- **Time to first byte:** How long the browser waits for the first byte of the response. In SSR it includes the data fetching and the rendering.
- **Hydration:** The browser running the same components over the server HTML to attach event handlers. It gets its own lesson later in this module.
- **Embedded data:** The data used for the render placed in the page as JSON so the browser does not fetch it again.

> 💡 **Think of It Like This**
> 
> Think about a photo studio near the passport office. You sit on the stool and he clicks and edits and prints. Ten minutes later you walk out with a sheet of photos that are yours alone and ready to paste on the form.
> 
> Nobody else can use your photos so he makes a fresh set for every customer. On a quiet morning that is fine. On the last date for exam forms the queue goes out of the door because every set needs his time and his one printer.
> 
> The sheet needs one last step too. You can see every photo at once but you must cut along the lines before you can paste one.
> 
> **The studio is the server and your sheet is HTML rendered for one request. The queue on the last date is server load at peak traffic. Cutting along the lines is hydration. The page is visible at once but needs a little more work before it responds.**

---

## 2. What Happens on Each Request

Frameworks such as Next.js and Nuxt and SvelteKit hide these steps. Underneath they all do roughly the same thing.

1. **The request arrives.** The server reads the URL and cookies to know which page and which user.
2. **Data is fetched.** The server calls databases or internal APIs. These calls sit close to the data so they are usually faster than calls from a phone.
3. **Components render to HTML.** The same components the browser would run produce a string of markup.
4. **The response goes out.** The HTML carries the embedded data and a script tag for the bundle.
5. **The browser paints.** Real text and image tags are in the HTML so content appears without waiting for JavaScript.
6. **The bundle hydrates.** The code downloads and runs and attaches handlers to the existing DOM. Taps work from here on.

Stripped of any framework the server side looks like this small Node server.

```js
import { createServer } from "node:http";
import { renderToString } from "react-dom/server";
import App from "./App.js";

const safeJson = (data) => JSON.stringify(data).replace(/</g, "\\u003c");

createServer(async (req, res) => {
  const [product, rate] = await Promise.all([getProduct(req.url), getGoldRate(stateFrom(req))]);
  const html = renderToString(<App product={product} rate={rate} />);
  res.setHeader("Content-Type", "text/html; charset=utf-8");
  res.end(`<!doctype html><html><body>
<div id="root">${html}</div>
<script>window.__DATA__ = ${safeJson({ product, rate })}</script>
<script type="module" src="/assets/client-9b1e.js"></script>
</body></html>`);
}).listen(3000);
```

The browser picks up the embedded data and hydrates instead of rendering from scratch.

```js
import { hydrateRoot } from "react-dom/client";
import App from "./App.js";

hydrateRoot(document.getElementById("root"), <App {...window.__DATA__} />);
```

Notice `safeJson`. Data placed inside a script tag must have its angle brackets escaped. A product name that contains a closing script tag would otherwise break out and run as code.

---

## 3. The Timeline Compared With CSR

SSR changes which moments come early and which come late.

![First byte is fast in CSR and later in SSR because the server does work. First content comes after the bundle and data in CSR and as soon as the HTML arrives in SSR. The hero image is found early in SSR by the preload scanner. Taps work after mount in CSR and after hydration in SSR. CSR serves one static file per visit while SSR fetches and renders a page](../images/how-server-side-rendering-works/csr-vs-ssr.png)

*SSR trades a later first byte for much earlier content.*

Two rows deserve a closer look. Images are found early because the img tags sit in the HTML where the preload scanner sees them. In CSR those tags exist only after the data arrives. The other row is the gap between first content and working taps. The page looks ready but a tap during hydration may do nothing. A large bundle makes that gap longer.

---

## 4. What SSR Costs the Server

Every SSR request costs server time that a static file never needs. Three costs matter most.

- **The first byte waits for the slowest path.** If the server fetches four things one after another the user waits for all four before seeing anything.
- **Rendering blocks the process.** `renderToString` is synchronous. While one page renders that Node process cannot start rendering another. Under a rush renders queue up.
- **Personal HTML is hard to cache.** A page with the buyer's name or cart count inside it cannot be served from a shared CDN cache as one copy.

![Product photos and details and the gold rate for one state and the page layout are the same for every buyer. Name and saved address and cart count and recently viewed pieces differ per buyer](../images/how-server-side-rendering-works/cacheable.png)

*Render the left column on the server. Fetch the right column in the browser.*

A common answer is to render the parts that are the same for everyone on the server. The personal parts load in the browser after hydration. The server HTML can then be cached for a short time or at least built from cached data.

---

## 5. Keeping the First Byte Fast

Most slow SSR pages are slow for the same few reasons. These habits fix them.

1. **Fetch in parallel.** Start every independent request at once with `Promise.all`.
2. **Cache shared data.** Data that is the same for many requests such as a rate card can live in memory for a short time.
3. **Render only what the first screen needs.** Long review lists and related products can load in the browser after hydration.
4. **Give slow calls a time limit.** If an optional call is late render the page without that part instead of waiting.
5. **Cache whole pages when you can.** A page that is the same for every visitor can carry a `Cache-Control` header with `s-maxage` so a CDN serves it for a few seconds or minutes.

![A product page request starts three things at once. Product details take 120 ms and a stock check takes 100 ms and the gold rate comes from memory. Rendering the first screen takes 30 ms and the first byte goes out after about 150 ms](../images/how-server-side-rendering-works/ttfb.png)

*Only the slowest call and a short render delay the response.*

Streaming SSR goes one step further by sending the top of the page before slow parts finish. It has its own lesson later in this module.

> **Golden Rule**
> 
> In SSR the user sees nothing until the server finishes. Keep the work per request small and never fetch in a row what you can fetch at once.

---

## 6. A Real Story: The Gold Rate Page That Buckled on Akshaya Tritiya

Thrissur is one of the biggest centres of gold jewellery making in Kerala. A jewellery brand there sells chains and bangles and earrings online across South India. The price of each piece depends on the day's gold rate in the buyer's state plus making charges.

The first online store was client rendered. On phones the price and photo appeared after about four and a half seconds and many shoppers from Instagram ads left before that. Founder Sajan Varghese approved a move to SSR. Product pages now arrived with the price and photo already in the HTML. LCP on mobile dropped to about two seconds and sales from ads went up.

Then came Akshaya Tritiya. It is one of the biggest days for buying gold in India. Traffic jumped many times over within an hour of the morning rate change. Pages waited three seconds or more for the first byte and some requests timed out. Frontend developer Neethu Krishnan traced a single request on the server. It fetched the product and then the gold rate and then stock across showrooms and then all two hundred reviews one after another. Then it rendered every review into the HTML.

> 💡 **Step by Step**
> 
> - She started the product and stock and rate requests together with Promise.all.
> - She kept the gold rate for each state in memory for one minute since it changes only a few times a day.
> - She rendered the first three reviews on the server and loaded the rest in the browser when the shopper scrolled to them.
> - She moved the cart count out of the server HTML and fetched it after hydration.
> - She gave the stock call a 300 ms limit. If it was late the page showed Check availability instead of a number.

![Data fetching went from one call after the other to all calls at once. The gold rate went from fetched on every request to kept in memory for one minute. Reviews in the HTML went from all 200 to only the first three. Render time went from about 90 ms to about 30 ms. The first byte in the rush went from over 3 s to about 200 ms](../images/how-server-side-rendering-works/story.png)

*Same servers and same pages. Far less work per request.*

The next festival sale ran on the same servers without a single timeout. Buyers still saw the right price for their state because the cached rate was never more than a minute old.

---

## 7. Model a Rush in Code

This demo models one Node process serving twenty buyers who open a product page 40 ms apart. Data fetches wait on the network and do not block the process. Rendering is synchronous so only one page renders at a time.

The code needs Node.js 18 or newer and uses no packages.

```js
const REQUESTS = 20;
const GAP_MS = 40;

function fetchTime(fetches, parallel) {
  const times = fetches.map((f) => f.ms);
  return parallel ? Math.max(...times) : times.reduce((sum, ms) => sum + ms, 0);
}

function serve(title, { fetches, parallel, renderMs }) {
  const dataMs = fetchTime(fetches, parallel);
  let threadFreeAt = 0;
  let busyMs = 0;
  const ttfb = [];
  for (let i = 0; i < REQUESTS; i++) {
    const arrives = i * GAP_MS;
    const dataReady = arrives + dataMs;
    const start = Math.max(dataReady, threadFreeAt);
    const end = start + renderMs;
    threadFreeAt = end;
    busyMs += renderMs;
    ttfb.push(end - arrives);
  }

  const list = fetches.map((f) => `${f.name} ${f.ms}`).join(parallel ? " | " : " then ");
  console.log(title);
  console.log(`  data      ${list}  =  ${dataMs} ms ${parallel ? "in parallel" : "one after another"}`);
  console.log(`  render    ${renderMs} ms of synchronous work that blocks the Node event loop`);
  for (const i of [0, 4, 9, 14, 19]) console.log(`  request ${String(i + 1).padStart(2)}  arrives at ${String(i * GAP_MS).padStart(4)} ms  first byte after ${String(ttfb[i]).padStart(5)} ms`);
  console.log(`  slowest first byte ${Math.max(...ttfb)} ms\n`);
}

console.log(`${REQUESTS} buyers open a product page ${GAP_MS} ms apart on one server process\n`);

serve("A. Fetch everything in a row and render every review", {
  fetches: [{ name: "product", ms: 120 }, { name: "goldRate", ms: 80 }, { name: "stock", ms: 100 }, { name: "reviews", ms: 300 }],
  parallel: false,
  renderMs: 90,
});

serve("B. Same work with the fetches in parallel", {
  fetches: [{ name: "product", ms: 120 }, { name: "goldRate", ms: 80 }, { name: "stock", ms: 100 }, { name: "reviews", ms: 300 }],
  parallel: true,
  renderMs: 90,
});

serve("C. Parallel fetches and a cached gold rate and reviews loaded later in the browser", {
  fetches: [{ name: "product", ms: 120 }, { name: "goldRate", ms: 0 }, { name: "stock", ms: 100 }],
  parallel: true,
  renderMs: 30,
});
```

Save the file as ssr_rush.mjs and run `node ssr_rush.mjs` in a terminal.

```plaintext
20 buyers open a product page 40 ms apart on one server process

A. Fetch everything in a row and render every review
  data      product 120 then goldRate 80 then stock 100 then reviews 300  =  600 ms one after another
  render    90 ms of synchronous work that blocks the Node event loop
  request  1  arrives at    0 ms  first byte after   690 ms
  request  5  arrives at  160 ms  first byte after   890 ms
  request 10  arrives at  360 ms  first byte after  1140 ms
  request 15  arrives at  560 ms  first byte after  1390 ms
  request 20  arrives at  760 ms  first byte after  1640 ms
  slowest first byte 1640 ms

B. Same work with the fetches in parallel
  data      product 120 | goldRate 80 | stock 100 | reviews 300  =  300 ms in parallel
  render    90 ms of synchronous work that blocks the Node event loop
  request  1  arrives at    0 ms  first byte after   390 ms
  request  5  arrives at  160 ms  first byte after   590 ms
  request 10  arrives at  360 ms  first byte after   840 ms
  request 15  arrives at  560 ms  first byte after  1090 ms
  request 20  arrives at  760 ms  first byte after  1340 ms
  slowest first byte 1340 ms

C. Parallel fetches and a cached gold rate and reviews loaded later in the browser
  data      product 120 | goldRate 0 | stock 100  =  120 ms in parallel
  render    30 ms of synchronous work that blocks the Node event loop
  request  1  arrives at    0 ms  first byte after   150 ms
  request  5  arrives at  160 ms  first byte after   150 ms
  request 10  arrives at  360 ms  first byte after   150 ms
  request 15  arrives at  560 ms  first byte after   150 ms
  request 20  arrives at  760 ms  first byte after   150 ms
  slowest first byte 150 ms
```

Here is what each part of the code does.

1. **fetchTime.** Adds up fetch times when they run in a row and takes the longest one when they run in parallel.
2. **serve.** Makes each request wait for its data and then for the process to be free. It records when the HTML is ready.
3. **The three calls.** The original server and two improved versions.

Version A starts at 690 ms and gets worse with every buyer because each render takes 90 ms while buyers arrive every 40 ms. Version B saves 300 ms of fetching yet the queue still grows. Parallel fetching alone cannot fix a render that is slower than the arrival rate. Version C cuts the render to 30 ms and every buyer gets the first byte at 150 ms. Real servers run several processes and the numbers here are assumptions. The shape still holds because render time per request decides how much traffic one process can carry.

Try these changes yourself.

1. Change GAP_MS to 100 and see whether version B still builds a queue.
2. Put the reviews back into version C at 300 ms and see how much the first byte grows.
3. Raise REQUESTS to 100 and compare the slowest first byte in A and C.

---

## 8. Common Mistakes

These mistakes turn the speed gain of SSR into a long wait on the server.

- Fetching data on the server one call after another.
- Rendering long lists that the first screen never shows.
- Putting personal data in HTML that you also want a CDN to cache.
- Embedding JSON in a script tag without escaping it.
- Forgetting that the page cannot respond to taps until hydration finishes.
- Testing SSR with one request at a time and never under a rush.

---

## 9. Interview Questions

These questions check whether you understand what SSR gives and what it costs.

| Question | Short Answer |
|---|---|
| What is server side rendering? | The server runs the components for each request and sends finished HTML. The browser hydrates it afterwards. |
| Why does SSR usually improve LCP? | Content and image tags are in the HTML so the browser paints text early and finds the hero image at once. |
| Why can TTFB get worse with SSR? | The server must fetch data and render before it can send anything. |
| What is hydration? | The browser runs the same components over the server HTML to attach event handlers. |
| Why is a synchronous render risky under load? | It blocks the Node process so renders queue up when requests arrive faster than one render takes. |
| How do you keep SSR fast? | Fetch in parallel and cache shared data and render only the first screen and load personal parts in the browser. |
| Why escape JSON embedded in the page? | A value with a closing script tag could break out and run as code. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- SSR renders HTML on the server for every request.
- Content and images appear early because they sit in the HTML.
- TTFB grows with data fetching and render time.
- The page needs hydration before taps work.
- Synchronous rendering limits how many requests one process can serve.
- Fetch in parallel and cache shared data and keep personal parts out of cached HTML.

The next lesson **Static Site Generation at Build Time** moves the render even earlier. Pages are built once during deploy and served as plain files to everyone.
