# Artifact Integrity

*Security (DevSecOps) › CI/CD Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-artifact-integrity

Ishita was a site reliability engineer at a payments startup in Mumbai that processed UPI collections for about 3,000 small merchants. The payments API ran on Amazon EKS and pulled images from Amazon ECR by tag, for example `payments-api:v2.8.1`. CI built and pushed every release, but a few people also had push rights "for emergencies".

One Thursday a contractor was chasing a settlement bug. They added extra logging on their laptop, built the image locally and pushed it to ECR with the same tag, `v2.8.1`. Over the next hour nodes scaled and pods restarted, and each new pod pulled the laptop image. For three days the API wrote full request payloads, including customer phone numbers and UPI IDs, to logs that were shipped to a third party log tool. About 2.1 lakh transactions were affected. When the compliance team asked which code had run in production during those three days, nobody could answer with certainty, because the tag still said v2.8.1 and the CI record said the same.

![Map of this topic. A black header box reads Artifact Integrity and points to six parts. The idea, run exactly what CI built. Hashes and digests, tags can move. Signing, cosign and provenance. Verify at deploy, Kyverno admission. Security at work, Ishita's laptop image. Interview questions, what they really ask.](../images/security-devsecops-artifact-integrity/1796024658989-315902468.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Artifact Integrity Means

> 💡 **In one line**
> 
> Artifact integrity is the set of checks that proves the binary, package or container image you deploy is byte for byte the one your trusted pipeline built from reviewed source, using content hashes to detect changes, signatures to prove who built it, and provenance to record how it was built.

The last two topics scanned dependencies and images for known bugs. That work is wasted if the scanned artifact can be swapped for a different one later. Integrity closes that gap. It answers three questions at deploy time:

- **Is it unchanged?:** a cryptographic hash such as SHA-256 matches what was built.
- **Who built it?:** a signature ties the artifact to an identity, ideally the CI workflow and not a person's laptop.
- **How was it built?:** a provenance attestation records the source repo, commit, workflow and build platform.

> A scan tells you an image is safe. Integrity tells you it is still the same image.

---

## 2. Hashes and Checksums: The Foundation

A hash function turns any file into a short fingerprint. Change one byte and the SHA-256 hash changes completely. That is why every serious download page publishes checksums. The Kubernetes project, for example, publishes a `.sha256` file next to each kubectl binary.

```bash
#!/usr/bin/env bash
set -euo pipefail
VERSION="v1.34.2"
curl -fsSLO "https://dl.k8s.io/release/${VERSION}/bin/linux/amd64/kubectl"
curl -fsSLO "https://dl.k8s.io/release/${VERSION}/bin/linux/amd64/kubectl.sha256"
echo "$(cat kubectl.sha256)  kubectl" | sha256sum --check
```

*get-kubectl.sh, checked with shellcheck. The script stops if the binary does not match the published hash.*

```plaintext
kubectl: OK
```

A checksum alone has a weakness: if an attacker controls the download server, they can replace both the file and its checksum. That is why checksums are combined with signatures, which an attacker cannot forge without the signing identity.

---

## 3. Tags Move, Digests Do Not

This is the exact hole Ishita's team fell into. A container tag like `v2.8.1` or `latest` is just a label pointing at an image. Anyone with push rights can point it somewhere else. A **digest** is the SHA-256 hash of the image manifest. If the content changes, the digest changes.

```bash
docker inspect --format '{{index .RepoDigests 0}}' 123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api:v2.8.1
```

*Shows the digest behind a tag on an image you have pulled locally.*

```plaintext
123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api@sha256:4f1c9a7e2b8d06e35c4b1a9f7d2e8c03b6a15d94e7f2c8b0a3d6e91f5c7b2a48
```

| Reference | Example | Can it change? |
|---|---|---|
| Mutable tag | payments-api:v2.8.1 | Yes, if the repository allows tag overwrite |
| Floating tag | payments-api:latest | Yes, on every push by design |
| Digest | payments-api@sha256:4f1c...2a48 | No, different content gives a different digest |
| Tag plus digest | payments-api:v2.8.1@sha256:4f1c...2a48 | No, the runtime uses the digest; the tag is for humans |

Two quick wins follow. First, make ECR tags immutable, so a second push to `v2.8.1` is rejected. Second, deploy by digest, so even a moved tag cannot change what runs.

```bash
aws ecr put-image-tag-mutability \
  --repository-name payments-api \
  --image-tag-mutability IMMUTABLE
```

*Needs AWS credentials with ecr:PutImageTagMutability. Azure Container Registry and Artifact Registry have similar settings.*

---

## 4. Signing Images With Sigstore cosign

Digests prove an image did not change. They do not prove your CI built it, because the laptop image had a perfectly valid digest too. A **signature** adds the missing part. The common open source tool is **cosign** from the Sigstore project, run by the OpenSSF.

Old style signing meant creating a private key and guarding it forever. Sigstore's **keyless** signing removes that burden. The CI job proves its identity with an OIDC token, a certificate authority called **Fulcio** issues a short lived certificate for that identity, cosign signs the image digest, and the signature is recorded in **Rekor**, a public transparency log.

![A top to bottom chain. A GitHub Actions job builds and pushes the image. It gets an OIDC token that proves which workflow is running. Fulcio, in yellow, issues a certificate valid for about 10 minutes. cosign signs the digest, not the tag. The Rekor log keeps a public, append only record. At the bottom a black box, the registry, stores the image plus its signature.](../images/security-devsecops-artifact-integrity/1796024659812-380937679.png)

*Keyless signing: no long lived private key to leak, and every signature is publicly logged.*

| Part | What it does |
|---|---|
| OIDC token | Issued by GitHub to the running job; names the repo, workflow and branch |
| Fulcio | Sigstore's certificate authority; turns that identity into a short lived signing certificate |
| Rekor | Transparency log; anyone can check that the signature was made while the certificate was valid |
| Signature in registry | Stored next to the image, so the registry carries its own proof |

---

## 5. The Release Pipeline That Signs and Attests

```yaml
name: release

on:
  push:
    branches: [main]

permissions:
  contents: read
  id-token: write
  attestations: write

env:
  IMAGE: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api

jobs:
  build-sign:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4

      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/github-release
          aws-region: ap-south-1

      - uses: aws-actions/amazon-ecr-login@v2

      - name: Build and push
        id: build
        uses: docker/build-push-action@v6
        with:
          push: true
          tags: ${{ env.IMAGE }}:${{ github.sha }}

      - uses: sigstore/cosign-installer@v3

      - name: Sign the digest with a keyless certificate
        env:
          DIGEST: ${{ steps.build.outputs.digest }}
        run: cosign sign --yes "${IMAGE}@${DIGEST}"

      - name: Attach SLSA build provenance
        uses: actions/attest-build-provenance@v2
        with:
          subject-name: ${{ env.IMAGE }}
          subject-digest: ${{ steps.build.outputs.digest }}
          push-to-registry: true
```

*.github/workflows/release.yml, checked with actionlint.*

- **id-token: write:** lets the job request an OIDC token, used both for AWS access without stored keys and for keyless signing.
- **tags: commit SHA:** every build gets a unique tag, so nothing is ever overwritten.
- **cosign sign --yes:** signs the digest from the build step, never a tag. `--yes` skips the interactive prompt about the public log.
- **attest-build-provenance:** creates a signed SLSA provenance statement: repo, commit, workflow and runner. It is free for public repos; private repos need a GitHub Enterprise Cloud plan.

#### Verifying by hand

```bash
cosign verify \
  --certificate-identity "https://github.com/kiranapay/payments-api/.github/workflows/release.yml@refs/heads/main" \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com \
  123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api@sha256:4f1c9a7e2b8d06e35c4b1a9f7d2e8c03b6a15d94e7f2c8b0a3d6e91f5c7b2a48 \
  | jq '.[0].optional.Subject'
```

*The identity and issuer must both match. A signature from any other workflow or person fails.*

```plaintext
Verification for 123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api@sha256:4f1c9a7e2b8d06e35c4b1a9f7d2e8c03b6a15d94e7f2c8b0a3d6e91f5c7b2a48 --
The following checks were performed on each of these signatures:
  - The cosign claims were validated
  - Existence of the claims in the transparency log was verified offline
  - The code-signing certificate was verified using trusted certificate authority certificates
"https://github.com/kiranapay/payments-api/.github/workflows/release.yml@refs/heads/main"
```

The check summary goes to stderr and the JSON to stdout, which is why `jq` sees only the JSON and prints the signer identity.

---

## 6. Provenance and SLSA

A signature says who. **Provenance** says how: which source commit, which workflow, which builder. The industry framework for this is **SLSA** (Supply chain Levels for Software Artifacts), maintained under the OpenSSF. Its build track has levels:

| SLSA build level | What it requires | What it stops |
|---|---|---|
| Level 0 | Nothing | Nothing |
| Level 1 | Provenance exists and describes the build | Mistakes and confusion about what was built |
| Level 2 | Hosted build platform signs the provenance | Tampering after the build |
| Level 3 | Hardened builder; runs isolated and cannot forge provenance | Tampering during the build by other tenants or steps |

```bash
gh attestation verify \
  oci://123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api@sha256:4f1c9a7e2b8d06e35c4b1a9f7d2e8c03b6a15d94e7f2c8b0a3d6e91f5c7b2a48 \
  --owner kiranapay
```

*The GitHub CLI checks the provenance attestation against the organisation that should have built it.*

```plaintext
Loaded digest sha256:4f1c9a7e2b8d06e35c4b1a9f7d2e8c03b6a15d94e7f2c8b0a3d6e91f5c7b2a48 for oci://123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api@sha256:4f1c9a7e2b8d06e35c4b1a9f7d2e8c03b6a15d94e7f2c8b0a3d6e91f5c7b2a48
Loaded 1 attestation from GitHub API
✓ Verification succeeded!

sha256:4f1c9a7e2b8d06e35c4b1a9f7d2e8c03b6a15d94e7f2c8b0a3d6e91f5c7b2a48 was attested by:
REPO                    PREDICATE_TYPE                  WORKFLOW
kiranapay/payments-api  https://slsa.dev/provenance/v1  .github/workflows/release.yml@refs/heads/main
```

---

## 7. Enforcing It at Deploy Time

Signing without verification is decoration. The check must run where the image is about to start: the Kubernetes admission step. **Kyverno** and the Sigstore **policy-controller** are the two common open source choices.

```yaml
apiVersion: kyverno.io/v1
kind: ClusterPolicy
metadata:
  name: verify-payments-images
spec:
  webhookTimeoutSeconds: 30
  rules:
    - name: require-ci-signature
      match:
        any:
          - resources:
              kinds:
                - Pod
      verifyImages:
        - imageReferences:
            - "123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-*"
          failureAction: Enforce
          mutateDigest: true
          verifyDigest: true
          required: true
          attestors:
            - entries:
                - keyless:
                    subject: "https://github.com/kiranapay/payments-api/.github/workflows/release.yml@refs/heads/main"
                    issuer: "https://token.actions.githubusercontent.com"
                    rekor:
                      url: https://rekor.sigstore.dev
```

*verify-images.yaml, checked with kubeconform and yamllint. Kyverno needs read access to ECR, usually through an IAM role for its service account.*

- **failureAction: Enforce:** blocks the Pod instead of only reporting it.
- **mutateDigest: true:** rewrites the tag in the Pod spec to the verified digest, so the node pulls exactly what was checked.
- **keyless subject and issuer:** only signatures made by the release workflow on main, through GitHub's OIDC issuer, are accepted.

![Flow at deploy time. Top row: kubectl apply sends a new Deployment, the yellow Kyverno webhook checks the image, then asks whether a signature from the right workflow and issuer exists. Bottom row has two outcomes: the black box, yes: admitted, shows the tag pinned to its digest. The grey box, no: rejected, shows an unsigned laptop image.](../images/security-devsecops-artifact-integrity/1796024660583-863357057.png)

*Only images signed by the release workflow get in, and they run by digest.*

> 💡 **The pairing that matters**
> 
> Immutable tags stop the swap at the registry. Admission checks stop it at the cluster. Either alone leaves a gap, such as another registry or someone with cluster admin rights. Together they make a laptop build stand out immediately.

---

## 8. Ishita's Fix, and the Second Attempt

1. **Freeze tags:** turned on tag immutability for all ECR repositories and moved to commit SHA tags.
2. **Remove human push:** deleted ECR push rights from every IAM user. Only the GitHub OIDC role could push.
3. **Sign and attest:** added cosign keyless signing and SLSA provenance to the release workflow.
4. **Enforce:** rolled out the Kyverno policy in Audit mode for a week, fixed two unsigned sidecar images, then switched to Enforce.
5. **Answer compliance:** every running Pod now showed a digest, and `gh attestation verify` mapped each digest to an exact commit.

Two months later a developer tried to hot fix a production issue by pushing a local build to a new tag in a test repository and pointing the Deployment at it. Kyverno rejected the Pod in under a second with a clear message about the missing signature. The developer opened a PR instead, and the fix reached production through CI 14 minutes later.

---

## 9. Myths and Mistakes

#### Common myths

**✅ Pros**

- Reality: a digest proves content, but only a signature proves who built it.
- Reality: keyless signing removes the private key that teams usually leak.
- Reality: verification at admission is what actually blocks a swapped image.
- Reality: provenance lets you answer which commit is running in minutes.

**❌ Cons**

- Myth: version tags are enough because we never reuse them.
- Myth: signing means managing scary private keys forever.
- Myth: once CI signs images, we are protected.
- Myth: provenance is paperwork only auditors care about.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Signing a tag instead of a digest | The tag can move to an unsigned image | Always sign image@sha256 from the build output |
| Verifying without identity checks | Any valid Sigstore signature passes, even an attacker's | Pin certificate identity and OIDC issuer |
| Leaving humans with registry push | Laptop builds slip into production | Only the CI role can push |
| Going straight to Enforce | Unsigned system images break the cluster | Start in Audit mode, fix, then Enforce |
| Skipping checksum checks on downloads | A tampered binary runs in CI | Verify SHA-256 and signatures for every tool |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Tag vs digest? | Tags are movable labels; digests are content hashes and cannot change |
| How does keyless signing work? | OIDC token, Fulcio short lived certificate, Rekor log, signature on the digest |
| Where do you verify signatures? | Kubernetes admission with Kyverno or policy-controller, plus in CD |
| What is SLSA? | Supply chain framework; build levels from provenance to hardened builders |
| Someone pushed an image from a laptop. How do you prevent it? | Immutable tags, CI only push, signed digests, admission enforcement |

#### A weak answer and a strong one

> We use versioned tags and only senior engineers can push images.

> Tags can move, so we deploy by digest and keep ECR tags immutable. The release workflow is the only identity that can push, and it signs each digest with cosign keyless signing and attaches SLSA provenance. Kyverno verifies the signer's workflow identity and issuer at admission and pins the Pod to the digest. After we rolled this out, a laptop build was rejected in under a second.

The strong answer covers hash, signature, provenance and enforcement, and shows the control actually stopping something.

---

## 11. Try This Today

- **Step 1:** run the get-kubectl.sh script from this lesson, then change one byte of the downloaded file with `echo x >> kubectl` and run the check again to see it fail.
- **Step 2:** in a public GitHub repo, add a workflow that builds a small image, pushes it to GitHub Container Registry and signs it with `cosign sign --yes`. Public repos and GHCR are free.
- **Step 3:** on your laptop, run `cosign verify` with your workflow's identity and issuer, then try a wrong identity and watch it fail.
- **Step 4:** in a kind cluster, install Kyverno with Helm, apply a verifyImages policy and try to run an unsigned image.

---

## 12. Key Takeaways

- Integrity proves the artifact is unchanged, who built it and how it was built.
- Tags move; digests do not. Make tags immutable and deploy by digest.
- Sigstore keyless signing uses OIDC, Fulcio and Rekor, so there is no long lived key to leak.
- SLSA provenance links each digest to a repo, commit and workflow.
- Verification must be enforced at admission, or signing protects nothing.
- Next up is **Branch Protection**, which secures the step before the build, so only reviewed code ever reaches the pipeline that signs your artifacts.
