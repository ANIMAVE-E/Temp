# FIPS

*OpenShift › Security & Compliance Advanced*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-fips-2

Vihaan worked on the platform team of a SaaS company in Hyderabad that sold a document signing product. The company had just won its first US government health contract, worth about 4 crore rupees a year. Two pages into the security annexure was one line: "All cryptographic modules must be FIPS 140 validated." The product ran on a 12 node OpenShift cluster on AWS, and the go live date was five weeks away.

Vihaan's first plan was simple: find the setting that turns FIPS on and flip it over a weekend. By Saturday afternoon it was clear there was no such switch for a running cluster. To make things worse, a test on a FIPS enabled lab cluster showed 3 of the 60 services crashing at startup with errors about an unsupported digest. Vihaan now needed a new cluster, a migration plan, and fixes in code written by teams who had never heard of FIPS.

![Map of this topic. A black header node reads FIPS and points to six parts. What FIPS 140 is, validated crypto modules. Install time only, fips: true with no toggle later. How it reaches pods, through the host kernel flag. Checking a node, fips_enabled and the crypto policy. Apps that break, MD5 and old ciphers. Interview questions, what they really ask.](../images/openshift-fips-2/1796022686696-5762037.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What FIPS Actually Is

> 💡 **In one line**
> 
> FIPS 140 is a US government standard for cryptographic modules, and running OpenShift in FIPS mode means every node, and every RHEL based container on it, uses only crypto libraries that are validated, or submitted for validation, under that standard, with only approved algorithms allowed.

FIPS stands for **Federal Information Processing Standards**, published by NIST in the United States. The one that matters for infrastructure is **FIPS 140**, which covers cryptographic modules such as OpenSSL, the kernel crypto API and libgcrypt. A lab tests a module and NIST issues a certificate under the Cryptographic Module Validation Program, the CMVP.

The current version is **FIPS 140-3**. Older FIPS 140-2 certificates are being moved to the historical list in 2026, so new projects ask for 140-3. US federal agencies, FedRAMP cloud services, defence suppliers and many banks with US customers require it in their contracts.

| Term | What it means | Why you care |
|---|---|---|
| FIPS 140-3 | Current standard for crypto modules | What new contracts usually name |
| CMVP certificate | Proof a specific module version passed testing | Auditors ask for the certificate number |
| Modules in Process | Submitted to NIST, testing not finished | Common for new RHEL releases |
| Approved algorithm | AES, SHA-2, RSA 2048+, ECDSA and similar | Only these work in FIPS mode |
| FIPS mode | Library refuses anything not approved | This is what breaks old code |

---

## 2. How FIPS Works on OpenShift

OpenShift nodes run Red Hat Enterprise Linux CoreOS, RHCOS. In FIPS mode, the node kernel boots with the `fips=1` parameter, the system crypto policy is set to `FIPS`, and the RHEL cryptographic libraries switch into their FIPS mode. Red Hat also builds the OpenShift Go components so that their crypto goes through the RHEL OpenSSL module instead of Go's own code.

Your containers do not get a separate switch. OpenSSL inside a RHEL or UBI based image reads the kernel flag at `/proc/sys/crypto/fips_enabled`, which comes from the host. On a FIPS node it sees `1` and behaves in FIPS mode too.

![How FIPS reaches a pod, top to bottom. The RHCOS kernel booted with fips=1, shown in black. The node crypto policy set to FIPS. OpenSSL in a UBI container reads the host flag, highlighted in yellow. From there two outcomes: SHA-256 and AES-GCM are approved and work. MD5 and old ciphers, shown in grey, are rejected with an error.](../images/openshift-fips-2/1796022687360-551967712.png)

*The kernel flag on the node flows into every RHEL based container. Approved algorithms work and the rest fail loudly.*

> **Note**
> 
> Images based on Alpine, Debian or distroless with their own OpenSSL or Go crypto do not automatically become FIPS compliant just because the node is. The library inside the image must be a validated module that honours the flag.

---

## 3. FIPS Is an Install Time Decision

This was Vihaan's Saturday lesson. You enable FIPS when you install the cluster, and you cannot turn it on or off later. Changing it means building a new cluster and moving workloads.

```yaml
apiVersion: v1
baseDomain: docsign.example.com
metadata:
  name: gov-prod
fips: true
controlPlane:
  name: master
  replicas: 3
compute:
  - name: worker
    replicas: 9
platform:
  aws:
    region: us-east-1
pullSecret: '<your pull secret>'
sshKey: 'ecdsa-sha2-nistp384 AAAAE2VjZHNh... vihaan@bastion'
```

*The fips: true line is the whole switch. The pull secret is shortened here.*

Three rules from the Red Hat docs catch people out:

- **Install from a FIPS host:** run the installer on a RHEL 9 machine that is itself in FIPS mode, using the FIPS build of the installer.
- **Supported architectures:** FIPS mode is supported on x86_64, ppc64le and s390x. Plan for this before you pick ARM instance types.
- **No ed25519 SSH key:** create the node SSH key with RSA or ECDSA, because ed25519 is not an approved algorithm here.

```bash
ssh-keygen -t ecdsa -b 384 -N '' -f ~/.ssh/gov-prod
oc adm release extract -a ~/pull-secret.json --command=openshift-install-fips --to=./bin quay.io/openshift-release-dev/ocp-release:4.20.4-x86_64
./bin/openshift-install-fips create cluster --dir=./gov-prod
```

*Generate an ECDSA key, extract the FIPS installer from the release image, then create the cluster from the folder holding install-config.yaml. Use the release you are actually installing.*

![Installing a FIPS cluster in two rows. First row: a RHEL 9 host that is itself in FIPS mode runs the FIPS installer, openshift-install-fips, which reads install-config with fips: true, highlighted in yellow. Second row: every node boots with fips=1, highlighted in yellow, then you verify each node with oc debug checks, and the result is evidence for the auditor, shown in black.](../images/openshift-fips-2/1796022688067-766269717.png)

*FIPS starts on the machine that runs the installer and ends with proof from every node.*

---

## 4. Checking That a Node Really Is in FIPS Mode

An auditor will not accept "we set it in the YAML". Check the cluster config and every node.

```bash
oc get cm cluster-config-v1 -n kube-system -o jsonpath='{.data.install-config}' | grep fips
oc debug node/ip-10-0-1-23.ec2.internal -- chroot /host sh -c 'cat /proc/sys/crypto/fips_enabled; update-crypto-policies --show'
```

*The first command reads the saved install config. The second opens a debug pod on one node and checks the kernel flag and crypto policy.*

On a FIPS enabled OpenShift 4.20 cluster the output looks like this; node names will differ.

```plaintext
fips: true
Starting pod/ip-10-0-1-23ec2internal-debug-7xk2p ...
To use host binaries, run `chroot /host`
1
FIPS

Removing debug pod ...
```

```bash
for n in $(oc get nodes -o name); do
  printf '%s ' "$n"
  oc debug "$n" --quiet -- chroot /host cat /proc/sys/crypto/fips_enabled
done
```

*Loop over every node and print the flag. Every line must end in 1.*

---

## 5. What Breaks in Your Apps

In FIPS mode the libraries refuse non approved algorithms. Code that quietly used MD5 for a cache key or an ETag suddenly fails. This is what Vihaan saw in the lab, from a UBI 9 container on a FIPS node:

```bash
echo hello > /tmp/a.txt
openssl md5 /tmp/a.txt
openssl sha256 /tmp/a.txt
```

```plaintext
Error setting digest
40F7A1B2D27F0000:error:0308010C:digital envelope routines:inner_evp_generic_fetch:unsupported:crypto/evp/evp_fetch.c:341:Global default library context, Algorithm (MD5 : 100), Properties ()
SHA2-256(/tmp/a.txt)= 5891b5b522d5df086d0ff0b110fbd9d21bb4fc7163af34d08286a2e846f6be03
```

The fix depends on why MD5 was used. If it protects something, switch to SHA-256. If it is only a checksum or a cache key with no security role, Python lets you say so.

```python
import hashlib


def cache_key(path: str) -> str:
    return hashlib.md5(path.encode(), usedforsecurity=False).hexdigest()


def file_digest(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


print(cache_key("/docs/contract-42.pdf"))
print(file_digest(b"signed"))
```

*usedforsecurity=False marks MD5 as a non security use, which FIPS mode allows. Anything that signs or verifies documents uses SHA-256.*

| Common breakage | Typical cause | Fix |
|---|---|---|
| Unsupported digest errors | MD5 or SHA-1 used for signing or tokens | Move to SHA-256 or higher |
| TLS handshake failures | Client offers only old ciphers | Use TLS 1.2 or 1.3 with AES-GCM suites |
| Go service ignores FIPS | Static binary with Go's own crypto | Build with a FIPS capable toolchain on UBI |
| Java keystore errors | Old PKCS12 or JKS algorithms | Regenerate keystores with approved algorithms |
| SSH login to node fails | ed25519 key used | Use RSA or ECDSA keys |

---

## 6. Common Myths

**✅ Pros**

- Reality: FIPS is chosen at install time and changing it means a new cluster.
- Reality: FIPS mode limits algorithms; it does not encrypt anything new by itself.
- Reality: only images whose crypto libraries are validated and honour the flag are covered.
- Reality: validation is per module version, so auditors check certificate numbers.

**❌ Cons**

- Myth: you can enable FIPS on a running cluster with a MachineConfig.
- Myth: FIPS mode means all data is now encrypted.
- Myth: every container on a FIPS node is automatically FIPS compliant.
- Myth: any OpenSSL version counts as FIPS validated.

---

## 7. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Planning to switch FIPS on later | No supported toggle, forced rebuild | Decide on FIPS before the first install |
| Running the installer on a Mac | Install is not FIPS compliant | Use a RHEL 9 host in FIPS mode |
| Picking ARM worker nodes | FIPS mode not supported there | Use x86_64 for FIPS clusters |
| Testing apps only on a normal cluster | MD5 crashes appear on go live day | Keep a small FIPS lab cluster for CI tests |
| Using Alpine based images | Crypto library is not validated | Rebuild on UBI with RHEL crypto |

---

## 8. Vihaan's Five Weeks, Done Properly

1. **Build a FIPS lab:** a small FIPS cluster on OpenShift 4.20 from a RHEL 9 FIPS host, used by CI.
2. **Find the breakage:** deploy all 60 services there; 3 fail on MD5 and one on an old TLS client.
3. **Fix the code:** SHA-256 for signatures, `usedforsecurity=False` for cache keys, images moved to UBI 9.
4. **Install production:** a new 12 node cluster with `fips: true` and an ECDSA SSH key.
5. **Migrate:** move workloads with GitOps, then shift DNS service by service.
6. **Prove it:** the node loop output, install config and CMVP certificate numbers go into the evidence pack.

Go live happened four days early. The customer's security team asked for proof, Vihaan sent the node check output and the certificate list, and the review closed in one call.

> 💡 **What changed**
> 
> Vihaan stopped treating FIPS as a setting and started treating it as a platform decision. The cluster was built FIPS from day one, the apps were tested on FIPS before production, and the evidence came from real commands.

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is FIPS 140? | US standard for crypto modules, 140-3 current, CMVP certificates |
| How do you enable FIPS on OpenShift? | fips: true in install-config, FIPS RHEL host, install time only |
| How do you verify it? | fips_enabled is 1 and crypto policy is FIPS on every node |
| Why would an app fail in FIPS mode? | Non approved algorithms like MD5, old ciphers, ed25519 |
| Are containers covered? | Only if their crypto library is validated and honours the host flag |

#### A weak answer and a strong one

> FIPS is a security setting that encrypts the cluster. You turn it on in the settings.

> FIPS 140 is the NIST standard for crypto modules, and 140-3 is current. On OpenShift you set fips: true in install-config and install from a RHEL host in FIPS mode; it cannot be changed later. Nodes boot with fips=1 and RHEL based containers inherit the flag. I check fips_enabled on every node, and I test apps on a FIPS lab cluster because MD5 and old ciphers fail there.

---

## 10. Try This Today

You do not need a FIPS cluster to start practising. Everything below is free.

- **Read the flag:** on any Linux machine or WSL run `cat /proc/sys/crypto/fips_enabled`; it prints 0 on a normal system.
- **Test your code:** run `openssl md5` and `openssl sha256` on a file in a UBI 9 container and note which algorithms your own services use.
- **Scan your repo:** search your code for `md5`, `sha1` and `ed25519` and list each use as security or non security.
- **Write the plan:** draft an install-config with `fips: true` for a lab and note which host would run the installer.

---

## 11. Key Takeaways

- FIPS 140 is the NIST standard for crypto modules, and FIPS 140-3 is the current version.
- On OpenShift, FIPS is set with fips: true at install time from a RHEL host in FIPS mode, with no toggle later.
- Nodes boot with fips=1 and RHEL based containers inherit the flag from the host kernel.
- Check fips_enabled and the crypto policy on every node for real evidence.
- MD5, old ciphers and ed25519 keys fail, so test apps on a FIPS lab cluster first.
- Next up is **Security scanning**, which shows how to scan images and running workloads on OpenShift for known vulnerabilities.
