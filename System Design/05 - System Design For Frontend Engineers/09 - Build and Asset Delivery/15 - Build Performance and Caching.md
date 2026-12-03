# Build Performance and Caching

*System Design For Frontend Engineers › Build and Asset Delivery*

Source: https://algorithmxlr8.io/frontend-system-design/build-performance-and-caching

Earlier lessons cached files in the browser. This one is about the machine that makes those files. A slow build burns paid CI minutes and makes every pull request wait.

![Build speed comes from making each step faster and from skipping work that earlier runs already did](../images/build-performance-and-caching/overview.png)

*Make each step faster and skip work you already did.*

We measure first and then cover the big wins and the caches on laptops and in CI. We end with monorepo task caching and cache keys that ship wrong builds.

---

## 1. Understanding Build Speed Terms

These words come up in every pipeline review.

- **Cold build:** A build that starts with no cache at all.
- **Persistent cache:** Results written to disk so they survive a restart.
- **Cache key:** The value that decides when a saved result can be reused.
- **Task hash:** A fingerprint of every input that a build task reads.
- **Remote cache:** A shared store of task outputs for the whole team and CI.
- **Affected build:** Building only the packages touched by a change and their dependents.

> 💡 **Think of It Like This**
> 
> A chartered accountant files GST for a shop chain with six branches. Each month he adds up every branch ledger and then the company total.
> 
> A smart CA staples a slip to each branch summary with its bill count and last bill number. Next month he checks the slip first. Only the branches with new bills get added again and then the company total.
> 
> **The slip is the cache key. The branch summary is the cached output and the company total is a task that depends on others.**

---

## 2. Why Slow Builds Hurt

Build time is paid many times a day by many people.

Ten developers who push five times a day trigger fifty CI runs. At fifteen minutes each that is over twelve hours of runner time daily. Feedback slows down too. People switch tasks and a red build pulls them back an hour later.

Deploys suffer most. An urgent fix that waits on a twenty minute build keeps a bug live for twenty more minutes.

---

## 3. Measure Before You Change Anything

Guessing at build speed usually fixes the wrong step.

Start with the step timings your CI already shows. Then profile the bundler itself. Webpack prints per plugin and loader timing with `--profile` and a plugin in the speed measure style. Vite shows each plugin cost with `vite build --debug` and the `vite-plugin-inspect` tool.

```bash
time npm ci
time npx tsc --noEmit
npx webpack --profile --json > stats.json
DEBUG="vite:*" npx vite build
```

---

## 4. The Biggest Wins

A few changes often cut build time in half.

![A slow pipeline type checks inside Babel while a fast one uses SWC and runs tsc in parallel](../images/build-performance-and-caching/wins.png)

*Transpile fast and type check on the side.*

SWC and esbuild are written in Rust and Go. They strip types and transform JSX many times faster than Babel. Rspack is a webpack compatible bundler built on SWC.

Type checking is the slowest part of most TypeScript builds. Let the bundler only strip types. Run `tsc --noEmit` as its own CI job next to the bundle job. Each plugin also adds a pass over your code. Remove the ones that do nothing in production and keep `node_modules` out of Babel since packages ship built code already.

---

## 5. Persistent Caches on Every Machine

Each tool can save its own results to disk.

| Tool | Setting | Where it saves |
|---|---|---|
| webpack | `cache: { type: "filesystem" }` | node_modules/.cache/webpack |
| babel-loader | `cacheDirectory: true` | node_modules/.cache/babel-loader |
| ESLint | `eslint --cache` | .eslintcache |
| TypeScript | `"incremental": true` | tsconfig.tsbuildinfo |

The TypeScript build info file records which files changed so `tsc` checks only those parts again.

---

## 6. Caching in CI

A fresh CI runner forgets everything unless you restore it.

![CI restores the cache when the lockfile key matches and otherwise builds cold and saves it](../images/build-performance-and-caching/ci.png)

