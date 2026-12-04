# Supply Chain Security

*AI Engineer › Security › Infrastructure Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/security/supply-chain-security

Container Security covered in the previous lesson protected the running environment. This last lesson of Module 7 covers Supply Chain Security. It asks one question at every step between a developer's commit and a running service. Is this exactly the code and the package and the model we meant to ship and nothing else?

![Every step code travels through from a developer's commit to real production traffic supply chain security protecting that entire path from compromise at any single step genuine confidence that what actually runs in production matches what was really intended](../images/supply-chain-security/1785997235076-929860171.png)

*This is exactly what supply chain security provides: protecting every single step code travels through ensuring what reaches production genuinely matches what was intended.*

---

## 1. Introduction

### 1.1 What is it?

Supply Chain Security protects every input and every step that turns source code into a running system. That includes third-party packages and model files downloaded from hubs. It also includes the CI pipeline and its plugins and the build machines and the registry and the deploy step. The main tools are pinned hashes and signed artifacts and provenance records that say who built what from which commit.

### 1.2 Why does it exist?

Dependency Security finds known bugs in genuine packages. It cannot spot a package that is malicious on purpose. Attackers learned that it is easier to poison something many companies install than to break into each company. They publish lookalike packages and steal maintainer accounts and slip code into build systems. Supply Chain Security exists to catch that kind of tampering.

### 1.3 Why should you learn it?

AI engineers pull in more outside artifacts than most developers. Python packages come from PyPI and model weights and datasets come from Hugging Face. Agents may install tools at run time. A poisoned model file in pickle format can run code the moment you load it. Knowing how to pin hashes and verify signatures and prefer safe formats such as safetensors is now part of the job.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of buying medicine at a chemist. The strip has a batch number and a seal and the box has a barcode that the pharmacist can check with the manufacturer. If the seal is broken or the barcode does not match you do not take the tablet even if it looks the same.
> 
> A hash is the seal. A signature is the manufacturer's barcode check. Provenance is the batch record that says which factory made it on which day.

### 2.2 Business problem

> 💡 **Business problem**
> 
> In 2020 attackers broke into the build system of SolarWinds and added a backdoor called SUNBURST to updates of its Orion monitoring software. The updates were signed by SolarWinds and looked legitimate. About 18,000 customers installed the poisoned update. Every downstream check passed because the tampering happened inside the trusted build. This is why modern supply chain security also protects and records the build itself.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Every earlier defence trusts its input. A scanner trusts that the package is the one the maintainer published. A container trusts the image it was given. Supply Chain Security is needed to make that trust explicit and checkable at each hand-off so tampering at any earlier step gets caught before deploy.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Supply chain | Every input and step from source code to running service including packages models CI and registries |
| Hash or digest | A fixed length fingerprint such as SHA-256. Any change to the file changes the hash |
| Signature | Proof made with a private key that a specific party produced or approved an artifact |
| Provenance | A signed record of how an artifact was built: source commit builder and inputs |
| SBOM | Software Bill of Materials. A list of every component inside an artifact |
| Typosquatting | Publishing a malicious package with a name close to a popular one |
| Dependency confusion | Tricking an installer into fetching a public package instead of your private one with the same name |
| SLSA | Supply chain Levels for Software Artifacts. A framework of levels for build integrity |

### 3.2 Fundamental principles

Three principles run through this topic. Pin inputs by hash or commit so they cannot change underneath you. Sign outputs and record provenance so the next step can check where they came from. Verify at every hand-off and especially just before deploy because that is the last chance to stop a tampered artifact.

![Container Security covered in the previous lesson protecting the running environment itself compared with Supply Chain Security protecting every step code takes to reach that running environment](../images/supply-chain-security/1785997237049-524581250.png)

*This comparison shows exactly how supply chain security completes the picture covering the entire path leading up to container security's protected environment.*

### 3.3 Important components

- **Source.** Protected branches required reviews and signed commits.
- **Inputs.** Lock files with hashes for packages and pinned commit SHAs for models and CI actions.
- **Build.** An isolated CI build that produces provenance and an SBOM.
- **Artifacts.** Images and wheels signed with tools such as Sigstore cosign.
- **Deploy gate.** An admission check that verifies signature provenance and digest before anything runs.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A developer merges reviewed code to a protected branch.
> - CI installs dependencies only from a hash pinned lock file and downloads models by fixed commit.
> - CI builds the artifact and computes its digest and writes a signed provenance statement with the source commit and builder.
> - The artifact and its signature and SBOM are pushed to the registry.
> - Before deploy a policy check verifies the signature and the trusted builder and the digest. Any mismatch blocks the release.

### 4.2 Internal processing

A hash proves that bytes did not change but it does not say who made them. A signature adds that. Only the holder of the private key can produce a valid signature and anyone with the public key can check it. Provenance ties the two together. It is a small signed document that says this digest came from this commit built by this pipeline. A verifier checks the signature first then checks that the builder is trusted then recomputes the digest of the file it is about to run.

![Code moves through many steps source build package and deploy supply chain security verifying integrity and authenticity at every single step checking if any single step in that long path could get compromised or tampered what reaches production genuinely matching what was actually intended if no a compromised step corrupting everything built and deployed afterward if yes](../images/supply-chain-security/1785997238687-665443511.png)

*This flow is exactly the practical process behind verifying integrity across every single step code travels through.*

### 4.3 Data flow

Data moves from the repository into CI along with packages and model files fetched by pinned hash or commit. CI outputs three things. The artifact itself plus an SBOM plus a signed provenance statement. The registry stores all three together. The deploy gate pulls them and verifies them and only then lets the orchestrator start the workload.

![Why supply chain security matters as this course's final closing discipline including a single compromised step anywhere in the chain undermining every defense covered earlier tying together Dependency Security and Container Security both covered earlier into one complete end-to-end view and completing this entire security category from authentication through the full deployment path](../images/supply-chain-security/1785997240469-278616001.png)

*Recognizing these benefits together is exactly why supply chain security fittingly closes this entire category as its complete end-to-end view.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a mature setup source lives in a repository with branch protection. CI runs on ephemeral runners with pinned third-party actions and short lived credentials through OIDC instead of long lived tokens. The build publishes signed images with provenance and an SBOM. Kubernetes admission rules such as a Kyverno or Sigstore policy controller refuse any image whose signature or builder identity does not match policy.

![Code starting at a developer's commit and moving through build package every step getting verified for integrity authenticity and freedom from tampering verified trustworthy code continuing through the pipeline toward real production a compromise anywhere along the way getting caught before it ever reaches real users](../images/supply-chain-security/1785997242013-981240760.png)

*This end-to-end view is exactly how supply chain security verifies integrity across the entire code delivery pipeline.*

### 5.2 Component interaction

- Dependency Security earlier in this module catches known bugs in genuine packages. Supply Chain Security catches fake or tampered ones.
- Container Security in the previous lesson hardens the runtime. Signed images make sure the hardened runtime runs the right image.
- Security Monitoring opens Module 8 next and watches for signs that something got through anyway.

### 5.3 Scalability considerations

Signing and verification are fast so they scale to every build. The harder part is coverage. Large organisations roll out signing per service and use admission policies in audit mode first. They switch to enforce mode once every team publishes signatures so that nothing legitimate gets blocked.

### 5.4 Where it fits in production

Supply chain controls sit at the edges of each stage. At install time hash checking stops swapped packages. At build time isolated runners and provenance protect the build. At publish time signing marks the output. At deploy time verification decides what is allowed to run.

---

## 6. Examples

### 6.1 Beginner example

Start with inputs. The first block generates a requirements file where every package carries its SHA-256 hash and then installs in hash checking mode. pip refuses any file whose hash differs. The Python block loads a Hugging Face model pinned to an exact commit and forces the safetensors format so no pickle file is loaded. Copy the full commit SHA from the model's history page on the Hub.

```bash
uv pip compile requirements.in --generate-hashes -o requirements.txt

pip install --require-hashes -r requirements.txt
```

```python
from transformers import AutoModel, AutoTokenizer

MODEL_ID = "sentence-transformers/all-MiniLM-L6-v2"
REVISION = "PUT_THE_FULL_COMMIT_SHA_FROM_THE_MODEL_HISTORY_PAGE_HERE"

tokenizer = AutoTokenizer.from_pretrained(MODEL_ID, revision=REVISION)
model = AutoModel.from_pretrained(MODEL_ID, revision=REVISION, use_safetensors=True)
```

### 6.2 Intermediate example

Next sign and describe your outputs. syft creates an SBOM for an image. cosign signs the image by digest using keyless signing through the CI identity and records the signature in the public Sigstore transparency log. The verify command at deploy time checks both the signature and the exact workflow identity that produced it.

```bash
syft registry.example.com/rag-api@sha256:DIGEST -o spdx-json > sbom.spdx.json

cosign sign registry.example.com/rag-api@sha256:DIGEST

cosign verify registry.example.com/rag-api@sha256:DIGEST \
  --certificate-identity=https://github.com/acme/rag-api/.github/workflows/release.yml@refs/heads/main \
  --certificate-oidc-issuer=https://token.actions.githubusercontent.com
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Between 25 and 30 December 2022 anyone who installed PyTorch nightly builds with pip on Linux could get a malicious package called torchtriton. PyTorch hosted torchtriton on its own nightly index but an attacker uploaded a package with the same name to PyPI and pip preferred it. The fake package collected system data and uploaded it. The PyTorch team renamed the dependency and published guidance. It is a textbook case of dependency confusion and a reason to use a single trusted index with hash pinning.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below shows the core of a deploy gate. CI hashes the artifact and signs a provenance statement with an Ed25519 key. The gate verifies the signature and checks the builder against a trusted list and recomputes the hash. It runs four cases: a genuine build and a tampered artifact and a statement signed with the wrong key and a statement that claims an untrusted builder.

```python
import hashlib
import json

from cryptography.exceptions import InvalidSignature
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey

TRUSTED_BUILDERS = {"ci.example.com/release-pipeline"}


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def build_and_sign(artifact, commit, builder, key):
    statement = {"artifact_sha256": sha256(artifact), "source_commit": commit, "builder": builder}
    payload = json.dumps(statement, sort_keys=True).encode()
    return payload, key.sign(payload)


def verify_before_deploy(artifact, payload, signature, public_key):
    try:
        public_key.verify(signature, payload)
    except InvalidSignature:
        return "REJECT: provenance signature is invalid"
    statement = json.loads(payload)
    if statement["builder"] not in TRUSTED_BUILDERS:
        return f"REJECT: unknown builder {statement['builder']}"
    if statement["artifact_sha256"] != sha256(artifact):
        return "REJECT: artifact does not match the signed digest"
    return f"DEPLOY: built from commit {statement['source_commit']}"


if __name__ == "__main__":
    ci_key = Ed25519PrivateKey.generate()
    attacker_key = Ed25519PrivateKey.generate()
    public_key = ci_key.public_key()
    artifact = b"rag-api wheel built by CI"

    payload, sig = build_and_sign(artifact, "a1b2c3d", "ci.example.com/release-pipeline", ci_key)
    print("1 genuine build:    ", verify_before_deploy(artifact, payload, sig, public_key))
    print("2 tampered artifact:", verify_before_deploy(b"rag-api wheel plus backdoor", payload, sig, public_key))

    fake_payload, fake_sig = build_and_sign(b"evil", "ffffff0", "ci.example.com/release-pipeline", attacker_key)
    print("3 attacker key:     ", verify_before_deploy(b"evil", fake_payload, fake_sig, public_key))

    laptop_payload, laptop_sig = build_and_sign(artifact, "a1b2c3d", "dev-laptop", ci_key)
    print("4 untrusted builder:", verify_before_deploy(artifact, laptop_payload, laptop_sig, public_key))
```

Running the file prints this output.

```text
1 genuine build:     DEPLOY: built from commit a1b2c3d
2 tampered artifact: REJECT: artifact does not match the signed digest
3 attacker key:      REJECT: provenance signature is invalid
4 untrusted builder: REJECT: unknown builder dev-laptop
```

### 7.2 Code explanation

- sha256 computes the digest. A one byte change gives a completely different value so case 2 is rejected.
- build_and_sign creates a provenance statement and signs it with the CI private key. Real systems use the in-toto and SLSA formats for the same idea.
- verify_before_deploy checks in a safe order. Signature first so an attacker cannot feed in a fake statement. Then the builder. Then the digest of the bytes about to run.
- Case 3 fails because the attacker does not hold the CI key. Case 4 has a valid signature but the statement says it was built on a laptop so policy rejects it.
- In production keyless signing through Sigstore removes the need to store a long lived private key at all.

### 7.3 Best coding practices

- Pin third-party CI actions to a full commit SHA instead of a moving tag.
- Install with hash checking and from one trusted package index to avoid dependency confusion.
- Load models by fixed commit and prefer safetensors over pickle based formats.
- Verify signatures at deploy time and not only in CI.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- **Sigstore cosign** signs and verifies container images and other blobs with keys or keyless OIDC identities.
- **syft** and **CycloneDX** tools generate SBOMs. **Grype** and **Trivy** can scan an SBOM for vulnerabilities.
- **pip --require-hashes** and **uv** lock files enforce exact package hashes.
- **safetensors** stores model weights without executable pickle code. **picklescan** and Hugging Face's own scanners flag risky pickle files.

### 8.2 Frameworks

SLSA from the OpenSSF defines build levels that describe how trustworthy a build is. in-toto defines the attestation format that many tools use for provenance. OpenSSF Scorecard rates open source projects on practices such as branch protection and pinned dependencies. CycloneDX and SPDX are the two common SBOM formats.

### 8.3 Tools

GitHub artifact attestations let a workflow publish signed SLSA provenance that anyone can verify with gh attestation verify. PyPI Trusted Publishing lets a CI workflow upload packages without a stored API token and PyPI now accepts attestations for uploaded files. npm can publish packages with provenance. Kubernetes admission tools such as Kyverno and the Sigstore policy controller enforce signature checks on images.

### 8.4 When to use each

Use hash pinned installs and pinned model commits for every project from day one because they cost almost nothing. Add image signing and SBOMs when you publish images that others deploy. Add admission control that enforces signatures once all your services publish them. Use Scorecard to judge an open source package before you adopt it.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches tampered packages images and models even when no CVE exists.
- Gives a clear answer to what exactly is running and where it came from during an incident.
- Stops dependency confusion and typosquatting at install time.
- Removes long lived publish tokens that attackers love to steal.

### 9.2 Drawbacks

- Adds setup work across CI registries and clusters.
- Signatures prove who built something but not that the code is safe. SolarWinds updates were signed.
- Hash pinning makes upgrades a little slower because hashes must be regenerated.
- A determined attacker inside the trusted build system can still sign bad code. Build isolation and reviews remain necessary.

### 9.3 Trade-offs

The trade-off is friction against assurance. Each extra check adds a step that can fail a release. Teams usually start with the cheap high value controls such as hash pinning and pinned actions and pinned models. They add signing and enforced admission policies as the system and the team grow.

### 9.4 Common mistakes

- Pinning third-party GitHub Actions to a tag such as v4 which the owner can move to new code.
- Mixing a private index with PyPI so the installer can pick a public package with your internal name.
- Loading pickle based model files from unknown authors with torch.load or pickle.
- Signing images in CI but never verifying the signature at deploy time.
- Keeping long lived registry and PyPI tokens in CI secrets.

---

## 10. Best Practices

### 10.1 Industry standards

Industry guidance now converges on SLSA build levels plus signed artifacts plus SBOMs. US federal guidance since Executive Order 14028 asks software suppliers for SBOMs and the EU Cyber Resilience Act also pushes manufacturers toward SBOMs. In open source Sigstore signing and PyPI Trusted Publishing are becoming the default for well run projects.

### 10.2 Optimization techniques

Start with what attackers target most. Pin CI actions by SHA. Lock and hash every Python dependency. Pin model revisions and require safetensors. Then add signing and admission control. Review new dependencies with OpenSSF Scorecard and prefer packages with many maintainers and active security practices.

### 10.3 Performance recommendations

Verification adds only milliseconds per artifact. Cache public keys and transparency log checks where your tooling allows. Generate SBOMs once at build time instead of rebuilding them at deploy.

---

## 11. Real Company Usage

### 11.1 SolarWinds SUNBURST

In 2020 attackers inserted a backdoor into the SolarWinds Orion build process. Signed updates reached about 18,000 customers. The incident pushed the industry toward build integrity frameworks such as SLSA.

### 11.2 The xz utils backdoor

In March 2024 Andres Freund found a backdoor in xz utils versions 5.6.0 and 5.6.1 tracked as CVE-2024-3094. A contributor had spent about two years gaining maintainer trust before adding it. It was caught before reaching most stable Linux releases.

### 11.3 PyTorch torchtriton

In December 2022 a malicious torchtriton package on PyPI was installed by users of PyTorch nightly builds through dependency confusion. PyTorch renamed the package and told users to uninstall it.

### 11.4 Ultralytics on PyPI

In December 2024 several releases of the popular ultralytics YOLO package on PyPI starting with 8.3.41 and 8.3.42 contained a cryptocurrency miner. The first malicious code entered through a weakness in the project's GitHub Actions release workflow. The bad versions were removed and fixed releases followed.

### 11.5 Sigstore and PyPI

Sigstore is an OpenSSF project that offers free keyless signing with a public transparency log. Kubernetes signs its releases with it. PyPI supports Trusted Publishing and accepts digital attestations for uploaded files built on Sigstore.

### 11.6 Google and SLSA

SLSA grew out of Google's internal build integrity practices and is now maintained under the OpenSSF. GitHub artifact attestations produce SLSA provenance for builds run on GitHub Actions.

### 11.7 Production architecture

A typical production architecture uses protected branches and hash pinned dependencies with pinned models and actions. Builds run on ephemeral runners and produce signed images plus provenance plus an SBOM. A private registry stores them and an admission controller verifies the signature and builder identity before any workload starts.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Add supply chain checks to a small Python service that loads a Hugging Face model.

### 12.2 Step-by-step implementation

1. Generate a hash pinned requirements file and install it with --require-hashes in CI.
2. Pin the model to a commit SHA and set use_safetensors=True.
3. Pin every GitHub Action in your workflow to a full commit SHA.
4. Extend the deploy gate in section 7 so it also checks the source commit against a list of commits on your main branch.
5. Sign your image with cosign and verify it in a separate deploy job.

### 12.3 Production-ready approach

A production-ready approach pins every input and signs every output with keyless signing. It records provenance and SBOMs and enforces verification at deploy. It also reviews new dependencies before adoption and keeps CI credentials short lived.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a workflow that verifies the signature of an image tag instead of its digest. Tags can be moved to point at new content after verification. Always sign and verify by digest and deploy that same digest.

### 13.2 Debugging techniques

When a check fails find which stage changed the bytes. Compare the digest in the provenance with the digest in the registry and with the one on the node. pip hash errors usually mean a new upload or a mirror serving a different file. Never fix them by turning hash checking off.

### 13.3 Monitoring

Monitor for failed signature checks and for new packages that appear in lock files and for maintainer changes on critical dependencies. Watch Hugging Face repositories you depend on for new commits even though you pin by SHA.

### 13.4 Logging

Keep build logs and provenance and SBOMs for every release. When the next xz style incident happens you can search every SBOM for the affected version in minutes.

### 13.5 Security

Treat CI as production. Limit who can change workflows. Use OIDC for cloud access instead of stored keys. Never run untrusted pull request code with access to release secrets.

### 13.6 Cost optimization

Most supply chain controls are free open source tools. Their main cost is engineering time to set up. That is small next to responding to a poisoned release that reached every customer.

---

## 14. Summary

### 14.1 Key takeaways

- Supply Chain Security checks that every input and output between commit and production is exactly what was intended.
- Hashes prove bytes did not change. Signatures prove who produced them. Provenance proves how they were built.
- AI projects must also pin model revisions and avoid untrusted pickle files.
- Verification must happen at deploy time and by digest.

### 14.2 Important points to remember

- Pin packages by hash and actions and models by commit SHA.
- Sign artifacts and record provenance and SBOMs.
- Use one trusted package index to avoid dependency confusion.
- This completes Module 7 Infrastructure Security. Module 8 Monitoring & Governance starts next with Security Monitoring.

### 14.3 Quick revision

Supply Chain Security protects the whole path from commit to production with pinned inputs signed outputs provenance records and a verification gate at deploy. It completes Module 7. The next lesson Security Monitoring starts Module 8 Monitoring & Governance.

