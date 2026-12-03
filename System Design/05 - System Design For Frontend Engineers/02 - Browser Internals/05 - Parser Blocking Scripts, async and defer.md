# Parser Blocking Scripts, async and defer

*System Design For Frontend Engineers › Browser Internals*

Source: https://algorithmxlr8.io/frontend-system-design/parser-blocking-scripts-async-and-defer

A plain script tag is one of the most expensive lines you can put in a page. When the HTML parser reaches it the parser stops. It waits for the file to download and run and only then reads the next line. Nothing below that tag can appear on the screen in the meantime. Two small attributes change that behaviour. **async** and **defer** let the parser keep going while the file downloads. They differ in when the script runs and whether order is kept. Picking the right one for each script is a design decision that shows up directly in how fast a page appears.

![A classic script halts parsing while it downloads and runs at once in its place in page order. An async script downloads while parsing continues and runs the moment it lands in any order. A defer script also downloads during parsing and waits until parsing ends and then keeps page order](../images/parser-blocking-scripts-async-and-defer/overview.png)

*Three ways to load a script. Only one of them stops the parser.*

This lesson explains why classic scripts block the parser and how async and defer and module scripts behave. It gives a simple way to choose between them. You will read how a garba pass site in Vadodara cut its blank screen from about six seconds to two. A JavaScript demo replays the same page with three loading plans and prints when each script runs.

---

## 1. Understanding Script Loading

These terms describe how scripts and the parser share the main thread.

- **Classic script:** A script tag with no async or defer and no module type. It blocks the parser.
- **Parser blocking:** Stopping the HTML parser until something has finished.
- **async:** Download alongside parsing and run as soon as the file arrives.
- **defer:** Download alongside parsing and run after parsing ends in the order the tags appear.
- **Module script:** A script with type module. It is deferred by default and can use import.
- **DOMContentLoaded:** The event that fires once the HTML is parsed and every deferred script has run.

> 💡 **Think of It Like This**
> 
> Think about the evening news on a TV channel. The anchor reads the bulletin story by story from the script in front of her.
> 
> Sometimes the script says now we go live to our reporter. She stops and waits for the link to connect and for the reporter to finish. If the link takes a minute the whole bulletin stands still.
> 
> Recorded clips work differently. The editing team prepares them while she keeps reading. The moment a clip is ready the producer cuts to it even in the middle of a story. Clips play in whatever order they are finished.
> 
> Viewer messages pile up during the bulletin. She reads them at the very end in the order they came in.
> 
> **The bulletin is the HTML and the anchor is the parser. The live link is a classic script that stops everything. Recorded clips are async scripts that cut in when ready. Viewer messages at the end are deferred scripts that wait and keep their order.**

---

## 2. Why a Classic Script Stops the Parser

A classic script runs at the exact point where its tag sits. It may call `document.write` and add markup right there. It may read the DOM built so far and expect nothing after it to exist yet. The browser has to honour those old rules so it stops and waits.

![The parser reads the head and finds a classic script tag. It waits for the download and runs the script on the main thread. Only then does the parser carry on with the body and content can finally paint](../images/parser-blocking-scripts-async-and-defer/classic.png)

*Every step in black is time when nothing new reaches the screen.*

The preload scanner softens this by starting later downloads early. It cannot remove the wait for the script itself. A script in the head that takes a second to arrive still keeps the body unparsed for that second. A classic script also waits for any stylesheet above it before it runs. So a slow stylesheet and a script together can hold the parser for much longer than either alone.

For years the common advice was to move scripts to the end of the body. That works because almost nothing is left to parse when the script is reached. The download still starts late unless the scanner spots it early. Today defer in the head is the cleaner choice. The download starts at once and the parser is never stopped.

---

## 3. How async and defer Behave

Both attributes work only on scripts with a src. They are ignored on inline classic scripts.

