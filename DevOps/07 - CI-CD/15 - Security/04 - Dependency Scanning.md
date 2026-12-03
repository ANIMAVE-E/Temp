# Dependency Scanning

*CI/CD › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-dependency-scanning

Myra was the only DevOps engineer at a lending startup in Chennai. The team of nine developers had built a loan portal in Node.js and a credit risk engine in Python, and a private bank had agreed to send 4,000 loan applications a month through it. The last step before go live was the bank's security review. Myra expected a few comments about passwords and TLS.

The report came back with 61 known vulnerabilities in third party packages, four of them critical. One critical issue sat in a package called `minimist`, which nobody on the team had ever installed on purpose. The bank paused the launch until every critical and high finding was fixed, and the team spent 15 working days upgrading libraries, retesting and filling in exception forms. The code they had written was fine. The code they had pulled in was not. Myra decided the pipeline would catch this from now on, on every pull request, long before any bank saw it.

![Map of this topic. A black header node called Dependency Scanning points to six parts. What it is, known bugs in libraries. The pipeline gate, fail on high and critical. Transitive risk, code you never chose. Triage and fixes, upgrade, override or accept. The tools, npm audit, pip-audit and Trivy. Interview questions, what they really ask.](../images/ci-cd-dependency-scanning/1796023506204-890562249.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Dependency Scanning Is

> 💡 **In one line**
> 
> Dependency scanning, also called software composition analysis or SCA, compares every open source package your project uses, including the packages those packages pull in, against databases of publicly known vulnerabilities, and reports or blocks the risky ones.

A modern app is mostly other people's code. Myra's loan portal had 23 packages in `package.json`, but `package-lock.json` listed more than 800. Each of those can have a published vulnerability with a CVE or GHSA ID, a severity and, usually, a fixed version.

Dependency scanning does not look for bugs in your own code. That is the job of SAST, the next topic. It answers one narrow question very well: **does any library we ship have a known, published weakness, and is there a fix?**

---

## 2. Why Transitive Dependencies Are the Real Risk

A **direct dependency** is one you added yourself. A **transitive dependency** is one that a direct dependency needs. You never chose it, and you probably never read its changelog. In most projects transitive packages outnumber direct ones by ten times or more.

Myra's `minimist` finding came from the email template library. `npm ls` shows the path.

```bash
npm ls minimist
```

*Shows every route through the tree that brings in a package.*

```plaintext
loan-portal@2.3.0 /home/myra/loan-portal
└─┬ handlebars@4.7.7
  └── minimist@1.2.5
```

The team added `handlebars` for emails. `handlebars` brought `minimist` 1.2.5, which has a critical prototype pollution advisory fixed in 1.2.6. Nobody could have spotted this by reading `package.json`. A scanner reads the lockfile, which records exact versions of everything.

---

## 3. How a Scanner Works

Every SCA tool follows the same basic flow, whatever the language.

![How a dependency scanner works, in two rows. First row: the lockfile with exact versions, then the full tree of direct and transitive packages, then the advisory match against GitHub, OSV and NVD data, highlighted yellow. Second row: the severity policy that asks whether a finding is high or critical, highlighted yellow, then the report with package, CVE and fix version, then the build gate that passes or fails, shown in black.](../images/ci-cd-dependency-scanning/1796023506933-640588153.png)

*The lockfile is the input. Your severity policy decides what the output means.*

- **Input:** a lockfile or manifest: `package-lock.json`, `poetry.lock`, `requirements.txt`, `pom.xml`, `go.sum`, or a built container image.
- **Advisory data:** the GitHub Advisory Database, OSV.dev and the NVD. They map package versions to known vulnerabilities and fixed versions.
- **Severity:** usually CVSS based: critical is 9.0 to 10.0, high is 7.0 to 8.9.
- **Policy:** your rule for what breaks the build, for example fail on high and critical when a fix exists.

---

## 4. The Tools and Their Commands

| Tool | Covers | Cost | Typical command |
|---|---|---|---|
| npm audit | Node.js projects using npm | Free, built into npm | npm audit --omit=dev --audit-level=high |
| pip-audit | Python requirements and environments | Free, open source (PyPA) | pip-audit -r requirements.txt |
| Trivy | Many languages, container images, file systems | Free, open source (Aqua Security) | trivy fs --scanners vuln . |
| OSV-Scanner | Many lockfile formats, uses OSV.dev | Free, open source (Google) | osv-scanner scan source -r . |
| OWASP Dependency-Check | Java and .NET mostly | Free, open source | dependency-check --scan . |
| Dependabot | Alerts and upgrade PRs on GitHub | Free on GitHub | Configured in .github/dependabot.yml |
| Snyk | Many languages, IDE and PR checks | Commercial with a free tier | snyk test |

#### npm audit

```bash
npm audit --omit=dev --audit-level=high
```

*--omit=dev skips packages used only in development. --audit-level=high makes the command exit non zero only for high or critical findings.*

On Myra's laptop before the fix, the output looked like this:

```plaintext
# npm audit report

minimist  <=0.2.3 || 1.0.0 - 1.2.5
Severity: critical
Prototype Pollution in minimist - https://github.com/advisories/GHSA-xvch-5gv4-984h
fix available via `npm audit fix`
node_modules/minimist

1 critical severity vulnerability

To address all issues, run:
  npm audit fix
```

#### pip-audit

```bash
pip-audit -r risk-engine/requirements.txt
```

*Resolves the requirements in a temporary environment and checks them against the PyPI vulnerability feed.*

```plaintext
Found 2 known vulnerabilities in 1 package
Name     Version ID                  Fix Versions
-------- ------- ------------------- ------------
requests 2.31.0  GHSA-9wx4-h78v-vm56 2.32.0
requests 2.31.0  GHSA-9hjg-9r4m-mvj7 2.32.4
```

One upgrade, `requests` to 2.32.4 or later, clears both. Your IDs and versions will differ as new advisories are published.

#### Trivy for everything at once

```bash
trivy fs --scanners vuln --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1 .
```

*Scans every lockfile under the folder. --ignore-unfixed hides findings with no fix yet, and --exit-code 1 fails CI when anything is found.*

```plaintext
package-lock.json (npm)

Total: 1 (HIGH: 0, CRITICAL: 1)

┌──────────┬────────────────┬──────────┬────────┬───────────────────┬───────────────┬──────────────────────────────┐
│ Library  │ Vulnerability  │ Severity │ Status │ Installed Version │ Fixed Version │ Title                        │
├──────────┼────────────────┼──────────┼────────┼───────────────────┼───────────────┼──────────────────────────────┤
│ minimist │ CVE-2021-44906 │ CRITICAL │ fixed  │ 1.2.5             │ 1.2.6, 0.2.4  │ minimist: prototype pollution│
└──────────┴────────────────┴──────────┴────────┴───────────────────┴───────────────┴──────────────────────────────┘
```

---

## 5. Putting the Gate in the Pipeline

Myra's workflow runs three kinds of checks: a review of what a pull request changes, a full audit on every push to `main`, and a weekly scheduled run, because new advisories appear for code that has not changed.

```yaml
name: dependency-scan

on:
  pull_request:
  push:
    branches: [main]
  schedule:
    - cron: "30 3 * * 1"

permissions:
  contents: read

jobs:
  review:
    if: github.event_name == 'pull_request'
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/dependency-review-action@v4
        with:
          fail-on-severity: high

  audit:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
      - run: npm ci --ignore-scripts
      - run: npm audit --omit=dev --audit-level=high
      - run: pipx run pip-audit -r risk-engine/requirements.txt
```

*.github/workflows/dependency-scan.yml. The cron runs every Monday at 03:30 UTC, which is 9 AM in India.*

- **dependency-review-action:** looks only at dependencies the PR adds or changes, so a developer adding a risky package is blocked at review time. It is free on public repositories; private ones need a paid GitHub security plan.
- **npm ci --ignore-scripts:** installs exactly what the lockfile says and skips install scripts, which is safer in CI.
- **schedule:** catches a new advisory on Thursday for a package you merged last month, even if nobody pushes code.

Detection is half the job. The other half is making fixes easy, and Dependabot opens upgrade pull requests on its own.

```yaml
version: 2
updates:
  - package-ecosystem: npm
    directory: /
    schedule:
      interval: weekly
    groups:
      minor-and-patch:
        update-types: [minor, patch]
  - package-ecosystem: pip
    directory: /risk-engine
    schedule:
      interval: weekly
```

*.github/dependabot.yml. Grouping minor and patch updates means one PR a week instead of twenty.*

---

## 6. Triage: What to Do With a Finding

A scanner that fails builds without a clear triage rule just teaches people to ignore it. Myra wrote the rule on one page.

![Triage flow for a dependency finding, top to bottom. A new high or critical finding arrives. First question, highlighted yellow: is a fixed version available? If yes, upgrade or override, rescan, then merge, shown in black. If no, second question, also yellow: is the vulnerable code reachable, or is it known to be exploited in the wild? If yes, mitigate now by replacing the package, patching or blocking the input. If no, accept the risk with an expiry date, an owner and a review date, shown in grey.](../images/ci-cd-dependency-scanning/1796023507596-258556843.png)

*Fix when you can, mitigate when it matters, and never accept a risk forever.*

When the vulnerable package is transitive and the parent has not released an update, npm lets you force a safe version with `overrides` in `package.json`.

```json
{
  "name": "loan-portal",
  "version": "2.3.0",
  "dependencies": {
    "handlebars": "4.7.7"
  },
  "overrides": {
    "minimist": "1.2.8"
  }
}
```

*overrides works in npm 8.3 and later. Yarn calls the same idea resolutions, and pnpm uses pnpm.overrides.*

To decide how urgent a finding is, look beyond the CVSS number. The **CISA Known Exploited Vulnerabilities** catalogue lists flaws attackers are actively using, and **EPSS** scores how likely exploitation is. A critical score in a dev only test helper matters far less than a high score in the library that parses loan documents from the internet.

> **Note**
> 
> Every accepted risk needs a written reason, an owner and an expiry date. Without an expiry, an exception quietly becomes permanent.

---

## 7. Myra's Rollout and the Payoff

Turning on a failing gate across an old codebase on day one blocks every team at once. Myra rolled it out in steps.

1. **Baseline:** run `npm audit`, `pip-audit` and Trivy locally and save the counts: 61 findings, 4 critical, 19 high.
2. **Report only:** add the workflow with `continue-on-error: true` for one week so people see results without being blocked.
3. **Clear the criticals:** upgrade `requests`, override `minimist` and replace one abandoned PDF library.
4. **Gate new risk:** remove `continue-on-error` and turn on `dependency-review-action` so no PR adds a new high or critical.
5. **Automate upgrades:** enable Dependabot with weekly grouped PRs and give one developer a rotating weekly duty to merge them.
6. **Track exceptions:** keep a small file of accepted findings with owner and expiry, reviewed every month.

Three months later the bank ran its quarterly review again. The report showed zero critical and zero high findings, and the only three moderate ones were already listed with owners and dates. The review took one afternoon instead of 15 days.

> 💡 **Scan the image too**
> 
> Your lockfile is not the whole story. The container base image brings OpenSSL, glibc and many other OS packages. Run `trivy image` on the built image as well, or a clean lockfile can still ship a vulnerable system library.

---

## 8. Common Myths

**✅ Pros**

- Reality: most findings sit in transitive packages, so you must scan the full lockfile.
- Reality: new advisories appear daily, so a weekly scheduled scan finds issues in unchanged code.
- Reality: a clear severity and fix available policy keeps the gate strict without blocking every build.
- Reality: scanners only know published vulnerabilities, so they complement code review and SAST.

**❌ Cons**

- Myth: we only use well known packages, so we are safe.
- Myth: if the build passed last month, the same code is still clean.
- Myth: failing on every finding is the most secure setting.
- Myth: a clean scan means the app has no security bugs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Not committing the lockfile | Scans and builds see different versions | Commit package-lock.json or poetry.lock and use npm ci |
| Running npm audit fix --force in CI | Major upgrades land untested and break the app | Review breaking upgrades in a normal PR |
| Failing on low and moderate from day one | Builds stay red and people disable the check | Start with high and critical where a fix exists |
| Scanning only on push | New advisories for old code go unnoticed | Add a weekly scheduled run |
| Exceptions with no end date | Accepted risks stay forever | Owner, reason and expiry on every exception |

---

## 10. Interview Questions on This Topic

Expect these in DevSecOps, platform and senior DevOps interviews.

| Question | What a strong answer includes |
|---|---|
| What is SCA? | Scanning open source dependencies, direct and transitive, against advisory databases |
| Direct vs transitive dependency? | You choose direct ones; transitive ones come with them and often outnumber them |
| How do you fix a vulnerable transitive package? | Upgrade the parent, or use npm overrides or resolutions, then rescan |
| What should fail the build? | High and critical with a fix available; track the rest with owners |
| How do you prioritise hundreds of findings? | Severity, fix availability, reachability, CISA KEV and EPSS, production vs dev only |

#### A weak answer and a strong one

> We run npm audit and fix whatever it shows.

> We scan lockfiles on every PR with dependency-review-action, run npm audit and pip-audit on main, and repeat weekly because advisories appear for unchanged code. The build fails on high and critical with a fix available. For a transitive package I upgrade the parent or use npm overrides. Without a fix, I check reachability and the CISA KEV list, then mitigate or accept with an owner and expiry. We also run Trivy on the container image. This took our critical count from four to zero before a bank audit.

The strong answer covers when scans run, what blocks a build, how fixes happen and how exceptions are controlled, with a real result at the end.

---

## 11. Try This Today

This takes about 30 minutes and needs only Node.js.

- **Create a test project:** `mkdir sca-lab && cd sca-lab && npm init -y && npm install minimist@1.2.5`, an old version with a known critical advisory.
- **Scan it:** run `npm audit` and note each package, severity and advisory link.
- **Trace it:** add `handlebars@4.7.7`, run `npm ls minimist` and notice that handlebars now uses the same vulnerable copy.
- **Fix it:** run `npm install minimist@1.2.8`, then `npm audit` again until it reports zero vulnerabilities.
- **Go further:** push it to a free GitHub repo, add the workflow above and enable Dependabot alerts in the repo's security settings.

---

## 12. Key Takeaways

- Dependency scanning (SCA) checks every open source package against known vulnerability databases.
- Transitive dependencies are the biggest blind spot, so always scan the lockfile.
- Use npm audit, pip-audit, Trivy or OSV-Scanner in CI, plus a weekly scheduled run.
- Fail the build on high and critical findings with a fix, and let Dependabot open the upgrade PRs.
- Triage with fix availability, reachability and known exploitation; every exception needs an owner and expiry.
- Next up is **SAST (Concept)**, which scans your own source code for security bugs that no advisory database will ever list.
