# Third Party Script Impact

*System Design For Frontend Engineers › Performance*

Source: https://algorithmxlr8.io/frontend-system-design/third-party-script-impact

Analytics and chat widgets and ad pixels and A/B tests all arrive as one line of script from another company. Each line looks free. Together they often cost more than your own code. **Third party script impact** is about measuring that cost and loading each script only when it earns its place.

![Third party scripts cost in four ways. New origins and extra bytes on the network and long tasks on the main thread. Hidden pages and shifting ads in rendering and code you do not control](../images/third-party-script-impact/overview.png)

*Every tag you add costs your users something.*

This lesson covers what these scripts cost and how to measure them and the loading patterns that tame them. An Ajmer store shows a cleanup and a Node demo models the gain. **Performance Budgets** already showed how to cap what ships.

---

## 1. Understanding Third Party Scripts

Any script served from an origin you do not own counts.

- **Tag manager:** A script that loads other tags chosen in a web dashboard.
- **Pixel:** A small script or image request that reports a visit to an ad network.
- **Widget:** A visible feature such as chat or reviews built and hosted by a vendor.
- **Anti flicker snippet:** Code from A/B tools that hides the page until the test loads.
- **Consent:** The visitor's choice about tracking that decides which tags may run.

> 💡 **Think of It Like This**
> 
> You invite a few relatives to a small family function at home. Each one brings a friend and each friend brings one more. Soon the hall is full of people you never invited.
> 
> They eat the food and block the door and nobody can find the host.
> 
> **Your page is the function. Each tag is a relative. The friends of friends are the extra scripts each tag pulls in.**

---

## 2. Where the Cost Hides

Third party code hurts in ways that are easy to miss in a code review.

| Cost | What Happens | Metric Hurt |
|---|---|---|
| New origins | DNS and TCP and TLS for each vendor | LCP |
| Script bytes | Download and parse on a slow phone | LCP and INP |
| Long tasks | Vendor code runs while the user taps | INP |
| Sync script in the head | Parsing stops until it loads | FCP and LCP |
| Anti flicker snippet | Page stays hidden for up to a few seconds | FCP and LCP |
| Late banners and ads | Content jumps when they appear | CLS |

![One tag manager snippet loads tags added by the marketing team. Each tag loads its own scripts and those call more origins. Nobody in code review saw any of it](../images/third-party-script-impact/chain.png)

*The tag manager is the side door into your page.*

---

## 3. Measure Before You Cut

You cannot argue with marketing without numbers.

1. Open the Lighthouse report and read the third party summary. It lists each vendor with its bytes and main thread time.
2. Record the Performance panel and group the bottom up view by domain.
3. Use request blocking in DevTools to block one vendor and reload. The difference is its real cost.
4. Ask each owner why the tag exists. Tags nobody claims go first.

**Measuring Performance with Lighthouse** explained how to read that report.

---

## 4. Load Each Script at the Right Moment

Most vendors do not need to run before your page is usable.

![Analytics is deferred after load. The chat widget loads on a tap of a light button. The reviews widget loads when the visitor scrolls near it. Ad pixels wait for consent and an unused A/B test is removed](../images/third-party-script-impact/ladder.png)

*Each script gets the latest moment that still works.*

```html
<script src="https://analytics.example.com/a.js" defer></script>
<button id="chat-open" type="button">Chat with us</button>
<script>
  document.getElementById("chat-open").addEventListener("click", () => {
    const s = document.createElement("script");
    s.src = "https://chat.example.com/widget.js";
    document.head.appendChild(s);
  }, { once: true });
</script>
```

- **Async or Defer**: Stops the script blocking parsing. It still downloads early and still runs on the main thread.
- **Load on Intent**: Waits for a tap or a scroll or consent. Most visitors never pay the cost at all.

- Reserve space for ads and banners so they do not push content down.
- Self host small static scripts where the vendor allows it. One less origin to connect to.
- Add `integrity` hashes to static vendor files and a Content Security Policy that lists allowed origins.
- Some teams run tags in a web worker with tools like `Partytown`. It helps but not every tag works there so test each one.

> **Golden Rule**
> 
> A third party script must justify its cost like any feature. Load it on intent when you can and remove it when nobody owns it.

---

## 5. A Real Story: The Rose Shop With Too Many Guests

Ajmer sits next to Pushkar and its rose gardens. A small company there sells gulkand and rose water and attar online. Most orders come from phones after a festival sale message.

Founder Ritu Garg saw the product page get slower after every campaign. Developer Deepak Kumawat blocked vendors one by one in DevTools and found nine origins and over a second of blocking time.

> 💡 **Step by Step**
> 
> - An A/B test that ended months ago still hid the page with its snippet. He removed it.
> - Analytics and the tag manager moved to defer.
> - The chat widget became a light button that loads the real widget on a tap.
> - Reviews loaded when the visitor scrolled near them.
> - Lead Sunil Jangid made ad pixels wait for consent and added a review step for new tags.

