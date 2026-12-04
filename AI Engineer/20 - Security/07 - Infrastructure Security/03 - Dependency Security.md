# Dependency Security

*AI Engineer › Security › Infrastructure Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/security/dependency-security

Secret Rotation covered in the previous lesson protected credentials your own system issues. This lesson covers Dependency Security. It is the practice of checking the third-party packages your project installs for publicly known vulnerabilities and keeping them patched. That code was written by someone else but it runs with the same power as your own code.

![A third-party library your project depends on written and maintained by someone else dependency security checking that library for known vulnerabilities before you trust it your own code protected from weaknesses hidden in code you did not write yourself](../images/dependency-security/1785977692634-325214638.png)

*This is exactly what dependency security provides: checking third-party code your project relies on for known vulnerabilities before trusting it.*

---

## 1. Introduction

### 1.1 What is it?

Dependency Security is the practice of knowing exactly which third-party packages your project uses and checking each exact version against public vulnerability databases. When a match is found you upgrade the package or apply a mitigation before an attacker can use the weakness.

### 1.2 Why does it exist?

A typical AI service written in Python may list ten packages in requirements.txt and still install a hundred or more once every dependency of a dependency is resolved. Each of those packages can contain a bug that lets an attacker read files or run code. These bugs get discovered and published as advisories every week. Dependency Security exists so that a published weakness in code you never wrote does not stay open in your production system.

### 1.3 Why should you learn it?

Many serious breaches started with a known and already patched vulnerability that a company simply had not upgraded. AI projects carry extra risk because they install heavy libraries such as torch and transformers and they often load model files from the internet. Knowing how to scan and patch dependencies is a basic skill every AI engineer is expected to have.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant buys paneer from a dairy. One day the food safety authority recalls a batch from that dairy. The restaurant did nothing wrong but if it keeps serving that batch its customers get sick. A good restaurant writes down which supplier and which batch each ingredient came from. When a recall notice arrives it checks the list and throws out the bad batch the same day.
> 
> Your requirements file is the supplier list. The exact version is the batch number. A vulnerability advisory is the recall notice.

### 2.2 Business problem

> 💡 **Business problem**
> 
> In March 2017 Apache Struts published a fix for a serious remote code execution bug tracked as CVE-2017-5638. Equifax used Struts in a dispute portal and did not apply the patch. Attackers exploited that unpatched portal from May 2017 and the breach exposed personal data of about 147 million people. The fix had been public for about two months. A working dependency scanning and patching process would have flagged that exact version.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Secret Rotation protects credentials that your own system issues. Dependency Security covers a different risk source. It is code you did not write and do not review line by line yet it runs inside your process with full access to your environment variables files and network.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| CVE | Common Vulnerabilities and Exposures. A public ID such as CVE-2025-32434 for one known vulnerability |
| Advisory | A published notice that names the affected package and version range and the fixed version |
| Vulnerability database | A searchable collection of advisories such as OSV.dev or the GitHub Advisory Database |
| Direct dependency | A package you list yourself in requirements.txt or pyproject.toml |
| Transitive dependency | A dependency of a dependency that gets installed without you listing it |
| Lock file | A file that records the exact resolved version of every direct and transitive package |
| CVSS | A 0 to 10 severity score attached to many vulnerabilities |
| SCA | Software Composition Analysis. The general name for tools that scan dependencies |

### 3.2 Fundamental principles

Three principles drive this topic. First you cannot scan what you have not pinned so every build should install from a lock file with exact versions. Second the scan must cover transitive packages because most of your installed code arrives that way. Third the scan must repeat over time because new advisories are published for versions you installed months ago.

![Secret Rotation covered in the previous lesson protecting credentials your own system issues compared with Dependency Security protecting against vulnerabilities in code written by someone else](../images/dependency-security/1785977694530-557451832.png)

*This comparison shows exactly how dependency security addresses a distinct risk source from secret rotation.*

### 3.3 Important components

