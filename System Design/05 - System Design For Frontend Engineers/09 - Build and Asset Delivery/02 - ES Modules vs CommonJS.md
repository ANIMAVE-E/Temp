# ES Modules vs CommonJS

*System Design For Frontend Engineers › Build and Asset Delivery*

Source: https://algorithmxlr8.io/frontend-system-design/es-modules-vs-commonjs

Every bundler has to read two kinds of import syntax. CommonJS came from Node and uses `require`. ES modules are the language standard and use `import` and `export`. The difference decides the size of your final bundle.

![CommonJS uses a runtime require call and its shape is known only after it runs and it returns copied values while ES modules use import lines whose shape is known before running and give live bindings](../images/es-modules-vs-commonjs/overview.png)

*Same goal with very different rules.*

This lesson compares both formats and shows why static imports allow tree shaking. It covers how Node picks a format and the interop traps between the two. A team from Bhadohi shows the fix and a Node demo proves live bindings.

---

## 1. Understanding Module Terms

These words come up whenever a build mixes the two formats.

- **CommonJS:** The Node format where `require` loads a file and `module.exports` holds what it shares.
- **ES module (ESM):** The standard format with `import` and `export` statements.
- **Static structure:** Imports and exports sit at the top level so tools can read them without running code.
- **Live binding:** An import that always shows the current value of the export.
- **Interop:** The glue that lets one format load code written in the other.
- **Exports field:** A map in `package.json` that says which file each consumer should load.

> 💡 **Think of It Like This**
> 
> A railway reservation chart is pasted on the coach before the train leaves. Anyone can read who sits where without boarding. That is an ES module.
> 
> An unreserved general coach is different. You learn who is inside only after the train starts moving. That is CommonJS.
> 
> **A bundler is the ticket checker. With the chart it can drop empty berths before departure. With the general coach it must keep every seat.**

---

## 2. How CommonJS Works

CommonJS was built for Node servers where files sit on a local disk.

```js
const { formatRupees } = require("./utils");
const lang = getLang();
const messages = require("./messages/" + lang);
module.exports = { renderPrice };
```

- **Synchronous:** The call blocks until the file is read and run.
- **Dynamic:** The path can be any string built at runtime.
- **Evaluated at runtime:** The exported object exists only after the file runs.
- **Copied values:** A number in `module.exports` is a snapshot that never updates.

Blocking reads are cheap on a server disk. In a browser each read is a network trip so CommonJS cannot run there without a bundler.

---

## 3. How ES Modules Work

ES modules were designed for the browser and for tools.

```js
import { formatRupees } from "./utils.js";
export let currency = "INR";
export function setCurrency(next) { currency = next; }
const config = await fetch("/config.json").then((r) => r.json());
```

Imports must sit at the top level with plain string paths. The loader reads the whole graph first and links every import to its export slot. Code runs only after that.

![The entry is read and imports are parsed without running code and all files are fetched and linked to export slots and then each module runs once](../images/es-modules-vs-commonjs/loading.png)

*ESM links the graph before any code runs.*

- **Live bindings:** When `setCurrency` changes the value every importer sees the new one.
- **Async loading:** Files can be fetched in parallel over the network.
- **Top level await:** A module can wait for data before its importers run.
- **Native in browsers:** A `<script type="module">` tag loads ESM with no build step.

---

## 4. Why Static Imports Allow Tree Shaking

A bundler can only remove code it can prove is unused.

With ESM it reads every import line and knows exactly which names each file needs. With CommonJS a computed key or a runtime path hides the answer. The safe choice is to keep everything.

![An ESM import of two named exports lets the bundler keep only those two while a CommonJS require with a computed key forces it to keep every export](../images/es-modules-vs-commonjs/shaking.png)

*Only static imports let a bundler drop exports.*

For code splitting ESM offers `import()` as an expression. It returns a promise and the bundler cuts a new chunk at that point.

> **Golden Rule**
> 
> Golden Rule: Write ESM in your source with static imports. Use the dynamic form only where you want a new chunk.

---

