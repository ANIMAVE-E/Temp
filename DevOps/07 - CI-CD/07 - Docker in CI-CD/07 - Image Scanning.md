# Image Scanning

*CI/CD › Docker in CI/CD*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-image-scanning

Sara ran DevOps for a health tech startup in Chennai that sold appointment and lab report software to hospitals. The team shipped 23 services as Docker images to Amazon ECR, and nobody had ever looked inside those images for known security holes. The pipeline built, tested and deployed. That felt like enough.

Then a large hospital chain, about to sign a contract worth ₹40 lakh a year, sent its security team to review the platform. They pulled one image, the lab reports service, and ran a free open source scanner against it. The report listed 14 critical vulnerabilities, including the famous Log4Shell bug in a two year old logging library. The contract was put on hold with a simple message: fix this, show us how you will keep it fixed, then we talk.

Sara had two weeks. Fixing one image was easy. Making sure no vulnerable image ever reached production again was the real job, and that job is image scanning in the pipeline.

![Map of this topic. A black header node reads Image Scanning and points to six parts. What it is, known CVEs in your image. How a scanner works, inventory then match. Your first scan, trivy image explained. Gating the pipeline, exit codes and severities. Scanners and rescans, Trivy, Grype, ECR and SBOM. Interview questions, what they really ask.](../images/ci-cd-image-scanning/1796024929621-713087890.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Image Scanning Is

> 💡 **In one line**
> 
> Image scanning lists every package inside a container image, from OS libraries to application dependencies, and checks each one against public vulnerability databases to report known security issues, how severe they are and which version fixes them.

Most of the code in your image is not yours. A typical Java image carries a Linux userland with a few hundred packages, a Java runtime and dozens of third party jars. Each of these can have a **CVE**, a Common Vulnerabilities and Exposures entry, which is a public ID for a known security flaw, like `CVE-2021-44228` for Log4Shell.

A scanner does not run your app or attack it. It reads the image like an inventory list and compares versions. That makes it fast enough to run on every pull request, which is exactly where it belongs in CI/CD.

> You cannot fix what you have not listed. A scanner gives you the list.

---

## 2. How a Scanner Works

Every popular scanner follows the same basic steps.

![Scanner flow in two rows. First row from left to right: a container image, layers from a registry. Unpack layers, read the filesystem. Package inventory, from dpkg, apk, jars and npm, highlighted in yellow. Second row: match advisories using distro, GitHub and NVD data, highlighted in yellow. Report with CVE, severity and fixed version, shown in black as the outcome.](../images/ci-cd-image-scanning/1796024930556-325861984.png)

*A scanner is an inventory step followed by a lookup step.*

- **Unpack:** the scanner reads the image layers, from a registry, a tar file or the local Docker engine.
- **Inventory:** it reads package databases, such as `/var/lib/dpkg/status` on Debian and Ubuntu or `/lib/apk/db/installed` on Alpine, plus language files like jar manifests, `package-lock.json`, `go.sum` and Python metadata. This list is the image's SBOM, a software bill of materials.
- **Match:** each package and version is compared with advisories from Linux distributions, the GitHub Advisory Database, the NVD and others.
- **Report:** for each match you get the CVE ID, severity (LOW, MEDIUM, HIGH, CRITICAL), installed version and the version that fixes it, if one exists.

> **Note**
> 
> Distribution advisories matter. Debian or Ubuntu often backport a fix into an older version number, like `2.36-9+deb12u3`. Good scanners use the distro's own data, so they do not flag a package as vulnerable just because its upstream version number looks old.

---

## 3. Your First Scan with Trivy

Trivy from Aqua Security is a free, open source scanner and one of the most used in CI pipelines. It runs as a single binary or as a container image. This is the scan Sara ran first.

```bash
trivy image --severity HIGH,CRITICAL medibook-reports:2.3.0
```

*--severity limits the report to the levels you care about first.*

This is a trimmed version of the output from that scan. The table borders are removed to fit the page, and your findings will differ with the image and the date, because the database updates daily.

```plaintext
medibook-reports:2.3.0 (debian 12.1)
Total: 61 (HIGH: 49, CRITICAL: 12)

Library  Vulnerability   Severity  Status  Installed Version  Fixed Version
libc6    CVE-2023-4911   HIGH      fixed   2.36-9+deb12u1     2.36-9+deb12u3
...

Java (jar)
Total: 4 (HIGH: 2, CRITICAL: 2)

Library                                         Vulnerability   Severity  Installed  Fixed Version
org.apache.logging.log4j:log4j-core (app.jar)   CVE-2021-44228  CRITICAL  2.14.1     2.15.0, 2.12.2, 2.3.1
org.springframework:spring-beans (app.jar)      CVE-2022-22965  CRITICAL  5.3.17     5.3.18, 5.2.20
...
```

Read it in two parts. The first block is the operating system: the base image was Debian 12.1, more than two years old, and most findings came from there. The second block is the application's jars, where Log4Shell and Spring4Shell sat. Twelve critical plus two critical gives the 14 the hospital found.

- **Status fixed:** a newer version with the fix exists. These are the ones you can act on today.
- **Status affected or will_not_fix:** no fix is available yet, or the distro has decided not to fix it. These need a judgement call.
- **Fixed Version:** tells you exactly what to upgrade to. For OS packages, rebuilding on a current base image usually picks it up.

---

## 4. Gating the Pipeline

A report nobody reads changes nothing. To make scanning a real control, the scanner must fail the CI job when it finds something you have decided is not acceptable.

```bash
trivy image --exit-code 1 --severity CRITICAL --ignore-unfixed medibook-reports:2.3.0
echo $?
```

*Exit with code 1 only for critical findings that have a fix.*

```plaintext
1
```

- **--exit-code 1:** makes Trivy return 1 when it finds matching vulnerabilities. By default it returns 0 even with findings, so a pipeline would never fail.
- **--severity:** decides which levels can fail the build. Many teams start with CRITICAL, then add HIGH once the backlog is clear.
- **--ignore-unfixed:** skips findings with no fix yet, so developers are only blocked by things they can actually fix.
- **--ignorefile:** points to a file of accepted risks, so reviewed exceptions do not fail every build.

Exceptions should be written down, reviewed and temporary. Trivy's YAML ignore file supports a reason and an expiry date, after which the finding starts failing builds again.

```yaml
vulnerabilities:
  - id: CVE-2023-45853
    statement: MiniZip is not used by the app, risk accepted by security
    expired_at: 2027-02-20
```

*.trivyignore.yaml. Checked with yamllint.*

Sara agreed a simple policy with the hospital's security team.

| Finding | Action | Deadline |
|---|---|---|
| CRITICAL with a fix | Build fails, fix before merge | Now |
| HIGH with a fix | Build fails on main, ticket raised | Within 7 days |
| CRITICAL or HIGH without a fix | Tracked, rescanned daily | As soon as a fix ships |
| Reviewed false positive or unused code | Entry in the ignore file with a reason | Expires in 90 days |
| MEDIUM and LOW | Reported, fixed during regular base image updates | Next monthly refresh |

---

## 5. Scanning in GitHub Actions

The scan runs on every pull request and every push to main. The image is built and loaded on the runner, scanned, and only pushed if the scan passes.

```yaml
name: image-scan
on:
  pull_request:
  push:
    branches: [main]
jobs:
  scan:
    runs-on: ubuntu-latest
    permissions:
      contents: read
    steps:
      - uses: actions/checkout@v5
      - uses: docker/setup-buildx-action@v3
      - uses: docker/build-push-action@v6
        with:
          context: .
          load: true
          tags: medibook-reports:${{ github.sha }}
      - name: Scan image with Trivy
        run: |
          docker run --rm \
            -v /var/run/docker.sock:/var/run/docker.sock \
            -v "$PWD:/src:ro" \
            aquasec/trivy:0.58.1 image \
            --exit-code 1 \
            --severity HIGH,CRITICAL \
            --ignore-unfixed \
            --ignorefile /src/.trivyignore.yaml \
            "medibook-reports:${{ github.sha }}"
```

*Checked with actionlint and yamllint. Pin the scanner to an exact version you have reviewed, and update it on purpose.*

- **load: true:** keeps the built image in the runner's Docker engine so the scanner can read it without pushing first.
- **docker.sock mount:** lets the Trivy container read images from the runner's Docker engine.
- **Pinned scanner version:** scanners run inside your pipeline with access to your code, so treat them like any other dependency. Pin the version, or better the image digest, and update deliberately.
- **Push after scan:** add the push or deploy steps after this one. If the scan fails, they never run.

![Pipeline gate from top to bottom. Pull request opened or push to main. Build image, loaded on the runner. Trivy scan for HIGH and CRITICAL fixable findings, highlighted in yellow. With findings, a grey box: job fails, PR blocked, report shown. When clean, a black box: push to registry, then deploy.](../images/ci-cd-image-scanning/1796024931387-7837403.png)

*The scan sits between build and push, so vulnerable images never reach the registry.*

---

## 6. Choosing a Scanner and Rescanning Later

Trivy is not the only option. Most teams use one scanner in CI and the registry's own scanning as a second layer.

| Scanner | Type | Where it fits |
|---|---|---|
| Trivy (Aqua Security) | Open source CLI | CI pipelines, also scans IaC files, secrets and SBOMs |
| Grype (Anchore) | Open source CLI | CI pipelines, pairs with Syft for SBOM generation |
| Docker Scout | Built into Docker Desktop and CLI, free tier | Developers checking images locally with docker scout cves |
| Amazon ECR image scanning | Managed, basic or enhanced with Amazon Inspector | Scan on push and continuous rescans of images in ECR |
| Microsoft Defender for Containers | Managed | Images in Azure Container Registry |
| Snyk Container | Commercial with a free tier | Teams that want fix advice and developer dashboards |

#### Why scanning once is not enough

An image that was clean on Monday can be vulnerable on Thursday. Nothing in the image changed, but a new CVE was published. So images that are already running must be rescanned. Two easy ways: turn on continuous scanning in the registry (ECR enhanced scanning does this), or save an SBOM at build time and scan it again every day.

```bash
trivy image --format cyclonedx --output sbom.cdx.json medibook-reports:2.4.0
trivy sbom --severity HIGH,CRITICAL sbom.cdx.json
```

*Generate a CycloneDX SBOM once, then rescan the SBOM on a schedule without pulling the image again.*

---

## 7. Sara's Pipeline, Fixed Properly

1. **Scan everything once:** run Trivy against all 23 images in ECR and sort findings by service and severity.
2. **Fix the base first:** rebuild on current base images, here `eclipse-temurin:21-jre` on Ubuntu 24.04, which cleared most OS findings in one go.
3. **Upgrade dependencies:** move log4j-core and Spring to current patched versions, then rerun the tests.
4. **Gate the pipeline:** add the Trivy step with `--exit-code 1`, starting with CRITICAL and adding HIGH a week later.
5. **Write the policy:** agree deadlines per severity and keep exceptions in a reviewed ignore file with expiry dates.
6. **Rescan daily:** turn on ECR enhanced scanning and send new critical findings to the team's Slack channel.

```bash
trivy image --severity HIGH,CRITICAL --ignore-unfixed medibook-reports:2.4.0
```

*The same scan on the rebuilt image.*

```plaintext
medibook-reports:2.4.0 (ubuntu 24.04)
Total: 0 (HIGH: 0, CRITICAL: 0)

Java (jar)
Total: 0 (HIGH: 0, CRITICAL: 0)
```

In nine working days, all 23 images went from 14 critical findings at worst to zero fixable HIGH or CRITICAL findings. Sara sent the hospital the pipeline config, the policy table and a week of clean scan reports. The contract was signed the following month.

> 💡 **What changed**
> 
> The team did not become security experts overnight. A scanner gave them the list, the pipeline gate made sure the list could not grow again, and daily rescans caught new CVEs in images already running.

---

## 8. Common Myths

**✅ Pros**

- Reality: a scanner finds known CVEs in packages; you still need code review, SAST and runtime security.
- Reality: a clean image today can be vulnerable tomorrow, so running images must be rescanned.
- Reality: most findings come from old base images, and rebuilding on a current base fixes many at once.
- Reality: a gate with an agreed policy and expiring exceptions blocks only what the team can fix.

**❌ Cons**

- Myth: a clean scan means the image is secure.
- Myth: scanning once at build time is enough.
- Myth: every finding needs a code change in your app.
- Myth: failing builds on vulnerabilities will stop all delivery.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running Trivy without --exit-code 1 | The job passes even with critical findings | Set an exit code and a severity threshold |
| Blocking on every severity from day one | Hundreds of failures, and the team turns the scan off | Start with fixable CRITICAL, then tighten |
| Ignoring findings forever | Accepted risks pile up and are never reviewed | Add a reason and an expiry date to every exception |
| Scanning only after pushing to production | Vulnerable images are already running | Scan between build and push in CI |
| Fixing CVEs one package at a time with apt upgrade | Images drift and builds stop being repeatable | Rebuild on a current, pinned base image |

---

## 10. Interview Questions on This Topic

Image scanning is a standard question in DevSecOps and CI/CD rounds, especially at companies that handle payments or health data.

| Question | What a strong answer includes |
|---|---|
| What does an image scanner do? | Builds a package inventory and matches versions against CVE advisories |
| Where in the pipeline do you scan? | After build, before push, plus continuous rescans in the registry |
| How do you avoid blocking developers on noise? | Severity threshold, ignore unfixed, reviewed exceptions with expiry |
| What is an SBOM and why keep it? | A list of every component; lets you rescan or answer "are we affected?" quickly |
| A new critical CVE is announced. What do you do? | Search SBOMs or rescan, find affected images, rebuild with the fix, redeploy |

#### A weak answer and a strong one

> We use a scanner to check our images for vulnerabilities.

> We run Trivy in CI after the image is built and before it is pushed, with --exit-code 1 for fixable HIGH and CRITICAL findings. Exceptions go into a reviewed ignore file with an expiry date. ECR enhanced scanning rescans running images daily, and we keep an SBOM per release. When we started, our worst image had 14 critical CVEs, mostly from an old Debian base and an old log4j. Rebuilding on a current base and upgrading two libraries took it to zero.

The strong answer covers where the scan sits, how it fails the build, how exceptions are controlled, what happens after deployment, and a real result.

---

## 11. Try This Today

This takes about 20 minutes and costs nothing.

- **Install Trivy:** on a Mac run `brew install trivy`; on Linux follow the install page in the Trivy docs.
- **Scan an old image:** run `trivy image --severity HIGH,CRITICAL python:3.8-slim` and count the findings. Python 3.8 is end of life.
- **Compare with a current one:** scan a current slim Python image and compare the totals.
- **Try the gate:** run the same scan with `--exit-code 1 --ignore-unfixed` and check `echo $?`.
- **Make an SBOM:** generate a CycloneDX SBOM with `--format cyclonedx` and scan it with `trivy sbom`.

---

## 12. Key Takeaways

- Image scanning lists every package in an image and matches it against known CVEs, with severity and fixed version.
- Most findings come from old base images, so rebuilding on a current base fixes many at once.
- Fail the pipeline with --exit-code 1 and a clear severity policy, between build and push.
- Keep exceptions in a reviewed ignore file with reasons and expiry dates.
- New CVEs appear every day, so rescan running images and keep an SBOM for each release.
- Next up is **Image Versioning**, which covers how to tag images with versions and commit SHAs so you always know exactly what is running and can roll back safely.
