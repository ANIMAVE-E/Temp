# Bundle Analysis and Reducing JavaScript

*System Design For Frontend Engineers › Performance*

Source: https://algorithmxlr8.io/frontend-system-design/bundle-analysis-and-reducing-javascript

A route fails its script budget and someone asks what is inside the bundle. **Bundle analysis** answers that by opening the built JavaScript and showing which packages and files fill it. Script is the most expensive byte on a page. A photo and a script of the same size download in the same time but only the script must then be parsed and compiled and run on the main thread while the user waits.

![Measure with a treemap and Coverage. Find big boxes and duplicates. Cut them and guard the result](../images/bundle-analysis-and-reducing-javascript/overview.png)

*Measure and find and cut. Then guard the result.*

You will see why script costs more than an image and which size each tool reports. Then come treemaps and Coverage and seven ways to cut JavaScript. A freight app in Bhiwandi and a Node demo tie it together.

---

## 1. Understanding Bundle Analysis

These words come up every time someone opens a bundle report.

- **Transitive dependency:** A package that another package pulls in for you.
- **Minified size:** Code with spaces stripped and names shortened. The engine parses this many bytes.
- **Compressed size:** Bytes on the wire after gzip or Brotli. Brotli is often about 15 percent smaller than gzip.
- **Treemap:** A chart where every module is a box sized by its bytes.
- **Polyfill:** Code that adds a missing feature to older browsers.

> 💡 **Think of It Like This**
> 
> Two parcels reach your flat on the same day. One is a framed family photo and one is a flat pack wardrobe. Each weighs 8 kg so the courier charges the same.
> 
> The photo goes on the wall in two minutes. The wardrobe needs a carpenter all afternoon to unpack it and read the manual and fit every screw. A trainee needs three times the hours. Open the box first and you may find two identical screw kits.
> 
> **Courier weight is the compressed size. The carpenter's afternoon is parse and run time on the main thread and the trainee is a budget phone. Spare kits are duplicates and unused code. Opening the box first is bundle analysis.**

---

## 2. Why JavaScript Costs More Than Other Bytes

Every byte costs download time. Script bytes also cost CPU time and on cheap phones that second bill is larger.

![Both download in about 1 s. Only the script then unpacks to about 700 KB and holds the main thread for about 0.7 s](../images/bundle-analysis-and-reducing-javascript/js-vs-image.png)

*Same download. Very different work after it lands.*

- **Unpacking.** A JPEG is already compressed. Brotli script grows back to its minified size which is often three to four times larger.
- **Work.** Images decode away from the main thread. Script is parsed and compiled and run on it and taps wait meanwhile.
- **Device.** A budget phone runs the same script several times slower than a new laptop. The demo assumes five times.

Each tool reports a different size and mixing them up starts many arguments.

![About 3600 KB of raw source becomes 1788 KB minified and 426 KB after Brotli](../images/bundle-analysis-and-reducing-javascript/sizes.png)

*Three sizes for one bundle.*

| Size | What It Means | Where You See It |
|---|---|---|
| Raw or stat | Source before minifying | Stat size in `webpack-bundle-analyzer` |
| Minified | What the engine parses | Parsed size in the analyzer and `source-map-explorer` and Coverage |
| Compressed | Bytes on the wire | Gzip view in analyzers and the Vite build log and `size-limit` and Bundlephobia |

> **Golden Rule**
> 
> Download time follows the compressed size and main thread cost follows the minified size. Quote both when you report a bundle.

---

## 3. Reading a Bundle Analyzer

An analyzer turns the build into a treemap. For webpack add the plugin and write a static report.

```js
const { BundleAnalyzerPlugin } = require("webpack-bundle-analyzer");

module.exports = {
  plugins: [
    new BundleAnalyzerPlugin({
      analyzerMode: "static",
      reportFilename: "bundle-report.html",
      defaultSizes: "gzip",
      openAnalyzer: false,
    }),
  ],
};
```

For Vite add `rollup-plugin-visualizer` with compressed sizes on.

