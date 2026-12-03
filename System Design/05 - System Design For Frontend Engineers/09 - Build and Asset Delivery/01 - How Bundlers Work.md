# How Bundlers Work

*System Design For Frontend Engineers › Build and Asset Delivery*

Source: https://algorithmxlr8.io/frontend-system-design/how-bundlers-work

A modern frontend has hundreds of source files and thousands of npm modules. The browser should not fetch each one by itself. A bundler reads all of them and writes a few files the browser can load fast.

![A bundler reads from the entry and follows imports and transforms files and drops unused code and then writes chunks and a manifest](../images/how-bundlers-work/overview.png)

*Read the graph and transform it and write a few files.*

This lesson opens the Build and Asset Delivery module. It covers entry points and the module graph and loaders and chunks and the manifest. A team from Pollachi shows the fix in practice and a Node demo builds a tiny bundle.

---

## 1. Understanding Bundler Terms

These words appear in every bundler config and every build log.

- **Entry point:** The file where the bundler starts reading such as `src/main.js`.
- **Module graph:** Every file the entry reaches with an edge for each import.
- **Loader or plugin:** Code that turns a file like CSS or SVG into something the graph can hold.
- **Chunk:** A group of modules written out as one output file.
- **Runtime:** A small piece of code inside the bundle that loads and links the modules.
- **Manifest:** A JSON file that maps each entry and chunk to its final file name.

> 💡 **Think of It Like This**
> 
> Picture a tiffin service in Mumbai. Each home cooks its own dish in its own box. Nobody sends a delivery boy to every kitchen for every customer. Boxes get sorted by route and packed into a few crates for each train.
> 
> **The kitchens are your source files and the routes are the module graph. The crates are the chunks that reach the browser.**

---

## 2. Why Bundlers Exist

Browsers can load ES modules directly but shipping raw source has real costs.

| Problem without a bundler | What the bundler does |
|---|---|
| Hundreds of small requests for one page | Packs modules into a few chunks |
| Bare imports like `react` that browsers cannot find | Resolves them to files inside `node_modules` |
| TypeScript and JSX the browser cannot run | Runs a compiler step on each file |
| CSS and images imported from JavaScript | Loaders turn them into modules or files |
| Unused code in big libraries | Tree shaking leaves it out |

Each request has its own round trip and header cost. On a phone with a weak signal those trips add up fast.

---

## 3. Building the Module Graph

The bundler starts at the entry and follows every import it finds.

It parses each file into a syntax tree and reads the import statements. Each path is resolved to a real file on disk. That file is parsed next and the walk goes on until no new files appear.

![main.js imports cart.js and price.js and styles.css while cart.js imports price.js and math.js and the admin report file is never imported](../images/how-bundlers-work/graph.png)

*Only files reachable from the entry join the graph.*

The graph is the heart of every bundler. Ordering and tree shaking and code splitting all work on it. How a path like `./utils` becomes a real file is the job of module resolution in a later lesson.

---

## 4. Loaders and Plugins

JavaScript parsers only understand JavaScript so other files need a translator.

- **CSS:** Turned into a style tag at runtime in dev or pulled out into a CSS file in production.
- **Images and fonts:** Copied to the output folder and the import gives back the final URL.
- **TypeScript and JSX:** Compiled to plain JavaScript by tools like Babel or SWC.

Webpack calls these loaders. Rollup and esbuild and Vite call them plugins. The idea is the same.

---

## 5. From Graph to Output

Once the graph is complete the bundler decides what goes in each file.

![Entry points lead to parsing and resolving and loaders and a complete graph and then tree shaking and chunk splitting and finally the written bundles with runtime and manifest](../images/how-bundlers-work/pipeline.png)

*The full path from entry to output files.*

Each module is wrapped in a function so its variables stay inside it. A small runtime keeps a table of these functions and runs each one the first time it is required.

Tree shaking drops exports that nothing imports. Code splitting cuts the graph at dynamic `import()` calls so a route loads only when needed. Both were covered in **Code Splitting** and **Lazy Loading** and **Tree Shaking**.

> **Golden Rule**
> 
> Golden Rule: The bundler only knows what the graph shows it. Clean imports give it a clean graph and a small output.

---

## 6. The Manifest

Production file names carry a hash so the server needs a map to find them.