![Before the cleanup third party bytes were about 825 KB from 9 origins with about 1180 ms of blocking time and a rough LCP of 2.9 s. After it they were about 140 KB from 2 origins with about 210 ms and 1.9 s](../images/third-party-script-impact/story.png)

*Fewer guests on first load and the page breathes.*

---

## 6. Model the Cleanup in JavaScript

This demo adds up six vendors for three setups. Costs are made up but plausible. It needs Node.js 18 or newer and no packages.

```js
const KB_PER_MS = 0.2;
const RTT = 150;
const OWN_LCP = 1800;

const SCRIPTS = [
  { name: "A/B test snippet", kb: 45, mainMs: 180, origins: 1, blocks: true, plan: "remove" },
  { name: "tag manager", kb: 90, mainMs: 220, origins: 1, blocks: false, plan: "defer" },
  { name: "analytics", kb: 50, mainMs: 90, origins: 1, blocks: false, plan: "defer" },
  { name: "ad pixel x3", kb: 120, mainMs: 260, origins: 3, blocks: false, plan: "consent" },
  { name: "chat widget", kb: 380, mainMs: 520, origins: 2, blocks: false, plan: "facade" },
  { name: "reviews widget", kb: 140, mainMs: 210, origins: 1, blocks: false, plan: "lazy" },
];

const LONG_TASK = 50;
const blocking = (ms) => Math.max(0, ms - LONG_TASK);

function measure(label, pick) {
  const out = { label, kb: 0, origins: 0, main: 0, tbt: 0, delay: 0 };
  for (const s of SCRIPTS) {
    const mode = pick(s);
    if (mode === "skip") continue;
    out.kb += s.kb;
    out.origins += s.origins;
    out.main += s.mainMs;
    out.tbt += blocking(s.mainMs);
    if (mode === "sync") out.delay += RTT * 2 + s.kb / KB_PER_MS + s.mainMs;
  }
  out.lcp = OWN_LCP + out.delay + Math.round(out.main * 0.3);
  return out;
}

const rows = [
  measure("as added", (s) => (s.blocks ? "sync" : "async")),
  measure("all async and deferred", () => "async"),
  measure("after the cleanup", (s) => (s.plan === "defer" ? "async" : "skip")),
];

const pad = (v, n) => String(v).padEnd(n);
console.log("first load of the product page on a mid range phone");
console.log(`${pad("setup", 24)}${pad("third party KB", 16)}${pad("origins", 9)}${pad("main thread", 13)}${pad("blocking", 10)}rough LCP`);
for (const r of rows) {
  console.log(`${pad(r.label, 24)}${pad(r.kb, 16)}${pad(r.origins, 9)}${pad(`${r.main} ms`, 13)}${pad(`${r.tbt} ms`, 10)}${r.lcp} ms`);
}
console.log("\nafter the cleanup the chat widget loads on a tap and reviews load on scroll");
console.log("ad pixels load only after the visitor accepts tracking");
console.log("rough model with made up costs and not a browser");
```

Save it as third_party.mjs and run `node third_party.mjs` in a terminal.

```plaintext
first load of the product page on a mid range phone
setup                   third party KB  origins  main thread  blocking  rough LCP
as added                825             9        1480 ms      1180 ms   2949 ms
all async and deferred  825             9        1480 ms      1180 ms   2244 ms
after the cleanup       140             2        310 ms       210 ms    1893 ms

after the cleanup the chat widget loads on a tap and reviews load on scroll
ad pixels load only after the visitor accepts tracking
rough model with made up costs and not a browser
```

Making everything async moves LCP from 2949 ms to 2244 ms but blocking time stays at 1180 ms. Only loading on intent cuts the main thread work. It is a rough model and not a browser.

---

## 7. Common Mistakes

These keep coming back.

- **Tags added outside code review.** The tag manager lets anyone ship script to production.
- **Thinking async fixes everything.** The script still runs on the main thread.
- **Anti flicker snippets left in.** The page stays blank while the test loads.
- **Dead tags.** Campaigns end and their pixels stay for years.
- **No space for ads.** Content jumps when an ad slot fills.

---

## 8. Interview Questions

These check whether you can balance business needs and speed.

| Question | Short Answer |
|---|---|
| How do you find the cost of one vendor? | Block it in DevTools and compare the two runs. |
| Is async enough for a chat widget? | No. It still runs early so load it on a tap. |
| Why is a tag manager risky? | It loads code that never went through code review. |
| How do you stop ads shifting the page? | Reserve the slot size in CSS before the ad loads. |
| How do you keep it under control over time? | A budget per vendor and an owner for every tag. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- Third party scripts cost bytes and origins and main thread time.
- Measure each vendor with Lighthouse and request blocking.
- Defer what must run and load the rest on intent or consent.
- Reserve space for ads and banners.
- Give every tag an owner and remove the dead ones.

Some of that main thread work cannot be avoided but it can be split. The next lesson **Breaking Up Long Tasks** shows how.
