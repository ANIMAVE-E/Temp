# CIS benchmarks

*OpenShift › Security & Compliance Advanced*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cis-benchmarks

Aarav was the only DevOps engineer at a healthtech SaaS company in Hyderabad. The product, a patient portal and billing system, ran on a three node OpenShift cluster with 22 namespaces. A large hospital chain was ready to sign a contract worth ₹1.2 crore a year, and then its security team sent a questionnaire. Question 14 read: *Is your container platform hardened to the CIS benchmark? Attach the latest assessment.*

Aarav downloaded the CIS benchmark for OpenShift and found a PDF of a few hundred pages with more than a hundred recommendations. Some were marked Automated, some Manual, some Level 1, a few Level 2. A rough first look was worrying: etcd data was not encrypted, an old binding gave `cluster-admin` to a group of 14 developers, the `kubeadmin` user still existed, and 9 application namespaces had no NetworkPolicy at all. The hospital wanted the answer in three weeks.

![Map of this topic. A black header node, CIS benchmarks, points to six parts: what a benchmark is, a consensus hardening guide. Checking by hand, oc, jq and a script. Inside the document, sections and levels. Fixing and exceptions, encryption and policies. Benchmarks per platform, RHEL, Kubernetes and OpenShift. Interview questions, what they really ask.](../images/openshift-cis-benchmarks/1796022950824-270692809.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a CIS Benchmark Is

> 💡 **In one line**
> 
> A CIS benchmark is a free, consensus based hardening guide from the Center for Internet Security that lists specific configuration settings for one product, such as RHEL 9, Kubernetes or OpenShift, with steps to check each setting and steps to fix it.

The Center for Internet Security is a non profit. Each benchmark is written and reviewed by a community of security professionals, vendors and practitioners, and new versions follow new product releases. The PDFs are free to download for non commercial use after a short registration on the CIS website.

A benchmark is not a law and not a certification on its own. It is a precise checklist that customers, auditors and other frameworks point to. When a customer asks whether your platform is "CIS hardened", they want evidence that you checked these recommendations and either passed them or have a documented reason why not.

---

## 2. Inside the Document

Every benchmark follows the same shape, so once you can read one, you can read them all.

![Structure of a benchmark from top to bottom: the CIS OpenShift Benchmark, one PDF per product, in black. It is divided into sections: control plane, etcd, nodes and policies. Each section holds recommendations, highlighted in yellow, each a single hardening rule. Every recommendation has three attributes side by side: Level 1 or 2, how strict. Automated or Manual, whether a tool can check it. Audit and Remediation, how to check and fix. All three lead to evidence, in black: pass, fix or exception.](../images/openshift-cis-benchmarks/1796022951577-637436747.png)

*A benchmark is a tree: sections, then recommendations, each with a level, a check type and audit plus remediation steps.*

The OpenShift benchmark follows the layout of the Kubernetes one, adjusted for how OpenShift runs its control plane through operators.

| Section area | What it covers | Example recommendation |
|---|---|---|
| Control plane components | API server, controller manager, scheduler settings and file permissions | API server pod spec file permissions are 600 or stricter |
| etcd | Data store settings and certificates | etcd uses TLS between members |
| Control plane configuration | Authentication and audit logging | An audit policy is in place |
| Worker nodes | Kubelet settings and node file permissions | Kubelet does not allow anonymous requests |
| Policies | RBAC, security context constraints, network policies, secrets | cluster-admin is used only where needed |

#### Levels and check types

- **Level 1:** practical settings with little impact on normal use. Most teams aim to pass all of these.
- **Level 2:** defence in depth for high security environments. They may cost performance or features, so you choose them deliberately.
- **Automated:** the check can be scripted and gives a clear pass or fail. Older versions called this Scored.
- **Manual:** needs human judgement, such as whether a ClusterRoleBinding is really necessary.

Each recommendation also has a Description, a Rationale, an Impact note, the Audit procedure, the Remediation steps and the Default value. Read the Impact line before you fix anything.

---

## 3. Benchmarks for Each Platform

There is no single "CIS benchmark for the cloud". You pick the one that matches each layer you run.

| Layer you run | Benchmark to use | Common way to check it |
|---|---|---|
| RHEL 9 VMs | CIS Red Hat Enterprise Linux 9 Benchmark | OpenSCAP with the CIS profile |
| Upstream Kubernetes | CIS Kubernetes Benchmark | kube-bench from Aqua Security |
| OpenShift 4 | CIS Red Hat OpenShift Container Platform Benchmark | Compliance Operator, ocp4-cis and ocp4-cis-node |
| Amazon EKS | CIS Amazon EKS Benchmark | kube-bench with the EKS target |
| Docker hosts | CIS Docker Benchmark | docker-bench-security |

> **Note**
> 
> Do not run a generic Kubernetes checker against OpenShift and trust the result. OpenShift keeps control plane files in different paths and manages settings through operators, so a Kubernetes check can report false failures. Use the OpenShift benchmark and the Compliance Operator profiles built for it.

---

## 4. Checking the Big Items by Hand

Before setting up full automated scans, Aarav wanted a five minute view of the riskiest items. Every command here is read only.

```bash
#!/usr/bin/env bash
set -euo pipefail

echo "== etcd encryption =="
enc=$(oc get apiserver cluster -o jsonpath='{.spec.encryption.type}')
echo "type: ${enc:-not set}"

echo "== API audit profile =="
oc get apiserver cluster -o jsonpath='{.spec.audit.profile}{"\n"}'

echo "== kubeadmin secret =="
if oc get secret kubeadmin -n kube-system >/dev/null 2>&1; then
  echo "present"
else
  echo "removed"
fi

echo "== cluster-admin bindings =="
oc get clusterrolebindings -o json |
  jq -r '.items[] | select(.roleRef.name == "cluster-admin")
    | .metadata.name + " -> " + ([.subjects[]?.name] | join(","))'

echo "== app namespaces with no NetworkPolicy =="
for ns in $(oc get ns -o jsonpath='{.items[*].metadata.name}'); do
  case "$ns" in
    openshift*|kube-*|default) continue ;;
  esac
  count=$(oc get networkpolicy -n "$ns" --no-headers 2>/dev/null | wc -l)
  if [ "$count" -eq 0 ]; then
    echo "$ns"
  fi
done
```

*cis-quick-audit.sh: encryption, audit profile, kubeadmin, cluster-admin bindings and namespaces without NetworkPolicy. Needs oc and jq and a cluster-admin login.*

```plaintext
== etcd encryption ==
type: not set
== API audit profile ==
Default
== kubeadmin secret ==
present
== cluster-admin bindings ==
cluster-admin -> system:masters
cluster-admins -> system:cluster-admins,system:admin
dev-admin-legacy -> all-developers
== app namespaces with no NetworkPolicy ==
billing
claims
doctor-app
lab-reports
notifications
patient-portal
payments
reports
scheduler
```

This is how the output looked on Aarav's cluster; yours will differ. The first two `cluster-admin` bindings are created by OpenShift itself. `dev-admin-legacy` was the problem: a group of 14 developers with full control of the cluster.

#### Checking one node file the way the benchmark says

```bash
oc debug node/master-0 -- chroot /host stat -c '%a %U:%G' /etc/kubernetes/manifests/kube-apiserver-pod.yaml
```

*Start a debug pod on a control plane node and check the API server pod spec file permissions.*

```plaintext
Starting pod/master-0-debug-7xq2l ...
To use host binaries, run `chroot /host`
600 root:root

Removing debug pod ...
```

600 owned by root passes. Doing this for every file on every node by hand is exactly the work the Compliance Operator automates, which is why the hand check is only for a first look.

---

## 5. Fixing the Findings

#### Encrypt etcd and raise the audit level

In OpenShift you do not edit API server flags. You change the cluster `APIServer` resource and the operators roll it out.

```yaml
apiVersion: config.openshift.io/v1
kind: APIServer
metadata:
  name: cluster
spec:
  encryption:
    type: aescbc
  audit:
    profile: WriteRequestBodies
```

*apiserver.yaml: the fields to set on the cluster APIServer object, kept in Git for GitOps.*

```bash
oc patch apiserver cluster --type merge -p '{"spec":{"encryption":{"type":"aescbc"},"audit":{"profile":"WriteRequestBodies"}}}'
oc get kubeapiserver -o jsonpath='{range .items[0].status.conditions[?(@.type=="Encrypted")]}{.reason}{"\n"}{.message}{"\n"}{end}'
```

*Turn on AES-CBC encryption and request body logging for writes, then check the encryption status.*

```plaintext
apiserver.config.openshift.io/cluster patched
EncryptionCompleted
All resources encrypted: secrets, configmaps
```

Encryption can take 20 minutes or more on a busy cluster while existing data is rewritten. Until then the reason shows `EncryptionInProgress`. Newer releases also accept `aesgcm`.

#### Default deny for application namespaces

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-ingress
  namespace: patient-portal
spec:
  podSelector: {}
  policyTypes:
    - Ingress
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-from-router
  namespace: patient-portal
spec:
  podSelector: {}
  policyTypes:
    - Ingress
  ingress:
    - from:
        - namespaceSelector:
            matchLabels:
              policy-group.network.openshift.io/ingress: ""
```

*deny.yaml: block all ingress in patient-portal, then allow traffic from the OpenShift router.*

Aarav added this pair plus specific allow rules to each of the 9 namespaces, then removed `dev-admin-legacy` and gave developers the `admin` role only inside their own namespaces. After setting up an identity provider and a new cluster admin user, the team deleted the `kubeadmin` secret.

---

## 6. From Checklist to Process

A one time clean result fades in weeks. A benchmark only helps when it becomes a loop.

![Workflow in two rows. First row: pick the benchmark per platform. Automated checks with the Compliance Operator, highlighted in yellow. Manual items such as RBAC, SCC and policies. Second row: fix or document an exception with a reason. Rescan nightly to catch drift early, highlighted in yellow. Report, in black, for the customer or auditor.](../images/openshift-cis-benchmarks/1796022952422-741718454.png)

*Treat CIS as a repeating cycle, not a one time project.*

1. **Pick the right benchmark** for each layer: OpenShift for the cluster, RHEL for any VMs around it.
2. **Automate what can be automated** with `ocp4-cis` and `ocp4-cis-node` scans every night.
3. **Answer every Manual item** in a short document with who checked it and when.
4. **Fix Level 1 failures first**, then decide on each Level 2 item based on impact.
5. **Write exceptions down** with a reason, an owner and a review date.
6. **Rescan and report** monthly, so the evidence is never older than a few weeks.

> 💡 **What changed**
> 
> The cluster and the apps were the same. What changed was that every risky setting from the first script now had either a fix or a written reason, and nightly scans proved it stayed that way. Aarav attached the scan summary, the manual answers and the exception list to question 14, and the hospital's security team signed off in one review round. The ₹1.2 crore contract went ahead.

---

## 7. Common Myths

**✅ Pros**

- Reality: CIS benchmarks are voluntary guidance that customers and auditors often ask for.
- Reality: a documented exception with a reason is a normal, accepted result.
- Reality: OpenShift has its own benchmark and its own scanning profiles.
- Reality: drift returns within weeks unless scans run on a schedule.

**❌ Cons**

- Myth: CIS compliance is a legal requirement in India.
- Myth: you must pass 100% of recommendations or you fail.
- Myth: the Kubernetes benchmark and kube-bench are fine for OpenShift.
- Myth: one clean scan before the audit is enough.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Fixing Level 2 items blindly | Features break, apps fail after the change | Read the Impact line, test in a lower environment |
| Editing control plane files directly | Operators overwrite the change | Change the cluster config resources like APIServer |
| Skipping Manual recommendations | The report has obvious gaps | Answer each one in writing with a date |
| Deleting kubeadmin before adding an identity provider | Nobody can log in as admin | Configure IdP and a new admin first |
| Default deny without a router rule | Routes stop working for users | Allow the ingress policy group label |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a CIS benchmark? | Consensus hardening guide per product, with audit and remediation steps |
| Level 1 versus Level 2? | Level 1 practical and low impact; Level 2 defence in depth with possible cost |
| Automated versus Manual? | Scriptable pass or fail versus human judgement |
| How do you check CIS on OpenShift? | Compliance Operator with ocp4-cis and ocp4-cis-node, plus manual answers |
| A rule breaks your app. What now? | Documented exception with reason, owner and review date |

#### A weak answer and a strong one

> CIS is a security standard, and we used a tool to make our cluster compliant.

> CIS benchmarks are product specific hardening guides. For OpenShift we used the CIS OpenShift benchmark, ran ocp4-cis and ocp4-cis-node through the Compliance Operator every night, and kept a short document for the Manual items. Our first pass found unencrypted etcd, a legacy cluster-admin binding and namespaces without NetworkPolicy. We fixed those through the APIServer resource and default deny policies, and wrote two exceptions with reasons and review dates.

The strong answer names the right benchmark, shows how automated and manual parts were handled and gives real findings with fixes.

---

## 10. Try This Today

- **Get the document:** register on the CIS website and download the free OpenShift or Kubernetes benchmark PDF. Read one full recommendation in each section.
- **Get a cluster:** use OpenShift Local with a free Red Hat Developer account, or a local Kubernetes cluster with kind if you only want to practise the Kubernetes benchmark.
- **Run the script:** save `cis-quick-audit.sh`, run it, and write down each finding next to the matching recommendation in the PDF.
- **On kind:** run kube-bench as a Job using the `job.yaml` from its GitHub repository and read the results with `kubectl logs`.
- **Fix one:** add a default deny NetworkPolicy to a test namespace and confirm the script stops listing it.

---

## 11. Key Takeaways

- A CIS benchmark is a free, consensus based hardening guide for one product, with audit and remediation steps for each recommendation.
- Recommendations are Level 1 or Level 2 and Automated or Manual; read the Impact line before fixing anything.
- Use the benchmark that matches each layer: OpenShift for the cluster, RHEL for VMs, EKS or Kubernetes elsewhere.
- On OpenShift, fix findings through cluster config resources like APIServer, not by editing files on nodes.
- Passing means every item has a fix or a written exception, and scheduled scans keep it true.
- Next up is **PCI-DSS concepts**, which explains the card payment security standard and how its requirements map onto an OpenShift platform.
