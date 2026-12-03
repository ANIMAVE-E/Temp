# SCC

*OpenShift › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-scc

Mira was an SRE at a B2B payments SaaS company in Hyderabad. The platform ran on a six node OpenShift cluster with about 140 pods, and one of the biggest customers was a private bank paying ₹1.8 crore a year. Every quarter the bank sent a security questionnaire. This time it came with a scan report, and one line stood out: 23 pods were running as UID 0, which is root.

Nobody on the team had asked for root. The Deployments did not set `runAsUser: 0`. Mira spent an evening tracing it and found the cause in an old Slack thread. Eight months earlier, a Redis pod in the `billing` namespace would not start, and someone fixed it with one command: `oc adm policy add-scc-to-user anyuid -z default -n billing`. The same fix had been copied into two more namespaces. Redis started, everyone moved on, and from that day every pod in those three namespaces quietly ran with whatever user its image declared. The bank wanted an answer in five working days.

![Map of this topic. A black header node reads SCC and points to six parts. Anatomy of an SCC, the fields you will read. The four strategies, from RunAsAny to MustRunAsRange. Where UIDs come from, namespace annotations. Who can use it, RBAC and the use verb. Mira's audit, 23 pods running as root. And interview questions, what they really ask.](../images/openshift-scc/1796024782752-323717142.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What SCC Means in Daily Work

> 💡 **In one line**
> 
> SCC is the short name for a SecurityContextConstraints object, and in daily OpenShift work it shows up in three places: the SCC objects themselves, the RBAC rules that let a user or service account use them, and the openshift.io/scc annotation that records which one admitted each pod.

The previous topic explained why SCCs exist and how admission picks one. This topic is about working with them by hand: reading an SCC, understanding its strategies, granting and removing access, and auditing a cluster the way Mira had to.

Most SCC problems are not about the SCC object at all. They come from who can use which SCC. In Mira's case the `anyuid` SCC itself was perfectly normal. The problem was that the `default` service account in three namespaces could use it.

> An SCC on its own does nothing. It matters the moment someone is allowed to use it.

---

## 2. Anatomy of an SCC Object

Start by reading the SCC that caused Mira's trouble. Listing and reading SCCs needs cluster level read access, which cluster admins and most platform teams have.

```bash
oc get scc anyuid -o yaml
```

*Prints the full anyuid SCC. Swap the name to read any other SCC.*

On an OpenShift 4.17 cluster the output looks like this, trimmed of metadata annotations, users and groups; your cluster should match closely.

```plaintext
allowHostDirVolumePlugin: false
allowHostIPC: false
allowHostNetwork: false
allowHostPID: false
allowHostPorts: false
allowPrivilegeEscalation: true
allowPrivilegedContainer: false
allowedCapabilities: null
apiVersion: security.openshift.io/v1
defaultAddCapabilities: null
fsGroup:
  type: RunAsAny
kind: SecurityContextConstraints
metadata:
  name: anyuid
priority: 10
readOnlyRootFilesystem: false
requiredDropCapabilities:
- MKNOD
runAsUser:
  type: RunAsAny
seLinuxContext:
  type: MustRunAs
supplementalGroups:
  type: RunAsAny
volumes:
- configMap
- csi
- downwardAPI
- emptyDir
- ephemeral
- persistentVolumeClaim
- projected
- secret
```

- **allow* booleans:** switch host features on or off: host network, host PID and IPC namespaces, host ports, hostPath volumes and privileged containers. anyuid keeps all of them off.
- **runAsUser: RunAsAny:** the key line. The pod may run as any UID, and if the pod does not set one, the container uses the image's USER. For many public images that is root.
- **priority: 10:** puts anyuid ahead of restricted-v2 for anyone who can use both, even when the pod never needed it.
- **requiredDropCapabilities and allowedCapabilities:** capabilities that are always removed, and the ones a pod may add.
- **volumes:** the volume types a pod may mount. hostPath is missing, so anyuid does not allow it.
- **users and groups:** an older way to grant an SCC by listing subjects inside the object. Prefer RBAC instead, covered in Section 5.

---

## 3. The Four Strategies

Four fields, `runAsUser`, `seLinuxContext`, `fsGroup` and `supplementalGroups`, each take a strategy type. The type decides both what is allowed and what default gets filled in.

| Strategy | Used by | What the pod may do | Default when the pod sets nothing |
|---|---|---|---|
| RunAsAny | all four fields | Any value | No value filled; the image decides |
| MustRunAs | runAsUser, seLinuxContext, fsGroup, supplementalGroups | Only the configured value or range | The SCC value, or the first value from the namespace annotation |
| MustRunAsRange | runAsUser | Any UID inside the range | The first UID of the namespace range |
| MustRunAsNonRoot | runAsUser | Any UID except 0 | No value; the image must have a numeric non root USER |

This is why the same image behaves differently under two SCCs. Under `restricted-v2`, runAsUser is `MustRunAsRange`, so the pod gets a UID like 1000720000 even if the image says root. Under `anyuid`, it is `RunAsAny`, so the image's root user goes straight through.

---

## 4. Where UIDs and Labels Come From

The ranges used by `MustRunAs` and `MustRunAsRange` live on the namespace, not on the SCC. When a project is created, OpenShift picks a free block of 10,000 UIDs and a unique SELinux MCS label for it, and writes them as annotations.

![Flow from top to bottom. A black node: project is created with oc new-project billing. A white node: namespace annotations are added for uid-range, mcs and supplemental-groups. A yellow node: the SCC strategy reads them, MustRunAsRange and MustRunAs. A black node at the end: the pod spec is filled with runAsUser, fsGroup and the SELinux level.](../images/openshift-scc/1796024783419-778171379.png)

*The SCC supplies the rule. The namespace supplies the numbers.*

```bash
oc get project billing -o yaml | grep sa.scc
oc get pod redis-0 -n billing -o jsonpath='{.spec.securityContext}{"\n"}{.spec.containers[0].securityContext}{"\n"}'
```

*Read the namespace ranges, then the security context OpenShift filled into a pod admitted by restricted-v2.*

For a pod admitted by restricted-v2 in the billing project the output looks like this; your numbers will differ.

```plaintext
    openshift.io/sa.scc.mcs: s0:c27,c19
    openshift.io/sa.scc.supplemental-groups: 1000720000/10000
    openshift.io/sa.scc.uid-range: 1000720000/10000
{"fsGroup":1000720000,"seLinuxOptions":{"level":"s0:c27,c19"},"seccompProfile":{"type":"RuntimeDefault"}}
{"allowPrivilegeEscalation":false,"capabilities":{"drop":["ALL"]},"runAsNonRoot":true,"runAsUser":1000720000}
```

> **Note**
> 
> Because every project gets its own UID range and MCS label, a process that escapes one project's container still cannot read files labelled for another project. That separation is the quiet benefit of the defaults.

---

## 5. Who Can Use Which SCC

Access to an SCC is RBAC, through the `use` verb on the `securitycontextconstraints` resource. Each default SCC has a matching ClusterRole named `system:openshift:scc:NAME`. The `oc adm policy add-scc-to-user` command simply binds that ClusterRole for you. Writing the RBAC yourself makes it reviewable in Git.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: use-anyuid
  namespace: billing
rules:
  - apiGroups: ["security.openshift.io"]
    resources: ["securitycontextconstraints"]
    resourceNames: ["anyuid"]
    verbs: ["use"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: vendor-agent-anyuid
  namespace: billing
subjects:
  - kind: ServiceAccount
    name: vendor-agent
    namespace: billing
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: use-anyuid
```

*A namespaced Role grants use of one named SCC to one service account in one namespace.*

```bash
oc adm policy who-can use scc anyuid -n billing
oc adm policy remove-scc-from-user anyuid -z default -n billing
```

*who-can lists every subject allowed to use the SCC. remove-scc-from-user undoes add-scc-to-user.*

Before the fix, Mira's cluster showed this, trimmed to the interesting lines.

```plaintext
Namespace: billing
Verb:      use
Resource:  securitycontextconstraints.security.openshift.io

Users:  system:admin
        system:serviceaccount:billing:default

Groups: system:cluster-admins
        system:masters

clusterrole.rbac.authorization.k8s.io/system:openshift:scc:anyuid removed: "default"
```

---

## 6. Mira's Audit, Step by Step

Mira needed two facts for every pod: which SCC admitted it and which UID it really runs as. The first is in the annotation. The second needs a look inside the container. A short script printed both.

```bash
#!/bin/bash
set -euo pipefail
ns="${1:?usage: audit-scc.sh NAMESPACE}"
printf '%-40s %-14s %s\n' POD SCC UID
while read -r pod; do
  scc=$(oc get -n "$ns" "$pod" -o jsonpath='{.metadata.annotations.openshift\.io/scc}')
  uid=$(oc exec -n "$ns" "$pod" -- id -u 2>/dev/null || echo "n/a")
  printf '%-40s %-14s %s\n' "${pod#pod/}" "$scc" "$uid"
done < <(oc get pods -n "$ns" -o name)
```

*audit-scc.sh: run it once per namespace. Pods without the id binary show n/a.*

For the billing namespace it printed this. Every pod used anyuid, and every container user was root.

```plaintext
POD                                      SCC            UID
billing-api-7c9d6b8f4-2kqlx              anyuid         0
billing-api-7c9d6b8f4-x8vtn              anyuid         0
invoice-worker-5f6b9c7d8-mz4pq           anyuid         0
redis-0                                  anyuid         0
vendor-agent-6d7f8c9b5-hq2wd             anyuid         0
```

Then Mira checked what each Deployment would get without anyuid. `scc-review` answers that for a given service account, without touching the live pods.

```bash
oc adm policy scc-review -z default -f billing-api.yaml -n billing
```

```plaintext
RESOURCE                 SERVICE ACCOUNT   ALLOWED BY
Deployment/billing-api   default           anyuid
```

---

## 7. Fixing It Without Breaking Anything

![Two rows of steps. Top row from left to right: find root pods using the annotation and id -u, remove anyuid from the default service account in yellow, then roll in staging and watch crashes. Bottom row from left to right: fix images so group 0 can write, a dedicated service account for real needs only in yellow, and finally pin the SCC with required-scc, in black.](../images/openshift-scc/1796024784069-203127817.png)

*Mira's fix: take the access away first, then repair only what really breaks.*

1. **Reproduce in staging:** remove anyuid from the default service account in the staging copies of all three namespaces and restart every Deployment.
2. **Watch:** 19 of the 23 workloads started under restricted-v2 with no change at all. They never needed root.
3. **Fix images:** three services crashed writing to root owned folders. Their Dockerfiles got `chgrp -R 0` and `chmod -R g=u` on the writable paths.
4. **Replace Redis:** Redis moved to Red Hat's `rhel9/redis-7` image, which is built to run with an arbitrary UID.
5. **Keep one exception:** a vendor monitoring agent truly needed a fixed root user. It got its own `vendor-agent` service account and the Role from Section 5.
6. **Pin it:** the agent's pod template got the annotation `openshift.io/required-scc: anyuid`, and every other Deployment got `restricted-v2`, so a future grant cannot silently change which SCC they use.

> 💡 **Why pin the SCC?**
> 
> Without a pin, the SCC a pod receives depends on everything its user and service account can use, sorted by priority. One extra grant, like the old anyuid command, changes the result for every pod at once. The openshift.io/required-scc annotation, supported in recent OpenShift 4 releases, makes admission use exactly the named SCC or reject the pod, so surprises turn into clear errors.

The production change went out on the fourth day. Mira reran the audit script and sent the bank a one page answer: 139 pods on restricted-v2, one vendor agent on anyuid with a written reason, and the RBAC for it stored in Git. The questionnaire closed with no further findings.

---

## 8. Common Myths

**✅ Pros**

- Reality: anyuid does not make a pod root by itself; it lets the image's USER through, and many images default to root.
- Reality: SCC access is granted through RBAC with the use verb, so it can be reviewed like any other role.
- Reality: UID ranges come from namespace annotations, so the same SCC gives different UIDs in different projects.
- Reality: required-scc turns an accidental SCC change into a clear rejection instead of a silent one.

**❌ Cons**

- Myth: a pod only gets anyuid when it asks to run as root.
- Myth: the only way to grant an SCC is to edit its users field.
- Myth: restricted-v2 always gives every pod the same fixed UID.
- Myth: once a Deployment works, its SCC can never change on its own.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Granting anyuid to the default service account | Every pod in the namespace can switch to anyuid | Grant to a dedicated service account only |
| Editing a default SCC to loosen it | All users of that SCC change, and upgrades can reset it | Create a custom SCC and bind it narrowly |
| Granting with commands nobody records | Nobody remembers why the access exists | Keep Role and RoleBinding YAML in Git |
| Trusting the Deployment YAML to show the UID | The real UID comes from the SCC and the image | Check the pod annotation and run id -u |
| Removing access in production first | Several services crash at once | Remove in staging, fix images, then promote |

---

## 10. Interview Questions on This Topic

Interviewers use SCC questions to see whether a candidate has operated a real OpenShift cluster or only read about it.

| Question | What a strong answer includes |
|---|---|
| What do runAsUser strategies do? | RunAsAny, MustRunAs, MustRunAsRange, MustRunAsNonRoot, and their defaults |
| Where does a pod's UID come from on OpenShift? | The openshift.io/sa.scc.uid-range annotation on the namespace |
| How do you grant an SCC? | RBAC use verb on securitycontextconstraints, or oc adm policy add-scc-to-user |
| How do you find pods running as root? | openshift.io/scc annotation plus id -u inside the container |
| How do you stop SCC drift? | Dedicated service accounts, RBAC in Git, the required-scc annotation |

#### A weak answer and a strong one

> SCC means Security Context Constraints. You use anyuid when a container needs root, and privileged when it needs more.

> An SCC defines strategies such as MustRunAsRange for runAsUser, and the numbers come from the namespace annotations. Access is RBAC with the use verb. I once found 23 root pods because anyuid was granted to default service accounts. I removed it in staging, fixed three images, moved one agent to its own account and pinned SCCs with required-scc.

The strong answer shows how the pieces connect and ends with a cleanup the candidate actually did.

---

## 11. Try This Today

Use OpenShift Local (CRC) on your laptop, which is free with a Red Hat account and gives you admin access.

1. Run `oc get scc`, then read `anyuid` and `restricted-v2` with `-o yaml` and compare the runAsUser and priority lines.
2. Create a project and read its `sa.scc` annotations.
3. Deploy `docker.io/library/redis:7` and run `id -u` inside the pod. Note the UID and the SCC annotation.
4. Grant anyuid to the default service account, delete the pod and check again. The UID should change to 0, the image's default user.
5. Remove the grant with `remove-scc-from-user` and save the audit script from Section 6 for your own clusters.

---

## 12. Key Takeaways

- SCC objects define rules, RBAC decides who can use them, and the openshift.io/scc annotation shows which one won.
- runAsUser strategies decide both the allowed UIDs and the default, and anyuid's RunAsAny lets the image's user through.
- UID ranges and SELinux labels come from annotations on each namespace.
- Grant SCCs to dedicated service accounts with reviewed RBAC, never to the default account.
- Audit with the annotation and id -u, remove access in staging first, and pin SCCs with required-scc.
- Next up is **Restricted SCC**, which goes deep into restricted-v2, the SCC almost every workload should run under, and how to make any app pass it.