- An inventory of exact versions produced from a lock file or from the installed environment.
- One or more vulnerability databases such as OSV.dev the PyPI advisory data or the GitHub Advisory Database.
- A scanner that matches each name and version against the affected ranges in those advisories.
- A policy that decides what blocks a build. For example critical and high findings fail the pipeline while low findings create a ticket.
- An update path such as Dependabot or Renovate pull requests so fixes actually get merged.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Resolve the dependency tree and write every exact version to a lock file.
> - Feed that list to a scanner which queries a vulnerability database.
> - For each package compare its version with the affected range of every advisory for that package name.
> - Report each match with the advisory ID and the fixed version and how the package got into the tree.
> - Upgrade to the fixed version or record a mitigation if no fix exists yet. Then scan again to confirm the finding is gone.

### 4.2 Internal processing

Internally a scanner does version range matching. An advisory does not list single versions. It lists ranges such as every version below 2.6.0. The scanner parses your installed version and checks whether it falls inside any affected range. This is why a careful scanner uses a proper version parser. Comparing version strings as text gives wrong answers because the string 2.10.0 sorts before 2.9.0.

![A project adds a third-party library as a new dependency that library getting scanned against a known database of reported vulnerabilities checking if the library contains any known reported security vulnerability the dependency being safe to use as currently versioned if no the vulnerability getting flagged needing an update or real mitigation if yes](../images/dependency-security/1785977696142-796683441.png)

*This flow is exactly the practical process behind checking third-party code for known security vulnerabilities.*

### 4.3 Data flow

Data flows in one direction. The lock file goes into the scanner. The scanner asks the database about each package name and version. Matches come back as findings and the findings go to the developer as a failed check or a pull request. When the database later gains a new advisory a scheduled scan sends a fresh finding for code that is already running in production.

![Why dependency security matters for code you did not write yourself including most real applications depending on far more third-party code than code they wrote directly a vulnerability in a single dependency compromising every project that uses it and extending the security principles covered throughout this course to code outside your own direct control](../images/dependency-security/1785977697773-939269031.png)

*Recognizing these benefits together is exactly why dependency security deserves dedicated ongoing attention beyond your own written code.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a real setup every pull request runs a scanner against the lock file. The scanner compares the result with an up to date vulnerability database. High risk findings fail the build and lower ones are reported for triage. A bot such as Dependabot opens pull requests that bump vulnerable packages to fixed versions and the normal test suite decides whether each bump is safe to merge.

![Every declared dependency in a project getting scanned automatically scan results getting compared against a continuously updated vulnerability database flagged vulnerabilities getting reported for immediate review and update updated patched dependencies closing the known vulnerability before it can be exploited](../images/dependency-security/1785977699481-355151460.png)

*This end-to-end view is exactly how automated scanning catches and closes vulnerabilities in third-party code.*

### 5.2 Component interaction

- Container Security in the next lesson scans the operating system packages inside your image. Those are dependencies too.
- Supply Chain Security later in this module asks a harder question. Is the package you downloaded the real one that the maintainer published?
- CI/CD for LLMs in Deployment & LLMOps is where these scans usually run as a pipeline step.

### 5.3 Scalability considerations

Scanning is cheap. One pip-audit or OSV-Scanner run takes seconds so it can run on every pull request across hundreds of repositories. The real scaling cost is human triage. Large organisations reduce noise by failing builds only on high severity findings and by checking whether a known exploit exists before paging anyone.

### 5.4 Where it fits in production

Dependency scanning shows up in three places. It runs on every pull request to stop new vulnerable packages entering. It runs on a schedule such as every night to catch new advisories for code already deployed. It also runs on the final container image just before release.

---

## 6. Examples

### 6.1 Beginner example

Start by scanning your own project. pip-audit is maintained under the Python Packaging Authority and checks installed packages or a requirements file against known advisories. OSV-Scanner from Google reads lock files for many languages and checks them against OSV.dev.

```bash
pip install pip-audit

pip-audit -r requirements.txt

pip-audit --fix

pip-audit -r requirements.txt -f json -o audit.json

osv-scanner scan source -r .
```

### 6.2 Intermediate example

Next make the scan automatic. The workflow below runs pip-audit on every push and pull request. pip-audit exits with a non-zero code when it finds a known vulnerability so the build fails. The Dependabot file asks GitHub to open weekly pull requests that update pip packages.