```json
{
  "src/main.js": { "file": "assets/main.4f9a1c.js", "imports": ["_vendor.b21e07.js"], "css": ["assets/main.9d3e42.css"] },
  "src/pages/Orders.jsx": { "file": "assets/Orders.c71a55.js", "isDynamicEntry": true }
}
```

Server rendered apps read this file to print the right script and preload tags. How the hash is made comes later in **Content Hashing**.

---

## 7. Common Bundler Tools

They all follow the same steps and differ in speed and focus.

| Tool | Known for |
|---|---|
| webpack | The most flexible and the widest plugin set |
| Rollup | Clean output for libraries and strong tree shaking |
| esbuild | Written in Go and very fast |
| Rspack | A Rust rewrite that keeps the webpack API |
| Vite | Native ES modules in dev and Rollup or Rolldown for production |

---

## 8. Dev Mode and Production Build

The same bundler behaves very differently in these two modes.

![Dev mode aims for fast restarts and serves from memory with hot reload while the production build aims for small files with hashes and minifying and splitting](../images/how-bundlers-work/devprod.png)

*Dev mode favours speed and production favours small files.*

Never judge bundle size from a dev build. Always measure the production output.

---

## 9. A Real Story: The Coconut Prices That Loaded Too Slowly

Pollachi in Tamil Nadu is one of the biggest coconut markets in the south. A small company there runs a web app where farmers check daily copra and tender coconut rates.

Founder Bhuvana Thangaraj heard that farmers gave up before the rates appeared. Developer Jeeva Subramaniam found 38 script tags loaded one by one in a fixed order.

> 💡 **Step by Step**
> 
> - Jeeva set one entry file and replaced the script tags with imports.
> - Vite built the graph and packed the app into one entry chunk.
> - The weekly report and the admin pages became lazy routes.
> - An old chart library was found unused and left out.
> - Lead Kowsalya Arunachalam made the server read the manifest for preload tags.

![Before the fix 38 script tags took about 9 seconds on 3G and broke after deploys and after it one entry chunk loaded in about 3 seconds with no order bugs](../images/how-bundlers-work/story.png)

*One graph replaced 38 hand ordered scripts.*

---

## 10. Build a Tiny Bundle in JavaScript

This demo parses imports and builds the graph and orders it and wraps each module. It needs Node.js 18 or newer and no packages.

```js
const sources = {
  "src/main.js": `import { renderCart } from "./cart.js";
import { formatPrice } from "./utils/price.js";
import "./styles.css";
renderCart([{ name: "Coconut oil", price: 240 }]);
console.log(formatPrice(240));`,
  "src/cart.js": `import { formatPrice } from "./utils/price.js";
import { sum } from "./utils/math.js";
export function renderCart(items) {
  return items.map((i) => i.name + " " + formatPrice(i.price)).join("\\n") + "\\nTotal " + sum(items.map((i) => i.price));
}`,
  "src/utils/price.js": `export function formatPrice(n) {
  return "Rs " + n.toFixed(2);
}`,
  "src/utils/math.js": `export function sum(list) {
  return list.reduce((a, b) => a + b, 0);
}`,
  "src/styles.css": `.cart { padding: 12px; }`,
  "src/admin/report.js": `import { sum } from "../utils/math.js";
