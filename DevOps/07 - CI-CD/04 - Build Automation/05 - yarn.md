# yarn

*CI/CD › Build Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-yarn

Diya ran the platform team at a payments startup in Chennai. The merchant dashboard was a monorepo with four workspaces: the web app, a component library, an API client and shared config. It had used Yarn since 2019, and the CI image still had Yarn 1.22 installed globally. The pipeline ran `yarn install` with no flags, about 52 times a day, and each install took 5 minutes 20 seconds.

One Friday a release went to production with a newer charting library than the one the team had tested. A developer had changed a version range in `package.json` but not committed the updated `yarn.lock`. Plain `yarn install` on the CI runner quietly resolved a fresh version, built it and shipped it. The settlement charts broke for about 1,800 merchants for two hours. Meanwhile half the developers had Yarn 4 on their laptops and the other half had Yarn 1, so `yarn.lock` changed format back and forth in every other pull request.

The real problem was not Yarn. It was that nobody had pinned which Yarn, or told CI to refuse a changing lock file. This lesson follows how Diya fixed both.

![Map of this topic. A black header node reads yarn and points to six parts. Two Yarns, Classic 1.x and Yarn 4. Yarn in CI, immutable installs and cache. Pinning the version, Corepack and packageManager. Workspaces and safety, scripts off and age gate. Plug'n'Play, no node_modules at all. Interview questions, what they really ask.](../images/ci-cd-yarn/1796025338295-493289320.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Yarn Actually Is

> 💡 **In one line**
> 
> Yarn is a Node.js package manager that installs the dependencies in package.json, pins them in yarn.lock, and adds workspaces, Plug'n'Play installs and strict lock file checks; in practice there are two very different Yarns, the frozen Classic 1.x line and the modern Yarn 4 line.

Facebook released Yarn in 2016, when npm was slow and had no lock file. Yarn brought `yarn.lock` and workspaces, and npm later added its own versions of both. In 2020 the project was rewritten as Yarn 2, often called Berry, and that line continues today as Yarn 4. Yarn 1.22 is in maintenance mode and receives no new features.

This trips up many teams, because the `yarn` package on the npm registry still points to Classic. Running `npm install -g yarn` today gives you 1.22.22, not Yarn 4.

|  | Yarn Classic 1.22 | Yarn 4 |
|---|---|---|
| Status | Maintenance only | Actively developed |
| Config file | .yarnrc | .yarnrc.yml |
| Strict CI install | yarn install --frozen-lockfile | yarn install --immutable |
| Default install style | node_modules | Plug'n'Play, node_modules optional |
| Run a one off tool | Not built in | yarn dlx |
| Workspace commands | yarn workspace | yarn workspace and yarn workspaces foreach |
| Dependency install scripts | Run by default | Off by default in current 4.x releases |

---

## 2. Installing Yarn and Pinning the Version

Modern Yarn is meant to be pinned per project, not installed globally. The tool that does the pinning is **Corepack**, a small shim that reads the `packageManager` field and runs exactly that version. Node.js 24 still bundles Corepack, but Node.js 25 and later do not, so the Yarn docs now say to install it from npm.

```bash
npm install -g corepack
corepack enable
yarn set version stable
yarn --version
```

*Install Corepack, turn on its yarn shim, then pin the newest stable Yarn in the current project.*

```plaintext
4.19.0
```

`yarn set version stable` writes this line into `package.json`. Anyone with Corepack who runs `yarn` in the folder now gets 4.19.0, whatever is installed globally.

```json
{
  "name": "merchant-dashboard",
  "private": true,
  "packageManager": "yarn@4.19.0",
  "workspaces": [
    "apps/*",
    "packages/*"
  ]
}
```

*Root package.json of Diya's monorepo.*

Project settings live in `.yarnrc.yml` at the repository root. Commit it.

```yaml
nodeLinker: node-modules
npmMinimalAgeGate: "3d"
enableTelemetry: false
```

*.yarnrc.yml*

- **nodeLinker:** how packages land on disk. `pnp` is the default, `node-modules` gives a classic folder, and `pnpm` gives a pnpm style symlinked layout.
- **npmMinimalAgeGate:** Yarn will not install a version younger than this. Accepts durations like `3d` or `1w`.
- **enableTelemetry:** Yarn sends anonymous usage data outside CI unless you turn it off.

---

## 3. Plug'n'Play: Installs Without node_modules

With the default `nodeLinker: pnp`, Yarn writes no `node_modules` folder at all. Each package stays as a zip file in the Yarn cache, and Yarn generates `.pnp.cjs`, a map that tells Node.js exactly where every package is and which packages each one is allowed to use.

![How a require call resolves under Plug'n'Play, top to bottom. Your code calls require express. A yellow node, .pnp.cjs, the map of every dependency, receives it. A second yellow node asks whether express is declared for this package. If yes, it points to a zip in the Yarn cache, one zip per package version, and then to a black node, module loaded, no node_modules folder. If no, it ends at a clear error, isn't declared in dependencies.](../images/ci-cd-yarn/1796025339260-576820985.png)

*Plug'n'Play replaces thousands of folders with one map file and a cache of zips.*

Because the map knows what each package declared, undeclared imports fail loudly. Here is what Yarn 4.19 prints when code requires `debug`, a dependency of express that the project never declared:

```plaintext
Error: Your application tried to access debug, but it isn't declared in your dependencies; this makes the require call ambiguous and unsound.

Required package: debug
Required by: /home/diya/merchant-dashboard/apps/web/
```

PnP gives the fastest installs and the strictest checks, but some tools still expect a real `node_modules`. Diya's team chose `nodeLinker: node-modules` for the first month, then planned to try PnP once the build tools were checked. Both are valid choices.

---

## 4. Yarn in a CI Pipeline

The CI rule is the same as for npm and pnpm: CI must never change the lock file. Yarn 4 turns on `enableImmutableInstalls` automatically when it detects CI, but writing `--immutable` keeps the intent visible.

```yaml
name: CI

on:
  pull_request:
  push:
    branches: [main]

jobs:
  build:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v6
      - uses: actions/setup-node@v6
        with:
          node-version: 24
      - run: npm install -g corepack && corepack enable
      - id: yarn-cache
        run: echo "dir=$(yarn config get cacheFolder)" >> "$GITHUB_OUTPUT"
      - uses: actions/cache@v5
        with:
          path: ${{ steps.yarn-cache.outputs.dir }}
          key: yarn-${{ runner.os }}-${{ hashFiles('yarn.lock') }}
          restore-keys: yarn-${{ runner.os }}-
      - run: yarn install --immutable
      - run: yarn workspaces foreach --all --topological run build
      - run: yarn workspaces foreach --all run test
```

*.github/workflows/ci.yml*

![CI flow in two rows. Top row, left to right: checkout, code and yarn.lock. Node.js 24 from actions/setup-node. Corepack, highlighted in yellow, runs the pinned Yarn 4. An arrow drops to the second row: restore cache with a key from yarn.lock, then yarn install with immutable, highlighted in yellow, then a black node, build and test every workspace.](../images/ci-cd-yarn/1796025340084-506824782.png)

*Corepack makes the runner use the same Yarn as every laptop, and the immutable install refuses to change the lock.*

- **corepack enable:** after this, `yarn` on the runner reads `packageManager` and runs Yarn 4.19.0, not the Classic copy preinstalled on the image.
- **yarn config get cacheFolder:** prints where Yarn 4 keeps its zips, by default under `~/.yarn/berry/cache`. The step saves it as an output so `actions/cache` can store that folder.
- **--topological:** builds a workspace only after the workspaces it depends on, so the component library builds before the web app.

When someone forgets to commit `yarn.lock`, the install step fails with exit code 1 and even shows the diff it refused to write. This is from a GitHub hosted runner, trimmed:

```plaintext
➤ YN0000: · Yarn 4.19.0
➤ YN0000: ┌ Resolution step
➤ YN0028: │ +    recharts: "npm:^3.2.0"
➤ YN0000: │
➤ YN0028: │ The lockfile would have been modified by this install, which is explicitly forbidden.
➤ YN0000: └ Completed
➤ YN0000: · Failed with errors in 0s 412ms
```

> **Note**
> 
> On Yarn Classic the equivalent flag is `--frozen-lockfile`. On Yarn 4 that flag is only a deprecated alias, so use `--immutable`.

---

## 5. Workspaces and Safety Settings

Workspaces let one repository hold several packages with one lock file. Inside an app, a dependency on a local package uses the `workspace:` protocol, and Yarn links it straight from the repository.

```json
{
  "name": "@merchant/web",
  "private": true,
  "scripts": {
    "build": "next build",
    "test": "vitest run"
  },
  "dependencies": {
    "@merchant/ui": "workspace:^",
    "next": "^16.0.0",
    "esbuild": "^0.25.0"
  },
  "dependenciesMeta": {
    "esbuild": {
      "built": true
    }
  }
}
```

*apps/web/package.json*

- **workspace:^:** always uses the local `@merchant/ui`. When the library is published, Yarn swaps in a normal caret range.
- **yarn workspace @merchant/web add zod:** adds a package to one workspace only.
- **dependenciesMeta built: true:** current Yarn 4 releases do not run third party install scripts by default. esbuild needs its script to fetch a native binary, so it is allowed by name. Other packages with scripts show a `YN0004` warning and stay unbuilt.

> 💡 **Why Diya turned these on**
> 
> In September 2025 malicious versions of popular npm packages were live for a few hours before removal. An age gate of three days, install scripts allowed only by name, and an immutable lock file mean a version like that almost never reaches a runner or a laptop.

---

## 6. Yarn in Docker

The pattern matches npm: copy the files Yarn needs to install, install, then copy the source. The runtime stage installs production dependencies only.

```dockerfile
FROM node:24-alpine AS build
ENV COREPACK_ENABLE_DOWNLOAD_PROMPT=0
WORKDIR /app
RUN npm install -g corepack@0.36.0 && corepack enable
COPY package.json yarn.lock .yarnrc.yml ./
RUN yarn install --immutable
COPY . .
RUN yarn build

FROM node:24-alpine
ENV NODE_ENV=production COREPACK_ENABLE_DOWNLOAD_PROMPT=0
WORKDIR /app
RUN npm install -g corepack@0.36.0 && corepack enable
COPY package.json yarn.lock .yarnrc.yml ./
RUN yarn workspaces focus --production && yarn cache clean --all
COPY --from=build /app/dist ./dist
USER node
CMD ["node", "dist/server.js"]
```

*Dockerfile for a single service using nodeLinker: node-modules.*

- **COREPACK_ENABLE_DOWNLOAD_PROMPT=0:** stops Corepack from asking for confirmation before it downloads Yarn.
- **Copy .yarnrc.yml:** without it, the linker and safety settings are missing and the install behaves differently from CI.
- **yarn workspaces focus --production:** installs only the `dependencies` of this workspace, skipping devDependencies.

---

## 7. Diya's Pipeline, Fixed Properly

1. **Pin Yarn:** ran `yarn set version stable`, committed `packageManager: yarn@4.19.0`, and asked every developer to run `npm install -g corepack && corepack enable` once.
2. **Regenerate the lock once:** one pull request ran `yarn install` under Yarn 4, so `yarn.lock` stopped flipping between formats.
3. **Write .yarnrc.yml:** node-modules linker for now, a three day age gate and telemetry off.
4. **Make CI immutable:** Corepack, the cache step and `yarn install --immutable` in the workflow.
5. **Allow builds by name:** esbuild got `built: true`; the YN0004 warnings for the rest were reviewed and left off.
6. **Fix the Dockerfile:** copy `.yarnrc.yml`, install production dependencies with `workspaces focus`.

The install step fell from 5 minutes 20 seconds to about 50 seconds with a warm cache. The lock file stopped changing in unrelated pull requests. Three weeks later a developer again forgot to commit `yarn.lock` after bumping the charting library. This time the pipeline failed with YN0028 in under a minute, the developer committed the lock, and the merchants never noticed.

---

## 8. Common Myths

**✅ Pros**

- Reality: npm install -g yarn installs Classic 1.22; modern Yarn is pinned per project with Corepack.
- Reality: Plug'n'Play is optional; nodeLinker: node-modules gives a normal folder.
- Reality: Yarn 4 is actively maintained and adds features such as the age gate and script controls.
- Reality: --frozen-lockfile is the Classic flag; Yarn 4 expects --immutable.

**❌ Cons**

- Myth: installing yarn globally from npm gives you the latest Yarn.
- Myth: moving to Yarn 4 forces you to give up node_modules.
- Myth: Yarn is a dead project now that npm has a lock file and workspaces.
- Myth: the same CI flags work on every Yarn version.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No packageManager field | Laptops and runners use different Yarns | Run yarn set version stable and commit it |
| Plain yarn install in CI | The lock can drift on Classic and builds differ | Use yarn install --immutable |
| Forgetting .yarnrc.yml in Docker | Linker and safety settings are lost | Copy it with package.json and yarn.lock |
| Mixing npm and yarn | Two lock files resolve two different trees | Pick one manager and delete the other lock |
| Turning enableScripts on for everything | Any compromised dependency can run code | Allow builds by name with dependenciesMeta |
| Caching node_modules in CI | Stale or broken folders between runs | Cache the Yarn cache folder keyed on yarn.lock |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Yarn Classic vs Yarn 4? | Classic is frozen; Yarn 4 has .yarnrc.yml, PnP, --immutable, yarn dlx, per project versions |
| How do you pin a Yarn version? | packageManager field plus Corepack, set with yarn set version |
| What is Plug'n'Play? | No node_modules, packages as zips, .pnp.cjs map, strict undeclared import errors |
| What install command belongs in CI? | yarn install --immutable on Yarn 4, --frozen-lockfile on Classic |
| How do workspaces depend on each other? | workspace: protocol, one lock file, workspaces foreach --topological |
| How does Yarn 4 limit supply chain risk? | Scripts off by default, dependenciesMeta allow list, npmMinimalAgeGate |

#### A weak answer and a strong one

> Yarn is like npm but faster, and you use yarn install instead of npm install.

> There are two Yarns. Classic 1.22 is frozen, and Yarn 4 is pinned per project through the packageManager field and Corepack. In CI I run yarn install --immutable, so a missing lock change fails the build instead of shipping untested versions. We had exactly that incident once, a chart library changed in production, and after pinning Yarn and making installs immutable it could not happen again.

The strong answer separates the two Yarns, names the CI flag and the reason, and ends with a real incident. Interviewers often follow up on Plug'n'Play, so be ready to say what `.pnp.cjs` does.

---

## 11. Try This Today

About 20 minutes on any machine with Node.js, or in a free GitHub Codespace.

- **Set up Yarn 4:** `npm install -g corepack && corepack enable`, then `mkdir yarn-lab && cd yarn-lab && yarn init -2`.
- **Look around:** `yarn add express`, then notice there is no `node_modules`, only `.pnp.cjs` and `yarn.lock`.
- **Catch an undeclared import:** write `require("debug")` in a file and run it with `yarn node file.js`. Read the error.
- **Break the lock:** add `"ms": "^2.1.3"` to package.json by hand and run `yarn install --immutable` to see YN0028.
- **Switch linkers:** add `nodeLinker: node-modules` to `.yarnrc.yml`, run `yarn install`, and compare the folders.

---

## 12. Key Takeaways

- There are two Yarns: Classic 1.22, frozen, and Yarn 4, current. The yarn package on npm still installs Classic.
- Pin Yarn per project with the packageManager field and Corepack.
- Plug'n'Play replaces node_modules with a .pnp.cjs map and catches undeclared imports; node-modules is still available.
- In CI use yarn install --immutable and cache the Yarn cache folder keyed on yarn.lock.
- Current Yarn 4 releases skip dependency install scripts by default; allow the ones you need by name and keep an age gate.
- Next up is **pip**, which moves from JavaScript to Python and shows how the same lock and cache ideas apply to requirements files.
