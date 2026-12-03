# Code Splitting, Lazy Loading and Tree Shaking

*System Design For Frontend Engineers › Performance*

Source: https://algorithmxlr8.io/frontend-system-design/code-splitting-lazy-loading-and-tree-shaking

The last lesson trimmed the bundle but it is still one file. A visitor who only wants the home page also downloads the search filters and the listing gallery and the ad editor before anything works. Three tools fix this and each solves a different problem. **Code splitting** decides where the cuts go. **Lazy loading** decides when each piece loads. **Tree shaking** removes code that nothing imports.

![Splitting with a dynamic import and lazy loading with React.lazy and tree shaking with static imports take a 314 KB bundle to 88 KB on the first visit](../images/code-splitting-lazy-loading-and-tree-shaking/overview.png)

*Three tools for three different problems.*

You will see what a dynamic import emits and where to cut. Then come `React.lazy` and failed chunks after a deploy and the rules tree shaking needs. A classifieds site in Gorakhpur and a Node demo tie it together.

---

## 1. Understanding Code Splitting, Lazy Loading and Tree Shaking

These words come up whenever a team cuts a bundle apart.

- **Chunk:** One JavaScript file the bundler writes.
- **Split point:** A place where the bundler may cut. A dynamic `import()` is the usual one.
- **Entry chunk:** The chunk the HTML loads first to start the app.
- **Lazy loading:** Fetching a chunk only when a route or a tap needs it.
- **Side effect:** Work a file does just by being imported such as adding CSS.
- **Barrel file:** An `index.js` that re exports a whole folder.

> 💡 **Think of It Like This**
> 
> Think about a plumber who works out of a hardware shop. He does not tie the whole shop to his scooter to fix one leaking tap. He reads the job slip and packs one bag for that job.
> 
> The heavy drain machine stays behind. If the drain turns out to be blocked his helper brings it and the family waits twenty minutes. So the spanner for the tap always rides in the bag. Before leaving he also takes out any part the slip never mentions.
> 
> **The shop is your code and carrying all of it is one bundle. A bag per job slip is a route chunk. The drain machine is a chunk loaded on demand and the helper's trip is the network wait. Removing parts the slip never names is tree shaking.**

---

## 2. Code Splitting: Choosing the Cuts

A static import puts both files in one chunk. A dynamic `import()` returns a promise and tells the bundler the code can wait.

```js
async function openEditor(target) {
  const { DescriptionEditor } = await import("./DescriptionEditor.js");
  DescriptionEditor.mount(target);
}
```

webpack and Rollup and Vite all turn that call into two things.

![The bundler treats the dynamic import as a split point. The editor gets its own hashed file and the post chunk keeps a small loader that fetches it on a tap](../images/code-splitting-lazy-loading-and-tree-shaking/emits.png)

*One import call becomes a new file plus a small loader.*

The hash in a name like `DescriptionEditor.8f3a1c.js` changes only when the editor changes so browsers can cache it for months.

Cut at routes first because people use one screen at a time. Then cut heavy widgets that only some visitors open such as a chart or a rich text editor or a map or a date picker inside a modal.

| Split Point | Good or Bad | Why |
|---|---|---|
| Each route | Good | One screen at a time |
| An editor or map or chart | Good | Heavy and often never opened |
| A modal behind a button | Good | Not needed before the tap |
| The landing page hero | Bad | A cut adds a trip before LCP |
| A 2 KB button | Bad | The request costs more than it saves |
| Code every route uses | Bad | It loads anyway so share it |

---

## 3. Vendor Chunks and How Many to Make

Every chunk name carries a hash of its content so a deploy renames only the chunks that changed.

Libraries change less often than your code. Give React and the router a **vendor chunk** of their own and a typo fix on the search page leaves it cached. One huge vendor chunk with every package fails twice. One small upgrade renames the whole file so returning visitors download all of it again. It also drags the map library into every first visit.

**Shared chunks** hold app code that several routes import such as the design system. Bundlers create them on their own. More chunks is not always better.

- **Requests still cost.** HTTP/2 shares one connection yet each file still adds headers and a cache lookup.
- **Small files compress badly.** Gzip and Brotli win by finding repeats and a 2 KB chunk has few.
- **A sensible shape.** One framework chunk and a shared chunk and one per route plus a few heavy widgets. By default webpack skips shared chunks under about 20 KB.

