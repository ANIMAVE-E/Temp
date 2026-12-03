# Image signing

*OpenShift › Security & Compliance Advanced*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-image-signing

Krishna was the platform engineer for a general insurance company in Pune. The OpenShift cluster had 40 worker nodes and ran 18 microservices for policy sales, claims and payments, all pulled from the company's Quay registry. One Monday the security team found something odd during a quarterly review. The payments deployment was running an image that no pipeline had ever built. It had been pushed straight from a developer's laptop during a late night debugging session, tagged as the normal release tag, and it had served real customer payments for three days.

Nothing bad had happened, but the auditor's question was simple and uncomfortable: "Can you prove that every image running in production came from your approved pipeline?" Krishna could not. The registry had push permissions for 26 people, tags could be overwritten, and OpenShift would happily run anything it could pull. The answer Krishna built over the next week is image signing, and this lesson walks through it step by step.

![Map of this topic. At the top is Image signing in a black box. Below it, inside a dashed box, are six parts: why sign images, because tags can lie. Enforce on OpenShift with ClusterImagePolicy. How it works, with digest, key and signature. Krishna's audit, an unsigned image in prod. Signing with cosign, on a laptop and in a pipeline. And interview questions, what they really ask.](../images/openshift-image-signing/1796022540606-960016020.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Image Signing Actually Is

> 💡 **In one line**
> 
> Image signing attaches a cryptographic signature to a container image digest, made with a private key that only your trusted pipeline holds, so that OpenShift can check the signature with the matching public key and refuse to run any image that was not signed.

A container image is identified by two things: a human friendly **tag** such as `payments:2.8.1` and an immutable **digest** such as `sha256:4f2a...`. The digest is a hash of the image manifest, so if even one byte changes, the digest changes. A signature is made over that digest, which means it proves two things at once: who approved the image, and that the image has not changed since.

Most teams today sign with **cosign**, part of the open source Sigstore project. Red Hat ships a supported Sigstore stack called **Red Hat Trusted Artifact Signer**, and OpenShift Pipelines can sign images automatically through **Tekton Chains**. On the cluster side, CRI-O on every node does the actual checking.

---

## 2. Why Tags and Registry Permissions Are Not Enough

Krishna first thought tighter registry permissions would fix the problem. They help, but they do not prove anything at the moment a pod starts.

| Control | What it protects | What it cannot prove |
|---|---|---|
| Registry push permissions | Who can upload to a repository | That an image came from the pipeline and not a laptop |
| Immutable tags in Quay | A tag cannot be overwritten later | Who built the image the first time |
| Vulnerability scanning | Known CVEs inside the image | That the image is the one your team approved |
| Pinning by digest | The exact bytes you deploy | Who produced those bytes |
| Image signing plus enforcement | Only images signed by your key run | That your own pipeline is not compromised |

Signing is the only control in that table that the node itself checks just before pulling. It does not replace the others. A good setup uses all of them together.

---

## 3. How Signing and Verification Work

Signing happens once, at the end of a successful build. The pipeline pushes the image, gets back the digest from the registry, and signs that digest with a private key. cosign stores the signature in the same repository as an extra artifact, so no separate signature server is needed.

![Signing flow in two rows. First row: the pipeline builds the image with podman build, then pushes to Quay and the registry returns a digest, then cosign sign uses the private key to sign the digest, highlighted in yellow. Second row: the signature is stored next to the image, and the result is a signed image ready to deploy, shown in black.](../images/openshift-image-signing/1796022541295-173144843.png)

*The signature covers the digest, not the tag, so it survives retagging and catches any change.*

Verification happens on every pull. When a pod lands on a node, the kubelet asks CRI-O to pull the image. CRI-O reads the node's signature policy, fetches the signature for that digest, and checks it with the public key.

![Verification flow from top to bottom. A pod is scheduled and the kubelet asks CRI-O to pull the image. CRI-O reads its policy from /etc/containers/policy.json. It fetches the signature and verifies it with the public key, highlighted in yellow. If the signature is valid, the image is pulled and the container starts, shown in black. If the signature is missing or wrong, the pull is rejected with SignatureValidationFailed, shown in grey.](../images/openshift-image-signing/1796022541955-430162157.png)

*The node does the check, so an unsigned image never starts, whatever the Deployment says.*

- **Private key:** lives only in the pipeline, ideally in a Kubernetes Secret, Vault or a KMS. Whoever holds it can approve images.
- **Public key:** goes into the cluster policy. Sharing it is safe.
- **Keyless signing:** an alternative where Sigstore's Fulcio issues a short lived certificate tied to an OIDC identity, and Rekor records the signature in a transparency log.

---

## 4. Signing an Image with cosign

Start on a laptop to see the pieces. First create a key pair. cosign asks for a password to encrypt the private key.

```bash
cosign generate-key-pair
```

*Creates `cosign.key` (encrypted private key) and `cosign.pub` (public key) in the current folder.*

```plaintext
Enter password for private key:
Enter password for private key again:
Private key written to cosign.key
Public key written to cosign.pub
```

Next, find the digest of the image you want to sign. Always sign by digest, never by tag, because a tag can point somewhere else tomorrow.

```bash
skopeo inspect --format '{{.Digest}}' docker://quay.io/acme/payments:2.8.1
```

*`skopeo inspect` reads the manifest from the registry without pulling the image.*

```plaintext
sha256:4f2a9c1e7b3d5a8f0e6c2b9d1a7f3e5c8b0d4a6f2e9c7b1d3a5f8e0c6b2d9a41
```

```bash
cosign sign --key cosign.key quay.io/acme/payments@sha256:4f2a9c1e7b3d5a8f0e6c2b9d1a7f3e5c8b0d4a6f2e9c7b1d3a5f8e0c6b2d9a41
cosign verify --key cosign.pub quay.io/acme/payments:2.8.1
```

*`cosign sign` pushes the signature to the same repository. `cosign verify` resolves the tag to a digest and checks the signature.*

With cosign 2.x the verify output looks like this; your digest will differ.

```plaintext
Verification for quay.io/acme/payments:2.8.1 --
The following checks were performed on each of these signatures:
  - The cosign claims were validated
  - Existence of the claims in the transparency log was verified offline
  - The signatures were verified against the specified public key

[{"critical":{"identity":{"docker-reference":"quay.io/acme/payments"},"image":{"docker-manifest-digest":"sha256:4f2a9c1e7b3d5a8f0e6c2b9d1a7f3e5c8b0d4a6f2e9c7b1d3a5f8e0c6b2d9a41"},"type":"cosign container image signature"},"optional":null}]
```

The JSON at the end is the signed payload. Notice that it names the repository and the exact digest, which is what the cluster will check later. By default cosign also records the signature in the public Rekor transparency log. For private images many companies run their own Sigstore services through Red Hat Trusted Artifact Signer or turn the upload off.

---

## 5. Signing Inside the Pipeline

A key on a laptop defeats the purpose. Krishna moved signing into the release pipeline, so the only way to get a signed image is to pass every pipeline stage.

```bash
#!/usr/bin/env bash
set -euo pipefail

IMAGE="quay.io/acme/payments"
TAG="${GIT_COMMIT:?GIT_COMMIT must be set}"

podman build -t "${IMAGE}:${TAG}" .
podman push --digestfile digest.txt "${IMAGE}:${TAG}"
DIGEST="$(cat digest.txt)"

cosign sign --yes --key env://COSIGN_PRIVATE_KEY "${IMAGE}@${DIGEST}"
cosign verify --key cosign.pub "${IMAGE}@${DIGEST}" > /dev/null
echo "Signed ${IMAGE}@${DIGEST}"
```

*`--digestfile` captures the exact digest that was pushed. `env://COSIGN_PRIVATE_KEY` reads the key from an environment variable injected from a secret, and `COSIGN_PASSWORD` supplies its password. `--yes` skips the interactive prompt.*

If your team uses OpenShift Pipelines, Tekton Chains can do this without any script. Chains watches finished TaskRuns, signs the images they produced, and can also attach a signed provenance record. You give it a key by creating a secret named `signing-secrets` in the `openshift-pipelines` namespace.

```bash
cosign generate-key-pair k8s://openshift-pipelines/signing-secrets
oc patch tektonconfig config --type=merge -p '{"spec":{"chain":{"artifacts.oci.storage":"oci","artifacts.taskrun.format":"in-toto"}}}'
```

*cosign can write the key pair straight into a Kubernetes Secret. The patch tells Chains to store signatures in the registry as OCI artifacts.*

> **Note**
> 
> Signing proves where an image came from, not that it is safe. A pipeline that signs everything it builds will also sign a vulnerable image. Put the vulnerability scan and tests before the signing step so that only images that pass get a signature.

---

## 6. Enforcing Signatures with ClusterImagePolicy

Signing without enforcement is just decoration. OpenShift provides two resources in the `config.openshift.io` API group: **ClusterImagePolicy** for the whole cluster and **ImagePolicy** for one namespace. On older OpenShift 4 releases they were Technology Preview behind a feature gate and used `v1alpha1`, so check what your cluster offers first.

```bash
oc api-resources | grep -i imagepolicies
```

```plaintext
clusterimagepolicies                          config.openshift.io/v1     false        ClusterImagePolicy
imagepolicies                                 config.openshift.io/v1     true         ImagePolicy
```

Krishna's policy covers the payments and orders repositories. The `keyData` field holds the base64 encoded contents of `cosign.pub`, which you can produce with `base64 -w0 cosign.pub`.

```yaml
apiVersion: config.openshift.io/v1
kind: ClusterImagePolicy
metadata:
  name: acme-payments-signed
spec:
  scopes:
    - quay.io/acme/payments
    - quay.io/acme/orders
  policy:
    rootOfTrust:
      policyType: PublicKey
      publicKey:
        keyData: LS0tLS1CRUdJTiBQVUJMSUMgS0VZLS0tLS0KTUZrd0V3WUhLb1pJemowQ0FRWUlLb1pJemowREFRY0RRZ0FFLi4uCi0tLS0tRU5EIFBVQkxJQyBLRVktLS0tLQo=
    signedIdentity:
      matchPolicy: MatchRepoDigestOrExact
```

*`scopes` lists the repositories the rule applies to. `rootOfTrust` says which key to trust. `MatchRepoDigestOrExact` requires the signed identity to match the repository being pulled.*

After `oc apply -f`, the Machine Config Operator renders the policy into files on every node and rolls it out pool by pool. Watch it with `oc get mcp` and inspect a node to see what CRI-O will read.

```bash
oc get mcp worker
oc debug node/worker-07 -- chroot /host cat /etc/containers/policy.json
```

```plaintext
NAME     CONFIG                                             UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
worker   rendered-worker-9a2b41c7e0d35f86a1b2c3d4e5f60718   False     True       False      40             12                  12                    0                      412d

{
  "default": [{"type": "insecureAcceptAnything"}],
  "transports": {
    "docker": {
      "quay.io/acme/payments": [
        {
          "type": "sigstoreSigned",
          "keyData": "LS0tLS1CRUdJTiBQVUJMSUMgS0VZLS0tLS0K...",
          "signedIdentity": {"type": "matchRepoDigestOrExact"}
        }
      ]
    }
  }
}
```

Then test it on purpose. Krishna pushed an unsigned test tag and tried to run it. The output below is typical; the exact wording varies a little between releases.

```bash
oc -n payments run sig-test --image=quay.io/acme/payments:unsigned-test
oc -n payments get events --field-selector involvedObject.name=sig-test
```

```plaintext
LAST SEEN   TYPE      REASON    OBJECT         MESSAGE
9s          Normal    Pulling   pod/sig-test   Pulling image "quay.io/acme/payments:unsigned-test"
8s          Warning   Failed    pod/sig-test   Failed to pull image "quay.io/acme/payments:unsigned-test": SignatureValidationFailed: Source image rejected: A signature was required, but no signature exists
```

For a single team, a namespaced **ImagePolicy** uses the same spec and applies only to pods in that namespace. That lets the claims team turn on signing before the whole cluster is ready.

---

## 7. Ways to Sign and Enforce, Compared

| Option | How trust works | Good fit |
|---|---|---|
| cosign with a key pair | Private key in the pipeline, public key in the policy | Most teams starting out; simple and offline friendly |
| cosign keyless | Short lived Fulcio certificate tied to an OIDC identity, logged in Rekor | Teams that do not want to manage long lived keys |
| Tekton Chains | Signs TaskRun outputs automatically with a configured key | Teams already on OpenShift Pipelines |
| Red Hat Trusted Artifact Signer | Your own Fulcio and Rekor services run inside your environment | Regulated companies that cannot use the public Sigstore services |
| Red Hat Advanced Cluster Security | Policy checks signatures at deploy time against signature integrations | Teams that want admission level alerts and reports |

Node level enforcement with ClusterImagePolicy is the strongest because CRI-O refuses the pull itself. Admission level tools give nicer messages and reports. Many clusters use both.

---

## 8. Krishna's Audit, Fixed Properly

Here is the rollout Krishna used across all 18 services in five working days.

1. **Create the key:** generate a cosign key pair, store the private key only in the pipeline's secret store, and give the public key to the platform repo.
2. **Sign in CI:** add the signing step after tests and the vulnerability scan, signing the pushed digest.
3. **Backfill:** sign the digests currently running in production, after checking each one against the pipeline history.
4. **Start small:** apply an ImagePolicy to the claims namespace first and watch for failed pulls for two days.
5. **Go cluster wide:** apply the ClusterImagePolicy for all company repositories and wait for `oc get mcp` to show every pool updated.
6. **Prove it:** push an unsigned tag, show the SignatureValidationFailed event to the auditor, and save the evidence.

Three weeks later a developer tried the old laptop shortcut again during an incident. The pod failed to start within seconds, the developer asked in the team channel, and the fix went through the pipeline in 12 minutes instead. The auditor got a clear yes.

> 💡 **What changed**
> 
> The registry still allowed 26 people to push. What changed was that pushing no longer meant running. Only the pipeline held the private key, and every node checked the signature before starting a container.

---

## 9. Myths and Mistakes

#### Common myths

**✅ Pros**

- Reality: a signature proves origin and integrity; scanning and tests prove safety.
- Reality: signatures cover the digest, so retagging an image keeps it valid.
- Reality: the public key is safe to share; only the private key must stay secret.
- Reality: OpenShift enforces signatures on the node through CRI-O, with no extra product required.

**❌ Cons**

- Myth: a signed image is a secure image.
- Myth: every new tag needs a new signature.
- Myth: both keys must be hidden from the cluster.
- Myth: you need a third party admission controller to block unsigned images.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Signing by tag | The tag may resolve to a different digest than the one tested | Sign the digest returned by the push |
| Keeping the private key on laptops | Anyone with the laptop can approve images | Keep it only in the pipeline secret store or a KMS |
| Applying a cluster policy on day one | Older unsigned images fail to restart and cause an outage | Backfill signatures and start with one namespace |
| Scoping the policy to a whole registry | Base images and vendor images from that registry also get blocked | Scope to your own repositories first |
| Never testing the rejection | A typo in scopes means nothing is enforced | Run an unsigned image on purpose and check the event |

---

## 10. Interview Questions on This Topic

Supply chain security comes up often in OpenShift and platform interviews, especially at banks, insurers and product companies with audits.

| Question | What a strong answer includes |
|---|---|
| Why sign container images? | Prove origin and integrity at pull time, not just control who can push |
| Why sign the digest and not the tag? | Tags are mutable; the digest is a hash of the manifest |
| How does OpenShift enforce signatures? | ClusterImagePolicy or ImagePolicy, rendered by MCO into policy.json, checked by CRI-O |
| Key based vs keyless signing? | Long lived key pair versus short lived Fulcio certificate with Rekor log |
| How do you roll out enforcement safely? | Backfill, one namespace first, watch events, then cluster wide |

#### A weak answer and a strong one

> We sign images with cosign so that they are secure, and OpenShift checks them.

> Our pipeline signs the pushed digest with cosign after tests and scanning, and only the pipeline holds the private key. On OpenShift we apply a ClusterImagePolicy with the public key for our repositories, the Machine Config Operator writes it into policy.json on every node, and CRI-O rejects unsigned pulls with SignatureValidationFailed. We rolled it out namespace first after backfilling signatures for running images.

The strong answer explains who holds which key, where the check happens and how the rollout avoided an outage. Each of those invites a follow up the candidate can handle.

---

## 11. Try This Today

You can practise signing for free in about 20 minutes with cosign and ttl.sh, a free anonymous registry where images expire on their own.

- **Install cosign:** from the Sigstore releases page or with `brew install cosign`.
- **Push a test image:** `podman pull docker.io/library/busybox:1.36`, then tag and push it as `ttl.sh/yourname-signdemo:1h`.
- **Sign and verify:** run `cosign generate-key-pair`, sign the pushed digest, then `cosign verify --key cosign.pub` the tag.
- **Break it:** generate a second key pair and verify with the wrong public key to see the failure.
- **Go further:** on OpenShift Local, which is free with a Red Hat developer account, apply an ImagePolicy in a test namespace and try an unsigned image.

> **Note**
> 
> The default cosign settings record signatures in the public Rekor log, so use only throwaway demo images for this exercise.

---

## 12. Key Takeaways

- Image signing proves who approved an image and that its digest has not changed.
- Always sign the digest returned by the push, never just the tag.
- Only the pipeline should hold the private key; the public key goes into the cluster policy.
- ClusterImagePolicy and ImagePolicy are rendered into policy.json, and CRI-O rejects unsigned pulls on the node.
- Roll out enforcement gradually and test the rejection on purpose.
- Next up is **Monolith to containers**, which shows how to package a large legacy application as a container image and run it on OpenShift before splitting it up.
