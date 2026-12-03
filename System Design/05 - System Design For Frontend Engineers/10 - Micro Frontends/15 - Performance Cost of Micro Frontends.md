# Performance Cost of Micro Frontends

*System Design For Frontend Engineers › Micro Frontends*

Source: https://algorithmxlr8.io/frontend-system-design/performance-cost-of-micro-frontends

The **Independent Deployments and Versioning** lesson let every team ship alone. That freedom has a price the user pays on every visit. A page built from four apps is usually heavier than the same page built as one. How much heavier depends on your choices.

![A shell with three apps adds bytes and round trips that are measured per app and then fixed by sharing and flattening with a budget per app](../images/performance-cost-of-micro-frontends/overview.png)

*The split adds cost so you measure it and then cap it.*

This lesson covers where the extra cost comes from and how to measure it per app. Then the fixes and when it is better to merge apps back.

---

## 1. Understanding the Terms

These words come up when people talk about micro frontend speed.

- **Remote entry:** A small file per app that tells the shell which chunks to load.
- **Request waterfall:** Requests that wait on each other so their round trips add up.
- **Per app budget:** A size or timing limit owned by one team and checked in CI.
- **RUM tag:** A label like the app name attached to real user timing data.
- **Long Animation Frame:** A slow frame report that names the scripts behind it.

> 💡 **Think of It Like This**
> 
> Think of a family ordering lunch in Pune from four different restaurants.
> 
> Each order comes with its own plates and pickle. Four riders ring the bell at four different times. Nobody can sit down until the last one arrives. One thali place would have sent one bag with one set of plates.
> 
> **The restaurants are micro frontends and the extra plates are duplicate libraries. The late riders are the waterfall.**

---

## 2. Where the Cost Comes From

The cost has two sides and both grow with each new app.

![Network cost comes from duplicate code and many requests and waterfalls while main thread cost comes from several startups and late mounts and layout shifts](../images/performance-cost-of-micro-frontends/sources.png)

*Network cost on the left and main thread cost on the right.*

On the network side each app may carry its own React or date library. The shell often loads a manifest then a remote entry then chunks so three round trips stack up. Each app may also call `/api/me` for the same user.

On the main thread several apps boot their own router and store. Fragments mount at different times and push content around. That hurts LCP and CLS and INP from the **Core Web Vitals** lesson.

---

## 3. Measuring Cost per Micro Frontend

A single page score hides which team caused the slowdown.

- **Bundle size in CI:** Each app build reports its gzip size and the diff from main.
- **RUM tagged by app:** Every timing and error carries the app name and version.
- **Long Animation Frames:** The script URL in each report maps back to one app.
- **Waterfall review:** A trace of the first load shows which requests wait on others.

Now a slow INP points at `catalog@3.1.0` and not the whole page.

---

## 4. Fixing the Network Side

Most savings come from sending fewer bytes in fewer trips.

| Fix | What it removes |
|---|---|
| Share the framework once | Three extra React copies and their startup work |
| Inline the manifest in HTML | One full round trip before any app can start |
| Preload entries for the route | The wait between shell code and remote entries |
| Server side composition or streaming | Client waterfalls for the first screen |
| Shell fetches common data once | Repeated calls for the same user and config |

For preloading the server writes `modulepreload` or `preload` links only for apps on the current route.

![A serial load fetches each file after the last while a flattened load inlines the manifest and downloads shell and entries together](../images/performance-cost-of-micro-frontends/waterfall.png)

*Inlining and preloading turn five trips into three.*

---

## 5. Fixing the Main Thread and Layout

Bytes are only half the story because code still has to run.

- **Reserve space:** Give each slot a fixed height skeleton so late mounts cause no shift.
- **Lazy load below the fold:** Mount the reviews or footer apps only when they near the viewport.
- **One shared design CSS:** Load the reset and tokens once from the shell.
- **Per app budget in CI:** Fail the build when an app grows past its limit.

