# How Client Side Rendering Works

*System Design For Frontend Engineers › Rendering Patterns*

Source: https://algorithmxlr8.io/frontend-system-design/how-client-side-rendering-works

Open a typical React or Vue app built with Vite and look at the HTML the server sends. It is only a few lines. There is a title and an empty div with an id such as root or app and a script tag. Everything you later see on screen is built by JavaScript inside the browser. That is **client side rendering** or CSR. The server hands over a kit and the user's device does the building. It keeps servers simple and makes later screens quick. It also means the first screen can only be as fast as the phone that runs the code.

![The browser asks for the URL and gets a small shell with an empty root. It downloads the JavaScript bundle and runs it to draw the layout. The app then fetches data from the API and the screen fills with real content](../images/how-client-side-rendering-works/overview.png)

*In CSR the page is assembled only after the code and the data arrive.*

This lesson walks through each step of the boot and what the user sees at each one. It covers the request waterfall that makes CSR slow and the habits that make it fast. You will read how a dairy software startup in Anand turned a white morning screen into a usable one without leaving CSR. A demo then times the same boot four ways on a budget phone.

---

## 1. Understanding Client Side Rendering

These terms come up in every discussion of CSR.

- **Client side rendering:** Building the page's HTML in the browser with JavaScript instead of on a server.
- **HTML shell:** The small document the server sends. It holds an empty root element and the script tags and almost nothing more.
- **Bundle:** The JavaScript files that contain the app and its libraries.
- **Mount:** The moment the app takes over the root element and creates the first DOM nodes.
- **Request waterfall:** A chain of requests where each one starts only after the one before it finishes.
- **Static hosting:** Serving files as they are from a CDN or a storage bucket with no code running per request.

> 💡 **Think of It Like This**
> 
> Think about ordering a study table online. A flat box arrives with planks and screws and a booklet of steps. Nothing in the room is usable until someone builds it. A fitter with a power drill finishes in fifteen minutes. A first timer with a small screwdriver takes the whole evening. If one page of the booklet is missing the parts just lie on the floor.
> 
> Once the table stands though you can push it to another corner or add a shelf without ordering a thing.
> 
> **The box is the JavaScript bundle and the empty room is the HTML shell. The person building it is the user's phone and its speed decides the wait. The missing page is a script error that leaves a blank screen. Moving the table around is the app changing screens with no new delivery.**

---

## 2. What Happens Step by Step

Here is the whole journey from the first request. The HTML the server sends is shown below.

```html
<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8" />
    <title>Collections</title>
    <script type="module" src="/assets/index-4f8c2a.js"></script>
  </head>
  <body>
    <div id="root"></div>
  </body>
</html>
```

The entry file finds that root and mounts the app into it.

```js
import { createRoot } from "react-dom/client";
import App from "./App.jsx";

createRoot(document.getElementById("root")).render(<App />);
```

The browser then works through these steps in order.

1. **HTML arrives.** It is tiny and usually comes from a CDN. The screen is still blank.
2. **The bundle downloads.** The browser finds the script tag and fetches it. On a slow network this is often the longest wait.
3. **The bundle runs.** The engine parses and compiles and executes the code. A budget phone can spend seconds here on a large bundle.
4. **The app mounts.** Components run and create DOM nodes. The first pixels appear but they are usually a header and a spinner.
5. **Data is fetched.** Components ask the API for the content. Only now does the server hear what this user needs.
6. **The screen fills.** Data arrives and the components render again with real content. Images inside that content start loading only now.

![The page stays blank while the shell arrives and the bundle downloads. A header and spinner appear when the app mounts. Real content comes with the API data and the largest image comes last](../images/how-client-side-rendering-works/screens.png)

*The user sees nothing useful until the last two steps.*

Look at what this does to the metrics. Time to first byte is excellent because the server only sends a static file. First Contentful Paint waits until the app draws something. Largest Contentful Paint waits for the data and often for an image after that.

---

## 3. The Request Waterfall

The steps above run one after another. Each one waits for the one before it. This chain is called a request waterfall and it is the main reason client rendered pages feel slow on a first visit.

![The HTML shell then the main bundle then a route chunk then two API calls and only then the first real content](../images/how-client-side-rendering-works/waterfall.png)

*Every arrow is a full wait before the next step can start.*

