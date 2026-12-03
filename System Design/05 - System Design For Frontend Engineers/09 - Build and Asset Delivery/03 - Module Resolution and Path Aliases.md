# Module Resolution and Path Aliases

*System Design For Frontend Engineers › Build and Asset Delivery*

Source: https://algorithmxlr8.io/frontend-system-design/module-resolution-and-path-aliases

An import line holds only a string. Before a bundler can add the file to the graph it must turn that string into a real path on disk. This step is called module resolution and it causes more broken builds than most teams expect.

![Relative paths start with a dot and search from the importing file while aliases start with a set prefix and map to a configured folder and bare names search the nearest node modules folder](../images/module-resolution-and-path-aliases/overview.png)

*Three kinds of specifier and where each search begins.*

This lesson walks through relative and bare specifiers and how Node style lookup climbs folders. It covers package.json fields and import maps and path aliases that must agree across every tool. A team from Karur shows the cost of getting it wrong and a small resolver proves each rule.

---

## 1. Understanding Resolution Terms

Keep these words handy for the rest of the lesson.

- **Specifier:** The string after `from` in an import line.
- **Relative specifier:** A path that starts with `./` or `../` and points near the current file.
- **Bare specifier:** A plain name like `react` that points to an installed package.
- **Resolver:** The part of a tool that turns a specifier into an absolute file path.
- **Path alias:** A short prefix like `@/` that maps to a fixed folder.
- **Import map:** A JSON block that tells the browser where each bare name lives.

> 💡 **Think of It Like This**
> 
> A courier in a busy town gets a parcel that says "next door to the temple". He finds it only if he knows where the parcel came from. That is a relative path.
> 
> Another parcel just says "Lakshmi Stores". He asks at the local post office and then the district office until someone knows the shop. That is a bare name climbing node_modules folders.
> 
> **An alias is the PIN code. Everyone agrees on what it means so the parcel lands at the same place every time.**

---

## 2. Relative Paths and File Guessing

A relative specifier is joined with the folder of the importing file.

The resolver then guesses. It tries the exact path and then adds extensions like `.ts` and `.js`. If the path is a folder it looks for an `index` file inside. Native browser ESM and Node ESM do none of this guessing. They need the full file name with its extension.

| Import | Files the resolver tries |
|---|---|
| `./columns` | columns then columns.ts then columns.tsx |
| `../Button` | Button with extensions then Button/index.ts |
| `./money.js` | Only that exact file |

---

## 3. How Bare Names Walk node_modules

A bare name has no folder hint so the resolver goes searching.

![The resolver checks for a node modules folder holding the package in the current folder and moves up to the parent until it finds one and then reads its package json to pick an entry](../images/module-resolution-and-path-aliases/walk.png)

*Node style lookup climbs one folder at a time.*

This climb is why a package installed at the repo root works for every nested folder. It also explains odd bugs where a stray node_modules folder inside a subfolder wins over the root copy.

---

## 4. Package Fields That Pick the Entry

Once the package folder is found its package.json decides which file loads.

![If the package has an exports map the resolver matches a condition like import or browser and otherwise it uses the browser or module field and falls back to main](../images/module-resolution-and-path-aliases/fields.png)

*The exports map wins over older fields.*

- **main:** The oldest field and usually a CommonJS file.
- **module:** A bundler convention that points to an ESM build.
- **browser:** A build that avoids Node only APIs.
- **exports:** A map of subpaths to files with conditions like `import` and `require` and `browser`. Any subpath not listed is blocked.

Browsers with no bundler use an import map instead.

```html
<script type="importmap">
{ "imports": { "dayjs": "https://cdn.example.com/dayjs@1.11/esm/index.js" } }
</script>
```

---

## 5. Path Aliases and Keeping Tools in Sync

Aliases replace long relative chains with one short prefix.

Code like `../../../../utils/money` is hard to read and breaks the moment a file moves. With an alias the same import becomes `@/utils/money` from any folder. The catch is that every tool runs its own resolver.

![One alias rule must be copied into TypeScript paths and the bundler alias and the test runner name mapper and the ESLint resolver](../images/module-resolution-and-path-aliases/sync.png)

*Every tool needs the same alias.*

```json
{
  "compilerOptions": {
    "baseUrl": ".",
    "paths": { "@/*": ["src/*"] }
  }
}
```

```js
export default {
  resolve: { alias: { "@": "/src" } }
};
```

Webpack uses the same `resolve.alias` key. Jest needs a `moduleNameMapper` entry and Vitest reads the Vite config directly. ESLint needs a TypeScript import resolver. TypeScript paths only fix type checking and never rewrite the emitted code.

> **Golden Rule**
> 
> Golden Rule: Define each alias in one place and let other tools read it. A plugin like vite tsconfig paths keeps the bundler in step with tsconfig.