export function report(rows) {
  return sum(rows);
}`,
};

const importRe = /^import\s+(?:[^"']*?\s+from\s+)?["']([^"']+)["'];?/gm;

function resolve(from, spec) {
  const parts = from.split("/").slice(0, -1);
  for (const piece of spec.split("/")) {
    if (piece === "..") parts.pop();
    else if (piece !== ".") parts.push(piece);
  }
  return parts.join("/");
}

function parseImports(file) {
  return [...sources[file].matchAll(importRe)].map((m) => resolve(file, m[1]));
}

function buildGraph(entry) {
  const graph = new Map();
  const queue = [entry];
  while (queue.length) {
    const file = queue.shift();
    if (graph.has(file)) continue;
    const deps = file.endsWith(".js") ? parseImports(file) : [];
    graph.set(file, deps);
    queue.push(...deps);
  }
  return graph;
}

function topoOrder(graph, entry) {
  const order = [];
  const seen = new Set();
  const visit = (file) => {
    if (seen.has(file)) return;
    seen.add(file);
    graph.get(file).forEach(visit);
    order.push(file);
  };
  visit(entry);
  return order;
}

function transform(file) {
  if (file.endsWith(".css")) {
    return `const s = document.createElement("style"); s.textContent = ${JSON.stringify(sources[file])}; document.head.appendChild(s);`;
  }
  return sources[file]
    .replace(importRe, (line, spec) => {
      const target = resolve(file, spec);
      const names = line.match(/\{([^}]*)\}/);
      return names ? `const {${names[1]}} = require("${target}");` : `require("${target}");`;
    })
    .replace(/export function (\w+)/g, "exports.$1 = function $1");
}

const entry = "src/main.js";
const graph = buildGraph(entry);
const order = topoOrder(graph, entry);

console.log("Module graph from " + entry);
for (const [file, deps] of graph) {
  console.log("  " + file.padEnd(20) + " -> " + (deps.length ? deps.join(", ") : "nothing"));
}

console.log("\nBuild order");
order.forEach((file, i) => console.log("  " + (i + 1) + ". " + file));

const unused = Object.keys(sources).filter((f) => !graph.has(f));
console.log("\nLeft out of the bundle");
unused.forEach((file) => console.log("  " + file + " is never imported"));

const runtime = `const modules = {}; const cache = {};
function require(id) { if (cache[id]) return cache[id].exports; const module = { exports: {} }; cache[id] = module; modules[id](module, module.exports, require); return module.exports; }`;
const wrapped = order.map((file) => `modules["${file}"] = function (module, exports, require) {\n${transform(file)}\n};`);
const bundle = [runtime, ...wrapped, `require("${entry}");`].join("\n");

const sourceBytes = order.reduce((n, f) => n + Buffer.byteLength(sources[f]), 0);
const allBytes = Object.values(sources).reduce((n, s) => n + Buffer.byteLength(s), 0);
console.log("\nOutput");
console.log("  files in project   " + Object.keys(sources).length);
console.log("  modules in bundle  " + order.length);
console.log("  source bytes used  " + sourceBytes + " of " + allBytes);
console.log("  runtime bytes      " + Buffer.byteLength(runtime));
console.log("  bundle bytes       " + Buffer.byteLength(bundle));
console.log("  requests needed    1 instead of " + order.length);
```

Save it as bundle.mjs and run `node bundle.mjs` in a terminal.

```plaintext
Module graph from src/main.js
  src/main.js          -> src/cart.js, src/utils/price.js, src/styles.css
  src/cart.js          -> src/utils/price.js, src/utils/math.js
  src/utils/price.js   -> nothing
  src/styles.css       -> nothing
  src/utils/math.js    -> nothing

Build order
  1. src/utils/price.js
  2. src/utils/math.js
  3. src/cart.js
  4. src/styles.css
  5. src/main.js

Left out of the bundle
  src/admin/report.js is never imported

Output
  files in project   6
  modules in bundle  5
  source bytes used  597 of 689
  runtime bytes      224
  bundle bytes       1356
  requests needed    1 instead of 5
```

Dependencies come before the files that import them. The admin report never joins the graph so its bytes stay out.

---

## 11. Common Mistakes

These show up in most young frontend codebases.

- **Barrel files that import everything.** One index file pulls the whole folder into the graph.
- **Measuring the dev build.** Dev output is large on purpose.
- **Hardcoding output file names.** Hashed names change on every build so read the manifest.
- **Importing a whole library.** Import only the function you use.

---

## 12. Interview Questions

Expect these when the interviewer asks how your code reaches the browser.

| Question | Short Answer |
|---|---|
| Why use a bundler at all? | Fewer requests and resolved npm imports and browser ready syntax. |
| What is the module graph? | Every file reachable from the entry with edges for imports. |
| What does a loader do? | Turns a non JS file like CSS into something the graph can hold. |
| What is the runtime? | Small code that registers modules and runs them on first require. |
| Why is there a manifest? | It maps entries to hashed file names for script tags. |

---

## 13. Quick Revision

Here is the lesson in a few lines.

- Bundlers turn many source files into a few browser ready files.
- They start at entry points and follow imports into a graph.
- Loaders and plugins bring CSS and images and TypeScript into the graph.
- Chunks hold modules and a small runtime links them.
- The manifest maps entries to hashed output names.
- Dev mode favours speed and production favours size.

The next lesson **ES Modules vs CommonJS** compares the two import styles a bundler has to read.
