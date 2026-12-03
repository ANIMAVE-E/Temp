# Performance Budgets

*System Design For Frontend Engineers › Performance*

Source: https://algorithmxlr8.io/frontend-system-design/performance-budgets

Fast sites rarely turn slow in one bad release. They leak speed a few kilobytes at a time through a chat widget and a bigger date library and one more marketing tag. Each change looks harmless and six months later the page is as slow as before the last speed project. A **performance budget** stops the leak. It is a set of limits the team agrees on before building and checks on every change.

![Agree the limits before building and check them on every pull request. Alert when field p75 crosses them and review them every quarter](../images/performance-budgets/overview.png)

*A budget is a loop and not a one time project.*

You will learn the three kinds of budget and how to pick numbers for a real phone on a real Indian network. Then come enforcing them in the build and owning them. A toy brand in Channapatna and a Node demo tie it together.

---

## 1. Understanding Performance Budgets

These terms come up in every budget discussion.

- **Performance budget:** An agreed limit on a number that affects speed.
- **Quantity based budget:** A limit on how much a page loads such as script KB or requests.
- **Timing based budget:** A limit on how long something takes such as LCP or INP.
- **Rule based budget:** A floor on a summary score such as the Lighthouse score.
- **Critical resources:** The files the first view needs before its main content paints.
- **Compressed size:** The bytes that travel over the network after gzip or Brotli.

> 💡 **Think of It Like This**
> 
> Think about an IPL team at the player auction. The purse is fixed before the first bid and every bid is checked against what is left. The rules also allow only four overseas players in the playing eleven.
> 
> A team that spends freely on the first stars has nothing left for a good spinner. Nobody made one bad bid. The total ran out.
> 
> **The purse is a quantity budget and the overseas rule is a rule based budget. Checking each bid at the table is the size check on a pull request. Wins on the field are the timing budgets users feel.**

---

## 2. Why Budgets Beat a One Off Speed Project

Speed projects work. The trouble starts the month after.

![A pull request adds 12 KB. With no budget check it merges quietly and the page slows again. With a check the overrun gets a decision that day](../images/performance-budgets/decay.png)

*Small changes merge quietly unless something checks them.*

- **Each change is small.** Adding 12 KB looks fine to every reviewer.
- **Nobody owns the total.** The feature team gains from its widget while every user pays for all of them.

- **One Off Speed Project**: Fixes the numbers of today. Nothing stops the next feature from undoing it so the gains fade.
- **Performance Budget**: Catches a regression on the day it is written while the author still remembers why.

---

## 3. The Three Kinds of Budget

Most teams use all three kinds and check each in a different place.

| Kind | Examples | Checked In | Strength | Weakness |
|---|---|---|---|---|
| Quantity based | Script KB per route and image weight and requests and third party scripts | Every build | Same code gives the same number | Bytes only stand in for what users feel |
| Timing based | Field LCP and INP and CLS at p75. Lab LCP and TBT on one device profile | Lab runs on previews and field data daily | Matches what users feel | Lab runs are noisy and field data lags |
| Rule based | A Lighthouse score of at least 80 | Lab runs | One simple number | Weights change by version and a bad metric can hide inside |

Quantity budgets are the easiest to enforce in CI. The same commit gives the same bytes on any machine. No median is needed and the check names the file that grew.

Timing budgets are what users feel. A 20 KB script and a 20 KB photo weigh the same yet the script also costs main thread time. A slow API makes LCP late with zero extra bytes. So size budgets gate each change and timing budgets give the verdict.

**Core Web Vitals** explained the good line for each vital and why it is read at p75.

---

## 4. Setting the Numbers

A number helps only if it means something for your users. Start from the user and work backwards.

1. **Pick the target user.** For most Indian consumer apps that is a mid range Android phone on 4G. Assume about 1.6 Mbps or 200 KB per second with 150 ms round trips. The Lighthouse mobile profile is similar.
2. **Pick the timing target.** An LCP of 2.5 s on that profile gives the field p75 a fair chance.
3. **Convert to KB.** Take away the time that is not download time and convert what is left.

