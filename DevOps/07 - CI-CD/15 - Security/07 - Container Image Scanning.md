# Container Image Scanning

*CI/CD › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-container-image-scanning

Atharv was the only DevOps engineer at a cloud kitchen software company in Gurugram. Fourteen Python microservices ran on Amazon EKS and handled orders for about 900 kitchens. Every image was built `FROM python:3.12-bookworm`, the full Debian based image, because that was what the first developer had used. Nobody had changed it in a year, and nobody had rebuilt the older services in months.

Then the company's biggest customer, a restaurant chain with 300 outlets, sent a security questionnaire. One line asked for a vulnerability report on every production container image. Atharv ran a scanner that evening and counted 1,240 high and critical findings across the 14 images, 38 of them critical. Worse, one image contained an `.env` file with a live AWS access key, copied in by `COPY . .` five months earlier. Every pod pulled a 1.1 GB image, and new nodes took about 90 seconds just to start pods. The customer gave the team six weeks.

![Map of this topic. A black header node called Container Image Scanning points to six parts. What it is, every layer checked. The pipeline gate, scan before push. Inside an image, OS, app and secrets. Fixing findings, slim bases and rebuilds. The tools, Trivy, Grype and ECR. Interview questions, what they really ask.](../images/ci-cd-container-image-scanning/1796025643139-276406408.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Container Image Scanning Is

> 💡 **In one line**
> 
> Container image scanning unpacks a built image, lists every OS package, language library and file inside it, and checks them against vulnerability advisories, secret patterns and configuration rules, so that a risky image is caught before it is pushed or deployed.

Dependency scanning looks at your lockfile. SAST looks at your source code. An image holds much more than either: a whole Linux user space, a language runtime, system libraries like OpenSSL and glibc, and whatever files the Dockerfile copied in. The image is what actually runs in production, so it is the thing that needs checking.

---

## 2. What Lives Inside an Image, and How a Scanner Reads It

| Layer of content | Example in Atharv's image | Typical risk |
|---|---|---|
| Base OS packages | Debian 12 with about 400 packages | Most of the CVE count, often in tools the app never uses |
| Language runtime | Python 3.12, pip | Runtime and bundled tool CVEs |
| App dependencies | FastAPI, starlette, boto3 | Same findings dependency scanning would show |
| Copied files | Source code, a stray .env | Leaked secrets baked into a layer forever |
| Image config | No USER line, so it runs as root | A container escape gets root privileges |

![How an image scanner works, in two rows. First row: the image, local or in a registry. Then unpack layers to read the file system. Then the inventory of OS and app packages, highlighted yellow. Second row: match advisories from distro trackers and GHSA, highlighted yellow. Then extra checks for secrets and config. Then report and gate, with an exit code and an SBOM, shown in black.](../images/ci-cd-container-image-scanning/1796025643874-785849923.png)

*The scanner builds a full parts list of the image, then checks each part.*

The scanner reads package databases inside the image, such as `/var/lib/dpkg/status` on Debian or the RPM database on Red Hat based images, plus Python, Node, Java and Go metadata. It matches each package and version against the distribution's own security tracker and language advisories like GHSA. Using the distro tracker matters, because Debian or Red Hat often backport a fix without changing the upstream version number.

> **Note**
> 
> Deleting a file in a later layer does not remove it from the image. The earlier layer still contains it, and anyone who pulls the image can extract it. Atharv's AWS key was still there even after a later commit removed .env from the repo.

---

## 3. Scanning an Image With Trivy

Trivy from Aqua Security is free, open source and the most common scanner in pipelines. For images it scans for vulnerabilities and secrets by default.

```bash
trivy image --scanners vuln,secret --severity HIGH,CRITICAL orders-api:2.8.0
```

*--scanners picks the checks. --severity hides low and medium findings so the first report is readable.*

This is a trimmed run on Atharv's laptop against the old orders service; your counts and versions will differ as new advisories appear.

```plaintext
2026-11-24T10:41:07+05:30  INFO  [vuln] Vulnerability scanning is enabled
2026-11-24T10:41:07+05:30  INFO  [secret] Secret scanning is enabled
2026-11-24T10:41:12+05:30  INFO  Detected OS  family="debian" version="12.7"

orders-api:2.8.0 (debian 12.7)

Total: 96 (HIGH: 87, CRITICAL: 9)

Library     Vulnerability   Severity  Status        Installed Version  Fixed Version
libexpat1   CVE-2024-45491  CRITICAL  fixed         2.5.0-1            2.5.0-1+deb12u1
zlib1g      CVE-2023-45853  CRITICAL  will_not_fix  1:1.2.13.dfsg-1
...

Python (python-pkg)

Total: 1 (HIGH: 1, CRITICAL: 0)

Library    Vulnerability   Severity  Status  Installed Version  Fixed Version
starlette  CVE-2024-47874  HIGH      fixed   0.38.6             0.40.0

/app/.env (secrets)

Total: 1 (HIGH: 0, CRITICAL: 1)

CRITICAL: AWS (aws-access-key-id)
 /app/.env:3 (added by 'COPY . .')
```

Read three things from this report.

- **Status fixed:** a patched package exists. Rebuilding on a fresh base image or upgrading the pin clears it.
- **Status will_not_fix or affected:** the distribution has no patch for this version. Rebuilding changes nothing; removing the package or accepting the risk are the options.
- **Secrets:** Trivy names the file, line and the Dockerfile instruction that added it. A leaked key must be rotated first, then the image rebuilt and the old tags deleted.

```bash
trivy image --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1 orders-api:2.8.0
echo "exit code: $?"
```

*--ignore-unfixed hides findings that have no fix yet. --exit-code 1 makes Trivy return 1 when anything remains, which fails a CI step.*

---

## 4. The Tools and Where They Run

| Tool | Where it runs | Cost | Typical use |
|---|---|---|---|
| Trivy | CLI, CI, Kubernetes operator | Free, open source (Aqua Security) | trivy image app:1.0 |
| Grype with Syft | CLI and CI | Free, open source (Anchore) | grype app:1.0 --fail-on high |
| Docker Scout | Docker Desktop, CLI, Docker Hub | Free tier, paid plans | docker scout cves app:1.0 |
| Amazon ECR scanning | Registry | Basic is free; enhanced uses Amazon Inspector, billed per image | Scan on push and continuous rescans |
| Microsoft Defender for Containers | Azure Container Registry and AKS | Paid, part of Defender for Cloud | Registry and runtime findings |
| Google Artifact Analysis | Artifact Registry | Billed per scanned image | Automatic scan on push |
| Harbor | Self hosted registry | Free, open source (CNCF) | Trivy built in, block pulls of risky images |

Most teams use two of these: a CLI scanner as the CI gate, and the registry's own scanner for continuous rescans after the push. On AWS, Atharv turned on enhanced scanning for every repository with one command.

```bash
aws ecr put-registry-scanning-configuration \
  --scan-type ENHANCED \
  --rules '[{"scanFrequency":"CONTINUOUS_SCAN","repositoryFilters":[{"filter":"*","filterType":"WILDCARD"}]}]'
```

*Enhanced scanning hands registry scans to Amazon Inspector, which rescans images when new CVEs are published.*

---

## 5. Fixing Findings: Smaller Images and Clear Triage

Atharv's first instinct was to patch package by package. The faster win was to ship fewer packages. A smaller base image removes hundreds of findings in one change.

| Base image | Rough size | Shell and apt | Typical finding count |
|---|---|---|---|
| python:3.12 (full Debian) | About 1 GB | Yes | Highest |
| python:3.12-slim | About 120 to 150 MB | Yes | Much lower |
| gcr.io/distroless/python3-debian12 | Well under 100 MB | No | Lowest, but harder to debug |

A multi stage build installs dependencies in one stage and copies only the result into a clean final stage that runs as a normal user.

```dockerfile
FROM python:3.12-slim-trixie AS build
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

FROM python:3.12-slim-trixie
WORKDIR /app
COPY --from=build /install /usr/local
COPY src/ ./src/
RUN useradd --uid 10001 --no-create-home appuser
USER 10001
EXPOSE 8000
CMD ["uvicorn", "src.main:app", "--host", "0.0.0.0", "--port", "8000"]
```

*Dockerfile, checked with hadolint. The final stage has no compiler or build tools and does not run as root.*

```plaintext
.env
.git
__pycache__/
tests/
*.pem
```

*.dockerignore. This file is what keeps COPY . . from ever picking up secrets again.*

Not every finding can be fixed the same way, so Atharv wrote down one triage path for the team.

![Triage flow for an image finding, top to bottom. A high or critical finding in an image arrives. First question, highlighted yellow: is a fixed version available? If yes, rebuild on a fresh base or upgrade the pin, shown in black. If no, second yellow question: is the package needed at runtime? If no, remove it by moving to a slim or distroless base. If yes, accept with an expiry date in .trivyignore with an owner, shown in grey.](../images/ci-cd-container-image-scanning/1796025644492-883559397.png)

*Rebuild when a fix exists, remove what you do not need, and accept the rest only with a deadline.*

```plaintext
CVE-2023-45853 exp:2027-03-31
```

*.trivyignore. The exp date makes the exception expire, so someone must look at it again.*

---

## 6. The Pipeline Gate and Continuous Rescans

The gate belongs between `docker build` and `docker push`. An image that fails never reaches the registry, so it can never be deployed.

```yaml
name: image-scan

on:
  pull_request:
  push:
    branches: [main]
  schedule:
    - cron: "30 0 * * 1"

permissions:
  contents: read

jobs:
  build-and-scan:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5

      - name: Build image
        run: docker build --pull -t orders-api:${{ github.sha }} .

      - name: Scan image with Trivy
        run: |
          docker run --rm \
            -v /var/run/docker.sock:/var/run/docker.sock \
            -v "$PWD:/work" -w /work \
            aquasec/trivy:0.58.1 image \
            --scanners vuln,secret \
            --severity HIGH,CRITICAL \
            --ignore-unfixed \
            --ignorefile .trivyignore \
            --exit-code 1 \
            orders-api:${{ github.sha }}

      - name: Write SBOM
        if: always()
        run: |
          docker run --rm \
            -v /var/run/docker.sock:/var/run/docker.sock \
            -v "$PWD:/work" -w /work \
            aquasec/trivy:0.58.1 image \
            --format cyclonedx --output sbom.cdx.json \
            orders-api:${{ github.sha }}

      - uses: actions/upload-artifact@v4
        if: always()
        with:
          name: sbom
          path: sbom.cdx.json
```

*.github/workflows/image-scan.yml, checked with actionlint. The weekly cron at 00:30 UTC on Monday is 6 AM IST.*

- **--pull:** makes docker build fetch the newest base image instead of a stale cached one, so patched packages arrive with every build.
- **Pinned scanner image:** aquasec/trivy is pinned to a tested version, so a scanner upgrade never changes the gate without anyone noticing.
- **SBOM:** a CycloneDX software bill of materials lists every component in the image. When the next big CVE lands, you search SBOMs instead of rescanning everything.
- **schedule:** a weekly rebuild and scan catches new CVEs in images whose code has not changed.

> 💡 **Scan results expire**
> 
> A clean scan is true only for the day it ran. New CVEs are published every day, so an image that passed in June can be full of known critical bugs by December. That is why registry rescans and scheduled rebuilds matter as much as the CI gate.

---

## 7. Atharv's Six Weeks

1. **Rotate the key:** deactivate the leaked AWS key in IAM, check CloudTrail for its use, and delete the old image tags from ECR.
2. **Add .dockerignore:** to all 14 repos, so secrets and the .git folder stay out of every build context.
3. **Switch bases:** move to multi stage builds on python:3.12-slim-trixie with a non root user, two services per day.
4. **Gate in report mode:** run the Trivy step with continue-on-error for one week, then turn the gate on for fixable high and critical findings.
5. **Rescan in the registry:** enable ECR enhanced scanning and route new critical findings to the team channel.
6. **Rebuild weekly:** schedule a Monday rebuild and keep .trivyignore entries short, owned and dated.

At the end of six weeks the 14 images held 31 findings in total, none critical, and every remaining one was either unfixed upstream or listed with an owner and expiry. Image size dropped from 1.1 GB to about 180 MB, and pod start time on fresh nodes fell from about 90 seconds to about 15. The customer accepted the report, and a month later the gate blocked a pull request that pinned an old Pillow version with a high severity fix available.

---

## 8. Common Myths

**✅ Pros**

- Reality: official base images still carry CVEs, and old tags never get patched, so rebuild regularly.
- Reality: an image scanned clean last month can have new critical CVEs today.
- Reality: removing unused packages cuts more findings than patching them one by one.
- Reality: image scanners also find baked in secrets and run as root configs.

**❌ Cons**

- Myth: official images from Docker Hub are always safe.
- Myth: once an image passes the scan, it stays clean.
- Myth: the only way to lower the count is to patch every package.
- Myth: image scanners only look for CVEs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Scanning after push only | Risky images are already in the registry and deployable | Gate between build and push |
| Failing on unfixed CVEs | Builds stay red with nothing anyone can do | Use --ignore-unfixed and track the rest |
| No .dockerignore | Secrets and .git land in image layers | Exclude .env, keys and .git from the build context |
| Building on cached base images | Old vulnerable packages stay forever | docker build --pull and weekly rebuilds |
| Using the latest tag of the scanner | The gate changes behaviour without warning | Pin the scanner version and upgrade on purpose |

---

## 10. Interview Questions on This Topic

Image scanning comes up in DevOps, platform and Kubernetes interviews, often as a scenario question.

| Question | What a strong answer includes |
|---|---|
| Where do you scan images? | CI gate before push, registry rescans after, optional admission checks in the cluster |
| Why do images have so many CVEs? | Full base OS packages, mostly unused; fix with slim or distroless bases |
| Fixed vs will_not_fix? | Rebuild clears fixed ones; unfixed need removal or a dated exception |
| You found a secret in an image. Now what? | Rotate it first, check usage logs, rebuild with .dockerignore, delete old tags |
| What is an SBOM and why keep one? | A full component list per image, searched when a new CVE lands |

#### A weak answer and a strong one

> We scan our Docker images with Trivy and fix the vulnerabilities it finds.

> We scan between build and push with a pinned Trivy, failing on fixable high and critical findings and on secrets. ECR enhanced scanning rescans images as new CVEs appear, and a weekly rebuild with --pull picks up patched bases. The biggest win was moving from full Debian to slim multi stage builds: our findings went from 1,240 to 31 and images from 1.1 GB to 180 MB. Unfixed CVEs go into .trivyignore with an owner and expiry, and we keep a CycloneDX SBOM per image.

The strong answer covers where the scans run, what fails the build, how findings shrink, and how exceptions are controlled, with numbers.

---

## 11. Try This Today

This takes about 30 minutes and needs only Docker on your machine.

- **Scan a full image:** `docker run --rm -v /var/run/docker.sock:/var/run/docker.sock aquasec/trivy:0.58.1 image --severity HIGH,CRITICAL python:3.12-bookworm` and note the total.
- **Scan a slim image:** repeat with `python:3.12-slim` and compare the counts and sizes from `docker images`.
- **Plant a fake secret:** build a tiny image that copies a file containing `AWS_ACCESS_KEY_ID=AKIAIOSFODNN7EXAMPLE`, the documented example key, and see whether Trivy flags it.
- **Make an SBOM:** run the same Trivy image with `--format cyclonedx` and open the JSON to see every component.

---

## 12. Key Takeaways

- Image scanning checks OS packages, language libraries, secrets and config inside the image that actually runs.
- Gate between build and push, failing on fixable high and critical findings and on secrets.
- Slim or distroless multi stage images remove more findings than package by package patching.
- Registry rescans, weekly rebuilds with --pull and SBOMs handle CVEs published after the push.
- Unfixed findings need an owner and an expiry date, and leaked secrets need rotation before anything else.
- Next up is **Secure Pipelines**, which protects the CI/CD system itself: runners, tokens, permissions and the path from commit to production.
