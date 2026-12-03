# Measuring Performance with Lighthouse

*System Design For Frontend Engineers › Performance*

Source: https://algorithmxlr8.io/frontend-system-design/measuring-performance-with-lighthouse

The last lesson ended on a rule. Field data decides and lab data debugs. **Lighthouse** is the lab tool most teams open first. It loads a page in a controlled run on an emulated phone. Then it reports metrics and a score from 0 to 100 and a list of audits. Used well it catches a slow change before users feel it. Used badly it starts fights over numbers that were never comparable.

![Four places run Lighthouse. Each does one controlled page load and returns metrics and a score and audits](../images/measuring-performance-with-lighthouse/overview.png)

*Four places to run it. One controlled load. Four kinds of output.*

You will learn where Lighthouse runs and how its score is built. Then come throttling and variance and reading the report. Lighthouse CI and an agritech store in Jalgaon and a Node demo finish the lesson.

---

## 1. Understanding Lighthouse

These terms show up on every report.

- **Lab run:** One page load on a fixed device profile and network with no real user.
- **Performance score:** A number from 0 to 100 built from five lab metrics. Red below 50 and green from 90.
- **Audit:** One check in the report such as unused JavaScript.
- **Opportunity:** An audit with an estimated saving in time or bytes.
- **Diagnostic:** An audit that explains behaviour without promising a saving.
- **Throttling:** Slowing the network and CPU so a fast machine acts like a mid range phone.
- **Lighthouse CI:** A command line tool that runs Lighthouse in a pipeline and checks the results against your limits.

> 💡 **Think of It Like This**
> 
> Every new car in India comes with a mileage figure from a test agency such as ARAI. The car runs a fixed drive cycle on rollers indoors with no traffic so every model can be compared fairly.
> 
> Drive it through Bengaluru traffic and you get far less. The figure was not a lie. It answered a different question. And if a car suddenly does worse on the same rollers a mechanic knows something changed.
> 
> **Lighthouse is the drive cycle and its score is the brochure figure. Field data is what owners get in traffic. Rerunning the same test after each change catches the engine problem early.**

---

## 2. Where Lighthouse Runs

The engine is the same everywhere. What changes is the machine and what sits around the report.

| Where | What You Get | Best For |
|---|---|---|
| DevTools Lighthouse panel | A report from your own machine and browser | Quick checks while you build |
| PageSpeed Insights | CrUX field data on top and a lab run on Google machines below | A first look at any public URL |
| CLI and Node module | HTML or JSON reports from `npx lighthouse` or a script | Scripted runs and logged in flows |
| Lighthouse CI | Assertions and stored reports for each commit | Catching regressions before merge |

In PageSpeed Insights the top section is 28 days of real visits and the lab run below it only diagnoses. When they disagree the top section wins.

This CLI run writes both report formats.

```bash
npx lighthouse https://staging.example.in/product/drip-kit-one-acre \
  --only-categories=performance \
  --output=html --output=json \
  --output-path=./reports/drip-kit \
  --chrome-flags="--headless=new"
```

Without a preset the CLI emulates a phone. Add `--preset=desktop` for a desktop run.

---

## 3. How the Performance Score Is Built

The score is a summary and not a measurement.

![Five raw lab values each become a metric score on a curve. Blended with weights they give one score](../images/measuring-performance-with-lighthouse/score.png)

*Measure five metrics. Map each to a curve. Blend them with weights.*

1. **Measure.** A navigation run produces five lab metrics.
2. **Map.** Each value is placed on a curve built from real sites so a fast value lands near 100.
3. **Blend.** The five metric scores are averaged with weights.

The weights have changed between versions and will change again. Do not trust a weights table from an old blog post. Open the Lighthouse scoring calculator for your version and move the sliders.

| Metric | What It Captures in a Lab Run |
|---|---|
| FCP (First Contentful Paint) | The first text or image paints |
| Speed Index | How fast the visible area fills in |
| LCP (Largest Contentful Paint) | The largest element in the viewport paints |
| TBT (Total Blocking Time) | Long task time past 50 ms added up over the load |
| CLS (Cumulative Layout Shift) | How much the layout shifts during the load |

