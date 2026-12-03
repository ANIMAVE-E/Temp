# Image Scanning

*Security (DevSecOps) › Container & Kubernetes Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-image-scanning

Rishi was an SRE at a health insurance claims platform in Chennai, looking after 38 microservices on Amazon EKS. One Monday morning a critical vulnerability in a widely used compression library was all over security news. By 10 AM the CISO had sent a one line email: "Which of our services are affected, and when will they be fixed?"

Rishi had no quick way to answer. The team had run a scanner once, a year earlier, got 1,384 findings across all images, and nobody knew where to start, so the report was quietly forgotten. This time Rishi opened 38 Dockerfiles one by one, pulled images, ran shells inside them and checked package versions by hand. It took two full working days. Three services turned out to be affected, and one of them was the claims upload API that handles about 20,000 documents a day.

The problem was not a lack of tools. It was that scanning was a one off event instead of a habit built into every build. This topic shows how scanners work, how to read their reports without drowning, and how to make scanning automatic.

![Map of this topic. A black header box reads Image Scanning and points to six parts. How scanners work, inventory plus CVE match. First scan with Trivy, read the report. Cutting the noise, fixable findings and ignores with an expiry. Scanning in CI, fail on what matters. SBOMs and rescans, new CVEs in old images. And interview questions, what they really ask.](../images/security-devsecops-image-scanning/1796024657784-307686488.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Image Scanning Actually Is

> 💡 **In one line**
> 
> Image scanning is the automated process of listing every operating system package and application dependency inside a container image and matching their versions against databases of known vulnerabilities, so you can find and fix CVEs before and after the image reaches production.

A **CVE** (Common Vulnerabilities and Exposures) is a public ID for one known security flaw, such as `CVE-2023-38545` in curl. Each CVE has a **severity**, usually derived from a CVSS score, and often a **fixed version** of the package where the flaw is patched.

Scanners find *known* vulnerabilities in *packages*. They do not find bugs in your own code, weak passwords or bad Kubernetes settings. Those need other tools such as SAST, secret scanning and policy checks, which come later in this course.

> A scanner does not make an image safe. It tells you, every day, how unsafe it has become.

---

## 2. How a Scanner Finds Vulnerabilities

![How a scanner works, in two rows. Top row: a container image, claims-api 4.2.0. Unpack the layers and read package lists. Build an inventory of OS and app packages, highlighted in yellow. Bottom row: a vulnerability DB built from distro advisories, GHSA and NVD, in grey. Match versions, installed versus affected, highlighted in yellow. The report lists CVE, severity and fix, shown in black. The inventory feeds into the match step.](../images/security-devsecops-image-scanning/1796024658723-725849054.png)

*A scan is an inventory followed by a lookup. Better inventories and better databases mean fewer false results.*

- **OS packages:** the scanner reads package databases such as `/var/lib/dpkg/status` on Debian and Ubuntu or `/lib/apk/db/installed` on Alpine.
- **Application packages:** it reads lock files and installed metadata: `package-lock.json` and `node_modules`, Python site packages, Java JAR files, Go binaries and more.
- **Vulnerability data:** distribution security trackers from Debian, Ubuntu, Red Hat and Alpine, the GitHub Advisory Database (GHSA) and NVD. Distro data matters because distros backport fixes without changing the upstream version number.

This is why a scanner can say a Debian package `7.88.1-10+deb12u4` is fixed even though curl upstream fixed the bug in 8.4.0. Debian patched the older version, and the scanner trusts the Debian tracker for Debian packages.

---

## 3. Your First Scan with Trivy

Trivy is a free, open source scanner from Aqua Security and one of the most used in CI pipelines. It downloads its vulnerability database on the first run and caches it.

```bash
trivy image --quiet --severity HIGH,CRITICAL claims-api:4.2.0
```

*--severity limits the report to the two levels that usually block a release. --quiet hides progress logs.*

Here is the output for Rishi's oldest claims image, built on a Debian 12.1 base in 2023. It is trimmed, with the Title column removed to fit. Your findings will depend on your image and the database date.

```plaintext
claims-api:4.2.0 (debian 12.1)
==============================
Total: 4 (HIGH: 1, CRITICAL: 3)

| Library  | Vulnerability  | Severity | Status       | Installed Version  | Fixed Version      |
| curl     | CVE-2023-38545 | CRITICAL | fixed        | 7.88.1-10+deb12u1  | 7.88.1-10+deb12u4  |
| libcurl4 | CVE-2023-38545 | CRITICAL | fixed        | 7.88.1-10+deb12u1  | 7.88.1-10+deb12u4  |
| libc6    | CVE-2023-4911  | HIGH     | fixed        | 2.36-9+deb12u1     | 2.36-9+deb12u3     |
| zlib1g   | CVE-2023-45853 | CRITICAL | will_not_fix | 1:1.2.13.dfsg-1    |                    |

Node.js (node-pkg)
==================
Total: 1 (HIGH: 1, CRITICAL: 0)

| Library     | Vulnerability  | Severity | Status | Installed Version | Fixed Version |
| cross-spawn | CVE-2024-21538 | HIGH     | fixed  | 7.0.3             | 7.0.5         |
```

- **Library:** the package that carries the flaw. One CVE often shows up in several packages built from the same source, like curl and libcurl4.
- **Status:** `fixed` means a patched version exists. `will_not_fix` or `affected` means there is nothing to upgrade to yet.
- **Installed and Fixed Version:** the gap you must close. For OS packages, that usually means rebuilding on a newer base image, not running `apt-get upgrade` by hand.

Trivy scans more than images. `trivy fs .` scans a project folder, `trivy image --scanners vuln,secret` also looks for secrets such as keys inside the image, and `--format sarif` or `--format json` produces reports for other tools.

---

## 4. Reading the Report and Cutting the Noise

Rishi's team ignored the old 1,384 finding report because it was all noise and no plan. Three habits turn a scary list into a short to do list.

- **Fix what can be fixed:** `--ignore-unfixed` hides findings with no patched version. You cannot act on them today, so they should not block a release.
- **Prioritise by real risk:** severity alone is not enough. A CVE listed in CISA's Known Exploited Vulnerabilities catalog, or with a high EPSS exploit probability, goes to the top.
- **Accept risk on purpose:** when a finding is not reachable in your app, record it in `.trivyignore` with a reason in the pull request and an expiry date, so it comes back for review.

```plaintext
CVE-2024-21538 exp:2027-02-28
```

*A .trivyignore entry. cross-spawn is used only by a build script in this image, so the team accepted it until the end of February, after which the scan fails again.*

```bash
trivy image --quiet --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1 claims-api:4.2.0
echo "exit code: $?"
```

*--exit-code 1 makes Trivy return a failing exit code when anything is left, which is what a pipeline needs.*

```plaintext
claims-api:4.2.0 (debian 12.1)
==============================
Total: 3 (HIGH: 1, CRITICAL: 2)

...

exit code: 1
```

The zlib finding is gone because it has no fix, and the cross-spawn finding is gone because of the ignore file. The three that remain all go away with one change: rebuilding on a current Debian 12 base image.

---

## 5. Scanning in the CI Pipeline

A scan that runs only when someone remembers is the scan that Rishi's team forgot. The fix is to make every build run it and fail on fixable high and critical findings.

![Scanning in CI, in rows. Top row: a pull request with a code or Dockerfile change. Build the image, tagged with the commit SHA. Trivy scans for HIGH and CRITICAL, highlighted in yellow. Second row: a yellow decision box, fixable HIGH or CRITICAL finding? If yes, fail the build in grey and bump the base or package. If no, push to the registry and store the SBOM. Then the registry rescans and alerts on new CVEs, shown as the black final outcome.](../images/security-devsecops-image-scanning/1796024659491-725159562.png)

*The pipeline blocks known fixable problems, and the registry keeps watching after the image ships.*

```yaml
name: build-and-scan

on:
  pull_request:
  push:
    branches: [main]

permissions:
  contents: read

env:
  TRIVY_VERSION: "0.58.1"

jobs:
  scan:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5

      - name: Build image
        run: docker build -t "claims-api:${{ github.sha }}" .

      - name: Scan image with Trivy
        run: |
          docker run --rm \
            -v /var/run/docker.sock:/var/run/docker.sock \
            -v "$PWD/.trivyignore:/work/.trivyignore:ro" \
            "aquasec/trivy:${TRIVY_VERSION}" image \
            --quiet --severity HIGH,CRITICAL --ignore-unfixed \
            --ignorefile /work/.trivyignore --exit-code 1 \
            "claims-api:${{ github.sha }}"
```

*A GitHub Actions workflow that builds the image and fails the job on fixable HIGH or CRITICAL findings. Pin the scanner version you have tested and upgrade it on purpose, like any other dependency.*

- **Build once, scan that exact image:** the tag uses the commit SHA, so the scanned image is the one that gets pushed, not a rebuild.
- **Pin the scanner:** a scanner is a dependency with access to your build. Pin its version and review upgrades, as you would for a base image.
- **Start soft if needed:** on a big old codebase, run the scan without `--exit-code 1` for a week, fix the backlog, then turn the gate on.

---

## 6. Scanner Options Compared

| Scanner | Type | Where it fits | Worth knowing |
|---|---|---|---|
| Trivy | Open source CLI | CI pipelines, laptops, Kubernetes operator | Also scans file systems, IaC files and secrets |
| Grype with Syft | Open source CLIs from Anchore | CI and SBOM based workflows | Syft builds the SBOM, Grype scans images or SBOMs |
| Docker Scout | Built into Docker Desktop and CLI | Developers checking images locally | Suggests newer base images; paid plans for more repos |
| Amazon ECR scanning | Registry scanning | Images stored in ECR | Basic scan on push, or enhanced continuous scanning with Amazon Inspector |
| Snyk Container | Commercial with a free tier | Teams wanting fix advice and dashboards | Recommends base image upgrades with fewer CVEs |

Different scanners use different data and matching rules, so the same image can show slightly different counts. Pick one as your gate so results stay consistent, and do not chase exact numbers between tools.

> 💡 **Why scan again after the build passed**
> 
> An image that was clean on Monday can be vulnerable on Tuesday without a single byte changing, because a new CVE was published for a package inside it. Build time scans catch old problems. Registry or SBOM rescans catch new ones in images already running.

#### Registry scanning on Amazon ECR

```bash
aws ecr put-image-scanning-configuration \
  --repository-name claims-api \
  --image-scanning-configuration scanOnPush=true

aws ecr describe-image-scan-findings \
  --repository-name claims-api \
  --image-id imageTag=4.2.1 \
  --query 'imageScanFindings.findingSeverityCounts'
```

*Turns on basic scan on push for one repository, then prints the count of findings per severity for a tag.*

```plaintext
{
    "MEDIUM": 4,
    "LOW": 9
}
```

---

## 7. SBOMs: Scan Once, Query Forever

A Software Bill of Materials lists every package in an image. Store one per image version and you can check old releases against new CVEs in seconds, without pulling a single image.

```bash
syft claims-api:4.2.1 -o spdx-json=sboms/claims-api-4.2.1.spdx.json
grype sbom:./sboms/claims-api-4.2.1.spdx.json --only-fixed --fail-on high
```

*Syft writes an SPDX SBOM. Grype scans the SBOM file directly and fails on fixable findings of high severity or above.*

```bash
#!/usr/bin/env bash
set -euo pipefail

for sbom in sboms/*.spdx.json; do
  echo "== ${sbom}"
  grype "sbom:${sbom}" --only-fixed --fail-on critical || echo "ACTION NEEDED: ${sbom}"
done
```

*check-sboms.sh: loops over every stored SBOM and flags each one that now has a fixable critical CVE. Passes shellcheck.*

---

## 8. Rishi's Rollout, Done Properly

1. **Fix the base first:** rebuild all 38 images on current, pinned Debian 12 slim and distroless bases. Findings dropped from 1,384 to 212 in one sprint.
2. **Gate every build:** add the Trivy step to each service's pipeline with `--ignore-unfixed` and `--exit-code 1` on HIGH and CRITICAL.
3. **Write ignores with expiry:** each `.trivyignore` entry needs a reason in the pull request and a date no more than 90 days out.
4. **Store SBOMs:** Syft generates one per pushed image, saved in S3 next to the image tag.
5. **Turn on continuous registry scanning:** Amazon Inspector enhanced scanning for ECR sends new critical findings to the on call Slack channel.
6. **Rebuild on a schedule:** a weekly job rebuilds every service on the latest base digest, so OS fixes arrive without waiting for a feature change.

Two months later another critical CVE hit the news. This time Rishi ran `check-sboms.sh` over the stored SBOMs, and in four minutes had the answer: two services affected, both with fixes available. The patched images were built, scanned and deployed before lunch. The reply to the CISO was one line too: "Two services, fixed by 1 PM."

---

## 9. Myths and Mistakes

#### Common myths

**✅ Pros**

- Reality: zero findings is rare; zero fixable high and critical findings is a realistic goal.
- Reality: scanners find known flaws in packages, not bugs in your own code.
- Reality: new CVEs appear daily, so images need rescanning after release.
- Reality: most OS findings disappear by rebuilding on a newer base image.

**❌ Cons**

- Myth: a good image has zero vulnerabilities.
- Myth: a clean scan means the app is secure.
- Myth: an image scanned at build time stays clean.
- Myth: you fix scanner findings one package at a time with apt upgrades.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Failing builds on every severity | Teams get blocked by LOW findings and turn the scanner off | Gate on fixable HIGH and CRITICAL first |
| Ignoring CVEs forever | Accepted risks are never reviewed again | Add an expiry date to every ignore |
| Scanning a different build than the one shipped | The pushed image was never checked | Scan and push the same tag or digest |
| Scanning only at build time | New CVEs in running images go unnoticed | Use registry rescans or stored SBOMs |
| Comparing counts across tools | Time wasted arguing about numbers | Pick one gate scanner and track trends |
| Running apt-get upgrade in the Dockerfile | Builds become unpredictable and still drift | Rebuild on a newer pinned base image |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does an image scanner work? | Package inventory from layers, match against distro advisories, GHSA and NVD |
| Where do you scan images? | In CI before push, in the registry continuously, and from stored SBOMs |
| How do you handle hundreds of findings? | Ignore unfixed, gate on fixable HIGH and CRITICAL, rebuild base images, prioritise with KEV and EPSS |
| What is an SBOM and why keep one? | Full package list per image, lets you answer new CVE questions fast |
| Why might two scanners disagree? | Different databases, backport handling and matching rules |

#### A weak answer and a strong one

> We use Trivy to scan our Docker images for vulnerabilities.

> Every pipeline builds the image once, scans that exact tag with Trivy and fails on fixable HIGH and CRITICAL findings, with ignores that expire. We store a Syft SBOM per image and use registry continuous scanning, because new CVEs appear after release. When a critical CVE came out last quarter, we found the two affected services from stored SBOMs in four minutes and shipped fixes the same morning.

---

## 11. Try This Today

Everything here is free and runs on a laptop with Docker installed.

- **Install:** get Trivy with Homebrew (`brew install trivy`) or your Linux package manager, following the official install page.
- **Scan an old image:** run `trivy image --severity HIGH,CRITICAL python:3.9-slim-bullseye` and note the totals.
- **Scan a current one:** scan a current slim or distroless image and compare the counts.
- **Cut the noise:** add `--ignore-unfixed` and see how many findings remain actionable.
- **Try SBOMs:** install Syft and Grype, create an SBOM with `syft`, then scan it with `grype sbom:` and compare with Trivy.

---

## 12. Key Takeaways

- A scanner builds a package inventory from image layers and matches it against vulnerability databases.
- Read Status and Fixed Version first; fixable HIGH and CRITICAL findings are what should block a release.
- Use --ignore-unfixed, ignores with expiry dates and KEV or EPSS data to keep the list short and honest.
- Scan in CI, keep scanning in the registry, and store SBOMs so new CVEs can be checked in minutes.
- Most OS findings are fixed by rebuilding on a newer pinned base image, not by patching packages by hand.
- Next up is **Non-Root Containers**, which shows why containers should not run as root and how to enforce it in Docker and Kubernetes.