*The lockfile hash decides when the install cache is still valid.*

Cache the package manager store such as `~/.npm` or the pnpm store. Key it on the hash of the lockfile so a new dependency makes a new cache. Then cache the bundler and TypeScript cache folders with a key that includes the branch and a fallback to main.

```bash
key: deps-${{ runner.os }}-node18-${{ hashFiles('pnpm-lock.yaml') }}
```

---

## 7. Monorepo Task Caching

Task runners in the Turborepo and Nx style cache whole tasks by content.

![A task hash mixes files and dependency hashes and env so a hit replays output and a miss runs the task](../images/build-performance-and-caching/taskhash.png)

*A task reruns only when one of its inputs changes.*

With a shared remote cache a task one developer ran never runs again for anyone. Affected builds use the same graph so only changed packages and their dependents run. Independent tasks run as parallel jobs on separate cores or runners.

> **Golden Rule**
> 
> Golden Rule: Anything that changes the output belongs in the cache key. That covers env vars and the Node version and the tool config.

Miss one and the cache returns a wrong build that looks fine. A bundle built with a staging `API_URL` can be replayed into production. Node 18 output can be reused on a Node 20 runner.

---

## 8. A Real Story: The Monorepo That Ate the CI Budget

Sirsi in Karnataka is known for its areca nut trade. A local startup builds a web app where growers and traders agree on prices before the cooperative auction.

Founder Mahantesh Hebbar saw the CI bill cross the free minutes by mid month. Developer Vaidehi Bhagwat waited nineteen minutes for every pull request check.

> 💡 **Step by Step**
> 
> - Vaidehi timed each CI step and found type checking inside the bundle took nine minutes.
> - She moved the bundle to SWC and ran `tsc` as a parallel job.
> - She cached the pnpm store keyed on the lockfile hash and the Node version.
> - Lead Sudhindra Kamat added task hashing with a remote cache and affected builds.
> - He listed `API_URL` in the task inputs after a staging URL slipped into a preview.

![The areca trade app cut checks from nineteen minutes to about four](../images/build-performance-and-caching/story.png)

*Measuring first and caching tasks cut checks to about four minutes.*

---

## 9. Simulating a Task Cache in Node

This script models six packages and their dependency graph. It needs Node.js 18 or newer and no packages.

```js
import { createHash } from "node:crypto";

const packages = {
  utils: { deps: [], files: { "format.ts": "export const rupee = (n) => n" }, seconds: 8 },
  ui: { deps: ["utils"], files: { "Button.tsx": "export const Button = () => null" }, seconds: 22 },
  "api-client": { deps: ["utils"], files: { "fetch.ts": "export const get = (u) => fetch(u)" }, seconds: 14 },
  cart: { deps: ["ui", "api-client"], files: { "Cart.tsx": "export const Cart = () => null" }, seconds: 30 },
  checkout: { deps: ["cart", "api-client"], files: { "Pay.tsx": "export const Pay = () => null" }, seconds: 26 },
  web: { deps: ["ui", "cart", "checkout"], files: { "App.tsx": "export const App = () => null" }, seconds: 55 },
};

const order = ["utils", "ui", "api-client", "cart", "checkout", "web"];
const cache = new Map();

const sha = (text) => createHash("sha256").update(text).digest("hex").slice(0, 10);

const taskHash = (name, hashes, env) => {
  const pkg = packages[name];
  const files = Object.keys(pkg.files).sort().map((f) => `${f}:${sha(pkg.files[f])}`);
  const deps = pkg.deps.map((d) => `${d}:${hashes[d]}`);
  return sha([name, "build", ...files, ...deps, `node:${env.node}`, `API_URL:${env.apiUrl}`].join("|"));
};

const runBuild = (title, env) => {
  console.log(`== ${title} ==`);
  const hashes = {};
  let spent = 0;
  let saved = 0;
  for (const name of order) {
    const hash = taskHash(name, hashes, env);
    hashes[name] = hash;
    const cost = packages[name].seconds;
    if (cache.has(hash)) {
      saved += cost;
      console.log(`${name.padEnd(11)} ${hash}  HIT    0s  (saved ${cost}s)`);
    } else {
      cache.set(hash, `dist/${name}`);
      spent += cost;
      console.log(`${name.padEnd(11)} ${hash}  MISS  ${String(cost).padStart(2)}s`);
    }
  }
  const total = spent + saved;
  console.log(`time ${spent}s of ${total}s  saved ${saved}s (${Math.round((saved / total) * 100)}%)`);
  console.log("");
};

const env = { node: "18.20.4", apiUrl: "https://api.shop.in" };

runBuild("Build 1: empty cache", env);
packages.cart.files["Cart.tsx"] = "export const Cart = () => 'free delivery'";
runBuild("Build 2: only cart changed", env);
runBuild("Build 3: Node 20 on the runner", { ...env, node: "20.17.0" });
```