---

## 6. Monorepos and Duplicate Copies

Workspaces in npm or pnpm or Yarn link local packages with symlinks.

A symlinked package lives outside the app folder. Its own imports climb from its real path and may find a different copy of React. Two Reacts break hooks and two date libraries add weight. Run `npm ls dayjs` to spot copies. Fix them with `resolve.dedupe` in Vite or a webpack alias that pins one path. Package manager overrides also help.

---

## 7. A Real Story: The Textile App With Two Calendars

Karur in Tamil Nadu is a large hub for home textiles like bed linen and towels. A small exporter there runs a web app where buyers track orders from loom to port.

Founder Sudhir Kannan noticed the app got slower after every release. Developer Mridula Selvam opened the bundle report and found two copies of the date library.

> 💡 **Step by Step**
> 
> - Mridula traced the second copy to a shared workspace package with an older version.
> - She aligned both versions and added a dedupe rule in Vite.
> - Lead Ilyas Basha replaced deep relative imports with one `@/` alias.
> - Ilyas wired the alias into tsconfig and Vitest and ESLint from one source.
> - A later folder move broke zero imports.

![Before the fix pages used five levels of relative paths with two date library copies and forty broken imports after a move and after the fix one alias and one copy and no broken imports](../images/module-resolution-and-path-aliases/story.png)

*One alias and one copy of each library.*

---

## 8. A Tiny Resolver in JavaScript

This demo resolves seven specifiers against an in memory file tree. It needs Node.js 18 or newer and no packages.

```js
const files = {
  "/app/src/pages/orders/List.tsx": "",
  "/app/src/pages/orders/columns.ts": "",
  "/app/src/components/Button/index.tsx": "",
  "/app/src/utils/money.ts": "",
  "/app/node_modules/dayjs/package.json": JSON.stringify({ main: "dayjs.min.js" }),
  "/app/node_modules/dayjs/dayjs.min.js": "",
  "/app/node_modules/@karur/ui/package.json": JSON.stringify({
    exports: {
      ".": { import: "./dist/index.mjs", require: "./dist/index.cjs" },
      "./icons": { import: "./dist/icons.mjs" },
    },
  }),
  "/app/node_modules/@karur/ui/dist/index.mjs": "",
  "/app/node_modules/@karur/ui/dist/icons.mjs": "",
  "/app/node_modules/@karur/ui/dist/secret.mjs": "",
};

const aliases = { "@/": "/app/src/" };
const extensions = [".ts", ".tsx", ".js"];

const exists = (p) => Object.hasOwn(files, p);

function normalize(path) {
  const out = [];
  for (const part of path.split("/")) {
    if (part === "" || part === ".") continue;
    if (part === "..") out.pop();
    else out.push(part);
  }
  return "/" + out.join("/");
}

function dirname(path) {
  return path.slice(0, path.lastIndexOf("/")) || "/";
}

function tryFile(base, steps) {
  steps.push("try " + base);
  if (exists(base)) return base;
  for (const ext of extensions) {
    steps.push("try " + base + ext);
    if (exists(base + ext)) return base + ext;
  }
  for (const ext of extensions) {
    const idx = base + "/index" + ext;
    steps.push("try " + idx);
    if (exists(idx)) return idx;
  }
  return null;
}

function splitBare(spec) {
  const parts = spec.split("/");
  const count = spec.startsWith("@") ? 2 : 1;
  return { name: parts.slice(0, count).join("/"), sub: parts.slice(count).join("/") };
}

function fromPackage(pkgDir, sub, steps) {
  const pkg = JSON.parse(files[pkgDir + "/package.json"]);
  if (pkg.exports) {
    const key = sub ? "./" + sub : ".";
    const entry = pkg.exports[key];
    if (!entry) {
      steps.push("exports has no " + key);
      return null;
    }
    const target = entry.import;
    steps.push("exports " + key + " import -> " + target);
    return tryFile(normalize(pkgDir + "/" + target), steps);
  }
  if (sub) return tryFile(normalize(pkgDir + "/" + sub), steps);
  steps.push("main -> " + pkg.main);
  return tryFile(normalize(pkgDir + "/" + pkg.main), steps);
}

function resolve(spec, importer) {
  const steps = [];
  if (spec.startsWith("./") || spec.startsWith("../")) {
    return { kind: "relative", steps, file: tryFile(normalize(dirname(importer) + "/" + spec), steps) };
  }
  for (const [prefix, target] of Object.entries(aliases)) {
    if (spec.startsWith(prefix)) {
      steps.push("alias " + prefix + " -> " + target);
      return { kind: "alias", steps, file: tryFile(normalize(target + spec.slice(prefix.length)), steps) };
    }
  }
  const { name, sub } = splitBare(spec);
  let dir = dirname(importer);
  while (true) {
    const pkgDir = normalize(dir + "/node_modules/" + name);
    steps.push("look " + pkgDir);
    if (exists(pkgDir + "/package.json")) {
      return { kind: "bare", steps, file: fromPackage(pkgDir, sub, steps) };
    }
    if (dir === "/") break;
    dir = dirname(dir);
  }
  return { kind: "bare", steps, file: null };
}

const importer = "/app/src/pages/orders/List.tsx";
const specs = ["./columns", "../../components/Button", "@/utils/money", "dayjs", "@karur/ui", "@karur/ui/icons", "@karur/ui/dist/secret.mjs"];

console.log("Importer: " + importer);
console.log("");
let ok = 0;
for (const spec of specs) {
  const r = resolve(spec, importer);
  console.log(spec + "  [" + r.kind + "]");
  const tries = r.steps.filter((s) => s.startsWith("try ")).length;
  for (const s of r.steps.filter((s) => !s.startsWith("try "))) console.log("  " + s);
  if (tries) console.log("  checked " + tries + " candidate paths");
  console.log("  => " + (r.file ?? "NOT FOUND"));
  console.log("");
  if (r.file) ok += 1;
}
console.log("Resolved " + ok + " of " + specs.length + " specifiers");
```