INP is missing for a reason. Nobody taps during a navigation run. TBT stands in because a main thread busy during the load would have delayed any tap. So TBT tends to move with INP though they are different numbers.

---

## 4. Throttling and Why Scores Differ

Your laptop is far faster than the phones most Indian users carry. Throttling closes that gap in one of two ways.

![Simulated throttling loads once at full speed and estimates the slow load. Applied throttling really slows the network and CPU](../images/measuring-performance-with-lighthouse/throttle.png)

*Simulated is fast and steady. Applied is slower and closer to a real trace.*

Simulated is the usual mode in every Lighthouse tool. Applied is a DevTools panel setting and `--throttling-method=devtools` on the CLI.

The mobile run assumes a mid range phone with 150 ms of round trip time and about 1.6 Mbps down. The CPU is slowed four times relative to the test machine. So a new laptop and a busy shared runner give two different lab phones.

| Cause | What Happens |
|---|---|
| Different machine | The CPU slowdown is relative to it |
| Different tool | PageSpeed Insights runs on Google machines and DevTools on yours |
| Desktop preset | Barely throttled so it scores much higher |
| Extensions and tabs | They steal CPU time and inject scripts |
| A changing page | Ads and experiments differ on each run |

Four habits make the numbers worth trusting.

1. Run three to five times and take the median. The Lighthouse team says a median of five is about twice as stable as one run.
2. Use incognito so extensions stay off and close other heavy tabs.
3. Never run two jobs at once on one machine.
4. Keep the tool and the preset and the machine fixed. Never compare scores across tools.

> **Golden Rule**
> 
> Compare a page only with itself on the same setup. A score means something only next to another score from the same tool and machine and preset.

---

## 5. Reading the Report

Read it from the top down.

- **Metrics.** The five lab values. Read them before the score.
- **Filmstrip.** Screenshots through the load showing a blank screen or a spinner or a hero with no photo yet.
- **Treemap.** Every script sized by bytes with unused bytes marked. It shows which bundle carries the weight.
- **Opportunities.** Audits with an estimated saving such as unused JavaScript. The savings overlap.
- **Diagnostics.** Audits such as long main thread tasks that explain a metric without promising a number.
- **Passed audits.** Checks already met. Scan them so nobody chases what is fine.

Newer versions show many audits as insights shared with the Performance panel. The split stays the same.

An audit alone changes nothing until someone owns it.

![An audit leads to the treemap and a ticket with evidence and one owner and a target. The median is checked again after the fix](../images/measuring-performance-with-lighthouse/audit-task.png)

*An audit becomes work once it has an owner and a target.*

| Ticket Field | Example |
|---|---|
| Page | Product detail page on mobile |
| Metric | TBT in the lab and INP in the field |
| Evidence | Median TBT of 505 ms and a 146 KB chat bundle in the treemap |
| Owner | One named developer |
| Target and check | Median TBT under 300 ms and the field p75 two weeks later |

Fixes come later in this module. Largest element audits lead to **Largest Contentful Paint Optimization**. Long task audits lead to **Interaction to Next Paint Optimization**. Layout shift audits lead to **Cumulative Layout Shift Fixes**.

---

## 6. User Flows Beyond a Page Load

A navigation run only sees a cold load. User flows add two modes for what people do after it.

| Mode | What It Measures | Score |
|---|---|---|
| Navigation | One page load until it settles | Yes |
| Timespan | Everything while it records including your taps | No score but TBT and CLS and INP |
| Snapshot | The page as it is right now | No metrics but accessibility checks |

Timespan is how you measure interactions in the lab. The DevTools panel offers all three modes. For logged in pages script the flow so every run matches.

