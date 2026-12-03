# Dependency Installation

*CI/CD › CI Pipeline*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-dependency-installation

Pranav was a DevOps engineer at a food delivery startup in Hyderabad with 14 Node.js services. On a Friday evening every pipeline was green. On Monday morning every pipeline was red, even for branches nobody had touched over the weekend. The tests failed with `TypeError: logger.child is not a function`, deep inside a logging library the team had never upgraded.

It took Pranav two and a half hours to find the cause. The `package-lock.json` file was listed in `.gitignore`, and the pipeline ran `npm install`. Over the weekend a dependency of the logging library published a new minor version with a breaking change, and every build picked it up. Meanwhile a payment bug fix sat waiting to deploy, and each install also took about 3 minutes 30 seconds across 120 builds a day. Pranav needed installs that were both repeatable and fast.

![Map of this topic. A black header node reads Dependency Installation and points to six parts. What install does, putting libraries onto the runner. Install commands, npm ci, pip, go and mvn. Lock files, the same versions every run. Cache and registries, fast and reliable. How it works, resolve, fetch and verify. And interview questions, what they really ask.](../images/ci-cd-dependency-installation/1796024301009-238924436.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Dependency Installation Is

> 💡 **In one line**
> 
> Dependency installation is the CI step that reads your project's manifest and lock file and downloads the exact versions of every library the code needs, so the build and tests run against the same set of packages every time.

Almost no project is self contained. A small Node.js API can pull in 800 packages once you count the dependencies of your dependencies, called **transitive dependencies**. A fresh CI runner has none of them, so right after checkout the pipeline must install them.

Two goals pull in different directions here. You want the install to be **repeatable**, meaning Monday's build uses exactly what Friday's build used. You also want it to be **fast**, because this step runs on every single pipeline. Lock files solve the first goal and caching solves the second.

> If two runs of the same commit can install different packages, your pipeline is not testing your code. It is testing the internet.

---

## 2. Manifests and Lock Files

Every ecosystem splits dependencies into two files. The **manifest** says what you want, often with version ranges like `^4.18.0`. The **lock file** records the exact version and checksum of every package that was actually resolved, including transitive ones.

| Ecosystem | Manifest | Lock file | CI install command |
|---|---|---|---|
| npm | package.json | package-lock.json | npm ci |
| pnpm | package.json | pnpm-lock.yaml | pnpm install --frozen-lockfile |
| Yarn (v2 and later) | package.json | yarn.lock | yarn install --immutable |
| Python with uv | pyproject.toml | uv.lock | uv sync --locked |
| Python with pip | requirements.in | requirements.txt with pins and hashes | pip install --require-hashes -r requirements.txt |
| Go | go.mod | go.sum | go mod download |
| Maven | pom.xml | None, versions pinned in pom.xml | mvn -B -ntp dependency:go-offline |

The rule is simple. Commit the lock file, and in CI use the command that installs *from* the lock file and fails if it does not match the manifest. Never let CI quietly create a new lock.

---

## 3. What Happens During an Install

![Flow of an install in two rows. First row: read the manifest and lock files, pick versions exactly as locked, highlighted in yellow, then check the local cache and reuse what exists. Second row: download the rest from the registry or a mirror, verify hashes as an integrity check, also yellow, and finish ready to build with node_modules or a virtual environment, shown in black.](../images/ci-cd-dependency-installation/1796024302599-912681984.png)

*The lock file decides the versions; the cache and registry only decide where the bytes come from.*

- **Resolve:** with a lock file, there is nothing to work out. The tool reads the exact versions instead of asking the registry for the newest match.
- **Fetch:** packages come from the local cache first, then from the registry, such as registry.npmjs.org, PyPI, proxy.golang.org or Maven Central, or from a company mirror.
- **Verify:** each download is checked against the hash recorded in the lock file. A tampered or corrupted package fails here.
- **Install:** files are placed in `node_modules`, a Python virtual environment, the Go module cache or `~/.m2/repository`. Some packages also run install scripts at this point.

---

## 4. Node.js: npm ci, Not npm install

This is the single most important command in this topic. `npm install` may update the lock file when ranges allow newer versions. `npm ci` deletes any existing `node_modules`, installs exactly what the lock file says, and never writes to it.

```bash
node --version
npm --version
npm ci
```

*Print the tool versions first, so the log shows exactly what ran the install.*

On a GitHub hosted Ubuntu 24.04 runner with a cold cache, the output looks like this; your versions, counts and timings will differ.

```plaintext
v24.11.1
11.6.2

added 842 packages, and audited 843 packages in 41s

142 packages are looking for funding
  run `npm fund` for details

found 0 vulnerabilities
```

If someone edits `package.json` but forgets to update the lock file, `npm ci` stops the build instead of guessing:

```plaintext
npm error code EUSAGE
npm error
npm error `npm ci` can only install packages when your package.json and package-lock.json or npm-shrinkwrap.json are in sync. Please update your lock file with `npm install` before continuing.
npm error
npm error Missing: zod@3.25.76 from lock file
```

That failure is a feature. The developer runs `npm install` locally, commits the updated lock file, and the change gets reviewed like any other code.

> **Note**
> 
> Install scripts such as `postinstall` run code from third party packages on your runner, with access to any secrets in that job. Several npm supply chain attacks have spread this way. If your build does not need them, `npm ci --ignore-scripts` turns them off.

---

## 5. Python, Go and Java in CI

#### Python

Install into a virtual environment, never into the system Python. With plain pip, generate a fully pinned file with hashes using pip-tools, then require those hashes in CI.

```bash
python3 -m venv .venv
. .venv/bin/activate
pip install --require-hashes -r requirements.txt
```

*--require-hashes refuses any package whose checksum is missing from the file or does not match it.*

Teams on uv get the same guarantee with one command: `uv sync --locked` installs from `uv.lock` and fails if the lock is out of date with `pyproject.toml`.

#### Go

```bash
go mod download
go mod verify
```

*Download every module in go.sum, then confirm nothing in the module cache was modified.*

```plaintext
all modules verified
```

#### Java with Maven

```bash
mvn -B -ntp dependency:go-offline
```

*-B is batch mode for non interactive runs, and -ntp hides the thousands of download progress lines.*

Maven has no lock file, so pin exact versions in `pom.xml` and avoid version ranges. Gradle projects can enable dependency locking to get a lock file of their own.

---

## 6. Caching and Private Registries

Repeatable is solved. Now for fast. Downloading 842 packages on every run is wasted time when the lock file has not changed. Most setup actions can cache the package manager's download folder for you.

```yaml
name: ci
on:
  pull_request:
  push:
    branches: [main]

permissions:
  contents: read

jobs:
  test:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-node@v5
        with:
          node-version: 24
          cache: npm
      - run: npm ci
      - run: npm test
```

*cache: npm stores the global npm cache (~/.npm), keyed on a hash of package-lock.json.*

![Cache flow. The first row reads left to right: hash the lock file, package-lock.json, then build a cache key from the OS, the tool and the lock hash. A black node asks whether the key is found. On a hit, restore ~/.npm with packages already local, in yellow, and npm ci installs in seconds, also yellow. On a miss, download all packages from the registry, then save the cache for the next run.](../images/ci-cd-dependency-installation/1796024306736-549712579.png)

*A new lock file means a new key, so the cache can never serve stale versions.*

Notice what is cached: the download cache, not `node_modules`. `npm ci` still builds a clean `node_modules` every time, just from local files. On a warm run the setup step logs `Cache restored from key: node-cache-Linux-x64-npm-` followed by the hash.

#### Private packages and mirrors

Companies often publish internal packages to GitHub Packages, AWS CodeArtifact, JFrog Artifactory or Sonatype Nexus, and use the same tool as a mirror of the public registry. The CI job only needs a config file and a token from the secret store.

```plaintext
@foodco:registry=https://npm.pkg.github.com
//npm.pkg.github.com/:_authToken=${NODE_AUTH_TOKEN}
```

*An .npmrc file committed to the repo. npm replaces ${NODE_AUTH_TOKEN} with the environment variable at install time, so no secret is stored in Git.*

> 💡 **Two separate jobs**
> 
> The lock file decides *which* versions you get. The cache and the mirror decide *where* the bytes come from and how fast. Mixing them up is how teams end up caching node_modules and installing yesterday's packages.

---

## 7. Pranav's Pipeline, Fixed Properly

1. **Commit the lock files:** removed `package-lock.json` from `.gitignore` in all 14 services and committed lock files generated from the last green build.
2. **Switch the command:** replaced `npm install` with `npm ci` everywhere, so a mismatched lock now fails loudly.
3. **Pin the runtime:** set `node-version: 24` in `setup-node` instead of whatever the runner image had.
4. **Add caching:** turned on `cache: npm`, keyed on the lock file hash.
5. **Use a mirror:** pointed npm at the company's CodeArtifact repository so a public registry hiccup no longer blocks deploys.
6. **Control upgrades:** enabled Dependabot so version bumps arrive as reviewed pull requests, not as Monday morning surprises.

The logging bug disappeared because the old, working version was locked again. Warm installs dropped from 3 minutes 30 seconds to about 22 seconds. Across 120 builds a day, that saved more than 6 hours of runner time daily, and the payment fix shipped the same afternoon.

---

## 8. Common Myths

**✅ Pros**

- Reality: a committed lock file plus npm ci gives the same tree on every run.
- Reality: caching the download folder is safe and fast; caching node_modules causes subtle bugs.
- Reality: version ranges only stay safe when a lock file freezes them.
- Reality: install scripts run third party code, so treat this step as part of your security surface.

**❌ Cons**

- Myth: lock files are noise and should be ignored in Git.
- Myth: caching node_modules directly is the fastest and best option.
- Myth: semantic versioning means minor updates can never break you.
- Myth: installing packages is harmless, it only copies files.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using npm install in CI | The lock file can drift and builds change without code changes | Use npm ci with a committed lock file |
| Ignoring the lock file in Git | Every runner resolves its own versions | Commit the lock and review its changes |
| pip install into system Python | Conflicts with OS packages and other jobs | Create a virtual environment first |
| Caching node_modules across runs | Stale or wrong platform binaries leak into builds | Cache ~/.npm and let npm ci rebuild |
| Hardcoding registry tokens in .npmrc | The token leaks through the repo | Reference an environment variable from secrets |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| npm install vs npm ci? | ci installs exactly from the lock, fails on mismatch, never writes the lock |
| Why commit lock files? | Repeatable builds, transitive versions frozen, upgrades reviewed |
| How do you speed up installs? | Cache the download folder keyed on the lock hash, use a nearby mirror |
| What is a transitive dependency? | A dependency of your dependency, pinned only by the lock file |
| How do you secure this step? | Hash checks, private mirror, ignore scripts where possible, scoped tokens |

#### A weak answer and a strong one

> We run npm install in the pipeline and it downloads everything from package.json.

> In CI I always install from the lock file: npm ci for Node, uv sync with locked for Python, go mod download plus verify for Go. The lock pins transitive versions and hashes, so the same commit gets the same packages. For speed I cache the package manager's download folder keyed on the lock hash, not node_modules. Once a transitive minor release broke all our builds over a weekend, and committing the lock file and switching to npm ci fixed it for good.

The strong answer separates repeatability from speed and shows the candidate has debugged a real drift problem.

---

## 11. Try This Today

This takes about 25 minutes with Node.js installed locally and a free GitHub account.

- **Create a project:** run `npm init -y` and `npm install express`, then look at how many packages land in `package-lock.json`.
- **Break the sync:** add a new dependency to `package.json` by hand without running install, then run `npm ci` and read the error.
- **Time it:** run `time npm ci` twice and compare the cold and warm timings.
- **Add CI:** push the repo with the workflow from section 6 and compare the install step on the first run and the second run.

---

## 12. Key Takeaways

- Dependency installation puts the exact libraries your code needs onto a fresh runner.
- Manifests say what you want; lock files record exactly what you got, including transitive packages and hashes.
- In CI use lock respecting commands: npm ci, pnpm with a frozen lockfile, uv sync with locked, go mod download.
- Cache the download folder keyed on the lock hash, and use a mirror for speed and reliability.
- Install scripts run third party code, so keep tokens scoped and turn scripts off when the build allows it.
- Next up is **Build Process**, which turns the checked out code and its installed dependencies into a runnable artifact.
