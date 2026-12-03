# How a Browser Loads a Page

*System Design For Frontend Engineers › Browser Internals*

Source: https://algorithmxlr8.io/frontend-system-design/how-a-browser-loads-a-page

You type an address and press Enter. A second or two later the page appears. In that short gap the browser does a surprising amount of work. It finds the server and opens a secure connection to it. It asks for the HTML and reads it from top to bottom as it arrives. Then it builds a few trees in memory and works out where every box goes and finally paints pixels. Every frontend performance idea in this course speeds up one of these steps or removes it.

![The browser finds the server with a DNS lookup and opens a secure connection and asks for the HTML page. Then it parses the HTML and fetches CSS and JS. It works out style and layout and finally paints pixels on the screen](../images/how-a-browser-loads-a-page/overview.png)

*Six steps between pressing Enter and seeing the page.*

This lesson follows one page load from the address bar to the first pixels. It shows what costs time at each step and which milestones you can measure. The rest of this module zooms into each step one lesson at a time. You will also read how a yoga retreat site in Mysuru halved its time to first paint without shrinking a single file. A small JavaScript demo counts round trips and splits a real timing record into phases.

---

## 1. Understanding the Page Load

These words appear in every conversation about how pages load.

- **DNS lookup:** Turning a name like shop.example.com into the IP address of a server.
- **TCP handshake:** The short exchange that opens a connection before any request can be sent.
- **TLS handshake:** The exchange that checks the server's certificate and sets up encryption for HTTPS.
- **Time to first byte:** How long it takes from the start of the request until the first byte of the response arrives.
- **DOM:** The tree of elements the browser builds from the HTML.
- **CSSOM:** The tree of style rules the browser builds from the CSS.
- **Render blocking:** Anything that stops the browser from painting until it has loaded.

> 💡 **Think of It Like This**
> 
> Think about visiting a friend who just moved into a new flat. You know his name and the building but not the flat number. So you call him first and he tells you it is 504.
> 
> At the building you press the intercom. He picks up and confirms it is you and buzzes the door open. You take the lift up and ring the bell and wait for him to open the door.
> 
> Then you see the flat one room at a time as you walk in. He asks you to wait in the hall for a minute while the curtains go up so you do not see a half done room. If you had gone to his old building first he would have sent you across town and you would press a new intercom all over again.
> 
> **The call for the flat number is the DNS lookup. The intercom is the connection handshake. Waiting at the door is the wait for the first response. Walking through room by room is parsing and painting. The curtains are render blocking CSS and the old building is a redirect.**

---

## 2. Finding and Connecting to the Server

Before a single byte of HTML arrives the browser has to find the server and open a connection to it. Each part costs at least one round trip.

![A DNS lookup and the TCP handshake and the TLS 1.3 handshake each cost one round trip. The HTTP request costs one more plus server time. Then the first bytes of the HTML arrive](../images/how-a-browser-loads-a-page/handshakes.png)

*Four round trips on a fresh HTTPS connection before the HTML starts.*

- **DNS.** The browser checks its own cache and the operating system's cache first. If the name is not there it asks a DNS resolver.
- **TCP.** One round trip to open the connection.
- **TLS.** One more round trip with TLS 1.3. The older TLS 1.2 needs two.
- **HTTP/3.** It runs over QUIC which sets up the connection and the encryption together in one round trip.
- **Reuse.** Later requests to the same host reuse the open connection and skip every one of these steps.

Round trips are cheap on home fibre and expensive on mobile data. Here is what they add up to before the first byte of HTML.

| Setup | Round Trips | Weak 4G at 300 ms | Home Fibre at 30 ms |
|---|---|---|---|
| Connection already open | 1 | 300 ms | 30 ms |
| New HTTPS connection with TLS 1.3 | 4 | 1200 ms | 120 ms |
| New HTTP/3 connection | 3 | 900 ms | 90 ms |
| Redirect to a new host first | 8 | 2400 ms | 240 ms |