```js
import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";
import { visualizer } from "rollup-plugin-visualizer";

export default defineConfig({
  plugins: [
    react(),
    visualizer({ filename: "stats.html", template: "treemap", gzipSize: true, brotliSize: true }),
  ],
  build: { sourcemap: true },
});
```

`source-map-explorer` works with any bundler that writes source maps and reads the final minified files.

```bash
npx source-map-explorer "dist/assets/*.js" --gzip --html sme-report.html
```

Here is the booking route from the story with gzip sizes.

![pincodes.json and moment and chart.js are the biggest boxes and date-fns shows up twice](../images/bundle-analysis-and-reducing-javascript/treemap.png)

*Yellow is waste and black is one library twice. Grey is code the route runs.*

1. **Biggest boxes first.** In the gzip or Brotli view the top five usually hold most of the waste.
2. **Same name twice.** Two boxes for `date-fns` or `lodash` next to `lodash-es` mean one library ships twice.
3. **Code this route does not need.** A chart library in the booking chunk or an admin editor in the shared chunk.
4. **Data and polyfills.** A big JSON box or whole icon and locale folders are data. A large `core-js` box means modern phones get fixes they do not need.

---

## 4. Finding Code That Never Runs With Coverage

A treemap shows what loads. The **Coverage panel** in Chrome DevTools shows how much of it ran.

1. Press Ctrl+Shift+P in DevTools or Cmd+Shift+P on a Mac and run Show Coverage.
2. Click the reload button in the panel so recording starts with the page load.
3. Use the page like a user. Pick a pincode and a pickup date and open the fare box.
4. Sort by Unused Bytes and click a file to see the lines that never ran in red.

Coverage counts minified bytes. Treat its unused lines with care.

- **Unused on This Visit**: Did not run while you recorded. A later tap may still need it.
- **Dead Code**: No flow can reach it such as a banner behind a flag off for a year. Delete it.

---

## 5. Checking a Package Before You Add It

The cheapest bytes are the ones you never install. Spend two minutes on every new package.

- **Size.** Bundlephobia and `pkg-size.dev` show minified and gzip size with dependencies included.
- **ESM and tree shakeable.** Look for `module` or `exports` and `"sideEffects": false` in its package file. Without ES modules the bundler keeps the whole package.
- **What it pulls in.** Bundlephobia lists the packages inside and suggests lighter twins. After installing `npm ls` shows the tree.

```bash
npm view date-fns version module sideEffects
npm ls date-fns
npm explain date-fns
```

![Use a native API when one exists. Otherwise check size and dependencies and module format before adding](../images/bundle-analysis-and-reducing-javascript/dep-check.png)

*Ask the browser first. Then check size and module format.*

---

## 6. Swapping Heavy Libraries

Most heavy bundles carry one or two famous libraries doing a few small jobs.

`moment` cannot drop unused parts and webpack also pulls in every locale. The booking screen used it for one date format and one time ago label.

```js
import moment from "moment";

const pickup = moment(booking.pickupAt).format("DD MMM, hh:mm A");
const posted = moment(booking.createdAt).fromNow();
const fare = "₹" + booking.fare.toLocaleString("en-IN");
```

The browser already formats dates and rupees. One `date-fns` function covers the time ago label.

```js
import { formatDistanceToNow } from "date-fns";

const dateTime = new Intl.DateTimeFormat("en-IN", { day: "2-digit", month: "short", hour: "2-digit", minute: "2-digit" });
const rupees = new Intl.NumberFormat("en-IN", { style: "currency", currency: "INR", maximumFractionDigits: 0 });

const pickup = dateTime.format(new Date(booking.pickupAt));
const posted = formatDistanceToNow(new Date(booking.createdAt), { addSuffix: true });
const fare = rupees.format(booking.fare);
```

A whole `lodash` import is about 70 KB minified for a few helpers. Import single functions or use the language.

