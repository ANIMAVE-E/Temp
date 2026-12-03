# Streaming SSR and Suspense

*System Design For Frontend Engineers › Rendering Patterns*

Source: https://algorithmxlr8.io/frontend-system-design/streaming-ssr-and-suspense

Classic server rendering has one weak spot. The server cannot send a single byte of HTML until every piece of data for the page has arrived. One slow call holds back the whole page. **Streaming SSR** sends the HTML in pieces over one response instead. The browser paints the top of the page at once and the slow parts slide into place later. **Suspense** is how React marks which parts may arrive late and what to show in the meantime.

![A houseboat page request gets a shell with photos and skeletons at 0.2 s. Reviews slide in at 1 s and rooms at 2.5 s. Then the response ends](../images/streaming-ssr-and-suspense/overview.png)

*One response that arrives in pieces.*

This lesson explains why classic SSR waits and how a streamed response works. It shows where to place Suspense boundaries and what changes once the status leaves early. You will read how a houseboat booking site in Srinagar cut its blank screen from over two seconds to a fifth of a second. A demo then compares a classic response with three streamed ones.

---

## 1. Understanding Streaming SSR and Suspense

These terms come up in every conversation about streamed pages.

- **Streaming SSR:** Server rendering where the HTML is sent in several pieces over one response. The browser paints each piece as it arrives.
- **Chunk:** One piece of a streamed response.
- **Shell:** The first chunk. It holds the layout and everything that does not wait on slow data. The fallbacks sit in it too.
- **Suspense boundary:** A `<Suspense>` component that marks part of the tree as allowed to arrive later.
- **Fallback:** What a boundary shows until its real content is ready. Usually a skeleton the same size as that content.
- **Out of order streaming:** Sending each boundary as soon as it is ready even when one higher up the page is still waiting.

> 💡 **Think of It Like This**
> 
> Think about an Onam sadhya served on a banana leaf. Every dish has a fixed spot on the leaf. Pickles and banana chips go on the top left and the rice goes in the middle. Servers walk down the row and each one brings a dish as soon as the kitchen has it ready.
> 
> Nobody waits for every dish to be cooked before the leaves come out. Guests start on the chips while the sambar is still on the stove. The empty spot for the payasam tells everyone that something sweet is coming. A late payasam does not hold up the rice.
> 
> **The banana leaf is the shell. Each fixed spot is a Suspense boundary and the empty spot is its fallback. Each server walking down the row is one chunk of the stream. Payasam that arrives after the rice without anyone moving the other dishes is streaming out of order. A kitchen that plates the whole meal before bringing anything out is classic SSR.**

---

## 2. Why Classic SSR Waits for the Slowest Call

A function such as `renderToString` returns one finished string. It has no way to return half a page. So the server must collect every piece of data first and only then render.

1. **Fetch everything.** Parallel calls help but the slowest one still sets the pace.
2. **Render everything.** The whole tree turns into one HTML string.
3. **Send everything.** The status and headers and body leave together.
4. **Hydrate everything.** The browser hydrates the whole page in one pass.

Each step waits for the previous one to finish for the whole page. A reviews service that takes one extra second adds one extra second of blank screen for every visitor.

![Classic SSR stays blank until 2.6 s and then shows everything and hydrates in one pass. Streaming shows photos and skeletons at 0.2 s and reviews at 1 s and rooms at 2.6 s and hydrates each boundary on its own](../images/streaming-ssr-and-suspense/timeline.png)

*Same data and same server. Useful content two seconds sooner.*

---

## 3. How a Streamed Response Works

HTTP has always allowed a server to send a response in parts. HTTP/1.1 does it with chunked transfer encoding and HTTP/2 sends data frames on a stream. The browser does not wait for the end either. It parses HTML as the bytes arrive and paints what it has. Streaming SSR builds on both facts.

1. The server renders the tree. At a boundary whose data is not ready it writes the fallback and moves on.
2. It flushes the shell along with the status and headers. The connection stays open.
3. The browser paints the shell and starts loading the images and scripts it found.
4. When a boundary's data arrives the server writes its HTML at the end of the stream in a hidden element with a tiny inline script.
5. The script moves that HTML into the boundary's spot and removes the fallback.
6. After the last boundary the server ends the response.

