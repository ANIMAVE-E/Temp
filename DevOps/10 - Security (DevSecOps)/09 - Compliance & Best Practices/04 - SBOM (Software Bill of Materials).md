# SBOM (Software Bill of Materials)

*Security (DevSecOps) › Compliance & Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-sbom-software-bill-of-materials

Avni was the only DevSecOps engineer at a lending software company in Pune. The product, a loan origination platform, ran as 64 microservices packed into 180 container images, and six cooperative banks used it every day. On a Saturday in March 2024 the xz utils backdoor made the news. By lunch the CTO had a simple question on Slack: *are we affected?*

Nobody could answer quickly. Avni and one teammate pulled every image from the registry, ran package listings inside each one and grepped for `liblzma` and `xz-utils`. It took two full days and about 40 GB of downloads to prove the company was safe. Then in 2026 one of the banks sent a vendor security questionnaire with a new line in it: **share a Software Bill of Materials in CycloneDX or SPDX format for every release, within 7 days of the release**. Avni realised the two problems were the same problem, and that it was time to solve it properly.

![Map of this topic. At the top is a black header node, SBOM. It points to six parts in two rows of three. Top row: what an SBOM is, a software ingredient list, in yellow. CycloneDX and SPDX, two standard formats. Generating one, with Syft, Trivy and buildx. Bottom row: in the pipeline, sign, store and scan, in yellow. Avni's quick answer, the bank drill. And interview questions, what they really ask.](../images/security-devsecops-sbom-software-bill-of-materials/1796024502217-379225787.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an SBOM Actually Is

> 💡 **In one line**
> 
> An SBOM is a machine readable list of every component inside a piece of software, with each component's name, version, supplier, licence and unique identifier, so you can answer "what is in this build?" without opening it.

Think of the ingredient label on a packet of biscuits. You do not need to visit the factory to know whether it contains peanuts. An SBOM does the same for software: the open source libraries in your `pom.xml`, the npm packages in `package-lock.json`, the Debian or Ubuntu packages in your base image, and the dependencies of those dependencies.

An SBOM is not a vulnerability report. It lists *what is there*. A scanner such as Grype or Dependency-Track then compares that list against vulnerability databases to tell you *what is risky*. Keeping the two separate is the whole trick: the inventory is built once per release, and it can be checked again every day as new CVEs appear.

> A vulnerability scan is a photo of today's risk. An SBOM is the inventory you can rescan tomorrow.

---

## 2. Why SBOMs Became Mandatory, Not Optional

Modern applications are mostly other people's code. A typical Spring Boot service pulls in well over a hundred JAR files, and a Node.js frontend can have more than a thousand packages in its lock file. Log4Shell in December 2021 and the xz utils backdoor in March 2024 showed that one small library deep in the tree can put thousands of companies at risk overnight.

| Driver | What it says | Why it matters to an Indian team |
|---|---|---|
| US Executive Order 14028 (2021) | Software sold to the US government must come with an SBOM | Indian IT services firms with US clients get the requirement passed down |
| NTIA minimum elements (2021) | Defines the basic fields every SBOM needs | It is the checklist auditors use to judge your SBOM |
| CERT-In SBOM guidelines (2024) | Technical guidance on SBOM for Indian organisations | Banks and government buyers now quote it in questionnaires |
| EU Cyber Resilience Act | Makers of products with digital elements must keep an SBOM | Product companies selling in Europe must plan for it |
| Customer security reviews | Banks and enterprises ask for SBOMs per release | Exactly what happened to Avni |

The NTIA minimum elements are worth memorising: **supplier name, component name, version, other unique identifiers, dependency relationship, author of the SBOM data and timestamp**. CISA has since proposed an updated list that adds fields such as component hash and licence, and good tools already fill those in.

---

## 3. CycloneDX and SPDX: The Two Formats

You will meet two standard formats. Both can be written as JSON, and most tools can produce either one.

|  | CycloneDX | SPDX |
|---|---|---|
| Owner | OWASP, also published as standard ECMA-424 | Linux Foundation, also ISO/IEC 5962 |
| Started with | Security use cases and vulnerability tracking | Licence compliance |
| Common file name | sbom.cdx.json | sbom.spdx.json |
| Extra features | VEX, services, hardware and ML model BOMs | Rich licence expressions and file level detail |
| Good fit for | DevSecOps pipelines and Dependency-Track | Legal and open source compliance teams |

Every component also carries a **purl** (package URL), such as `pkg:maven/com.fasterxml.jackson.core/jackson-databind@2.17.2`. The purl is what lets a scanner match a component to an advisory without guessing from names. Here is a trimmed CycloneDX file for one of Avni's images:

```json
{
  "bomFormat": "CycloneDX",
  "specVersion": "1.6",
  "serialNumber": "urn:uuid:3e671687-395b-41f5-a30f-a58921a69b79",
  "version": 1,
  "metadata": {
    "timestamp": "2026-11-30T10:42:11+05:30",
    "component": {
      "type": "container",
      "name": "registry.example.in/loan-api",
      "version": "1.4.2"
    }
  },
  "components": [
    {
      "type": "library",
      "name": "jackson-databind",
      "group": "com.fasterxml.jackson.core",
      "version": "2.17.2",
      "purl": "pkg:maven/com.fasterxml.jackson.core/jackson-databind@2.17.2",
      "licenses": [{ "license": { "id": "Apache-2.0" } }]
    },
    {
      "type": "library",
      "name": "libssl3t64",
      "version": "3.0.13-0ubuntu3.5",
      "purl": "pkg:deb/ubuntu/libssl3t64@3.0.13-0ubuntu3.5?arch=amd64&distro=ubuntu-24.04"
    }
  ]
}
```

*metadata says what the SBOM describes and when it was made. components is the actual inventory, one entry per package, each with a purl.*

---

## 4. Generating an SBOM With Syft, Trivy and BuildKit

You rarely write an SBOM by hand. Tools read lock files, package databases and JAR manifests and write it for you. **Syft** from Anchore is the most common choice.

#### From a container image

```bash
syft registry.example.in/loan-api:1.4.2 -o cyclonedx-json=sbom.cdx.json
syft registry.example.in/loan-api:1.4.2 -o table | head -6
```

*The first line writes a CycloneDX file. The second prints a quick human readable table.*

On Avni's laptop the table looked like this; your package list will differ.

```plaintext
NAME                VERSION            TYPE
adduser             3.137ubuntu1       deb
apt                 2.7.14build2       deb
commons-text        1.9                java-archive
jackson-databind    2.17.2             java-archive
libssl3t64          3.0.13-0ubuntu3.5  deb
```

#### From source code, before anything is built

```bash
syft scan dir:. -o spdx-json=sbom.spdx.json
trivy fs --format cyclonedx --output sbom.cdx.json .
```

*Both read lock files such as pom.xml, package-lock.json and go.sum in the current folder.*

#### Straight from the build

```bash
docker buildx build --sbom=true --provenance=true \
  -t registry.example.in/loan-api:1.4.2 --push .
```

*BuildKit scans the image during the build and pushes an SPDX SBOM attestation next to the image in the registry.*

> **Note**
> 
> Where you generate matters. A source SBOM sees what you declared. An image SBOM also sees the OS packages from the base image and anything a RUN step installed. For things you ship, the image SBOM is the one customers and auditors want.

---

## 5. Putting SBOMs Into the Pipeline

An SBOM made once by hand is out of date by the next release. Avni wired it into GitHub Actions so every image built on `main` gets one automatically.

![SBOM pipeline in two rows. Top row from left to right: CI build of loan-api 1.4.2. Syft writes sbom.cdx.json, highlighted in yellow. Grype fails the build on critical findings. An arrow goes down to the second row. cosign attest, signing the SBOM to the image digest. Dependency-Track stores every SBOM, highlighted in yellow. Finally, in black, a new CVE arrives and affected projects are flagged.](../images/security-devsecops-sbom-software-bill-of-materials/1796024503067-351931758.png)

*The SBOM is made once per build, then rescanned every day as new advisories appear.*

```yaml
name: build-and-sbom
on:
  push:
    branches: [main]
permissions:
  contents: read
  packages: write
  id-token: write
jobs:
  sbom:
    runs-on: ubuntu-24.04
    env:
      IMAGE: ghcr.io/example-lending/loan-api:${{ github.sha }}
    steps:
      - uses: actions/checkout@v4
      - name: Build image
        run: docker build -t "$IMAGE" .
      - name: Generate SBOM
        uses: anchore/sbom-action@v0
        with:
          image: ${{ env.IMAGE }}
          format: cyclonedx-json
          output-file: sbom.cdx.json
      - name: Scan SBOM
        uses: anchore/scan-action@v6
        with:
          sbom: sbom.cdx.json
          fail-build: true
          severity-cutoff: critical
```

*.github/workflows/sbom.yml. sbom-action runs Syft and also uploads the SBOM as a workflow artifact. scan-action runs Grype on the SBOM and fails the job on any critical finding.*

After the image is pushed, two more commands finish the job. The first signs the SBOM and binds it to the exact image digest. The second sends it to Dependency-Track, an open source OWASP platform that stores SBOMs per project and version and rechecks them against new advisories every day.

```bash
cosign attest --yes --type cyclonedx \
  --predicate sbom.cdx.json \
  ghcr.io/example-lending/loan-api@sha256:9f2c41d7e8b0a6c3f5d1e2b4a7c9086f3e1d5b2a4c6e8f0a1b3d5c7e9f1a2b4c

curl -sS -X POST https://dtrack.example.in/api/v1/bom \
  -H "X-Api-Key: $DT_API_KEY" \
  -F "autoCreate=true" \
  -F "projectName=loan-api" \
  -F "projectVersion=1.4.2" \
  -F "bom=@sbom.cdx.json"
```

*In GitHub Actions cosign signs keylessly through the OIDC token, which is why the workflow asks for id-token: write. The Dependency-Track API key comes from a repository secret.*

Anyone receiving the image can now check that the SBOM really came from Avni's pipeline:

```bash
cosign verify-attestation --type cyclonedx \
  --certificate-identity-regexp 'https://github.com/example-lending/loan-api/.*' \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com \
  ghcr.io/example-lending/loan-api@sha256:9f2c41d7e8b0a6c3f5d1e2b4a7c9086f3e1d5b2a4c6e8f0a1b3d5c7e9f1a2b4c > /dev/null && echo verified
```

---

## 6. Scanning and Querying an SBOM

Because the SBOM is just JSON, you can scan it again at any time without pulling the image. That is the 40 GB of downloads Avni never has to repeat.

```bash
grype sbom:./sbom.cdx.json --only-fixed --fail-on high
```

*Scan the stored SBOM, show only issues that already have a fix, and exit non zero on high or critical.*

Output from Grype, trimmed to the main columns; your results will differ.

```plaintext
NAME          INSTALLED  FIXED-IN  TYPE          VULNERABILITY        SEVERITY
commons-text  1.9        1.10.0    java-archive  GHSA-599f-7c49-w659  Critical
snakeyaml     1.33       2.0       java-archive  GHSA-mjmj-j48q-9wg2  High
[0011] ERROR discovered vulnerabilities at or above the severity threshold
```

For quick questions, `jq` is enough. This lists every component and version, then filters for one name:

```bash
jq -r '.components[] | "\(.name) \(.version)"' sbom.cdx.json | grep -i 'jackson'
```

```plaintext
jackson-annotations 2.17.2
jackson-core 2.17.2
jackson-databind 2.17.2
```

#### VEX: saying "we have it, but we are not affected"

Often a vulnerable library is present but the vulnerable function is never called. **VEX** (Vulnerability Exploitability eXchange) is a small statement that travels with the SBOM and gives each CVE a status: `not_affected`, `affected`, `fixed` or `under_investigation`. Grype and Trivy both accept VEX files, so a justified `not_affected` stops the same false alarm from failing every build and every customer audit.

---

## 7. Avni's Three Minute Answer

Six months after the pipeline went live, a bank's security team ran a surprise drill. They named a library and a version range and asked every vendor to confirm exposure within 24 hours.

![Decision flow for a new advisory, top to bottom. A black node: new advisory lands, with the package name and bad versions. Next, in yellow, query every stored SBOM by name plus version range. If there is no match, reply not affected, with proof. If a match is found, in yellow, ask whether the code is actually reachable. If it is not exploitable here, publish a VEX not_affected statement. If it is exploitable, in black, patch, rebuild and produce a new SBOM.](../images/security-devsecops-sbom-software-bill-of-materials/1796024503763-704687781.png)

*With SBOMs stored per release, "are we affected?" becomes a database query, not a two day hunt.*

1. **Search:** in Dependency-Track, Avni searched the component name across all 64 projects and every live version.
2. **Filter:** two projects had the library, but only one was inside the bad version range.
3. **Check reachability:** the developer who owned that service confirmed the vulnerable parser was used for bank file uploads.
4. **Fix:** they bumped the version in `pom.xml`, and the pipeline rebuilt the image, produced a new SBOM and scanned it clean.
5. **Reply:** Avni sent the bank the old and new SBOMs plus the Grype output for the fixed release.

The search took three minutes. The full reply, including the fix, went out the same afternoon. The questionnaire line about SBOMs within 7 days was now met on the day of every release, automatically.

> 💡 **What changed**
> 
> The tools were the same ones Avni had in 2024. What changed was generating the inventory at build time, signing it, and storing it where it could be searched later, instead of trying to rebuild it from images during an emergency.

---

## 8. Common Myths

**✅ Pros**

- Reality: an SBOM lists contents; scanning it against advisories is a separate, repeatable step.
- Reality: generating one in CI takes seconds and the tools are free and open source.
- Reality: image SBOMs catch OS packages that a lock file never mentions.
- Reality: an SBOM must be regenerated for every build, or it slowly becomes fiction.

**❌ Cons**

- Myth: an SBOM is just another vulnerability report.
- Myth: SBOMs are paperwork only big enterprises can afford.
- Myth: package-lock.json or pom.xml is already a complete SBOM.
- Myth: one SBOM per product is enough for the whole year.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Scanning only source code | Base image packages like OpenSSL are missing | Generate the SBOM from the final image too |
| Tagging SBOMs to latest | Nobody knows which build the SBOM describes | Bind it to the image digest with cosign attest |
| Generating SBOMs but never storing them | In an incident you rebuild the inventory from scratch | Push every SBOM to Dependency-Track or similar |
| Failing builds on every low CVE | Developers start ignoring or bypassing the gate | Fail on critical or high with a fix, track the rest |
| Sending unsigned SBOMs to customers | Anyone could edit the file before it arrives | Sign it and share the verify command |

---

## 10. Interview Questions on This Topic

SBOM questions now come up regularly in DevSecOps and platform interviews, especially for companies that sell to banks, government or US clients.

| Question | What a strong answer includes |
|---|---|
| What is an SBOM? | Machine readable inventory, components with versions and purls, not a vuln report |
| CycloneDX vs SPDX? | OWASP vs Linux Foundation, security vs licence roots, both JSON, tools support both |
| Where in the pipeline do you generate it? | From the final image at build time, scanned, signed, stored per release |
| How do you prove an SBOM is genuine? | cosign attest bound to the image digest, verify-attestation with identity and issuer |
| What is VEX? | Exploitability status per CVE, not_affected with justification cuts false alarms |

#### A weak answer and a strong one

> An SBOM is a list of dependencies. We use it to find vulnerabilities.

> An SBOM is a machine readable inventory of every component in a release, with versions and purls, usually in CycloneDX or SPDX. We generate it with Syft from the final image in CI, scan it with Grype, sign it to the image digest with cosign and store it in Dependency-Track. When a new advisory comes out we query all releases in minutes, and we use VEX to mark CVEs that are present but not reachable.

The strong answer covers the whole lifecycle: generate, scan, sign, store and query. It also shows the candidate understands that the inventory and the vulnerability check are separate steps.

---

## 11. Try This Today

Everything here is free and runs on a laptop with Docker in about 20 minutes.

- **Install the tools:** on a Mac run `brew install syft grype`; on Linux use the install scripts from the Anchore GitHub releases.
- **Make an SBOM:** `syft nginx:1.27 -o cyclonedx-json=nginx.cdx.json` and open the file to find the `components` array.
- **Count what is inside:** `jq '.components | length' nginx.cdx.json`
- **Scan without the image:** `grype sbom:./nginx.cdx.json` and note how many findings have a FIXED-IN version.
- **Try your own project:** run `syft scan dir:. -o table` in any repo with a lock file and spot one dependency you did not know you had.

---

## 12. Key Takeaways

- An SBOM is a machine readable list of every component in a release, with versions, licences and purls.
- CycloneDX and SPDX are the two standard formats; both are JSON and widely supported.
- Generate the SBOM from the final image in CI with Syft, Trivy or docker buildx, not by hand.
- Sign it to the image digest, store it per release, and rescan it daily as new CVEs appear.
- VEX lets you say a CVE is present but not exploitable, which keeps audits and pipelines sane.
- Next up is **Security Policies**, which covers how teams write security rules people actually follow and enforce them as code.
