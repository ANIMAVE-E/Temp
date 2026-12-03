# Prerendering and Speculation Rules

*System Design For Frontend Engineers › Rendering Patterns*

Source: https://algorithmxlr8.io/frontend-system-design/prerendering-and-speculation-rules

Most page loads start only after the tap. The user taps a link and then waits while the browser fetches the next page and draws it. Yet the page often knows what the user will open next. Readers of a home page open the top story. Shoppers on a list open a product. **Speculation rules** let a page tell the browser which links to get ready early. The browser can fetch the next page in advance or even **prerender** it in full out of sight. When the tap comes the finished page is swapped in almost at once.

![A normal navigation starts when the user taps and then loads the HTML and the files before it paints. A prerendered navigation loads the page out of sight while the pointer rests on the link so the ready page shows at once after the tap](../images/prerendering-and-speculation-rules/overview.png)

*Prerendering moves the whole page load to before the tap.*

The word prerendering is also used for pages built at deploy time. In this lesson it means the browser rendering the next page before the user asks for it. You will learn the difference between prefetch and prerender and how to write the rules and pick an eagerness. You will see what code must change in a page that may be prerendered and what it all costs. A news site in Ranchi shows how one careless rule logged readers out. A demo then replays a reading session under four settings.

---

## 1. Understanding Prerendering and Speculation Rules

These terms come up whenever a team adds speculation to a site.

- **Speculation:** Loading something before the user asks for it based on a good guess.
- **Speculation rules:** A JSON block inside `<script type="speculationrules">` that lists which links the browser may prefetch or prerender.
- **Prefetch:** Fetching only the HTML of the next page ahead of time. Its files and its rendering wait for the real visit.
- **Prerender:** Loading and rendering the whole next page in a hidden state with its scripts running.
- **Eagerness:** How strong a signal the browser waits for before it starts.
- **Activation:** The moment a prerendered page becomes the visible page after the user opens it.
- **List rule and document rule:** A list rule names exact URLs. A document rule matches links on the page by URL pattern or CSS selector.

> 💡 **Think of It Like This**
> 
> Think about a halwai who fries jalebis outside his sweet shop on a Sunday morning. Jalebis taste best in the first few minutes. If he fries a batch for every person who walks past half of them go cold and get thrown away. If he waits until a family pays they stand around for five minutes.
> 
> So he watches. When a family slows down and stares at the tray he drops a fresh batch into the oil. By the time they point and pay the jalebis are ready. He also keeps the batter mixed and the syrup warm all morning because that costs very little.
> 
> **Frying a batch early is prerendering. Keeping the batter ready is prefetching. How close a family must come before he fries is eagerness. Cold jalebis in the bin are pages nobody opened and they cost data and server work for nothing.**

---

## 2. Prefetch and Prerender

Both actions use the same rules file. They differ in how much work the browser does before the tap.

| Question | Prefetch | Prerender |
|---|---|---|
| What loads early | Only the HTML of the next page | The HTML and its CSS and scripts and images |
| Does page code run | No | Yes in a hidden state |
| Gain on the tap | No wait for the HTML | The page shows almost at once |
| Cost when unused | One HTML response | A full page load and its server work |
| Safe eagerness | Moderate and sometimes immediate | Moderate or conservative |

Older tags still exist. The `link rel="prefetch"` hint fetches a single file into the cache and has its own lesson later. The old `link rel="prerender"` tag no longer does a full prerender in Chrome. Speculation rules are the current way to prepare whole pages.

---

## 3. Writing Speculation Rules

A rules block sits in the HTML like any other script. Browsers that do not understand its type simply ignore it.

```html
<script type="speculationrules">
{
  "prerender": [
    {
      "where": {
        "and": [
          { "href_matches": "/news/*" },
          { "not": { "selector_matches": ".no-prerender" } }
        ]
      },
      "eagerness": "moderate"
    },
    {
      "urls": ["/news/jharkhand-budget-highlights"],
      "eagerness": "immediate"
    }
  ]
}
</script>
```

1. **prerender** holds rules for full prerendering. A **prefetch** key with the same shape would fetch only the HTML.
2. **where** makes a document rule. Here it matches every story link except links marked with the class no-prerender.
3. **urls** makes a list rule for exact addresses. Here it is the lead story that most readers open.
4. **eagerness** decides how early the browser begins.