In Vite the Rollup option `manualChunks` names chunks. Here React and the router share one file and the map library gets another.

```js
import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

export default defineConfig({
  plugins: [react()],
  build: {
    rollupOptions: {
      output: {
        manualChunks(id) {
          if (/node_modules\/(react|react-dom|react-router|react-router-dom|scheduler)\//.test(id)) return "framework";
          if (id.includes("node_modules/leaflet/")) return "map";
        },
      },
    },
  },
});
```

Newer Vite releases built on Rolldown have a similar option so check your version. webpack uses `splitChunks` where a cache group names the framework chunk. `runtimeChunk` keeps the loader's list of file names in its own small file so a change in one route chunk does not also rename the entry chunk.

```js
module.exports = {
  output: {
    filename: "[name].[contenthash].js",
    chunkFilename: "[name].[contenthash].js",
  },
  optimization: {
    runtimeChunk: "single",
    splitChunks: {
      chunks: "all",
      cacheGroups: {
        framework: {
          test: /[\\/]node_modules[\\/](react|react-dom|react-router|react-router-dom|scheduler)[\\/]/,
          name: "framework",
          priority: 40,
        },
      },
    },
  },
};
```

---

## 4. Lazy Loading in React

`React.lazy` turns a dynamic import into a component and `Suspense` shows a fallback while the chunk downloads.

```js
import { lazy, Suspense } from "react";
import { Route, Routes } from "react-router-dom";
import Home from "./pages/Home";

const Search = lazy(() => import("./pages/Search"));
const Listing = lazy(() => import("./pages/Listing"));
const PostAd = lazy(() => import("./pages/PostAd"));

export default function App() {
  return (
    <Suspense fallback={<RouteFallback />}>
      <Routes>
        <Route path="/" element={<Home />} />
        <Route path="/search" element={<Search />} />
        <Route path="/item/:id" element={<Listing />} />
        <Route path="/post" element={<PostAd />} />
      </Routes>
    </Suspense>
  );
}
```

Home stays a normal import because most visits start there and it holds the LCP element.

- **On Route Change**: The chunk loads when the screen opens. Use it for pages.
- **On Interaction**: The chunk loads on a tap. Use it for editors and maps and dialogs many visitors skip.

On the post an ad form the editor loads only after the seller presses a button.

```js
const DescriptionEditor = lazy(() => import("./DescriptionEditor"));

function DescriptionField({ value, onChange }) {
  const [editing, setEditing] = useState(false);
  if (!editing) return <button onClick={() => setEditing(true)}>Write a description</button>;
  return (
    <Suspense fallback={<textarea value={value} readOnly rows={6} />}>
      <DescriptionEditor value={value} onChange={onChange} />
    </Suspense>
  );
}
```

The fallback is a text box of the same height so nothing jumps. `React.lazy` expects a default export so map a named one yourself.

```js
const MapView = lazy(() => import("./MapView").then((m) => ({ default: m.MapView })));
```

A chunk that arrives in 80 ms should not flash a spinner. Wrap navigation in `startTransition` and React keeps the current page until the chunk is ready. Many routers do this already. Or let the spinner appear only after 300 ms.

```css
.route-spinner {
  opacity: 0;
  animation: appear 0s linear 300ms forwards;
}

@keyframes appear {
  to { opacity: 1; }
}
```

Never lazy load the hero. Its chunk cannot even start until the main chunk has run and React has reached the boundary.

![A normal hero paints right after the main chunk runs. A lazy hero waits for its own chunk and paints one round trip later](../images/code-splitting-lazy-loading-and-tree-shaking/lazy-hero.png)

*A lazy hero puts one more trip in front of LCP.*

**Route and Data Prefetching** covered fetching chunks on hover or in view. The next lesson shows how `modulepreload` starts a chunk download early.

> **Golden Rule**
> 
> Split by route first and load heavy widgets on interaction. Never lazy load what paints above the fold.

---

## 5. When a Chunk Fails to Load

A tab opened before a deploy still runs the old loader with old file names.

The seller taps Post an ad and the loader asks for `post.a1b2.js`. The deploy removed it so the server answers 404 and the import rejects. Vite apps in Chrome report *Failed to fetch dynamically imported module* and webpack throws `ChunkLoadError`.

![An old tab asks for a deleted chunk and the import fails. A tab that has not reloaded yet reloads for the new HTML. Otherwise an error boundary shows a Reload button](../images/code-splitting-lazy-loading-and-tree-shaking/stale-chunk.png)