```js
import debounce from "lodash/debounce";

const searchLoads = debounce(findLoads, 300);
const draftCopy = structuredClone(draft);
const gstin = booking.invoice?.gstin ?? "";

const byCity = {};
for (const load of loads) (byCity[load.toCity] ??= []).push(load);
```

| Heavy Choice | Lighter Choice | Rough Min and Gzip Size |
|---|---|---|
| `moment` with its locales | `Intl.DateTimeFormat` or a few `date-fns` functions | About 70 KB down to 0 to 3 KB |
| A whole `lodash` import | `lodash/debounce` or native methods | About 24 KB down to about 1 KB a function |
| `axios` for simple calls | `fetch` with a small wrapper | About 13 KB down to under 1 KB |
| A chart library for one sparkline | An inline SVG path | About 60 KB down to under 1 KB |

Native APIs cost nothing to download but check that your targets have them.

---

## 7. Removing Duplicates and Needless Polyfills

Two quieter kinds of waste hide in the lock file and the targets.

**Duplicates.** When two packages need versions that do not overlap the package manager installs both. `npm ls` shows where each copy comes from.

```plaintext
freight-web@1.0.0
├── date-fns@3.6.0
└─┬ react-datepicker@4.25.0
  └── date-fns@2.30.0
```

`npm dedupe` only merges ranges that overlap. Here the fix is to upgrade the date picker to a release built on `date-fns` 3. If you are sure the code is compatible you can force one version.

```json
{
  "overrides": { "date-fns": "3.6.0" },
  "resolutions": { "date-fns": "3.6.0" }
}
```

npm reads `overrides` and Yarn reads `resolutions`. A forced major version can break the parent so test its screens.

**Polyfills.** One `import "core-js/stable"` line sends every polyfill to every phone. Set targets from your analytics and let the build add only what they lack.

```json
{
  "browserslist": ["chrome >= 109", "edge >= 109", "firefox >= 115", "safari >= 15.4", "samsung >= 20"]
}
```

```js
module.exports = {
  presets: [["@babel/preset-env", { useBuiltIns: "usage", corejs: "3.37", bugfixes: true }]],
};
```

Vite targets modern browsers by default and adds no polyfills. `@vitejs/plugin-legacy` builds a second `nomodule` bundle that only old browsers download.

---

## 8. Shipping Less Code and Less Data

The last four ways cut things that never needed to be in the bundle.

- **Dead code.** Delete the losing branch when an experiment ends. `knip` lists files and packages nothing imports.
- **Server work.** Markdown to HTML and code highlighting give the same output for every user so do them on the server. **React Server Components** showed a help centre that dropped its parser this way.
- **Data as code.** The phone parses a JSON import in full even for one lookup. Serve big lists from an API and keep only short fixed lists.
- **Whole icon sets.** A helper that finds icons by name keeps every icon. Import the ones you use.

The pincode lookup became a small call.

```js
export async function findArea(pin, signal) {
  const res = await fetch(`/api/pincodes/${pin}`, { signal });
  if (!res.ok) return null;
  return res.json();
}
```

The icon helper looked icons up by string so the bundler had to keep them all.

```js
import * as Icons from "lucide-react";

export function Icon({ name, size = 18 }) {
  const Svg = Icons[name];
  return <Svg size={size} aria-hidden="true" />;
}
```

A fixed map keeps the same helper and ships only the icons in it.

```js
import { IndianRupee, MapPin, Package, Truck } from "lucide-react";

const ICONS = { IndianRupee, MapPin, Package, Truck };

export function Icon({ name, size = 18 }) {
  const Svg = ICONS[name];
  return <Svg size={size} aria-hidden="true" />;
}
```

Here are all seven ways side by side.

| Way | Example | Watch Out For |
|---|---|---|
| Swap heavy libraries | moment to Intl and date-fns | Browser support for native APIs |
| Remove duplicates | One date-fns instead of two | Forced versions that break the parent |
| Drop needless polyfills | core-js only for real targets | Targets guessed instead of measured |
| Delete dead code | Expired banners and finished tests | Code that Coverage missed on one visit |
| Move work to the server | Markdown sent as HTML | Interactive parts still need script |
| Keep data out of the bundle | Pincode lookups through an API | Each lookup is now a request |
| Import only used icons | Named imports in one map | A lookup by name brings every icon back |

