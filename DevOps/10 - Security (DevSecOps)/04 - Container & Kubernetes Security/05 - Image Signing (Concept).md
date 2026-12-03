# Image Signing (Concept)

*Security (DevSecOps) › Container & Kubernetes Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-image-signing-concept

Kian was a platform engineer at a food delivery company in Chennai. The dispatch service, which matches riders to orders, ran on Amazon EKS and scaled from 8 pods at noon to about 30 at dinner time. Images lived in Amazon ECR with tags like `dispatch/api:v7.4.0`, and the Deployment simply pointed at that tag.

One Friday, a long lived AWS access key from an old Jenkins agent ended up in a public GitHub gist. Someone used it to push a new image under the same tag, `v7.4.0`. Nodes that already had the old image cached kept running it. But when the cluster scaled out for dinner, 11 fresh nodes pulled the tag and got the attacker's build. For about two hours those pods mined cryptocurrency, slowed delivery estimates across the city and sent 4,200 rider location records to an outside server. The image name was right. The tag was right. Nothing in the cluster could tell the difference. The question Kian could not answer in the incident call was simple: "How do we know an image is really the one our pipeline built?"

![Map of this topic. A black header node, Image Signing (Concept), points to six parts inside a dashed box. What a signature proves, who built it and that it is unchanged. Keyless signing with OIDC, Fulcio and Rekor. Tags and digests, why tags can lie. Verify at deploy with an admission policy. Signing with a key using cosign sign and verify. And interview questions, what they really ask.](../images/security-devsecops-image-signing-concept/1796026441058-563874242.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Image Signing Proves

> 💡 **In one line**
> 
> Image signing attaches a cryptographic signature to an image's digest, so anyone who trusts the signer's public key or identity can check that the image was produced by that signer and has not changed by a single byte since.

A signature answers two questions. **Integrity:** is this the exact content that was signed? **Authenticity:** who signed it? It does not say the code inside is safe or bug free. A signed image with a vulnerable library is still vulnerable; signing only tells you it is the vulnerable image your own pipeline built, not someone else's.

The idea is the same as a signed cheque. The bank does not judge whether the payment is a good idea. It checks that the signature matches the account holder and that nobody changed the amount after signing.

![How image signing works from top to bottom. CI builds the image and pushes it to the registry. The registry returns a digest, the sha256 of the manifest, highlighted in yellow. CI signs that digest with a private key. The signature is stored next to the image in the registry. Finally the cluster verifies it, checking the public key and that the digest matches, shown as the black outcome node.](../images/security-devsecops-image-signing-concept/1796026441926-939909578.png)

*The signature covers the digest, so changing even one layer breaks the match.*

---

## 2. Tags, Digests and Why Tags Can Lie

Kian's incident happened because a tag is only a label. Anyone with push rights can move it to new content. A **digest** is the sha256 hash of the image manifest, and the manifest lists the hash of every layer. Change one byte anywhere and the digest changes.

|  | Tag | Digest | Signature |
|---|---|---|---|
| Example | dispatch/api:v7.4.0 | dispatch/api@sha256:8b2c...f329 | A separate artifact that names the digest |
| Can it change? | Yes, it can be pushed over | No, it is computed from content | No, it breaks if the digest differs |
| What it tells you | A human friendly name | Exactly which bytes | Which bytes and who vouched for them |
| Stops a swapped image? | No | Only if you pinned the right digest | Yes, if the cluster verifies it |

You can see the digest behind a tag with standard tools. This is from Kian's laptop with the AWS CLI v2 and Docker 27, run against the real and the tampered image during the investigation:

```bash
aws ecr describe-images --repository-name dispatch/api \
  --image-ids imageTag=v7.4.0 \
  --query 'imageDetails[0].imageDigest' --output text
```

```plaintext
sha256:b5c1fb2efc6d6b4674c2fdcc48ce01b43a3b7c03763c0c3355de0099ee0f8c73
```

The pipeline logs showed the release build had produced `sha256:8b2cd4d1d0b3...`. The digest now behind `v7.4.0` was different, which proved the tag had been moved. Pinning digests helps, but someone still has to decide which digest is trustworthy. Signing is how a machine makes that decision.

> **Note**
> 
> Turning on tag immutability in ECR stops a tag from being overwritten. It is worth doing on day one, but it does not stop an attacker from pushing a new tag and getting a Deployment pointed at it. Signing covers that case too.

---

## 3. Signing With a Key Pair Using cosign

The most widely used open source tool is **cosign** from the Sigstore project, a CNCF project. The simplest way to learn it is with your own key pair. Outputs below are from cosign on a MacBook against a test repository; your digests will differ.

```bash
cosign generate-key-pair
```

*Creates cosign.key, the private key protected by a password, and cosign.pub, the public key you share.*

```plaintext
Enter password for private key:
Enter password for private key again:
Private key written to cosign.key
Public key written to cosign.pub
```

```bash
cosign sign --key cosign.key 123456789012.dkr.ecr.ap-south-1.amazonaws.com/dispatch/api@sha256:8b2cd4d1d0b36dbbb821266ea3e82f5c14c608d3766f823334d90118730cf329
cosign verify --key cosign.pub 123456789012.dkr.ecr.ap-south-1.amazonaws.com/dispatch/api@sha256:8b2cd4d1d0b36dbbb821266ea3e82f5c14c608d3766f823334d90118730cf329
```

*Always sign by digest, not by tag, so the signature names exact content.*

```plaintext
Verification for 123456789012.dkr.ecr.ap-south-1.amazonaws.com/dispatch/api@sha256:8b2cd4d1d0b36dbbb821266ea3e82f5c14c608d3766f823334d90118730cf329 --
The following checks were performed on each of these signatures:
  - The cosign claims were validated
  - Existence of the claims in the transparency log was verified offline
  - The signatures were verified against the specified public key

[{"critical":{"identity":{"docker-reference":"123456789012.dkr.ecr.ap-south-1.amazonaws.com/dispatch/api"},"image":{"docker-manifest-digest":"sha256:8b2cd4d1d0b36dbbb821266ea3e82f5c14c608d3766f823334d90118730cf329"},"type":"cosign container image signature"},"optional":null}]
```

The JSON at the end is the signed payload. It names the repository and the exact digest. Running the same verify against the tampered digest fails, because nobody ever signed it:

```plaintext
Error: no signatures found
error during command execution: no signatures found
```

cosign stores the signature in the same registry as an extra OCI artifact linked to the image, so no separate signature server is needed. The weak point of this method is the private key itself: it must live in a secrets manager or a KMS such as AWS KMS, be rotated, and never sit on a laptop or Jenkins agent, which is exactly how Kian's company got hurt.

---

## 4. Keyless Signing With Sigstore

Keyless signing removes the long lived private key. Instead of a key, the signer proves who they are with an OIDC token, for example the one GitHub Actions gives every workflow run.

![Keyless signing in two rows. First row: the GitHub Actions job asks for an OIDC token. Fulcio, highlighted in yellow, checks it and issues a certificate valid for about 10 minutes. cosign signs with a throwaway key bound to that certificate. Second row: Rekor, highlighted in yellow, records the signature in a public transparency log. The result is a signature in the registry tied to the workflow identity, shown as the black outcome node.](../images/security-devsecops-image-signing-concept/1796026442522-407922271.png)

*No key is stored anywhere. The identity is the workflow file and branch that ran.*

- **Fulcio:** is Sigstore's certificate authority. It turns a valid OIDC token into a short lived signing certificate that names the identity, such as a workflow path and branch.
- **Rekor:** is a public, append only transparency log. Every signature is recorded there, so a signature made at an odd time or by an unexpected identity can be spotted later.
- **The throwaway key:** lives only for the signing step and is discarded. There is nothing to leak afterwards.

Here is the release workflow Kian wrote. It builds, pushes and signs by digest in one job, with no stored AWS keys either, because the AWS role is also assumed through OIDC.

```yaml
name: release
on:
  push:
    branches: [main]
permissions:
  contents: read
  id-token: write
jobs:
  build-sign:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/github-ecr-push
          aws-region: ap-south-1
      - id: ecr
        uses: aws-actions/amazon-ecr-login@v2
      - id: build
        uses: docker/build-push-action@v6
        with:
          push: true
          tags: ${{ steps.ecr.outputs.registry }}/dispatch/api:${{ github.sha }}
      - uses: sigstore/cosign-installer@v3
      - name: Sign the image by digest
        env:
          IMAGE: ${{ steps.ecr.outputs.registry }}/dispatch/api@${{ steps.build.outputs.digest }}
        run: cosign sign --yes "$IMAGE"
```

*.github/workflows/release.yml, checked with actionlint and yamllint.*

- **id-token: write:** lets the job request the OIDC token that both AWS and Fulcio accept.
- **steps.build.outputs.digest:** is the digest that build-push-action reports, so the signature names exactly what was pushed.
- **cosign sign --yes:** signs keylessly and skips the interactive prompt about uploading to the public Rekor log.

> **Note**
> 
> Rekor's public instance records the image name and digest. Companies that do not want that metadata public run a private Sigstore stack, or use key based signing with a KMS.

---

## 5. Verifying at Deploy Time

A signature nobody checks is decoration. The check has to happen where images are admitted: in the cluster. Kian used Kyverno 1.13 or later, a Kubernetes policy engine that can verify cosign signatures before a pod is created.

```yaml
apiVersion: kyverno.io/v1
kind: ClusterPolicy
metadata:
  name: verify-dispatch-images
spec:
  webhookTimeoutSeconds: 30
  background: false
  rules:
    - name: require-signed-images
      match:
        any:
          - resources:
              kinds:
                - Pod
              namespaces:
                - dispatch
      verifyImages:
        - imageReferences:
            - "123456789012.dkr.ecr.ap-south-1.amazonaws.com/dispatch/*"
          failureAction: Enforce
          mutateDigest: true
          verifyDigest: true
          attestors:
            - entries:
                - keyless:
                    subject: "https://github.com/quickbite/dispatch/.github/workflows/release.yml@refs/heads/main"
                    issuer: "https://token.actions.githubusercontent.com"
                    rekor:
                      url: https://rekor.sigstore.dev
```

*verify-images.yaml for the dispatch namespace. Kyverno needs read access to ECR, usually through an IAM role for its service account.*

- **subject and issuer:** accept only signatures made by the release workflow on main through GitHub's OIDC issuer. A signature from a fork or another branch fails.
- **mutateDigest: true:** rewrites the image tag in the pod to the verified digest, so every node pulls exactly what was checked, even if the tag moves later.
- **failureAction: Enforce:** blocks the pod instead of only reporting it.

When Kian replayed the attack in staging by applying a pod that used the tampered image, Kyverno refused it. The message looks like this; the exact wording varies a little between Kyverno versions:

```plaintext
Error from server: admission webhook "mutate.kyverno.svc-fail" denied the request:

resource Pod/dispatch/dispatch-api-test was blocked due to the following policies

verify-dispatch-images:
  require-signed-images: 'failed to verify image 123456789012.dkr.ecr.ap-south-1.amazonaws.com/dispatch/api:v7.4.0:
    .attestors[0].entries[0].keyless: no signatures found'
```

---

## 6. Signing Tools Compared

| Tool | How it signs | Where you meet it | Good to know |
|---|---|---|---|
| cosign (Sigstore) | Key pair, KMS or keyless OIDC | Most Kubernetes and open source projects | Verified by Kyverno and Sigstore policy-controller |
| Notation (Notary Project) | X.509 certificates and plugins | Azure Key Vault, AWS Signer, enterprise PKI | Verified by Ratify and Kyverno |
| AWS Signer | Managed signing profiles through Notation | ECR and EKS heavy shops | No key handling, AWS managed |
| Red Hat Trusted Artifact Signer | A supported private Sigstore stack | OpenShift and regulated companies | Keeps Rekor data inside the company |
| Docker Content Trust | Notary v1 with signed tags | Older Docker setups | Rarely chosen for new projects |

For most teams starting fresh, cosign with keyless signing in CI is the shortest path. Teams with an existing certificate authority, or a rule that keys must sit in a cloud KMS, often choose Notation or cosign with a KMS key.

---

## 7. Kian's Fix, Step by Step

The leaked key was disabled within the hour and the bad pods were replaced. The lasting fix took a week.

1. **Remove static keys:** delete the Jenkins agent's access key and push images only from GitHub Actions through an OIDC role.
2. **Lock tags:** set the ECR repository to `IMMUTABLE` tags so a release tag can never be pushed over.
3. **Sign every release:** add `cosign sign --yes` by digest to the release workflow.
4. **Audit first:** install the Kyverno policy with `failureAction: Audit` for three days and fix every unsigned image it reports.
5. **Enforce:** switch to `Enforce` in the dispatch namespace, then roll out to the other namespaces.
6. **Watch the log:** alert on any Rekor entry for the company's images made outside the release workflow.

Two months later a security consultant tested the setup with a valid but unsigned image pushed under a new tag. The pod never started; the admission webhook denied it in under a second. The dinner scale out that weekend pulled 30 pods, all resolved to the same verified digest.

> 💡 **What changed**
> 
> The attacker in the first incident did nothing clever. They had push access and the cluster trusted whatever the registry said. After the fix, push access alone is useless: without the release workflow's identity, there is no signature, and without a signature, there is no pod.

---

## 8. Common Myths

**✅ Pros**

- Reality: a signature proves origin and integrity, not that the code is free of bugs.
- Reality: signing does nothing until the cluster verifies signatures at admission.
- Reality: keyless signing still has strong identity, from OIDC and a public log.
- Reality: private registries can be pushed to with leaked credentials, as Kian saw.

**❌ Cons**

- Myth: a signed image is a secure image.
- Myth: once CI signs images, we are protected.
- Myth: keyless means anyone can sign as anyone.
- Myth: our registry is private, so images cannot be swapped.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Signing by tag | The signature may not match what was pushed | Sign the digest from the build step |
| Verifying only the issuer | Any GitHub workflow anywhere passes | Check the exact subject: repo, workflow and branch |
| Storing cosign.key in the repo | Anyone with read access can sign | Use keyless or a cloud KMS key |
| Enforcing on day one | Third party images like ingress controllers stop starting | Audit first, then add rules for vendor images |
| Not pinning to digest after verify | The node may pull a different image later | Use mutateDigest or deploy by digest |

---

## 10. Interview Questions on This Topic

Image signing comes up in DevSecOps and platform interviews, usually as part of a supply chain security question.

| Question | What a strong answer includes |
|---|---|
| What does an image signature prove? | Integrity of the digest and who signed it, not code quality |
| Why sign digests and not tags? | Tags move, digests are content hashes |
| What is keyless signing? | OIDC identity, Fulcio short lived cert, Rekor transparency log, no stored key |
| Where should verification happen? | At admission with Kyverno, policy-controller or Ratify, plus digest pinning |
| How do you roll out enforcement? | Audit mode, fix unsigned images, then enforce per namespace |

#### A weak answer and a strong one

> Image signing means we sign images with cosign so they are secure.

> Signing binds an image digest to an identity. In CI we sign the digest from the build step with cosign keyless, so the identity is our release workflow on main, issued by Fulcio and logged in Rekor. The cluster runs a Kyverno verifyImages policy that checks that exact subject and pins pods to the verified digest. We added it after someone pushed a modified image under a real tag; afterwards, push access alone was not enough to run code.

The strong answer separates what signing proves from what it does not, covers both signing and verification, and ties it to a real reason.

---

## 11. Try This Today

All of this runs free on a laptop with Docker, in about 30 minutes.

- **Install cosign:** with `brew install cosign` or from the Sigstore GitHub releases.
- **Run a local registry:** `docker run -d -p 5000:5000 --name reg registry:2`, then tag and push `alpine:3.20` to `localhost:5000/alpine:3.20`.
- **Find the digest:** `docker buildx imagetools inspect localhost:5000/alpine:3.20` and copy the Digest line.
- **Sign and verify:** `cosign generate-key-pair`, then sign and verify by digest with `--tlog-upload=false` on sign and `--insecure-ignore-tlog` on verify, since this is a local test. Add `--allow-insecure-registry` if cosign asks for HTTPS.
- **Break it:** push a different image to the same tag, look up its new digest and watch verify fail.

---

## 12. Key Takeaways

- A signature proves an image's digest is unchanged and who signed it; it says nothing about code quality.
- Tags can be moved; always sign and deploy by digest.
- cosign supports key pairs, KMS keys and keyless signing through OIDC, Fulcio and Rekor.
- Signing only helps when the cluster verifies at admission, with an exact signer identity.
- Roll out enforcement in audit mode first, then enforce namespace by namespace.
- Next up is **Kubernetes RBAC**, which controls who can create, change or delete resources in the cluster, so only the right people and pipelines can deploy at all.