*Reload once and then show a clear message.*

1. **Keep old chunks.** Upload new files next to the old ones and delete them after a week or two.
2. **Reload once.** A flag in `sessionStorage` stops a reload loop.
3. **Catch the rest.** An error boundary shows a Reload button instead of a blank screen.

```js
function lazyWithReload(load, key) {
  return lazy(async () => {
    try {
      const mod = await load();
      sessionStorage.removeItem(key);
      return mod;
    } catch (error) {
      if (sessionStorage.getItem(key)) throw error;
      sessionStorage.setItem(key, "1");
      window.location.reload();
      return new Promise(() => {});
    }
  });
}

class ChunkBoundary extends Component {
  state = { failed: false };

  static getDerivedStateFromError() {
    return { failed: true };
  }

  render() {
    if (!this.state.failed) return this.props.children;
    return (
      <div role="alert">
        <p>A new version of the site is out.</p>
        <button onClick={() => window.location.reload()}>Reload</button>
      </div>
    );
  }
}

const PostAd = lazyWithReload(() => import("./pages/PostAd"), "reload-post");
```

Vite also fires `vite:preloadError` on `window` when a dynamic import fails.

---

## 6. Tree Shaking: Removing Code Nobody Imports

Splitting moves code around and tree shaking deletes it. The bundler follows every import from the entry and leaves out exports nobody imports.

It needs static ES module syntax. An `import` or `export` line sits at the top level and names what it uses so the bundler can read it without running anything. A CommonJS `require()` can sit inside a condition and `module.exports` can change later so the bundler keeps everything.

**How Bundlers Work** covers the module graph. **ES Modules vs CommonJS** compares the two formats in depth.

Some files work just by being imported such as CSS or a polyfill. The `sideEffects` field in `package.json` tells the bundler which files must stay even when nobody uses their exports.

```json
{
  "name": "@ads/ui",
  "sideEffects": ["*.css", "./src/polyfills.js"]
}
```

A value of `false` says every file is safe to drop. A design system set it while its components ran `import "./Button.css"`. Its webpack build dropped those imports and shipped unstyled buttons.

A barrel file gathers a folder behind one path.

```js
export * from "./Button";
export * from "./Card";
export * from "./PriceTag";
export * from "./Avatar";
export * from "./DataTable";
export * from "./SalesChart";
```

Importing four names makes the bundler open every file listed. Any file that might have side effects or comes from CommonJS stays. In the story below `SalesChart` loaded a chart library that registers itself on load so home shipped 48 KB of chart code.

![Home imports four names from a barrel of ten files. With CommonJS or load time code all ten stay at 68 KB. With ES modules and a correct sideEffects list only four stay](../images/code-splitting-lazy-loading-and-tree-shaking/barrel.png)

*A barrel can turn four names into ten files.*

Import from the file itself or keep heavy modules out of shared barrels. `import { debounce } from "lodash"` brings the whole CommonJS library while `lodash-es` keeps only what you import.

Then check that it worked. Search the build for a string only the dropped module contains. Read the treemap from the last lesson or the gzip sizes in the Vite build log.

```bash
npm run build
grep -l "Sales by month" dist/assets/*.js
```

> **Golden Rule**
> 
> Tree shaking removes only what it can prove is unused. Static imports and an honest `sideEffects` field give it that proof.

---

## 7. A Real Story: The Classifieds Site That Sent Its Editor to Everyone

Gorakhpur in eastern Uttar Pradesh is a railway town with one of the longest platforms in the world. A startup there runs a classifieds site where people from Gorakhpur and Basti and Deoria sell used phones and bikes and furniture. Most browse on budget phones over 4G.

The site shipped one 314 KB bundle. Founder Utkarsh Srivastava saw visitors from WhatsApp links leave before home responded. Frontend lead Shivangi Ojha found the ad editor and the map and a dashboard chart in the first download.

> 💡 **Step by Step**
> 
> - Developer Priyanshu Maurya made each route lazy and kept Home a normal import. Home fell to 194 KB.
> - Home used the map for a choose your area sheet. Loading it and the editor on a tap took home to 152 KB.
> - The `ui` barrel re exported `SalesChart`. Moving dashboard parts out and adding a `sideEffects` list took home to 88 KB.
> - A trial with one chunk per component made 61 chunks and was slower on real phones.
> - Lazy loading the search bar at the top of home made lab LCP 400 ms worse. Priyanshu reverted it.
> - The first deploy left open tabs asking for deleted chunks. Old files now stay ten days behind the reload guard and an error boundary.

