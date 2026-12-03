# Supply Chain Security

*Security (DevSecOps) › Compliance & Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-supply-chain-security

Krishna was a platform engineer at a payments software company in Chennai with about 60 developers. At 7:40 on a Sunday morning the finance head forwarded an AWS billing alert: ₹3.8 lakh of charges in six hours, almost all of it from large GPU instances in a region the company had never used. Someone was mining cryptocurrency on the company's account.

The trail led back to the CI pipeline. A developer had added a small date formatting package. The pipeline ran `npm install`, not `npm ci`, so on Saturday night it picked up a brand new patch release of one of that package's own dependencies. The maintainer's npm account had been phished, and the new release carried a `postinstall` script that read every environment variable on the CI runner and sent them to a remote server. Among them was a long lived AWS access key with admin rights. Nobody on the team had written a single bad line of code. The attack came in through the **software supply chain**.

![Map of this topic. A black header node reads Supply Chain Security and points to six parts. The chain, from source to running app. Signing and verifying with cosign and Kyverno. Real attacks such as xz, Log4Shell and SolarWinds. Krishna's CI leak, one package and 3.8 lakh rupees. Locking dependencies with lockfiles, pins and SBOMs. And interview questions, what they really ask.](../images/security-devsecops-supply-chain-security/1796026836140-125662309.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Supply Chain Security Means

> 💡 **In one line**
> 
> Software supply chain security is the practice of making sure that everything that goes into your software, from source code and third party packages to build tools, CI runners and container images, is what you expect, has not been tampered with, and can be traced back to a trusted origin.

A typical Node.js service has 20 direct dependencies and well over 500 indirect ones. A container image adds hundreds of OS packages. Your CI runs actions written by strangers. Every one of these is code you run with your credentials, so every one is part of your attack surface. This is why the OWASP Top 10:2025 lists **Software Supply Chain Failures** at A03.

> You do not just ship your code. You ship everyone else's code too, and you are responsible for all of it.

---

## 2. The Chain, Link by Link

![The software supply chain in two rows. Top row from left to right: Source, the repo and its maintainers. Dependencies from npm, PyPI and Maven, in yellow. Build on the CI runner with its actions, in yellow. Build leads down to the second row: Artifact, an image in a registry. Deploy, cluster admission. And the final black node, the running app in production.](../images/security-devsecops-supply-chain-security/1796026836940-621465512.png)

*Attackers can enter at any link. Dependencies and the build are the busiest entry points.*

| Link | How it gets attacked | Main defence |
|---|---|---|
| Source | Stolen developer tokens, malicious commits | MFA, branch protection, required reviews, signed commits |
| Dependencies | Hijacked or typosquatted packages, malicious install scripts | Lockfiles, npm ci, ignore scripts, scanning, update review |
| Build | Compromised CI runner or third party action, leaked secrets | Pinned actions, least privilege tokens, OIDC instead of static keys |
| Artifact | Image swapped or tampered with in the registry | Signing with cosign, deploying by digest |
| Deploy | Unsigned or unknown images reach the cluster | Admission policies such as Kyverno that verify signatures |
| Running app | A new CVE appears in a library you already ship | An SBOM per release so you can search quickly |

---

## 3. Real Attacks Worth Knowing

- **SolarWinds (2020):** attackers got into the vendor's build system and inserted a backdoor into signed updates of the Orion product, which thousands of customers installed.
- **Log4Shell (2021):** CVE-2021-44228 in the Java logging library Log4j allowed remote code execution. The hardest part for most companies was simply finding every place Log4j was used.
- **xz utils (2024):** CVE-2024-3094 was a backdoor added to the xz compression library by a contributor who had built trust over about two years. It was caught by chance before it reached most stable Linux releases.
- **Hijacked npm packages (2025):** several widely used npm packages were briefly published with malicious code after maintainers' accounts were phished, the same pattern that hit Krishna's team.

Each attack hit a different link. SolarWinds was the build, Log4Shell was a vulnerable dependency, xz was the source and the npm cases were the package registry.

---

## 4. Locking Down Dependencies

The first fix Krishna made was to stop CI from pulling anything that had not been reviewed in a lockfile.

```bash
npm ci --ignore-scripts
npm audit signatures
```

*`npm ci` installs exactly what `package-lock.json` says and fails if it does not match `package.json`. `--ignore-scripts` blocks install scripts like the one that stole the key. `npm audit signatures` checks registry signatures and provenance attestations.*

On Krishna's repository the second command printed something like this; your counts will differ.

```plaintext
audited 1184 packages in 3s

1184 packages have verified registry signatures

62 packages have verified attestations
```

A few packages genuinely need install scripts, for example to build native modules. Allow those deliberately instead of turning scripts on for everything. Then keep updates flowing in a reviewable way with Dependabot.

```yaml
version: 2
updates:
  - package-ecosystem: npm
    directory: /
    schedule:
      interval: weekly
    open-pull-requests-limit: 10
  - package-ecosystem: github-actions
    directory: /
    schedule:
      interval: weekly
```

*Saved as `.github/dependabot.yml`. Updates arrive as pull requests that run the full pipeline before anyone merges them.*

> **Note**
> 
> Lockfiles do not make a package safe. They make sure the version you reviewed and tested is the version that ships, and that a surprise release on a Saturday night does not reach your CI.

---

## 5. Hardening the Build

The CI runner held an admin AWS key in an environment variable. Krishna removed every static key and switched to GitHub's OIDC federation with AWS, so each job gets short lived credentials for one IAM role, limited to one repository and branch.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
          "token.actions.githubusercontent.com:sub": "repo:acme/payments-api:ref:refs/heads/main"
        }
      }
    }
  ]
}
```

*The IAM role trust policy. Only jobs from the main branch of one repository can assume this role, and the credentials are short lived, about an hour by default.*

The workflow itself got three changes: read only permissions by default, actions pinned to a full commit SHA instead of a movable tag, and the safe install commands.

```yaml
name: build
on:
  push:
    branches: [main]