Two habits make it worse in real apps. Route code is often split into a chunk that only starts downloading after the main bundle runs. Components often fetch their own data after they render. A child's request then starts only after its parent has rendered with data.

The fix is not always fewer requests. It is starting them earlier and side by side.

![The shell shows a skeleton and starts the data request. The bundle and the data load side by side and the screen fills when both are ready](../images/how-client-side-rendering-works/parallel.png)

*Start the data and the code together. Wait for the slower of the two.*

---

## 4. Where CSR Fits

CSR is a good default for some products and a poor one for others. The deciding factor is usually who opens the page and on what device.

| What CSR Gives You | What It Costs You |
|---|---|
| Cheap static hosting on any CDN | The first screen depends on the phone's CPU |
| Quick screen changes after the first load | Content waits for code and then for data |
| A backend that only serves JSON | A failed bundle or an uncaught error shows a blank page |
| Rich interaction on every screen | Crawlers that skip JavaScript see an empty shell |

That is why CSR suits apps behind a login that people open many times a day on the same device. Dashboards and editors and internal tools fit well because the bundle stays cached after the first visit. Pages that must show content fast to first time visitors on budget phones fit poorly.

---

## 5. Making CSR Fast

You do not have to leave CSR to fix most of its first load problems. These habits cut the wait at every step.

1. **Put a skeleton in the HTML shell.** A few lines of inline CSS and markup draw the header and the outline of the content. The user sees structure as soon as the HTML arrives.
2. **Fire the first API call from the HTML.** A small inline script fires the first API call while the bundle downloads. The app picks up the same promise when it mounts.
3. **Split the bundle by route.** Screens such as reports and settings go into their own chunks. The entry bundle carries only what the first screen needs.
4. **Cache with hashed file names.** A file like `index-4f8c2a.js` gets a new name on every deploy so it can be cached for a year. The shell itself is checked with the server on every visit so new deploys still arrive.
5. **Plan for failure.** Show a short retry message when the bundle fails to load. Wrap the app in an error boundary so one broken component does not blank the whole screen.

```html
<div id="root">
  <header class="sk-header">Collections</header>
  <div class="sk-row"></div>
  <div class="sk-row"></div>
</div>
<script>
  window.bootData = fetch("/api/bootstrap", { credentials: "include" }).then((r) => r.json());
</script>
<script type="module" src="/assets/index-4f8c2a.js"></script>
```

React replaces the skeleton inside the root when the app first renders. The app reads `window.bootData` instead of starting its own request. By the time the bundle has run the data is often already there.

> **Golden Rule**
> 
> In CSR every millisecond before the first useful screen is spent on the user's device. Ship less code and ask for the data early.

---

## 6. A Real Story: The Milk Collection App That Opened to a White Screen

Anand in Gujarat is where India's dairy cooperative movement took shape. Thousands of village collection centres around it take in milk from farmers every morning and evening. A startup in Anand sells those centres an app to record each farmer's milk and its fat reading and to show the day's totals.

The app was rendered fully in the browser and that made sense. Operators log in on the same phone every day and spend hours in it. Yet founder Jignesh Chaudhary kept getting calls at six in the morning. Operators opened the app and stared at a white screen for four or five seconds. Some wrote entries on paper to keep the farmers moving and typed them in later. A few got typed twice.

Frontend developer Hiral Prajapati traced the boot on an operator's phone. The shell was blank. The entry bundle held the whole app including a chart library for the monthly report and a PDF library for printing slips. It parsed for over two seconds. After it ran the app fetched the operator and then the centre and then today's entries one after another.

> 💡 **Step by Step**
> 
> - She moved the report screen and the slip printer into their own chunks. The entry bundle shrank from about 1.1 MB to about 280 KB before compression.
> - She added a skeleton of the header and the entries table to the HTML shell with a few lines of inline CSS.
> - She asked the backend team for one bootstrap endpoint that returns the operator and the centre and today's entries together.
> - She started that request from an inline script in the HTML so it ran while the bundle downloaded.
> - She gave every built file a hashed name and a one year cache so the next morning the bundle came from the phone's cache.
> - She added an error boundary and a retry message for days when the bundle failed to load.

![Before the fix a 1.1 MB bundle and three calls in a row kept the screen white until 4.2 s and rows came at 5.7 s. After it a 280 KB bundle and one early call showed a skeleton at 0.3 s and rows at 1.6 s](../images/how-client-side-rendering-works/story.png)

