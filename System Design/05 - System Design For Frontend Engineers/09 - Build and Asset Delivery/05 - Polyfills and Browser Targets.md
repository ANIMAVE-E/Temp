# Polyfills and Browser Targets

*System Design For Frontend Engineers › Build and Asset Delivery*

Source: https://algorithmxlr8.io/frontend-system-design/polyfills-and-browser-targets

Your build turns modern syntax into code older browsers can parse. That still leaves a gap. A phone may parse your code fine and then crash when it calls a method it has never heard of. Polyfills fill that gap and browser targets decide how many of them you ship.

![New syntax like optional chaining is rewritten by the transpiler at build time while missing APIs like Array at and structured clone are added by a polyfill at runtime](../images/polyfills-and-browser-targets/overview.png)

*Syntax is rewritten and missing APIs are added.*

This lesson separates syntax from APIs. It covers browserslist queries and core js and Baseline. It compares feature detection with user agent sniffing and looks at the trust risk of polyfill services. A team from Shivamogga shows the cost of a lazy target and a small script compares three target sets.

---

## 1. Understanding Polyfill Terms

These words show up in every build config that talks about browsers.

- **Polyfill:** Code that adds a missing built in API so the rest of your app can call it.
- **Browser target:** The list of browsers and versions your build promises to support.
- **browserslist:** A shared query format that Babel and SWC and PostCSS all read.
- **core js:** The standard library of polyfills that Babel and SWC inject from.
- **Baseline:** A label that says a web feature works in all major browsers.
- **Feature detection:** Checking at runtime if an API exists before you use it.

> 💡 **Think of It Like This**
> 
> A wedding caterer in a small town plans a menu for three hundred guests. Most guests eat everything. A few elders cannot chew hard rotis and need soft phulkas.
> 
> A smart caterer asks the family who is coming and makes soft phulkas only for those tables. A lazy caterer makes phulkas for every plate and wastes flour and time.
> 
> **Polyfills are the soft phulkas. Your analytics is the guest list.**

---

## 2. Syntax Versus APIs

A transpiler and a polyfill solve two different problems.

Syntax like `a?.b` must be rewritten before the browser parses the file. A transpiler handles that at build time. An API like `[1, 2, 3].at(-1)` parses fine everywhere. It only fails when the method is absent on that browser. A polyfill checks for the method and adds it if missing.

| Feature | Kind | Fix |
|---|---|---|
| Optional chaining | Syntax | Transpile |
| `Array.prototype.at` | API | Polyfill |
| `structuredClone` | API | Polyfill |
| `Promise.withResolvers` | API | Polyfill |

---

## 3. Choosing Targets with browserslist

One query in package.json drives every tool in the build.

![browserslist picks target browsers where defaults is a broad mix and last 2 versions covers each browser and more than 0.5 percent of Indian users filters by usage and not dead drops abandoned browsers](../images/polyfills-and-browser-targets/queries.png)

*Each query adds or removes browsers from the list.*

```json
{
  "browserslist": ["> 0.5% in IN", "last 2 Chrome versions", "not dead"]
}
```

Run `npx browserslist` to see the exact list a query produces. Generic queries like `last 2 versions` can pull in Internet Explorer and other dead browsers. Global usage numbers also hide India. Old Samsung Internet and Chrome 109 on Windows 7 machines matter far more here than in the US. The best source is your own analytics. Export real browser versions and feed them to browserslist as a custom stats file.

---

## 4. core js with usage or entry

Babel and SWC read your targets and pull polyfills from core js.

![With useBuiltIns usage the tool scans each file and adds only the APIs targets lack while entry expands one core js import into every API the targets lack and covers code the scan cannot see](../images/polyfills-and-browser-targets/corejs.png)

*Usage is smaller and entry is safer for unseen code.*

```json
{
  "presets": [
    ["@babel/preset-env", { "useBuiltIns": "usage", "corejs": "3.39" }]
  ]
}
```

Usage mode is the right choice for most apps. Entry mode helps when dependencies call APIs that the scan never reads. Either way the list depends on targets. Lower targets mean more polyfill code.

---

## 5. Baseline and Feature Detection

Baseline gives a quick answer to whether a feature is safe.

A feature is **newly available** once it ships in the latest Chrome and Edge and Firefox and Safari. It becomes **widely available** thirty months later. Widely available features rarely need a polyfill. Newly available ones like `Promise.withResolvers` often still need one.