```js
import { writeFileSync } from "node:fs";
import puppeteer from "puppeteer";
import { startFlow } from "lighthouse";

const browser = await puppeteer.launch();
const page = await browser.newPage();
const flow = await startFlow(page, { name: "Reorder a drip kit" });

await page.goto("https://staging.example.in/login");
await page.type("#phone", process.env.TEST_PHONE);
await page.type("#otp", process.env.TEST_OTP);
await Promise.all([page.waitForNavigation(), page.click("#verify")]);

await flow.navigate("https://staging.example.in/orders");
await flow.startTimespan({ name: "Filter and reorder" });
await page.click("#filter-button");
await page.click("#reorder-last");
await page.waitForSelector("#cart-count");
await flow.endTimespan();
await flow.snapshot({ name: "Cart drawer open" });

writeFileSync("reorder-flow.html", await flow.generateReport());
await browser.close();
```

---

## 7. Lighthouse CI in a Pipeline

Manual runs happen when someone remembers. Lighthouse CI runs on each pull request so a slow change is caught before merge.

![A pull request preview gets five runs per URL. Medians inside budgets pass or warn and a clear regression fails. Reports are stored](../images/measuring-performance-with-lighthouse/ci-flow.png)

*Collect and assert and store. Fail only on a clear regression.*

Ask for five runs because it collects three unless told otherwise. Here is a small `lighthouserc.json` file.

```json
{
  "ci": {
    "collect": {
      "numberOfRuns": 5,
      "settings": { "onlyCategories": ["performance"] }
    },
    "assert": {
      "assertions": {
        "categories:performance": ["warn", { "minScore": 0.7, "aggregationMethod": "median-run" }],
        "largest-contentful-paint": ["warn", { "maxNumericValue": 3300, "aggregationMethod": "median" }],
        "total-blocking-time": ["error", { "maxNumericValue": 330, "aggregationMethod": "median" }],
        "cumulative-layout-shift": ["error", { "maxNumericValue": 0.11, "aggregationMethod": "median" }],
        "resource-summary:script:size": ["error", { "maxNumericValue": 450000 }]
      }
    },
    "upload": {
      "target": "lhci",
      "serverBaseUrl": "https://lhci.example.in"
    }
  }
}
```

The pipeline passes the preview URLs on the command line.

```bash
npx @lhci/cli autorun \
  --collect.url="$PREVIEW_URL/" \
  --collect.url="$PREVIEW_URL/product/drip-kit-one-acre"
```

- **Median on purpose.** Without `aggregationMethod` an assertion checks the best run so a real slowdown can slip through.
- **A margin.** The error limits sit 10 percent above the real budgets so normal noise never blocks a merge.
- **Steady bytes.** Script size is in bytes and barely moves between runs so it makes a calm gate.
- **Stored reports.** A self hosted LHCI server keeps history and diffs each pull request against its base branch. The upload token comes from a CI secret.

Use a dedicated runner when you can. Choosing the numbers is the job of **Performance Budgets** later in this module.

---

## 8. The Limits of a Lab Score

The control that makes Lighthouse useful also limits what it sees.

- **What Lighthouse Is Good At**: Repeating one load on one setup. Catching a heavy bundle before merge. Pointing at the file behind a slow metric.
- **What It Cannot See**: Real phones on real networks. Pages behind a login unless you script the flow. Whether users are happier.

- **A 100 score is not happy users.** A slow tap after the load still gives a poor INP.
- **Chasing the score invites tricks.** Serving a light page to the Lighthouse user agent or holding scripts until the first tap raises the score and hurts real users.

Close the loop with the last lesson. RUM and CrUX find the slow page. Lighthouse reproduces it and guards the fix. The field p75 confirms it.

> **Golden Rule**
> 
> Lighthouse is a gate and a magnifying glass. Field data at p75 is the verdict.

---

## 9. A Real Story: Three Scores for One Page

Jalgaon in north Maharashtra grows a large share of India's bananas. An agritech startup there sells drip irrigation kits online to farmers on budget Android phones.