*Still fully client rendered. The phone simply stopped waiting for things it did not need yet.*

The paper registers went back in the drawer. The only server change was one combined endpoint.

---

## 7. Time the Boot in Code

This demo models the boot of the collection app on a budget phone. Each request costs a round trip plus download time. Running JavaScript costs a fixed time per KB parsed. The same app boots four ways.

The code needs Node.js 18 or newer and uses no packages.

```js
const PHONE = { rttMs: 300, kbPerSec: 250, runMsPerKb: 2, renderMs: 60, serverMs: 150 };

const download = (kb) => Math.round(PHONE.rttMs + (kb / PHONE.kbPerSec) * 1000);
const api = (kb) => download(kb) + PHONE.serverMs;

function boot(app) {
  const log = [];
  const at = (ms, what, screen = "") => log.push({ ms, what, screen });
  let firstPixels = null;

  const html = download(app.htmlKb);
  at(html, `HTML shell arrives (${app.htmlKb} KB)`, app.skeleton ? "skeleton of the header and table" : "blank white page");
  if (app.skeleton) firstPixels = html;

  let dataReady = null;
  if (app.earlyFetch) {
    dataReady = html + api(app.bootstrapKb);
    at(dataReady, `early GET /api/bootstrap done (${app.bootstrapKb} KB)`);
  }

  const bundleArrives = html + (app.bundleCached ? 0 : download(app.bundle.transferKb));
  at(bundleArrives, app.bundleCached ? "bundle read from the HTTP cache" : `bundle arrives (${app.bundle.transferKb} KB over the wire)`);

  let t = bundleArrives + app.bundle.parsedKb * PHONE.runMsPerKb;
  at(t, `bundle has run (${app.bundle.parsedKb} KB parsed)`, dataReady ? "" : "header and a spinner");
  if (firstPixels === null) firstPixels = t;

  if (dataReady === null) {
    for (const call of app.calls) {
      t += api(call.kb);
      at(t, `GET ${call.path} done`);
    }
  } else {
    t = Math.max(t, dataReady);
  }
  t += PHONE.renderMs;
  at(t, "rows rendered", "today's entries");

  console.log(app.title);
  for (const row of log.sort((a, b) => a.ms - b.ms)) {
    const screen = row.screen ? `screen: ${row.screen}` : "";
    console.log(`  ${String(row.ms).padStart(5)} ms  ${row.what.padEnd(44)}${screen}`.trimEnd());
  }
  console.log(`  first pixels at ${firstPixels} ms and real rows at ${t} ms\n`);
}

const CALLS = [
  { path: "/api/me", kb: 1 },
  { path: "/api/centre", kb: 1 },
  { path: "/api/collections/today", kb: 12 },
];

boot({
  title: "A. One big bundle and three API calls in a row",
  htmlKb: 2, skeleton: false, earlyFetch: false, bundleCached: false,
  bundle: { transferKb: 360, parsedKb: 1100 }, calls: CALLS,
});

boot({
  title: "B. Reports and charts split into their own chunks",
  htmlKb: 2, skeleton: false, earlyFetch: false, bundleCached: false,
  bundle: { transferKb: 95, parsedKb: 280 }, calls: CALLS,
});

boot({
  title: "C. Split bundle plus a skeleton and an early bootstrap fetch in the HTML",
  htmlKb: 6, skeleton: true, earlyFetch: true, bootstrapKb: 14, bundleCached: false,
  bundle: { transferKb: 95, parsedKb: 280 }, calls: CALLS,
});

boot({
  title: "D. Same as C on the next morning with the bundle cached",
  htmlKb: 6, skeleton: true, earlyFetch: true, bootstrapKb: 14, bundleCached: true,
  bundle: { transferKb: 95, parsedKb: 280 }, calls: CALLS,
});
```

Save the file as csr_boot.mjs and run `node csr_boot.mjs` in a terminal.