Rules can also come from a JSON file named in a `Speculation-Rules` response header. That helps when a team cannot easily change the HTML of every page.

![Immediate acts as soon as the browser reads the rule and suits one or two links that most users open. Moderate acts when the pointer rests on a link and suits story and product links. Conservative acts when the pointer or finger presses down and suits heavy pages](../images/prerendering-and-speculation-rules/eagerness.png)

*Stronger signals waste less. Weaker signals give more head start.*

On a desktop moderate starts after the pointer rests on a link for about 200 ms or on pointer down if that comes first. A fourth level called eager is meant to sit between immediate and moderate. Phones have no hover so moderate gets less warning there. Check how it behaves on real phones before counting on it.

> **Golden Rule**
> 
> Prerender only the pages most users open next and only once they show intent. Every wrong guess costs the user data and costs your server a full page.

---

## 4. Code That Runs Before Anyone Looks

A prerendered page runs its scripts while it is still hidden. Code that assumes a person is looking can do the wrong thing.

![A page loads with speculation rules. When a link matches and its signal fires the next page loads and renders out of sight. If the user opens it activation shows the page at once. If not the prerender is thrown away](../images/prerendering-and-speculation-rules/lifecycle.png)

*A prerendered page lives a short hidden life before anyone sees it.*

- `document.prerendering` is true while the page is hidden in a prerender.
- The `prerenderingchange` event fires when the page is activated.
- The navigation timing entry has an `activationStart` value. Subtract it from paint times to measure what the user actually waited.
- Browsers hold back APIs that would show a prompt to the user until activation.
- The server sees a `Sec-Purpose` request header that marks the request as a prefetch or a prerender.

Anything that counts a view or starts a clock should wait for activation. A small helper keeps that tidy.

```js
function whenActivated(fn) {
  if (document.prerendering) {
    document.addEventListener("prerenderingchange", fn, { once: true });
  } else {
    fn();
  }
}

whenActivated(() => {
  sendPageView(location.pathname);
  startAdRefreshTimer();
});
```

---

## 5. Costs and Limits

Speculation spends data and server work now to save time later. Keep the spend under control.

| Concern | What Happens | What to Do |
|---|---|---|
| Unused prerenders | The user pays data for pages never opened | Use moderate or conservative for most links |
| Server load | Every speculation is a real request | Exclude heavy pages and watch requests by Sec-Purpose |
| Analytics | Hidden pages count as views | Send views only after activation |
| State changing URLs | A plain logout or add to cart link runs early | Make those actions POST forms and exclude their URLs |
| Browser support | Chromium based browsers act on the rules today | Treat rules as a bonus since other browsers ignore them |
| Browser limits | Browsers cap how many pages they prepare and skip it when data saver is on | Never depend on speculation for basic speed |

Speculation rules help full page navigations. A single page app that swaps routes with JavaScript gets nothing from them and needs its own route prefetching. That gets a lesson of its own later.

- **Back Forward Cache**: Keeps a page the user just left so Back and Forward restore it at once. It needs no rules but only works for pages already visited.
- **Speculation Rules**: Prepares pages the user has not visited yet. It needs rules and guesses and every wrong guess has a cost.

---

## 6. A Real Story: The News Site That Logged Its Readers Out

Ranchi is the capital of Jharkhand. A digital news outlet there publishes local news in Hindi and English. Most readers open the home page on a phone and then tap into three or four stories.

Each story took about 2.6 s to appear after the tap on a mid range phone. Product head Pratibha Toppo wanted that to feel instant. Developer Saket Sahay read about speculation rules and shipped one rule that afternoon. It prerendered every link on the home page with immediate eagerness.

Stories did open instantly in Chrome. By the next morning three other things had happened. Page views had shot up and the most read list was full of stories nobody had opened. Server load had roughly tripled. Worst of all readers kept finding themselves logged out. The menu had a plain logout link and the browser had been prerendering it.

> 💡 **Step by Step**
> 
> - Saket turned logout into a small form that sends a POST request so no link can trigger it.
> - The prerender rule now matched only story links with moderate eagerness.
> - He marked the live blog with the no-prerender class because it polls for updates every few seconds.
> - A list rule prerendered the lead story with immediate eagerness since most readers open it.
> - He moved the page view call and the ad refresh timer behind the activation helper.
> - He logged the Sec-Purpose header so speculative requests showed up apart from real visits.