| Behaviour | Classic | async | defer |
|---|---|---|---|
| Stops the parser while downloading | Yes | No | No |
| When it runs | At once in its place | As soon as it arrives | After the HTML is fully parsed |
| Order between scripts | Page order | Whichever arrives first | Page order |
| Can it pause parsing when it runs | Yes | Yes if parsing is still going | No. Parsing is already done |
| DOMContentLoaded waits for it | Yes | No | Yes |

async is the right fit for scripts that depend on nothing and that nothing depends on. Analytics and chat widgets are classic examples. defer is the right fit for your own app code. It usually needs the full DOM and often needs another script to run first.

- **async**: Runs the moment it lands. Order is not kept and it can interrupt parsing when it arrives. Best for analytics and widgets that stand alone.
- **defer**: Waits until parsing is done and then runs in page order before DOMContentLoaded. Best for app code and anything that touches the DOM.

If a tag has both attributes then async wins. The defer was only a fallback for very old browsers.

---

## 4. Module Scripts and Injected Scripts

Two more cases cover nearly every modern app.

```html
<script type="module" src="/js/main.js"></script>
<script type="module" async src="/js/widget.js"></script>
<script>
  const s = document.createElement("script");
  s.src = "/js/chat.js";
  document.head.append(s);
</script>
```

- **Module scripts** are deferred without any attribute. You do not add defer. Adding async makes them run as soon as they and their imports are ready. Unlike classic scripts an inline module is deferred too.
- **Scripts inserted from JavaScript** behave like async. Set `s.async = false` on each one if several must run in the order you added them.
- **Old scripts that call document.write** break when loaded async or deferred. The browser ignores the write and logs a warning.

Use this quick check to choose for each script on a page.

![If a script must run before the first paint use a small inline script in the head. Otherwise if it needs the DOM or another script use defer or type module. If it needs neither use async so it runs whenever it is ready](../images/parser-blocking-scripts-async-and-defer/choose.png)

*Three questions cover almost every script you will ever need.*

The first branch is rare but real. A tiny inline script that reads the saved theme and sets a dark class on the html element must run before paint. Otherwise users see a white flash before the dark theme kicks in. Keep such scripts to a few lines.

> **Golden Rule**
> 
> Default to defer for your own code and async for independent third party code. A classic script in the head needs a written reason.

---

## 5. A Real Story: The Garba Pass Page That Stayed Blank

Vadodara is known across Gujarat for its Navratri garba nights. A startup there sells passes for the biggest garba grounds in the city. Almost all sales happen in a few weeks before the festival and mostly on phones.

On the first evening of sales product head Krupa Mehta watched the numbers. Many visitors opened the pass page and left before it showed anything. Frontend developer Parth Joshi tested on a mid range phone over 4G. The page stayed blank for about 5.8 s.

The Performance panel showed why. Six classic scripts sat in the head. A tag manager and an A/B testing tool and a chat widget came first. Then jQuery and a seat map plugin and the app code. The parser could not reach a single line of the body until all six had downloaded and run.

> 💡 **Step by Step**
> 
> - jQuery and the seat map plugin and the app code got defer. They kept their order and ran after parsing.
> - The tag manager and the chat widget got async because nothing depended on them.
> - The A/B testing tool had been classic on purpose so the page would not flicker. The team moved the test decision to the server and removed the script.
> - The Book Pass button became a real link to the booking page. A tap before the app code ran still worked.
> - He tested the page with the network throttled and checked the order of scripts in the console.

![jQuery and the seat map and the app code went from classic in the head to defer in the same order. The tag manager and chat widget went from classic to async. The flicker guard script was removed and the test was decided on the server. First content on 4G went from about 5.8 s to about 1.9 s](../images/parser-blocking-scripts-async-and-defer/story.png)

*Same scripts and same size. They just stopped standing in the doorway.*

First content now appeared in about 1.9 s. The seat map still became interactive a little later because its code ran after parsing. The early link meant nobody was stuck in that gap. Krupa saw far fewer visitors leave the pass page during the second week of sales.

