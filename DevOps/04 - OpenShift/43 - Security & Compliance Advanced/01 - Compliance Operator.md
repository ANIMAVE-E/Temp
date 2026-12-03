# Compliance Operator

*OpenShift › Security & Compliance Advanced*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-compliance-operator

Amaira ran the platform team at a digital lending fintech in Gurugram. The company had four OpenShift clusters with 96 nodes between them, and its bank partner asked for an annual security audit with evidence that the clusters followed the CIS benchmark. Last year that evidence was a spreadsheet of 280 checks. Three engineers spent nine working days running commands, taking screenshots and pasting them into folders.

It still went badly. Two worker nodes had been changed by hand after the screenshots were taken, the auditor spotted the drift, and the report came back with 11 observations. Fixing them and paying for the audit extension cost about ₹4.5 lakh and a month of stress. This year Amaira had six weeks before the auditor arrived and one rule: no more screenshots. The checks had to run by themselves, every night, on every cluster.

![Map of this topic. A black header node, Compliance Operator, points to six parts: what it does, OpenSCAP as CRDs. Reading results, PASS, FAIL and MANUAL. Install and profiles, ocp4-cis and friends. Remediations, review, apply and rescan. Your first scan, setting and binding. Interview questions, what they really ask.](../images/openshift-compliance-operator/1796022769200-682450848.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Compliance Operator Is

> 💡 **In one line**
> 
> The Compliance Operator is a Red Hat operator for OpenShift that scans the cluster and its nodes against security profiles such as CIS, PCI DSS and NIST 800-53 Moderate, stores every check as a Kubernetes object, and offers ready made fixes called remediations for many failures.

Under the hood it runs **OpenSCAP**, the same scanning engine used for Red Hat Enterprise Linux audits, with content from the open source ComplianceAsCode project. The difference is that you never install or run OpenSCAP yourself. You describe *what* to scan and *when* in YAML, and the operator creates scanner pods, collects results and turns them into objects you can query with `oc`.

It checks two layers. **Platform** profiles, named `ocp4-*`, look at cluster settings through the API, such as API server encryption or audit policy. **Node** profiles, named `ocp4-*-node` or `rhcos4-*`, look inside each Red Hat Enterprise Linux CoreOS node at files, kubelet settings and kernel parameters.

---

## 2. The Objects You Work With

The operator adds many custom resources. You write only two or three of them; the rest it creates for you.

| Object | Who creates it | What it holds |
|---|---|---|
| ProfileBundle | Operator, at install | The content image with all rules, for ocp4 and rhcos4 |
| Profile | Operator, from the bundle | A named set of rules, for example ocp4-cis |
| TailoredProfile | You | A profile with rules disabled or values changed |
| ScanSetting | You (or use default) | Schedule, node roles, result storage, auto apply |
| ScanSettingBinding | You | Which profiles to run with which ScanSetting |
| ComplianceSuite and ComplianceScan | Operator | One run and its scans per profile and role |
| ComplianceCheckResult | Operator | One result per rule: PASS, FAIL, MANUAL and so on |
| ComplianceRemediation | Operator | A proposed fix for a failed check, not applied by default |

---

## 3. How a Scan Runs

A scan starts when you create a binding, and again at every scheduled time after that.

![Flow from top to bottom: a ScanSettingBinding with profiles plus a ScanSetting. It creates a ComplianceSuite, one run of the binding. The suite creates ComplianceScans, highlighted in yellow, for platform, master and worker. Each scan starts scanner pods that run OpenSCAP on each node. At the bottom, in black, results stored as objects: check results and remediations.](../images/openshift-compliance-operator/1796022770048-505286621.png)

*You create the binding; the operator creates everything below it.*

- **Binding:** joins one or more profiles to a ScanSetting. Creating it triggers the first run straight away.
- **Suite:** groups all scans from the binding and shows one overall result.
- **Scans:** one for each platform profile, and one per node role for each node profile, so `ocp4-cis-node` becomes `ocp4-cis-node-master` and `ocp4-cis-node-worker`.
- **Scanner pods:** run OpenSCAP against the node file system or the API, then an aggregator turns raw output into objects.
- **Raw results:** full ARF reports kept on a persistent volume, useful as audit evidence.

---

## 4. Installing the Operator and Finding Profiles

You can install it from OperatorHub in the web console, but Amaira wanted the same setup on four clusters, so it went into Git as YAML.

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: openshift-compliance
  labels:
    openshift.io/cluster-monitoring: "true"
    pod-security.kubernetes.io/enforce: privileged
    security.openshift.io/scc.podSecurityLabelSync: "false"
---
apiVersion: operators.coreos.com/v1
kind: OperatorGroup
metadata:
  name: compliance-operator
  namespace: openshift-compliance
spec:
  targetNamespaces:
    - openshift-compliance
---
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: compliance-operator-sub
  namespace: openshift-compliance
spec:
  channel: stable
  installPlanApproval: Automatic
  name: compliance-operator
  source: redhat-operators
  sourceNamespace: openshift-marketplace
```

*install.yaml: namespace, OperatorGroup and Subscription to the stable channel from redhat-operators.*

The namespace labels allow the privileged scanner pods and let cluster monitoring scrape operator metrics. After `oc apply -f install.yaml`, check that the operator is ready and its content loaded.

```bash
oc get csv -n openshift-compliance
oc get profilebundles -n openshift-compliance
oc get profiles.compliance -n openshift-compliance -o name | head -8
```

*The CSV shows the install phase, profile bundles show the content, and profiles are what you can scan against.*

```plaintext
NAME                         DISPLAY               VERSION   REPLACES                     PHASE
compliance-operator.v1.7.1   Compliance Operator   1.7.1     compliance-operator.v1.7.0   Succeeded
NAME     CONTENTIMAGE                                                                   CONTENTFILE         STATUS
ocp4     registry.redhat.io/compliance/openshift-compliance-content-rhel8@sha256:...   ssg-ocp4-ds.xml     VALID
rhcos4   registry.redhat.io/compliance/openshift-compliance-content-rhel8@sha256:...   ssg-rhcos4-ds.xml   VALID
profile.compliance.openshift.io/ocp4-cis
profile.compliance.openshift.io/ocp4-cis-node
profile.compliance.openshift.io/ocp4-e8
profile.compliance.openshift.io/ocp4-moderate
profile.compliance.openshift.io/ocp4-moderate-node
profile.compliance.openshift.io/ocp4-pci-dss
profile.compliance.openshift.io/ocp4-pci-dss-node
profile.compliance.openshift.io/rhcos4-e8
```

This is from an OpenShift 4.x cluster; your operator version and image digests will differ. Use `-o name` or a wider terminal, because the full profile list is long.

---

## 5. Running Your First Scan

The operator ships a `default` ScanSetting that runs daily at 1 AM on master and worker nodes. Amaira wanted 2 AM and a week of raw results, so the team wrote its own.

```yaml
apiVersion: compliance.openshift.io/v1alpha1
kind: ScanSetting
metadata:
  name: nightly-cis
  namespace: openshift-compliance
schedule: "0 2 * * *"
roles:
  - master
  - worker
rawResultStorage:
  size: 2Gi
  rotation: 7
autoApplyRemediations: false
autoUpdateRemediations: false
```

*scansetting.yaml: nightly at 2 AM, keep 7 raw results on a 2 GiB volume, never apply fixes automatically.*

```yaml
apiVersion: compliance.openshift.io/v1alpha1
kind: ScanSettingBinding
metadata:
  name: cis-compliance
  namespace: openshift-compliance
profiles:
  - name: ocp4-cis
    kind: Profile
    apiGroup: compliance.openshift.io/v1alpha1
  - name: ocp4-cis-node
    kind: Profile
    apiGroup: compliance.openshift.io/v1alpha1
settingsRef:
  name: nightly-cis
  kind: ScanSetting
  apiGroup: compliance.openshift.io/v1alpha1
```

*binding.yaml: run the CIS platform profile and the CIS node profile with that schedule.*

```bash
oc apply -f scansetting.yaml -f binding.yaml
oc get compliancesuites -n openshift-compliance -w
```

*Create both and watch the suite move from RUNNING to DONE.*

```plaintext
scansetting.compliance.openshift.io/nightly-cis created
scansettingbinding.compliance.openshift.io/cis-compliance created
NAME             PHASE         RESULT
cis-compliance   RUNNING       NOT-AVAILABLE
cis-compliance   AGGREGATING   NOT-AVAILABLE
cis-compliance   DONE          NON-COMPLIANT
```

```bash
oc get compliancescans -n openshift-compliance
```

```plaintext
NAME                   PHASE   RESULT
ocp4-cis               DONE    NON-COMPLIANT
ocp4-cis-node-master   DONE    NON-COMPLIANT
ocp4-cis-node-worker   DONE    NON-COMPLIANT
```

NON-COMPLIANT on a first scan is normal. Almost every fresh cluster fails some checks, such as the `kubeadmin` user still existing.

---

## 6. Reading the Results

Every rule becomes a `ComplianceCheckResult` with labels for status and severity, so plain label selectors answer most questions.

```bash
#!/usr/bin/env bash
set -euo pipefail
ns="openshift-compliance"
for status in PASS FAIL MANUAL; do
  count=$(oc get compliancecheckresults -n "$ns" -l "compliance.openshift.io/check-status=$status" --no-headers 2>/dev/null | wc -l)
  echo "$status: $count"
done
echo "Failed checks:"
oc get compliancecheckresults -n "$ns" -l "compliance.openshift.io/check-status=FAIL" --no-headers | head -5
```

*summary.sh: count results by status and show the first few failures.*

```plaintext
PASS: 412
FAIL: 37
MANUAL: 21
Failed checks:
ocp4-cis-api-server-encryption-provider-cipher                FAIL   medium
ocp4-cis-audit-log-forwarding-enabled                         FAIL   medium
ocp4-cis-kubeadmin-removed                                    FAIL   medium
ocp4-cis-node-master-kubelet-enable-protect-kernel-defaults   FAIL   medium
ocp4-cis-node-worker-kubelet-enable-protect-kernel-defaults   FAIL   medium
```

| Status | Meaning | What you do |
|---|---|---|
| PASS | The rule is met | Nothing, keep it as evidence |
| FAIL | The rule is not met | Remediate, fix by hand or tailor with a reason |
| MANUAL | The tool cannot check it automatically | Check yourself and record the result |
| INFO | Information only, no pass or fail | Read it |
| INCONSISTENT | Nodes in one role gave different answers | Find the drifted node |
| ERROR | The check itself could not run | Look at scanner pod logs |
| NOT-APPLICABLE | The rule does not apply here | Nothing |

Each result also carries `description` and `instructions` fields. `oc describe compliancecheckresult ocp4-cis-kubeadmin-removed -n openshift-compliance` shows exactly how the rule is checked, which is the fastest way to understand a failure.

---

## 7. Fixing Failures With Remediations

For many failures the operator creates a `ComplianceRemediation` object holding the exact change it would make: an API object patch for platform rules, or a MachineConfig or KubeletConfig for node rules. Nothing is applied unless you say so.

![Decision flow from top to bottom: a check result FAIL, read the instructions first. Then a yellow decision: does a remediation object exist? If yes, review and apply it, pausing the MachineConfigPool for node fixes. If no, fix by hand or tailor the profile with a written rationale. Both paths lead to a yellow rescan step, annotate the scan. At the bottom, in black, the check result PASS, evidence for the auditor.](../images/openshift-compliance-operator/1796022770801-359158093.png)

*Every failure ends in either a fix or a documented decision, then a rescan proves it.*

```bash
oc get complianceremediations -n openshift-compliance | head -3
oc patch complianceremediation ocp4-cis-api-server-encryption-provider-cipher \
  -n openshift-compliance --type merge -p '{"spec":{"apply":true}}'
```

*List proposed fixes, then apply one by setting spec.apply to true.*

```plaintext
NAME                                             STATE
ocp4-cis-api-server-encryption-provider-cipher   NotApplied
ocp4-cis-api-server-encryption-provider-config   NotApplied
complianceremediation.compliance.openshift.io/ocp4-cis-api-server-encryption-provider-cipher patched
```

> **Note**
> 
> Node remediations are MachineConfigs, and each one can reboot every node in the pool. Pause the pool first with `oc patch mcp worker --type merge -p '{"spec":{"paused":true}}'`, apply all the node fixes you approved, then unpause so the nodes reboot once instead of many times.

#### Rescanning and tailoring

```bash
oc annotate compliancescans/ocp4-cis compliance.openshift.io/rescan= -n openshift-compliance
```

*Ask for a fresh run of one scan without waiting for the schedule.*

Some failures are covered by a different control. Amaira's team forwarded audit logs with a separate SIEM agent, so the forwarding rule would never pass. Instead of ignoring it, they disabled it in a TailoredProfile with a written reason the auditor could read.

```yaml
apiVersion: compliance.openshift.io/v1alpha1
kind: TailoredProfile
metadata:
  name: cis-platform-lending
  namespace: openshift-compliance
spec:
  extends: ocp4-cis
  title: CIS platform checks for the lending clusters
  description: ocp4-cis with one rule covered by another control
  disableRules:
    - name: ocp4-audit-log-forwarding-enabled
      rationale: Audit logs are shipped by the SIEM agent, see SEC-114
```

*tailored.yaml: extends ocp4-cis and disables one rule with a rationale.*

The binding then points at the tailored profile with `kind: TailoredProfile` instead of `kind: Profile`.

---

## 8. Amaira's Audit, Done Properly

1. **Install everywhere:** the same `install.yaml`, `scansetting.yaml` and `binding.yaml` went to all four clusters through Argo CD.
2. **Baseline:** the first nightly runs showed 37 failures and 21 manual checks per cluster.
3. **Fix platform rules:** the team reviewed and applied the API server remediations in a change window.
4. **Fix node rules:** they paused each pool, applied the approved MachineConfigs, and unpaused once.
5. **Document the rest:** one rule went into a TailoredProfile with a reason, and manual checks got a short written answer each.
6. **Hand over evidence:** the auditor got the raw ARF reports from the result volume plus the live check results from that morning's scan.

> 💡 **What changed**
> 
> The checks did not change; they were the same CIS rules as last year. What changed was that they ran every night on every node, so a hand edit on one worker showed up as FAIL or INCONSISTENT the next morning instead of in the audit report. The audit closed with one minor observation, and nobody took a single screenshot.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: remediations wait for you unless you choose auto apply.
- Reality: scans run on a schedule, so drift shows up the next day.
- Reality: MANUAL checks still need a person and a written answer.
- Reality: a tailored rule with a rationale is accepted practice; silently ignoring it is not.

**❌ Cons**

- Myth: installing the operator changes your cluster settings straight away.
- Myth: one clean scan before the audit is enough.
- Myth: if every automated check passes, the cluster is fully compliant.
- Myth: disabling a failing rule is always cheating.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using default-auto-apply on production | Nodes reboot and settings change without review | Use a ScanSetting with auto apply off |
| Applying node fixes one at a time | Every MachineConfig reboots the pool again | Pause the pool, apply together, unpause |
| Running only the platform profile | Node level settings are never checked | Bind both ocp4-cis and ocp4-cis-node |
| Ignoring INCONSISTENT results | A drifted node stays hidden | Compare the nodes and fix the odd one |
| Raw result volume too small | Old evidence is rotated out early | Size rawResultStorage and rotation for the audit period |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does the Compliance Operator do? | OpenSCAP scans as CRDs, platform and node profiles, results and remediations as objects |
| How do you start a scan? | ScanSetting for schedule and roles, ScanSettingBinding for profiles |
| How do you list all failures? | Label selector compliance.openshift.io/check-status=FAIL on check results |
| Are remediations applied automatically? | Only with autoApplyRemediations; otherwise set spec.apply on each |
| A rule cannot pass in your setup. What now? | TailoredProfile with disableRules and a rationale |

#### A weak answer and a strong one

> The Compliance Operator scans OpenShift and fixes security problems automatically.

> It runs OpenSCAP scans defined by a ScanSetting and a ScanSettingBinding, against profiles like ocp4-cis and ocp4-cis-node. Every rule becomes a ComplianceCheckResult I can filter by status label, and failures often come with a ComplianceRemediation that I review before setting apply to true. For node fixes I pause the MachineConfigPool first so nodes reboot once. We ran it nightly on four clusters and used the raw ARF reports as audit evidence.

The weak answer is wrong on one key point: remediations are not automatic by default. The strong answer names the objects, the safe way to apply node fixes and a real outcome.

---

## 11. Try This Today

You can practise on a free single node cluster.

- **Get a cluster:** install OpenShift Local (formerly CodeReady Containers) with a free Red Hat Developer account on a laptop with enough free memory, and give it extra RAM with `crc config set memory 16384`.
- **Install the operator:** apply the install YAML from this lesson, or install Compliance Operator from OperatorHub, then wait for the CSV to show Succeeded.
- **Scan:** create a ScanSettingBinding for `ocp4-cis` with the `default` ScanSetting and watch `oc get compliancesuites -w`.
- **Read:** count PASS, FAIL and MANUAL results with label selectors, then `oc describe` three failures and write down how each would be fixed.
- **Stretch:** apply one platform remediation, rescan with the annotation, and confirm the check turns PASS.

---

## 12. Key Takeaways

- The Compliance Operator runs OpenSCAP scans on OpenShift and stores every rule result as a Kubernetes object.
- You write a ScanSetting for when and where, and a ScanSettingBinding for which profiles; the operator creates suites, scans and results.
- Label selectors on ComplianceCheckResults give quick counts of PASS, FAIL and MANUAL.
- Remediations are proposals; review them, pause MachineConfigPools for node fixes, then rescan.
- TailoredProfiles with a written rationale handle rules that are covered by another control.
- Next up is **CIS benchmarks**, which looks closely at what the CIS rules for OpenShift actually check and how to read them.