permissions:
  contents: read
jobs:
  build:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      id-token: write
      packages: write
    steps:
      - uses: actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683
        with:
          persist-credentials: false
      - run: npm ci --ignore-scripts
      - run: npm audit signatures
      - run: npm test
```

*The checkout action is pinned to the commit for v4.2.2. A tag like `@v4` can be moved by whoever controls the action; a commit SHA cannot.*

---

## 6. Knowing What You Ship: SBOMs

A **Software Bill of Materials** is a machine readable list of every component in an artifact, with names, versions and licences. The two common formats are SPDX and CycloneDX. When the next Log4Shell lands, an SBOM per release turns "are we affected?" from a two day hunt into a search.

```bash
syft ghcr.io/acme/payments-api:1.8.2 -o spdx-json=sbom.spdx.json
grype sbom:./sbom.spdx.json --fail-on high
```

*Syft generates the SBOM from the image. Grype scans that SBOM for known vulnerabilities and exits non zero on high or critical ones.*

A trimmed example of Grype's table output; newer versions add extra risk columns.

```plaintext
NAME           INSTALLED  FIXED IN  TYPE  VULNERABILITY   SEVERITY
cross-spawn    7.0.3      7.0.5     npm   CVE-2024-21538  High
path-to-regexp 0.1.7      0.1.10    npm   CVE-2024-45296  High
[0001] ERROR discovered vulnerabilities at or above the severity threshold
```

SBOMs get their own topic next, so here the point is simply that you cannot secure what you cannot list.

---

## 7. Signing and Verifying Images

Scanning tells you an image looks clean. Signing proves it is the exact image your pipeline built and nobody swapped it later. **Sigstore cosign** supports keyless signing: inside CI it uses the job's OIDC identity to get a short lived certificate, and the signature is recorded in the public Rekor transparency log.

```bash
cosign sign --yes ghcr.io/acme/payments-api@sha256:3f9a1c0e7d4b8a2f6c5e1d9b0a7f3e2c4d6b8a1f0e9c7d5b3a2f1e0d9c8b7a6f
cosign verify ghcr.io/acme/payments-api@sha256:3f9a1c0e7d4b8a2f6c5e1d9b0a7f3e2c4d6b8a1f0e9c7d5b3a2f1e0d9c8b7a6f \
  --certificate-identity-regexp '^https://github.com/acme/payments-api/' \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com