![The shell has a fallback in the rooms spot. When rooms data reaches the server it writes hidden HTML and a tiny script. That script moves the HTML into the rooms spot and nothing else moves](../images/streaming-ssr-and-suspense/swap.png)

*Late content is appended at the end and then moved into place.*

Here is a simplified picture of what the browser receives. React's real markers and helper names look different but the idea is the same.

```html
<main>
  <h1>Shikara Rose</h1>
  <img src="/boats/shikara-rose.jpg" alt="Shikara Rose on Dal Lake">
  <section id="B0"><div class="rooms-skeleton"></div></section>
  <section id="B1"><div class="reviews-skeleton"></div></section>
</main>

<div hidden id="S1"><p>4.6 stars from 212 guests</p></div>
<script>swap("B1", "S1")</script>

<div hidden id="S0"><ul class="rooms"><li>Deluxe room from ₹6,500</li></ul></div>
<script>swap("B0", "S0")</script>
</body></html>
```

The reviews arrived before the rooms even though the rooms sit higher on the page. A stream that wrote the page strictly from top to bottom would make the reviews queue behind the rooms.

On a Node server React exposes this through `renderToPipeableStream`. Edge runtimes use `renderToReadableStream` with web streams.

```js
import { renderToPipeableStream } from "react-dom/server";

app.get("/boats/:id", (req, res) => {
  const isBot = /bot|crawler|spider/i.test(req.headers["user-agent"] ?? "");
  const { pipe, abort } = renderToPipeableStream(<BoatPage id={req.params.id} />, {
    bootstrapScripts: ["/client.js"],
    onShellReady() {
      if (isBot) return;
      res.setHeader("Content-Type", "text/html");
      pipe(res);
    },
    onAllReady() {
      if (!isBot) return;
      res.setHeader("Content-Type", "text/html");
      pipe(res);
    },
    onShellError() {
      res.statusCode = 500;
      res.setHeader("Content-Type", "text/html");
      res.end("<h1>Something went wrong</h1>");
    },
  });
  setTimeout(abort, 5000);
});
```

People get the shell as soon as it is ready while crawlers wait for the complete page. If the shell itself fails there is still time to send a real error status. The `abort` call limits the whole render. Any boundary still waiting then keeps its fallback and React renders that part in the browser.

---

## 4. Where to Put Suspense Boundaries

The shell should hold the main content of the page. Boundaries go around data that is slow or optional.

```js
export default function BoatPage({ id }) {
  return (
    <Layout>
      <BoatDetails id={id} />
      <Suspense fallback={<RoomsSkeleton />}>
        <Rooms id={id} />
      </Suspense>
      <Suspense fallback={<ReviewsSkeleton />}>
        <Reviews id={id} />
      </Suspense>
    </Layout>
  );
}
```

![The BoatPage shell holds the header and photos and description. One Suspense boundary shows a rooms skeleton while the partner call runs. Another shows a reviews skeleton while the reviews service answers](../images/streaming-ssr-and-suspense/boundaries.png)

*The shell carries the fast parts. Each slow part gets its own boundary.*

A boundary only helps if the component inside it actually suspends. Data read through a Suspense enabled framework such as Next.js or Relay suspends. So do `use` with a cached promise and code loaded with `lazy`. A fetch inside `useEffect` never suspends because it starts in the browser after hydration. In the Next.js App Router a `loading.js` file next to a page wraps that page in a boundary and acts as its fallback.

| Part of the Page | Shell or Boundary | Reason |
|---|---|---|
| Title and meta tags | Shell | The head goes out first |
| Header and hero photo | Shell | Fast data and the largest image |
| Rooms and prices | Own boundary | A slow partner system |
| Guest reviews | Own boundary | A separate service |
| Similar boats | Own boundary | Safe to show last |

- **Too Few Boundaries**: One boundary around most of the page brings back the old problem. The shell is nearly empty and the slowest call inside still decides when the page looks useful.
- **Too Many Boundaries**: A boundary around every small widget makes the page pop in a dozen pieces. Group parts that belong together so they appear together.

