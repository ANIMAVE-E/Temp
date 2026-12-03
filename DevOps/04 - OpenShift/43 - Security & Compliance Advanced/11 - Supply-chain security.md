# Supply-chain security

*OpenShift › Security & Compliance Advanced*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-supply-chain-security

Harsh was the platform lead at a general insurance company in Pune. Two OpenShift clusters ran 74 microservices for policy sales, claims and renewals. One Tuesday morning a security bulletin landed about a critical flaw in a popular Java library, and the security head asked a simple question: which of our production images contain it?

Nobody could answer. Six engineers spent three days opening `pom.xml` files across 74 repositories and running `oc rsh` into pods to list JAR files. They found 9 affected services and still missed 2 that came from a vendor base image. Worse, they found one claims image in production with no pipeline run behind it at all. A developer had built it on a laptop and pushed it straight to the registry during a late night fix. An external audit was six weeks away, and Harsh had to show that every running image could be traced back to reviewed code and a known build.

![Map of this topic. A black header node reads Supply-chain security and points to six parts in two rows. Top row: Where attacks happen, from source to runtime. SBOMs and scanning with Syft and Grype. Pinning what you pull with digests and trusted bases. Bottom row: Signed provenance with Tekton Chains and cosign. Deploy time gates with RHACS and allowed registries. Interview questions, what they really ask.](../images/openshift-supply-chain-security/1796028184767-514051225.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Supply-Chain Security Means

> 💡 **In one line**
> 
> Supply-chain security is the practice of proving where every piece of a running container came from, what is inside it and who built it, and refusing to run anything you cannot prove.

Your application is not only your code. A typical Spring Boot image carries a base operating system layer, a Java runtime, and 150 to 250 open source libraries pulled in by Maven. Each of those came from someone else. The build tool, the pipeline and the registry also sit between your Git commit and the pod. An attacker who compromises any one of these links can get code into production without touching your repository.

Container security, which you studied in the previous topic, asks whether an image is safe to run. Supply-chain security asks a wider question: can you trust the whole path that produced it? On OpenShift the answer is built from four kinds of evidence: an SBOM, a vulnerability report, build provenance and a signature.

> If you cannot say what is inside an image and who built it, you are not running software. You are running a guess.

---

## 2. Where Attacks Happen

Real incidents in recent years hit almost every link: hijacked build servers, malicious packages with names close to popular ones, stolen registry credentials and compromised maintainers. The yellow links are the ones attackers target most.

![The software supply chain in two rows. Top row from left to right: Source, reviewed commits. Dependencies, libraries and base images, in yellow. Build, the Tekton pipeline, in yellow. An arrow drops to the bottom row: Registry, holding the image and its evidence. Admission, where RHACS checks, in yellow. Finally a black node, Running pod, trusted.](../images/openshift-supply-chain-security/1796028185619-84732670.png)

*Every arrow is a place where something untrusted can slip in, so each one needs a control.*

| Link | Typical attack | Control on OpenShift |
|---|---|---|
| Source | Direct push to main, stolen Git token | Branch protection, required reviews, signed commits |
| Dependencies | Malicious or vulnerable library, swapped base image | SBOM per build, scanning, base images pinned by digest |
| Build | Tampered pipeline or laptop builds | Builds only in OpenShift Pipelines, Tekton Chains provenance |
| Registry | Image overwritten under the same tag | Immutable tags, push rights only for the pipeline |
| Admission | Unknown image deployed by hand | Allowed registries, RHACS signature and policy checks |

---

## 3. SLSA and the Four Pieces of Evidence

**SLSA** (Supply chain Levels for Software Artifacts, said "salsa") is an OpenSSF framework that grades how trustworthy a build is. Its build track has levels 0 to 3. Level 1 means provenance exists. Level 2 means the build ran on a hosted platform that signs the provenance. Level 3 adds a hardened build platform where one build cannot tamper with another. Most teams on OpenShift aim for Level 2 first, because Tekton Chains gives it with a few lines of configuration.

| Evidence | Answers the question | Common tools | Where it lives |
|---|---|---|---|
| SBOM | What is inside this image? | Syft, Red Hat Trusted Profile Analyzer | Attached to the image or stored centrally |
| Vulnerability report | Which known CVEs affect it? | Grype, RHACS scanner, Clair in Quay | Pipeline logs and RHACS |
| Provenance | Which pipeline built it, from which commit? | Tekton Chains, in-toto format | An attestation next to the image |
| Signature | Has it changed since the pipeline signed it? | cosign, Red Hat Trusted Artifact Signer | A .sig object next to the image |

Red Hat Trusted Artifact Signer is Red Hat's supported build of Sigstore that you can run on your own cluster. Red Hat Trusted Profile Analyzer stores SBOMs and matches them against vulnerability data. You can start with the open source tools below and move to the supported products later; the formats are the same.

---

## 4. Generating and Scanning SBOMs

An **SBOM** (software bill of materials) is a machine readable list of every package in an image, with versions and licences. The two common formats are SPDX and CycloneDX. Harsh added a small gate script to the build pipeline that runs right after the image is pushed.

```bash
#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"
NAME="$(basename "${IMAGE%%@*}")"
NAME="${NAME%%:*}"

syft "$IMAGE" -o "spdx-json=${NAME}.spdx.json"
grype "sbom:./${NAME}.spdx.json" --fail-on high
```

*sbom-gate.sh: Syft writes an SPDX SBOM for the image, then Grype scans that SBOM and exits non zero if any finding is High or worse.*

Scanning the SBOM means one file serves today's scan and every future question about what was inside. Here is a run against an older claims build, trimmed to the main columns; yours will differ.

```bash
./sbom-gate.sh quay.corp.example.com/claims/claims-api:2.3.0
```

```plaintext
NAME              INSTALLED  FIXED-IN  TYPE          VULNERABILITY        SEVERITY
jackson-databind  2.13.2     2.13.4.1  java-archive  GHSA-jjjh-jjxp-wpff  High
snakeyaml         1.30       2.0       java-archive  GHSA-mjmj-j48q-9wg2  High
[0003] ERROR discovered vulnerabilities at or above the severity threshold
```

The pipeline task fails, the image is not promoted, and the developer sees exactly which library to upgrade. Store every SBOM somewhere central. Harsh kept them in an S3 compatible bucket per release, and later in Trusted Profile Analyzer.

> **Note**
> 
> Grype and RHACS can disagree on severity because they read different vulnerability feeds. Pick one source of truth for the deploy gate, and treat the other as an early warning in the pipeline.

---

## 5. Pinning What You Pull

A tag like `openjdk-21-runtime:1.21` can be moved to a new image at any time. A digest like `sha256:8b00...` always points to the same bytes. Look up the digest once with `skopeo` and pin it in the Containerfile.

```bash
skopeo inspect --format '{{.Digest}}' docker://registry.access.redhat.com/ubi9/openjdk-21-runtime:1.21
```

```plaintext
sha256:8b00203bf1f6553b9b53db9429b4e7ef040e20326d40b84bd9b591c980c80870
```

```dockerfile
FROM registry.access.redhat.com/ubi9/openjdk-21-runtime@sha256:8b00203bf1f6553b9b53db9429b4e7ef040e20326d40b84bd9b591c980c80870

COPY --chown=185:0 target/claims-api.jar /deployments/claims-api.jar
EXPOSE 8080
USER 185
```

*The base image is pinned by digest. The digest above is an example; use the one skopeo prints for you. A bot such as Renovate can raise a pull request when Red Hat publishes a new digest.*

Next, stop the cluster from pulling anything outside approved registries. OpenShift reads this from the cluster wide `Image` config.

```yaml
apiVersion: config.openshift.io/v1
kind: Image
metadata:
  name: cluster
spec:
  registrySources:
    allowedRegistries:
      - quay.corp.example.com
      - registry.redhat.io
      - registry.access.redhat.com
      - quay.io
      - image-registry.openshift-image-registry.svc:5000
```

*Only these registries can be pulled from. Keep quay.io, registry.redhat.io and the internal registry in the list, or platform images stop pulling.*

The Machine Config Operator rolls this change out to every node, so apply it in a maintenance window and watch `oc get mcp` until all pools show updated.

---

## 6. Signed Provenance with Tekton Chains

Tekton Chains ships with Red Hat OpenShift Pipelines. It watches every finished TaskRun, records what was built from which inputs, and signs both the image and an in-toto provenance attestation. You turn it on through the `TektonConfig` resource.

```bash
cosign generate-key-pair k8s://openshift-pipelines/signing-secrets
```

*Creates a cosign key pair and stores it in the signing-secrets secret that Chains reads. With Trusted Artifact Signer you can use keyless signing instead.*

```yaml
apiVersion: operator.tekton.dev/v1alpha1
kind: TektonConfig
metadata:
  name: config
spec:
  chain:
    artifacts.taskrun.format: in-toto
    artifacts.taskrun.storage: oci
    artifacts.oci.storage: oci
    transparency.enabled: "true"
```

*Provenance in in-toto format, stored as OCI objects next to the image, and recorded in a Rekor transparency log.*

![How Tekton Chains signs a build, in two rows. Top row: a PipelineRun builds the image. Tekton Chains, in yellow, watches TaskRuns. Sign, in yellow, signs the image and its provenance. An arrow drops to the bottom row: the Registry stores .sig and .att objects. RHACS, in yellow, checks the signature. A black final node reads Deployed, or blocked.](../images/openshift-supply-chain-security/1796028186482-485092272.png)

*Chains adds the evidence without changing your pipeline tasks.*

Anyone with the public key can now check an image. The output below is from a workstation after a Chains signed build; the JSON payload that follows it is cut.

```bash
cosign verify-attestation --key cosign.pub --type slsaprovenance \
  quay.corp.example.com/claims/claims-api@sha256:a70dfa9ec978468baadc8cbb999cf06847798c7b4228ae9438f3ffb85805be57
```

```plaintext
Verification for quay.corp.example.com/claims/claims-api@sha256:a70dfa9ec978468baadc8cbb999cf06847798c7b4228ae9438f3ffb85805be57 --
The following checks were performed on each of these signatures:
  - The cosign claims were validated
  - Existence of the claims in the transparency log was verified offline
  - The signatures were verified against the specified public key
```

---

## 7. Enforcing at Deploy Time

Evidence is useless if nothing checks it. Red Hat Advanced Cluster Security for Kubernetes (RHACS) runs an admission controller on each secured cluster. Policies set to *enforce on deploy* reject a Deployment before any pod starts.

- **Trusted signature:** a policy using the *Not verified by trusted image signers* criterion, linked to a signature integration that holds your cosign public key.
- **Fixable severity:** block images with fixable Important or Critical CVEs.
- **Latest tag:** block `:latest` so every deploy names a real version.

The same policies run in the pipeline with `roxctl`, so developers hear about a violation before the deploy step. Output trimmed; yours will differ.

```bash
roxctl -e "$ROX_CENTRAL_ADDRESS:443" image check \
  --image=quay.corp.example.com/claims/claims-api:2.3.0
```

```plaintext
Policy check results for image: quay.corp.example.com/claims/claims-api:2.3.0
(TOTAL: 2, LOW: 0, MEDIUM: 0, HIGH: 1, CRITICAL: 1)

POLICY                                     SEVERITY  BREAKS BUILD
Trusted image signature required           CRITICAL  X
Fixable Severity at least Important        HIGH      X

ERROR:  failed policies found: 2 policies violated that are failing the check
```

---

## 8. Harsh's Pipeline, Rebuilt Properly

Harsh had six weeks. The team rolled the controls out in this order, one cluster first and then the second.

1. **Lock the doors:** removed push rights to the production Quay organisation from every human account. Only the pipeline service account could push.
2. **Pin the bases:** moved all 74 Containerfiles to UBI images pinned by digest, with Renovate raising update pull requests.
3. **SBOM every build:** added `sbom-gate.sh` after the push step and kept every SBOM per release.
4. **Sign every build:** enabled Tekton Chains and stored the signing key in `openshift-pipelines`.
5. **Gate the cluster:** set allowed registries, then turned on the RHACS signature policy in inform mode for two weeks, fixed 11 unsigned images, and switched it to enforce.

Three months later another library bulletin arrived. This time one command answered the security head's question across every stored SBOM.

```bash
jq -r 'select(any(.packages[]; .name == "snakeyaml" and (.versionInfo // "" | startswith("1.")))) | .name' sboms/2026-11/*.spdx.json
```

```plaintext
quay.corp.example.com/claims/claims-api
quay.corp.example.com/policy/quote-engine
quay.corp.example.com/partner/vendor-gateway
```

Fifteen minutes to the answer, three images, all rebuilt and redeployed by lunch. The audit went through without a finding on image provenance, and the laptop push was now impossible: the admission controller would reject an unsigned image with a clear message.

> 💡 **What changed**
> 
> The engineers were the same and the clusters were the same. The difference was evidence. Every image now carried a list of contents, a record of its build and a signature, and the cluster refused anything without them.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a clean scan today says nothing about the flaw published next month; SBOMs let you check old images again.
- Reality: signing proves who built an image and that it did not change, not that the code inside is safe.
- Reality: private registries get compromised too, so you still pin, sign and verify.
- Reality: Tekton Chains and a RHACS policy get most teams to SLSA Build Level 2 in a few days.

**❌ Cons**

- Myth: a vulnerability scan at build time is enough.
- Myth: a signed image is a secure image.
- Myth: images from our own registry are automatically trusted.
- Myth: supply-chain security needs a year long programme.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pulling base images by tag | The image under the tag changes silently | Pin by digest and update through pull requests |
| Letting people push to the prod registry | Laptop builds reach production with no record | Only the pipeline service account can push |
| Creating SBOMs but never storing them | You cannot answer the next CVE question | Keep every SBOM per release, searchable |
| Enforcing signature policy on day one | Half the platform images get blocked | Run in inform mode first, fix, then enforce |
| Keeping the cosign private key in Git | Anyone with repo access can sign images | Store it as a secret, or use keyless signing |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is software supply-chain security? | Trusting the whole path from source and dependencies to build, registry and deploy |
| What is an SBOM and why keep it? | List of packages and versions, SPDX or CycloneDX, answers future CVE questions fast |
| What does SLSA Level 2 require? | A hosted build platform that produces signed provenance |
| How do you sign images on OpenShift? | Tekton Chains with cosign keys or Trusted Artifact Signer, stored next to the image |
| How do you stop unsigned images running? | RHACS enforce on deploy policy plus allowed registries in the Image config |

#### A weak answer and a strong one

> We scan our images with a tool in the pipeline, so our supply chain is secure.

> Scanning is one piece. We pin UBI bases by digest, generate an SPDX SBOM with Syft for every build, and Tekton Chains signs the image and its provenance. RHACS blocks unsigned images at admission. When a library CVE came out, we searched stored SBOMs and found the three affected images in fifteen minutes.

The second answer covers what goes in, how the build is proven and where it is enforced, and finishes with a measurable result.

---

## 11. Try This Today

You can practise all of this for free on your laptop in about 30 minutes.

- **Install tools:** Syft, Grype and cosign are single binaries from their GitHub releases, or `brew install syft grype cosign` on a Mac.
- **Make an SBOM:** `syft registry.access.redhat.com/ubi9/ubi-minimal:latest -o spdx-json=ubi.spdx.json`, then count the packages with `jq '.packages | length' ubi.spdx.json`.
- **Scan it:** `grype sbom:./ubi.spdx.json` and note which findings have a fixed version.
- **Sign locally:** run a throwaway registry with `docker run -d -p 5000:5000 registry:2`, push any image, then `cosign generate-key-pair`, `cosign sign --key cosign.key` and `cosign verify --key cosign.pub` on its digest.
- **Cluster practice:** on the free Developer Sandbox for Red Hat OpenShift, deploy an image by digest instead of tag and compare the Deployment YAML.

---

## 12. Key Takeaways

- Supply-chain security means proving what is inside an image, who built it and that it has not changed.
- Attacks hit dependencies, builds and registries, not only your own code.
- SBOMs from Syft and scans from Grype or RHACS answer CVE questions in minutes instead of days.
- Pin base images by digest and limit pulls with allowedRegistries in the Image config.
- Tekton Chains signs images and provenance; RHACS enforces signature policies at deploy time.
- Next up is **Image signing**, which goes deeper into cosign, keyless signing with Trusted Artifact Signer and verifying signatures on OpenShift nodes.