> **Golden Rule**
> 
> Golden Rule: Every micro frontend gets its own budget and its own owner for that budget.

---

## 6. When the Cost Is Fine

Some overhead is a fair trade for team speed.

An admin tool used on office laptops can afford an extra round trip. A shopping page on budget phones over 4G cannot. If two apps always load together and one team ships both they are paying the cost for nothing.

![Apps that always load together stay split only if different teams ship them often](../images/performance-cost-of-micro-frontends/merge.png)

*Split only where separate teams really ship separately.*

---

## 7. A Real Story: The Mirror Store That Loaded Slowly

Aranmula in Kerala is known for its hand polished metal mirrors. A small brand there sells them online.

Founder Gireesh Unnithan split the store into header and catalog and cart apps. Developer Aswathy Kaimal saw the home page take almost three seconds on a mid range phone.

> 💡 **Step by Step**
> 
> - Lead Biju Panicker opened a trace and found four copies of React.
> - Aswathy made React a shared singleton loaded once by the shell.
> - The trace still showed the manifest arriving only after the shell ran.
> - Biju moved the manifest into the HTML and added modulepreload links for the route.
> - Buyers then reported the product grid jumping when the cart badge mounted.
> - Aswathy reserved fixed slots with skeletons and added a size budget per app in CI.

![The Aranmula store moved from four React copies and a late manifest and a jumping grid to one React and an inlined manifest and skeleton slots](../images/performance-cost-of-micro-frontends/story.png)

*Sharing and inlining and reserving space cut the load time.*

The budget check later caught the catalog app growing and the team split off its reviews widget.

---

## 8. A Page Load Model in Node

This script models a shell and three apps with a fixed round trip and bandwidth. It compares three setups against a 70 KB budget per app.

```js
const RTT_MS = 150;
const BYTES_PER_MS = 200;
const REACT_KB = 45;
const BUDGET_KB = 70;

const shell = { name: "shell", codeKb: 40 };
const apps = [
  { name: "header", entryKb: 6, codeKb: 30 },
  { name: "catalog", entryKb: 6, codeKb: 90 },
  { name: "cart", entryKb: 6, codeKb: 50 },
];

function stageMs(kb) {
  return RTT_MS + Math.round((kb * 1000) / BYTES_PER_MS);
}

function plan(setup) {
  const reactInApps = !setup.sharedReact;
  const appKb = (a) => a.codeKb + (reactInApps ? REACT_KB : 0);
  const shellKb = shell.codeKb + REACT_KB;
  const entriesKb = apps.reduce((s, a) => s + a.entryKb, 0);
  const chunksKb = apps.reduce((s, a) => s + appKb(a), 0);
  const stages = [];
  if (setup.inlineManifest) {
    stages.push({ label: "html with manifest", kb: 22 });
    stages.push({ label: "shell plus preloaded entries", kb: shellKb + entriesKb });
  } else {
    stages.push({ label: "html", kb: 20 });
    stages.push({ label: "shell js", kb: shellKb });
    stages.push({ label: "manifest json", kb: 2 });
    stages.push({ label: "remote entries", kb: entriesKb });
  }
  stages.push({ label: "app chunks", kb: chunksKb });
  const reactCopies = 1 + (reactInApps ? apps.length : 0);
  const totalJs = shellKb + entriesKb + chunksKb;
  return { stages, reactCopies, totalJs, appKb };
}

function run(title, setup) {
  const { stages, reactCopies, totalJs, appKb } = plan(setup);
  console.log(title);
  let clock = 0;
  for (const s of stages) {
    const ms = stageMs(s.kb);
    clock += ms;
    console.log(`  ${s.label.padEnd(30)} ${String(s.kb).padStart(4)} KB  +${String(ms).padStart(4)} ms  at ${clock} ms`);
  }
  console.log(`  round trips ${stages.length}  react copies ${reactCopies}  total js ${totalJs} KB  page ready ${clock} ms`);
  const checks = apps.map((a) => {
    const kb = appKb(a) + a.entryKb;
    return `${a.name} ${kb} KB ${kb <= BUDGET_KB ? "ok" : "OVER"}`;
  });
  console.log(`  budget ${BUDGET_KB} KB per app: ${checks.join(" | ")}`);
  console.log("");
  return clock;
}

const a = run("A naive: React in every app, serial manifest", { sharedReact: false, inlineManifest: false });
const b = run("B shared React only", { sharedReact: true, inlineManifest: false });
const c = run("C shared React, inlined manifest, preloaded entries", { sharedReact: true, inlineManifest: true });
console.log(`page ready A ${a} ms  B ${b} ms  C ${c} ms  saved ${a - c} ms`);
```

