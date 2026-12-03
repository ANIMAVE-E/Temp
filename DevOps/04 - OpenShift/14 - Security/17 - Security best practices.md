# Security best practices

*OpenShift › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-security-best-practices

Prisha ran the platform team at a health tech company in Pune that stored lab reports for 180 hospitals. Their OpenShift 4 cluster had 3 control plane nodes, 9 workers and 42 projects. Everything worked. Then a large hospital chain asked for a security audit before signing a contract worth ₹2.4 crore a year, and the auditor gave the team 14 days.

Prisha spent the first evening poking around and did not like what turned up. The `kubeadmin` secret still existed eight months after install. Eleven service accounts could use the `anyuid` SCC because someone had copied a fix from a forum. Not one project had a NetworkPolicy, so the reporting UI could talk straight to the billing database. A trial scan with the Compliance Operator showed 63 failed CIS checks. None of this had caused an incident yet, which is exactly why nobody had looked.

![Map of this topic. A black header node, Security best practices, points to six parts: lock down access with kubeadmin, identity providers and RBAC. Harden workloads with restricted-v2 and securityContext. Isolate the network with default deny policies. Images and secrets with trusted registries and encryption. Prove it with Compliance Operator scans. And interview questions, what they really ask.](../images/openshift-security-best-practices/1796024346778-537548015.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Security Best Practices Mean on OpenShift

> 💡 **In one line**
> 
> OpenShift security best practices are a short list of habits, applied in layers, that limit who can reach the cluster, what workloads may do, what they can talk to and what data they can read, and that leave evidence an auditor can check.

OpenShift is secure by default in many ways. Pods run with a random high UID under the `restricted-v2` SCC, SELinux is enforcing on every RHCOS node, and the platform ships with OAuth and RBAC switched on. But defaults only protect you until someone grants an exception, and exceptions pile up quietly over months.

The best practices in this lesson are not new features. They pull together everything from this security module, SCCs, capabilities, SELinux, seccomp, secrets, service accounts and image security, into one checklist you can apply to a real cluster and defend in an audit.

---

## 2. Defence in Layers

No single control stops every attack. A stolen token is blocked by RBAC, a container breakout is blocked by SELinux and a non root UID, and a compromised pod is contained by NetworkPolicy. Each layer covers the gaps in the one before it.

![Six security layers in three rows of two. First row: who gets in, covered by identity providers, RBAC and no kubeadmin, then what may run, covered by SCC and pod security, highlighted in yellow. Second row: how it runs, non root, SELinux and seccomp, then who it talks to, NetworkPolicy with default deny. Third row: what it stores, etcd encryption and secrets, highlighted in yellow. Finally evidence, audit logs and compliance scans, shown as the black outcome node.](../images/openshift-security-best-practices/1796024347637-264745654.png)

*Each layer assumes the one before it might fail.*

| Layer | Practice | How to check it |
|---|---|---|
| Access | Real identity provider, kubeadmin removed, least privilege RBAC | `oc get secret kubeadmin -n kube-system`, `oc adm policy who-can` |
| Admission | Workloads stay on restricted-v2, no blanket anyuid or privileged | SCC annotation on every pod |
| Runtime | Non root, no privilege escalation, capabilities dropped, seccomp RuntimeDefault | securityContext in each Deployment |
| Network | Default deny per project, explicit allow rules | `oc get networkpolicy -A` |
| Data | etcd encryption on, secrets kept out of Git | Encrypted condition on the API servers |
| Evidence | Audit logging and scheduled compliance scans | ComplianceCheckResults with FAIL status |

---

## 3. Lock Down Access First

Access mistakes are the cheapest to fix and the most expensive to ignore. Start with three checks.

#### Remove kubeadmin

The installer creates `kubeadmin` as a temporary login. Its password sits in a secret, and anyone who finds the install folder can use it. Once a real identity provider works and a named person has `cluster-admin`, remove it.

```bash
oc adm policy add-cluster-role-to-user cluster-admin prisha.k
oc login -u prisha.k https://api.prod.example.com:6443
oc delete secret kubeadmin -n kube-system
```

*Grant cluster-admin to a real user, prove that login works, and only then delete the kubeadmin secret. Doing it in the wrong order can lock you out.*

#### Find who can do dangerous things

```bash
oc adm policy who-can use scc anyuid
```

*`who-can` lists every user, group and service account allowed a verb on a resource.*

On Prisha's cluster the output looked like this; your names will differ.

```plaintext
resourceaccessreviewresponse.authorization.openshift.io/<unknown>

Namespace: default
Verb:      use
Resource:  securitycontextconstraints.security.openshift.io

Users:  system:admin
        system:serviceaccount:billing:default
        system:serviceaccount:reports:legacy-pdf
        system:serviceaccount:reports:default
Groups: system:cluster-admins
        system:masters
```

Two `default` service accounts holding `anyuid` is a red flag, because every pod in those projects that does not name a service account inherits it.

#### Stop anyone creating projects

By default every authenticated user can create projects. On a shared production cluster that is usually not wanted. Remove the subjects from the `self-provisioners` binding and stop the cluster from restoring them.

```bash
oc patch clusterrolebinding.rbac self-provisioners -p '{"subjects": null}'
oc patch clusterrolebinding.rbac self-provisioners -p '{"metadata": {"annotations": {"rbac.authorization.kubernetes.io/autoupdate": "false"}}}'
```

---

## 4. Harden Every Workload

The goal is simple: every application pod runs under `restricted-v2`. To find exceptions, print the SCC that admitted each pod. OpenShift records it in the `openshift.io/scc` annotation.

```bash
oc get pods -A --no-headers -o custom-columns='NS:.metadata.namespace,POD:.metadata.name,SCC:.metadata.annotations.openshift\.io/scc' | grep -v '^openshift' | grep -v restricted-v2
```

```plaintext
billing     invoice-api-7d9c6b5f4-x2kqp     anyuid
reports     pdf-render-5f8b9c7d6-9wl4t      anyuid
reports     report-ui-6c4d8f7b9-hm2rs       anyuid
infra-tools node-exporter-extra-q8z7m     privileged
```

For each one, ask why. Usually the image was built to run as root or to write to `/var/run`. Fix the image, then write the Deployment so it would pass even the strictest policy.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: invoice-api
  namespace: billing
spec:
  replicas: 3
  selector:
    matchLabels:
      app: invoice-api
  template:
    metadata:
      labels:
        app: invoice-api
    spec:
      serviceAccountName: invoice-api
      automountServiceAccountToken: false
      securityContext:
        runAsNonRoot: true
        seccompProfile:
          type: RuntimeDefault
      containers:
        - name: api
          image: quay.io/medlabs/invoice-api:2.8.1
          ports:
            - containerPort: 8080
          securityContext:
            allowPrivilegeEscalation: false
            readOnlyRootFilesystem: true
            capabilities:
              drop:
                - ALL
          resources:
            requests:
              cpu: 100m
              memory: 256Mi
            limits:
              memory: 512Mi
          volumeMounts:
            - name: tmp
              mountPath: /tmp
      volumes:
        - name: tmp
          emptyDir: {}
```

*No runAsUser is set, so OpenShift picks a UID from the project range. The writable /tmp volume lets a read only root filesystem work.*

- **Dedicated service account:** each app gets its own, so an SCC or role granted to it never leaks to other pods.
- **automountServiceAccountToken: false:** most apps never call the Kubernetes API, so they should not carry a token an attacker could steal.
- **allowPrivilegeEscalation: false and drop ALL:** removes setuid tricks and every Linux capability the app does not need.
- **readOnlyRootFilesystem:** an attacker who gets a shell cannot drop tools into the image.

> **Note**
> 
> If an app truly needs an extra permission, create a custom SCC with only that permission and grant it to that one service account through a Role. Never add anyuid or privileged to a default service account.

---

## 5. Isolate the Network

Out of the box, any pod can reach any other pod in the cluster. Give every project a default deny rule, then open only what is needed. With OVN-Kubernetes, the router pods live in a namespace that carries the `policy-group.network.openshift.io/ingress` label, so you can allow Route traffic by that label.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-all
  namespace: billing
spec:
  podSelector: {}
  policyTypes:
    - Ingress
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-same-namespace
  namespace: billing
spec:
  podSelector: {}
  ingress:
    - from:
        - podSelector: {}
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-from-router
  namespace: billing
spec:
  podSelector:
    matchLabels:
      app: invoice-api
  ingress:
    - from:
        - namespaceSelector:
            matchLabels:
              policy-group.network.openshift.io/ingress: ""
```

*Three policies: deny everything, allow pods in the same project, and allow the OpenShift router to reach the API pods.*

Put these policies in the project template so every new project starts locked down. You will learn templates and egress rules in the networking module.

---

## 6. Images, Secrets and Data at Rest

#### Pull only from registries you trust

The cluster wide image config can restrict which registries pods may pull from. Anything else fails at pull time.

```yaml
apiVersion: config.openshift.io/v1
kind: Image
metadata:
  name: cluster
spec:
  registrySources:
    allowedRegistries:
      - quay.io/medlabs
      - registry.redhat.io
      - quay.io/openshift-release-dev
      - image-registry.openshift-image-registry.svc:5000
```

*Keep the Red Hat release registries in the list, or cluster updates and operators will fail to pull.*

#### Encrypt etcd

Secrets are only base64 encoded in the API. Turning on etcd encryption means a stolen etcd backup does not expose them.

```bash
oc patch apiserver cluster --type=merge -p '{"spec":{"encryption":{"type":"aescbc"}}}'
oc get openshiftapiserver -o=jsonpath='{range .items[0].status.conditions[?(@.type=="Encrypted")]}{.reason}{"\n"}{.message}{"\n"}'
```

*Encryption runs in the background and can take 20 minutes or more on a busy cluster.*

```plaintext
EncryptionCompleted
All resources encrypted: routes.route.openshift.io
```

Keep secret values out of Git entirely. Store them in a vault and sync them with the External Secrets Operator, and give each app read access only to its own secrets.

---

## 7. Prove It with the Compliance Operator

An auditor does not take your word for anything. The Compliance Operator runs OpenSCAP based scans against profiles such as the CIS OpenShift benchmark and stores the results as cluster objects.

![Compliance loop in three rows of two. First row: a ScanSettingBinding names the ocp4-cis and node profiles, then scan pods run and check the API and every node. Second row: check results come back as PASS, FAIL or MANUAL, then remediations are reviewed and applied, both highlighted in yellow. Third row: a rescan confirms the fix held. The black outcome node is the audit report, the evidence for the auditor.](../images/openshift-security-best-practices/1796024348394-485263313.png)

*Scan, fix, rescan. Run it on a schedule, not once before the audit.*

```yaml
apiVersion: compliance.openshift.io/v1alpha1
kind: ScanSettingBinding
metadata:
  name: cis-weekly
  namespace: openshift-compliance
profiles:
  - name: ocp4-cis
    kind: Profile
    apiGroup: compliance.openshift.io/v1alpha1
  - name: ocp4-cis-node
    kind: Profile
    apiGroup: compliance.openshift.io/v1alpha1
settingsRef:
  name: default
  kind: ScanSetting
  apiGroup: compliance.openshift.io/v1alpha1
```

*The default ScanSetting runs the scans on a daily schedule and keeps the raw results on a persistent volume.*

```bash
oc get compliancecheckresults -n openshift-compliance -l compliance.openshift.io/check-status=FAIL
```

On Prisha's cluster, the first scan returned a long list that started like this:

```plaintext
NAME                                                        STATUS   SEVERITY
ocp4-cis-api-server-encryption-provider-cipher              FAIL     medium
ocp4-cis-audit-profile-set                                  FAIL     medium
ocp4-cis-configure-network-policies-namespaces              FAIL     high
ocp4-cis-kubeadmin-removed                                  FAIL     medium
ocp4-cis-node-master-kubelet-enable-protect-kernel-sysctl   FAIL     medium
```

> 💡 **Read the names**
> 
> Every failed check name tells you what to fix. kubeadmin-removed, configure-network-policies-namespaces and encryption-provider-cipher map directly to sections 3, 5 and 6 of this lesson. The scan is a to do list, not a judgement.

---

## 8. Prisha's Fourteen Days

With a plan in place, the audit stopped feeling impossible. Prisha's team worked in this order so the riskiest gaps closed first.

1. **Day 1:** connect the company SSO as the identity provider, grant cluster-admin to two named engineers, delete `kubeadmin`.
2. **Day 2:** run `who-can use scc anyuid` and `privileged`, remove every grant on a `default` service account.
3. **Days 3 to 6:** rebuild the three root images to run as any UID, add the hardened securityContext, move all apps back to `restricted-v2`.
4. **Days 7 to 8:** add default deny and allow rules to all 42 projects and to the project template.
5. **Day 9:** turn on etcd encryption, set the audit log profile, restrict image registries.
6. **Days 10 to 13:** install the Compliance Operator, review each remediation, apply the safe ones, rescan.
7. **Day 14:** export the scan results and the change log for the auditor.

The final scan showed 7 failed checks instead of 63, each with a written reason and a date to close it. The auditor signed off, the hospital chain signed the contract, and the weekly scan now posts its failure count to the team channel every Monday.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Granting anyuid to the default service account | Every pod in the project can run as root | Grant a narrow SCC to one dedicated service account |
| Deleting kubeadmin before testing the IdP | Nobody can log in as an admin | Grant cluster-admin to a real user and log in first |
| Default deny with no router allow rule | Every Route returns 503 | Add an allow rule for the ingress policy group |
| Leaving Red Hat registries out of allowedRegistries | Updates and operators fail to pull images | Include registry.redhat.io and the release registry |
| Applying every compliance remediation at once | Node reboots and broken settings in production | Review each one and apply in small batches |

---

## 10. Common Myths

**✅ Pros**

- Reality: OpenShift defaults are strong, but exceptions granted over months quietly undo them.
- Reality: least privilege RBAC and NetworkPolicy matter even inside a private VPC.
- Reality: most images can run as an arbitrary UID with small Dockerfile changes.
- Reality: continuous scans catch drift that a one time audit misses.

**❌ Cons**

- Myth: OpenShift is secure out of the box, so nothing else is needed.
- Myth: the cluster is internal, so network isolation is overkill.
- Myth: some apps simply must run as root.
- Myth: passing one audit means the cluster stays compliant.

---

## 11. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How would you harden a new OpenShift cluster? | IdP, remove kubeadmin, restricted-v2, NetworkPolicy, etcd encryption, compliance scans |
| A vendor app insists on anyuid. What do you do? | Dedicated service account, custom minimal SCC through a Role, push the vendor for a non root image |
| How do you find pods running with risky SCCs? | Read the openshift.io/scc annotation across all pods |
| Why turn on etcd encryption if etcd is on private nodes? | Backups and disk snapshots leave the nodes; secrets are only base64 |
| How do you prove compliance to an auditor? | Compliance Operator with CIS profiles, scheduled scans, results and remediations as evidence |

#### A weak answer and a strong one

> I would make sure RBAC is configured and use SCCs so the cluster is secure.

> I work in layers. First access: a real IdP, kubeadmin removed, and who-can checks for anyuid and privileged. Then workloads stay on restricted-v2 with dropped capabilities and seccomp. Each project gets default deny NetworkPolicies, etcd encryption is on, and registries are restricted. Finally the Compliance Operator runs the CIS profile weekly. On my last cluster that took failed checks from 63 to 7.

The strong answer is ordered, names real controls and ends with a measurable result, which is what interviewers want to hear.

---

## 12. Try This Today and Key Takeaways

Install OpenShift Local (formerly CodeReady Containers) on a laptop with 16 GB RAM. The pull secret comes free with a Red Hat developer account. Then try this in about 45 minutes:

- **Audit SCCs:** deploy any sample app, then run the custom-columns command from section 4 and note which SCC admitted it.
- **Break and fix:** deploy an image that needs root, watch it fail under restricted-v2, then rebuild it to run as any UID.
- **Lock the network:** apply the three NetworkPolicies from section 5 to a project and confirm the Route still works.
- **Check access:** run `oc adm policy who-can use scc privileged` and explain each subject in the output.

#### Key Takeaways

- Security on OpenShift is layered: access, admission, runtime, network, data and evidence.
- Remove kubeadmin only after a real identity provider and a named cluster-admin are working.
- Keep every app on restricted-v2 with a dedicated service account and a hardened securityContext.
- Give every project default deny NetworkPolicies and allow the router explicitly.
- Use the Compliance Operator on a schedule to find drift and to give auditors evidence.
- Next up is **Authentication**, which explains how the OpenShift OAuth server logs users in and issues the tokens that every one of these controls depends on.