---

## 6. Replay Three Loading Plans

This demo loads the same four scripts in three ways. vendor.js is a library and app.js needs it. analytics.js and chat.js stand alone. Every download starts at 0 ms because the preload scanner finds the tags early.

The code needs Node.js 18 or newer and uses no packages.

```js
const FILES = {
  "vendor.js": { fetch: 900, run: 150 },
  "app.js": { fetch: 500, run: 120, needs: "vendor.js" },
  "analytics.js": { fetch: 700, run: 40 },
  "chat.js": { fetch: 400, run: 80 },
};
const TAG_MS = 5;
const BODY_MS = 600;

function loadPage(modes) {
  const scripts = Object.entries(modes).map(([file, mode]) => ({ file, mode, ...FILES[file] }));
  const asyncQueue = scripts.filter((s) => s.mode === "async").sort((a, b) => a.fetch - b.fetch);
  const ran = new Set();
  const log = [];
  let t = 0;

  const run = (s, why) => {
    const ok = !s.needs || ran.has(s.needs);
    log.push(`   ${`${t} ms`.padStart(8)}  ${s.file.padEnd(14)}${s.mode.padEnd(8)}${why}${ok ? "" : `  ERROR ${s.needs} has not run yet`}`);
    ran.add(s.file);
    t += s.run;
  };
  const waitUntil = (time) => {
    while (asyncQueue.length && asyncQueue[0].fetch <= time) {
      const s = asyncQueue.shift();
      t = Math.max(t, s.fetch);
      run(s, "ran as soon as it arrived");
    }
    t = Math.max(t, time);
  };
  const parse = (ms) => {
    let left = ms;
    while (left > 0) {
      const next = asyncQueue[0];
      if (next && next.fetch < t + left) {
        const step = Math.max(0, next.fetch - t);
        left -= step;
        t += step;
        asyncQueue.shift();
        run(next, "paused the parser");
      } else {
        t += left;
        left = 0;
      }
    }
  };

  for (const s of scripts) {
    parse(TAG_MS);
    if (s.mode !== "classic") continue;
    waitUntil(s.fetch);
    run(s, "parser waited for it");
  }
  const bodyStarts = t;
  parse(BODY_MS);
  const parsed = t;
  for (const s of scripts.filter((x) => x.mode === "defer")) {
    waitUntil(s.fetch);
    run(s, "ran in order after parsing");
  }
  const domReady = t;
  waitUntil(Infinity);
  return { log, bodyStarts, parsed, domReady };
}

const PLANS = [
  ["Every script classic in the head", { "vendor.js": "classic", "app.js": "classic", "analytics.js": "classic", "chat.js": "classic" }],
  ["defer for the app and async for the rest", { "vendor.js": "defer", "app.js": "defer", "analytics.js": "async", "chat.js": "async" }],
  ["async on every script", { "vendor.js": "async", "app.js": "async", "analytics.js": "async", "chat.js": "async" }],
];

console.log("All four downloads start at 0 ms because the preload scanner finds them early.");
PLANS.forEach(([title, modes], i) => {
  const { log, bodyStarts, parsed, domReady } = loadPage(modes);
  console.log(`\n${i + 1}. ${title}`);
  for (const line of log) console.log(line);
  console.log(`   body parsing starts at ${bodyStarts} ms and ends at ${parsed} ms. DOMContentLoaded fires at ${domReady} ms`);
});
```

Save the file as script_loading.mjs and run `node script_loading.mjs` in a terminal.