## 5. How Node Chooses a Format

Node has to decide the format of every file before it runs it.

![Node checks the file extension first where mjs means ESM and cjs means CommonJS and otherwise reads the type field of the nearest package.json](../images/es-modules-vs-commonjs/node.png)

*The extension wins and then the type field decides.*

| Signal | Format Node uses |
|---|---|
| File ends in `.mjs` | ES module |
| File ends in `.cjs` | CommonJS |
| `"type": "module"` in package.json | ES module for `.js` files |
| No type field at all | CommonJS for `.js` files |

---

## 6. Interop Pitfalls

Most module bugs appear where the two formats meet.

- **Default export mismatch:** ESM importing CommonJS gets the whole `module.exports` object as its default import.
- **The __esModule flag:** Compilers set this on ESM turned into CommonJS. Some tools read it and others do not so a default import can arrive wrapped.
- **Requiring ESM:** Older Node throws an error here. Newer versions allow it only when the module has no top level await.
- **Dual package hazard:** A package ships both formats and the app loads both. You get two copies of its state.

---

## 7. The Exports Field and Shipping ESM

Libraries tell each consumer which file to load with conditions.

```json
{
  "name": "@bunkar/format",
  "type": "module",
  "exports": {
    ".": {
      "import": "./dist/index.js",
      "require": "./dist/index.cjs"
    }
  },
  "sideEffects": false
}
```

Bundlers and Node read the `import` condition for ESM consumers and the `require` condition for CommonJS ones. Libraries should ship ESM first so apps can tree shake them. Keep the CommonJS build thin and free of state to avoid the dual package hazard. How paths inside this map resolve comes in the next lesson.

---

## 8. A Real Story: The Carpet Catalog That Shipped Everything

Bhadohi in Uttar Pradesh is known across the world for hand knotted carpets. A small export house there runs a web catalog where foreign buyers browse rugs and see prices in their own currency.

Founder Mohsin Ansari heard that buyers in slow hotel networks left before the catalog loaded. Developer Navneet Pandey found a shared helper package written in CommonJS with one big index file.

> 💡 **Step by Step**
> 
> - Navneet saw the whole helper package in the home page bundle.
> - The index used a computed require for each locale so nothing could be dropped.
> - He rewrote the helpers as ESM with named exports and static imports.
> - Lead Shabnam Qureshi added an exports map with import and require conditions.
> - Shabnam moved the currency state into one ESM file so both builds share it.

![Before the fix CommonJS helpers put about 210 KB in the home page with two drifting copies of currency state and after the ESM rewrite it was about 18 KB with one shared copy](../images/es-modules-vs-commonjs/story.png)

*ESM helpers let the bundler drop unused code.*

---

## 9. Live Bindings and Static Analysis in JavaScript

This demo loads one counter both ways and then scans imports the way a bundler would. It needs Node.js 18 or newer and no packages.

```js
const counterSource = `let count = 0;
function increment() { count += 1; }`;

function loadCommonJS(src) {
  const module = { exports: {} };
  const body = src + "\nmodule.exports = { count, increment };";
  new Function("module", "exports", body)(module, module.exports);
  return module.exports;
}

async function loadESM(src) {
  const body = src.replace("let count", "export let count").replace("function increment", "export function increment");
  return import("data:text/javascript," + encodeURIComponent(body));
}

const cjs = loadCommonJS(counterSource);
const esm = await loadESM(counterSource);

console.log("Live bindings vs copied values");
console.log("step       commonjs  esm");
console.log("start      " + String(cjs.count).padEnd(10) + esm.count);
cjs.increment();
esm.increment();
console.log("after 1    " + String(cjs.count).padEnd(10) + esm.count);
cjs.increment();
esm.increment();
console.log("after 2    " + String(cjs.count).padEnd(10) + esm.count);
console.log("");

const utilsExports = ["formatRupees", "formatDate", "slugify", "parseCsv", "toTitleCase"];

const files = {
  "cart.mjs": `import { formatRupees } from "./utils";`,
  "orders.mjs": `import { formatDate, formatRupees } from "./utils";`,
  "legacy/report.cjs": `const utils = require("./utils");
