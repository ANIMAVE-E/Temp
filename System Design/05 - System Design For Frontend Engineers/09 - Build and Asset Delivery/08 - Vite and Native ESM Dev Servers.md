# Vite and Native ESM Dev Servers

*System Design For Frontend Engineers › Build and Asset Delivery*

Source: https://algorithmxlr8.io/frontend-system-design/vite-and-native-esm-dev-servers

Earlier lessons showed how a bundler walks the module graph. On an app with two thousand modules a bundle based dev server can take a minute to start and seconds after every save. Native ESM dev servers like Vite skip most of that work while you code.

![A bundle first server builds everything at start while a native ESM server serves each module on request](../images/vite-and-native-esm-dev-servers/overview.png)

*Two ways to run a dev server for the same app.*

This lesson covers on demand serving and dependency pre bundling. It explains hot module replacement and the gap between dev and production. It ends with config basics and a small model of a large app.

---

## 1. Understanding Dev Server Terms

These words appear in Vite docs and in its terminal logs.

- **Dev server:** A local server that serves your source code while you edit it.
- **Native ESM:** The browser loading `import` statements itself with no bundle in between.
- **Cold start:** Time from the dev command to the first page on screen.
- **Pre bundling:** Packing each npm dependency into one ESM file before serving it.
- **HMR:** Hot module replacement. Swapping a changed module in the running page with no reload.
- **HMR boundary:** The closest module that can accept a new version of itself or its imports.

> 💡 **Think of It Like This**
> 
> Picture two chaat stalls before the evening rush. The first prepares every plate on the menu before serving anyone.
> 
> The second keeps puri and chutneys ready in jars and assembles each plate on order. If one chutney changes only that bowl is refilled.
> 
> **The jars are pre bundled dependencies. Plates made on order are modules transformed on request. Refilling one bowl is HMR.**

---

## 2. Why Bundle First Servers Got Slow

Webpack dev server and older tools bundle the full app before they serve the first page.

Start means transforming every module and linking them into chunks. A save means rebuilding a chunk and often relinking much of the graph. Caches help but the work still grows with the app.

---

## 3. The Native ESM Idea

Every modern browser can load ES modules directly so the server can hand over files one by one.

![The browser asks for main.jsx and follows its imports while the server transforms only requested files](../images/vite-and-native-esm-dev-servers/ondemand.png)

*The browser drives the work by following imports.*

Vite rewrites bare imports like `react` into real URLs. It transforms JSX and TypeScript only when the browser asks for a file. Code behind a lazy route waits until you open that route. Start time now depends on the current page and not on the whole app.

---

## 4. Dependency Pre Bundling

Npm packages are the weak spot of serving modules one by one.

![Many small dependency files and CommonJS packages are pre bundled once and cached](../images/vite-and-native-esm-dev-servers/prebundle.png)

*Dependencies are packed once and then cached.*

A package like `lodash-es` ships hundreds of small files and would fire hundreds of requests. Some packages still ship CommonJS that browsers cannot import. On first start Vite scans your imports and packs each package into a single module. Vite 7 used esbuild for this and Vite 8 uses Rolldown. The cache is rebuilt only when your lockfile or config changes.

---

## 5. Hot Module Replacement

HMR shows an edit in place while form input and open modals stay.

![After a save the server walks up to an accepting module and sends an update or reloads the page](../images/vite-and-native-esm-dev-servers/hmr.png)

*The server finds a boundary and the browser swaps that module.*

```js
if (import.meta.hot) {
  import.meta.hot.accept((next) => {
    renderList(next.items);
  });
}
```

The React plugin adds this to component files for you. The browser holds an open WebSocket to the dev server. On a save the server finds the nearest boundary and sends one small message. The browser imports the new version with a timestamp query. With no boundary the page reloads.

> **Golden Rule**
> 
> Golden Rule: A file that exports components and also plain values often breaks the HMR boundary. Keep component files exporting only components.

---

## 6. The Dev and Build Gap

Dev serves unbundled modules but production ships optimised chunks.

| Area | What can differ |
|---|---|
| CommonJS interop | A default import works in dev and is undefined in build |
| CSS order | Styles load per module in dev and merged in build |
| Tree shaking | Code with side effects is dropped only in build |
| Env values | A missing variable shows up only in the build |

