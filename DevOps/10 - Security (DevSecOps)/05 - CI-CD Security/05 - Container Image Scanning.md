# Container Image Scanning

*Security (DevSecOps) › CI/CD Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-container-image-scanning

Rohan was a platform engineer at a logistics startup in Gurugram that handled about 1.5 lakh parcel deliveries a day. The company ran 22 services on Amazon EKS, and every service image lived in Amazon ECR. Most Dockerfiles had been copied from one template written three years earlier, which started with `FROM node:18`, the full Debian based image, and installed curl, git and vim "for debugging".

In August the company applied for an ISO 27001 certificate, and the new security lead turned on Amazon Inspector enhanced scanning for the ECR registry. The next morning the dashboard showed 4,812 findings across 22 images, 61 of them critical. The images were about 1.1 GB each, Node 18 had reached end of life months earlier, and nobody could say which findings mattered. Deploys took 9 minutes, mostly pulling those heavy images onto new nodes. The auditor's visit was in five weeks.

![Map of this topic. A black header box reads Container Image Scanning and points to six parts. The idea, scan what ships. Image layers, OS, runtime and deps. The tools, Trivy, Docker Scout and ECR. Smaller images, fewer packages. Security at work, Rohan's 4,812 findings. Interview questions, what they really ask.](../images/security-devsecops-container-image-scanning/1796024445337-408890124.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Container Image Scanning Is

> 💡 **In one line**
> 
> Container image scanning is the automated check that opens a built container image, lists every operating system package and language library inside every layer, and compares their exact versions with vulnerability databases, so that known security bugs are found before the image runs and again whenever new bugs are published.

In the previous topic, dependency scanning checked the lockfiles in your repository. An image contains much more than that. It carries a whole Linux userland from the base image: libc, OpenSSL, zlib, a shell, package managers and anything else the Dockerfile installed. None of that appears in your `package-lock.json`, but all of it runs in production.

So the rule is simple: scan the artifact you actually deploy. A clean repository scan with a vulnerable base image still ships a vulnerable container.

> Your Dockerfile has ten lines. The image it builds can have four hundred packages.

---

## 2. What Lives Inside an Image

An image is a stack of read only layers. Each instruction in the Dockerfile that changes the file system adds one. A scanner unpacks them and reads the package records each layer leaves behind.

![A top to bottom chain. A black box, image shipment-api:1.4.2, a stack of layers, points to the base OS layer with Debian packages such as zlib and openssl. Then the runtime layer with Node.js and its bundled npm. Then app dependencies, node_modules from the lockfile. Then your code, the src folder and config files. At the bottom a yellow box, the scanner, reads package lists in every layer.](../images/security-devsecops-container-image-scanning/1796024446373-949243828.png)

*The scanner looks at every layer, not only the code you copied in.*

| Layer | Where the scanner reads it | Typical findings |
|---|---|---|
| Base OS | /var/lib/dpkg/status on Debian, /lib/apk/db/installed on Alpine, the rpm database on RHEL based images | zlib, openssl, glibc, curl, perl |
| Language runtime | Files that Node, Python or Java install into the image | Bundled npm tools such as cross-spawn |
| App dependencies | package-lock.json, requirements files, JARs | The same CVEs dependency scanning finds |
| Your additions | Anything you apt-get install or copy in | Debug tools you forgot to remove |

> **Note**
> 
> Deleting a file in a later layer does not remove it from the image. It is still in the earlier layer and still gets scanned. Use multi stage builds so unwanted files never reach the final image.

---

## 3. Scanning an Image With Trivy

Trivy is a free, open source scanner from Aqua Security and the most common choice in CI pipelines. It scans local images, remote registry images and tarballs. This is the run Rohan did on a laptop against the old shipment service image; your counts will differ.

```bash
trivy image --scanners vuln --severity HIGH,CRITICAL shipment-api:1.4.2
```

*Scan only for vulnerabilities, and show only high and critical ones.*

```plaintext
2026-11-30T11:02:17+05:30  INFO  [vuln] Vulnerability scanning is enabled
2026-11-30T11:02:21+05:30  INFO  Detected OS  family="debian" version="12.8"
2026-11-30T11:02:21+05:30  INFO  [debian] Detecting vulnerabilities...  os_version="12" pkg_num=412

shipment-api:1.4.2 (debian 12.8)

Total: 187 (HIGH: 171, CRITICAL: 16)

Library     Vulnerability   Severity  Status        Installed Version  Fixed Version
zlib1g      CVE-2023-45853  CRITICAL  will_not_fix  1:1.2.13.dfsg-1
libexpat1   CVE-2024-45491  CRITICAL  fixed         2.5.0-1            2.5.0-1+deb12u1
...

usr/local/lib/node_modules/npm/node_modules/cross-spawn/package.json (node-pkg)

Total: 1 (HIGH: 1, CRITICAL: 0)

Library      Vulnerability   Severity  Status  Installed Version  Fixed Version
cross-spawn  CVE-2024-21538  HIGH      fixed   7.0.3              7.0.5, 6.0.6
```

Read the **Status** column carefully. `fixed` means a patched package exists and you can rebuild to get it. `will_not_fix` or `affected` means the distribution has no patch yet, and rebuilding will not help. The second block shows a finding inside npm itself, which the Node base image bundles even if your app never calls it.

#### Useful flags

- **--ignore-unfixed:** hides findings with no available fix, so the gate fails only on things you can act on.
- **--exit-code 1:** returns 1 when findings remain, which fails the CI step.
- **--format json --output report.json:** saves machine readable results for dashboards or tickets.
- **--ignorefile:** points to a .trivyignore file of accepted risks.

```plaintext
CVE-2023-45853 exp:2027-03-31
```

*.trivyignore. The exp date makes the exception expire, so someone has to look at it again.*

---

## 4. The Scanner Landscape

Every major registry and cloud now offers image scanning. The engines differ, but the idea is the same.

| Tool | Where it runs | Cost | Notes |
|---|---|---|---|
| Trivy | Laptop, CI, Kubernetes operator | Free, open source | Also scans IaC, secrets and SBOMs |
| Grype | Laptop, CI | Free, open source | From Anchore, pairs with Syft for SBOMs |
| Docker Scout | Docker Desktop, CLI, Docker Hub | Free tier, paid plans | docker scout cves and docker scout recommendations |
| Amazon ECR basic scanning | ECR, on push or manual | No extra charge | Operating system packages |
| Amazon ECR enhanced scanning | ECR with Amazon Inspector | Paid per image scanned | OS and language packages, continuous rescans |
| Microsoft Defender for Containers | Azure Container Registry | Paid | Scans images in ACR and running images |
| Artifact Analysis | Google Artifact Registry | Paid per image | Automatic scanning on push |

```bash
docker scout cves --only-severity critical,high shipment-api:1.4.2
docker scout recommendations shipment-api:1.4.2
```

*Docker Scout lists CVEs and suggests base image tags with fewer of them.*

```bash
aws ecr describe-image-scan-findings \
  --repository-name shipment-api \
  --image-id imageTag=1.4.2 \
  --query 'imageScanFindings.findingSeverityCounts'
```

*Reading the ECR results from the CLI. It needs AWS credentials with ECR read access.*

```plaintext
{
    "CRITICAL": 16,
    "HIGH": 171,
    "MEDIUM": 402,
    "LOW": 233
}
```

---

## 5. The Biggest Fix: A Smaller Base Image

Rohan's first instinct was to patch package by package. The better move was to stop shipping packages the app never used. Every package you remove is a package that can never have a CVE.

| Base image | What is inside | Trade off |
|---|---|---|
| node:22 (full Debian) | Compilers, git, curl, hundreds of packages | Largest and the most findings |
| node:22-bookworm-slim | Minimal Debian plus Node | Much smaller, still has a shell and apt |
| node:22-alpine | Alpine with musl libc | Small, but some native modules behave differently |
| gcr.io/distroless/nodejs22-debian12 | Node runtime and few libraries, no shell | Very few findings, harder to exec into |
| Chainguard images | Minimal images rebuilt often | Free tags limited, older versions need a paid plan |

A multi stage build installs dependencies in a normal image and copies only the result into a minimal one:

```dockerfile
FROM node:22-bookworm-slim AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev
COPY src ./src

FROM gcr.io/distroless/nodejs22-debian12:nonroot
WORKDIR /app
COPY --from=build /app /app
EXPOSE 3000
CMD ["src/server.js"]
```

*Checked with hadolint. The distroless image already uses node as its entrypoint, so CMD only names the script.*

- **Build stage:** has npm and a shell, and is thrown away after the build.
- **Final stage:** has no shell, no apt and no npm, so the npm bundled cross-spawn finding disappears completely.
- **:nonroot tag:** runs as an unprivileged user, which also helps in the Kubernetes security topics later.

> 💡 **Fewer packages beats faster patching**
> 
> Patching keeps you level with new CVEs. Removing packages takes them off the board for good. Teams that move to slim or distroless images usually see their findings drop sharply in a day, before they patch anything.

---

## 6. Scanning in the Pipeline and in the Registry

Scanning happens at two moments. In CI, a gate stops a bad image from being pushed. In the registry, continuous rescans catch CVEs published after the push.

```yaml
name: image-scan

on:
  pull_request:
    branches: [main]

permissions:
  contents: read

jobs:
  build-and-scan:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4

      - name: Build image
        run: docker build -t shipment-api:${{ github.sha }} .

      - name: Scan image with Trivy
        run: |
          docker run --rm \
            -v /var/run/docker.sock:/var/run/docker.sock \
            -v "$PWD/.trivyignore:/work/.trivyignore:ro" \
            aquasec/trivy:0.58.1 image \
            --scanners vuln \
            --severity HIGH,CRITICAL \
            --ignore-unfixed \
            --ignorefile /work/.trivyignore \
            --exit-code 1 \
            shipment-api:${{ github.sha }}
```

*.github/workflows/image-scan.yml, checked with actionlint. The Trivy image is pinned to a version the team has tested.*

![Two rows of flow. Top row: the CI build runs docker build, then the yellow scan gate fails on fixable high findings, then the image is pushed to Amazon ECR. Bottom row continues: the registry rescans with Amazon Inspector, a new CVE raises a finding, shown in yellow, and the black box reads weekly rebuild with a fresh base image.](../images/security-devsecops-container-image-scanning/1796024447218-744395988.png)

*The CI gate blocks known problems. Registry rescans and weekly rebuilds handle problems found later.*

Rohan also turned on scheduled rebuilds. Even with no code change, a weekly rebuild pulls the latest patched base image, which clears most `fixed` findings without anyone touching a Dockerfile.

---

## 7. Rohan's Five Weeks

1. **Measure:** exported the Inspector findings and grouped them by base image. 19 of 22 services shared the same `node:18` template.
2. **Upgrade the runtime:** moved every service to Node 22, which is still supported, and fixed two small breaking changes.
3. **Shrink:** switched to the multi stage distroless Dockerfile. Image size fell from about 1.1 GB to about 190 MB.
4. **Gate:** added the Trivy workflow to every repo with `--ignore-unfixed` and a .trivyignore that needed an expiry date for each entry.
5. **Debug differently:** replaced the habit of exec into the container with `kubectl debug` using an ephemeral debug container.
6. **Stay fresh:** scheduled weekly rebuilds and kept Inspector continuous scanning on.

When the auditor arrived, the registry showed zero critical findings and 11 high findings, all marked unfixed upstream with an owner and review date. Deploys dropped from 9 minutes to under 3 because nodes pulled far smaller images.

---

## 8. Common Myths

**✅ Pros**

- Reality: the base image usually holds most findings, so scanning the repo alone misses them.
- Reality: an image that was clean at push can have critical CVEs next month.
- Reality: many findings have no fix yet; gate on fixable ones and track the rest.
- Reality: distroless and slim images remove whole classes of findings at once.

**❌ Cons**

- Myth: if the code dependencies are clean, the image is clean.
- Myth: scanning once at build time is enough.
- Myth: every critical finding must block the release.
- Myth: a bigger image with more tools is easier and just as safe.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using the full node or python image in production | Hundreds of unused packages, thousands of findings | Use slim or distroless with a multi stage build |
| Deleting tools with rm in a later layer | The files stay in the earlier layer and still get scanned | Never install them in the final stage |
| Failing on unfixed CVEs | Builds stay red with nothing anyone can do | Use --ignore-unfixed and track them separately |
| Using a floating :latest scanner image | Results change when the scanner updates | Pin the scanner version and update it on purpose |
| Never rebuilding stable services | Old base images collect CVEs for months | Rebuild on a weekly schedule |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How is image scanning different from dependency scanning? | Images add OS packages and runtime files from the base image |
| Where do you scan images? | CI gate before push, plus continuous registry rescans |
| How do you reduce findings fast? | Slim or distroless base, multi stage builds, newer runtime |
| What does will_not_fix mean in Trivy? | The distribution has no patch planned, so rebuilding will not clear it |
| How do you handle a CVE with no fix? | Assess exposure, document an expiring exception, watch for a fix |

#### A weak answer and a strong one

> We use Trivy and fix all the critical vulnerabilities it shows.

> We scan every image in CI with Trivy and fail on fixable high and critical findings, with expiring exceptions for the rest. ECR enhanced scanning rescans continuously, and services rebuild weekly to pick up patched base images. Our biggest win was moving from full Node images to distroless with multi stage builds, which cut findings from over 4,000 to a handful and images from 1.1 GB to about 190 MB.

The strong answer covers both scan points, handles unfixable findings honestly and names a measurable result.

---

## 11. Try This Today

- **Step 1:** install Trivy and run `trivy image --severity HIGH,CRITICAL node:22`. Note the total.
- **Step 2:** run the same command on `node:22-bookworm-slim` and on `gcr.io/distroless/nodejs22-debian12`. Compare the totals.
- **Step 3:** add `--ignore-unfixed` to each run and see how many findings are actually actionable.
- **Step 4:** build a tiny Express app with the multi stage Dockerfile from this lesson and scan the result. All of this is free and runs on your laptop.

---

## 12. Key Takeaways

- Scan the image you deploy, because base images bring OS packages that repository scans never see.
- Trivy, Grype and Docker Scout are free starting points; ECR, ACR and Artifact Registry offer built in scanning.
- Gate CI on fixable high and critical findings, with expiring exceptions for the rest.
- Slim or distroless base images and multi stage builds remove more risk than patching ever will.
- Continuous registry scans and weekly rebuilds handle CVEs published after the push.
- Next up is **Artifact Integrity**, which makes sure the image you scanned is exactly the image that runs, using digests, signatures and provenance.