const pick = process.env.FORMAT;
console.log(utils[pick](row));`,
  "legacy/plugins.cjs": `const name = "./" + process.env.PLUGIN;
const plugin = require(name);`,
};

function analyse(path, src) {
  const esmMatches = [...src.matchAll(/import\s*\{([^}]+)\}\s*from\s*["']\.\/utils["']/g)];
  if (esmMatches.length) {
    const names = esmMatches.flatMap((m) => m[1].split(",").map((s) => s.trim()));
    return { path, kind: "esm", used: names, sure: true };
  }
  if (/require\(\s*["']/.test(src)) {
    return { path, kind: "cjs", used: [], sure: false, reason: "computed property on require result" };
  }
  if (/require\(/.test(src)) {
    return { path, kind: "cjs", used: [], sure: false, reason: "require of a runtime string" };
  }
  return { path, kind: "none", used: [], sure: true };
}

console.log("Static analysis of imports");
const results = Object.entries(files).map(([p, s]) => analyse(p, s));
for (const r of results) {
  const detail = r.sure ? r.used.join(", ") : "unknown (" + r.reason + ")";
  console.log(r.path.padEnd(20) + r.kind.padEnd(6) + detail);
}
console.log("");

function keepList(list) {
  if (list.some((r) => !r.sure)) return utilsExports;
  return utilsExports.filter((name) => list.some((r) => r.used.includes(name)));
}

const esmOnly = results.filter((r) => r.kind === "esm");
const kept1 = keepList(esmOnly);
const kept2 = keepList(results);
console.log("Exports kept from utils (" + utilsExports.length + " in total)");
console.log("ESM files only    " + kept1.length + "  " + kept1.join(", "));
console.log("With CJS files    " + kept2.length + "  " + kept2.join(", "));
console.log("Dropped by ESM    " + utilsExports.filter((n) => !kept1.includes(n)).join(", "));
```

Save it as modules.mjs and run `node modules.mjs` in a terminal.

```plaintext
Live bindings vs copied values
step       commonjs  esm
start      0         0
after 1    0         1
after 2    0         2

Static analysis of imports
cart.mjs            esm   formatRupees
orders.mjs          esm   formatDate, formatRupees
legacy/report.cjs   cjs   unknown (computed property on require result)
legacy/plugins.cjs  cjs   unknown (require of a runtime string)

Exports kept from utils (5 in total)
ESM files only    2  formatRupees, formatDate
With CJS files    5  formatRupees, formatDate, slugify, parseCsv, toTitleCase
Dropped by ESM    slugify, parseCsv, toTitleCase
```

The CommonJS count stays at zero because it was copied once. Any single unclear require forces the bundler to keep all five exports.

---

## 10. Common Mistakes

These cost teams bundle size and hours of debugging.

- **Publishing only CommonJS.** Every consumer gets your whole library.
- **Mixing require and import in one file.** The result depends on the tool and breaks easily.
- **Building paths at runtime.** Computed requires hide the graph from the bundler.
- **Keeping state in a dual package.** Two copies drift apart without warning.

---

## 11. Interview Questions

Expect these when the talk turns to builds and bundle size.

| Question | Short Answer |
|---|---|
| Main difference between the two? | CommonJS is dynamic and runs first while ESM is static and links first. |
| Why does ESM help tree shaking? | Imports are known before running so unused exports can be dropped. |
| What is a live binding? | An import that always reads the current value of the export. |
| How does Node pick a format? | The mjs or cjs extension first and then the type field. |
| What is the dual package hazard? | Both builds load and each keeps its own state. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- CommonJS uses require and is synchronous and dynamic.
- ESM uses import and export with a static structure.
- ESM gives live bindings and CommonJS gives copied values.
- Static imports let bundlers tree shake and dynamic import splits chunks.
- Node reads the extension first and then the type field.
- Libraries should ship ESM with an exports map.

The next lesson **Module Resolution and Path Aliases** shows how an import path becomes a real file.