A redirect to a different host is the costly one. The browser finishes a full round of setup only to be told to go elsewhere and do it all again. A new connection also starts slowly. The server sends roughly the first 14 KB and waits for an acknowledgement before it sends more. This is called TCP slow start and the amount grows with each round trip.

> **Golden Rule**
> 
> Count round trips before you count kilobytes. On a mobile network the waiting often costs more than the downloading.

---

## 3. Reading the HTML

The browser does not wait for the whole HTML file. It reads bytes as they arrive and builds the DOM step by step. Along the way it finds other files it needs and treats each kind differently.

![HTML bytes keep arriving and the parser builds the DOM in order. When it finds a stylesheet it fetches it and holds back the paint. When it finds a classic script parsing waits while the script loads and runs. When it finds an image it fetches it and keeps on parsing](../images/how-a-browser-loads-a-page/parse.png)

*Stylesheets hold back the paint. Classic scripts hold back the parser. Images hold back neither.*

| Found in the HTML | What It Holds Back | Covered In |
|---|---|---|
| A stylesheet in the head | The first paint until the CSS has loaded | CSSOM and Render Blocking CSS |
| A classic script with no async or defer | The parser until the script downloads and runs | Parser Blocking Scripts, async and defer |
| An image | Nothing. It loads alongside the page | The Performance module |

Why does a classic script stop the parser? The script might change the page as it is being read so the browser cannot safely go on until it has run. While the parser waits a helper called the preload scanner reads ahead in the HTML and starts downloading files it spots.

---

## 4. From Trees to Pixels

Once the browser has enough of the DOM and all the CSS that blocks rendering it can start drawing. It works through a fixed pipeline.

![The DOM holds the content and the CSSOM holds the styles. Style combines them and works out the rules for each element. Layout finds the size and place of every box. Paint fills in the pixels. Composite stacks the layers on the screen](../images/how-a-browser-loads-a-page/pixels.png)

*Two trees go in. Pixels come out.*

1. **Style.** Matches CSS rules to elements and works out the final style of each one. Elements with display none are left out of what gets drawn.
2. **Layout.** Works out the size and position of every box based on the screen width.
3. **Paint.** Fills in text and colours and borders and images.
4. **Composite.** Stacks the painted layers in the right order on the screen. Much of this work can happen on the GPU.

This pipeline does not run only once. Changing content or styles later can send the browser through some of these steps again. The lessons on reflow and repaint and on compositing layers show which changes are cheap and which are costly.

---

## 5. Milestones You Can Measure

A page load is not one moment. It is a series of milestones and each one tells you about a different step.

| Milestone | What It Means | What Usually Delays It |
|---|---|---|
| Time to first byte | The first byte of the HTML has arrived | Redirects and new connections and a slow server |
| First contentful paint | The first text or image is on the screen | Render blocking CSS and parser blocking scripts |
| DOMContentLoaded | The HTML is fully parsed and deferred scripts have run | Large HTML and heavy scripts |
| Largest contentful paint | The biggest image or text block in view is painted | A large hero image found late or loaded late |
| Load event | Every image and stylesheet and script has finished loading | Many images and third party files |

Users judge speed by when they see something useful and not by the load event. Browsers also expose these timings to JavaScript. Paste this into the DevTools console on any page to see them.

```js
const nav = performance.getEntriesByType("navigation")[0];
const paint = performance.getEntriesByType("paint");
console.log({
  dns: nav.domainLookupEnd - nav.domainLookupStart,
  connect: nav.connectEnd - nav.connectStart,
  firstByte: nav.responseStart,
  domReady: nav.domContentLoadedEventEnd,
  load: nav.loadEventEnd,
  firstContentfulPaint: paint.find((p) => p.name === "first-contentful-paint")?.startTime,
});
```

Every value is in milliseconds from the start of the navigation. On a page served from a connection that was already open the DNS and connect values come out as zero.

---

## 6. A Real Story: The Retreat Site That Waited at the Door

Mysuru draws yoga students from across India and abroad. A small startup there runs a site where visitors browse and book yoga retreats. Most visitors arrive by tapping a link in an Instagram post on their phones.

