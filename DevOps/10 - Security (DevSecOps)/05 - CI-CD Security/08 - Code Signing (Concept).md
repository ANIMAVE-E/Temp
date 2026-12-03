# Code Signing (Concept)

*Security (DevSecOps) › CI/CD Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-code-signing-concept

Trisha ran the platform team at a logistics company in Hyderabad. About 60 microservices ran on an Amazon EKS cluster of 40 nodes, and the parcel tracking page served around 90,000 customers a day. Images lived in a private registry, and every deployment pulled them by tag, like `tracking-api:2.4.1`.

One Saturday a registry token leaked through a debug line in a build log. Someone pushed a new image under the same tag, `tracking-api:2.4.1`, with a crypto miner inside. When the cluster scaled up that evening, the new nodes pulled the poisoned image. For six hours CPU sat at 100%, the tracking page crawled, and the extra compute cost about ₹1.8 lakh before anyone noticed.

The worst part came in the war room. The security lead asked a simple question: which of the images running right now did our own pipeline actually build? Nobody could answer. The tag looked right, the registry looked right, and there was no way to tell a real image from a fake one. Trisha spent the next month fixing exactly that.

![Map of this topic. A black header node reads Code Signing and points to six parts. What it proves, who built it and that it is unchanged. How it works, hash, sign and verify. What gets signed, commits, images and binaries. Keyless signing with Sigstore and cosign. Verify at deploy, where Kyverno blocks unsigned images. And interview questions, what they really ask.](../images/security-devsecops-code-signing-concept/1796026353640-438598553.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Code Signing Is

> 💡 **In one line**
> 
> Code signing attaches a cryptographic signature to code or an artifact, made with a private key, so anyone with the matching public key or certificate can check who produced it and that not a single byte has changed since.

A signature answers two questions. **Authenticity**: did this really come from our release pipeline, or from someone pretending to be it? **Integrity**: is this exactly what was signed, or was it changed on the way? A checksum alone only answers the second one, and only if the attacker cannot replace the checksum too.

Code signing does not say the code is good. A signed binary can still have bugs or even malware if the build system itself was compromised. Signing tells you where something came from. Scanning, reviews and secure builds tell you whether it is safe.

---

## 2. How a Digital Signature Works

Every signature system follows the same three steps. First, compute a hash of the artifact, a short fingerprint that changes completely if one bit changes. Second, sign that hash with a private key that only the signer holds. Third, the verifier computes the hash again and uses the public key to check the signature against it.

![How a digital signature works, in two rows. First row: the artifact, an image or binary. A SHA-256 hash, its unique fingerprint. Sign the hash with the private key, in yellow. Second row: ship both the artifact and the signature. Verify with the public key and a fresh hash, in yellow. Deploy or reject, depending on match or mismatch, in black.](../images/security-devsecops-code-signing-concept/1796026354931-72134644.png)

*Only the private key can create the signature. Anyone with the public key can check it.*

You can see this with plain OpenSSL. These commands create an RSA key pair, sign a release file and verify it.

```bash
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:3072 -out private.pem
openssl pkey -in private.pem -pubout -out public.pem
openssl dgst -sha256 -sign private.pem -out app.sig app.tar.gz
openssl dgst -sha256 -verify public.pem -signature app.sig app.tar.gz
```

*`genpkey` makes the private key, `pkey -pubout` extracts the public key, and `dgst -sign` hashes the file with SHA-256 and signs the hash.*

```plaintext
Verified OK
```

Now append one byte to `app.tar.gz` and run the verify command again. OpenSSL 3 and later print a few library error lines first, then the verdict, and exit with status 1:

```plaintext
Verification failure
```

---

## 3. What Gets Signed in DevOps

| What | Common tools | Where it is checked |
|---|---|---|
| Git commits and tags | GPG, SSH keys, gitsign | GitHub Verified badge, required signatures rule |
| Container images | cosign (Sigstore), Notation | Admission controllers like Kyverno, Ratify |
| Windows executables | signtool with Authenticode | Windows SmartScreen and installers |
| macOS apps | codesign plus Apple notarisation | Gatekeeper on every Mac |
| Linux packages | GPG keys for RPM and APT repositories | dnf and apt before installing |
| npm and PyPI packages | Sigstore based provenance | npm audit signatures, PyPI attestations |
| Helm charts | helm package --sign | helm verify and helm install --verify |

You already trust signatures every day. When `apt` refuses a repository with a `NO_PUBKEY` error, it is a signature check failing. DevOps simply applies the same idea to the things your own team builds.

---

## 4. Keys, Certificates and Keyless Signing

The whole system is only as strong as the private key. If an attacker steals it, they can sign anything and it will look genuine. So keys used for releases normally live in a hardware security module or a cloud service such as AWS KMS, Azure Key Vault or Google Cloud KMS, where the key can sign but can never be exported.

- **Certificate:** binds a public key to an identity, like a company name or a CI workflow, and is issued by a certificate authority.
- **Timestamp:** proves the signature was made while the certificate was still valid, so old releases stay verifiable after it expires.
- **Revocation:** marks a certificate as untrusted if its key leaks.

Managing long lived keys is hard, and that is why **Sigstore** became popular. With keyless signing there is no long lived key to steal. The CI job proves its identity with an OIDC token, the **Fulcio** certificate authority issues a certificate valid for about 10 minutes, the signature is made with a throwaway key, and the event is recorded in **Rekor**, a public transparency log. The verifier later checks the identity, for example "this exact workflow on the main branch", instead of a key.

![Keyless signing with Sigstore, in two rows. First row: the CI job gets an OIDC token. Fulcio issues a 10 minute certificate, in yellow. cosign signs the image digest. Second row: Rekor records a public log entry, in yellow. The registry stores the signature next to the image. Kyverno verifies the signature before pods run, in black.](../images/security-devsecops-code-signing-concept/1796026356367-31683017.png)

*Keyless signing ties the signature to the CI workflow identity instead of a key someone has to guard.*

---

## 5. Signing Commits

Git lets anyone type any name and email into a commit. Signing proves the commit came from someone holding a known key. Modern Git can sign with the SSH key you already use for GitHub.

```bash
git config --global gpg.format ssh
git config --global user.signingkey ~/.ssh/id_ed25519.pub
git config --global commit.gpgsign true
git config --global gpg.ssh.allowedSignersFile ~/.ssh/allowed_signers
git commit -m "Add ETA cache"
git log --show-signature -1
```

*`commit.gpgsign` signs every commit. The allowed signers file maps emails to trusted public keys so Git can verify locally.*

```plaintext
commit 3f9c2a1e7b4d8c0f5a6e2d1b9c7a4e8f0d2b6c3a
Good "git" signature for trisha@parcelpath.example with ED25519 key SHA256:Qm7rV2c9kXyT1sP0bN4eH8jL6wZ3aF5uD2gC7vR1oYs
Author: Trisha Rao <trisha@parcelpath.example>
Date:   Tue Nov 24 11:42:07 2026 +0530

    Add ETA cache
```

Upload the same public key to GitHub as a *signing key*, and commits show a Verified badge. Combined with the required signatures rule from the previous topic, unsigned commits cannot reach main.

---

## 6. Signing and Verifying Container Images

Images should be signed by the pipeline that builds them, and always by **digest**, never by tag. A tag like `2.4.1` can be moved to a different image; a digest like `sha256:9b1f...` is the hash of the content and cannot.

```yaml
name: release
on:
  push:
    branches: [main]
permissions:
  contents: read
  packages: write
  id-token: write
jobs:
  build-and-sign:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - uses: docker/login-action@v3
        with:
          registry: ghcr.io
          username: ${{ github.actor }}
          password: ${{ secrets.GITHUB_TOKEN }}
      - id: build
        uses: docker/build-push-action@v6
        with:
          push: true
          tags: ghcr.io/parcelpath/tracking-api:${{ github.sha }}
      - uses: sigstore/cosign-installer@v3
      - run: cosign sign --yes "ghcr.io/parcelpath/tracking-api@${DIGEST}"
        env:
          DIGEST: ${{ steps.build.outputs.digest }}
```

*`.github/workflows/release.yml`. `id-token: write` lets the job request the OIDC token that keyless signing needs. No secret key is stored anywhere.*

Anyone can then verify the image and, more importantly, check that the right workflow signed it:

```bash
cosign verify ghcr.io/parcelpath/tracking-api@sha256:9b1f4c2e7d8a6b3f0e5c1d9a8b7f6e2c4d3a1b0f9e8d7c6b5a4f3e2d1c0b9a8f \
  --certificate-identity=https://github.com/parcelpath/tracking-api/.github/workflows/release.yml@refs/heads/main \
  --certificate-oidc-issuer=https://token.actions.githubusercontent.com
```

```plaintext
Verification for ghcr.io/parcelpath/tracking-api@sha256:9b1f4c2e7d8a6b3f0e5c1d9a8b7f6e2c4d3a1b0f9e8d7c6b5a4f3e2d1c0b9a8f --
The following checks were performed on each of these signatures:
  - The cosign claims were validated
  - Existence of the claims in the transparency log was verified offline
  - The code-signing certificate was verified using trusted certificate authority certificates

[{"critical":{"identity":{"docker-reference":"ghcr.io/parcelpath/tracking-api"},"image":{"docker-manifest-digest":"sha256:9b1f4c2e..."},"type":"cosign container image signature"},"optional":{...}}]
```

A check you run by hand is not a control. The real protection is a Kubernetes admission policy that refuses any pod whose image is not signed by your workflow. This Kyverno policy does that.

```yaml
apiVersion: kyverno.io/v1
kind: ClusterPolicy
metadata:
  name: verify-parcelpath-images
spec:
  webhookTimeoutSeconds: 30
  rules:
    - name: require-signed-images
      match:
        any:
          - resources:
              kinds:
                - Pod
      verifyImages:
        - imageReferences:
            - "ghcr.io/parcelpath/*"
          failureAction: Enforce
          mutateDigest: true
          attestors:
            - entries:
                - keyless:
                    subject: "https://github.com/parcelpath/*/.github/workflows/release.yml@refs/heads/main"
                    issuer: "https://token.actions.githubusercontent.com"
                    rekor:
                      url: https://rekor.sigstore.dev
```

*`failureAction: Enforce` blocks unsigned pods. `mutateDigest` rewrites tags to the verified digest, so a moved tag cannot swap the image later.*

---

## 7. Trisha's Fix, Done Properly

1. **Rotate:** revoked the leaked registry token and removed the debug line that printed it.
2. **Sign in CI:** added keyless cosign signing to the release workflow for all 60 services.
3. **Pin by digest:** changed Helm values so deployments reference digests instead of tags.
4. **Audit first:** installed Kyverno with the policy in `Audit` mode for a week to find unsigned images.
5. **Fix stragglers:** rebuilt three old images that had never gone through the new pipeline.
6. **Enforce:** switched the policy to `Enforce` and tested with a hand built unsigned image, which was rejected.

Two months later a penetration tester pushed a test image to the registry under a real service tag. The new node tried to start it, Kyverno found no valid signature from the release workflow, and the pod never ran. The answer to the war room question was now a single `cosign verify` per image.

> 💡 **What changed**
> 
> The registry was never fully trusted again, and it did not need to be. Trust moved from "the image has the right name" to "the image carries a signature from our main branch workflow", which a stolen token cannot fake.

---

## 8. Common Myths

**✅ Pros**

- Reality: signing proves origin and integrity; you still need scanning to judge safety.
- Reality: a private registry stops outsiders, but not leaked tokens or insiders.
- Reality: signatures without verification at deploy time protect nothing.
- Reality: keyless signing removes long lived keys, so small teams can sign for free.

**❌ Cons**

- Myth: signed code is safe code.
- Myth: our registry is private, so images cannot be swapped.
- Myth: once CI signs images, we are protected.
- Myth: code signing needs expensive certificates and an HSM.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Signing tags instead of digests | The tag moves and the signature no longer matches what runs | Sign and deploy by sha256 digest |
| Private key in a CI secret | One leaked secret lets attackers sign malware | Use keyless signing or a KMS key |
| Verifying only that a signature exists | Any signer, even an attacker, passes | Check identity and issuer, or a specific key |
| Policy left in Audit forever | Unsigned images keep running | Set a date to switch to Enforce |
| Signing on a developer laptop | Signatures prove nothing about the build | Sign only inside the release pipeline |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does code signing prove? | Authenticity and integrity, not that the code is safe |
| How does a signature work? | Hash, sign with private key, verify with public key |
| What is keyless signing? | OIDC identity, Fulcio short lived certificate, Rekor log |
| Why sign by digest? | Tags are mutable, digests are content hashes |
| Where do you verify? | Admission control in Kubernetes, plus during promotion |

#### A weak answer and a strong one

> Code signing means we sign our code with a certificate so people know it is safe.

> Signing proves who built an artifact and that it has not changed, but not that it is safe. In CI we sign images by digest with cosign keyless signing, so the certificate names our release workflow on main and the event is logged in Rekor. Kyverno then rejects any pod whose image is not signed by that identity. After a leaked registry token at my last company, that policy is what stopped a swapped image from running.

The strong answer corrects the "safe" mistake, names the identity being checked and shows where verification is enforced.

---

## 11. Try This Today

About 15 minutes, free, on any Linux, Mac or WSL machine with OpenSSL.

- **Prepare:** run `echo build > app.tar.gz` and the four OpenSSL commands from section 2.
- **Tamper:** run `echo x >> app.tar.gz` and verify again. Note the failure and the exit code with `echo $?`.
- **Sign commits:** set up SSH commit signing on a personal repository and look for the Verified badge on GitHub.
- **Go further:** install cosign and run `cosign verify` on a public image signed with Sigstore, such as one of the Kubernetes release images, using the identity from that project's documentation.

---

## 12. Key Takeaways

- Code signing proves authenticity and integrity, not safety.
- A signature is a hash signed with a private key and checked with the public key.
- Protect keys in KMS or HSMs, or avoid long lived keys with Sigstore keyless signing.
- Sign and deploy images by digest, and verify the signer identity, not just that a signature exists.
- Enforce verification at admission time, or the signatures are only decoration.
- Next up is **SAST**, which scans your source code for security bugs before it is ever built, signed or shipped.