![The app checks whether window has structured clone and uses the native method when it does and loads a polyfill chunk first when it does not](../images/polyfills-and-browser-targets/detect.png)

*Check for the API and load a fix only when it is missing.*

Always detect the feature and never sniff the user agent. A user agent string lies and changes with every release. A check like `"structuredClone" in window` tells you the truth on that exact device.

> **Golden Rule**
> 
> Golden Rule: Test for the API you need on the device that runs it. Browser names and version numbers are only a guess.

---

## 6. Costs and Limits of Polyfills

Polyfills are not free and some features cannot be faked at all.

- **Wasted bytes:** A modern phone downloads and parses polyfills it never runs. The next lesson shows one way around it.
- **Runtime services:** A script tag from a polyfill service runs with full access to your page. In 2024 the polyfill.io domain was sold and began serving malware to over 100,000 sites. Bundle polyfills yourself or self host them.
- **CSS features:** Container queries or `:has()` cannot be patched by a script in any clean way. Use fallbacks with `@supports`.
- **Deep engine features:** `Proxy` and real weak references need engine support. No script can add them.

---

## 7. A Real Story: The Blank Screen at the Areca Mandi

Shivamogga in Karnataka is a major market for areca nut. A local startup runs a web app where farmers and traders see daily rates and book lots.

Founder Girish Hegde saw complaints about a blank screen. Developer Nandini Kulkarni found the config used a copied `last 2 versions` query and core js in entry mode.

> 💡 **Step by Step**
> 
> - Nandini pulled six months of browser versions from their analytics.
> - She found older Samsung Internet builds on cheap phones with no `structuredClone`.
> - Lead Pradeep Gowda wrote a target query from that data and dropped dead browsers.
> - He switched core js to usage mode and removed a third party polyfill script.
> - A feature check now loads the clone polyfill only where it is missing.

![Before the fix the team used a copied last 2 versions query with about 48 KB of polyfills and a blank screen for about 3 percent of users and after the fix a query from analytics with about 6 KB and no crash](../images/polyfills-and-browser-targets/story.png)

*Targets from real data cut bytes and fixed the crash.*

---

## 8. Comparing Target Sets in JavaScript

This demo checks three browserslist style queries against a small usage table. It needs Node.js 18 or newer and no packages.

```js
const features = [
  { name: "Array.prototype.at", bytes: 420, min: { chrome: 92, edge: 92, samsung: 16, safari: 15.4, firefox: 90 } },
  { name: "Object.hasOwn", bytes: 310, min: { chrome: 93, edge: 93, samsung: 17, safari: 15.4, firefox: 92 } },
  { name: "structuredClone", bytes: 4200, min: { chrome: 98, edge: 98, samsung: 18, safari: 15.4, firefox: 94 } },
  { name: "Promise.withResolvers", bytes: 380, min: { chrome: 119, edge: 119, samsung: 25, safari: 17.4, firefox: 121 } },
  { name: "Proxy", bytes: 0, canPolyfill: false, min: { chrome: 49, edge: 12, samsung: 5, safari: 10, firefox: 18 } },
];

const usage = [
  { browser: "chrome", version: 131, share: 41.0 },
  { browser: "chrome", version: 130, share: 9.5 },
  { browser: "chrome", version: 109, share: 3.1 },
  { browser: "samsung", version: 27, share: 7.2 },
  { browser: "samsung", version: 26, share: 1.9 },
  { browser: "samsung", version: 18, share: 0.9 },
  { browser: "safari", version: 18.1, share: 8.4 },
  { browser: "safari", version: 17.6, share: 2.6 },
  { browser: "safari", version: 15.2, share: 0.7 },
  { browser: "edge", version: 131, share: 3.8 },
  { browser: "edge", version: 130, share: 0.4 },
  { browser: "firefox", version: 133, share: 0.9 },
  { browser: "firefox", version: 132, share: 0.2 },
  { browser: "ie", version: 11, share: 0.3, dead: true },
  { browser: "ie", version: 10, share: 0.0, dead: true },
];

function lastVersions(n) {
  const byBrowser = new Map();
  for (const row of usage) {
    const list = byBrowser.get(row.browser) ?? [];
    list.push(row);
    byBrowser.set(row.browser, list);
  }
  const picked = [];
  for (const list of byBrowser.values()) {
    list.sort((a, b) => b.version - a.version);
    picked.push(...list.slice(0, n));
  }
  return picked;
}

const targetSets = [
  { query: "last 2 versions", select: () => lastVersions(2) },
  { query: "> 2% in IN", select: () => usage.filter((r) => r.share > 2) },
  { query: "> 0.5% in IN, not dead", select: () => usage.filter((r) => r.share > 0.5 && !r.dead) },
];

function supports(feature, row) {
  const min = feature.min[row.browser];
  return min !== undefined && row.version >= min;
}

const total = usage.reduce((sum, r) => sum + r.share, 0);

for (const set of targetSets) {
  const rows = set.select();
  const share = rows.reduce((sum, r) => sum + r.share, 0);
  const needed = [];
  const blocked = [];
  for (const feature of features) {
    const missing = rows.filter((r) => !supports(feature, r));
    if (missing.length === 0) continue;
    const label = `${feature.name} (${missing.map((r) => `${r.browser} ${r.version}`).join(", ")})`;
    if (feature.canPolyfill === false) blocked.push(label);
    else needed.push({ label, bytes: feature.bytes });
  }
  const bytes = needed.reduce((sum, n) => sum + n.bytes, 0);
  console.log(`Target: ${set.query}`);
  console.log(`  Browsers matched: ${rows.length}`);
  console.log(`  Users covered: ${((share / total) * 100).toFixed(1)}%`);
  console.log(`  Polyfills needed: ${needed.length}`);
  for (const n of needed) console.log(`    + ${n.label}`);
  for (const b of blocked) console.log(`    ! cannot polyfill ${b}`);
  console.log(`  Polyfill bytes: ${bytes}`);
  console.log("");
}
```

