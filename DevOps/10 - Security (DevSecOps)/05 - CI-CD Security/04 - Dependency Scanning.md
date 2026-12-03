# Dependency Scanning

*Security (DevSecOps) › CI/CD Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-dependency-scanning

Kashvi was the only DevOps engineer at an edtech company in Pune that sold live coding classes to about 80,000 students. The product ran as 14 services on AWS: mostly Node.js APIs and a few Python workers that generated certificates and reports. In October a large private bank wanted to buy the platform for 6,000 of its employees. The deal was worth ₹1.2 crore a year, and the bank's security team sent a long questionnaire plus a third party scan report.

The report listed 37 high and critical vulnerabilities, and not one of them was in code the team had written. They were inside open source packages: an old `lodash` pulled in by a PDF library, a vulnerable `form-data` under an HTTP client, a Python `requests` version with a known certificate check bug. Nobody on the team had even heard of half these packages. The bank gave them three weeks. Kashvi spent the first two days just figuring out which service used what, by opening lockfiles one by one in VS Code.

![Map of this topic. A black header box reads Dependency Scanning and points to six parts. The idea, check code you did not write. Transitive risk, the deps of your deps. The tools, npm audit, pip-audit and Trivy. In the pipeline, fail the PR, not prod. Security at work, Kashvi's 37 findings. Interview questions, what they really ask.](../images/security-devsecops-dependency-scanning/1796024271820-234608546.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Dependency Scanning Is

> 💡 **In one line**
> 
> Dependency scanning is the automated check that reads every open source package your application uses, including the packages those packages pull in, and compares each exact version against public vulnerability databases so that known security bugs are caught before the code ships.

A typical Node.js API has 20 to 40 packages in `package.json` but 600 to 1,200 entries in `package-lock.json`. Most of your running code was written by strangers. That is fine, open source is how modern software gets built, but it means a security bug fixed upstream months ago can still be sitting in your production container today.

Dependency scanning is one part of a wider practice called **software composition analysis**, or SCA. Full SCA also covers licences and building a software bill of materials. In this topic we focus on the part every pipeline needs first: finding known vulnerable versions and blocking them.

> Your code review covers the 5% of code you wrote. Dependency scanning covers the other 95%.

---

## 2. Direct and Transitive Dependencies

A **direct** dependency is one you asked for. A **transitive** dependency is one that came along with it. Kashvi's certificate service asked for a PDF library, and that library asked for `lodash`. The team never typed `npm install lodash`, yet it was in production.

```bash
npm ls lodash
```

*`npm ls` shows why a package is installed, walking the tree from your project down to it.*

```plaintext
certificate-api@2.3.0 /home/kashvi/certificate-api
└─┬ pdf-templater@1.8.4
  └── lodash@4.17.20
```

This is why scanning `package.json` alone is not enough. Scanners read the **lockfile**, the file that pins every package in the tree to an exact version. Each ecosystem has one:

| Ecosystem | Manifest you edit | Lockfile the scanner reads |
|---|---|---|
| Node.js | package.json | package-lock.json, yarn.lock or pnpm-lock.yaml |
| Python | pyproject.toml or requirements.in | poetry.lock, uv.lock or a fully pinned requirements.txt |
| Java | pom.xml or build.gradle | The resolved tree from Maven or Gradle |
| Go | go.mod | go.sum |
| Ruby | Gemfile | Gemfile.lock |

> **Note**
> 
> If a Python service uses a requirements.txt with loose versions like requests>=2.20, the scanner has to guess what gets installed. Pin exact versions or use a lockfile, otherwise your scan results and your production image can disagree.

---

## 3. How a Scanner Finds a Vulnerability

Under the hood every dependency scanner does the same job. It does not run your code. It reads names and versions and looks them up.

![A top to bottom chain. The lockfile, package-lock.json or poetry.lock, is read by the scanner, which extracts each name and exact version. These are checked against advisory databases, GitHub Advisories, OSV and NVD, shown in yellow. A version match asks whether, for example, 4.17.20 is inside the bad range. A match becomes a finding with CVE, severity and fixed version. At the bottom a black box is the gate, where a high or critical finding fails the build.](../images/security-devsecops-dependency-scanning/1796024272589-853108734.png)

*A scanner is a lookup engine: exact versions in, known advisories out.*

- **CVE:** a public ID for a vulnerability, such as CVE-2021-23337 for the lodash command injection bug.
- **GHSA:** the GitHub Security Advisory ID. npm audit links to these.
- **OSV:** an open, Google backed vulnerability database and format that merges advisories from many ecosystems. The osv-scanner tool reads it.
- **CVSS score:** a 0 to 10 severity score. 7.0 to 8.9 is high and 9.0 and above is critical.
- **Fixed version:** the first release that contains the fix. No fixed version means you must wait, replace the package or accept the risk.

Because scanners only compare versions, they find *known* vulnerabilities. A brand new bug that nobody has reported yet will not show up. That is why scanning has to run again and again, not once.

---

## 4. The Tools You Will Actually Use

#### npm audit for Node.js

It ships with npm, so there is nothing to install. The output below is from Kashvi's certificate service on a laptop with Node 22; your packages will differ.

```bash
npm audit --omit=dev --audit-level=high
echo "exit code: $?"
```

*`--omit=dev` skips test and build tools that never reach production. `--audit-level=high` makes the command exit with 1 only for high or critical findings.*

```plaintext
# npm audit report

form-data  4.0.0 - 4.0.3
Severity: critical
form-data uses unsafe random function in form-data for choosing boundary - https://github.com/advisories/GHSA-fjxv-7rqg-78g4
fix available via `npm audit fix`
node_modules/form-data

lodash  <4.17.21
Severity: high
Command Injection in lodash - https://github.com/advisories/GHSA-35jh-r3h4-6jhm
fix available via `npm audit fix`
node_modules/lodash

2 vulnerabilities (1 high, 1 critical)

To address all issues, run:
  npm audit fix
exit code: 1
```

`npm audit fix` upgrades within the ranges your `package.json` allows. It never jumps a major version unless you add `--force`, which can break your app, so read the diff before committing.

#### pip-audit for Python

```bash
pip-audit -r worker/requirements.txt
```

*pip-audit is maintained under the Python Packaging Authority and checks against the PyPI advisory data and OSV.*

```plaintext
Found 1 known vulnerability in 1 package
Name     Version ID                  Fix Versions
-------- ------- ------------------- ------------
requests 2.31.0  GHSA-9wx4-h78v-vm56 2.32.0
```

#### One scanner for many languages

When a repo mixes languages, a multi ecosystem scanner saves time. Two free options are common:

```bash
trivy fs --scanners vuln --severity HIGH,CRITICAL --exit-code 1 .
osv-scanner scan source -r .
```

*Trivy by Aqua Security and osv-scanner by Google both walk the folder, find every lockfile and report on all of them in one run.*

| Tool | Languages | Cost | Best for |
|---|---|---|---|
| npm audit | Node.js only | Free, built into npm | Quick checks in Node projects |
| pip-audit | Python only | Free, open source | Python services and workers |
| Trivy | Most ecosystems, plus images and IaC | Free, open source | One tool for many repos and images |
| osv-scanner | Most ecosystems | Free, open source | OSV data, monorepos |
| GitHub Dependabot | Most ecosystems on GitHub | Free on GitHub | Alerts and automatic upgrade PRs |
| Snyk Open Source | Most ecosystems | Free tier, then paid | Fix advice and reachability on paid plans |

---

## 5. Putting the Scan in the Pipeline

A scan that someone runs by hand once a quarter is how Kashvi ended up with 37 findings. The goal is to check on every pull request, so a vulnerable package is blocked when it is added, not discovered months later by a customer.

```yaml
name: dependency-scan

on:
  pull_request:
    branches: [main]

permissions:
  contents: read
  pull-requests: write

jobs:
  scan:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4

      - name: Block new vulnerable dependencies in this PR
        uses: actions/dependency-review-action@v4
        with:
          fail-on-severity: high
          comment-summary-in-pr: on-failure

      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm

      - name: Install exactly what the lockfile says
        run: npm ci

      - name: Audit Node dependencies
        run: npm audit --omit=dev --audit-level=high

      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"

      - name: Audit Python dependencies
        run: |
          pip install pip-audit==2.9.0
          pip-audit -r worker/requirements.txt --strict
```

*.github/workflows/dependency-scan.yml, checked with actionlint.*

- **dependency-review-action:** compares the dependency graph of the PR branch with main and fails only for vulnerable packages *this PR adds*. Old debt does not block new work. It is free on public repositories; private repositories need GitHub's paid code security licence.
- **npm ci:** installs exactly what the lockfile says and fails if package.json and the lockfile disagree, so the scan matches what you ship.
- **npm audit:** checks the whole tree, old debt included. Many teams start this step with `continue-on-error: true` and make it blocking once the backlog is cleared.
- **pip-audit --strict:** fails the step if any requirement cannot be resolved, instead of silently skipping it.

![Two rows of flow. Top row: a PR is opened that adds a package, dependency review in yellow checks only the new risk, then a full audit checks the whole tree. Bottom row continues: Dependabot opens weekly upgrades, a new CVE raises an alert on main, shown in yellow, and the black outcome box reads owner and deadline.](../images/security-devsecops-dependency-scanning/1796024273411-993003975.png)

*PR checks stop new risk. Scheduled updates and alerts catch risk that appears later.*

---

## 6. Keeping Up: Dependabot and Alerts

A package that was clean on Monday can get a CVE on Thursday. Your code did not change, but your risk did. Two things handle this: alerts on the default branch, and automatic upgrade PRs.

```yaml
version: 2
updates:
  - package-ecosystem: "npm"
    directory: "/"
    schedule:
      interval: "weekly"
      day: "monday"
      time: "09:00"
      timezone: "Asia/Kolkata"
    open-pull-requests-limit: 10
    groups:
      minor-and-patch:
        update-types:
          - "minor"
          - "patch"
  - package-ecosystem: "pip"
    directory: "/worker"
    schedule:
      interval: "weekly"
```

*.github/dependabot.yml. Grouping minor and patch updates turns 25 small PRs into one.*

Turn on **Dependabot alerts** and **Dependabot security updates** under the repository's Settings, in the code security section. Security updates open a PR as soon as a fix exists for a vulnerable package, without waiting for Monday.

> 💡 **Triage beats volume**
> 
> A scanner can report 200 findings. Sort them first by whether a fixed version exists, then by whether the package runs in production, then by severity. Teams that also check the CISA Known Exploited Vulnerabilities list and the EPSS score fix the bugs attackers actually use before the rest.

---

## 7. Kashvi's Cleanup, Step by Step

With the tooling in place, the three week deadline became manageable. This is the order Kashvi followed.

1. **Inventory:** ran `trivy fs` on all 14 repos in one shell loop and saved JSON output, so every finding had a service name.
2. **Quick wins:** ran `npm audit fix` on each Node service. This alone closed 22 of the 37 findings with patch upgrades.
3. **Transitive fixes:** for `lodash` under the PDF library, upgraded the library itself. Where upstream had no release yet, added an `overrides` entry in package.json and ran the tests.
4. **Python:** pinned `requests==2.32.3` and rebuilt the worker images.
5. **Gate:** added the workflow above to every repo, blocking only on new high and critical findings.
6. **Stay current:** added dependabot.yml with weekly grouped updates and turned on security updates.

```json
{
  "overrides": {
    "lodash": "4.17.21"
  }
}
```

*An npm override forces every copy of lodash in the tree to one version. Use it as a stopgap and remove it once the parent package catches up.*

Two weeks later the bank's scanner ran again and found zero critical and two medium issues, both with documented reasons. The deal was signed. Six months on, the average time from a CVE being published to the fix reaching production across the 14 services was down to four days.

---

## 8. Common Myths

**✅ Pros**

- Reality: most vulnerable code in a typical app sits in transitive packages you never chose directly.
- Reality: scanners only know published bugs, so they must run on every PR and on a schedule.
- Reality: a dev only package that never ships is lower risk and can be filtered out.
- Reality: blocking only new findings lets teams adopt scanning without stopping all work.

**❌ Cons**

- Myth: we only use a few well known libraries, so we are safe.
- Myth: a clean scan last quarter means we are still clean.
- Myth: every finding is equally urgent and must be fixed today.
- Myth: turning on a scanner means the build will be red forever.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Scanning package.json without a lockfile | Transitive versions are guessed and findings are wrong | Commit lockfiles and install with npm ci |
| Running npm audit fix --force blindly | Major upgrades break the app in production | Upgrade majors in a separate PR with tests |
| Failing builds on every low finding | Developers learn to ignore or bypass the check | Block on high and critical, track the rest |
| Ignoring findings with no expiry | Accepted risks stay accepted for years | Record an owner and a review date for each ignore |
| Scanning only once before release | New CVEs on old packages go unnoticed | Use Dependabot alerts and scheduled scans |

---

## 10. Interview Questions on This Topic

Expect these in DevSecOps and senior DevOps interviews, often as a scenario.

| Question | What a strong answer includes |
|---|---|
| What is dependency scanning? | Lockfile versions checked against advisory databases like OSV and GitHub Advisories |
| Direct vs transitive dependency? | Asked for versus pulled in, and why lockfiles matter |
| Where in CI/CD does it run? | On every PR, plus scheduled scans and alerts on main |
| How do you fix a transitive CVE? | Upgrade the parent, or use overrides or resolutions as a stopgap, then test |
| The scanner shows 300 findings. Now what? | Triage by fix available, production reachability, severity, KEV and EPSS |

#### A weak answer and a strong one

> We run npm audit and fix whatever it shows.

> We scan lockfiles on every pull request. The dependency review action blocks only high and critical issues that the PR introduces, and npm audit and pip-audit check the full tree. Dependabot opens grouped weekly upgrades and security PRs. When a transitive package is vulnerable, I upgrade the parent first and use an npm override only as a stopgap. At my last company this took 37 findings down to zero criticals in two weeks.

The strong answer shows where the check runs, how it avoids blocking all work, how transitive fixes are handled and a real result.

---

## 11. Try This Today

Everything here is free and takes about 30 minutes.

- **Step 1:** clone any old Node.js project of yours, or an archived open source one, and run `npm ci` then `npm audit --omit=dev`.
- **Step 2:** pick one finding and run `npm ls <package>` to see whether it is direct or transitive.
- **Step 3:** install Trivy with Homebrew or the official script and run `trivy fs --scanners vuln .`. Compare its list with npm audit.
- **Step 4:** push the project to a public GitHub repo, add the workflow and dependabot.yml from this lesson, then open a PR that adds `lodash@4.17.20` and watch the check fail.

---

## 12. Key Takeaways

- Dependency scanning checks exact package versions from lockfiles against advisory databases.
- Most risk lives in transitive dependencies, so lockfiles and npm ci are not optional.
- Run it on every PR, block high and critical findings that the PR adds, and clear old debt separately.
- Dependabot alerts and grouped upgrade PRs handle new CVEs on code that has not changed.
- Triage by fix available, production use, severity, KEV and EPSS instead of chasing every finding.
- Next up is **Container Image Scanning**, which extends the same idea to the operating system packages and everything else baked into your Docker images.