Run it with `node taskcache.mjs` after saving it as taskcache.mjs.

```plaintext
== Build 1: empty cache ==
utils       fe397e0fa4  MISS   8s
ui          0701a68e58  MISS  22s
api-client  4d6ab5ca6f  MISS  14s
cart        4f12237d47  MISS  30s
checkout    784dcd4e29  MISS  26s
web         6b0e10eac5  MISS  55s
time 155s of 155s  saved 0s (0%)

== Build 2: only cart changed ==
utils       fe397e0fa4  HIT    0s  (saved 8s)
ui          0701a68e58  HIT    0s  (saved 22s)
api-client  4d6ab5ca6f  HIT    0s  (saved 14s)
cart        d7d9d7dfb5  MISS  30s
checkout    f2871c75cb  MISS  26s
web         9e3ebc1bed  MISS  55s
time 111s of 155s  saved 44s (28%)

== Build 3: Node 20 on the runner ==
utils       d637ccdd23  MISS   8s
ui          bc984b8a13  MISS  22s
api-client  a395d4daa9  MISS  14s
cart        2125e8a795  MISS  30s
checkout    3a0c892c79  MISS  26s
web         053d1b562c  MISS  55s
time 155s of 155s  saved 0s (0%)
```

Changing cart reruns cart and checkout and web because their hashes depend on it. The other three hit the cache and save 44 seconds. The Node 20 run misses everywhere. That is the safe result.

---

## 10. Common Mistakes

These waste time or ship broken builds.

- **Optimizing without numbers.** You speed up a step that took ten seconds.
- **Type checking inside the bundler.** Every rebuild waits on the slowest tool.
- **Transpiling all of node_modules.** Thousands of built files go through Babel again.
- **Cache keys without env vars.** A staging build gets served as production.

---

## 11. Interview Questions

These come up when the talk turns to developer experience.

| Question | Short Answer |
|---|---|
| Where do you start on a slow build? | Time each CI step and profile the bundler plugins. |
| Why move type checking out of the bundler? | The bundle only strips types and tsc runs in parallel. |
| What should the install cache key use? | The lockfile hash plus the OS and Node version. |
| How does a task cache decide to rerun? | It hashes files and dependency hashes and listed env vars. |
| What is an affected build? | Building only changed packages and their dependents. |
| How can a cache ship a wrong build? | Its key misses an input like an env var or Node version. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- Slow builds cost CI minutes and feedback time and deploy time.
- Measure each step and each plugin before changing anything.
- SWC and esbuild and Rspack transpile far faster than Babel and webpack.
- Run `tsc --noEmit` in parallel and skip `node_modules` in Babel.
- Turn on webpack and Babel and ESLint and TypeScript caches.
- Key the CI install cache on the lockfile hash.
- Task hashes plus a remote cache and affected builds skip repeat work.
- Every input that changes output must be in the key.

The next lesson **Deploying a Static Frontend** takes these fast builds and puts them live.
