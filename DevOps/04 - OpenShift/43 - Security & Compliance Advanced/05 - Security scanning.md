# Security scanning

*OpenShift › Security & Compliance Advanced*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-security-scanning

Anika ran the platform team at a health insurance company in Gurugram. Their OpenShift cluster hosted 90 namespaces and about 1,400 container images, from claim processing to the customer app used by 30 lakh policy holders. Image scanning existed, on paper. One Jenkins job scanned images for two teams at build time, and nobody looked at the report after the build went green.

Then an external auditor ran a scanner against the registry. The claims export service, built three years earlier and never rebuilt, still carried `log4j-core 2.14.1`, the version hit by Log4Shell. It had been running in production the whole time. The auditor's report listed 212 critical findings across the cluster and gave the company 30 days to show a working scanning process. Anika had to answer three questions fast: what is running, what is vulnerable, and how do we stop the next bad image before it ships.

![Map of this topic. A black header node reads Security scanning and points to six parts. What a scanner does, matching packages to CVEs. Three scan points, build, registry and runtime. Trivy by hand, free and quick. Pipeline gate, roxctl in Tekton. Registry and runtime, Quay, RHACS and the Container Security Operator. Interview questions, what they really ask.](../images/openshift-security-scanning/1796022843331-79318204.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Security Scanning Actually Is

> 💡 **In one line**
> 
> Security scanning is the automatic check of container images, manifests and running workloads against a database of known vulnerabilities and risky settings, so you find problems like an old log4j library before an attacker does.

A container image is a stack of layers holding an operating system's packages plus your app and its libraries. Each of those has a version, and public databases record which versions have known flaws, each with a **CVE** ID such as CVE-2021-44228. A scanner lists everything inside the image and matches it against those databases.

On OpenShift you will meet three kinds of scanning:

- **Image scanning:** finds vulnerable packages inside images. This lesson focuses here.
- **Configuration scanning:** finds risky settings in manifests and the cluster, such as privileged pods or missing resource limits. The Compliance Operator from the PCI DSS lesson is one example.
- **Runtime scanning:** watches what is actually running, so a CVE published today shows up against images deployed last year.

---

## 2. How a Scanner Finds a Vulnerability

Every image scanner follows the same basic steps. Knowing them helps you understand why two scanners can report different numbers for the same image.

![How a scanner works, in two rows. First row: image layers are unpacked, the scanner builds a package list of RPMs, jars and Go modules,, then matches it against CVE data from Red Hat VEX, NVD and OSV, highlighted in yellow. Second row: findings with severity and fixed version, highlighted in yellow, go to a policy check asking whether the issue is fixable and Important or higher, which ends in pass or fail, gating the release, shown in black.](../images/openshift-security-scanning/1796022844867-308280709.png)

*A scanner is only as good as its package detection and its vulnerability data.*

Red Hat publishes its own security data, including VEX files that say whether a CVE actually affects a given RHEL package. That is why a scanner using Red Hat data may mark a CVE as not affected on a UBI image while a generic scanner flags it. Severity labels differ too: Red Hat uses Critical, Important, Moderate and Low, while NVD uses CVSS scores.

---

## 3. Scan at Three Points, Not One

Anika's old setup scanned once at build. The log4j image passed that scan in 2021 because Log4Shell was not public yet. A one time scan can never catch a CVE published after the build. Mature teams scan at three points.

![Scan points top to bottom. Build, where CI scans the new image. Registry, where Quay rescans stored images. Deploy, where admission control enforces policy, highlighted in yellow. Runtime, where RHACS watches running images, highlighted in yellow. The final step is fix and rebuild, shown in black: a new CVE leads to a new image.](../images/openshift-security-scanning/1796022844154-363495038.png)

*Build scans stop new problems. Registry and runtime scans catch old images that become vulnerable later.*

| Scan point | Tool on OpenShift | What it catches | What it misses |
|---|---|---|---|
| Build | roxctl or Trivy in Tekton | Known CVEs before the image ships | CVEs published after the build |
| Registry | Quay with Clair | New CVEs in images already stored | Images pulled from other registries |
| Deploy | RHACS admission controller | Bad images reaching the cluster | Images already running |
| Runtime | RHACS, Container Security Operator | What is really running now | Nothing before deploy |

---

## 4. Scanning an Image by Hand With Trivy

Trivy is a free open source scanner from Aqua Security. It needs no server, which makes it ideal for learning and for quick checks on a laptop.

```bash
trivy image --severity HIGH,CRITICAL --ignore-unfixed quay.io/acme-health/claims-export:2.3.0
```

*--severity shows only High and Critical. --ignore-unfixed hides CVEs that have no fix yet, so the list is only things you can act on today.*

This is the output from the claims export image, trimmed to fit. Your findings will differ.

```plaintext
app/claims-export.jar (jar)

Total: 3 (HIGH: 1, CRITICAL: 2)

Library                               Vulnerability   Severity  Status  Installed Version  Fixed Version
org.apache.logging.log4j:log4j-core   CVE-2021-44228  CRITICAL  fixed   2.14.1             2.15.0, 2.12.2
org.apache.commons:commons-text       CVE-2022-42889  CRITICAL  fixed   1.9                1.10.0
io.netty:netty-codec-http2            CVE-2023-44487  HIGH      fixed   4.1.94.Final       4.1.100.Final
```

Every line tells you the library, the CVE, how bad it is and which version fixes it. Trivy can also scan your YAML before it reaches the cluster:

```bash
trivy config --severity HIGH,CRITICAL ./k8s/
```

*Checks Kubernetes manifests, Dockerfiles and Terraform in the folder for risky settings such as privileged containers or running as root.*

---

## 5. Red Hat Advanced Cluster Security

For a real platform, Red Hat's answer is **Red Hat Advanced Cluster Security for Kubernetes**, RHACS, built from the open source StackRox project. A central service holds policies and results, and a secured cluster component on each cluster reports what is running. Its command line tool is `roxctl`.

```bash
export ROX_ENDPOINT=central-stackrox.apps.ops.acme-health.example:443
ROX_API_TOKEN="$(cat ~/.acs/ci-token)"
export ROX_API_TOKEN
roxctl image scan --image=quay.io/acme-health/claims-export:2.3.0 --output=table
roxctl image check --image=quay.io/acme-health/claims-export:2.3.0
roxctl deployment check --file=k8s/deployment.yaml
```

*image scan lists CVEs. image check tests the image against build time policies and exits with a non zero code if an enforced policy fails. deployment check does the same for a manifest.*

RHACS ships default policies such as *Fixable Severity at least Important*. Set that policy to enforce at build time and `roxctl image check` fails any image that has an Important or Critical CVE with a fix available. Set it to enforce at deploy time and the RHACS admission controller rejects such images when someone tries to create the deployment.

#### A pipeline gate in OpenShift Pipelines

```yaml
apiVersion: tekton.dev/v1
kind: Task
metadata:
  name: acs-image-gate
spec:
  params:
    - name: image
      type: string
  stepTemplate:
    env:
      - name: ROX_ENDPOINT
        value: central-stackrox.apps.ops.acme-health.example:443
      - name: ROX_API_TOKEN
        valueFrom:
          secretKeyRef:
            name: acs-ci-token
            key: token
  steps:
    - name: scan
      image: quay.io/stackrox-io/roxctl:4.8.0
      args:
        - image
        - scan
        - --image=$(params.image)
        - --output=table
    - name: policy-check
      image: quay.io/stackrox-io/roxctl:4.8.0
      args:
        - image
        - check
        - --image=$(params.image)
```

*The scan step prints the report for developers. The policy-check step fails the pipeline run if the image breaks an enforced policy. Match the roxctl version to your Central version.*

---

## 6. Registry and Runtime Scanning

If you store images in Quay, its built in **Clair** scanner indexes each image once and rematches it whenever new vulnerability data arrives. You do not need to push again to learn that last month's image is now vulnerable.

The free **Container Security Operator** from OperatorHub brings those Quay results into the cluster. It creates an `ImageManifestVuln` object for each vulnerable image that is running, and the console shows an Image Vulnerabilities card on the overview page.

```bash
oc get imagemanifestvuln -A --no-headers | awk '{print $1}' | sort | uniq -c | sort -rn | head -3
```

*Counts vulnerable running image manifests per namespace. The operator only covers images that come from a Quay registry.*

```plaintext
     14 claims
      9 customer-portal
      6 billing
```

> **Note**
> 
> RHACS runtime views go further than the operator: they show every image actually running, its CVEs, which deployments use it and whether the deployment is exposed outside the cluster. That last part is what turns a list of 212 findings into a short list of what to fix first.

---

## 7. Common Myths

**✅ Pros**

- Reality: an image that passed last year can be critical today, so rescan stored and running images.
- Reality: scanners differ in package detection and data sources, so counts vary between tools.
- Reality: start by blocking fixable Important and Critical issues; zero CVEs is rarely possible.
- Reality: a clean image scan says nothing about risky settings like privileged pods.

**❌ Cons**

- Myth: if the image passed its build scan, it is safe forever.
- Myth: two scanners should always report the same CVE count.
- Myth: the pipeline should fail on every CVE of any severity.
- Myth: image scanning covers all of container security.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Scanning only at build time | Old images become vulnerable silently | Add registry rescans and runtime views |
| Failing builds on every CVE | Teams disable the gate within a week | Enforce fixable Important and Critical first |
| Using the latest tag in scans | Scan result and running image differ | Scan and deploy by digest or fixed tags |
| Ignoring base images | Same OS CVE in 300 images | Rebuild on updated UBI images regularly |
| Reports nobody reads | Findings pile up for years | Send findings to the owning team as tickets |

---

## 9. Anika's 30 Days, Done Properly

1. **See what runs:** install RHACS and read the runtime view. 1,400 images, 212 critical findings, 41 of them fixable.
2. **Fix the worst first:** rebuild claims export with `log4j-core 2.24` and commons-text 1.10, both outside the vulnerable ranges.
3. **Fix the base:** move 300 images to a current UBI 9 base, which cleared most OS findings in one rebuild wave.
4. **Gate the pipeline:** add the acs-image-gate Task to every Tekton pipeline.
5. **Enforce at deploy:** turn on deploy time enforcement for *Fixable Severity at least Important* in production namespaces.
6. **Route findings:** send new runtime findings to each team's ticket queue with an owner and a due date.

By day 27, fixable critical findings were down from 41 to 2, both with approved exceptions. When the auditor came back, Anika showed a failed pipeline run that had blocked a vulnerable image the week before. That one screenshot did more than any policy document.

> 💡 **What changed**
> 
> The scanner was never the missing piece. Anika moved scanning from one forgotten Jenkins job to three points that cover the whole life of an image, and made every finding land with a team that owns it.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why scan at runtime if you scan at build? | New CVEs appear after build; runtime shows what is really running |
| What does roxctl image check do? | Tests build time policies and fails with a non zero exit code |
| Why do scanners disagree? | Different package detection and data sources such as Red Hat VEX and NVD |
| How do you avoid alert fatigue? | Gate on fixable Important and Critical, route findings to owners |
| What is the Container Security Operator? | Shows Quay scan results for running images as ImageManifestVuln objects |

#### A weak answer and a strong one

> We use a scanner in our pipeline, so our images are secure.

> We scan at three points. Tekton runs roxctl image check, which fails builds that break our fixable Important policy. Quay rescans stored images as new CVE data arrives. RHACS shows what is running and enforces the same policy at deploy time through its admission controller. Findings go to the owning team as tickets. That is how we caught an old log4j image that a build time scan had passed years earlier.

---

## 11. Try This Today

All of this is free and runs on a laptop.

- **Install Trivy:** with `brew install trivy` on a Mac or the install script on Linux.
- **Scan an image:** run `trivy image --severity HIGH,CRITICAL nginx:1.20` and then the same for `registry.access.redhat.com/ubi9/ubi-minimal`, and compare the counts.
- **Scan your YAML:** run `trivy config` on a folder of manifests and fix one finding.
- **Explore RHACS:** read the list of default policies in the RHACS docs and pick two you would enforce first.

---

## 12. Key Takeaways

- A scanner lists packages in an image and matches them against CVE data.
- Scan at build, registry and runtime, because CVEs keep appearing after an image ships.
- Trivy is a free tool for quick scans of images and manifests.
- RHACS adds roxctl pipeline gates, deploy time enforcement and runtime views on OpenShift.
- Gate on fixable Important and Critical findings and route every finding to an owner.
- Next up is **Vulnerability management**, which covers how to prioritise, fix, track and report findings over time.