![A 2.5 s LCP target minus 0.6 s for the connection and HTML and 0.6 s for running code leaves 1.3 s. At about 200 KB a second that is about 260 KB](../images/performance-budgets/work-backwards.png)

*Work back from the LCP target to the KB that fit.*

Seconds equal KB divided by about 200 on this link.

| Compressed Size | Download Time | Example |
|---|---|---|
| 20 KB | 0.1 s | Product page HTML |
| 160 KB | 0.8 s | The product script budget |
| 500 KB | 2.5 s | A heavy bundle that eats the whole LCP target |
| 1 MB | 5 s | Unresized home page photos |

Treat this as a rough guide. Real 4G swings a lot through the day and a new connection needs a few round trips to reach full speed. JavaScript also costs CPU time after it lands.

Then check it against reality.

- **Your numbers today.** If you are far over the target set the budget at today's numbers so nothing gets worse. Lower it each quarter.
- **Competitors.** Run rival pages on the same lab setup. A common rule of thumb is to aim about 20 percent faster than the fastest because smaller gaps are hard to notice.
- **Every key route.** One budget for the whole site lets a light home page hide a heavy product page.

| Route | Script | First View Images | Requests | Third Party Scripts | Lab LCP |
|---|---|---|---|---|---|
| Home | 150 KB | 70 KB | 35 | 3 | 2.5 s |
| Search | 170 KB | 60 KB | 40 | 2 | 2.5 s |
| Product | 160 KB | 60 KB | 40 | 3 | 2.5 s |
| Checkout | 130 KB | 20 KB | 30 | 1 | 2.0 s |

Checkout is the tightest because every order passes through it. Every route also has lab TBT under 250 ms and field INP under 200 ms at p75.

---

## 5. Enforcing Budgets in the Build

A budget nobody checks is only a wish. Start with the bundler's own warnings because they are crude but free.

```js
module.exports = {
  performance: {
    hints: "error",
    maxEntrypointSize: 450000,
    maxAssetSize: 300000,
  },
};
```

```js
import { defineConfig } from "vite";

export default defineConfig({
  build: {
    chunkSizeWarningLimit: 300,
  },
});
```

Both look at minified files before compression. The webpack hints count bytes and can fail the build. The Vite limit counts kB and only warns. Neither knows which files belong to which route.

`size-limit` closes those gaps. It measures the compressed size of a group of files and fails when the group passes its limit. Each route lists its own chunk plus the shared chunks it loads.

```json
[
  { "name": "home", "path": ["dist/assets/vendor-*.js", "dist/assets/home-*.js"], "limit": "150 kB" },
  { "name": "search", "path": ["dist/assets/vendor-*.js", "dist/assets/search-*.js"], "limit": "170 kB" },
  { "name": "product", "path": ["dist/assets/vendor-*.js", "dist/assets/product-*.js"], "limit": "160 kB" },
  { "name": "checkout", "path": ["dist/assets/vendor-*.js", "dist/assets/checkout-*.js"], "limit": "130 kB" }
]
```

For each pull request the pipeline also builds the main branch and compares the two.

```bash
git fetch origin main
git worktree add ../main-build origin/main
(cd ../main-build && npm ci && npm run build && npx size-limit --json > ../main-size.json)

npm ci && npm run build
npx size-limit --json > ../pr-size.json || true

node scripts/budget-report.mjs ../main-size.json ../pr-size.json > ../report.md
gh pr comment "$PR_NUMBER" --body-file ../report.md
node scripts/budget-report.mjs --verdict ../pr-size.json
```

- **Comment with the change.** A reviewer sees 33 KB more next to a new calendar import and asks about it.
- **Fail only on a clear overrun.** More than 5 percent over fails. Less warns and opens a ticket so a small overrun never blocks an urgent fix.
- **One build is enough.** Bytes do not wobble so size checks need no median.

Timing and score budgets run as Lighthouse CI assertions. **Measuring Performance with Lighthouse** showed that setup in `lighthouserc.json`.

---

## 6. Owners and What Happens on a Breach

Every budget needs one owner. Without one a breach turns into a debate inside the pull request.

