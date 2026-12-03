# SCA (Software Composition Analysis)

*Security (DevSecOps) › Application Security Testing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-sca-software-composition-analysis

Pranav was a DevOps engineer at a logistics company in Hyderabad running 46 Java and Node.js microservices. In November a large retail client, worth about ₹1.8 crore a year, sent a security questionnaire with a 48 hour deadline. One line in it read: "Confirm that no service handling our data uses log4j-core below version 2.17.1, and attach a software bill of materials for each service."

Three engineers spent two full days on it. They searched every `pom.xml` for log4j and found nothing, because no service listed it directly. On the second evening a contractor ran a scanner and found two services still shipping `log4j-core 2.14.1`, the version hit by Log4Shell in 2021. It came in through an old internal audit library that nobody had touched in three years. Nobody had an SBOM to attach either. Pranav realised the team knew exactly what code it wrote and almost nothing about the code it shipped.

![Map of this topic. A black header node labelled SCA points to six parts. What SCA checks, the code you did not write. SBOMs, a parts list per build. Transitive deps, libraries of libraries. Triage and pipeline, fix what matters first. Your first scan, Trivy on a repo. Interview questions, what they really ask.](../images/security-devsecops-sca-software-composition-analysis/1796024504876-801367947.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What SCA Actually Is

> 💡 **In one line**
> 
> SCA, Software Composition Analysis, finds every open source and third party component your application includes, directly or indirectly, and checks each exact version against vulnerability databases and licence rules.

In a typical modern service, most of the code that runs in production was written by someone else. A small Spring Boot or Express app can pull in a few hundred packages. SAST reads your code, DAST attacks the running app, and SCA answers a different question: *which known vulnerable or risky components are we shipping?*

SCA tools read manifests and lock files, build the full dependency tree, and match each package and version against advisory sources such as **OSV.dev**, the **GitHub Advisory Database** and the **NVD**. Common tools include Trivy, Grype, OSV-Scanner, OWASP Dependency-Check, Snyk, GitHub Dependabot and Mend. Many also check licences, so a GPL or AGPL library does not quietly end up in a closed source product.

---

## 2. Direct and Transitive Dependencies

A **direct** dependency is one you list yourself. A **transitive** dependency is one your dependencies pull in. Pranav's team searched for direct ones only, which is why the search failed. Maven can show the full path.

```bash
mvn dependency:tree -Dincludes=org.apache.logging.log4j:log4j-core
```

*`-Dincludes` filters the tree to one artifact and shows how it got there.*

On the shipment service the output looked like this; your project names will differ.

```plaintext
[INFO] com.example:shipment-service:jar:3.2.0
[INFO] \- com.example:audit-client:jar:1.8.2:compile
[INFO]    \- org.apache.logging.log4j:log4j-core:jar:2.14.1:compile
```

Now the fix is clear. Either upgrade `audit-client` to a version that brings a safe log4j, or force a safe version by importing the `log4j-bom` in `dependencyManagement`. The npm equivalents are `npm ls <package>` and the `overrides` field in `package.json`; Python teams use `pipdeptree`.

> **Note**
> 
> Always scan lock files where they exist: package-lock.json, yarn.lock, pnpm-lock.yaml, poetry.lock, go.sum, Cargo.lock. A lock file records the exact versions that were installed, while a manifest often only gives a range.

---

## 3. How an SCA Tool Works

![Flow of an SCA scan from top to bottom. A black node, Manifests and lock files such as pom.xml and package-lock.json. Then Resolve the full tree, direct plus transitive. Then Match versions in yellow, against OSV, GitHub Advisories and NVD. Then Findings, with CVE, severity and fixed version. At the bottom a black node, Policy gate, which blocks, warns or accepts.](../images/security-devsecops-sca-software-composition-analysis/1796024506144-950687281.png)

*The quality of an SCA result depends on two things: how completely it resolves the tree and how fresh its advisory data is.*

- **Discover:** find manifests, lock files, and in container images the installed OS packages and language packages.
- **Resolve:** build the full tree with exact versions, including transitive packages.
- **Match:** compare each package and version with advisories that list affected ranges and the first fixed version.
- **Report and gate:** show CVE IDs, severity and fixed versions, then let policy decide what fails the build.

---

## 4. Your First Scan with Trivy

Trivy from Aqua Security is free, open source and scans a folder, a container image, a Kubernetes cluster or an SBOM with the same command style.

```bash
trivy fs --scanners vuln --severity HIGH,CRITICAL .
```

*`fs` scans a local folder. `--scanners vuln` limits it to dependency vulnerabilities, and `--severity` hides lower levels.*

Against the old shipment service the summary looked like this. Columns are trimmed to fit, and the real table also has Status and Title columns.

```plaintext
pom.xml (pom)
=============
Total: 2 (HIGH: 0, CRITICAL: 2)

Library                               Vulnerability   Severity  Installed  Fixed
org.apache.logging.log4j:log4j-core   CVE-2021-44228  CRITICAL  2.14.1     2.3.1, 2.12.2, 2.15.0
org.apache.logging.log4j:log4j-core   CVE-2021-45046  CRITICAL  2.14.1     2.3.1, 2.12.2, 2.16.0
```

Read each row from left to right: which package, which advisory, how bad, what you have and the first version that fixes it. Several fixed versions appear because older release lines got their own patches. In practice you move to the latest 2.x release, not the minimum.

| Flag | What it does |
|---|---|
| --exit-code 1 | Returns 1 when findings match, so CI fails |
| --ignore-unfixed | Hides findings that have no fixed version yet |
| --severity HIGH,CRITICAL | Reports only those levels |
| --scanners vuln,license | Adds licence checks to the scan |
| --format cyclonedx | Writes a CycloneDX SBOM instead of a table |
| trivy image app:1.4 | Scans a built container image, OS packages included |

---

## 5. SBOMs: A Parts List for Every Build

An **SBOM**, software bill of materials, is a machine readable list of every component and version in one build. The two common formats are **CycloneDX** from OWASP and **SPDX** from the Linux Foundation. Enterprise customers and government buyers ask for them more and more, exactly like Pranav's client did.

```bash
trivy fs --format cyclonedx --output sbom.cdx.json .
syft scan dir:. -o spdx-json=sbom.spdx.json
grype sbom:./sbom.cdx.json --fail-on high
```

*Trivy and Syft both generate SBOMs. Grype, from Anchore, scans an existing SBOM without rebuilding anything.*

The real power shows up later. When the next big CVE lands, you do not rebuild 46 services. You search the SBOMs you already saved.

```bash
for f in sboms/*.cdx.json; do
  jq -r --arg f "$f" '.components[]? | select(.name == "log4j-core") | "\($f) \(.version)"' "$f"
done
```

*Prints every saved SBOM that contains log4j-core, with the version.*

---

## 6. Triage: Which Findings Matter First

A first scan of a big repo often shows hundreds of findings. Treating them all as emergencies burns the team out. Use more signals than the severity label.

| Signal | What it tells you | How to use it |
|---|---|---|
| CVSS severity | How bad it could be in theory | A starting point, not the whole answer |
| CISA KEV catalogue | Attackers are already exploiting it | Fix first, whatever the score |
| EPSS score | Estimated chance of exploitation in the next 30 days | Raise priority for high scores |
| Fixed version exists | An upgrade path is available | Unfixed ones go on a watch list |
| Reachability | Your code actually calls the vulnerable part | Unreachable ones can wait, with a note |
| Scope | Runtime versus test or build only | Test only libraries rarely ship to production |

> 💡 **Accept risk on paper, not in your head**
> 
> When you decide a finding does not apply, record it: the CVE, the reason, who decided and an expiry date. Trivy reads ignore files and VEX documents for this. A silent ignore with no expiry is how old vulnerabilities live forever.

---

## 7. SCA in the Pipeline

Pranav set up two habits: block new risk at the pull request, and keep a parts list for everything that ships.

![Two row pipeline. First row: Pull request, new or bumped library. Then Trivy scan in yellow, fixable HIGH and CRITICAL only. Then Merge, only when clean. Second row: SBOM saved in yellow, one per main build. Then New CVE announced, search all SBOMs. Then a black node, Answer, in minutes not days.](../images/security-devsecops-sca-software-composition-analysis/1796024507683-33442761.png)

*The PR gate stops new problems. The saved SBOMs answer questions about everything already shipped.*

```yaml
name: sca

on:
  pull_request:
  push:
    branches: [main]

permissions:
  contents: read

jobs:
  sca:
    runs-on: ubuntu-latest
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v4
      - name: Fail on fixable high and critical CVEs
        run: |
          docker run --rm -v "$PWD:/src" aquasec/trivy:0.58.1 \
            fs --scanners vuln --severity HIGH,CRITICAL \
            --ignore-unfixed --exit-code 1 /src
      - name: Generate the SBOM
        if: github.event_name == 'push'
        run: |
          docker run --rm -v "$PWD:/src" aquasec/trivy:0.58.1 \
            fs --format cyclonedx --output /src/sbom.cdx.json /src
      - uses: actions/upload-artifact@v4
        if: github.event_name == 'push'
        with:
          name: sbom-${{ github.sha }}
          path: sbom.cdx.json
```

*.github/workflows/sca.yml. Pin the Trivy image to a version you have tested and bump it on purpose.*

Scanning finds old problems, but something must also keep libraries fresh. Dependabot opens upgrade pull requests on a schedule.

```yaml
version: 2
updates:
  - package-ecosystem: "maven"
    directory: "/"
    schedule:
      interval: "weekly"
      day: "monday"
      time: "09:00"
      timezone: "Asia/Kolkata"
    open-pull-requests-limit: 5
    groups:
      minor-and-patch:
        update-types:
          - "minor"
          - "patch"
  - package-ecosystem: "github-actions"
    directory: "/"
    schedule:
      interval: "monthly"
```

*.github/dependabot.yml. Grouping minor and patch bumps turns twenty small PRs into one. Dependabot security updates are switched on separately in the repository settings.*

1. **Scan everything once** and save the report as a baseline.
2. **Gate only new risk:** fail PRs on fixable HIGH and CRITICAL findings.
3. **Burn down the backlog** using KEV and EPSS to decide the order.
4. **Save an SBOM** for every build that reaches main.
5. **Automate upgrades** with Dependabot or Renovate so the backlog stops growing.

Two months later another client asked which services used a vulnerable version of a popular JSON library. Pranav ran the same loop over the saved SBOMs, got the answer in four minutes, and the two affected services were patched by lunch. The renewal went through.

---

## 8. Common Myths

**✅ Pros**

- Reality: most vulnerable packages arrive transitively, so only full tree resolution finds them.
- Reality: a known CVE with a public exploit is often easier to attack than your own bugs.
- Reality: severity alone is noisy; KEV, EPSS, reachability and scope decide the order.
- Reality: SCA without automated upgrades only produces a growing list of findings.

**❌ Cons**

- Myth: if a library is not in my pom.xml, my service does not use it.
- Myth: popular open source libraries are safe because many people use them.
- Myth: every CRITICAL finding must be fixed today.
- Myth: one scan before release is enough.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Scanning manifests without lock files | Versions are guessed from ranges | Commit and scan lock files |
| Failing builds on unfixed CVEs | Builds stay red with nothing to do | Use --ignore-unfixed in the gate, watch the rest |
| Ignoring findings with no record | Real risks stay hidden for years | Write the reason, owner and expiry |
| Scanning the repo but not the image | OS packages in the base image are missed | Run trivy image on the built image too |
| Merging every Dependabot PR blindly | A breaking major upgrade reaches production | Let tests run and review major bumps |
| Not keeping SBOMs | Every new CVE starts a manual hunt | Store one SBOM per build |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is SCA and how is it different from SAST? | Third party components and versions versus your own code |
| What is a transitive dependency? | A library of a library; how to find its path with dependency:tree or npm ls |
| What is an SBOM and why keep one? | CycloneDX or SPDX parts list; answer new CVE questions fast |
| How do you prioritise 300 findings? | KEV, EPSS, fix available, reachability, runtime scope |
| How do you stop SCA from blocking every build? | Gate new fixable HIGH and CRITICAL, track the rest with expiry |

#### A weak answer and a strong one

> SCA scans our dependencies for vulnerabilities. We run Snyk and fix whatever it says is critical.

> SCA finds every open source component we ship, including transitive ones, and matches exact versions against OSV and GitHub advisories. Our PRs fail on fixable HIGH and CRITICAL findings with Trivy, every main build saves a CycloneDX SBOM, and Dependabot keeps libraries fresh. For the backlog we fix KEV listed issues first and record accepted risks with an expiry. When a client asked about log4j-core, we answered from saved SBOMs in minutes.

The strong answer covers transitive dependencies, a real gate, SBOMs, a triage method and a concrete result.

---

## 11. Try This Today

Scan a deliberately old project on your laptop in about 15 minutes. Everything is free.

- **Install:** Trivy with `brew install trivy` on a Mac, or follow the Trivy docs for apt or the Docker image.
- **Create a test project:** run `npm init -y` then `npm install lodash@4.17.15` in an empty folder, which pins an old lodash version.
- **Scan:** run `trivy fs --scanners vuln .` and note each CVE and its fixed version.
- **Fix:** run `npm install lodash@latest` and scan again until it is clean.
- **SBOM:** run `trivy fs --format cyclonedx --output sbom.cdx.json .` and open the file to see the component list.

---

## 12. Key Takeaways

- SCA finds the open source components you ship and checks each exact version for known vulnerabilities and licence issues.
- Most risky packages arrive transitively, so tools must resolve the full tree from lock files.
- Trivy, Grype and OSV-Scanner are free and fit easily into CI.
- An SBOM per build turns "are we affected?" into a search that takes minutes.
- Prioritise with KEV, EPSS, fix availability and reachability, and record accepted risk with an expiry.
- Next up is **IaC Scanning**, which checks Terraform, Kubernetes and other infrastructure code for risky settings before they ever reach the cloud.