> **Golden Rule**
> 
> Keep the main content in the shell and put slow or optional parts behind boundaries. Give every fallback the same size as the content it replaces.

---

## 5. What Changes Once You Stream

Streaming moves some decisions earlier. The status and headers leave with the shell and cannot be taken back.

| Concern | Why It Changes | What to Do |
|---|---|---|
| Status and redirects | Sent with the shell | Check that the item exists before the shell so a bad link still gets a 404 |
| Errors inside a boundary | The page has already started | React keeps the fallback and retries that part in the browser. Add an error boundary with a retry button |
| Proxies and compression | A buffering proxy holds every chunk until the end | Turn buffering off for HTML. On Nginx the X-Accel-Buffering: no header does it |
| Layout shift | Real content replaces each fallback | Make skeletons the same height as the content |
| A call that hangs | A boundary could wait a long time | Abort after a time limit so the browser finishes the job |

---

## 6. A Real Story: The Houseboat Page That Waited for the Slowest Call

Srinagar is famous for the houseboats moored on Dal Lake and Nigeen Lake. A startup there lists those houseboats for tourists. Most visitors arrive from Instagram reels on their phones while they plan a trip.

Each boat page drew on three sources. Photos and the description came from the startup's own content system in under 100 ms. Rooms and prices came from the booking system the boat owners update and took two to three seconds in peak season. Reviews took about a second. The page used classic SSR and waited for all three. When the partner system timed out after eight seconds the whole page failed with an error. Founder Tariq Wani saw that more than half of the visitors from ads left before anything appeared. He asked frontend developer Insha Mir to fix it without giving up server rendering.

Insha moved the page to streaming. Her first deploy changed nothing in production even though it worked on her laptop. The Nginx proxy in front of the Node server was buffering each response and releasing it only at the end.

> 💡 **Step by Step**
> 
> - She kept the header and photos and description in the shell so the hero photo started downloading with the first chunk.
> - She wrapped the rooms and the reviews in their own Suspense boundaries with skeletons of the same height.
> - She checked that the boat existed before the shell went out so an old link still returned a real 404.
> - She turned off proxy buffering for HTML responses with the X-Accel-Buffering header.
> - She aborted the render after five seconds so a stuck partner call finished in the browser with a Try again button.
> - She let crawlers wait for the complete page with onAllReady.

![First byte went from about 2.6 s to about 0.2 s and the hero photo from about 3.4 s to about 1.2 s. A failed partner call no longer shows an error page because the rooms retry in the browser. Visitors from ads who left early fell from more than half to about a third](../images/streaming-ssr-and-suspense/story.png)

*Same data sources. The page stopped waiting for the slowest one.*

The partner system was just as slow as before. It simply no longer held the rest of the page hostage.

---

## 7. Watch the Chunks in Code

This demo models the houseboat page with shell data at 80 ms and reviews at 900 ms and rooms at 2400 ms. Every chunk takes 120 ms to reach the phone. Run D makes the rooms call fail after the status has gone.

The code needs Node.js 18 or newer and uses no packages.