| Budget | Owner | Checked | On a Breach |
|---|---|---|---|
| Script and CSS per route | The route team | Each pull request | Fix it or raise it in writing |
| First view images | Design and content | Each upload | Resized or rejected |
| Third party scripts | Marketing with the frontend lead | Each tag request and a monthly audit | The tag waits or replaces one |
| Field p75 vitals | One performance owner | Daily from RUM | An alert and a ticket |

Over the budget? The author and the owner walk through three choices in order.

![Remove something if possible. Otherwise load the new code after the first view. Only then raise the budget with a written reason and a review date](../images/performance-budgets/over-budget.png)

*Remove first and lazy load second. Raise last and in writing.*

A raise is fine when it is written down where the next person can find it.

```plaintext
Budget change: checkout script 130 KB to 140 KB
Reason: the UPI intent flow needs the new payment SDK (+11 KB)
Removed to make room: old card form checks (1 KB)
Approved by: checkout route owner
Review on: 15 January
```

- **A dashboard.** Plot each route's size per merge and field p75 per week on one page. A slow climb shows long before a breach.
- **Field alerts.** A daily job alerts the owner when p75 LCP or INP or CLS stays over budget three days in a row. One bad day after a sale is noise.

Third party tags need a gate of their own. A tag manager puts them live without a pull request.

![Code passes the size check in a pull request before going live. A tag from the tag manager goes live with no review. RUM counts third party origins](../images/performance-budgets/tag-path.png)

*Count tags where users load them.*

Give marketing a third party budget per route and a short request form owned by the frontend lead. **Third Party Script Impact** later in this module covers loading them safely.

> **Golden Rule**
> 
> Every budget needs a number and an owner and a check that runs without anyone remembering it.

---

## 7. A Real Story: The Toy Store That Got Slow Again

Channapatna near Bengaluru is known as the toy town of Karnataka. Craftsmen there turn ivory wood toys on lathes and colour them with lacquer. A brand in the town sells them online to parents who mostly shop on mid range Android phones.

In January frontend lead Spoorthi Nagaraj ran a speed project. Product page JavaScript fell to 152 KB and field LCP at p75 on phones to 2.3 s. By July LCP was back at 3.6 s and founder Darshan Ramaiah asked what had broken.

Nothing had. Thirty one pull requests had each added 2 to 15 KB and marketing head Rakshitha Shenoy's team had added six tags. Each change was reasonable. The total was not.

> 💡 **Step by Step**
> 
> - Spoorthi took a parent on a mid range Android phone on 4G and worked back from 2.5 s to about 260 KB of critical resources.
> - She set budgets per route with checkout the tightest and checked them against two rival toy stores.
> - The team dropped two unused libraries and loaded reviews and chat only when opened. Product JavaScript came back to 154 KB.
> - `size-limit` ran in CI with a comment against main and a 5 percent margin.
> - Each route got an owner and a weekly dashboard. Six stale tags went and new ones needed a request form.

In September PR 482 added gift wrap and a delivery date picker and failed on checkout at 151 KB against 130 KB. Developer Yashas Byrappa swapped the calendar library for the native date input. He loaded gift wrap code only when its box was ticked and checkout came back to 121 KB.

![January to July to October. Product JavaScript 152 KB then 298 KB then 154 KB. Field LCP 2.3 s then 3.6 s then 2.4 s. Tags 3 then 9 then 3. Seven breaches caught before merge](../images/performance-budgets/story.png)

*The speed project faded by July. Budgets held it in October.*

The only raise that quarter was the payment SDK record in section 6.

---

## 8. Check a Pull Request in JavaScript

This demo plays the part of `budget-report.mjs` from section 5 for PR 482. All sizes are fixed so the output never changes. It needs Node.js 18 or newer.

