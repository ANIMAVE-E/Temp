# npm

*CI/CD › Build Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-npm

Amaira was the only DevOps engineer at a cloud kitchen startup in Pune. The company ran an orders API in Node.js and a React dashboard for the kitchen staff, and both were built by one GitHub Actions workflow that ran about 38 times a day. One Tuesday morning the main branch went red. Nobody had merged anything since the previous evening, yet the tests that passed at 7 PM were failing at 9 AM.

It took Amaira two hours to find the cause. The workflow ran `npm install`, and someone had added `package-lock.json` to `.gitignore` months earlier because it "caused merge conflicts". So every build resolved fresh versions from the registry. Overnight a small date library deep in the dependency tree had published a new minor version with a changed default, and the order timestamp tests broke. On top of that, the install step took 4 minutes 10 seconds per run, and the Docker image carried every test tool into production at 1.2 GB.

None of this needed a new tool, just npm used the way CI expects.

![Map of this topic. A black header node reads npm and points to six parts. Two files that matter, package.json and the lock. npm in Docker, small images and cached layers. install versus ci, why CI needs npm ci. Registries and safety, tokens, audit and scripts. npm in a pipeline, a real GitHub Actions job. Interview questions, what they really ask.](../images/ci-cd-npm/1796024338158-128668313.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What npm Actually Is

> 💡 **In one line**
> 
> npm is the default package manager for Node.js: it reads the dependencies your project declares in package.json, downloads them from a registry into node_modules, records the exact versions in package-lock.json, and runs the project's scripts such as test and build.

npm comes in three parts. The **CLI** is the `npm` command that ships with every Node.js install. The **registry** at `registry.npmjs.org` holds millions of public packages.

For a DevOps engineer, npm matters because almost every JavaScript or TypeScript project in your pipelines starts with an npm step. Node.js 24 and Node.js 26, the current LTS line, both ship with npm 11. npm 12 came out in July 2026 and you install it separately with `npm install -g npm@12` if your team wants it.

---

## 2. The Two Files That Matter

Every npm project has a `package.json`. Here is a cut down version of Amaira's orders API.

```json
{
  "name": "orders-api",
  "version": "2.4.0",
  "private": true,
  "engines": {
    "node": ">=24"
  },
  "scripts": {
    "lint": "eslint src",
    "pretest": "npm run lint",
    "test": "vitest run",
    "build": "tsc -p tsconfig.json",
    "start": "node dist/server.js"
  },
  "dependencies": {
    "express": "^5.1.0",
    "pg": "~8.16.0"
  },
  "devDependencies": {
    "eslint": "^9.30.0",
    "typescript": "5.9.3",
    "vitest": "^3.2.4"
  }
}
```

*`dependencies` are needed at runtime. `devDependencies` are only needed to lint, test and build.*

- **scripts:** named commands. `npm test` runs `test`, and `npm run build` runs `build`. A script called `pretest` runs automatically before `test`, and `posttest` after it.
- **engines:** documents which Node.js versions the project supports. With the `engine-strict` setting on, npm refuses to install when the versions do not match.

The version strings are **ranges**, not exact versions. That is the root of Amaira's Tuesday problem.

| Range in package.json | What npm may install | Example match |
|---|---|---|
| ^5.1.0 | Any 5.x.x at or above 5.1.0 | 5.3.0, but never 6.0.0 |
| ~8.16.0 | Any 8.16.x at or above 8.16.0 | 8.16.3, but never 8.17.0 |
| 5.9.3 | Exactly that version | 5.9.3 only |
| ^0.4.2 | Any 0.4.x at or above 0.4.2, since 0.x is treated as unstable | 0.4.9, but never 0.5.0 |

`package-lock.json` fixes the problem. It records the exact version, download URL and integrity hash of every package in the tree, including the hundreds of transitive dependencies you never named. Commit it. Always.

---

## 3. npm install Versus npm ci

This is the most important idea in the lesson. Both commands put packages in `node_modules`, but they behave very differently.

|  | npm install | npm ci |
|---|---|---|
| Built for | Developers adding or updating packages | CI servers and Docker builds |
| Needs a lock file | No, it creates one if missing | Yes, it fails without one |
| Can change the lock file | Yes, it may rewrite it | Never |
| If lock and package.json disagree | Quietly updates the lock | Fails with an error |
| Existing node_modules | Reuses and updates it | Deletes it first |
| Install a single package | npm install zod | Not supported |

![Flow of npm ci from top to bottom. A black node, npm ci starts in a fresh CI runner, leads to a yellow check, lock file present, package-lock.json. If no, it goes to stop with EUSAGE, the build fails at once. If yes, a second yellow check asks whether the lock matches package.json with every range satisfied. If no, it stops with EUSAGE, missing from lock file. If yes, it deletes node_modules to start from a clean folder, installs exact versions from the lock with no changes, and ends at a black node, same tree every run, lock file never rewritten.](../images/ci-cd-npm/1796024338936-381850913.png)

*npm ci refuses to guess. Either the lock file is complete and correct, or the build stops.*

When a developer edits `package.json` but forgets to commit the updated lock, `npm ci` catches it. The output below is from npm 11 on a GitHub hosted Ubuntu runner, trimmed to the useful lines.

```bash
npm ci
```

*Run in the project folder. The exit code is 1 when it fails, so the pipeline step goes red.*

```plaintext
npm error code EUSAGE
npm error
npm error `npm ci` can only install packages when your package.json and package-lock.json or npm-shrinkwrap.json are in sync. Please update your lock file with `npm install` before continuing.
npm error
npm error Missing: zod@4.1.12 from lock file
```

The fix happens on the developer laptop, not in CI: run `npm install`, commit the changed `package-lock.json`, push again. When the lock is in sync, a clean run looks like this.

```plaintext
added 412 packages, and audited 413 packages in 9s

87 packages are looking for funding
  run `npm fund` for details

found 0 vulnerabilities
```

---

## 4. npm in a Real Pipeline

Here is the workflow Amaira ended up with. It installs Node.js, restores the npm download cache, installs exactly what the lock says, then runs the checks.

```yaml
name: CI

on:
  pull_request:
  push:
    branches: [main]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v6
      - uses: actions/setup-node@v6
        with:
          node-version: 26
          cache: npm
      - run: npm ci
      - run: npm audit --audit-level=high
      - run: npm test
      - run: npm run build
```

*.github/workflows/ci.yml*

- **cache: npm:** makes `actions/setup-node` save and restore `~/.npm`, the folder of downloaded tarballs, keyed on a hash of `package-lock.json`. It does not cache `node_modules`, and that is on purpose: `npm ci` deletes `node_modules` anyway.
- **npm ci:** rebuilds `node_modules` from the cache in seconds instead of downloading everything again.
- **npm audit --audit-level=high:** checks the installed tree against the GitHub Advisory Database and exits with 1 only for high or critical advisories, so low ones do not block every build.
- **npm test:** runs `pretest` (lint) and then `test`, because of the pre hook in package.json.

With the cache warm, the install step went from 4 minutes 10 seconds to 41 seconds. Across 38 runs a day that is about two hours of runner time saved daily.

---

## 5. npm Inside a Docker Build

The 1.2 GB image had a simple cause: the Dockerfile ran `npm install` and copied everything, so TypeScript, ESLint and Vitest all shipped to production. A multi stage build fixes it.

```dockerfile
FROM node:26-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM node:26-alpine
ENV NODE_ENV=production
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force
COPY --from=build /app/dist ./dist
USER node
EXPOSE 3000
CMD ["node", "dist/server.js"]
```

*Dockerfile*

![Docker build flow in two rows. Top row, left to right: build stage, package files only. Then npm ci, highlighted in yellow, a cached layer. Then npm run build, output in dist. An arrow drops to the second row: runtime stage, npm ci with omit dev, highlighted in yellow, which leads to a black node, final image with dist and production packages.](../images/ci-cd-npm/1796024339887-579748014.png)

*Copying only the package files first means Docker reuses the npm ci layer until the lock file changes.*

- **COPY package files first:** Docker caches each layer. Source code changes on every commit, but the lock file rarely does, so the slow `npm ci` layer is reused most of the time.
- **npm ci --omit=dev:** installs only `dependencies`. The runtime image never sees Vitest or TypeScript.
- **NODE_ENV=production:** set only in the runtime stage. When it is set, npm omits dev dependencies by default, which would break the build stage if you set it there.
- **USER node:** the official Node.js images include a non root user called `node`. Run the app as that user.

```bash
docker build -t orders-api:2.4.0 .
docker image ls orders-api
```

*Build and check the size on your own machine. Numbers below are from Amaira's laptop.*

```plaintext
REPOSITORY   TAG     IMAGE ID       CREATED          SIZE
orders-api   2.4.0   4f2a91c0d7e3   12 seconds ago   214MB
```

---

## 6. Private Registries and Supply Chain Safety

Most companies have internal packages too. npm reads registry settings from a `.npmrc` file in the project folder. Amaira's team kept shared code under a scope on GitHub Packages.

```plaintext
@kitchenlabs:registry=https://npm.pkg.github.com
//npm.pkg.github.com/:_authToken=${NODE_AUTH_TOKEN}
```

*.npmrc committed to the repo. The token itself is never written here; npm reads it from the environment at run time.*

Any package named `@kitchenlabs/something` now comes from GitHub Packages, and everything else still comes from the public registry. In the workflow, pass the token only to the step that needs it: `env: NODE_AUTH_TOKEN: ${{ secrets.GITHUB_TOKEN }}`, with `packages: read` permission on the job.

Packages are code written by strangers, and they run on your runners. In September 2025, malicious versions of popular packages such as chalk and debug were published after a maintainer account was phished. Pipelines that installed during that window pulled them in. A few habits limit the damage.

- **Install from the lock only:** `npm ci` never picks up a version nobody reviewed in a pull request.
- **Watch install scripts:** dependencies can run `preinstall` and `postinstall` scripts. `npm ci --ignore-scripts` skips them. npm 12 goes further and blocks dependency scripts by default unless the root package allows them.
- **Verify signatures:** `npm audit signatures` checks the registry signatures and provenance attestations of what you installed.
- **Publish without long lived tokens:** npm supports trusted publishing from GitHub Actions and GitLab CI/CD using OIDC, so a release job needs no stored npm token.

> 💡 **The rule Amaira wrote on the team wiki**
> 
> Developers run npm install when they want to change dependencies. Machines run npm ci. If a pipeline ever needs npm install to pass, the lock file is wrong, and the fix belongs in a pull request.

---

## 7. Amaira's Pipeline, Fixed Properly

Here is the full sequence Amaira followed over two days.

1. **Bring the lock back:** removed `package-lock.json` from `.gitignore`, ran `npm install` on a clean checkout, ran the tests, and committed the lock.
2. **Pin the broken library:** installed the last good version of the date library with `npm install` and the `--save-exact` flag, which brought back the old behaviour until the team updated the tests for the new default.
3. **Switch CI to npm ci:** replaced `npm install` in every workflow and Dockerfile.
4. **Turn on caching:** added `cache: npm` to `actions/setup-node`.
5. **Split the Dockerfile:** two stages, `--omit=dev` in the runtime stage.
6. **Add a guard:** `npm audit --audit-level=high` in the pipeline, plus Dependabot to open weekly update pull requests so upgrades happen on purpose.

The red builds stopped. Install time dropped from about 4 minutes to 41 seconds, the image shrank from 1.2 GB to 214 MB, and the six production servers pulled a new release in seconds instead of a minute. The next library change will arrive as a Dependabot pull request, not a Tuesday surprise.

---

## 8. Common Myths

**✅ Pros**

- Reality: the lock file is what makes two builds on two machines identical, so it belongs in Git.
- Reality: npm ci is often faster on CI because it skips resolving the tree and installs straight from the lock.
- Reality: a caret range still allows new minor and patch versions, which can and do break things.
- Reality: caching ~/.npm is the documented approach; caching node_modules causes subtle mismatches.

**❌ Cons**

- Myth: package-lock.json is a generated file that should be ignored.
- Myth: npm ci is slower because it deletes node_modules.
- Myth: using ^ in package.json means you only get safe updates.
- Myth: you should cache node_modules between CI runs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running npm install in CI | Builds drift and the lock file changes on the runner | Use npm ci in every pipeline and Dockerfile |
| Ignoring package-lock.json | Every build resolves fresh versions | Commit the lock and review its diff |
| Setting NODE_ENV=production before the build | devDependencies are skipped and the build tool is missing | Set it only in the runtime stage |
| Copying the whole repo before npm ci in Docker | The install layer rebuilds on every code change | Copy package.json and the lock first |
| Writing the token into .npmrc | A secret ends up in Git history | Reference ${NODE_AUTH_TOKEN} and pass it from CI secrets |
| Running npm audit fix --force in CI | It can jump major versions and break the app | Fix advisories in a reviewed pull request |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| npm install vs npm ci? | ci needs the lock, never changes it, fails on mismatch, deletes node_modules first |
| Why commit package-lock.json? | Exact versions and hashes for the whole tree, reproducible builds |
| What does ^1.4.0 allow? | Any 1.x.x from 1.4.0 up, never 2.0.0 |
| How do you speed up npm in CI? | Cache ~/.npm keyed on the lock hash, use npm ci, order Docker layers well |
| How do you keep dev tools out of production images? | Multi stage build with npm ci --omit=dev in the runtime stage |
| How do you reduce npm supply chain risk? | Lock file, npm ci, ignore or allow list install scripts, audit, signatures, trusted publishing |

#### A weak answer and a strong one

> npm ci is just a faster npm install for CI servers.

> npm ci installs exactly what package-lock.json says. It fails if the lock is missing or out of sync with package.json, it deletes node_modules first, and it never rewrites the lock. That makes builds reproducible. At my last job a build broke overnight because CI used npm install with no committed lock, and switching to npm ci with a cached ~/.npm fixed it and cut install time from four minutes to under one.

The strong answer explains the behaviour, the reason, and a real failure it prevents.

---

## 11. Try This Today

This takes about 20 minutes on any machine with Node.js installed, or in a free GitHub Codespace.

- **Create a project:** `mkdir npm-lab && cd npm-lab && npm init -y && npm install express`, then open `package-lock.json` and find the `integrity` field for express.
- **Break the lock:** edit `package.json` by hand and add `"ms": "^2.1.3"` under dependencies. Run `npm ci` and read the EUSAGE error.
- **Fix it properly:** run `npm install`, check `git diff package-lock.json`, then run `npm ci` again and watch it pass.
- **Push it to CI:** put the project in a free public GitHub repository, add the workflow from section 4, and compare the first run with the second, cached one.

---

## 12. Key Takeaways

- npm reads package.json, installs into node_modules and records exact versions in package-lock.json.
- Version ranges like ^ and ~ allow new versions; only the committed lock file makes builds repeatable.
- Use npm install to change dependencies on a laptop and npm ci everywhere else.
- Cache ~/.npm keyed on the lock hash, not node_modules.
- In Docker, copy the package files first and use npm ci --omit=dev in the runtime stage.
- Keep tokens out of .npmrc, watch install scripts, and run npm audit in the pipeline.
- Next up is **pnpm**, which installs the same package.json projects with a shared content addressed store, so CI runners download and copy far less.
