# PCI-DSS concepts

*OpenShift › Security & Compliance Advanced*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-pci-dss-concepts

Diya was the platform engineer at a payment gateway startup in Pune. About 40 microservices ran on one OpenShift cluster of 18 worker nodes, handling close to 2 lakh card transactions a day for small online shops. Then the biggest bank partner sent an email: a Qualified Security Assessor would arrive in six weeks for the PCI DSS assessment, and without a passing report the bank would stop settling payments.

On the first call the assessor asked a simple question. "Which of these 18 nodes can reach the systems that store card numbers?" Diya checked and the honest answer was all of them. The marketing service, the invoice PDF generator and the card vault all shared one flat network. That meant every service, every node and every engineer with cluster access was in scope. A quick trial run of the Compliance Operator showed 61 failed checks. Diya had six weeks to bring that number down and to shrink the scope to something an auditor could actually review.

![Map of this topic. A black header node reads PCI-DSS concepts and points to six parts. What PCI DSS is, 12 card data rules. Compliance Operator, scanning the cluster. Scope and CDE, what gets audited. Logs and evidence, kept for a year. OpenShift controls, network policy, encryption and RBAC. Interview questions, what they really ask.](../images/openshift-pci-dss-concepts/1796022532548-333946324.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What PCI DSS Actually Is

> 💡 **In one line**
> 
> PCI DSS, the Payment Card Industry Data Security Standard, is a set of 12 security requirements that every company storing, processing or transmitting payment card data must meet, checked every year by an assessor or a self assessment.

The standard is owned by the **PCI Security Standards Council**, a body set up by the card brands Visa, Mastercard, American Express, Discover and JCB. The current version is **PCI DSS v4.0.1**. Version 3.2.1 was retired in March 2024, and the newer v4.0 requirements that were marked as future dated became mandatory on 31 March 2025.

PCI DSS is not a law. It is a contract requirement. Your acquiring bank or payment partner makes you follow it, and failing it can mean fines from the card brands or losing the ability to accept cards. In India it sits next to RBI rules such as card on file tokenisation.

| Goal | Requirements | Plain meaning |
|---|---|---|
| Secure network | 1 and 2 | Control network traffic and remove insecure defaults |
| Protect account data | 3 and 4 | Encrypt stored card data and data on the wire |
| Vulnerability management | 5 and 6 | Fight malware and build and patch software securely |
| Access control | 7, 8 and 9 | Least privilege, strong logins with MFA, physical security |
| Monitor and test | 10 and 11 | Log everything, review logs, scan and pen test regularly |
| Security policy | 12 | Written policies, risk assessments, staff training |

---

## 2. The Words Every PCI Conversation Uses

- **PAN:** the Primary Account Number, the 16 digit number on the card. This is the main thing you must protect.
- **Sensitive authentication data:** the CVV, the PIN and the full magnetic stripe or chip data. You may never store this after a payment is authorised, not even encrypted.
- **CDE:** the Cardholder Data Environment: every system, person and process that stores, processes or transmits card data, plus anything connected to it.
- **QSA:** a Qualified Security Assessor, the external auditor certified by the PCI Council.
- **ROC and AOC:** the Report on Compliance the QSA writes, and the Attestation of Compliance you hand to your bank as proof.
- **SAQ:** a Self Assessment Questionnaire that smaller merchants fill in instead of a full QSA audit.
- **Tokenisation:** swapping the real PAN for a random token, so most systems never see the real number.

Which path you take depends on your level. A merchant with more than 6 million Visa transactions a year is Level 1 and needs a QSA. Diya's company was a *service provider* processing cards for other businesses, so the bank asked for a full ROC.

---

## 3. Scope Is the Whole Game

The most important idea in PCI DSS is **scope**. Every requirement applies to every system inside the CDE, so a flat network makes the whole cluster the CDE. Good teams shrink the CDE first.

On OpenShift that means three things: tokenise early so only a small number of services ever see a PAN, put those services in their own namespace on dedicated nodes, and prove with NetworkPolicy that nothing else can reach them.

![Request flow for a segmented payment platform. A customer checkout where the card number is typed flows to the OpenShift router, which uses TLS 1.2 or higher. The router sends card data to the tokeniser, which runs in the payments-cde namespace on its own nodes, highlighted in yellow. The tokeniser stores the card in the card vault, which is encrypted and in scope, shown in black. The router also sends traffic to other apps, shown in grey, which see only tokens. Those other apps hit a NetworkPolicy that blocks any path to the vault.](../images/openshift-pci-dss-concepts/1796022533246-455005755.png)

*Only the tokeniser and the vault see real card numbers. Everything else handles tokens and can be argued out of scope.*

#### Dedicated nodes for the CDE

Label and taint a small set of nodes so only CDE pods land there. Dedicated nodes make the segmentation argument much easier for the assessor.

```bash
oc label node worker-cde-1 worker-cde-2 worker-cde-3 pci=cde
oc adm taint nodes -l pci=cde pci=cde:NoSchedule
oc annotate namespace payments-cde openshift.io/node-selector=pci=cde
```

*The taint keeps other pods off these nodes. The namespace annotation forces every pod in payments-cde onto them. CDE pods also need a matching toleration in their spec.*

#### Default deny, then allow one path

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-all
  namespace: payments-cde
spec:
  podSelector: {}
  policyTypes:
    - Ingress
    - Egress
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-router-to-tokeniser
  namespace: payments-cde
spec:
  podSelector:
    matchLabels:
      app: tokeniser
  policyTypes:
    - Ingress
  ingress:
    - from:
        - namespaceSelector:
            matchLabels:
              policy-group.network.openshift.io/ingress: ""
      ports:
        - protocol: TCP
          port: 8443
```

*The first policy blocks all traffic in and out of the namespace. The second lets only the OpenShift ingress routers reach the tokeniser on port 8443. Egress rules for DNS and the vault are added the same way.*

---

## 4. Mapping the 12 Requirements to OpenShift

OpenShift does not make you compliant, but it gives you a control for most technical requirements. This is the table Diya built for the assessor.

| PCI requirement | OpenShift control | Evidence you show |
|---|---|---|
| 1. Network security controls | NetworkPolicy, EgressFirewall, dedicated nodes | Policy YAML and a failed curl from outside |
| 2. Secure configuration | Compliance Operator profiles, kubeadmin removed | Scan results and remediation history |
| 3. Protect stored data | etcd encryption, tokenisation, external vault | Encrypted condition on the API servers |
| 4. Encrypt in transit | TLS routes, ingress TLS profile, mesh mTLS | Route TLS settings and a TLS scan |
| 6. Secure software | Image scanning, signed images, patched clusters | Scan reports and upgrade history |
| 7 and 8. Access | RBAC, identity provider with MFA | Role bindings and IdP settings |
| 10. Logging | API audit logs, ClusterLogForwarder to a SIEM | Log retention settings and samples |
| 11. Testing | File Integrity Operator, regular vulnerability scans | AIDE reports and scan schedules |

#### Encrypting etcd

Secrets and ConfigMaps live in etcd. By default they are not encrypted at the etcd layer. One patch turns on AES encryption for those resources and for OpenShift resources like routes and OAuth tokens.

```bash
oc patch apiserver cluster --type=merge -p '{"spec":{"encryption":{"type":"aesgcm"}}}'
oc get kubeapiserver -o=jsonpath='{range .items[0].status.conditions[?(@.type=="Encrypted")]}{.reason}{"\n"}{.message}{"\n"}{end}'
```

*The first command starts encryption. The second checks progress. Encrypting all existing data can take 20 minutes or more on a busy cluster.*

```plaintext
EncryptionCompleted
All resources encrypted: secrets, configmaps
```

---

## 5. Scanning With the Compliance Operator

The **Compliance Operator** is a free Red Hat operator from OperatorHub. It runs OpenSCAP checks against the cluster API and against every node, and it ships ready made PCI DSS profiles. Install it into the `openshift-compliance` namespace, then list the profiles.

```bash
oc get profiles.compliance -n openshift-compliance | grep pci
```

```plaintext
ocp4-pci-dss              41d
ocp4-pci-dss-3-2          41d
ocp4-pci-dss-4-0          41d
ocp4-pci-dss-node         41d
ocp4-pci-dss-node-3-2     41d
ocp4-pci-dss-node-4-0     41d
```

The `ocp4` profiles check platform settings through the API. The `node` profiles check files and kernel settings on each node. You need both. A ScanSettingBinding ties profiles to a schedule.

```yaml
apiVersion: compliance.openshift.io/v1alpha1
kind: ScanSettingBinding
metadata:
  name: pci-dss
  namespace: openshift-compliance
profiles:
  - apiGroup: compliance.openshift.io/v1alpha1
    kind: Profile
    name: ocp4-pci-dss-4-0
  - apiGroup: compliance.openshift.io/v1alpha1
    kind: Profile
    name: ocp4-pci-dss-node-4-0
settingsRef:
  apiGroup: compliance.openshift.io/v1alpha1
  kind: ScanSetting
  name: default
```

*The default ScanSetting runs scans daily at 1 AM and keeps three result sets. Apply it with oc apply -f.*

![Compliance Operator flow in two rows. First row: a ScanSettingBinding with the PCI DSS 4.0 profiles creates a ComplianceSuite, which creates the scans and starts scanner pods for platform and node checks, highlighted in yellow. Second row: CheckResults with PASS, FAIL or MANUAL status, highlighted in yellow, lead to remediations that you review and then apply, which lead to a rescan whose evidence becomes the report for the QSA, shown in black.](../images/openshift-pci-dss-concepts/1796022533980-924322104.png)

*One binding produces scans, results, suggested fixes and the evidence an assessor wants.*

After a few minutes the suite finishes. On Diya's cluster the first run looked like this; your counts will differ.

```bash
oc get compliancesuites -n openshift-compliance
oc get compliancecheckresults -n openshift-compliance -l compliance.openshift.io/check-status=FAIL | head -5
```

```plaintext
NAME      PHASE   RESULT
pci-dss   DONE    NON-COMPLIANT
NAME                                                      STATUS   SEVERITY
ocp4-pci-dss-4-0-api-server-encryption-provider-cipher    FAIL     medium
ocp4-pci-dss-4-0-audit-log-forwarding-enabled             FAIL     medium
ocp4-pci-dss-4-0-idp-is-configured                        FAIL     medium
ocp4-pci-dss-4-0-kubeadmin-removed                        FAIL     medium
```

Some failed checks come with a **ComplianceRemediation** object that the operator can apply for you. Review each one before applying, because node remediations create MachineConfigs that reboot nodes.

```bash
oc get complianceremediations -n openshift-compliance
oc patch complianceremediations/ocp4-pci-dss-4-0-api-server-encryption-provider-cipher --type=merge -p '{"spec":{"apply":true}}' -n openshift-compliance
```

> **Note**
> 
> Checks marked MANUAL cannot be tested by a scanner, for example "is MFA enforced at the identity provider". Those need written evidence such as screenshots or policy documents in your audit folder.

---

## 6. Logs the Assessor Will Ask For

Requirement 10 says you must log who did what in the CDE, review logs daily, and keep audit logs for **at least 12 months, with the latest 3 months immediately available**. OpenShift writes API audit logs on the control plane nodes, but they rotate away within days. You must ship them out.

```bash
oc patch apiserver cluster --type=merge -p '{"spec":{"audit":{"profile":"WriteRequestBodies"}}}'
```

*WriteRequestBodies records the body of every create, update and patch. Secrets, routes and OAuth clients are still logged at metadata level only, so passwords do not end up in logs.*

```yaml
apiVersion: observability.openshift.io/v1
kind: ClusterLogForwarder
metadata:
  name: pci-audit
  namespace: openshift-logging
spec:
  serviceAccount:
    name: log-collector
  outputs:
    - name: siem
      type: syslog
      syslog:
        url: tls://siem.payments.internal:6514
        rfc: RFC5424
  pipelines:
    - name: audit-to-siem
      inputRefs:
        - audit
      outputRefs:
        - siem
```

*This uses the Logging 6 API. The audit input covers Kubernetes API, OpenShift API, OAuth and node auditd logs. The SIEM is where the 12 month retention is set.*

---

## 7. Common Myths

**✅ Pros**

- Reality: the Compliance Operator checks technical settings; the QSA still reviews processes, people and evidence.
- Reality: good segmentation and tokenisation can take most services out of scope.
- Reality: compliance is continuous; daily scans and log reviews keep it true all year.
- Reality: encrypting etcd protects secrets on disk, but card data in your own database still needs its own encryption.

**❌ Cons**

- Myth: a clean Compliance Operator scan means you are PCI compliant.
- Myth: if one service touches cards, the whole cluster must be audited forever.
- Myth: once the AOC is signed, you can relax until next year.
- Myth: etcd encryption covers all card data stored on the cluster.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Flat network for every namespace | The whole cluster becomes the CDE | Default deny NetworkPolicy and dedicated CDE nodes |
| Storing CVV in a debug log | Instant failure, this data must never be stored | Mask card data in logs and scan logs for PANs |
| Applying every remediation at once | Many nodes reboot together during business hours | Review remediations and roll them out in a window |
| Keeping audit logs only on the cluster | Logs vanish after rotation, no 12 month history | Forward audit logs to a SIEM with retention set |
| Leaving kubeadmin and shared logins | No individual accountability, fails requirement 8 | Use an identity provider with MFA, then remove kubeadmin |

---

## 9. Diya's Six Weeks, Done Properly

1. **Draw the data flow:** follow a card number from checkout to the bank and list every service that touches it. Only 3 of the 40 did.
2. **Tokenise:** the other 37 services switched to tokens, which took them out of scope.
3. **Segment:** move the 3 services into `payments-cde` on three tainted nodes with default deny policies.
4. **Scan:** run the PCI DSS 4.0 platform and node profiles and sort the 61 failures by severity.
5. **Fix in waves:** etcd encryption, identity provider with MFA, kubeadmin removed, audit log forwarding, then node remediations in a night window.
6. **Collect evidence:** scan reports, policy YAML, SIEM retention settings and written answers for the MANUAL checks.

The last scan before the audit showed 4 failures, all with documented reasons and compensating controls. The QSA reviewed 3 nodes and 3 services instead of 18 and 40, and the bank received its AOC two days early.

> 💡 **What changed**
> 
> Diya did not harden everything. Diya made the card data live in as few places as possible, proved the walls around it with NetworkPolicy and scans, and kept the logs to show it stayed that way.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the CDE? | Systems that store, process or transmit card data, plus anything connected to them |
| How do you reduce PCI scope on OpenShift? | Tokenisation, a dedicated namespace and nodes, default deny NetworkPolicy |
| What does the Compliance Operator do? | Runs OpenSCAP profiles, reports PASS or FAIL, offers remediations |
| How long must audit logs be kept? | At least 12 months, with the latest 3 months immediately available |
| Can you store the CVV encrypted? | No, sensitive authentication data must never be stored after authorisation |

#### A weak answer and a strong one

> We make the cluster PCI compliant by installing the Compliance Operator and fixing what it reports.

> First I shrink scope. Tokenisation keeps real card numbers in a few services, which run in their own namespace on tainted nodes with default deny NetworkPolicy. Then I scan with the ocp4-pci-dss-4-0 and node profiles, fix failures in waves, turn on etcd encryption and forward audit logs to a SIEM with 12 months of retention. The scan covers technical controls; MFA proof and processes go into the evidence folder for the QSA.

---

## 11. Try This Today

You can practise on a free OpenShift Local install (it needs about 9 GB of RAM) or on the Developer Sandbox for the policy parts.

- **Install:** add the Compliance Operator from OperatorHub on OpenShift Local into `openshift-compliance`.
- **Scan:** apply the ScanSettingBinding above and wait for the suite to reach DONE.
- **Read:** list the FAIL results and pick three. For each, write which PCI requirement it supports.
- **Segment:** create a test namespace, apply the default deny policy and confirm a curl from another namespace times out.

---

## 12. Key Takeaways

- PCI DSS v4.0.1 has 12 requirements for anyone handling payment card data, checked yearly.
- Scope decides everything; tokenisation and segmentation keep the CDE small.
- On OpenShift, use dedicated nodes, default deny NetworkPolicy, etcd encryption and an identity provider with MFA.
- The Compliance Operator runs PCI DSS profiles for the platform and nodes, but it does not replace the QSA.
- Audit logs must leave the cluster and be kept for at least 12 months.
- Next up is **FIPS**, which explains how OpenShift runs with FIPS validated cryptography and why regulated customers ask for it.