![Before the rules the lead story took about 2.6 s to open on a phone. Immediate on every link made it instant but tripled server load and inflated page views and logged readers out. The careful rules kept the same speed with server load about 15 percent higher and real page views](../images/prerendering-and-speculation-rules/story.png)

*The careful rule kept the speed and dropped the side effects.*

The lead story now opened in about 0.3 s on phones running Chrome. Other stories opened faster on laptops where hover gives an early hint. Readers on browsers without support saw the same site as before.

---

## 7. Replay a Reading Session in Code

This demo models a home page with ten stories and a live blog and a logout link. A reader with a mouse rests on five links and opens three. The demo replays that session under four settings and reports the waste and the wait and the side effects.

The code needs Node.js 18 or newer and uses no packages.

```js
const LOAD_MS = 1200;
const ACTIVATE_MS = 60;
const HOVER_TRIGGER_MS = 200;
const PRESS_MS = 90;
const PAGE_KB = 420;

const LINKS = [
  ...Array.from({ length: 10 }, (_, i) => ({ href: `/news/story-${i + 1}`, cls: "" })),
  { href: "/news/live-blog", cls: "no-prerender" },
  { href: "/logout", cls: "" },
];

const SESSION = [
  { href: "/news/story-3", restMs: 120, opens: false },
  { href: "/news/story-1", restMs: 1500, opens: true },
  { href: "/news/story-7", restMs: 350, opens: false },
  { href: "/news/story-4", restMs: 700, opens: true },
  { href: "/news/story-9", restMs: 150, opens: true },
];

const STORIES = { and: [{ href_matches: "/news/*" }, { not: { selector_matches: ".no-prerender" } }] };

const CONFIGS = [
  { name: "No speculation rules", rules: [] },
  { name: "Prerender every link with immediate", rules: [{ where: { href_matches: "/*" }, eagerness: "immediate" }] },
  { name: "Prerender stories with moderate", rules: [{ where: STORIES, eagerness: "moderate" }] },
  { name: "Prerender stories with conservative", rules: [{ where: STORIES, eagerness: "conservative" }] },
];

function matches(cond, link) {
  if (cond.and) return cond.and.every((c) => matches(c, link));
  if (cond.not) return !matches(cond.not, link);
  if (cond.href_matches) return new RegExp(`^${cond.href_matches.replace(/\*/g, ".*")}$`).test(link.href);
  if (cond.selector_matches) return link.cls === cond.selector_matches.slice(1);
  return false;
}

function eagernessFor(rules, href) {
  const link = LINKS.find((l) => l.href === href);
  const rule = rules.find((r) => matches(r.where, link));
  return rule ? rule.eagerness : null;
}

function replay(config) {
  const started = new Map();
  for (const link of LINKS) {
    if (eagernessFor(config.rules, link.href) === "immediate") started.set(link.href, Infinity);
  }
  const waits = [];
  for (const step of SESSION) {
    const eagerness = eagernessFor(config.rules, step.href);
    const press = step.opens ? PRESS_MS : 0;
    if (!started.has(step.href) && eagerness === "moderate" && step.restMs >= HOVER_TRIGGER_MS) {
      started.set(step.href, step.restMs - HOVER_TRIGGER_MS + press);
    }
    if (!started.has(step.href) && step.opens && (eagerness === "moderate" || eagerness === "conservative")) {
      started.set(step.href, PRESS_MS);
    }
    if (step.opens) {
      const lead = started.get(step.href);
      const wait = lead === undefined ? LOAD_MS : Math.max(ACTIVATE_MS, LOAD_MS - lead);
      waits.push([step.href.replace("/news/", ""), wait]);
    }
  }
  const opened = SESSION.filter((s) => s.opens).map((s) => s.href);
  const used = opened.filter((h) => started.has(h)).length;
  const wasted = started.size - used;
  const average = Math.round(waits.reduce((n, [, w]) => n + w, 0) / waits.length);
  const countedOnLoad = started.size + opened.filter((h) => !started.has(h)).length;
  console.log(config.name);
  console.log(`  speculative loads ${started.size}  used ${used}  wasted ${wasted} ${wasted === 1 ? "page" : "pages"} or ${wasted * PAGE_KB} KB`);
  console.log(`  wait after each tap  ${waits.map(([h, w]) => `${h} ${w} ms`).join("  ")}  average ${average} ms`);
  console.log(`  logout page prerendered  ${started.has("/logout") ? "yes and the reader is logged out" : "no"}`);
  console.log(`  page views counted on load ${countedOnLoad}  counted on activation ${opened.length}\n`);
}

console.log(`Home page has ${LINKS.length} links. The reader rests the mouse on 5 of them and opens 3.\n`);
for (const config of CONFIGS) replay(config);
```