```plaintext
A. One big bundle and three API calls in a row
    308 ms  HTML shell arrives (2 KB)                   screen: blank white page
   2048 ms  bundle arrives (360 KB over the wire)
   4248 ms  bundle has run (1100 KB parsed)             screen: header and a spinner
   4702 ms  GET /api/me done
   5156 ms  GET /api/centre done
   5654 ms  GET /api/collections/today done
   5714 ms  rows rendered                               screen: today's entries
  first pixels at 4248 ms and real rows at 5714 ms

B. Reports and charts split into their own chunks
    308 ms  HTML shell arrives (2 KB)                   screen: blank white page
    988 ms  bundle arrives (95 KB over the wire)
   1548 ms  bundle has run (280 KB parsed)              screen: header and a spinner
   2002 ms  GET /api/me done
   2456 ms  GET /api/centre done
   2954 ms  GET /api/collections/today done
   3014 ms  rows rendered                               screen: today's entries
  first pixels at 1548 ms and real rows at 3014 ms

C. Split bundle plus a skeleton and an early bootstrap fetch in the HTML
    324 ms  HTML shell arrives (6 KB)                   screen: skeleton of the header and table
    830 ms  early GET /api/bootstrap done (14 KB)
   1004 ms  bundle arrives (95 KB over the wire)
   1564 ms  bundle has run (280 KB parsed)
   1624 ms  rows rendered                               screen: today's entries
  first pixels at 324 ms and real rows at 1624 ms

D. Same as C on the next morning with the bundle cached
    324 ms  HTML shell arrives (6 KB)                   screen: skeleton of the header and table
    324 ms  bundle read from the HTTP cache
    830 ms  early GET /api/bootstrap done (14 KB)
    884 ms  bundle has run (280 KB parsed)
    944 ms  rows rendered                               screen: today's entries
  first pixels at 324 ms and real rows at 944 ms
```

Here is what each part of the code does.

1. **PHONE.** A budget phone on a weak network with its round trip time and speed and the cost of running each KB of JavaScript.
2. **download and api.** The time for one file and for one API call that also waits on the server.
3. **boot.** Walks through the shell and the optional early fetch and the bundle and the API calls. It logs what the screen shows at each moment.
4. **The four calls at the end.** The original app and three improved versions.

Version A shows nothing until 4248 ms because the screen waits for the whole bundle to download and run. Version B splits the bundle but the three API calls still run in a row. Version C paints a skeleton at 324 ms and the data is already waiting when the bundle finishes. Version D adds a cached bundle and real rows arrive in under a second. The model ignores how parallel requests share bandwidth. Real numbers will differ but the order of the four results will not.

Try these changes yourself.

1. Set runMsPerKb to 0.5 for a fast laptop and see how small the gap between A and B becomes.
2. Make the today call return 120 KB and see which version suffers most.
3. Turn off earlyFetch in version C but keep the skeleton to see what each fix is worth alone.

---

## 8. Common Mistakes

These mistakes make a client rendered app slower than it needs to be.

- Shipping every screen of the app in the entry bundle.
- Leaving the HTML shell empty so users stare at a white page.
- Fetching data only after the app mounts and then fetching more in each child.
- Caching the HTML shell for a long time so users miss new deploys.
- Having no error boundary so one bad component blanks the page.
- Testing the first load only on a laptop with everything already cached.

---

## 9. Interview Questions

These questions check whether you can explain a CSR boot from start to finish.

| Question | Short Answer |
|---|---|
| What is client side rendering? | The server sends a small HTML shell and JavaScript in the browser builds the page and fetches its data. |
| Why is TTFB good but FCP late in CSR? | The server only sends a static file. Nothing contentful appears until the bundle runs. |
| What is a request waterfall? | Requests that start one after another because each needs the previous one to finish. |
| How do you break the waterfall? | Start the data request from the HTML and split code by route so the first screen needs less. |
| Why use hashed file names? | Each deploy gets new names so files can be cached for a year without serving stale code. |
| What happens if the bundle fails to load? | The user sees the empty shell. Add a fallback message and an error boundary. |
| When is CSR a good choice? | Logged in apps opened often on the same device where search and first visit speed matter less. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- In CSR the server sends a shell and the browser builds the page.
- The first screen waits for the bundle to download and run and then for data.
- TTFB is fast while FCP and LCP come late.
- Request waterfalls are the main cost on a first visit.
- Skeletons in the shell and early data requests and route splitting fix most of it.
- Hashed files with long caching make repeat visits fast.

The next lesson **How Server Side Rendering Works** moves the first render to the server so the HTML arrives with the content already inside it.