![The bundle became framework and shell and route chunks. The map and editor load on a tap and dashboard code was dropped. Home loads 88 KB in 2 requests](../images/code-splitting-lazy-loading-and-tree-shaking/story.png)

*Where the cuts went.*

Field LCP at p75 on phones fell from 4.3 s to 2.6 s within a month.

---

## 8. Compare Three Strategies in JavaScript

This demo models the site with fixed compressed sizes and four routes. It groups modules into chunks like a bundler and counts each visit. It needs Node.js 18 or newer and no packages.

```js
const KB_PER_SECOND = 200;
const ROUND_TRIP_MS = 150;
const MIN_SHARED_KB = 8;
const ALL = ["home", "search", "listing", "post"];

const BARREL = [
  { name: "Button", kb: 1.2, routes: ALL },
  { name: "Card", kb: 1.6, routes: ["home", "search"] },
  { name: "PriceTag", kb: 0.6, routes: ["home", "search", "listing"] },
  { name: "Avatar", kb: 0.8, routes: ["home", "listing"] },
  { name: "Badge", kb: 0.5, routes: ["search", "listing"] },
  { name: "Tabs", kb: 1.9, routes: ["search", "post"] },
  { name: "Modal", kb: 2.4, routes: ["listing", "post"] },
  { name: "Toast", kb: 1.5, routes: ["post"] },
  { name: "DataTable", kb: 9.5, routes: [] },
  { name: "SalesChart and its chart library", kb: 48.0, routes: [] },
];

const APP = [
  { name: "react and react-dom", kb: 44, routes: ALL, vendor: true },
  { name: "router", kb: 10, routes: ALL, vendor: true },
  { name: "app shell and header", kb: 14, routes: ALL },
  { name: "api client", kb: 5, routes: ALL },
  { name: "home page", kb: 11, routes: ["home"] },
  { name: "search page", kb: 16, routes: ["search"] },
  { name: "listing page", kb: 13, routes: ["listing"] },
  { name: "post an ad form", kb: 12, routes: ["post"] },
  { name: "photo cropper", kb: 17, routes: ["post"] },
  { name: "map", kb: 42, routes: ALL, onTap: true },
  { name: "rich text editor", kb: 62, routes: ["post"], onTap: true },
];

const round1 = (n) => Math.round(n * 10) / 10;
const kb = (n) => round1(n).toFixed(1);
const pad = (s, w) => String(s).padEnd(w);
const lpad = (s, w) => String(s).padStart(w);
const seconds = (n) => ((ROUND_TRIP_MS + (n / KB_PER_SECOND) * 1000) / 1000).toFixed(2);

const wholeBarrel = { name: "src/ui barrel", kb: round1(BARREL.reduce((t, m) => t + m.kb, 0)), routes: ALL };
const shakenBarrel = BARREL.filter((m) => m.routes.length > 0);

function chunkKey(mod, plan) {
  if (plan.single) return "app";
  if (mod.vendor) return "framework";
  if (plan.lazy && mod.onTap) return mod.name;
  if (mod.routes.includes("home")) return "index";
  return mod.routes.join("+");
}

function buildChunks(mods, plan) {
  const chunks = new Map();
  for (const mod of mods) {
    const key = chunkKey(mod, plan);
    if (!chunks.has(key)) chunks.set(key, { key, kb: 0, routes: new Set(), lazy: Boolean(plan.lazy && mod.onTap), mods: [] });
    const c = chunks.get(key);
    c.kb = round1(c.kb + mod.kb);
    c.mods.push(mod.name);
    mod.routes.forEach((r) => c.routes.add(r));
  }
  const copied = [];
  for (const c of [...chunks.values()]) {
    if (!c.key.includes("+") || c.kb >= MIN_SHARED_KB) continue;
    chunks.delete(c.key);
    copied.push(...c.mods);
    for (const r of c.routes) {
      const home = chunks.get(r);
      home.kb = round1(home.kb + c.kb);
      home.mods.push(...c.mods);
    }
  }
  return { chunks: [...chunks.values()], copied };
}

function visit(chunks, cache, route) {
  const fresh = chunks.filter((c) => !c.lazy && c.routes.has(route) && !cache.has(c.key));
  fresh.forEach((c) => cache.add(c.key));
  return { kb: round1(fresh.reduce((t, c) => t + c.kb, 0)), requests: fresh.length };
}

function journey(chunks, routes) {
  const cache = new Set();
  let total = 0;
  let requests = 0;
  let first = null;
  for (const route of routes) {
    const step = visit(chunks, cache, route);
    total = round1(total + step.kb);
    requests += step.requests;
    if (!first) first = step;
  }
  return { kb: total, requests, first };
}

const PLANS = [
  { label: "1. One bundle", single: true },
  { label: "2. Route splitting" },
  { label: "3. Routes plus lazy editor and map", lazy: true },
];

const appMods = [...APP, wholeBarrel];
const total = round1(appMods.reduce((t, m) => t + m.kb, 0));
console.log(`Classified ads app with 4 routes and ${kb(total)} KB of compressed script`);
console.log(`Rough guide: 4G at ${KB_PER_SECOND} KB per second and ${ROUND_TRIP_MS} ms for each wave of requests`);
console.log("Script only. HTML and images are left out");
console.log("");
console.log(`${pad("Strategy", 36)}${pad("Home first visit", 25)}${pad("Home then search", 19)}Home then post`);
console.log(`${pad("", 36)}${pad("KB      req  time", 25)}${pad("KB      req", 19)}KB      req`);

const results = PLANS.map((plan) => {
  const { chunks } = buildChunks(appMods, plan);
  const home = journey(chunks, ["home"]);
  const search = journey(chunks, ["home", "search"]);
  const post = journey(chunks, ["home", "post"]);
  const time = `${seconds(home.kb)} s`;
  console.log(
    `${pad(plan.label, 36)}${pad(kb(home.kb), 8)}${pad(home.requests, 5)}${pad(time, 12)}${pad(kb(search.kb), 8)}${pad(search.requests, 11)}${pad(kb(post.kb), 8)}${post.requests}`,
  );
  return { plan, chunks };
});

const editor = results[2].chunks.find((c) => c.key === "rich text editor");
console.log("");
console.log(`In strategy 3 tapping Write a description adds ${kb(editor.kb)} KB in 1 request and takes about ${seconds(editor.kb)} s`);

console.log("");
console.log("Tree shaking the barrel import in home.jsx");
console.log('  import { Button, Card, PriceTag, Avatar } from "./ui";');
const homeNames = BARREL.filter((m) => m.routes.includes("home"));
const dropped = BARREL.filter((m) => m.routes.length === 0);
const sumKb = (list) => kb(list.reduce((t, m) => t + m.kb, 0));
console.log(`  ${pad("barrel kept whole", 26)}${lpad(sumKb(BARREL), 5)} KB  ${BARREL.length} modules`);
console.log(`  ${pad("names home imports", 26)}${lpad(sumKb(homeNames), 5)} KB  ${homeNames.length} modules`);
console.log(`  ${pad("names any route imports", 26)}${lpad(sumKb(shakenBarrel), 5)} KB  ${shakenBarrel.length} modules`);
console.log(`  ${pad("dropped by tree shaking", 26)}${lpad(sumKb(dropped), 5)} KB  ${dropped.map((m) => m.name).join(" and ")}`);

const shaken = buildChunks([...APP, ...shakenBarrel], PLANS[2]);
const home = journey(shaken.chunks, ["home"]);
const search = journey(shaken.chunks, ["home", "search"]);
const post = journey(shaken.chunks, ["home", "post"]);
console.log("");
console.log("Strategy 3 with the barrel shaken");
for (const c of shaken.chunks) console.log(`  ${pad(c.key, 20)}${lpad(kb(c.kb), 6)} KB  ${c.lazy ? "on tap" : [...c.routes].join(" ")}`);
console.log("");
console.log(`  home first visit   ${lpad(kb(home.kb), 6)} KB in ${home.requests} requests  about ${seconds(home.kb)} s`);
console.log(`  home then search   ${lpad(kb(search.kb), 6)} KB in ${search.requests} requests`);
console.log(`  home then post     ${lpad(kb(post.kb), 6)} KB in ${post.requests} requests`);
console.log(`  copied into more than one chunk because each is under ${MIN_SHARED_KB} KB: ${shaken.copied.join(" and ")}`);
console.log("");
console.log(`Home first visit fell from ${kb(journey(results[0].chunks, ["home"]).kb)} KB to ${kb(home.kb)} KB`);
```