```yaml
name: dependency-audit
on:
  push:
  pull_request:
jobs:
  audit:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"
      - run: pip install pip-audit
      - run: pip-audit -r requirements.txt
```

Save the following as .github/dependabot.yml to get weekly update pull requests.

```yaml
version: 2
updates:
  - package-ecosystem: "pip"
    directory: "/"
    schedule:
      interval: "weekly"
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In April 2025 a critical bug tracked as CVE-2025-32434 was published for PyTorch. Many teams loaded checkpoints with `torch.load(path, weights_only=True)` believing that flag made untrusted files safe. The advisory showed that in versions up to 2.5.1 a crafted file could still run code even with that flag. The fix shipped in torch 2.6.0. Teams with scanners got an alert for torch 2.5.1 in their lock file on the day the advisory went live. Teams without one kept loading community checkpoints on a vulnerable version.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below is a small offline scanner. It walks a locked dependency tree and matches each exact version against a hand-picked list of real advisories using proper version range checks. It also reports the path through which each package entered so you can see the difference between direct and transitive findings.

```python
from packaging.specifiers import SpecifierSet
from packaging.version import Version

ADVISORIES = [
    {"id": "CVE-2025-32434", "package": "torch", "affected": ["<2.6.0"], "fixed": "2.6.0"},
    {"id": "CVE-2023-32681", "package": "requests", "affected": ["<2.31.0"], "fixed": "2.31.0"},
    {"id": "CVE-2023-43804", "package": "urllib3", "affected": ["<1.26.17", ">=2.0.0,<2.0.6"], "fixed": "1.26.17 or 2.0.6"},
]

LOCKED = {
    "app": {"version": "1.0.0", "requires": ["requests", "torch", "numpy", "pydantic"]},
    "requests": {"version": "2.28.2", "requires": ["urllib3", "idna"]},
    "urllib3": {"version": "1.26.15", "requires": []},
    "idna": {"version": "3.7", "requires": []},
    "torch": {"version": "2.5.1", "requires": []},
    "numpy": {"version": "2.2.6", "requires": []},
    "pydantic": {"version": "2.9.2", "requires": []},
}


def walk(name, path, seen):
    for child in LOCKED[name]["requires"]:
        if child in seen:
            continue
        seen.add(child)
        yield child, path + [child]
        yield from walk(child, path + [child], seen)


def is_affected(version, ranges):
    return any(Version(version) in SpecifierSet(r) for r in ranges)


def scan(root="app"):
    findings = []
    for name, path in walk(root, [root], set()):
        version = LOCKED[name]["version"]
        for adv in ADVISORIES:
            if adv["package"] == name and is_affected(version, adv["affected"]):
                kind = "direct" if len(path) == 2 else "transitive"
                findings.append((adv["id"], f"{name}=={version}", kind, " > ".join(path), adv["fixed"]))
    return findings


if __name__ == "__main__":
    results = scan()
    for vuln_id, pkg, kind, path, fixed in results:
        print(f"{vuln_id}  {pkg:<18} {kind:<10} via {path}  fix: {fixed}")
    print(f"{len(results)} vulnerable packages found in {len(LOCKED) - 1} locked dependencies")
