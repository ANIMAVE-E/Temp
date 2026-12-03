# Custom SCC

*OpenShift › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-custom-scc

Laksh was a middleware engineer at a private sector bank in Chennai. The home loans team had bought a document management system from a vendor, and it had to go live on the bank's OpenShift cluster in four days. It would store about 12,000 scanned salary slips, sale deeds and KYC files every working day. The vendor shipped one container image, built years ago, and it insisted on running as user ID 1000.

On OpenShift the three replicas went straight into CrashLoopBackOff with `mkdir: cannot create directory '/opt/dms/cache': Permission denied`. The image's folders belonged to UID 1000 with mode 700, but restricted-v2 had started the process as UID 1000700000. The vendor's support engineer said, "Give the service account anyuid or privileged, all our customers do that." The bank's last RBI inspection report had a finding about containers running as root, and the security team had banned anyuid in banking projects. Laksh needed the pods to run as UID 1000, and only UID 1000.

![Map of this topic. A black header node reads Custom SCC and points to six parts in a dashed box. Why build one, one permission and not all. Granting use, a ClusterRole and a RoleBinding. The fields, strategies and flags. Laksh's vendor app, UID 1000 with no root. Writing the YAML, copy restricted-v2. Interview questions, what they really ask.](../images/openshift-custom-scc/1796024739077-570033636.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Custom SCC Is

> 💡 **In one line**
> 
> A custom SCC is a SecurityContextConstraints object you create yourself, usually by copying restricted-v2 and loosening exactly one rule, so that one workload gets the single extra permission it needs and nothing more.

OpenShift ships default SCCs such as `restricted-v2`, `nonroot-v2`, `anyuid`, `hostnetwork-v2` and `privileged`. Each one is a bundle of rules. The trouble is that real workloads rarely fit a bundle. Laksh's app needs a fixed UID. `anyuid` would give that, but it also allows UID 0, and it has priority 10, so it would win for every pod of that service account.

A custom SCC lets you say precisely what you mean: "this app may run as UID 1000, and everything else stays as strict as restricted-v2". It is a cluster scoped object, so only cluster admins create it, and RBAC decides which service accounts may use it.

> Default SCCs are presets. A custom SCC is the same form filled in by hand, one field at a time.

---

## 2. The Fields That Matter

An SCC is not a `spec` plus `status` object. Its fields sit at the top level. They fall into three groups: on or off flags, strategies, and lists.

| Field | Type | Example values | What it controls |
|---|---|---|---|
| allowPrivilegedContainer | Flag | false | Whether privileged: true is accepted |
| allowHostNetwork, allowHostPID, allowHostIPC | Flag | false | Sharing the node's namespaces |
| allowPrivilegeEscalation | Flag | false | Whether a process can gain more privileges than its parent |
| runAsUser | Strategy | MustRunAs, MustRunAsRange, MustRunAsNonRoot, RunAsAny | Which UIDs the container may use |
| seLinuxContext | Strategy | MustRunAs, RunAsAny | The SELinux label of the container |
| fsGroup, supplementalGroups | Strategy | MustRunAs with ranges, RunAsAny | Group IDs for volumes and extra groups |
| allowedCapabilities, requiredDropCapabilities | List | NET_BIND_SERVICE, ALL | Linux capabilities a container may add or must drop |
| volumes | List | configMap, secret, persistentVolumeClaim | Which volume types pods may use |
| priority | Number | null, 10 | Order in which admission tries the SCC |
| users, groups | List | usually empty | Old style direct grants; prefer RBAC |

- **MustRunAs:** with `uid: 1000`, the UID must be exactly 1000, and the SCC fills it in if the pod does not set one.
- **MustRunAsRange:** the UID must be in the project's `openshift.io/sa.scc.uid-range`. This is what restricted-v2 uses.
- **MustRunAsNonRoot:** any UID except 0, but the pod or image must state a non root UID.
- **RunAsAny:** no check at all, root included.

---

## 3. Writing One From restricted-v2

Never edit the default SCCs. Red Hat warns that changing them can cause problems during upgrades, and platform pods depend on them. Start from a copy instead.

```bash
oc get scc restricted-v2 -o yaml > vendor-uid-1000-scc.yaml
```

*Export the base. Then change the name, delete metadata such as uid, resourceVersion, creationTimestamp and the release annotations, and edit only the fields you mean to change.*

Laksh's finished file changes two things from restricted-v2: `runAsUser` is pinned to UID 1000, and `fsGroup` is pinned to group 1000 so mounted volumes are writable by the app. The NET_BIND_SERVICE capability was removed because the app listens on 8080.

```yaml
apiVersion: security.openshift.io/v1
kind: SecurityContextConstraints
metadata:
  name: vendor-uid-1000
  annotations:
    kubernetes.io/description: Like restricted-v2 with the UID pinned to 1000.
allowHostDirVolumePlugin: false
allowHostIPC: false
allowHostNetwork: false
allowHostPID: false
allowHostPorts: false
allowPrivilegeEscalation: false
allowPrivilegedContainer: false
allowedCapabilities: null
defaultAddCapabilities: null
requiredDropCapabilities:
  - ALL
fsGroup:
  type: MustRunAs
  ranges:
    - min: 1000
      max: 1000
priority: null
readOnlyRootFilesystem: false
runAsUser:
  type: MustRunAs
  uid: 1000
seLinuxContext:
  type: MustRunAs
seccompProfiles:
  - runtime/default
supplementalGroups:
  type: RunAsAny
users: []
groups: []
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

*vendor-uid-1000-scc.yaml: everything else is identical to restricted-v2.*

```bash
oc apply -f vendor-uid-1000-scc.yaml
oc get scc vendor-uid-1000
```

```plaintext
securitycontextconstraints.security.openshift.io/vendor-uid-1000 created
NAME              PRIV    CAPS         SELINUX     RUNASUSER   FSGROUP     SUPGROUP   PRIORITY     READONLYROOTFS   VOLUMES
vendor-uid-1000   false   <no value>   MustRunAs   MustRunAs   MustRunAs   RunAsAny   <no value>   false            ["configMap","csi","downwardAPI","emptyDir","ephemeral","persistentVolumeClaim","projected","secret"]
```

> **Note**
> 
> Leave `priority` empty. A priority would make this SCC win over restricted-v2 for every pod of the service account, even pods that do not need it. Pin the SCC per workload with an annotation instead.

---

## 4. Granting Use With RBAC

Creating the SCC grants nothing. A pod can use it only when the requesting user or the pod's service account has the `use` verb on it. Keep `users` and `groups` in the SCC empty and grant through RBAC, so the permission is namespaced and visible in Git.

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: dms
  namespace: loan-docs
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: use-scc-vendor-uid-1000
rules:
  - apiGroups: ["security.openshift.io"]
    resources: ["securitycontextconstraints"]
    resourceNames: ["vendor-uid-1000"]
    verbs: ["use"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: dms-use-vendor-uid-1000
  namespace: loan-docs
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: use-scc-vendor-uid-1000
subjects:
  - kind: ServiceAccount
    name: dms
    namespace: loan-docs
```

*dms-rbac.yaml: the ClusterRole names exactly one SCC, and the RoleBinding limits it to one project.*

- **resourceNames:** without it, the role would allow using every SCC in the cluster, privileged included.
- **RoleBinding:** the grant works only for pods in `loan-docs`.
- **Dedicated service account:** the `default` service account stays on restricted-v2.

The one line alternative is `oc adm policy add-scc-to-user vendor-uid-1000 -z dms -n loan-docs`. It is fine for a lab, but the YAML is what you review and keep.

---

## 5. How Admission Uses It

Before the fix, Laksh's team had tried setting `runAsUser: 1000` in the Deployment. That only changed the error. On the bank's OpenShift 4.17 cluster the ReplicaSet event said this, trimmed here to three of the providers it listed:

```plaintext
Error creating: pods "dms-6f8c9d7b54-" is forbidden: unable to validate against any security context constraint: [provider "anyuid": Forbidden: not usable by user or serviceaccount, provider restricted-v2: .containers[0].runAsUser: Invalid value: 1000: must be in the ranges: [1000700000, 1000709999], provider "privileged": Forbidden: not usable by user or serviceaccount]
```

Read it provider by provider. Admission listed each SCC and why it refused. Once the service account could use the custom SCC, the same request found a match.

![Flow from top to bottom. A pod asks for runAsUser 1000. restricted-v2 is tried, where the UID must be in the project range. In grey, rejected, because 1000 is outside the range. In yellow, vendor-uid-1000 is tried, with MustRunAs uid 1000. In black, the pod is admitted and runs as UID 1000, never root.](../images/openshift-custom-scc/1796024740048-517372626.png)

*Admission falls through restricted-v2 to the custom SCC because only the custom one accepts UID 1000.*

The Deployment also pins the SCC, so if someone deletes the RoleBinding later the pods fail loudly instead of drifting to some other SCC.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: dms
  namespace: loan-docs
spec:
  replicas: 3
  selector:
    matchLabels:
      app: dms
  template:
    metadata:
      labels:
        app: dms
      annotations:
        openshift.io/required-scc: vendor-uid-1000
    spec:
      serviceAccountName: dms
      securityContext:
        runAsUser: 1000
        runAsNonRoot: true
        seccompProfile:
          type: RuntimeDefault
      containers:
        - name: dms
          image: registry.example.com/vendor/dms-server:7.2.0
          ports:
            - containerPort: 8080
          securityContext:
            allowPrivilegeEscalation: false
            capabilities:
              drop:
                - ALL
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
            limits:
              memory: 1Gi
```

*dms-deploy.yaml: the pod names its service account and its SCC.*

---

## 6. Laksh's Go Live, Step by Step

![Two rows. Top row from left to right: copy restricted-v2 under a new name, then in yellow change one field, runAsUser uid 1000, then apply the SCC, which only a cluster admin can do. This leads to the second row: a ClusterRole with the use verb on one SCC, then in yellow a RoleBinding to service account dms in loan-docs, then in black the pod pinned with the required-scc annotation.](../images/openshift-custom-scc/1796024740748-92854262.png)

*Build the SCC once, then grant it to exactly one identity.*

1. Export restricted-v2, rename it to `vendor-uid-1000`, pin `runAsUser` and `fsGroup`, and raise a pull request for the security team.
2. After approval, a cluster admin applies the SCC. Laksh applies the service account, ClusterRole and RoleBinding through the team's GitOps repo.
3. Dry run the workload: `oc adm policy scc-subject-review -f dms-deploy.yaml`.
4. Roll out the Deployment and check which SCC admitted each pod.
5. Confirm inside the pod that the process runs as UID 1000 and holds no capabilities.

```bash
oc adm policy scc-subject-review -f dms-deploy.yaml
oc get pods -n loan-docs -o custom-columns='NAME:.metadata.name,SCC:.metadata.annotations.openshift\.io/scc'
oc exec -n loan-docs deploy/dms -- id
```

```plaintext
RESOURCE         ALLOWED BY
Deployment/dms   vendor-uid-1000
NAME                   SCC
dms-6f8c9d7b54-7lq2x   vendor-uid-1000
dms-6f8c9d7b54-gk4vn   vendor-uid-1000
dms-6f8c9d7b54-r9tzm   vendor-uid-1000
uid=1000(dms) gid=1000(dms) groups=1000(dms)
```

> 💡 **What changed**
> 
> The vendor image did not change and nobody got anyuid or privileged. Laksh wrote down the one thing the app needed, UID 1000, as a cluster object the security team could review in a few minutes, and gave it to one service account in one project. The documents started flowing two days before the deadline.

---

## 7. Custom SCC or a Default One?

| Need | Default SCC that fits | When to go custom |
|---|---|---|
| Any non root UID chosen by the image | nonroot-v2 | Rarely; nonroot-v2 usually fits |
| One fixed UID such as 1000 | None exactly; anyuid allows root | Yes, pin runAsUser with MustRunAs |
| One extra capability like NET_ADMIN | None; privileged is far too wide | Yes, add it to allowedCapabilities |
| Host network for an ingress style pod | hostnetwork-v2 | Only if you also need something it blocks |
| Read a hostPath folder | hostaccess or hostmount-anyuid | Often yes, to avoid the extra host access |
| Full node access | privileged | No; use privileged in an isolated project |

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: a custom SCC copied from restricted-v2 with one change is usually safer than any default except restricted-v2 itself.
- Reality: creating an SCC grants nothing until RBAC gives the use verb to someone.
- Reality: custom SCCs are a documented, supported OpenShift feature and survive upgrades.
- Reality: a priority makes the SCC win for every pod of that subject, so leave it empty and use required-scc.

**❌ Cons**

- Myth: custom SCCs are a hack and weaker than the defaults.
- Myth: once an SCC exists, every pod in the cluster can use it.
- Myth: editing restricted-v2 directly is simpler and just as good.
- Myth: a high priority is needed for the custom SCC to be picked.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing a default SCC in place | Upgrades and platform pods may break | Copy it under a new name |
| Copying metadata uid and resourceVersion | oc apply fails or behaves oddly | Keep only name and your own annotations |
| ClusterRole without resourceNames | The subject can use every SCC, privileged too | List the one SCC name |
| Adding system:authenticated to groups | Every user in the cluster can use it | Grant one service account through RBAC |
| Setting priority by habit | The SCC captures pods that never needed it | Leave priority empty, pin with required-scc |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why create a custom SCC? | Defaults are bundles; grant exactly one extra permission instead of anyuid or privileged |
| How do you build one? | Copy restricted-v2, rename, change one field, never edit defaults |
| How does a service account get to use it? | ClusterRole with use verb and resourceNames, bound by a RoleBinding |
| What do MustRunAs, MustRunAsRange and RunAsAny mean? | Exact value, project range, or no check |
| How do you prove which SCC a pod got? | openshift.io/scc annotation, scc-subject-review before deploy |

#### A weak answer and a strong one

> If a vendor app needs root, I just give it anyuid. Custom SCCs are for very special cases.

> I first find the one thing the app needs. For a vendor image locked to UID 1000, I copied restricted-v2 into a custom SCC, pinned runAsUser with MustRunAs uid 1000 and fsGroup to 1000, left priority empty and granted use to one service account with a ClusterRole that names only that SCC and a RoleBinding. The Deployment pins it with openshift.io/required-scc, and I checked the openshift.io/scc annotation after rollout. The app never runs as root.

The strong answer starts from the need, keeps every other rule strict and shows how the grant is limited and verified.

---

## 11. Try This Today

Use OpenShift Local (CRC), which is free with a Red Hat developer account, as kubeadmin. Plan for about 30 minutes.

- **Reproduce:** create a project and a Deployment using `registry.access.redhat.com/ubi9/ubi-minimal` with `command: ["sleep", "infinity"]` and `runAsUser: 1000`. Read the provider by provider error.
- **Build:** export restricted-v2, rename it, pin `runAsUser` to `MustRunAs` with `uid: 1000` and apply it.
- **Grant:** create a service account, a ClusterRole with `resourceNames` and a RoleBinding, then set `serviceAccountName`.
- **Verify:** run `oc exec deploy/<name> -- id` and check the `openshift.io/scc` annotation.

---

## 12. Key Takeaways

- A custom SCC grants exactly the extra permission a workload needs, instead of a broad preset like anyuid or privileged.
- Copy restricted-v2 under a new name and change one field; never edit the default SCCs.
- Strategies such as MustRunAs, MustRunAsRange and RunAsAny decide which UIDs, groups and SELinux labels are allowed.
- Grant use through a ClusterRole with resourceNames and a RoleBinding to one service account.
- Leave priority empty, pin with openshift.io/required-scc and verify with the openshift.io/scc annotation.
- Next up is **Linux capabilities**, which explains the small slices of root power that SCCs allow, drop and add.