Save it as split_plans.mjs and run `node split_plans.mjs` in a terminal.

```plaintext
Classified ads app with 4 routes and 314.0 KB of compressed script
Rough guide: 4G at 200 KB per second and 150 ms for each wave of requests
Script only. HTML and images are left out

Strategy                            Home first visit         Home then search   Home then post
                                    KB      req  time        KB      req        KB      req
1. One bundle                       314.0   1    1.72 s      314.0   1          314.0   1
2. Route splitting                  194.0   2    1.12 s      210.0   3          285.0   3
3. Routes plus lazy editor and map  152.0   2    0.91 s      168.0   3          181.0   3

In strategy 3 tapping Write a description adds 62.0 KB in 1 request and takes about 0.46 s

Tree shaking the barrel import in home.jsx
  import { Button, Card, PriceTag, Avatar } from "./ui";
  barrel kept whole          68.0 KB  10 modules
  names home imports          4.2 KB  4 modules
  names any route imports    10.5 KB  8 modules
  dropped by tree shaking    57.5 KB  DataTable and SalesChart and its chart library

Strategy 3 with the barrel shaken
  framework             54.0 KB  home search listing post
  index                 34.2 KB  home search listing post
  search                18.4 KB  search
  listing               15.9 KB  listing
  post                  34.8 KB  post
  map                   42.0 KB  on tap
  rich text editor      62.0 KB  on tap

  home first visit     88.2 KB in 2 requests  about 0.59 s
  home then search    106.6 KB in 3 requests
  home then post      123.0 KB in 3 requests
  copied into more than one chunk because each is under 8 KB: Badge and Tabs and Modal

Home first visit fell from 314.0 KB to 88.2 KB
```