---

## 9. Keeping the Bundle Small Over Time

A trimmed bundle grows back unless something watches it.

- **A limit in the pipeline.** Fail a pull request that pushes a route past it. **Performance Budgets** showed how to set it up.
- **Dependency review.** A change to `package.json` needs the package size and a reason the browser cannot do the job.
- **One dependency owner.** One person owns `package.json` and the lock file. Each month they read the treemap and remove duplicates and unused packages.

Chat and analytics scripts from other companies skip your bundler. **Third Party Script Impact** later in this module covers them.

> **Golden Rule**
> 
> Every package must earn its bytes. Ask what it costs and whether the browser already does the job before it reaches `package.json`.

---

## 10. A Real Story: The Freight App That Carried Every Pincode in India

Bhiwandi near Mumbai is full of powerlooms and warehouses. A startup there runs a part load booking web app where traders book a few hundred kilos of space on trucks to Surat and Kolkata. Most bookings come from transport agents on budget phones.

Founder Faisal Momin saw agents phoning in bookings again because the form took six seconds to respond. Frontend lead Zainab Shaikh opened `webpack-bundle-analyzer` and found 426 KB of Brotli script on that route.

> 💡 **Step by Step**
> 
> - The biggest box was `pincodes.json` with about 19000 rows for one lookup. Developer Ketan Mhatre moved the lookup to an API.
> - `moment` and its locales served one date format and one label. Ketan used `Intl.DateTimeFormat` and one `date-fns` function.
> - `npm ls` found `date-fns` 2 inside an old date picker. Upgrading the picker left one copy.
> - `import "core-js/stable"` shipped every polyfill. Analytics showed nearly all visits on Chrome 109 or newer so the team set browserslist targets.
> - A fixed map of 14 icons replaced the whole `lucide-react` import. `lodash` became `lodash/debounce` and two native lines.
> - Zainab put a 180 KB limit on the route in the pipeline and made Ketan the dependency owner.

![Brotli script fell from 426 KB to 175 KB and the form was ready in 2.9 s instead of 6.1 s](../images/bundle-analysis-and-reducing-javascript/story.png)

*Six fixes and no new features.*

Agents went back to the app within two weeks. A month later the check blocked a PDF library added for one receipt button and the server builds receipts now.

---

## 11. Analyze and Trim a Bundle in JavaScript

This demo models the booking route as rows of modules. It prints the analyzer and Coverage views and then applies six fixes. It needs Node.js 18 or newer and no packages.

