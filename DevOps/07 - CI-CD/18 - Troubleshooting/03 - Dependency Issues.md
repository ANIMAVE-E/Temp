# Dependency Issues

*CI/CD › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-dependency-issues

Yuvan was one of three DevOps engineers at a logistics SaaS company in Chennai. On a Monday at 10 AM, every one of the 22 frontend and Node.js pipelines turned red at once. Nobody had merged anything since Friday. The error said `formatAxis is not a function`, in code nobody on the team had written.

A customer was waiting for a hotfix to their shipment tracking page, and 40 developers could not merge anything. It took Yuvan almost three hours to find the cause. The repo had `package-lock.json` in `.gitignore`, and the pipeline ran `npm install`. Over the weekend, a small open source package deep in the tree, call it `axis-format`, published version 4.3.0 with a renamed function. Every fresh build pulled it in automatically.

The code had not changed. The dependencies had. This lesson covers how to read these failures fast and how Yuvan made sure a stranger's release could never break the Monday build again.

![Map of this topic. A black header node, Dependency Issues, points to a dashed box of six parts. Ranges and lockfiles: how versions get picked. Registries and auth: 401 errors, outages and rate limits. Reading the error: npm ls and npm explain. Safe updates: Dependabot and grouped pull requests. Peer conflicts: ERESOLVE explained. Interview questions: what they really ask.](../images/ci-cd-dependency-issues/1796023369639-987617604.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Dependency Issue Is

> 💡 **In one line**
> 
> A dependency issue is a pipeline failure caused not by your code but by the packages your code relies on: a version that changed, two packages that disagree, or a registry the runner cannot reach or log in to.

A modern Node.js service lists maybe 40 packages in `package.json`, but those pull in their own dependencies, called **transitive dependencies**. A typical `node_modules` folder holds 800 to 1,500 packages. You chose 40 of them. Strangers maintain the rest.

Dependency failures in CI usually fall into four groups: the resolved version changed, versions conflict, the registry is unreachable or refuses you, or the runtime itself is wrong, such as Node 18 where the project needs Node 24.

---

## 2. How a Version Gets Picked: Ranges and Lockfiles

npm uses **semantic versioning**: MAJOR.MINOR.PATCH. In `package.json` you usually write a range, not an exact version.

| Range in package.json | What it allows | Example matches for 4.2.0 |
|---|---|---|
| `4.2.0` | Exactly that version | 4.2.0 only |
| `~4.2.0` | Patch updates | 4.2.1, 4.2.9, but not 4.3.0 |
| `^4.2.0` | Minor and patch updates (npm default) | 4.3.0, 4.9.2, but not 5.0.0 |
| `*` or `latest` | Anything | Even 5.0.0 with breaking changes |

Semver is a promise, not a guarantee. A maintainer can break things in a minor release by mistake, exactly as `axis-format` 4.3.0 did. That is why the **lockfile** exists. `package-lock.json` records the exact version and integrity hash of every package in the tree, including transitive ones.

![Version resolution flow from top to bottom. package.json asks for axis-format with the range caret 4.2.0. A yellow decision asks whether the lockfile is committed. If yes, npm ci installs 4.2.1 exactly, leading to a black node: the same tree every single build. If no, npm install picks the newest 4.x, leading to a grey node: the tree drifts and 4.3.0 breaks the build.](../images/ci-cd-dependency-issues/1796023371022-288594974.png)

*The range says what is allowed. The lockfile says what is actually installed.*

---

## 3. Reading the Error: Who Pulled This Package In?

When a build breaks inside a package you never installed, first find out which of your direct dependencies brought it in. Run these on the failing commit with a fresh install.

```bash
npm ls axis-format
npm explain axis-format
```

*`npm ls` prints the path from your project to the package. `npm explain` (alias `npm why`) shows which range requested it.*

On the CI runner, the output looked like this. Your package names will differ.

```plaintext
fleet-web@1.8.0 /home/runner/work/fleet-web/fleet-web
└─┬ @fleet/report-kit@3.1.0
  └── axis-format@4.3.0

axis-format@4.3.0
node_modules/axis-format
  axis-format@"^4.2.0" from @fleet/report-kit@3.1.0
  node_modules/@fleet/report-kit
    @fleet/report-kit@"^3.1.0" from the root project
```

Now the story is clear. The internal `report-kit` package asked for `^4.2.0`, the range allowed 4.3.0, and nothing pinned it. Compare against the last green build: if its log shows 4.2.1, you have found the change.

#### A quick fix while you work on the real one

If you need the pipeline green within minutes, npm lets the root project force a transitive version with `overrides`.

```json
{
  "name": "fleet-web",
  "version": "1.8.0",
  "overrides": {
    "axis-format": "4.2.1"
  }
}
```

*package.json, trimmed to the relevant fields. Remove the override once the upstream code is fixed.*

---

## 4. Lockfiles and Strict Installs

A committed lockfile only helps if CI respects it. `npm install` may update the lockfile when `package.json` and the lockfile disagree. `npm ci` never does. It deletes `node_modules`, installs exactly what the lockfile says, and fails loudly if the two files are out of sync.

```plaintext
npm error code EUSAGE
npm error
npm error `npm ci` can only install packages when your package.json and package-lock.json or npm-shrinkwrap.json are in sync. Please update your lock file with `npm install` before continuing.
npm error
npm error Missing: axis-format@4.2.1 from lock file
```

*npm 10 output when a developer edited package.json but did not commit the updated lockfile.*

This error is a good thing. It means someone forgot to commit the lockfile, and CI refused to guess. The fix is to run `npm install` locally and commit both files together. Every ecosystem has the same idea.

| Ecosystem | Lockfile | Strict install for CI |
|---|---|---|
| npm | package-lock.json | `npm ci` |
| pnpm | pnpm-lock.yaml | `pnpm install --frozen-lockfile` |
| Yarn (modern) | yarn.lock | `yarn install --immutable` |
| pip with pip-tools | requirements.txt from pip-compile | `pip install --require-hashes -r requirements.txt` |
| Go modules | go.sum | `go mod download` then `go mod verify` |

---

## 5. Peer Dependency Conflicts

Some packages, like React component libraries, declare **peer dependencies**: they expect you to provide a compatible version yourself. Since npm 7, npm installs peers automatically and stops when two requirements cannot both be met.

```plaintext
npm error code ERESOLVE
npm error ERESOLVE unable to resolve dependency tree
npm error
npm error While resolving: fleet-web@1.8.0
npm error Found: react@18.3.1
npm error node_modules/react
npm error   react@"^18.3.1" from the root project
npm error
npm error Could not resolve dependency:
npm error peer react@"^19.0.0" from map-widget@5.0.0
```

*A developer tried to add map-widget 5, which only supports React 19, to an app on React 18.*

The tempting fix is `npm install --legacy-peer-deps`. It makes the error go away by ignoring peers, which can leave you with a library running against a React version it was never tested with. Better options are to install the last version that supports your React, for example `npm install map-widget@4`, or to plan the React upgrade properly.

---

## 6. Registries, Authentication and Rate Limits

Some failures have nothing to do with versions. The runner simply cannot download packages.

- **401 or 403 from a private registry:** `npm error code E401` usually means the token is missing, expired or not passed to the step that runs `npm ci`.
- **Rate limits:** Docker Hub limits unauthenticated pulls, and the error reads `toomanyrequests: You have reached your unauthenticated pull rate limit`. Log in, or use a mirror such as an Amazon ECR pull through cache rule.
- **Registry outage or timeout:** `ETIMEDOUT` or 5xx errors from the registry. A dependency cache or internal proxy registry like JFrog Artifactory, Sonatype Nexus or AWS CodeArtifact keeps builds working.
- **Wrong runtime:** the project needs Node 24 but the runner has an older default. Pin it in `.nvmrc` and read it in the workflow.

Here is the workflow Yuvan rolled out to all 22 repos. Internal `@fleet` packages come from GitHub Packages, and everything else from the public npm registry.

```yaml
name: build

on:
  pull_request:
  push:
    branches: [main]

permissions:
  contents: read
  packages: read

jobs:
  build:
    runs-on: ubuntu-24.04
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-node@v4
        with:
          node-version-file: .nvmrc
          cache: npm
          registry-url: https://npm.pkg.github.com
          scope: "@fleet"
      - run: npm ci
        env:
          NODE_AUTH_TOKEN: ${{ secrets.GITHUB_TOKEN }}
      - run: npm run build
      - run: npm test
```

*.github/workflows/build.yml*

- **`permissions: packages: read`:** lets the built in `GITHUB_TOKEN` read internal packages, with nothing extra.
- **`node-version-file: .nvmrc`:** uses the same Node version developers use locally, kept in one file.
- **`cache: npm`:** caches the npm download cache, keyed on the lockfile hash, so repeat builds download less.
- **`registry-url` and `scope`:** write an `.npmrc` that sends only `@fleet` packages to GitHub Packages with the token.

![CI dependency flow from top to bottom. Checkout with package-lock.json. Then setup-node, with Node from .nvmrc and the npm cache. Then a yellow npm ci node installing exact lockfile versions. npm ci pulls from two places side by side: a private registry for the @fleet scope using a token, and the public npm registry for everything else. Both lead to a black node: build and test, with the same tree every run.](../images/ci-cd-dependency-issues/1796023372026-315978395.png)

*Pinned runtime, exact versions, and a known place for every package.*

---

## 7. Updating Safely, and Yuvan's Fix

A lockfile freezes the tree, but frozen forever means missed security fixes. The answer is to update on purpose, through pull requests that run the full pipeline. Dependabot does this with a small config file.

```yaml
version: 2
updates:
  - package-ecosystem: npm
    directory: /
    schedule:
      interval: weekly
    open-pull-requests-limit: 5
    groups:
      minor-and-patch:
        update-types: [minor, patch]
```

*.github/dependabot.yml groups minor and patch bumps into one weekly pull request.*

> 💡 **The real shift**
> 
> Before, the newest version of every package arrived silently on every build, and the first sign was a red pipeline. After, new versions arrive as a pull request with its own test run, and the team decides when to take them.

Yuvan's rollout took two days across the 22 repos.

1. **Commit the lockfile:** remove `package-lock.json` from `.gitignore` and commit it in every repo.
2. **Switch to strict installs:** replace `npm install` with `npm ci` in every workflow.
3. **Pin the runtime:** add an `.nvmrc` with `24` and read it through `node-version-file`.
4. **Pin the bad package:** add an `overrides` entry for `axis-format` 4.2.1 until `report-kit` was updated.
5. **Update on purpose:** enable Dependabot with weekly grouped pull requests.
6. **Write it down:** a runbook page starting with `npm ls` and a comparison against the last green build.

A month later, `axis-format` released 4.4.0 with another change. This time it showed up as one Dependabot pull request with a red check, on a Tuesday afternoon. Nobody else even noticed. A three hour, 40 developer outage had become a ten minute review.

---

## 8. Common Myths

**✅ Pros**

- Reality: lockfiles belong in the repo for applications, so every build installs the same tree.
- Reality: semver is a promise from maintainers, and minor releases do sometimes break things.
- Reality: ERESOLVE is telling you about a real incompatibility worth reading.
- Reality: pinned dependencies still need regular, tested updates for security fixes.

**❌ Cons**

- Myth: lockfiles are generated noise and should be gitignored.
- Myth: a caret range only brings in safe, compatible updates.
- Myth: --legacy-peer-deps is the standard fix for install errors.
- Myth: once everything is pinned, you never need to touch it again.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Ignoring package-lock.json in git | Every build resolves a different tree | Commit the lockfile with every package.json change |
| Running npm install in CI | CI can quietly rewrite versions | Use npm ci, or the strict install of your tool |
| Deleting the lockfile to fix a conflict | Hundreds of versions change at once | Resolve the conflict, then run npm install |
| Reaching for --legacy-peer-deps first | Libraries run on untested versions | Pick a compatible version or plan the upgrade |
| Hardcoding registry tokens in .npmrc | Secrets leak through git history | Read tokens from CI secrets as environment variables |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Build broke with no code change. Why? | A transitive dependency or base image changed; compare resolved versions with the last green build |
| npm install vs npm ci? | npm ci uses the lockfile exactly, fails if out of sync, starts from a clean node_modules |
| What does ^4.2.0 allow? | Any 4.x.x from 4.2.0 up, not 5.0.0 |
| How do you handle an ERESOLVE error? | Read which peer conflicts, choose a compatible version, avoid --legacy-peer-deps as a habit |
| How do you keep dependencies current safely? | Lockfile plus Dependabot or Renovate pull requests that run the full pipeline |

#### A weak answer and a strong one

> When npm install fails I delete node_modules and package-lock.json and run npm install again, and it usually works.

> First I check what changed in the resolved tree. I run npm ls on the broken package to see which direct dependency pulled it in, and compare versions with the last green build. If a transitive release broke us, I pin it with overrides as a short term fix and raise it upstream. Long term, the lockfile is committed, CI uses npm ci, the Node version comes from .nvmrc, and Dependabot proposes updates as pull requests that must pass the pipeline.

---

## 11. Try This Today

See version drift with your own eyes in about 20 minutes. You only need Node.js and a free GitHub account.

- **Create a project:** run `npm init -y`, then `npm install lodash@4.17.0`. package.json saves the range `^4.17.0`.
- **Watch the drift:** delete `node_modules` and `package-lock.json`, run `npm install`, then `npm ls lodash`. The version jumps to the newest 4.x.
- **Feel npm ci:** edit package.json to add a new dependency without running install, then run `npm ci` and read the EUSAGE error.
- **Push it:** put the project on GitHub, add the dependabot.yml from section 7, and wait for its first pull request.

---

## 12. Key Takeaways

- Most dependency failures come from changed versions, conflicting versions, unreachable registries or the wrong runtime.
- A caret range allows new minor versions; only a committed lockfile makes builds repeatable.
- Use npm ci, or your tool's strict install, in CI, and pin the runtime with .nvmrc.
- npm ls and npm explain show who pulled in a broken package; overrides pin it short term.
- Update through Dependabot or Renovate pull requests so new versions are tested, not surprises.
- Next up is **Cache Issues**, which covers builds that are slow, stale or simply wrong because of what the pipeline cached.