```

Running the file prints this output.

```text
CVE-2023-32681  requests==2.28.2   direct     via app > requests  fix: 2.31.0
CVE-2023-43804  urllib3==1.26.15   transitive via app > requests > urllib3  fix: 1.26.17 or 2.0.6
CVE-2025-32434  torch==2.5.1       direct     via app > torch  fix: 2.6.0
3 vulnerable packages found in 6 locked dependencies
```

### 7.2 Code explanation

- ADVISORIES holds three real advisories with their affected ranges. urllib3 has two ranges because the 1.x and 2.x lines were fixed separately.
- LOCKED plays the role of a lock file. Each entry records the exact version and the packages it pulls in.
- walk does a depth first walk of the tree and remembers the path so a finding can say app > requests > urllib3.
- is_affected uses SpecifierSet and Version from the packaging library. This is the same library pip uses so 2.10.0 is correctly treated as newer than 2.9.0.
- numpy idna and pydantic show no findings only because they are not in this tiny advisory list. A real scanner checks them against thousands of advisories.

### 7.3 Best coding practices

- Commit a lock file and install from it in CI so the versions you scan are the versions you ship.
- Fail the build on critical and high findings and send the rest to a tracked backlog with a due date.
- When you ignore a finding write down the advisory ID and the reason and an expiry date. pip-audit supports this with --ignore-vuln.
- Prefer upgrading to the fixed version over patching code yourself. Run the full test suite on every bump.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- **pip-audit** scans Python environments and requirements files and can apply fixes with --fix.
- **OSV-Scanner** reads lock files for Python npm Go Maven and more and checks them against OSV.dev.
- **npm audit** and **yarn npm audit** are built into the JavaScript package managers.
- **Trivy** and **Grype** scan both language packages and operating system packages inside container images.
- **Snyk** and **GitHub Dependabot alerts** are hosted services that watch repositories continuously.

### 8.2 Frameworks

Most tools sit on shared data standards. CVE gives each vulnerability an ID. The OSV format gives a machine readable list of affected version ranges per package. CVSS gives a severity score. EPSS estimates how likely a vulnerability is to be exploited soon and the CISA Known Exploited Vulnerabilities list names the ones already exploited in the wild. Using these signals together helps you decide what to fix first.

### 8.3 Tools

Scanning only works with exact versions so locking tools matter. uv lock and Poetry and pip-tools all produce lock files for Python projects. pip install --require-hashes goes further and refuses any package file whose hash does not match the lock file. For keeping versions fresh Dependabot and Renovate open update pull requests automatically.

### 8.4 When to use each

Use pip-audit or OSV-Scanner locally and in CI for fast checks on Python code. Use Trivy or Grype on the built container image because it also contains operating system packages. Use Dependabot or Renovate to turn findings into ready to merge upgrades. Use a hosted service such as Snyk when you need one dashboard across many repositories and languages.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches known vulnerable versions before they reach production and after new advisories appear.
- Gives an inventory of every package and version which you need anyway during an incident such as Log4Shell.
- Cheap to run and easy to automate in any CI system.
- Pushes teams to stay closer to current versions which also makes later upgrades smaller.

### 9.2 Drawbacks

- It only finds vulnerabilities that are already published. A brand new bug or a malicious package with no advisory passes the scan.
- Many findings are in code paths your app never calls so triage takes real time.
- An upgrade can break your app. A major version bump may change APIs that your code relies on.
- Some advisories have no fixed version yet so you must mitigate by other means.

### 9.3 Trade-offs

The main trade-off is speed of patching against the risk of breaking changes. Upgrading every week keeps each change small and easy to test. Freezing versions for months feels safe but turns every later security fix into a large risky jump. Most teams pin exact versions and let a bot raise small upgrade pull requests that the test suite checks.

### 9.4 Common mistakes

- Scanning requirements.txt that has loose ranges such as requests>=2.0 so the scan and the real install see different versions.
- Scanning only direct dependencies and missing transitive ones such as urllib3 under requests.
- Scanning once at project start and never again.
- Silencing a noisy finding forever with no reason and no expiry date.
- Comparing version strings as text instead of using a proper version parser.

---

## 10. Best Practices

### 10.1 Industry standards

The OWASP Top 10 has listed vulnerable and outdated components as a major risk since 2013 and its 2025 edition widens this into software supply chain failures. The usual standard is a lock file per service plus an automated scan on every change plus a scheduled scan of what is deployed plus a written patch deadline per severity. For example critical within a few days and high within a few weeks.

### 10.2 Optimization techniques

Prioritise by real risk and not only by CVSS score. A critical bug in a package that handles untrusted input such as a web framework or a model loader comes first. Findings that appear in the CISA KEV list or have a high EPSS score jump the queue. Dev only packages that never ship to production can wait.

### 10.3 Performance recommendations

Keep scans fast by scanning the lock file instead of building the whole environment. Cache the vulnerability database in CI where the tool allows it. Run the full image scan once per release rather than on every commit.

---

## 11. Real Company Usage

### 11.1 GitHub Dependabot

GitHub runs Dependabot alerts on top of its GitHub Advisory Database. When a new advisory matches a package in a repository's lock file GitHub raises an alert and Dependabot can open a pull request that bumps the package to the fixed version.

### 11.2 Google OSV

Google runs OSV.dev which collects advisories from PyPI npm Go crates.io and many other ecosystems in one open format. Google also publishes OSV-Scanner which reads lock files and queries that database.

### 11.3 Python Packaging Authority pip-audit

pip-audit was built by Trail of Bits with support from Google and is maintained under the Python Packaging Authority. It is the standard free scanner for Python projects and works with requirements files and installed environments.

### 11.4 Equifax and Apache Struts

The 2017 Equifax breach came from an unpatched Apache Struts version with a known fix for CVE-2017-5638. It is the most quoted example of what happens when a known dependency fix is not applied.

### 11.5 Log4Shell

In December 2021 CVE-2021-44228 in the Java logging library Log4j allowed remote code execution through a logged string. Many companies did not know which of their services included Log4j because it arrived as a transitive dependency. Teams with a dependency inventory could answer that question in minutes.

### 11.6 PyTorch CVE-2025-32434

This 2025 advisory showed that torch.load with weights_only=True could still execute code in versions up to 2.5.1. It matters directly to AI engineers because loading checkpoints from model hubs is an everyday task. The fix is torch 2.6.0 or later.

### 11.7 Production architecture

A typical production architecture has four parts. A lock file in every repository. A CI job that scans each pull request and fails on high risk findings. A nightly job that rescans the main branch and the deployed images against fresh advisories. An update bot that turns findings into small upgrade pull requests.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small dependency scanner for one of your own Python projects and connect it to CI.

### 12.2 Step-by-step implementation

1. Create a lock file for the project with uv lock or pip-tools.
2. Run pip-audit against it and save the JSON report with pip-audit -r requirements.txt -f json -o audit.json.
3. Extend the scanner from section 7 to read your lock file instead of the hard coded dictionary.
4. Add the GitHub Actions workflow from section 6.2 and confirm that a deliberately old version such as requests==2.28.2 fails the build.
5. Upgrade the package and confirm the build passes again.

### 12.3 Production-ready approach

A production-ready approach pins every version and scans on every change and every night. It fails builds on high risk findings and tracks the rest with deadlines. It records every accepted risk with an expiry date and keeps an update bot running so that patches arrive as small tested pull requests.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a scan that passes locally but misses the real problem in production. This happens when the scan reads a loose requirements file while production installs whatever newest version existed on build day. Always scan the same lock file or image that you deploy.

### 13.2 Debugging techniques

When a finding looks confusing ask how the package got there. pip show and pipdeptree for Python or npm ls for JavaScript print the dependency path. If a transitive package is vulnerable you usually fix it by upgrading the direct parent or by adding a minimum version constraint for the child.

### 13.3 Monitoring

Monitor the number of open findings by severity and their age. A rising count of old critical findings means patching has stalled. Subscribe to advisories for your most important packages such as torch transformers langchain and your web framework.

### 13.4 Logging

Store each scan report as a build artifact with the commit ID. During an incident this history tells you exactly when a vulnerable version entered and which releases carried it.

### 13.5 Security

Scanners only catch known bugs. They do not catch a malicious package uploaded under a lookalike name or a compromised maintainer account. Those attacks are covered in Supply Chain Security later in this module.

### 13.6 Cost optimization

Patching early is far cheaper than responding to a breach. Small weekly upgrades also cost less engineering time than one large upgrade after a year of drift.

---

## 14. Summary

### 14.1 Key takeaways

- Dependency Security means scanning the exact versions of every third-party package against public advisories and patching what matches.
- Most installed code arrives as transitive dependencies so the scan must cover the full tree.
- Advisories use version ranges so scanners need a proper version parser.
- New advisories appear for old versions so scans must repeat on a schedule.

### 14.2 Important points to remember

- Pin versions in a lock file and scan that same file.
- Fail builds on high risk findings and track the rest with deadlines.
- Use pip-audit or OSV-Scanner for Python and Trivy or Grype for images.
- The next lesson covers Container Security which protects the environment your code and its dependencies run in.

### 14.3 Quick revision

Dependency Security keeps known vulnerabilities in third-party packages out of production by pinning exact versions and scanning the full dependency tree against public advisories on every change and on a schedule. The next lesson covers Container Security.