Marketing head Ketaki Mahajan posted the PageSpeed Insights score of the drip kit page every morning. It said 41 on Monday and 58 on Tuesday with no release between. Frontend developer Mrunal Borse got 74 in DevTools on her laptop. An SEO agency sent a PDF that said 93. Founder Bhushan Chaudhari asked which number was right.

![Four setups gave 41 and 58 and 74 and 93. The agreed CLI setup gave a median of 78](../images/measuring-performance-with-lighthouse/story.png)

*Four setups and four scores. The team kept one setup.*

Mrunal saw four setups. The agency used the desktop preset and her laptop had a fast CPU and three extensions. None was wrong and none could be compared.

> 💡 **Step by Step**
> 
> - She took phone LCP at p75 from the field data in PageSpeed Insights. At 3.4 s it needed improvement and became the number the team reported.
> - She fixed one lab setup with the CLI and the mobile preset on one machine with five runs.
> - The median was 78 while single runs ranged from 66 to 81.
> - She added Lighthouse CI on preview builds with budgets on TBT and CLS and script size.
> - She scripted a flow for the logged in reorder page.

Two weeks later a pull request added a crop advice chat widget. Lighthouse CI failed it as median TBT rose from 240 ms to 505 ms and script size from 352 KB to 498 KB. The developer loaded the widget only when a farmer opened the chat.

Later the team fixed the hero photo and field LCP moved into the good range. Ketaki now posts that number instead.

---

## 10. Compare Two Builds in JavaScript

This demo plays Lighthouse CI for the story. It takes five made up runs per build and checks each median against budgets with a 10 percent margin. The real score formula is not reproduced. It needs Node.js 18 or newer.