Save it as targets.mjs and run `node targets.mjs` in a terminal.

```plaintext
Target: last 2 versions
  Browsers matched: 12
  Users covered: 94.2%
  Polyfills needed: 4
    + Array.prototype.at (ie 11, ie 10)
    + Object.hasOwn (ie 11, ie 10)
    + structuredClone (ie 11, ie 10)
    + Promise.withResolvers (ie 11, ie 10)
    ! cannot polyfill Proxy (ie 11, ie 10)
  Polyfill bytes: 5310

Target: > 2% in IN
  Browsers matched: 7
  Users covered: 93.4%
  Polyfills needed: 1
    + Promise.withResolvers (chrome 109)
  Polyfill bytes: 380

Target: > 0.5% in IN, not dead
  Browsers matched: 11
  Users covered: 98.9%
  Polyfills needed: 4
    + Array.prototype.at (safari 15.2)
    + Object.hasOwn (safari 15.2)
    + structuredClone (safari 15.2)
    + Promise.withResolvers (chrome 109, samsung 18, safari 15.2)
  Polyfill bytes: 5310
```

The generic query pulls in Internet Explorer and still cannot ship `Proxy`. The strict share query needs one small polyfill but drops real users. The analytics query covers the most users. Those extra users cost about 5 KB of polyfills.

---

## 9. Common Mistakes

These show up in many production builds.

- **Copying a target query from a blog.** Your users in India use different browsers.
- **Thinking Babel fixes missing APIs.** Syntax lowering never adds a method.
- **Loading polyfills from a third party domain.** You hand your page to a stranger.
- **Sniffing the user agent.** Detect the feature instead.

---

## 10. Interview Questions

Expect these when browser support comes up.

| Question | Short Answer |
|---|---|
| Transpile or polyfill? | Transpile new syntax and polyfill missing APIs. |
| How do you pick browser targets? | Build a browserslist query from your own analytics. |
| Usage or entry in core js? | Usage adds only APIs your code calls and entry adds all for targets. |
| Why avoid polyfill.io style services? | A third party script runs with full page access and was hijacked in 2024. |
| What can you not polyfill? | Proxy and most CSS features. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- Transpilers rewrite syntax and polyfills add missing APIs.
- browserslist drives targets for every tool in the build.
- Build the target query from your own analytics.
- Use core js in usage mode for most apps.
- Baseline widely available features rarely need polyfills.
- Detect features and self host every polyfill.

The next lesson **Differential Loading for Modern Browsers** shows how to keep polyfills away from browsers that do not need them.