Founder Manjunath Shetty noticed that many visitors left before the page showed anything. Frontend developer Chaitra Hegde spent two weeks shrinking images and cutting the JavaScript bundle. The files got smaller and the page barely got faster. On a phone on 4G the first paint still took close to five seconds.

Chaitra stopped looking at file sizes and opened the waterfall in the DevTools Network panel on a slow 4G profile. Then she logged the navigation timing on a real phone. The time was not going into downloads. It was going into waiting.

> 💡 **Step by Step**
> 
> - The Instagram links used the old http address. The server redirected to https on the www host so every visit paid for two full connection setups. She changed every link to the final https address.
> - The stylesheet lived on a separate host. The first paint had to wait for one more DNS lookup and TCP and TLS handshake. She moved the stylesheet to the same host as the page.
> - A chat widget script sat in the head as a classic script from a third host. The parser stopped until it arrived and ran. She loaded the widget only after the page had finished loading.

![The Instagram link went from an old http address with a redirect to the final https address. The stylesheet moved from a separate host to the same host as the page. The chat widget script went from a classic script in the head to loading after the page. First paint on 4G went from about 4.8 s to about 1.9 s](../images/how-a-browser-loads-a-page/story.png)

*Not one file got smaller. The waiting simply went away.*

First paint on the team's test phone dropped from about 4.8 s to about 1.9 s. Fewer visitors left before the page appeared. The image and bundle work still helped later in the load. It had simply been aimed at the wrong step first.

---

## 7. Count Round Trips and Read a Timing Record

This demo does two things. It counts how much waiting different connection setups cost before the HTML arrives. Then it splits a navigation timing record into phases the same way you would in the browser.

The code needs Node.js 18 or newer and uses no packages.

```js
const NETWORKS = [["weak 4G", 300], ["home fibre", 30]];

const SETUPS = [
  { name: "connection already open", trips: ["request"] },
  { name: "new connection with TLS 1.3", trips: ["dns", "tcp", "tls", "request"] },
  { name: "new connection with TLS 1.2", trips: ["dns", "tcp", "tls", "tls", "request"] },
  { name: "new HTTP/3 connection", trips: ["dns", "quic", "request"] },
  { name: "redirect to a new host first", trips: ["dns", "tcp", "tls", "request", "dns", "tcp", "tls", "request"] },
];

console.log("1. Round trips before the first byte of HTML");
console.log("   DNS is not cached and costs one trip. Server time is left out.\n");
console.log(`   ${"setup".padEnd(30)}${"trips".padStart(6)}${NETWORKS.map(([n]) => n.padStart(12)).join("")}`);
for (const s of SETUPS) {
  const cells = NETWORKS.map(([, rtt]) => `${s.trips.length * rtt} ms`.padStart(12)).join("");
  console.log(`   ${s.name.padEnd(30)}${String(s.trips.length).padStart(6)}${cells}`);
}

const sampleEntry = {
  startTime: 0,
  redirectStart: 0,
  redirectEnd: 0,
  domainLookupStart: 5,
  domainLookupEnd: 310,
  connectStart: 310,
  secureConnectionStart: 610,
  connectEnd: 915,
  requestStart: 916,
  responseStart: 1330,
  responseEnd: 1620,
  domContentLoadedEventEnd: 2395,
  loadEventEnd: 4110,
};

function phases(nav) {
  const tls = nav.secureConnectionStart > 0 ? nav.connectEnd - nav.secureConnectionStart : 0;
  return [
    ["redirects", nav.redirectEnd - nav.redirectStart],
    ["DNS lookup", nav.domainLookupEnd - nav.domainLookupStart],
    ["TCP connect", nav.connectEnd - nav.connectStart - tls],
    ["TLS handshake", tls],
    ["waiting for first byte", nav.responseStart - nav.requestStart],
    ["downloading the HTML", nav.responseEnd - nav.responseStart],
    ["parsing until DOM ready", nav.domContentLoadedEventEnd - nav.responseEnd],
    ["images and the rest", nav.loadEventEnd - nav.domContentLoadedEventEnd],
  ];
}

console.log("\n2. One page load on weak 4G split into phases");
for (const [name, ms] of phases(sampleEntry)) {
  const bar = "#".repeat(Math.round(ms / 100));
  console.log(`   ${name.padEnd(26)}${`${Math.round(ms)} ms`.padStart(8)}  ${bar}`.trimEnd());
}
console.log(`   ${"load event at".padEnd(26)}${`${sampleEntry.loadEventEnd} ms`.padStart(8)}`);
```