```js
const NETWORK = { name: "a mid range Android phone on 4G", kbPerSec: 200 };
const MARGIN = 0.05;
const PR = { id: 482, title: "gift wrap and a delivery date picker on product and checkout" };

const BUDGETS = {
  home: { script: 150, images: 70, requests: 35 },
  search: { script: 170, images: 60, requests: 40 },
  product: { script: 160, images: 60, requests: 40 },
  checkout: { script: 130, images: 20, requests: 30 },
};

const BUILDS = {
  main: {
    home: { html: 22, css: 24, script: 140, images: 64, requests: 31 },
    search: { html: 18, css: 26, script: 158, images: 52, requests: 36 },
    product: { html: 20, css: 25, script: 154, images: 55, requests: 37 },
    checkout: { html: 14, css: 20, script: 118, images: 12, requests: 24 },
  },
  pr: {
    home: { html: 22, css: 24, script: 141, images: 64, requests: 31 },
    search: { html: 18, css: 26, script: 159, images: 52, requests: 36 },
    product: { html: 20, css: 26, script: 167, images: 55, requests: 39 },
    checkout: { html: 14, css: 21, script: 151, images: 20, requests: 28 },
  },
};

const METRICS = [
  { key: "script", unit: " KB" },
  { key: "images", unit: " KB" },
  { key: "requests", unit: "" },
];

function judge(value, budget) {
  if (value <= budget) return { status: "ok" };
  const over = Math.round(((value - budget) / budget) * 100);
  return { status: value <= budget * (1 + MARGIN) ? "warn" : "fail", over };
}

function signed(n, unit) {
  return `${n > 0 ? "+" : ""}${n}${unit}`;
}

function criticalKb(route) {
  return route.html + route.css + route.script + route.images;
}

function downloadSeconds(kb) {
  const ms = (kb / NETWORK.kbPerSec) * 1000;
  return Math.round(ms / 10) / 100;
}

const row = (cells, widths) => "  " + cells.map((c, i) => String(c).padEnd(widths[i])).join("").trimEnd();
const W1 = [10, 10, 9, 9, 9, 9, 16];

console.log(`PR ${PR.id}: ${PR.title}`);
console.log(`Sizes are compressed KB per route. Warn up to ${MARGIN * 100}% over and fail beyond that.`);
console.log("");
console.log(row(["route", "metric", "budget", "main", "PR", "change", "status"], W1));

const fails = [];
const warns = [];
for (const route of Object.keys(BUDGETS)) {
  for (const m of METRICS) {
    const budget = BUDGETS[route][m.key];
    const main = BUILDS.main[route][m.key];
    const pr = BUILDS.pr[route][m.key];
    const { status, over } = judge(pr, budget);
    const label = status === "ok" ? "ok" : `${status} (${over}% over)`;
    const line = `${route} ${m.key} is ${pr}${m.unit} against a budget of ${budget}${m.unit}`;
    if (status === "fail") fails.push(line);
    if (status === "warn") warns.push(line);
    console.log(row([route, m.key, budget + m.unit, main + m.unit, pr + m.unit, signed(pr - main, m.unit), label], W1));
  }
}

console.log("");
console.log(`Rough download time for the critical KB on ${NETWORK.name} at about ${NETWORK.kbPerSec} KB per second`);
console.log("Critical KB = HTML + CSS + script + first view images. Connection setup and running the code come on top.");
console.log("");
const W2 = [10, 18, 18, 9];
console.log(row(["route", "main", "PR", "change"], W2));
for (const route of Object.keys(BUDGETS)) {
  const a = criticalKb(BUILDS.main[route]);
  const b = criticalKb(BUILDS.pr[route]);
  const sa = downloadSeconds(a);
  const sb = downloadSeconds(b);
  const change = Math.round((sb - sa) * 100) / 100;
  console.log(row([route, `${a} KB  ${sa.toFixed(2)} s`, `${b} KB  ${sb.toFixed(2)} s`, `+${change.toFixed(2)} s`], W2));
}

console.log("");
console.log(`Verdict for PR ${PR.id}: ${fails.length ? "FAIL" : "PASS"}`);
for (const f of fails) console.log(`  fail: ${f}`);
for (const w of warns) console.log(`  warn: ${w}`);
if (fails.length) console.log("  to merge: remove something or load it later or raise the budget with a written reason");
```

Save it as budget_check.mjs and run `node budget_check.mjs` in a terminal.