```js
const PHONE = { name: "budget Android phone", msPerKb: 1.0 };
const LAPTOP = { name: "new laptop", msPerKb: 0.2 };
const LINK_KB_PER_SEC = 200;

const BUNDLE = [
  { name: "src pages and components", pkg: "app", version: "local", via: "direct", min: 180, br: 46.0, used: 0.72 },
  { name: "src/data/pincodes.json", pkg: "pincodes.json", version: "local", via: "direct", min: 512, br: 92.0, used: 0.01 },
  { name: "react-dom", pkg: "react-dom", version: "18.3.1", via: "direct", min: 132, br: 38.0, used: 0.58 },
  { name: "react", pkg: "react", version: "18.3.1", via: "direct", min: 8, br: 3.0, used: 0.7 },
  { name: "chart.js/auto", pkg: "chart.js", version: "4.4.1", via: "direct", min: 204, br: 61.0, used: 0.34 },
  { name: "moment", pkg: "moment", version: "2.29.4", via: "direct", min: 59, br: 17.0, used: 0.22 },
  { name: "moment/locale/*", pkg: "moment", version: "2.29.4", via: "moment", min: 236, br: 49.0, used: 0 },
  { name: "lodash", pkg: "lodash", version: "4.17.21", via: "direct", min: 71, br: 24.0, used: 0.05 },
  { name: "react-datepicker", pkg: "react-datepicker", version: "4.25.0", via: "direct", min: 48, br: 13.0, used: 0.6 },
  { name: "date-fns", pkg: "date-fns", version: "3.6.0", via: "direct", min: 22, br: 6.5, used: 0.8 },
  { name: "date-fns", pkg: "date-fns", version: "2.30.0", via: "react-datepicker", min: 38, br: 10.0, used: 0.5 },
  { name: "core-js/stable", pkg: "core-js", version: "3.37.1", via: "direct", min: 96, br: 27.0, used: 0.06 },
  { name: "lucide-react every icon", pkg: "lucide-react", version: "0.400.0", via: "direct", min: 182, br: 39.0, used: 0.03 },
];

const FIXES = [
  {
    label: "Swap moment for Intl and one date-fns function",
    apply: (mods) =>
      mods
        .filter((m) => m.pkg !== "moment")
        .map((m) => (m.pkg === "date-fns" && m.version === "3.6.0" ? { ...m, min: m.min + 4, br: m.br + 1.5 } : m)),
  },
  {
    label: "Import lodash/debounce alone and use native code",
    apply: (mods) => mods.map((m) => (m.pkg === "lodash" ? { ...m, name: "lodash/debounce", min: 3, br: 1.2, used: 0.9 } : m)),
  },
  {
    label: "Upgrade the date picker so date-fns dedupes",
    apply: (mods) =>
      mods
        .filter((m) => !(m.pkg === "date-fns" && m.version === "2.30.0"))
        .map((m) => (m.pkg === "react-datepicker" ? { ...m, version: "7.3.0" } : m)),
  },
  {
    label: "Polyfill only what the targets lack",
    apply: (mods) => mods.map((m) => (m.pkg === "core-js" ? { ...m, name: "core-js usage only", min: 8, br: 2.5, used: 0.5 } : m)),
  },
  {
    label: "Import the 14 icons the app shows",
    apply: (mods) => mods.map((m) => (m.pkg === "lucide-react" ? { ...m, name: "lucide-react 14 icons", min: 6, br: 2.2, used: 0.9 } : m)),
  },
  {
    label: "Look up pincodes through the API",
    apply: (mods) => mods.filter((m) => m.pkg !== "pincodes.json"),
  },
];

const round1 = (n) => Math.round(n * 10) / 10;
const kb = (n) => `${round1(n).toFixed(1)} KB`;
const sum = (mods, key) => round1(mods.reduce((t, m) => t + m[key], 0));
const unusedKb = (m) => m.min * (1 - m.used);
const pad = (s, w) => String(s).padEnd(w);
const lpad = (s, w) => String(s).padStart(w);

function totals(mods) {
  const min = sum(mods, "min");
  const br = sum(mods, "br");
  const unused = round1(mods.reduce((t, m) => t + unusedKb(m), 0));
  return {
    min,
    br,
    unused,
    phoneMs: Math.round(min * PHONE.msPerKb),
    laptopMs: Math.round(min * LAPTOP.msPerKb),
    downloadS: (br / LINK_KB_PER_SEC).toFixed(2),
  };
}

function biggestPackages(mods, top) {
  const byPkg = new Map();
  for (const m of mods) byPkg.set(m.pkg, (byPkg.get(m.pkg) ?? 0) + m.br);
  const total = sum(mods, "br");
  return [...byPkg.entries()]
    .sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0]))
    .slice(0, top)
    .map(([pkg, br]) => ({ pkg, br, share: Math.round((br / total) * 100) }));
}

function duplicates(mods) {
  const versions = new Map();
  for (const m of mods) {
    if (!versions.has(m.pkg)) versions.set(m.pkg, new Map());
    const v = versions.get(m.pkg);
    if (!v.has(m.version)) v.set(m.version, { via: m.via, br: 0 });
    v.get(m.version).br += m.br;
  }
  return [...versions.entries()].filter(([, v]) => v.size > 1).map(([pkg, v]) => ({ pkg, copies: [...v.entries()] }));
}

function coverage(mods, top) {
  return [...mods]
    .map((m) => ({ name: m.name, unused: round1(unusedKb(m)), min: m.min }))
    .sort((a, b) => b.unused - a.unused || a.name.localeCompare(b.name))
    .slice(0, top);
}

function printCost(label, t) {
  console.log(`${label}`);
  console.log(`  Brotli over the wire   ${lpad(kb(t.br), 9)}   download ${t.downloadS} s at ${LINK_KB_PER_SEC} KB per second`);
  console.log(`  minified to parse      ${lpad(kb(t.min), 9)}   ${PHONE.name} ${t.phoneMs} ms   ${LAPTOP.name} ${t.laptopMs} ms`);
  console.log(`  never ran on load      ${lpad(kb(t.unused), 9)}   ${Math.round((t.unused / t.min) * 100)}% of the minified code`);
}

const before = totals(BUNDLE);
console.log("Booking route bundle of the freight app");
console.log(`Rough model: ${PHONE.msPerKb} ms per minified KB to parse and run on a ${PHONE.name} and ${LAPTOP.msPerKb} ms on a ${LAPTOP.name}`);
console.log("");
printCost("Before any fix", before);

console.log("");
console.log("Biggest packages by Brotli size");
for (const p of biggestPackages(BUNDLE, 6)) console.log(`  ${pad(p.pkg, 18)}${lpad(kb(p.br), 9)}  ${lpad(p.share, 3)}% of the route`);

console.log("");
console.log("Same package in more than one version");
for (const d of duplicates(BUNDLE)) {
  console.log(`  ${d.pkg}`);
  for (const [version, info] of d.copies) console.log(`    ${pad(version, 8)} via ${pad(info.via, 18)}${lpad(kb(info.br), 9)}`);
}

console.log("");
console.log("Coverage style report of minified code that never ran");
for (const c of coverage(BUNDLE, 5)) console.log(`  ${pad(c.name, 26)}${lpad(kb(c.unused), 9)} unused of ${c.min} KB`);

console.log("");
console.log("Applying fixes one at a time");
let mods = BUNDLE;
FIXES.forEach((fix, i) => {
  const was = totals(mods);
  mods = fix.apply(mods);
  const now = totals(mods);
  console.log(`  ${i + 1}. ${pad(fix.label, 50)}saves ${lpad(kb(was.br - now.br), 8)} Brotli and ${lpad(kb(was.min - now.min), 8)} minified`);
});

const after = totals(mods);
console.log("");
printCost("After all six fixes", after);

console.log("");
console.log("Biggest packages now");
for (const p of biggestPackages(mods, 3)) console.log(`  ${pad(p.pkg, 18)}${lpad(kb(p.br), 9)}  ${lpad(p.share, 3)}% of the route`);

console.log("");
console.log(`Saved ${kb(before.br - after.br)} on the wire and about ${before.phoneMs - after.phoneMs} ms of main thread work on the ${PHONE.name}`);
```