Here is what each part does.

1. **BARREL and APP.** Each module with its size and routes. `onTap` marks the editor and map.
2. **chunkKey.** Groups modules by the routes that need them.
3. **buildChunks.** Copies small shared chunks into route chunks like a minimum size.
4. **journey.** Visits routes in order and skips cached chunks.

Splitting takes home from 314 KB to 194 KB and loading on a tap to 152 KB. Tree shaking removes 57.5 KB more for 88.2 KB. Only one thing favours the one bundle. Opening search after home adds nothing because everything already arrived.

Badge and Tabs and Modal were copied into two chunks each on purpose since a 2 KB file costs more than the copy. The times are a rough guide on the stated 4G link and leave out parse time.

Try these changes yourself.

1. Set MIN_SHARED_KB to 0 and count the tiny chunks on the search visit.
2. Remove `onTap` from the map and watch home grow by 42 KB.
3. Give SalesChart the route home and see tree shaking keep it.

---

## 9. Common Mistakes

These failures appear once a team starts splitting.

- Dozens of tiny chunks that add requests and compress badly.
- A lazy hero that pushes LCP back one round trip.
- Nested lazy imports that make trips in a row. **Request Waterfalls** showed how to start them together.
- A big shared module copied into many route chunks.
- Deleting old chunks on deploy so open tabs get a 404.
- A `sideEffects` value of false on a package that imports CSS.

---

## 10. Interview Questions

These check that you can cut a bundle and defend each cut.

| Question | Short Answer |
|---|---|
| How do splitting and lazy loading differ? | Splitting picks the cuts. Lazy loading picks when each chunk is fetched. |
| What does a dynamic import emit? | A separate chunk file plus a small loader in the parent chunk. |
| Why avoid one huge vendor chunk? | One upgrade renames it for everyone and rarely used libraries land on the first visit. |
| Why can lazy loading hurt LCP? | The hero chunk starts only after the main chunk runs. |
| How do you handle a chunk 404 after a deploy? | Keep old files and reload once. Then show an error boundary. |
| Why does tree shaking need ES modules? | Static imports can be read without running code. CommonJS can change at run time. |
| What does the sideEffects field do? | It tells the bundler which files it may drop when their exports go unused. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- Splitting picks the cuts and a dynamic import is the split point.
- Cut at routes first and then at heavy widgets.
- Give the framework its own chunk and avoid dozens of tiny ones.
- Lazy load on navigation or on a tap but never the hero.
- Keep old chunks after a deploy and reload once on failure.
- Tree shaking needs static ES modules and an honest `sideEffects` field.

The next lesson **Resource Hints** shows how preload and `modulepreload` start the right downloads earlier.
