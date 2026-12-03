# Compliance

*OpenShift › Advanced OpenShift*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-compliance-2

Esha was the platform lead at a payment aggregator in Bengaluru that processed about 18 lakh card transactions a day. The card flow ran on two OpenShift clusters, and every year a PCI DSS assessor came in to check them. Last year's assessment ended with 23 findings and a remediation plan that ate most of a quarter. This year the assessor would arrive in five weeks.

The first sample request came early and it hurt. The assessor picked a NetworkPolicy in the `card-vault` namespace that had changed four months ago and asked who changed it, when, and who approved it. The API server audit logs on the control plane rotated within days, and the logging stack kept only 7 days. The answer simply did not exist anywhere. Esha realised the clusters were probably configured well, but almost nothing could be proved.

![Map of this topic. A black header node, Compliance, points to six parts in two rows. Top row: what compliance means, controls plus evidence. Mapping controls, PCI DSS to OpenShift. Scans and integrity, profiles and file checks. Bottom row: audit logs, who did what and how long it is kept. Policy as code, block drift early. Interview questions, what they really ask.](../images/openshift-compliance-2/1796028687665-463235693.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Compliance Means on a Platform

> 💡 **In one line**
> 
> Compliance on OpenShift means showing, with evidence an outside assessor can verify, that the cluster meets the specific controls of a framework such as PCI DSS or ISO 27001, continuously and not just on audit day.

Security is about being safe. Compliance is about **proving** you follow an agreed list of controls. The two overlap a lot, but an auditor cannot see your good intentions. They see configuration, logs, reports and tickets.

| Framework | Who asks for it | What it means for the platform |
|---|---|---|
| PCI DSS v4.0.1 | Card networks, acquiring banks | Hardening, access control, audit logs for 12 months, file integrity monitoring |
| ISO/IEC 27001:2022 | Enterprise customers | A managed set of controls with records that they work |
| SOC 2 | US SaaS customers | Evidence that controls operated over a period, often 6 to 12 months |
| CERT-In directions (India) | Indian government, for most service providers | Logs kept for a rolling 180 days in India, incidents reported within 6 hours |
| RBI IT governance directions | Banks and regulated entities | Strong change control, access reviews, audit trails for outsourced IT |

Notice a pattern: almost every framework asks for hardening, controlled access, change records and long lived logs. Build those once and most frameworks become a mapping exercise.

---

## 2. Mapping Controls to OpenShift Features

The most useful document Esha wrote was a single table. Each row takes one requirement, names the control the team owns, and points to the OpenShift feature and the evidence.

| PCI DSS requirement | OpenShift feature | Evidence |
|---|---|---|
| 2.2 secure configuration standards | Compliance Operator with PCI DSS profiles | Scan results and ARF reports |
| 6.3.3 patch critical issues quickly | Cluster updates, image scanning in the pipeline | Update history, scan reports |
| 7.2 least privilege access | RBAC, groups from the identity provider, SCCs | RoleBindings export, access review tickets |
| 10.2 and 10.5.1 audit logs kept 12 months | API server audit profile, ClusterLogForwarder | SIEM queries over past months |
| 11.5.2 change detection on critical files | File Integrity Operator | Node status and change reports |

![From requirement to sign off, top to bottom. A PCI DSS requirement, 10.2, log admin actions. Your control, every API change recorded. The OpenShift mechanism, highlighted in yellow, the audit profile and the log forwarder. The evidence, a SIEM query with 12 months kept. Finally, shown in black, the assessor signs off that the requirement is in place.](../images/openshift-compliance-2/1796028688440-569749611.png)

*Every requirement needs all four steps. Missing evidence is treated the same as a missing control.*

> **Note**
> 
> OpenShift covers the platform. Your application team still owns things like card data encryption, secure coding and key management. A shared responsibility table, written down, avoids arguments in the audit room.

---

## 3. Scanning Against a Framework Profile

The Compliance Operator, covered in detail in its own topic, ships profiles for several frameworks. For a card platform you bind both the platform and node PCI DSS profiles.

```bash
oc get profiles.compliance -n openshift-compliance | grep pci
```

With a recent Compliance Operator the list looks like this; ages will differ.

```plaintext
ocp4-pci-dss                 41d   4.0.0
ocp4-pci-dss-3-2             41d   3.2.1
ocp4-pci-dss-4-0             41d   4.0.0
ocp4-pci-dss-node            41d   4.0.0
ocp4-pci-dss-node-3-2        41d   3.2.1
ocp4-pci-dss-node-4-0        41d   4.0.0
```

```yaml
apiVersion: compliance.openshift.io/v1alpha1
kind: ScanSettingBinding
metadata:
  name: pci-dss
  namespace: openshift-compliance
profiles:
  - name: ocp4-pci-dss-4-0
    kind: Profile
    apiGroup: compliance.openshift.io/v1alpha1
  - name: ocp4-pci-dss-node-4-0
    kind: Profile
    apiGroup: compliance.openshift.io/v1alpha1
settingsRef:
  name: default
  kind: ScanSetting
  apiGroup: compliance.openshift.io/v1alpha1
```

*pci-binding.yaml. The default ScanSetting scans daily and does not apply fixes on its own.*

```bash
oc apply -f pci-binding.yaml
oc get compliancecheckresults -n openshift-compliance -l compliance.openshift.io/check-status=FAIL --no-headers | wc -l
```

*Apply the binding, then count failed checks after the first scan finishes.*

---

## 4. File Integrity Monitoring

PCI DSS asks you to detect unexpected changes to critical files. On OpenShift that is the **File Integrity Operator**. It runs AIDE on each selected node, builds a baseline database, and rechecks the files on a schedule.

```yaml
apiVersion: fileintegrity.openshift.io/v1alpha1
kind: FileIntegrity
metadata:
  name: worker-fileintegrity
  namespace: openshift-file-integrity
spec:
  nodeSelector:
    node-role.kubernetes.io/worker: ""
  config:
    gracePeriod: 900
```

*Checks every worker node. gracePeriod is the number of seconds between checks.*

```bash
oc get fileintegritynodestatuses -n openshift-file-integrity
```

On a six worker cluster where someone edited a file on one node by hand, the output looks like this; names will differ.

```plaintext
NAME                                              NODE                       STATUS
worker-fileintegrity-worker-0.pay.internal        worker-0.pay.internal      Succeeded
worker-fileintegrity-worker-1.pay.internal        worker-1.pay.internal      Failed
worker-fileintegrity-worker-2.pay.internal        worker-2.pay.internal      Succeeded
```

A `Failed` status points to a ConfigMap with the AIDE report listing which files changed. That is exactly the kind of evidence an assessor wants: a detected change, a ticket, and a fix.

---

## 5. Audit Logs That Survive Long Enough

This was the hole in Esha's story. OpenShift records every API request in audit logs on the control plane nodes, but they rotate. Two settings fix the problem: what gets logged, and where it goes.

```bash
oc patch apiserver cluster --type merge -p '{"spec":{"audit":{"profile":"WriteRequestBodies"}}}'
```

*WriteRequestBodies also records the request body for create, update, patch and delete, so you can see what changed. The default profile logs metadata only.*

Then forward the audit stream out of the cluster to a store that keeps it long enough: 12 months for PCI DSS, and at least 180 days inside India for CERT-In.

```yaml
apiVersion: observability.openshift.io/v1
kind: ClusterLogForwarder
metadata:
  name: audit-to-siem
  namespace: openshift-logging
spec:
  serviceAccount:
    name: log-collector
  outputs:
    - name: siem
      type: syslog
      syslog:
        url: tls://siem.payfast.internal:6514
        rfc: RFC5424
  pipelines:
    - name: audit-logs
      inputRefs:
        - audit
      outputRefs:
        - siem
```

*audit-forwarder.yaml. Forwards only audit logs to the SIEM over TLS syslog. The service account needs the collect-audit-logs cluster role.*

```bash
oc create sa log-collector -n openshift-logging
oc adm policy add-cluster-role-to-user collect-audit-logs -z log-collector -n openshift-logging
oc apply -f audit-forwarder.yaml
```

Once logs flow, answering the assessor's question takes one search. Before they reach the SIEM, you can try the same filter on one control plane node:

```bash
oc adm node-logs master-0.pay.internal --path=kube-apiserver/audit.log | jq -c 'select(.objectRef.resource=="networkpolicies" and (.verb=="patch" or .verb=="update" or .verb=="delete")) | {time: .requestReceivedTimestamp, user: .user.username, verb, ns: .objectRef.namespace, name: .objectRef.name}'
```

```plaintext
{"time":"2026-11-24T06:12:41.118204Z","user":"system:serviceaccount:openshift-gitops:openshift-gitops-argocd-application-controller","verb":"patch","ns":"card-vault","name":"allow-from-gateway"}
```

The user is the Argo CD controller, which means the change came from Git. The Git commit and its pull request approval complete the story.

---

## 6. Policy as Code: Stop Drift Before It Starts

Scans find problems after they happen. Admission policies stop some of them at the door. Kubernetes ValidatingAdmissionPolicy is built into current OpenShift, needs no extra operator, and uses CEL expressions.

```yaml
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingAdmissionPolicy
metadata:
  name: pci-internal-images-only
spec:
  failurePolicy: Fail
  matchConstraints:
    resourceRules:
      - apiGroups: ["apps"]
        apiVersions: ["v1"]
        operations: ["CREATE", "UPDATE"]
        resources: ["deployments"]
  validations:
    - expression: "object.spec.template.spec.containers.all(c, c.image.startsWith('registry.payfast.internal/'))"
      message: "PCI namespaces may only run images from registry.payfast.internal"
---
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingAdmissionPolicyBinding
metadata:
  name: pci-internal-images-only
spec:
  policyName: pci-internal-images-only
  validationActions: ["Deny"]
  matchResources:
    namespaceSelector:
      matchLabels:
        pci-scope: "true"
```

*Deployments in namespaces labelled pci-scope=true may only use images from the internal registry, where they are scanned and signed.*

When a developer tries to deploy a public image into a PCI namespace, the API server answers like this:

```plaintext
The deployments "card-vault-api" is invalid: : ValidatingAdmissionPolicy 'pci-internal-images-only' with binding 'pci-internal-images-only' denied request: PCI namespaces may only run images from registry.payfast.internal
```

For bigger estates, Red Hat Advanced Cluster Management governance policies and Red Hat Advanced Cluster Security policies do the same job across many clusters and add reporting. The idea stays the same: write the rule once, enforce it everywhere, and keep the rule itself in Git as evidence.

---

## 7. Continuous Evidence Instead of Audit Season

The real shift is from collecting evidence once a year to producing it every day.

![The continuous compliance loop in two rows. First row: nightly scans of profiles and file checks, highlighted in yellow, then drift found as a FAIL or a changed file, then a ticket and fix through Git, not by hand. Second row: a rescan where the check turns PASS, highlighted in yellow, then evidence stored as reports and logs, then audit day with no screenshots, shown in black.](../images/openshift-compliance-2/1796028689121-463536092.png)

*Drift is found the next morning and fixed through Git, so audit day is just reading what already exists.*

- **Configuration:** everything in Git, applied by Argo CD, so the history is the change record.
- **Checks:** nightly Compliance Operator and File Integrity scans, with failures raised as tickets.
- **Logs:** audit logs in the SIEM for 12 months, with the last three months searchable instantly.
- **Access:** groups from the identity provider, reviewed every quarter, with the review saved.

---

## 8. Esha's Assessment, Done Properly

1. **Write the mapping:** one table of 41 in scope requirements, each with an owner, a feature and an evidence source.
2. **Turn on logging properly:** WriteRequestBodies audit profile and a forwarder to the SIEM with 12 month retention.
3. **Scan every night:** PCI DSS 4.0 platform and node profiles, plus File Integrity on all workers.
4. **Fix the baseline:** 29 failures fixed through Git, 4 documented as covered by other controls.
5. **Block the obvious:** admission policy for internal images in every pci-scope namespace.
6. **Explain the gap honestly:** the missing NetworkPolicy history was declared, with the new logging as the corrective action.

The assessment closed with 3 findings instead of 23, all minor. Next year's sample requests would be answered from the SIEM in minutes.

> 💡 **What changed**
> 
> Esha's clusters did not become dramatically more secure in five weeks. What changed was that every control now left a trail: Git for changes, scans for configuration, the SIEM for actions. Compliance stopped being a yearly scramble and became a by product of how the platform ran every day.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: compliance is controls plus evidence; a secure setup with no records still fails.
- Reality: scans cover configuration; access reviews and processes still need people.
- Reality: logs must be kept off the cluster for months to be useful.
- Reality: OpenShift covers the platform; apps keep their own responsibilities.

**❌ Cons**

- Myth: if the cluster is secure, the audit will pass.
- Myth: a clean Compliance Operator scan means you are PCI compliant.
- Myth: the cluster's own logs are enough audit evidence.
- Myth: running OpenShift makes the whole product compliant.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Collecting evidence only before the audit | History is missing, samples cannot be answered | Produce evidence daily from scans, logs and Git |
| Keeping audit logs only on the cluster | Logs rotate within days | Forward audit logs to a SIEM with the right retention |
| Fixing drift by hand on nodes | No change record, file integrity alarms | Change through Git and MachineConfigs |
| No shared responsibility table | Platform blamed for app controls | Write who owns each requirement |
| Hiding a known gap | Lost trust and a bigger finding | Declare it with a corrective action |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you make an OpenShift cluster PCI compliant? | Mapping, PCI profiles, file integrity, audit logs, RBAC, evidence |
| How long must PCI DSS audit logs be kept? | At least 12 months, last 3 months immediately available |
| Who changed this object four months ago? | Audit profile, forwarded audit logs, SIEM search, Git history |
| What does File Integrity Operator do? | AIDE on nodes, baseline, scheduled checks, change reports |
| Compliance vs security? | Security is being safe; compliance is proving agreed controls with evidence |

#### A weak answer and a strong one

> We use the Compliance Operator so our cluster is compliant with PCI.

> I start with a mapping of each in scope requirement to an owner, an OpenShift feature and an evidence source. Nightly PCI DSS 4.0 scans cover configuration, File Integrity covers critical files, audit logs go to a SIEM for 12 months with WriteRequestBodies on, and changes only happen through Git. Admission policies block images from outside our registry in PCI namespaces. Last assessment that took us from 23 findings to 3.

The strong answer treats the Compliance Operator as one tool among several and shows how each requirement is proved.

---

## 11. Try This Today

Practise for free on OpenShift Local with a Red Hat Developer account.

- **Get a cluster:** install OpenShift Local and give it extra memory with `crc config set memory 16384`.
- **Map three controls:** pick PCI DSS 7.2, 10.2 and 11.5.2 and write one table row each: control, OpenShift feature, evidence.
- **Turn on audit detail:** patch the APIServer to `WriteRequestBodies`, change a ConfigMap, and find your change in the audit log with jq.
- **Add a policy:** apply the ValidatingAdmissionPolicy from this lesson, label a namespace `pci-scope=true`, and watch a public image get denied.
- **Stretch:** install the File Integrity Operator, edit a file under `/etc` on the node with `oc debug`, and watch the status turn Failed.

---

## 12. Key Takeaways

- Compliance means proving agreed controls with evidence an assessor can verify.
- A mapping table from requirement to OpenShift feature to evidence is the backbone of every audit.
- Compliance Operator profiles and the File Integrity Operator cover configuration and critical files.
- Audit logs need a detailed profile and forwarding to a SIEM for 12 months, or 180 days in India for CERT-In.
- Admission policies and Git based changes stop drift and leave a record at the same time.
- Next up is **SELinux**, which explains the labels that keep containers apart on every OpenShift node and why you should never turn it off.
