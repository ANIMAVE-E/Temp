# pnpm

*CI/CD › Build Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-pnpm

Aarav looked after CI for a B2B SaaS company in Gurugram. Five frontend projects lived in one repository: three Next.js apps and two shared libraries. Every pull request triggered eight parallel jobs on two self hosted runners, which were EC2 instances with 100 GB disks. Each job ran `npm install` in its own workspace, and each workspace held its own 1.1 GB `node_modules`, mostly the same packages copied again and again.

Twice a week a runner disk filled up, jobs failed with `ENOSPC: no space left on device`, and someone had to log in and clean old workspaces by hand. Installs took about 3 minutes 30 seconds per job. Then a production build of the admin app broke after an unrelated upgrade. The app had been importing a date helper it never declared in its own `package.json`. It only worked because npm had hoisted that package to the top of `node_modules`, and the upgrade quietly removed it.

Aarav moved the repository to **pnpm**. This lesson shows what changed and why.

![Map of this topic. A black header node reads pnpm and points to six parts. One shared store, each file saved once. Workspaces and filters, build what changed. Strict node_modules, no phantom dependencies. Safety and Docker, scripts and release age. pnpm in CI, frozen lock and cached store. Interview questions, what they really ask.](../images/ci-cd-pnpm/1796024648087-932209162.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What pnpm Actually Is

> 💡 **In one line**
> 
> pnpm is a Node.js package manager that reads the same package.json as npm but keeps every package file once in a shared content addressable store, links those files into each project instead of copying them, and builds a strict node_modules where code can only use the dependencies it declares.

The name stands for performant npm. Your `package.json` and scripts stay the same. What changes is the lock file, which becomes `pnpm-lock.yaml`, and the way packages land on disk.

As of late 2026, pnpm 12 is the current release line. It ships as a native executable, so pnpm itself no longer needs Node.js to run, although your project still needs a runtime to execute its code.

---

## 2. The Store, the Links and the Strictness

npm gives each project its own full copy of every package. pnpm downloads each package version once, stores its files by content hash in one store per machine, and then links them into projects.

![How pnpm lays out packages, top to bottom. A black node, registry, tarball downloaded once, feeds a yellow node, content addressable store at ~/.local/share/pnpm/store/v11. The store connects by hard links to two white nodes, project A virtual store and project B virtual store, both at node_modules/.pnpm. Each virtual store connects by a symlink to node_modules/express, which holds only direct dependencies, and both point at the same files on disk.](../images/ci-cd-pnpm/1796024649116-83779086.png)

*One copy in the store, hard links into each project, symlinks for the names your code imports.*

- **Content addressable store:** on Linux the default is `~/.local/share/pnpm/store/v11`. Run `pnpm store path` to see it. If ten projects use express 5.3.0, its files exist once.
- **Hard links:** a hard link is a second name for the same file on disk, so a project gets the files without using more space. This only works when the store and the project are on the same disk.
- **Virtual store:** `node_modules/.pnpm` holds every package in a folder named like `express@5.3.0`, with its own dependencies linked next to it.
- **Top level node_modules:** contains symlinks only for your direct dependencies. Nothing else is visible to your code.

That last point fixes Aarav's admin app bug. With npm's flat layout, the code can `require` any package that happens to be hoisted, even one it never declared. That is a **phantom dependency**. Under pnpm the same import fails immediately on the developer laptop, long before production.

```plaintext
Error: Cannot find module 'date-fns'
Require stack:
- /home/aarav/saas/apps/admin/src/lib/format.js
```

*What the admin app printed under pnpm. The fix is one line: pnpm add date-fns inside apps/admin.*

---

## 3. Installing pnpm and the Everyday Commands

On a laptop, the simplest route is `npm install -g pnpm` or the standalone script from pnpm.io. Then pin the version in `package.json` so every machine and every runner uses the same one.

```json
{
  "name": "saas-frontend",
  "private": true,
  "packageManager": "pnpm@12.23.0"
}
```

*Root package.json. pnpm switches to the pinned version automatically on first use.*

> **Note**
> 
> Older guides say to run corepack enable. Node.js stopped bundling Corepack from version 25, and the pnpm docs now recommend installing pnpm directly instead of through Corepack.

Moving from npm is mostly a change of verbs.

| Task | npm | pnpm |
|---|---|---|
| Install everything | npm install | pnpm install |
| Add a runtime package | npm install express | pnpm add express |
| Add a dev tool | npm install -D vitest | pnpm add -D vitest |
| Strict install for CI | npm ci | pnpm install --frozen-lockfile, or pnpm ci |
| Run a script | npm run build | pnpm build |
| Run a one off tool | npx create-next-app | pnpm dlx create-next-app |
| Why is this package here? | npm explain ms | pnpm why ms |
| Convert an npm lock | Not needed | pnpm import |

`pnpm import` reads an existing `package-lock.json` and writes a matching `pnpm-lock.yaml`, so a migration keeps the versions you already tested.

---

## 4. pnpm in a GitHub Actions Pipeline

pnpm publishes its own action, `pnpm/setup`, which installs pnpm, installs the Node.js runtime and caches the store in one step.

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
        with:
          fetch-depth: 0
      - uses: pnpm/setup@v3
        with:
          runtime: node@24
          cache: true
          install: false
      - run: pnpm install --frozen-lockfile
      - run: pnpm --filter "...[origin/main]" run build
      - run: pnpm --filter "...[origin/main]" test
```

*.github/workflows/ci.yml*

- **runtime: node@24:** pnpm installs Node.js 24, so no separate `actions/setup-node` step is needed.
- **cache: true:** saves and restores the pnpm store between runs.
- **install: false:** the action would normally run `pnpm install` itself. Turning it off keeps the install visible as its own step.
- **--frozen-lockfile:** fails if `pnpm-lock.yaml` does not match `package.json`. pnpm turns this on automatically when it detects CI, but writing it makes the intent obvious.

If your team prefers the older pair, `pnpm/action-setup` followed by `actions/setup-node` with `cache: pnpm` still works. With a warm cache, the install step on a GitHub hosted Ubuntu runner looks like this; your numbers will differ.

```plaintext
Lockfile is up to date, resolution step is skipped
Packages: +842
++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
Progress: resolved 842, reused 842, downloaded 0, added 842, done
Done in 6.8s using pnpm v12.23.0
```

*reused 842, downloaded 0* means every package came from the restored store. When a developer forgets to commit the lock file, the same step fails like this, with exit code 1.

```plaintext
Error: ERR_PNPM_OUTDATED_LOCKFILE

  × installing dependencies
  ╰─▶ Cannot install with "frozen-lockfile" because pnpm-lock.yaml is not up to date with package.json.

        Failure reason:
        specifiers in the lockfile don't match specifiers in package.json:
      * in importers["apps/web"]:
      * 1 dependency was added: zod@^4.1.0
```

---

## 5. Workspaces, Filters and Safety Settings

A pnpm workspace is a repository with several packages and one lock file. It is declared in `pnpm-workspace.yaml` at the root, which is also where pnpm keeps project settings. Since pnpm 11, `.npmrc` holds only registry and auth settings.

```yaml
packages:
  - "apps/*"
  - "packages/*"

allowBuilds:
  esbuild: true
  sharp: true

minimumReleaseAge: 1440
```

*pnpm-workspace.yaml at the repository root.*

- **packages:** folders that are workspace packages. An app depends on a library with `"@saas/ui": "workspace:*"`, which always links the local copy.
- **allowBuilds:** pnpm does not run dependency install scripts unless the package is listed here. esbuild and sharp need their scripts to fetch native binaries, so they are allowed. Any other package with a build script fails the install until someone reviews it with `pnpm approve-builds`.
- **minimumReleaseAge:** in minutes. pnpm will not install a version published less than a day ago. 1440 is already the default since pnpm 11; writing it down documents the decision.

Filters are what make workspaces fast in CI. `--filter "...[origin/main]"` selects every package changed since `origin/main`, plus every package that depends on them.

![How a filter picks packages, top to bottom. A black node, pull request changes packages/ui, leads to a yellow node, pnpm --filter with three dots and origin/main in square brackets. It selects packages/ui because it changed, and apps/web because it depends on ui, both white. apps/admin, in grey, has no link to ui and is skipped. The two selected packages lead to a black node, build and test, 2 of 5 packages.](../images/ci-cd-pnpm/1796024650134-997328760.png)

*A pull request that touches one library builds that library and its dependents, not the whole repository.*

> 💡 **Why Aarav cared about release age**
> 
> In September 2025 several popular npm packages had malicious versions published for a few hours before they were pulled. A one day release age, an allow list for install scripts and a frozen lock file mean a compromised version usually never reaches a runner at all.

---

## 6. pnpm in Docker

pnpm publishes an official image, `ghcr.io/pnpm/pnpm`, based on Debian slim with the pnpm binary and no Node.js. You choose the runtime yourself. Hard links cannot cross from the host into a build, so the pnpm docs recommend a BuildKit cache mount for the store.

```dockerfile
FROM ghcr.io/pnpm/pnpm:12 AS base
RUN pnpm runtime set node 24 -g
WORKDIR /app
COPY . .

FROM base AS prod-deps
RUN --mount=type=cache,id=pnpm,target=/var/cache/pnpm \
    pnpm install --store-dir /var/cache/pnpm --prod --frozen-lockfile

FROM base AS build
RUN --mount=type=cache,id=pnpm,target=/var/cache/pnpm \
    pnpm install --store-dir /var/cache/pnpm --frozen-lockfile
RUN pnpm run build

FROM base
COPY --from=prod-deps /app/node_modules /app/node_modules
COPY --from=build /app/dist /app/dist
EXPOSE 8000
CMD ["pnpm", "start"]
```

*Dockerfile for a single app, following the pattern in the pnpm docs.*

- **--mount=type=cache:** keeps the store between builds on the same builder without baking it into a layer.
- **prod-deps stage:** `--prod` skips devDependencies, so the final image carries only runtime packages.
- **build stage:** installs everything, including TypeScript and bundlers, and produces `dist`.

---

## 7. Aarav's Runners, Fixed Properly

1. **Pin pnpm:** added `"packageManager": "pnpm@12.23.0"` to the root `package.json`.
2. **Convert the lock:** ran `pnpm import`, then `pnpm install`, and deleted `package-lock.json` in the same pull request.
3. **Fix phantom imports:** the first install surfaced three undeclared packages, including the date helper; each was added to the app that used it.
4. **Declare the workspace:** wrote `pnpm-workspace.yaml` with packages, allowBuilds and release age.
5. **Rewrite CI:** `pnpm/setup` with the store cache, a frozen install, and filtered build and test steps.
6. **Point the runners at one store:** every job on a runner now shares a single store on the same disk as the workspaces.

Disk use on each runner fell from about 64 GB to 11 GB, and the ENOSPC failures stopped. The install step dropped from 3 minutes 30 seconds to about 35 seconds, and a pull request touching one app now builds two or three packages instead of five. The admin app bug cannot come back, because an undeclared import fails on the first run.

---

## 8. Common Myths

**✅ Pros**

- Reality: pnpm reads the same package.json and runs the same scripts, so most projects move in an afternoon.
- Reality: hard links mean ten projects share one copy of each file, not ten.
- Reality: build errors after switching usually expose real undeclared dependencies that were always a risk.
- Reality: pnpm is used well beyond monorepos; single apps benefit from the store and strictness too.

**❌ Cons**

- Myth: switching to pnpm means rewriting package.json and every script.
- Myth: symlinks and links make node_modules bigger.
- Myth: pnpm breaks packages that worked fine under npm.
- Myth: pnpm is only worth it for huge monorepos.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping both lock files | npm and pnpm resolve different trees | Delete package-lock.json after pnpm import |
| Putting settings in .npmrc | pnpm 11 and later ignore them | Move them to pnpm-workspace.yaml |
| Store on a different disk | Hard links fail and pnpm copies files | Keep the store on the same disk as projects |
| Allowing every build script | A compromised package runs code on the runner | List only needed packages in allowBuilds |
| Different pnpm versions per machine | Lock file churn and CI errors | Pin packageManager in package.json |
| Forgetting pnpm-workspace.yaml in Docker COPY | Settings are missing and a frozen install fails | Copy it with package.json and the lock |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How is pnpm different from npm? | Shared content addressable store, hard links, symlinked strict node_modules, pnpm-lock.yaml |
| What is a phantom dependency? | Code using a package it never declared, which works only because of hoisting |
| Why does pnpm save disk space? | Each file stored once by hash and hard linked into projects |
| What is the CI install command? | pnpm install --frozen-lockfile or pnpm ci; frozen is automatic in CI |
| How do you build only changed packages? | pnpm --filter "...[origin/main]" with full git history |
| How does pnpm reduce supply chain risk? | allowBuilds for install scripts, minimumReleaseAge, frozen lock |

#### A weak answer and a strong one

> pnpm is a faster npm that uses less disk space.

> pnpm keeps one copy of each package file in a content addressable store and hard links it into every project, so ten projects do not mean ten copies. Its node_modules exposes only declared dependencies through symlinks, which catches phantom dependencies. In our monorepo we moved CI to pnpm with a cached store and filtered builds, and runner disk use fell from 64 GB to 11 GB.

The strong answer names the mechanism, the strictness benefit and a measured result. Expect a follow up on hard links versus symlinks, so be ready to say which one holds the files and which one only points.

---

## 11. Try This Today

About 20 minutes on any machine with Node.js, or a free GitHub Codespace.

- **Install pnpm:** `npm install -g pnpm`, then `pnpm --version`.
- **Two projects, one store:** create two folders, run `pnpm init` and `pnpm add express` in each, and watch the second install report *reused* instead of *downloaded*.
- **Find the store:** run `pnpm store path`, then `ls node_modules/.pnpm` to see the virtual store.
- **Catch a phantom:** in one project write `require("debug")` in a file and run it with node. debug is a dependency of express, but not yours, so it fails.
- **Break the lock:** add a dependency to `package.json` by hand and run `CI=true pnpm install` to see ERR_PNPM_OUTDATED_LOCKFILE.

---

## 12. Key Takeaways

- pnpm uses the same package.json as npm but stores each package file once and hard links it into projects.
- Its node_modules exposes only declared dependencies, so phantom dependencies fail early.
- Pin the version with packageManager and install pnpm directly; Corepack is no longer bundled with new Node.js releases.
- In CI, use a frozen install, cache the store and use --filter to build only what changed.
- Project settings live in pnpm-workspace.yaml; allowBuilds and minimumReleaseAge protect the supply chain.
- Next up is **yarn**, the third major Node.js package manager, with its own lock file, Plug'n'Play mode and workspace tools.