```js
const MARGIN = 0.1;

const BUDGETS = [
  { key: "fcp", label: "FCP", max: 2000 },
  { key: "lcp", label: "LCP", max: 3000 },
  { key: "tbt", label: "TBT", max: 300 },
  { key: "cls", label: "CLS", max: 0.1 },
  { key: "scriptKb", label: "Script", max: 400 },
];

const BUILDS = [
  {
    name: "BASE",
    note: "main branch as it is today",
    runs: [
      { score: 78, fcp: 1720, lcp: 2810, tbt: 240, cls: 0.04, scriptKb: 352 },
      { score: 81, fcp: 1690, lcp: 2760, tbt: 210, cls: 0.04, scriptKb: 352 },
      { score: 66, fcp: 1910, lcp: 3240, tbt: 410, cls: 0.04, scriptKb: 352 },
      { score: 79, fcp: 1700, lcp: 2790, tbt: 230, cls: 0.04, scriptKb: 352 },
      { score: 76, fcp: 1750, lcp: 2880, tbt: 260, cls: 0.05, scriptKb: 352 },
    ],
  },
  {
    name: "PR",
    note: "pull request that adds a crop advice chat widget",
    runs: [
      { score: 63, fcp: 1760, lcp: 2950, tbt: 520, cls: 0.04, scriptKb: 498 },
      { score: 65, fcp: 1740, lcp: 3080, tbt: 470, cls: 0.04, scriptKb: 498 },
      { score: 58, fcp: 1800, lcp: 3120, tbt: 560, cls: 0.12, scriptKb: 498 },
      { score: 64, fcp: 1730, lcp: 2990, tbt: 490, cls: 0.04, scriptKb: 498 },
      { score: 62, fcp: 1790, lcp: 3050, tbt: 505, cls: 0.04, scriptKb: 498 },
    ],
  },
];

function median(values) {
  const sorted = [...values].sort((a, b) => a - b);
  const mid = Math.floor(sorted.length / 2);
  return sorted.length % 2 ? sorted[mid] : (sorted[mid - 1] + sorted[mid]) / 2;
}

function fmt(key, value) {
  if (key === "cls") return value.toFixed(2);
  if (key === "scriptKb") return `${value} KB`;
  if (key === "score") return String(value);
  return `${value} ms`;
}

function fmtChange(key, change) {
  const sign = change > 0 ? "+" : change < 0 ? "-" : " ";
  return `${sign}${fmt(key, Math.abs(change))}`;
}

function judge(value, max) {
  if (value <= max) return { result: "pass", over: 0 };
  const over = Math.round(((value - max) / max) * 100);
  return { result: value <= max * (1 + MARGIN) ? "warn" : "fail", over };
}

const KEYS = ["score", ...BUDGETS.map((b) => b.key)];
const HEAD = ["run", "score", "FCP", "LCP", "TBT", "CLS", "Script"];
const row = (cells) => "  " + cells.map((c, i) => String(c).padEnd(i === 0 ? 8 : 10)).join("").trimEnd();

console.log("Lighthouse style runs of /product/drip-kit-one-acre on a mobile preset");
console.log("The numbers are made up and the Lighthouse score formula is not reproduced");
console.log("");

const medians = {};
for (const build of BUILDS) {
  console.log(`${build.name}: ${build.note}`);
  console.log(row(HEAD));
  build.runs.forEach((r, i) => console.log(row([i + 1, ...KEYS.map((k) => fmt(k, r[k]))])));
  const m = Object.fromEntries(KEYS.map((k) => [k, median(build.runs.map((r) => r[k]))]));
  medians[build.name] = m;
  console.log(row(["median", ...KEYS.map((k) => fmt(k, m[k]))]));
  const scores = build.runs.map((r) => r.score);
  const low = Math.min(...scores);
  const high = Math.max(...scores);
  console.log(`  same code and same machine yet the score moved from ${low} to ${high} (${high - low} points)`);
  console.log("");
}

console.log(`Budget check on the medians with a ${MARGIN * 100}% margin`);
console.log("  " + ["metric", "budget", "base", "PR", "change", "result"].map((c, i) => c.padEnd(i === 0 ? 8 : 10)).join("").trimEnd());
const failed = [];
const warned = [];
for (const b of BUDGETS) {
  const base = medians.BASE[b.key];
  const pr = medians.PR[b.key];
  const change = b.key === "cls" ? Math.round((pr - base) * 100) / 100 : pr - base;
  const { result, over } = judge(pr, b.max);
  const detail = result === "pass" ? "pass" : `${result} (${over}% over)`;
  if (result === "fail") failed.push(b.label);
  if (result === "warn") warned.push(b.label);
  console.log("  " + [b.label, fmt(b.key, b.max), fmt(b.key, base), fmt(b.key, pr), fmtChange(b.key, change), detail].map((c, i) => c.padEnd(i === 0 ? 8 : 10)).join("").trimEnd());
}
console.log(`  score is shown for context only: base ${medians.BASE.score} and PR ${medians.PR.score}`);
console.log("");

console.log("What one run on its own would have said");
for (const build of BUILDS) {
  build.runs.forEach((r, i) => {
    for (const b of BUDGETS) {
      const single = judge(r[b.key], b.max).result;
      const usual = judge(medians[build.name][b.key], b.max).result;
      if (single === "fail" && usual !== "fail") {
        console.log(`  ${build.name} run ${i + 1}: ${b.label} ${fmt(b.key, r[b.key])} fails on its own but the median of ${fmt(b.key, medians[build.name][b.key])} does not`);
      }
    }
  });
}
console.log("");

const verdict = failed.length ? "FAIL" : "PASS";
console.log(`Verdict: ${verdict}`);
console.log(`  crossed a budget by more than ${MARGIN * 100}%: ${failed.join(" and ") || "none"}`);
console.log(`  over budget but inside the margin so only a warning: ${warned.join(" and ") || "none"}`);
```

Save it as compare_builds.mjs and run `node compare_builds.mjs` in a terminal.