Save the file as speculate.mjs and run `node speculate.mjs` in a terminal.

```plaintext
Home page has 12 links. The reader rests the mouse on 5 of them and opens 3.

No speculation rules
  speculative loads 0  used 0  wasted 0 pages or 0 KB
  wait after each tap  story-1 1200 ms  story-4 1200 ms  story-9 1200 ms  average 1200 ms
  logout page prerendered  no
  page views counted on load 3  counted on activation 3

Prerender every link with immediate
  speculative loads 12  used 3  wasted 9 pages or 3780 KB
  wait after each tap  story-1 60 ms  story-4 60 ms  story-9 60 ms  average 60 ms
  logout page prerendered  yes and the reader is logged out
  page views counted on load 12  counted on activation 3

Prerender stories with moderate
  speculative loads 4  used 3  wasted 1 page or 420 KB
  wait after each tap  story-1 60 ms  story-4 610 ms  story-9 1110 ms  average 593 ms
  logout page prerendered  no
  page views counted on load 4  counted on activation 3

Prerender stories with conservative
  speculative loads 3  used 3  wasted 0 pages or 0 KB
  wait after each tap  story-1 1110 ms  story-4 1110 ms  story-9 1110 ms  average 1110 ms
  logout page prerendered  no
  page views counted on load 3  counted on activation 3
```

Here is what each part of the code does.

1. **LINKS and SESSION.** The links on the page and how long the reader rests on each one and whether they open it.
2. **CONFIGS.** Four sets of rules written in the same shape as real speculation rules.
3. **matches.** Checks a link against href_matches or selector_matches. It combines conditions through the `and` and `not` keys.
4. **replay.** Starts prerenders at load or after a 200 ms rest or on pointer down. It then works out how long each tap waits.

Immediate makes every tap take 60 ms but wastes nine pages and prerenders the logout link. Moderate wastes one page and averages 593 ms. Conservative wastes nothing but saves only the 90 ms between pointer down and the click. Counting views on load gives 12 under immediate while counting on activation always gives the true 3. Real browsers also cap how many pages they prepare and the model leaves that out.

Try these changes yourself.

1. Raise LOAD_MS to 3000 to model a slow phone and compare moderate with conservative.
2. Add a prefetch setting that saves only the HTML part of LOAD_MS.
3. Remove the not condition and see the live blog get prerendered.

---

## 8. Common Mistakes

These mistakes turn a speed trick into a bug.

- Prerendering every link with immediate eagerness.
- Leaving logout or add to cart as plain links that change state on a GET request.
- Sending analytics or starting timers before the page is activated.
- Measuring load time from navigation start instead of activationStart.
- Expecting speculation rules to speed up route changes inside a single page app.
- Testing only on a desktop and assuming phones behave the same.

---

## 9. Interview Questions

These questions check whether you can use speculation safely.

| Question | Short Answer |
|---|---|
| What are speculation rules? | A JSON script block that tells the browser which links to prefetch or prerender ahead of the tap. |
| How is prefetch different from prerender? | Prefetch gets only the HTML. Prerender loads and renders the whole page with its scripts. |
| What does eagerness control? | How early the browser acts. It can start at once or on a rest over the link or on a press. |
| How does a page know it is prerendered? | document.prerendering is true and the prerenderingchange event fires on activation. |
| Why can prerendering log users out? | A plain logout link is a GET request and the prerender runs it. |
| What happens in browsers without support? | They ignore the script type and load pages as usual. |
| When would you choose conservative? | For heavy pages or costly server work where a wrong guess is expensive. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Speculation rules tell the browser which pages to prepare early.
- Prefetch gets the HTML while prerender builds the whole page.
- Eagerness trades wasted work against head start.
- Wait for activation before counting views or starting timers.
- Exclude logout style URLs and pages that poll.
- Unsupported browsers ignore the rules so nothing breaks.

The next lesson **SEO and Rendering Choices** looks at how search engines and link preview bots read pages built in each rendering style.