```js
const NET_MS = 120;
const BROWSER_FETCH_MS = 650;

const SHELL = { dataMs: 80, renderMs: 20, html: "<h1>Shikara Rose</h1><img><p>About</p>" };

const PARTS = [
  { id: 0, name: "rooms", dataMs: 2400, renderMs: 15, fallback: "Checking rooms", html: "3 rooms free from ₹6,500" },
  { id: 1, name: "reviews", dataMs: 900, renderMs: 25, fallback: "Loading reviews", html: "4.6 stars from 212 guests" },
];

const readyAt = (part) => part.dataMs + part.renderMs;

function classic() {
  const sent = Math.max(SHELL.dataMs, ...PARTS.map((p) => p.dataMs)) + SHELL.renderMs + PARTS.reduce((n, p) => n + p.renderMs, 0);
  const body = PARTS.map((p) => `<section>${p.html}</section>`).join("");
  return [{ sent, html: `status 200 ${SHELL.html}${body}`, shows: ["details", ...PARTS.map((p) => p.name)] }];
}

function inOrder() {
  let t = SHELL.dataMs + SHELL.renderMs;
  const chunks = [{ sent: t, html: `status 200 ${SHELL.html}`, shows: ["details"] }];
  for (const part of PARTS) {
    t = Math.max(t, readyAt(part));
    chunks.push({ sent: t, html: `<section>${part.html}</section>`, shows: [part.name] });
  }
  return chunks;
}

function outOfOrder(failing = null) {
  const shell = SHELL.dataMs + SHELL.renderMs;
  const holes = PARTS.map((p) => `<section id=B${p.id}>${p.fallback}</section>`).join("");
  const chunks = [{ sent: shell, html: `status 200 ${SHELL.html}${holes}`, shows: ["details", ...PARTS.map((p) => `${p.name} fallback`)] }];
  for (const part of [...PARTS].sort((a, b) => readyAt(a) - readyAt(b))) {
    const sent = Math.max(shell, readyAt(part));
    if (part.name === failing) {
      chunks.push({ sent, html: `<script>renderInBrowser("B${part.id}")</script>`, shows: [], retry: part });
    } else {
      chunks.push({ sent, html: `<div hidden id=S${part.id}>${part.html}</div><script>swap("B${part.id}","S${part.id}")</script>`, shows: [part.name] });
    }
  }
  return chunks;
}

function run(title, chunks) {
  console.log(title);
  const seen = {};
  chunks.forEach((c, i) => {
    const arrives = c.sent + NET_MS;
    console.log(`  server ${String(c.sent).padStart(4)} ms  phone ${String(arrives).padStart(4)} ms  chunk ${i + 1}  ${c.html}`);
    for (const name of c.shows) if (!name.endsWith("fallback")) seen[name] = arrives;
    if (c.retry) {
      seen[c.retry.name] = arrives + BROWSER_FETCH_MS;
      console.log(`  the ${c.retry.name} call failed so the phone keeps the fallback and fetches it itself`);
    }
  });
  const order = ["details", ...PARTS.map((p) => p.name).reverse()];
  console.log(`  first byte at ${chunks[0].sent + NET_MS} ms  status sent with it`);
  console.log(`  visible  ${order.map((n) => `${n} ${seen[n]} ms`).join("  ")}\n`);
}

console.log(`Houseboat page. Network delay ${NET_MS} ms. Shell data ${SHELL.dataMs} ms. Reviews ${PARTS[1].dataMs} ms. Rooms ${PARTS[0].dataMs} ms\n`);
run("A. Classic SSR waits for every call and sends one response", classic());
run("B. Streaming in page order so reviews queue behind rooms", inOrder());
run("C. Out of order streaming with a Suspense boundary for each slow part", outOfOrder());
run("D. Same as C but the rooms call fails after the status has gone", outOfOrder("rooms"));
```

Save the file as stream_chunks.mjs and run `node stream_chunks.mjs` in a terminal.