Save it as mfe-cost.mjs and run `node mfe-cost.mjs` to see this output.

```plaintext
A naive: React in every app, serial manifest
  html                             20 KB  + 250 ms  at 250 ms
  shell js                         85 KB  + 575 ms  at 825 ms
  manifest json                     2 KB  + 160 ms  at 985 ms
  remote entries                   18 KB  + 240 ms  at 1225 ms
  app chunks                      305 KB  +1675 ms  at 2900 ms
  round trips 5  react copies 4  total js 408 KB  page ready 2900 ms
  budget 70 KB per app: header 81 KB OVER | catalog 141 KB OVER | cart 101 KB OVER

B shared React only
  html                             20 KB  + 250 ms  at 250 ms
  shell js                         85 KB  + 575 ms  at 825 ms
  manifest json                     2 KB  + 160 ms  at 985 ms
  remote entries                   18 KB  + 240 ms  at 1225 ms
  app chunks                      170 KB  +1000 ms  at 2225 ms
  round trips 5  react copies 1  total js 273 KB  page ready 2225 ms
  budget 70 KB per app: header 36 KB ok | catalog 96 KB OVER | cart 56 KB ok

C shared React, inlined manifest, preloaded entries
  html with manifest               22 KB  + 260 ms  at 260 ms
  shell plus preloaded entries    103 KB  + 665 ms  at 925 ms
  app chunks                      170 KB  +1000 ms  at 1925 ms
  round trips 3  react copies 1  total js 273 KB  page ready 1925 ms
  budget 70 KB per app: header 36 KB ok | catalog 96 KB OVER | cart 56 KB ok

page ready A 2900 ms  B 2225 ms  C 1925 ms  saved 975 ms
```

Sharing React saves 135 KB and inlining saves two round trips. The catalog stays over budget because network tricks never shrink an app's own code.

---

## 9. Common Mistakes

These show up in most first attempts.

- **One budget for the whole page.** Nobody owns a regression so nobody fixes it.
- **Preloading every app.** Pages download code they never render.
- **Each app fetching the user.** The same request runs three times on boot.
- **No reserved space.** Late fragments push content down and CLS climbs.
- **Splitting what one team owns.** You pay the overhead with no team benefit.

---

## 10. Interview Questions

These come up when interviewers push on the downside of micro frontends.

| Question | Short Answer |
|---|---|
| Why are micro frontends slower by default? | Duplicate libraries and extra round trips and several app startups. |
| How do you find the app that is slow? | Per app bundle reports in CI and RUM and LoAF data tagged by app. |
| How do you remove the manifest round trip? | Inline the manifest in the HTML and preload entries for the route. |
| How do you stop layout shift? | Reserve fixed space with skeletons before each fragment mounts. |
| When would you merge apps back? | When they always load together and one team ships both. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- Cost comes from duplicate code and waterfalls and repeated fetches.
- Several startups and late mounts add main thread and layout cost.
- Measure bundle size and RUM and LoAF per app.
- Share the framework once and fetch common data in the shell.
- Inline the manifest and preload entries for the current route.
- Use server composition or streaming for the first screen.
- Reserve space with skeletons and lazy load below the fold.
- Merge apps that one team ships and that always load together.

The next lesson **Testing Micro Frontends** looks at how to test apps that are built and shipped apart.