```

*Always sign and verify by digest, not by tag, because tags can be moved.*

```plaintext
Verification for ghcr.io/acme/payments-api@sha256:3f9a1c0e7d4b8a2f6c5e1d9b0a7f3e2c4d6b8a1f0e9c7d5b3a2f1e0d9c8b7a6f --
The following checks were performed on each of these signatures:
  - The cosign claims were validated
  - Existence of the claims in the transparency log was verified offline
  - The code-signing certificate was verified using trusted certificate authority certificates
```

Verification only helps if something enforces it. In Kubernetes, an admission controller like Kyverno can refuse any pod whose image is not signed by your pipeline.

![Signing and verification flow. Top row from left to right: CI builds the image with an SBOM. cosign signs it with the CI identity, in yellow. The registry stores the image plus its signature. The registry leads down to a yellow node, Kyverno at admission, asking whether the signature is valid. If yes, the black node shows the pod starts. If no, a grey node shows the pod is rejected and an event is logged.](../images/security-devsecops-supply-chain-security/1796026837551-282443877.png)

*Signing happens once in CI. Verification happens every time a pod is created.*

```yaml
apiVersion: kyverno.io/v1
kind: ClusterPolicy
metadata:
  name: require-signed-payments-images
spec:
  webhookTimeoutSeconds: 30
  rules:
    - name: verify-cosign-signature
      match:
        any:
          - resources:
              kinds:
                - Pod
      verifyImages:
        - imageReferences:
            - "ghcr.io/acme/*"
          failureAction: Enforce
          attestors:
            - entries:
                - keyless:
                    subject: "https://github.com/acme/*"
                    issuer: "https://token.actions.githubusercontent.com"
                    rekor:
                      url: https://rekor.sigstore.dev
```

*A Kyverno policy, using the per rule `failureAction` field from Kyverno 1.13 onwards. Pods using company images must carry a keyless signature from the company's GitHub workflows.*

---

## 8. SLSA and Provenance

**SLSA** (Supply chain Levels for Software Artifacts, said "salsa") is an OpenSSF framework that describes how trustworthy a build is. Its Build track has levels: Build L1 means provenance exists, L2 means the provenance is signed by a hosted build platform, and L3 means the build platform is hardened so one build cannot tamper with another. *Provenance* is a signed record of what was built, from which commit, by which workflow.

On GitHub you can generate provenance with artifact attestations and check it with `gh attestation verify oci://ghcr.io/acme/payments-api:1.8.2 --owner acme`. You do not need to reach L3 on day one; producing and checking provenance at all is a big step up.

---

## 9. Krishna's Fix, Step by Step

1. **Contained the leak:** deactivated the stolen key, terminated the GPU instances in the unused region and opened an AWS support case about the charges.
2. **Removed static keys:** every pipeline moved to OIDC roles scoped to one repository and branch.
3. **Locked dependencies:** `npm ci --ignore-scripts` in every job, with two packages allowed to run build scripts on purpose.
4. **Pinned actions** to commit SHAs and let Dependabot propose updates weekly.
5. **Added an SBOM and a scan** for every image, failing the build on high or critical issues with a known fix.
6. **Signed images with cosign** and turned on a Kyverno policy so only signed images can run in production.
7. **Blocked unused regions** with an AWS Organizations service control policy so a stolen credential cannot quietly start instances there.