```plaintext
PR 482: gift wrap and a delivery date picker on product and checkout
Sizes are compressed KB per route. Warn up to 5% over and fail beyond that.

  route     metric    budget   main     PR       change   status
  home      script    150 KB   140 KB   141 KB   +1 KB    ok
  home      images    70 KB    64 KB    64 KB    0 KB     ok
  home      requests  35       31       31       0        ok
  search    script    170 KB   158 KB   159 KB   +1 KB    ok
  search    images    60 KB    52 KB    52 KB    0 KB     ok
  search    requests  40       36       36       0        ok
  product   script    160 KB   154 KB   167 KB   +13 KB   warn (4% over)
  product   images    60 KB    55 KB    55 KB    0 KB     ok
  product   requests  40       37       39       +2       ok
  checkout  script    130 KB   118 KB   151 KB   +33 KB   fail (16% over)
  checkout  images    20 KB    12 KB    20 KB    +8 KB    ok
  checkout  requests  30       24       28       +4       ok

Rough download time for the critical KB on a mid range Android phone on 4G at about 200 KB per second
Critical KB = HTML + CSS + script + first view images. Connection setup and running the code come on top.

  route     main              PR                change
  home      250 KB  1.25 s    251 KB  1.26 s    +0.01 s
  search    254 KB  1.27 s    255 KB  1.28 s    +0.01 s
  product   254 KB  1.27 s    268 KB  1.34 s    +0.07 s
  checkout  164 KB  0.82 s    206 KB  1.03 s    +0.21 s

Verdict for PR 482: FAIL
  fail: checkout script is 151 KB against a budget of 130 KB
  warn: product script is 167 KB against a budget of 160 KB
  to merge: remove something or load it later or raise the budget with a written reason
```

Here is what each part does.

1. **BUDGETS.** Script KB and first view image KB and requests for each route.
2. **BUILDS.** Compressed sizes from main and from the pull request.
3. **judge.** Ok at or under the budget. Warn inside the margin and fail beyond it.
4. **downloadSeconds.** Critical KB divided by the stated link speed.

Checkout fails at 16 percent over and product only warns at 4 percent. Checkout also takes about 0.21 s longer to download before the new code even runs. Product at 1.34 s spills past the 1.3 s of room from section 4.

Try these changes yourself.

1. Set MARGIN to 0 and watch product fail too.
2. Set the checkout script in the pull request to 121 and see the verdict pass.
3. Lower kbPerSec to 100 and every download time doubles.

---

## 9. Common Mistakes

These are the usual ways budgets fail quietly.

- **Budgets nobody checks.** A number on a wiki page with no CI step is forgotten within a sprint.
- **Budgets set too loose.** A 1 MB limit on a 300 KB page never fires.
- **Only the home page.** Product and checkout pages carry the heavy code and earn the money.
- **Ignoring tag manager scripts.** Tags added outside code review skip every size check.
- **Raising the budget every time.** A limit that moves on each breach is only a record of growth.
- **Sizes without timings.** Script KB can pass while field LCP gets worse from a slow API.

---

## 10. Interview Questions

These check that you can set a budget and defend it.

| Question | Short Answer |
|---|---|
| What is a performance budget? | An agreed limit on a speed number that every change is checked against. |
| Why not just run a speed project? | Speed leaks back through small changes. A budget catches each one when it lands. |
| What are the three kinds? | Quantity such as script KB. Timing such as LCP at p75. Rule based such as a score floor. |
| Why gate CI on size? | The same commit gives the same bytes so one exact check is enough. |
| How do you pick the numbers? | Work back from the LCP target on the target phone and network. Then compare with today and with rivals. |
| What happens on a breach? | Remove something or lazy load it. Raise the budget only in writing with an owner. |
| How do tags escape budgets? | A tag manager puts them live without a pull request. Count them in RUM. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- A budget is a limit agreed before building and checked on each change.
- Speed leaks through small changes so a one off project fades.
- Size budgets gate CI and timing budgets are what users feel.
- Work back from the LCP target to KB per route.
- At about 200 KB per second each 100 KB costs half a second.
- Fail only on a clear overrun and give every budget an owner.

The next lesson **Bundle Analysis and Reducing JavaScript** shows how to find what fills a route's script budget and how to shrink it.