```plaintext
Houseboat page. Network delay 120 ms. Shell data 80 ms. Reviews 900 ms. Rooms 2400 ms

A. Classic SSR waits for every call and sends one response
  server 2460 ms  phone 2580 ms  chunk 1  status 200 <h1>Shikara Rose</h1><img><p>About</p><section>3 rooms free from ₹6,500</section><section>4.6 stars from 212 guests</section>
  first byte at 2580 ms  status sent with it
  visible  details 2580 ms  reviews 2580 ms  rooms 2580 ms

B. Streaming in page order so reviews queue behind rooms
  server  100 ms  phone  220 ms  chunk 1  status 200 <h1>Shikara Rose</h1><img><p>About</p>
  server 2415 ms  phone 2535 ms  chunk 2  <section>3 rooms free from ₹6,500</section>
  server 2415 ms  phone 2535 ms  chunk 3  <section>4.6 stars from 212 guests</section>
  first byte at 220 ms  status sent with it
  visible  details 220 ms  reviews 2535 ms  rooms 2535 ms

C. Out of order streaming with a Suspense boundary for each slow part
  server  100 ms  phone  220 ms  chunk 1  status 200 <h1>Shikara Rose</h1><img><p>About</p><section id=B0>Checking rooms</section><section id=B1>Loading reviews</section>
  server  925 ms  phone 1045 ms  chunk 2  <div hidden id=S1>4.6 stars from 212 guests</div><script>swap("B1","S1")</script>
  server 2415 ms  phone 2535 ms  chunk 3  <div hidden id=S0>3 rooms free from ₹6,500</div><script>swap("B0","S0")</script>
  first byte at 220 ms  status sent with it
  visible  details 220 ms  reviews 1045 ms  rooms 2535 ms

D. Same as C but the rooms call fails after the status has gone
  server  100 ms  phone  220 ms  chunk 1  status 200 <h1>Shikara Rose</h1><img><p>About</p><section id=B0>Checking rooms</section><section id=B1>Loading reviews</section>
  server  925 ms  phone 1045 ms  chunk 2  <div hidden id=S1>4.6 stars from 212 guests</div><script>swap("B1","S1")</script>
  server 2415 ms  phone 2535 ms  chunk 3  <script>renderInBrowser("B0")</script>
  the rooms call failed so the phone keeps the fallback and fetches it itself
  first byte at 220 ms  status sent with it
  visible  details 220 ms  reviews 1045 ms  rooms 3185 ms
```

Here is what each part of the code does.

1. **SHELL and PARTS.** The fast shell and two slow parts with their data time and render time and fallback text.
2. **classic.** Waits for the slowest call and sends one chunk.
3. **inOrder.** Streams but writes the parts strictly in page order.
4. **outOfOrder.** Writes the shell with fallbacks and then each part with a swap script as soon as it is ready. A failing part becomes an instruction to render it in the browser.
5. **run.** Prints when each chunk left the server and reached the phone.

Classic SSR shows nothing until 2580 ms. Streaming in page order shows the details at 220 ms but the reviews wait until 2535 ms behind the rooms. Run C shows the reviews at 1045 ms. Run D is the one that surprises teams. The status 200 left at 100 ms so the server cannot turn the page into an error page. The rooms keep their fallback while the phone fetches them.

Try these changes yourself.

1. Set the rooms dataMs to 50 and see the three streamed runs match.
2. Raise NET_MS to 400 and compare the first byte in runs A and C.
3. Add a third part for similar boats at 1500 ms.

---

## 8. Common Mistakes

These mistakes cancel out most of what streaming can give.

- Putting the main content or the hero image inside a boundary.
- Using fallbacks smaller than the real content so the page jumps.
- Wrapping every small widget in its own boundary.
- Fetching data in useEffect and expecting that part to stream.
- Leaving a buffering proxy or compression step in front of the server.
- Deciding on a redirect or a 404 inside a boundary after the status has gone.

---

## 9. Interview Questions

These questions check whether you can explain streaming and design around it.

| Question | Short Answer |
|---|---|
| What problem does streaming SSR solve? | Classic SSR waits for the slowest data before sending any HTML. Streaming sends the shell at once and slow parts later. |
| What is a Suspense boundary? | A component that marks part of the tree as allowed to arrive later and names a fallback for the meantime. |
| What goes out with the shell? | Everything outside the boundaries plus the fallbacks and the status and headers. |
| How can content arrive out of order? | Each finished part is appended in a hidden element with a small script that moves it into its spot. |
| What happens when a boundary throws on the server? | React sends its fallback and tries that part again in the browser. |
| Why might streaming work locally but not in production? | A proxy or compression step buffers the whole response. |
| Does data fetched in useEffect stream? | No. Only a Suspense enabled source such as a Next.js Server Component or `use` with a cached promise makes a boundary wait on the server. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Classic SSR holds the whole page until the slowest call returns.
- Streaming SSR sends a shell first and the slow parts later on one response.
- Suspense boundaries mark what may arrive later and show a fallback until then.
- Late parts are appended with a small script that moves them into place.
- The status leaves with the shell so decide on errors and redirects before it.
- Watch out for buffering proxies and size every fallback to match its content.

The next lesson **Islands Architecture** builds pages that are mostly static HTML with small interactive parts that each load their own JavaScript.