Vite 8 narrows this gap because Rolldown handles both pre bundling and the build. Still run `vite build` and then `vite preview` before you ship and test the real output.

---

## 7. Many Requests on Very Large Apps

On demand serving has its own cost on huge apps.

A page with a thousand source modules means a thousand requests. Vite answers source files with ETags so a reload gets cheap 304 replies. Pre bundled packages carry a version hash and a long cache header. Files listed in `server.warmup` are transformed before the browser asks.

---

## 8. Other Tools in This Space

Vite is the most common choice but not the only one.

- **Turbopack:** Rust bundler inside Next.js with fine grained caching.
- **Rspack:** Rust port of the webpack API for easy migration.
- **Farm:** Rust tool that uses partial bundling in dev.

---

## 9. Config Basics

Most projects need a short `vite.config.js` with a plugin and a proxy.

```js
import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173,
    proxy: {
      "/api": { target: "http://localhost:8080", changeOrigin: true },
    },
  },
});
```

Plugins follow the Rollup plugin API. The proxy forwards `/api` calls to your backend so the browser sees one origin and CORS never comes up.

---

## 10. A Real Story: The Loom Order App That Started After Tea

Ichalkaranji in Maharashtra is a powerloom town. A local startup runs a web app where loom owners order yarn.

Founder Rajashree Awade saw her team start the dev server and leave for tea. Developer Digvijay Mhetre timed it at 85 seconds with webpack.

> 💡 **Step by Step**
> 
> - Digvijay moved the app to Vite and kept the same React code.
> - Cold start fell to about 4 seconds once the dependency cache existed.
> - Edits showed in under a second and half filled forms kept their values.
> - A chart worked in dev but broke in the build through a CommonJS default import.
> - Lead Vrushali Chougule added a build and preview check to every pull request.

![Cold start fell from 85 seconds to 4 and edits dropped to under a second](../images/vite-and-native-esm-dev-servers/story.png)

*Faster dev plus a preview check before every merge.*

---

## 11. Modelling Both Servers in JavaScript

This script models an app of 2000 modules across 20 pages. It times both servers and then walks one hot edit. It needs Node.js 18 or newer and no packages.

```js
const TOTAL = 2000;
const SHARED = 100;
const PAGES = 20;
const PER_PAGE = (TOTAL - SHARED) / PAGES;
const LINK_MS = 0.6;
const PREBUNDLE_MS = 900;

const modules = [];
for (let id = 0; id < TOTAL; id++) {
  modules.push({ id, name: `m${id}`, imports: [], accepts: false, transformMs: 2 + ((id * 7) % 5) });
}

for (let s = 0; s < SHARED; s++) {
  if (s * 2 + 1 < SHARED) modules[s].imports.push(s * 2 + 1);
  if (s * 2 + 2 < SHARED) modules[s].imports.push(s * 2 + 2);
}

for (let p = 0; p < PAGES; p++) {
  const start = SHARED + p * PER_PAGE;
  for (let i = 0; i < PER_PAGE; i++) {
    const id = start + i;
    const a = start + i * 2 + 1;
    const b = start + i * 2 + 2;
    if (a < start + PER_PAGE) modules[id].imports.push(a);
    if (b < start + PER_PAGE) modules[id].imports.push(b);
    if (i % 10 === 0) modules[id].imports.push((id * 3) % SHARED);
  }
}

const pageEntry = (p) => SHARED + p * PER_PAGE;

modules[pageEntry(0)].name = "HomePage.jsx";
modules[pageEntry(0) + 1].name = "ProductList.jsx";
modules[pageEntry(0) + 1].accepts = true;
modules[pageEntry(0) + 3].name = "ProductCard.jsx";
modules[pageEntry(0) + 7].name = "PriceTag.jsx";

function reachable(entry) {
  const seen = new Set();
  const stack = [entry];
  while (stack.length) {
    const id = stack.pop();
    if (seen.has(id)) continue;
    seen.add(id);
    for (const next of modules[id].imports) stack.push(next);
  }
  return seen;
}

const importers = new Map();
for (const m of modules) {
  for (const dep of m.imports) {
    if (!importers.has(dep)) importers.set(dep, []);
    importers.get(dep).push(m.id);
  }
}

const sum = (ids) => [...ids].reduce((t, id) => t + modules[id].transformMs, 0);
const ms = (n) => `${n.toFixed(0)} ms`.padStart(9);

const all = modules.map((m) => m.id);
const bundleCold = sum(all) + TOTAL * LINK_MS;
const bundleUpdate = modules[pageEntry(0) + 7].transformMs + TOTAL * LINK_MS;

const homeGraph = reachable(pageEntry(0));
const esmCold = PREBUNDLE_MS + sum(homeGraph);
const esmUpdate = modules[pageEntry(0) + 7].transformMs;

console.log(`App size: ${TOTAL} modules across ${PAGES} pages`);
console.log(`Home page imports: ${homeGraph.size} modules`);
console.log("");
console.log(`${"Server".padEnd(22)}${"Cold start".padStart(12)}${"One edit".padStart(11)}`);
console.log(`${"Bundle first".padEnd(22)}${ms(bundleCold).padStart(12)}${ms(bundleUpdate).padStart(11)}`);
console.log(`${"On demand ESM".padEnd(22)}${ms(esmCold).padStart(12)}${ms(esmUpdate).padStart(11)}`);
console.log("");
console.log(`Cold start is ${(bundleCold / esmCold).toFixed(1)}x faster on demand`);
console.log(`Modules never transformed for Home: ${TOTAL - homeGraph.size}`);
console.log("");

function hmr(changed) {
  const path = [modules[changed].name];
  let current = changed;
  while (!modules[current].accepts) {
    const parents = importers.get(current) || [];
    if (parents.length === 0) return { path, boundary: null };
    current = parents[0];
    path.push(modules[current].name);
  }
  return { path, boundary: modules[current].name };
}

const edit = hmr(pageEntry(0) + 7);
console.log("HMR after editing PriceTag.jsx:");
console.log(`  walk up: ${edit.path.join(" -> ")}`);
console.log(`  boundary: ${edit.boundary}`);
console.log(`  socket message: {"type":"update","path":"/src/${edit.boundary}"}`);
console.log(`  modules re-run in browser: ${edit.path.length}`);
console.log(`  page reload: ${edit.boundary ? "no" : "yes"}`);
```

