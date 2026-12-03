# Compliance

*OpenShift › Multi-Cluster Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-compliance

Aadhya worked on the platform security team of a payments company in Mumbai. The company processed card payments for about 1,200 merchants, which meant a PCI DSS assessment every year. Its nine OpenShift clusters, six in production and three for testing, were all in scope. The assessor asked a simple question: show that every in scope cluster meets the hardening requirements, and show it for the whole year, not just for the week of the audit.

Last year the team had run the Compliance Operator by hand on each cluster, one at a time. Two clusters were scanned with an old profile, one was skipped because its operator install had failed, and collecting the results took three weeks. The assessor raised 14 findings and the extra assessment days cost about ₹6 lakh. The clusters were already managed from a Red Hat Advanced Cluster Management hub, with governance policies for basic rules. This year Aadhya wanted the scans themselves driven from the hub, so all nine clusters would be checked the same way every night.

![Map of this topic. A black header node, Compliance, points to six parts: fleet compliance, one standard on every cluster. How it works, policies drive scans. Scan and report, results back to the hub. Fixing failures, a fleet fix or a local fix. Audit evidence, exported rather than screenshots. Interview questions, what they ask.](../images/openshift-compliance/1796029417147-458660696.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Fleet Compliance Means

> 💡 **In one line**
> 
> Fleet compliance means using ACM governance policies to install the Compliance Operator, run the same benchmark scans such as CIS or PCI DSS on every selected cluster, and report each cluster's pass or fail state back to the hub as evidence.

On one cluster, compliance is the Compliance Operator: profiles, a ScanSettingBinding, check results and remediations. Across many clusters the hard part changes. You need the same operator version everywhere, the same profiles, the same schedule, and one place to see which cluster failed which rule. ACM governance gives you exactly that, because policies can create the scan objects and then read their results.

Common profiles on OpenShift include `ocp4-cis`, `ocp4-pci-dss`, `ocp4-moderate` for NIST SP 800-53 moderate, and `ocp4-e8` for the Australian Essential Eight. Most come in pairs: a platform profile that checks API objects and a `-node` profile that checks files and settings on each node.

---

## 2. Governance and Compliance Are Not the Same

The previous topic used policies to check specific objects. Compliance scanning is different: one scan runs hundreds of rules from a published benchmark.

|  | Governance policy | Compliance scan |
|---|---|---|
| Who writes the rules | Your team, one policy per rule | Benchmark authors, shipped as profiles |
| What it checks | Kubernetes objects you list | API settings plus node files and kernel settings |
| How often | Continuously, every few seconds to minutes | On a schedule, usually daily |
| Output | Compliant or NonCompliant per policy | PASS, FAIL or MANUAL per rule |
| Best for | Your own baseline and drift control | Proving a framework such as CIS or PCI DSS |

The two work together. Policies install and drive the scans, and one policy turns hundreds of scan results into a single Compliant or NonCompliant state per cluster on the hub.

---

## 3. How Fleet Scanning Works

![Fleet scanning in two rows. Top row: a PolicySet on the hub, placed on the in scope clusters. An operator policy installs the Compliance Operator. A scan policy, highlighted in yellow, creates the ScanSettingBinding. Bottom row: scanner pods run on each cluster. A results policy, highlighted in yellow, looks for FAIL check results. The hub dashboard, in black, shows the status of each cluster.](../images/openshift-compliance/1796029417968-869954272.png)

*Three policies do the work: install, scan, and report.*

- **Install policy:** makes sure the `openshift-compliance` namespace and the operator subscription exist on every selected cluster.
- **Scan policy:** creates the same ScanSettingBinding everywhere, so every cluster runs the same profiles on the same schedule.
- **Results policy:** is set to inform. It is NonCompliant whenever a FAIL check result exists, so the hub shows which clusters fail.

All three are grouped in a PolicySet and bound to a Placement, exactly as in the Governance topic. A new cluster that gets the `pci=in-scope` label is installed, scanned and reported without anyone logging in to it.

---

## 4. Installing the Operator Everywhere

Recent ACM versions include **OperatorPolicy**, a template made for operators. It manages the Subscription and OperatorGroup and reports which version is installed. The namespace comes from a ConfigurationPolicy in the same Policy.

```yaml
apiVersion: policy.open-cluster-management.io/v1
kind: Policy
metadata:
  name: policy-compliance-operator
  namespace: policies
  annotations:
    policy.open-cluster-management.io/standards: PCI-DSS
    policy.open-cluster-management.io/categories: CM Configuration Management
    policy.open-cluster-management.io/controls: Continuous scanning
spec:
  remediationAction: enforce
  disabled: false
  policy-templates:
    - objectDefinition:
        apiVersion: policy.open-cluster-management.io/v1
        kind: ConfigurationPolicy
        metadata:
          name: compliance-namespace
        spec:
          remediationAction: enforce
          severity: high
          object-templates:
            - complianceType: musthave
              objectDefinition:
                apiVersion: v1
                kind: Namespace
                metadata:
                  name: openshift-compliance
                  labels:
                    openshift.io/cluster-monitoring: "true"
    - objectDefinition:
        apiVersion: policy.open-cluster-management.io/v1beta1
        kind: OperatorPolicy
        metadata:
          name: compliance-operator
        spec:
          remediationAction: enforce
          severity: high
          complianceType: musthave
          subscription:
            name: compliance-operator
            namespace: openshift-compliance
            channel: stable
            source: redhat-operators
            sourceNamespace: openshift-marketplace
          upgradeApproval: Automatic
```

*One Policy, two templates: the namespace first, then the operator from the stable channel of redhat-operators.*

> **Note**
> 
> `upgradeApproval: Automatic` lets the operator update itself inside the channel. Teams with strict change control set it to `None` and approve upgrades by changing the policy in Git.

---

## 5. Scanning and Reporting Back

#### The scan policy

The operator creates a ScanSetting called `default` that scans master and worker nodes every day at 1 AM. The scan policy binds the two PCI DSS profiles to it.

```yaml
apiVersion: policy.open-cluster-management.io/v1
kind: Policy
metadata:
  name: policy-pci-dss-scan
  namespace: policies
  annotations:
    policy.open-cluster-management.io/standards: PCI-DSS
    policy.open-cluster-management.io/categories: CM Configuration Management
    policy.open-cluster-management.io/controls: Continuous scanning
spec:
  remediationAction: enforce
  disabled: false
  policy-templates:
    - objectDefinition:
        apiVersion: policy.open-cluster-management.io/v1
        kind: ConfigurationPolicy
        metadata:
          name: pci-dss-binding
        spec:
          remediationAction: enforce
          severity: high
          object-templates:
            - complianceType: musthave
              objectDefinition:
                apiVersion: compliance.openshift.io/v1alpha1
                kind: ScanSettingBinding
                metadata:
                  name: pci-dss
                  namespace: openshift-compliance
                profiles:
                  - name: ocp4-pci-dss
                    kind: Profile
                    apiGroup: compliance.openshift.io/v1alpha1
                  - name: ocp4-pci-dss-node
                    kind: Profile
                    apiGroup: compliance.openshift.io/v1alpha1
                settingsRef:
                  name: default
                  kind: ScanSetting
                  apiGroup: compliance.openshift.io/v1alpha1
```

*Enforce is safe here: the policy only creates a scan request, it does not change any cluster setting.*

#### The results policy

This is the clever part. Each scan produces ComplianceCheckResult objects labelled with their status and suite. A `mustnothave` template on results labelled FAIL turns the whole scan into one answer per cluster.

```yaml
apiVersion: policy.open-cluster-management.io/v1
kind: Policy
metadata:
  name: policy-pci-dss-results
  namespace: policies
  annotations:
    policy.open-cluster-management.io/standards: PCI-DSS
    policy.open-cluster-management.io/categories: CA Assessment and Authorization
    policy.open-cluster-management.io/controls: Scan results
spec:
  remediationAction: inform
  disabled: false
  policy-templates:
    - objectDefinition:
        apiVersion: policy.open-cluster-management.io/v1
        kind: ConfigurationPolicy
        metadata:
          name: pci-dss-results
        spec:
          remediationAction: inform
          severity: high
          object-templates:
            - complianceType: musthave
              objectDefinition:
                apiVersion: compliance.openshift.io/v1alpha1
                kind: ComplianceSuite
                metadata:
                  name: pci-dss
                  namespace: openshift-compliance
                status:
                  phase: DONE
            - complianceType: mustnothave
              objectDefinition:
                apiVersion: compliance.openshift.io/v1alpha1
                kind: ComplianceCheckResult
                metadata:
                  namespace: openshift-compliance
                  labels:
                    compliance.openshift.io/check-status: FAIL
                    compliance.openshift.io/suite: pci-dss
```

*Compliant only when the suite has finished and no FAIL result exists. It stays on inform, because fixes need review.*

```bash
oc get policies -n policies
oc get policy policy-pci-dss-results -n policies -o jsonpath='{range .status.status[*]}{.clustername}{"\t"}{.compliant}{"\n"}{end}'
```

*Run on the hub: first the root policies, then the results policy per cluster.*

On an ACM 2.14 hub the next morning, the output looks like this; names and ages will differ.

```plaintext
NAME                         REMEDIATION ACTION   COMPLIANCE STATE   AGE
policy-compliance-operator   enforce              Compliant          19h
policy-pci-dss-results       inform               NonCompliant       19h
policy-pci-dss-scan          enforce              Compliant          19h
mum-prod-01	NonCompliant
mum-prod-02	NonCompliant
hyd-prod-01	NonCompliant
hyd-prod-02	NonCompliant
blr-prod-01	NonCompliant
blr-prod-02	NonCompliant
mum-test-01	NonCompliant
mum-test-02	NonCompliant
mum-test-03	NonCompliant
```

Every cluster, including the three test clusters, failing on the first run is normal. To see what failed, open the policy in the Governance console, which lists the FAIL check results it found, or query one managed cluster directly.

```bash
oc get compliancecheckresults -n openshift-compliance -l compliance.openshift.io/check-status=FAIL
```

*Run with a context for one managed cluster, for example mum-prod-01.*

```plaintext
NAME                                                              STATUS   SEVERITY
ocp4-pci-dss-api-server-encryption-provider-cipher                FAIL     medium
ocp4-pci-dss-audit-log-forwarding-enabled                         FAIL     medium
ocp4-pci-dss-kubeadmin-removed                                    FAIL     medium
ocp4-pci-dss-oauth-or-oauthclient-token-maxage                    FAIL     medium
ocp4-pci-dss-node-worker-kubelet-enable-protect-kernel-defaults   FAIL     medium
```

---

## 6. Fixing Failures Across the Fleet

With many clusters, the first question about a failed rule is whether it fails everywhere or only on a few clusters. The answer decides where the fix belongs.

![Decision flow for a failed rule. A FAIL appears on the hub, so you read the check result. A yellow decision asks: is it failing on most clusters? If yes, make a fleet fix with a governance policy. If no, make a local fix by finding the drift on that cluster. Both paths lead to a yellow rescan step where results update. The final black node is PASS everywhere with evidence exported.](../images/openshift-compliance/1796029418603-648665434.png)

*A rule failing everywhere is a missing baseline. A rule failing on one cluster is drift.*

| Situation | Where to fix it | Example |
|---|---|---|
| Fails on every cluster | A governance policy on enforce, kept in Git | Set an OAuth token max age on all clusters |
| Fails on one or two clusters | Find who changed it, fix it, then add a policy so it stays fixed | kubeadmin secret left on a cluster built in a hurry |
| Rule does not apply to you | A TailoredProfile with a written rationale | Audit logs shipped by another approved tool |
| Node level rule | Review the ComplianceRemediation, then apply it with MachineConfig pools paused | Kubelet protect kernel defaults |

After a fix, trigger a rescan instead of waiting for 1 AM. On the managed cluster, annotate the scan with `oc annotate compliancescans/ocp4-pci-dss compliance.openshift.io/rescan= -n openshift-compliance`. The results policy turns Compliant within minutes of the scan finishing.

---

## 7. Evidence the Assessor Accepts

Assessors want proof over time, not one good morning. Because the results policy is evaluated after every scan, its history on the hub already shows when each cluster was compliant. A small script exports the current state into a dated CSV, and a scheduled job can run it every day into an evidence bucket.

```bash
#!/usr/bin/env bash
set -euo pipefail
ns="policies"
out="pci-evidence-$(date +%Y-%m-%d).csv"
echo "policy,cluster,status" > "$out"
for policy in policy-compliance-operator policy-pci-dss-scan policy-pci-dss-results; do
  oc get policy "$policy" -n "$ns" \
    -o jsonpath='{range .status.status[*]}{.clustername}{","}{.compliant}{"\n"}{end}' |
    sed "s/^/$policy,/" >> "$out"
done
echo "Wrote $(($(wc -l < "$out") - 1)) rows to $out"
```

*pci-evidence.sh: one row per policy and cluster, written to a file named with today's date. Run on the hub.*

```plaintext
Wrote 27 rows to pci-evidence-2026-11-30.csv
```

Three policies across nine clusters give 27 rows. Pair the CSV with the profile names, the policy YAML from Git and the list of tailored rules with their rationale, and the assessor can trace every requirement to a control that runs daily.

---

## 8. Aadhya's Audit, Done Properly

1. **One PolicySet:** install, scan and results policies were grouped as `pci-baseline` and placed on all nine clusters.
2. **First run:** the results policy was NonCompliant everywhere, with 212 FAIL results across the fleet.
3. **Fleet fixes:** 11 rules failed on every cluster, so they became governance policies on enforce, tested on the three test clusters first.
4. **Local fixes:** the remaining failures were drift on two older clusters, fixed by hand and then covered by policies.
5. **Exceptions:** 9 rules covered by other tools went into a TailoredProfile with ticket numbers as rationale.
6. **Evidence:** the CSV export ran every night for the four months before the assessment.

The assessment took two days. The assessor sampled six requirements, Aadhya showed the policy history and the dated CSVs, and the report came back with zero findings on the OpenShift clusters.

> 💡 **What changed**
> 
> The scanner was the same Compliance Operator as last year. What changed was that the hub drove it. Every cluster ran the same profiles on the same schedule, and one policy turned hundreds of results into a single answer per cluster.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: a scan proves the state on one night; daily scans and history prove it over time.
- Reality: profiles always need tailoring, with every disabled rule explained.
- Reality: compliance tools help an assessment; people still review and sign it.
- Reality: inform on the results policy keeps risky node changes under human review.

**❌ Cons**

- Myth: one clean scan before the audit is enough evidence.
- Myth: a good cluster passes every rule in a profile out of the box.
- Myth: installing the Compliance Operator makes you PCI DSS certified.
- Myth: set every compliance policy to enforce and failures fix themselves.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Different profiles on different clusters | Results cannot be compared and gaps hide | Create the ScanSettingBinding from one policy |
| Applying node remediations to all clusters at once | Many nodes reboot together across the fleet | Test on one cluster, pause pools, roll out in waves |
| Disabling rules without a rationale | The assessor treats it as an unexplained gap | Use a TailoredProfile with a ticket in the rationale |
| Forgetting the platform or node profile | Half of the benchmark is never checked | Bind both ocp4 and ocp4 node profiles |
| Checking results only before the audit | Months of drift go unnoticed | Alert on the results policy every day |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you run compliance scans across many clusters? | ACM policies install the operator, create the same ScanSettingBinding, and a results policy reports FAIL results |
| How does a FAIL on a cluster show up on the hub? | A mustnothave template on ComplianceCheckResults labelled FAIL makes the policy NonCompliant |
| Governance policy versus compliance scan? | Own rules checked continuously versus benchmark profiles scanned on a schedule |
| A rule fails on only one cluster. What do you do? | Treat it as drift, find the change, fix it, then add a policy so it stays fixed |
| What evidence do assessors want? | Proof over time: policy history, dated exports, profiles, tailoring rationale |

#### A weak answer and a strong one

> We run the Compliance Operator on our clusters and fix whatever fails before the audit.

> From the ACM hub, a PolicySet installs the Compliance Operator with an OperatorPolicy, creates the same PCI DSS ScanSettingBinding on all nine clusters, and a results policy with mustnothave on FAIL check results reports each cluster. Rules failing everywhere become enforce policies; single cluster failures are drift. We export the state daily, which took our last assessment from three weeks to two days.

The strong answer shows the mechanism, separates fleet fixes from drift, and talks about evidence over time, which is what assessors actually check.

---

## 11. Try This Today

You can practise the scanning half for free on Red Hat OpenShift Local, which needs a no cost Red Hat Developer account and a laptop with at least 4 CPU cores and 16 GB of RAM to spare.

- **Start a cluster:** install OpenShift Local, run `crc config set memory 14336`, then `crc setup` and `crc start`.
- **Install the operator:** apply the namespace and Subscription from the install policy above, without the Policy wrapper.
- **Scan:** apply a ScanSettingBinding for `ocp4-cis` and watch `oc get compliancesuites -n openshift-compliance` until the phase is DONE.
- **Think like the hub:** run `oc get compliancecheckresults -n openshift-compliance -l compliance.openshift.io/check-status=FAIL`. That list is exactly what the results policy would report as NonCompliant.

---

## 12. Key Takeaways

- Fleet compliance uses ACM policies to install the Compliance Operator, run the same scans and report results from every cluster.
- A results policy with mustnothave on FAIL check results turns hundreds of rules into one state per cluster.
- Keep the results policy on inform and review node remediations before rolling them out in waves.
- Rules failing everywhere need a fleet baseline; rules failing on one cluster are drift.
- Assessors want evidence over time: daily scans, policy history, dated exports and explained tailoring.
- Next up is **Control-plane HA**, which starts the High Availability module by showing how three control plane nodes and etcd quorum keep the API up when a node fails.