Save it as resolver.mjs and run `node resolver.mjs` in a terminal.

```plaintext
Importer: /app/src/pages/orders/List.tsx

./columns  [relative]
  checked 2 candidate paths
  => /app/src/pages/orders/columns.ts

../../components/Button  [relative]
  checked 6 candidate paths
  => /app/src/components/Button/index.tsx

@/utils/money  [alias]
  alias @/ -> /app/src/
  checked 2 candidate paths
  => /app/src/utils/money.ts

dayjs  [bare]
  look /app/src/pages/orders/node_modules/dayjs
  look /app/src/pages/node_modules/dayjs
  look /app/src/node_modules/dayjs
  look /app/node_modules/dayjs
  main -> dayjs.min.js
  checked 1 candidate paths
  => /app/node_modules/dayjs/dayjs.min.js

@karur/ui  [bare]
  look /app/src/pages/orders/node_modules/@karur/ui
  look /app/src/pages/node_modules/@karur/ui
  look /app/src/node_modules/@karur/ui
  look /app/node_modules/@karur/ui
  exports . import -> ./dist/index.mjs
  checked 1 candidate paths
  => /app/node_modules/@karur/ui/dist/index.mjs

@karur/ui/icons  [bare]
  look /app/src/pages/orders/node_modules/@karur/ui
  look /app/src/pages/node_modules/@karur/ui
  look /app/src/node_modules/@karur/ui
  look /app/node_modules/@karur/ui
  exports ./icons import -> ./dist/icons.mjs
  checked 1 candidate paths
  => /app/node_modules/@karur/ui/dist/icons.mjs

@karur/ui/dist/secret.mjs  [bare]
  look /app/src/pages/orders/node_modules/@karur/ui
  look /app/src/pages/node_modules/@karur/ui
  look /app/src/node_modules/@karur/ui
  look /app/node_modules/@karur/ui
  exports has no ./dist/secret.mjs
  => NOT FOUND

Resolved 6 of 7 specifiers
```

The folder import needed six guesses to reach the index file. The last specifier fails because the exports map hides every file it does not list.

---

## 9. Common Mistakes

These show up in almost every growing codebase.

- **Adding an alias in one tool only.** The build passes while tests or lint fail.
- **Deep importing package internals.** An exports map blocks it after an upgrade.
- **Ignoring duplicate packages.** Bundles grow and shared state splits.
- **Leaning on index files everywhere.** Lookups get slower and barrels pull in extra code.

---

## 10. Interview Questions

Expect these when build tooling comes up.

| Question | Short Answer |
|---|---|
| How is a bare specifier resolved? | Climb parent folders looking in node_modules and then read package.json. |
| What does the exports field add? | Conditional entries and a lock on unlisted subpaths. |
| Why do aliases break tests? | The test runner has its own resolver and needs the same mapping. |
| How do you find duplicate copies? | Read a bundle report or run npm ls and then dedupe. |
| What is an import map? | A browser feature that maps bare names to URLs. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- Relative paths start at the importing file.
- Bare names climb folders through node_modules.
- Bundlers guess extensions and index files and native ESM does not.
- The exports map beats main and module and browser.
- Aliases must match across TypeScript and bundler and tests and lint.
- Workspaces can create duplicate copies that need a dedupe.

The next lesson **Transpiling with Babel and SWC** shows how resolved files get turned into code every browser can run.