```plaintext
Lighthouse style runs of /product/drip-kit-one-acre on a mobile preset
The numbers are made up and the Lighthouse score formula is not reproduced

BASE: main branch as it is today
  run     score     FCP       LCP       TBT       CLS       Script
  1       78        1720 ms   2810 ms   240 ms    0.04      352 KB
  2       81        1690 ms   2760 ms   210 ms    0.04      352 KB
  3       66        1910 ms   3240 ms   410 ms    0.04      352 KB
  4       79        1700 ms   2790 ms   230 ms    0.04      352 KB
  5       76        1750 ms   2880 ms   260 ms    0.05      352 KB
  median  78        1720 ms   2810 ms   240 ms    0.04      352 KB
  same code and same machine yet the score moved from 66 to 81 (15 points)

PR: pull request that adds a crop advice chat widget
  run     score     FCP       LCP       TBT       CLS       Script
  1       63        1760 ms   2950 ms   520 ms    0.04      498 KB
  2       65        1740 ms   3080 ms   470 ms    0.04      498 KB
  3       58        1800 ms   3120 ms   560 ms    0.12      498 KB
  4       64        1730 ms   2990 ms   490 ms    0.04      498 KB
  5       62        1790 ms   3050 ms   505 ms    0.04      498 KB
  median  63        1760 ms   3050 ms   505 ms    0.04      498 KB
  same code and same machine yet the score moved from 58 to 65 (7 points)

Budget check on the medians with a 10% margin
  metric  budget    base      PR        change    result
  FCP     2000 ms   1720 ms   1760 ms   +40 ms    pass
  LCP     3000 ms   2810 ms   3050 ms   +240 ms   warn (2% over)
  TBT     300 ms    240 ms    505 ms    +265 ms   fail (68% over)
  CLS     0.10      0.04      0.04       0.00     pass
  Script  400 KB    352 KB    498 KB    +146 KB   fail (25% over)
  score is shown for context only: base 78 and PR 63

What one run on its own would have said
  BASE run 3: TBT 410 ms fails on its own but the median of 240 ms does not
  PR run 3: CLS 0.12 fails on its own but the median of 0.04 does not

Verdict: FAIL
  crossed a budget by more than 10%: TBT and Script
  over budget but inside the margin so only a warning: LCP
```

Here is what each part does.

1. **BUDGETS and MARGIN.** Each limit and how far past it a median may go.
2. **BUILDS.** Five runs per build with made up values.
3. **median.** Sorts the values and takes the middle one.
4. **judge.** Pass under the budget. Then warn inside the margin and fail beyond it.

Base run 3 alone fails TBT at 410 ms yet the median passes. The pull request fails on TBT and script size because those medians miss by far more than the margin. LCP is 2 percent over so it only warns. Script size never varies because bytes do not depend on timing.

Try these changes yourself.

1. Set MARGIN to 0 and watch LCP turn into a failure.
2. Judge the third run instead of the median and watch the base build fail.

---

## 11. Common Mistakes

These turn a useful tool into a source of arguments.

- Treating one score as the truth.
- Comparing a PageSpeed Insights score with a DevTools score.
- Reporting a desktop preset score as mobile performance.
- Failing the build on a two point drop in the score.
- Testing only the home page and never a logged in screen.
- Gaming the score while field data gets worse.

---

## 12. Interview Questions

These check that you can run Lighthouse and read it honestly.

| Question | Short Answer |
|---|---|
| What does Lighthouse measure? | One controlled page load on an emulated phone. It reports lab metrics and a score and audits. |
| How is the score built? | Five lab metrics each mapped to a curve and blended with weights that change by version. |
| Why is there no INP in a normal run? | Nobody taps. TBT stands in as the lab signal for a busy main thread. |
| Why does the score change between runs? | Machine speed and background work and page changes. Take the median of five runs. |
| How would you add Lighthouse to CI? | Five runs on each pull request preview. Assert median budgets with a margin and store the reports. |
| How do you measure a tap in the lab? | Record a timespan user flow and tap while it records. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- Lighthouse loads a page in a controlled lab run.
- The score blends five lab metrics with weights that change by version.
- TBT stands in for INP because nobody taps during a navigation run.
- Scores differ across machines and tools so take a median and compare like with like.
- Lighthouse CI guards pull requests and field data gives the verdict.

The next lesson **Time to First Byte and First Contentful Paint** looks at the first two moments of every page load and what pushes them back.