```plaintext
All four downloads start at 0 ms because the preload scanner finds them early.

1. Every script classic in the head
     900 ms  vendor.js     classic parser waited for it
    1055 ms  app.js        classic parser waited for it
    1180 ms  analytics.js  classic parser waited for it
    1225 ms  chat.js       classic parser waited for it
   body parsing starts at 1305 ms and ends at 1905 ms. DOMContentLoaded fires at 1905 ms

2. defer for the app and async for the rest
     400 ms  chat.js       async   paused the parser
     700 ms  analytics.js  async   ran as soon as it arrived
     900 ms  vendor.js     defer   ran in order after parsing
    1050 ms  app.js        defer   ran in order after parsing
   body parsing starts at 20 ms and ends at 700 ms. DOMContentLoaded fires at 1170 ms

3. async on every script
     400 ms  chat.js       async   paused the parser
     500 ms  app.js        async   paused the parser  ERROR vendor.js has not run yet
     700 ms  analytics.js  async   paused the parser
     900 ms  vendor.js     async   ran as soon as it arrived
   body parsing starts at 20 ms and ends at 860 ms. DOMContentLoaded fires at 860 ms
```

Here is what each part of the code does.

1. **FILES.** Download and run times for each script. app.js lists vendor.js as a need.
2. **run.** Logs a script and moves the main thread clock forward. It flags an error if a needed script has not run.
3. **waitUntil.** Lets time pass while running any async script that arrives in the meantime.
4. **parse.** Parses for a given time but stops to run async scripts that land in the middle.
5. **loadPage.** Parses the head and waits for classic scripts. Then it parses the body and runs deferred scripts in order before DOMContentLoaded.

![All classic in the head starts the body at 1305 ms and reaches DOM ready at 1905 ms. Slow but correct. Defer for the app with async for the rest starts the body at 20 ms and DOMContentLoaded fires at 1170 ms. Fast and correct. Async on every script starts the body at 20 ms and is ready at 860 ms but app.js runs before vendor.js](../images/parser-blocking-scripts-async-and-defer/plans.png)

*The fastest plan is not the correct one. The middle plan is both.*

Plan two starts parsing the body more than a second earlier than plan one. Plan three looks even faster yet it breaks the app because app.js runs before the library it needs. It also shows that DOMContentLoaded does not wait for async scripts. vendor.js runs after the event has already fired.

Try these changes yourself.

1. Give vendor.js a download time of 300 ms and see plan three stop showing the error. It only works by luck.
2. Make analytics.js classic in plan two and watch the body start late again.
3. Raise BODY_MS to 2000 and see how async scripts now pause the parser in the middle.

---

## 7. Common Mistakes

These mistakes come up again and again in real pages.

- Leaving third party scripts as classic tags in the head.
- Putting async on scripts that depend on each other.
- Expecting DOMContentLoaded to fire only after async scripts have run.
- Adding defer to an inline script and expecting it to wait.
- Loading an old script that calls document.write with async.
- Showing buttons that do nothing until deferred code runs with no fallback.

---

## 8. Interview Questions

These questions check whether you can explain script loading clearly.

| Question | Short Answer |
|---|---|
| Why does a classic script block the parser? | It may write markup or read the DOM at its exact position so the parser must wait for it to run. |
| What is the difference between async and defer? | Both download alongside parsing. async runs on arrival in any order. defer runs after parsing in page order. |
| Does DOMContentLoaded wait for async scripts? | No. It waits for deferred scripts only. |
| How do module scripts load by default? | They are deferred. Adding async makes them run as soon as they and their imports are ready. |
| How do you keep order for scripts you inject from JavaScript? | Set async to false on each one before adding it. |
| When is a blocking inline script acceptable? | When it is tiny and must run before paint such as setting the saved theme. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- A classic script halts the parser until it downloads and runs.
- async downloads in parallel and runs on arrival in any order.
- defer downloads in parallel and runs after parsing in page order.
- Module scripts are deferred without any attribute and injected scripts act like async.
- Use defer for app code and async for independent third party code.
- DOMContentLoaded waits for deferred scripts but not for async ones.

The next lesson **Critical Rendering Path** puts HTML and CSS and scripts together and shows how to measure and shorten the path to the first paint.