Save it as bundle_check.mjs and run `node bundle_check.mjs` in a terminal.

```plaintext
Booking route bundle of the freight app
Rough model: 1 ms per minified KB to parse and run on a budget Android phone and 0.2 ms on a new laptop

Before any fix
  Brotli over the wire    425.5 KB   download 2.13 s at 200 KB per second
  minified to parse      1788.0 KB   budget Android phone 1788 ms   new laptop 358 ms
  never ran on load      1408.6 KB   79% of the minified code

Biggest packages by Brotli size
  pincodes.json       92.0 KB   22% of the route
  moment              66.0 KB   16% of the route
  chart.js            61.0 KB   14% of the route
  app                 46.0 KB   11% of the route
  lucide-react        39.0 KB    9% of the route
  react-dom           38.0 KB    9% of the route

Same package in more than one version
  date-fns
    3.6.0    via direct               6.5 KB
    2.30.0   via react-datepicker    10.0 KB

Coverage style report of minified code that never ran
  src/data/pincodes.json     506.9 KB unused of 512 KB
  moment/locale/*            236.0 KB unused of 236 KB
  lucide-react every icon    176.5 KB unused of 182 KB
  chart.js/auto              134.6 KB unused of 204 KB
  core-js/stable              90.2 KB unused of 96 KB

Applying fixes one at a time
  1. Swap moment for Intl and one date-fns function    saves  64.5 KB Brotli and 291.0 KB minified
  2. Import lodash/debounce alone and use native code  saves  22.8 KB Brotli and  68.0 KB minified
  3. Upgrade the date picker so date-fns dedupes       saves  10.0 KB Brotli and  38.0 KB minified
  4. Polyfill only what the targets lack               saves  24.5 KB Brotli and  88.0 KB minified
  5. Import the 14 icons the app shows                 saves  36.8 KB Brotli and 176.0 KB minified
  6. Look up pincodes through the API                  saves  92.0 KB Brotli and 512.0 KB minified

After all six fixes
  Brotli over the wire    174.9 KB   download 0.87 s at 200 KB per second
  minified to parse       615.0 KB   budget Android phone 615 ms   new laptop 123 ms
  never ran on load       272.2 KB   44% of the minified code

Biggest packages now
  chart.js            61.0 KB   35% of the route
  app                 46.0 KB   26% of the route
  react-dom           38.0 KB   22% of the route

Saved 250.6 KB on the wire and about 1173 ms of main thread work on the budget Android phone
```