> 💡 **The lesson Krishna wrote up**
> 
> The attacker never touched the company's code. They used trust: trust in a package version nobody reviewed, trust in a long lived key, trust that whatever CI built was fine. Supply chain security replaces each of those blind trusts with something you can check.

Three months later a popular package the team used was hijacked again. This time the pipeline kept the old version from the lockfile, the install script never ran, and there was no key to steal anyway. Krishna found out from a security newsletter on Monday morning, not from a billing alert.

---

## 10. Myths and Mistakes

**✅ Pros**

- Reality: most malicious packages come from trusted names whose maintainer accounts were taken over.
- Reality: scanners only know published CVEs; a fresh malicious release has none yet.
- Reality: signing proves origin and integrity, not that the code is safe, so you still scan.
- Reality: build systems and CI secrets are prime targets, as SolarWinds showed.

**❌ Cons**

- Myth: we only use popular packages, so we are safe.
- Myth: a vulnerability scanner catches malicious packages.
- Myth: a signed image is a secure image.
- Myth: supply chain risk is only about open source libraries.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using npm install in CI | Untested new versions slip into builds | Commit the lockfile and use npm ci |
| Long lived cloud keys in CI secrets | One leak gives an attacker full access | Use OIDC federation with short lived, scoped roles |
| Pinning actions to tags like @v4 | A moved tag runs new, unreviewed code | Pin to a full commit SHA and update with Dependabot |
| Deploying images by tag | The image behind the tag can change | Deploy and verify by digest |
| Signing but never verifying | Signatures exist but nothing checks them | Enforce verification at admission with Kyverno |

---

## 11. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a software supply chain attack? | Compromising a dependency, build system or artifact instead of your own code; SolarWinds, xz examples |
| How do you secure CI/CD? | Least privilege tokens, OIDC instead of static keys, pinned actions, isolated runners |
| npm install vs npm ci? | npm ci uses the lockfile exactly and fails on mismatch |
| What do SBOMs and signing each give you? | SBOM lists contents; signing proves origin and integrity |
| What is SLSA? | A framework of build levels and provenance from OpenSSF |

#### A weak answer and a strong one

> Supply chain security means scanning dependencies for vulnerabilities with a tool like Snyk.

> It covers every link from source to production. For dependencies I use lockfiles with npm ci, block install scripts by default and review updates through Dependabot. For the build I pin actions to SHAs and use OIDC roles instead of stored keys. For artifacts I generate an SBOM with Syft, scan it with Grype, sign images with cosign keyless and enforce signatures with Kyverno. Scanning alone would not have stopped the hijacked package that leaked our AWS key, but npm ci and no static keys would have.

The strong answer covers several links, names working controls and shows the candidate understands what each control does and does not stop.

---

## 12. Try This Today and Key Takeaways

#### Try This Today

- **Check your lockfile habit:** in any Node.js project run `npm ci --ignore-scripts` and then `npm audit signatures`.
- **Make an SBOM:** install Syft and Grype, then run `syft node:22-alpine -o cyclonedx-json=sbom.json` and `grype sbom:./sbom.json`.
- **Audit a workflow:** open a GitHub Actions file in a public repo you own and list every action pinned to a tag instead of a SHA.
- **Sign for free:** in a public GitHub repo, sign an image pushed to GitHub Container Registry with cosign keyless and verify it.

#### Key Takeaways

- Your supply chain is everything you build and ship with, not just your own code.
- Use lockfiles with npm ci and block install scripts by default.
- Replace long lived CI keys with OIDC roles and pin actions to commit SHAs.
- Generate an SBOM per release, scan it, sign images by digest and enforce signatures at admission.
- SLSA and provenance describe how far you can trust a build.
- Next up is **SBOM (Software Bill of Materials)**, which goes deeper into SPDX and CycloneDX, how to generate and store SBOMs, and how to use them when a new CVE lands.