Save it as devserver.mjs and run `node devserver.mjs` in a terminal.

```plaintext
App size: 2000 modules across 20 pages
Home page imports: 195 modules

Server                  Cold start   One edit
Bundle first               9200 ms    1206 ms
On demand ESM              1680 ms       6 ms

Cold start is 5.5x faster on demand
Modules never transformed for Home: 1805

HMR after editing PriceTag.jsx:
  walk up: PriceTag.jsx -> ProductCard.jsx -> ProductList.jsx
  boundary: ProductList.jsx
  socket message: {"type":"update","path":"/src/ProductList.jsx"}
  modules re-run in browser: 3
  page reload: no
```

The home page reaches only 195 modules so the other 1805 are never touched. One edit costs the bundle first server a full relink but costs the other one file. The HMR walk stops at ProductList and the page never reloads.

---

## 12. Common Mistakes

These show up often in teams that move to Vite.

- **Testing only in dev.** Bugs from the build reach users.
- **Mixing component and value exports.** HMR falls back to full reloads.
- **Deleting the dot vite folder on every run.** Cold starts get slow again.
- **Calling the backend origin directly.** CORS errors appear when a proxy would avoid them.

---

## 13. Interview Questions

Expect these when an interviewer asks about build tooling.

| Question | Short Answer |
|---|---|
| Why is Vite fast to start? | It serves modules on request and transforms only what the page imports. |
| Why pre bundle dependencies? | To cut request count and turn CommonJS into ESM. |
| How does HMR find what to swap? | It walks up importers to the nearest accepting boundary. |
| Why can dev and build differ? | Dev is unbundled and build is bundled and tree shaken. |
| How do you call an API in dev? | Use the server proxy so the page sees one origin. |
| Name tools similar to Vite. | Turbopack and Rspack and Farm. |

---

## 14. Quick Revision

Here is the lesson in a few lines.

- Bundle first servers build the whole graph so start time grows with the app.
- Native ESM servers transform each module only when the browser asks.
- Pre bundling packs each package into one cached file.
- HMR sends a WebSocket message and swaps the module at the nearest boundary.
- Always run a production build and preview before you ship.

The next lesson **Asset Pipelines for CSS and Images** shows how styles and images are processed for production.