Here is what each part does.

1. **BUNDLE.** One row per module. Sizes are minified and Brotli KB and `used` is the share that ran.
2. **biggestPackages.** Adds Brotli KB per package like a treemap.
3. **duplicates.** Finds a package in more than one version.
4. **coverage.** Sums minified bytes that never ran.

The route drops from 425.5 KB to 174.9 KB and modelled phone cost from about 1.8 s to 0.6 s. JSON compresses well so the pincode file looked modest in the gzip view. In minified bytes it outweighed all three library fixes together.

`chart.js` is now the biggest package and only the tracking screen draws a chart. Loading it there alone is code splitting and it gets its own lesson.

The ms per KB rates are a rough model and not a measurement.

Try these changes yourself.

1. Model an older phone by giving the phone a rate of 2 ms per KB.
2. Remove fix 6 and watch `pincodes.json` top the list again.
3. Add a `lodash` row with version 4.17.15 and see the duplicate report catch it.

---

## 12. Common Mistakes

These keep bundles heavy even after a cleanup.

- Reading only the gzip number and forgetting parse cost.
- Deleting code that Coverage marked unused after one visit.
- Forcing a version with overrides and never testing the parent package.
- Adding a package for one helper the browser already has.
- Trimming once with no check so the bundle grows back.

---

## 13. Interview Questions

These check that you can find and cut JavaScript weight.

| Question | Short Answer |
|---|---|
| Why does 200 KB of script cost more than a 200 KB image? | Same download. Script then unpacks and is parsed and compiled and run on the main thread. |
| How do you find what fills a bundle? | An analyzer treemap in the gzip or Brotli view plus the Coverage panel. |
| How do you vet a new package? | Size and dependencies on Bundlephobia and an ES module build with no side effects. |
| How do you remove a duplicate version? | Find it with `npm ls`. Upgrade the parent or dedupe or force one version. |
| How do you stop shipping polyfills to modern phones? | Targets from analytics and polyfills added by usage. |
| How does a bundle stay small? | A limit in CI and dependency review and one owner. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- Script costs download time plus main thread time to parse and compile and run.
- Compressed size sets download time and minified size sets main thread cost.
- Read treemaps for big boxes and duplicates and data and polyfills.
- Swap heavy libraries and dedupe and polyfill only for real targets.
- Keep data and fixed work on the server and import only the icons you use.

The next lesson **Code Splitting, Lazy Loading and Tree Shaking** shows how to load the code that stays only when a screen needs it.
