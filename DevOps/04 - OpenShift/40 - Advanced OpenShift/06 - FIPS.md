# FIPS

*OpenShift › Advanced OpenShift*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-fips

Yuvan led the platform team at a payments software company in Pune. Its settlement product ran as 70 microservices on OpenShift, and a large US credit union was about to sign a contract worth roughly 6 crore rupees a year. The security schedule asked for one thing in bold: all cryptography in the product must use FIPS 140-3 validated modules. Yuvan had eight weeks.

The team built a new cluster with FIPS turned on, moved every service, and was relieved when all 70 pods came up green. Two weeks later the customer's security reviewer ran an image scan and sent back a list of 14 images that were "not using FIPS validated crypto". Most were Go services built from a public Alpine image with `CGO_ENABLED=0`. They had never crashed, never logged an error, and were not compliant at all. Green pods had hidden the real problem, and the deadline was now six weeks away.

![Map of this topic. A black header node, FIPS, points to six parts in two rows. Top row: what FIPS means, validated crypto only. Two layers, nodes and workloads. FIPS ready builds for Go, Java and Python. Bottom row: install time switch, fips: true. Checking pods, flags and providers. Interview questions, what they really ask.](../images/openshift-fips/1796028526539-35874482.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What FIPS Means for an OpenShift Platform

> 💡 **In one line**
> 
> FIPS on OpenShift means the cluster is installed so that its nodes run the Red Hat cryptographic libraries in FIPS mode, allowing only approved algorithms through modules validated, or under validation, under the US FIPS 140 standard, and it is then your job to make sure each workload actually uses those libraries.

FIPS 140 is a NIST standard for cryptographic modules, and **FIPS 140-3** is the current version. A module such as OpenSSL is tested by an accredited lab and gets a certificate under the Cryptographic Module Validation Program. US federal agencies, FedRAMP services, defence suppliers and many US banks and credit unions write it into their contracts.

The phrase that trips teams up is *validated module*. FIPS does not mean "encrypted" and it does not mean "secure settings". It means the code doing the crypto is a specific, tested library, used only with approved algorithms like AES, SHA-2, RSA of 2048 bits or more and ECDSA on approved curves.

---

## 2. Two Layers: The Cluster and Your Workloads

A FIPS cluster boots every Red Hat Enterprise Linux CoreOS node with the `fips=1` kernel argument and the `FIPS` system crypto policy. The kernel then exposes `/proc/sys/crypto/fips_enabled` with the value `1`, and containers share that kernel, so they see the same flag.

What a container does with that flag depends entirely on what is inside the image.

![How the FIPS flag reaches workloads, top to bottom. A FIPS node, shown in black, whose kernel booted with fips=1, sets the host flag fips_enabled to 1. From the flag there are two paths. A RHEL based image uses the OpenSSL FIPS provider, highlighted in yellow, and is covered, allowing approved algorithms only. A static Go binary or Alpine image, shown in grey, uses its own crypto and ignores the flag, which leads to a silent gap where it runs fine but is not compliant.](../images/openshift-fips/1796028527209-851097831.png)

*The node gives every container the same flag. Only images that use the RHEL crypto libraries act on it.*

| Image type | Crypto library | On a FIPS node |
|---|---|---|
| UBI 9 with OpenSSL 3 | RHEL OpenSSL FIPS provider | Approved only, MD5 refused |
| Go built with Red Hat go-toolset, CGO on | Calls RHEL OpenSSL | Follows FIPS mode |
| Go built upstream with CGO off | Go standard library crypto | Ignores the flag silently |
| Alpine based | musl and Alpine's OpenSSL | Not the validated module |
| Red Hat OpenJDK on UBI | Switches to a FIPS setup backed by NSS | Follows FIPS mode |

That table is the whole story of Yuvan's 14 images. Nothing broke, because nothing was even trying to be FIPS.

---

## 3. Turning FIPS On: An Install Time Switch

You enable FIPS when you install the cluster and cannot switch it on or off later. Run the FIPS build of the installer, `openshift-install-fips`, from a RHEL 9 host that is itself in FIPS mode, and set one line in the install config.

```yaml
apiVersion: v1
baseDomain: payrails.example.com
metadata:
  name: us-prod
fips: true
controlPlane:
  name: master
  replicas: 3
compute:
  - name: worker
    replicas: 6
platform:
  aws:
    region: us-east-1
pullSecret: '<your pull secret>'
sshKey: 'ecdsa-sha2-nistp384 AAAAE2VjZHNh... yuvan@bastion'
```

*fips: true is the switch. The SSH key is ECDSA because ed25519 is not allowed on FIPS nodes.*

FIPS mode is supported on the x86_64, ppc64le and s390x architectures. After the install, the setting is visible as machine configs that the installer created for each pool:

```bash
oc get mc | grep fips
oc get mc 99-worker-fips -o jsonpath='{.spec.fips}{"\n"}'
```

On a FIPS enabled OpenShift 4.20 cluster the output looks like this; ages will differ.

```plaintext
99-master-fips                                                                    3.2.0             9d
99-worker-fips                                                                    3.2.0             9d
true
```

---

## 4. Checking a Running Pod

Node checks prove the platform. For workloads, check from inside the pod, because that is what the auditor cares about.

```bash
oc exec deploy/ledger -n settlement -- cat /proc/sys/crypto/fips_enabled
oc exec deploy/ledger -n settlement -- openssl list -providers
```

*The first command shows the flag the pod sees. The second shows which OpenSSL providers are active in a UBI 9 based image.*

For a UBI 9 image on a FIPS node the output looks like this; version numbers will differ.

```plaintext
1
Providers:
  base
    name: OpenSSL Base Provider
    version: 3.2.2
    status: active
  fips
    name: Red Hat Enterprise Linux 9 - OpenSSL FIPS Provider
    version: 3.2.2
    status: active
```

If `openssl` is missing or the image is distroless, the pod gives you no direct answer. That is a hint the image needs a closer look, not proof that it is fine.

> **Note**
> 
> A flag of 1 inside the pod only tells you the node is in FIPS mode. It says nothing about whether the program in that pod uses a validated library. Yuvan's 14 images all printed 1.

---

## 5. Building FIPS Ready Go Services

Go is the most common gap, because upstream Go ships its own crypto and many teams build static binaries with `CGO_ENABLED=0`. Red Hat's Go toolset, available as the UBI `go-toolset` image, can route crypto calls through the RHEL OpenSSL library instead. Two settings matter: `CGO_ENABLED=1` so OpenSSL can be loaded, and the `strictfipsruntime` experiment so the binary refuses to start if FIPS mode is not available.

```dockerfile
FROM registry.access.redhat.com/ubi9/go-toolset:1.24 AS build
WORKDIR /opt/app-root/src
COPY --chown=1001:0 . .
ENV CGO_ENABLED=1 GOEXPERIMENT=strictfipsruntime
RUN go build -tags strictfipsruntime -o /tmp/settle ./cmd/settle

FROM registry.access.redhat.com/ubi9/ubi-minimal:9.6
COPY --from=build /tmp/settle /usr/local/bin/settle
USER 1001
ENTRYPOINT ["/usr/local/bin/settle"]
```

*Build on go-toolset with CGO on and strict FIPS, then run on ubi-minimal, which carries the RHEL OpenSSL libraries.*

You can confirm how any Go binary was built with `go version -m`. For a binary from this Dockerfile the important lines look like this; the exact toolset version will differ.

```bash
go version -m ./settle | grep -E 'CGO_ENABLED|GOEXPERIMENT|tags'
```

```plaintext
	build	-tags=strictfipsruntime
	build	CGO_ENABLED=1
	build	GOEXPERIMENT=strictfipsruntime
```

To catch problems before an auditor does, Red Hat publishes an open source scanner called **check-payload**, which looks inside an image for binaries that do not use FIPS capable crypto. Yuvan added it to the pipeline so every image is scanned on every build.

![A FIPS ready build pipeline in two rows. First row: Go source for the settlement service, then the UBI go-toolset build with CGO on and strict FIPS, highlighted in yellow, then an image on the ubi-minimal runtime. Second row: scan the image with check-payload, highlighted in yellow, then deploy to a FIPS lab cluster where the smoke test passes, then production with evidence, shown in black.](../images/openshift-fips/1796028527864-473191221.png)

*Compliance is built into the image, then proved twice: by a scanner and by a real FIPS cluster.*

---

## 6. Java, Python and Node.js on FIPS Nodes

| Runtime | What happens on a FIPS node | What to do |
|---|---|---|
| Red Hat OpenJDK on UBI | Detects system FIPS mode and uses a FIPS setup backed by NSS | Keep the Red Hat build; rebuild old JKS keystores |
| Python on UBI | hashlib.md5() raises an error for security use | Use SHA-256, or usedforsecurity=False for checksums |
| Node.js on UBI | Uses the system OpenSSL | Check crypto.getFips() returns 1 in a test |
| Any runtime on Alpine | Not the validated module | Move the image to UBI |

The rule is the same in every language. Use a runtime whose crypto goes through the RHEL libraries, and only call approved algorithms.

---

## 7. A FIPS Smoke Test for CI

Yuvan's team ran this script as a Job on the FIPS lab cluster after every deploy. It proves three things at once: the node is in FIPS mode, MD5 is refused, and SHA-256 still works.

```bash
#!/usr/bin/env bash
set -euo pipefail
if [ "$(cat /proc/sys/crypto/fips_enabled)" != "1" ]; then
  echo "FAIL: this node is not in FIPS mode"
  exit 1
fi
if echo test | openssl md5 >/dev/null 2>&1; then
  echo "FAIL: MD5 still works, OpenSSL is not in FIPS mode"
  exit 1
fi
echo test | openssl sha256 >/dev/null
echo "PASS: FIPS mode on, MD5 refused, SHA-256 works"
```

*fips-smoke.sh, run inside a UBI 9 based Job. Exit code 1 fails the pipeline.*

```plaintext
PASS: FIPS mode on, MD5 refused, SHA-256 works
```

On a normal non FIPS cluster the same Job prints `FAIL: this node is not in FIPS mode`, which catches the classic mistake of testing on the wrong cluster.

---

## 8. Yuvan's Six Weeks, Done Properly

1. **Scan everything:** check-payload over all 70 images confirmed the 14 flagged ones and found no others.
2. **Rebuild Go services:** 11 moved to go-toolset with CGO on and strictfipsruntime, running on ubi-minimal.
3. **Move the rest:** 3 Alpine based Python and Node.js images moved to UBI 9 bases.
4. **Fix code:** two services used MD5 for request signatures and switched to HMAC SHA-256.
5. **Gate CI:** scan on every build, then the smoke test Job on the FIPS lab cluster before promotion.
6. **Hand over evidence:** install config, machine configs, provider output per image, and the module certificate list.

The reviewer reran the scan four weeks later and the list came back empty. The contract was signed with a week to spare.

> 💡 **What changed**
> 
> Yuvan stopped treating a FIPS cluster as a FIPS product. The cluster only sets the rules; every image has to choose to follow them. Once the build pipeline produced FIPS ready images and proved it on each build, the audit became a formality.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: the node flag only matters to images that use the RHEL crypto libraries.
- Reality: FIPS is set at install time; changing it means a new cluster.
- Reality: a pod that never errors may still use non validated crypto.
- Reality: FIPS limits algorithms; encryption still has to be configured separately.

**❌ Cons**

- Myth: every container on a FIPS cluster is automatically FIPS compliant.
- Myth: you can flip FIPS on later with a MachineConfig.
- Myth: if nothing crashes, the apps must be compliant.
- Myth: FIPS mode encrypts all data in the cluster.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Building Go with CGO_ENABLED=0 | Go's own crypto, flag ignored | Use go-toolset with CGO on and strictfipsruntime |
| Keeping Alpine base images | Crypto is not the validated module | Rebase on UBI images |
| Trusting fips_enabled in the pod | Proves the node, not the app | Scan images and test algorithms |
| Testing only on a normal cluster | MD5 failures appear in production | Run CI against a FIPS lab cluster |
| Using an ed25519 SSH key at install | Key rejected on FIPS nodes | Use ECDSA or RSA keys |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you enable FIPS on OpenShift? | fips: true, FIPS installer on a FIPS RHEL host, install time only |
| Is every pod on a FIPS node compliant? | No, only images using RHEL validated libraries; static Go and Alpine are gaps |
| How do you build a FIPS ready Go service? | go-toolset, CGO_ENABLED=1, strictfipsruntime, UBI runtime |
| How do you prove compliance to an auditor? | Machine configs, pod checks, image scans, certificate list |
| Why might an app crash after moving to FIPS? | MD5, SHA-1 signatures, old ciphers, old keystores |

#### A weak answer and a strong one

> We enabled FIPS on the cluster, so all our services are FIPS compliant.

> The cluster was installed with fips: true from a FIPS RHEL host, so every node runs the RHEL crypto modules in FIPS mode. That alone does not cover workloads, so we rebuilt our Go services on go-toolset with CGO on and strictfipsruntime, moved Alpine images to UBI, scanned every image with check-payload in CI and ran a smoke test on a FIPS lab cluster. The scan list went from 14 flagged images to zero before the customer review.

The weak answer is the exact misunderstanding that cost Yuvan two weeks. The strong one separates the platform from the workloads and shows how each was proved.

---

## 11. Try This Today

You can see FIPS behaviour for free with a Red Hat Developer subscription, no cluster needed.

- **Make a lab VM:** install RHEL 9 in a VM. Choose FIPS at install time, or on an existing lab VM run `sudo fips-mode-setup --enable` and reboot. Real systems should be installed in FIPS mode from the start.
- **Check the host:** `cat /proc/sys/crypto/fips_enabled` and `update-crypto-policies --show` should print 1 and FIPS.
- **Test a container:** `podman run --rm -it registry.access.redhat.com/ubi9/ubi bash`, then try `openssl md5` and `openssl sha256` on a file.
- **Compare:** run the same test in an Alpine image and note that MD5 works there.
- **Stretch:** build a tiny Go program with the go-toolset image, CGO on and strictfipsruntime, and read its `go version -m` output.

---

## 12. Key Takeaways

- FIPS on OpenShift means nodes use validated RHEL crypto modules with only approved algorithms.
- It is chosen at install time with fips: true and cannot be switched later.
- The node flag reaches every pod, but only images using the RHEL libraries act on it.
- Static Go and Alpine images run fine and still fail an audit, so scan images and test on a FIPS lab cluster.
- Evidence comes from machine configs, pod provider checks, image scans and module certificates.
- Next up is **Compliance**, which zooms out from FIPS to how a regulated OpenShift platform meets frameworks like PCI DSS and proves it continuously.