Save the file as page_load.mjs and run `node page_load.mjs` in a terminal.

```plaintext
1. Round trips before the first byte of HTML
   DNS is not cached and costs one trip. Server time is left out.

   setup                          trips     weak 4G  home fibre
   connection already open            1      300 ms       30 ms
   new connection with TLS 1.3        4     1200 ms      120 ms
   new connection with TLS 1.2        5     1500 ms      150 ms
   new HTTP/3 connection              3      900 ms       90 ms
   redirect to a new host first       8     2400 ms      240 ms

2. One page load on weak 4G split into phases
   redirects                     0 ms
   DNS lookup                  305 ms  ###
   TCP connect                 300 ms  ###
   TLS handshake               305 ms  ###
   waiting for first byte      414 ms  ####
   downloading the HTML        290 ms  ###
   parsing until DOM ready     775 ms  ########
   images and the rest        1715 ms  #################
   load event at              4110 ms
```

Here is what each part of the code does.

1. **NETWORKS and SETUPS.** Two round trip times and five ways a connection can start. Each setup lists the round trips it needs.
2. **sampleEntry.** A navigation timing record from a page load on weak 4G with the same fields a browser gives you.
3. **phases.** Turns the record into named phases by subtracting one timestamp from the next.
4. **The last loop.** Prints each phase with a small bar so the biggest phases stand out.

Look at the first table. A redirect to a new host costs 2.4 s on weak 4G before any HTML arrives and only 0.24 s on fibre. That is why it hides during office testing. In the second table the DNS and TCP and TLS steps together take about 0.9 s before the request even starts. The phases function also works on a real record in the console.

Try these changes yourself.

1. Add a setup for a redirect on the same host where the connection stays open and count its round trips.
2. Change the weak 4G round trip to 150 ms and compare the redirect row.
3. Set connectStart and connectEnd to the same value to mimic a reused connection and watch those phases drop to zero.

---

## 8. Common Mistakes

These mistakes slow down the first view of a page without anyone noticing on office WiFi.

- Shrinking files while ignoring the round trips in front of them.
- Sharing links that redirect from http to https or from one host to another.
- Putting the stylesheet or fonts on extra hosts without counting the connection cost.
- Placing classic scripts in the head that do not need to run before the page shows.
- Treating the load event as the moment users see the page.

---

## 9. Interview Questions

These questions check whether you can walk through a page load clearly.

| Question | Short Answer |
|---|---|
| What happens when you type a URL and press Enter? | DNS lookup and TCP and TLS handshakes and the HTTP request. Then parsing into the DOM and fetching CSS and JS. Then style and layout and paint and composite. |
| How many round trips before the first byte on a new HTTPS connection? | About four. One each for DNS and TCP and TLS and the request itself. |
| Why is a redirect to another host so costly? | The browser pays for a full connection setup and then repeats it for the new host. |
| What blocks the first paint? | Stylesheets in the head and classic scripts that stop the parser. |
| What is the difference between DOMContentLoaded and load? | DOMContentLoaded fires when the HTML is parsed. Load waits for images and other files too. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- A page load goes from DNS to connection to request to parsing to rendering.
- A fresh HTTPS connection costs about four round trips before the HTML arrives.
- Redirects to another host repeat the whole setup.
- The parser builds the DOM as bytes arrive. CSS holds back the paint and classic scripts hold back the parser.
- Style and layout and paint and composite turn the trees into pixels.
- Measure milestones such as first contentful paint and not just the load event.

The next lesson **Browser Process Model and Site Isolation** looks inside the browser itself and shows which processes share this work.
