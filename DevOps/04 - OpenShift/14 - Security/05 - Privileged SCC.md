# Privileged SCC

*OpenShift › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-privileged-scc

Tara was a platform engineer at a general insurance company in Pune. The company ran 36 worker nodes on Red Hat OpenShift, with the motor claims system spread across three projects. In March the security team bought a runtime threat detection tool, and its agent had to run on every node, read host logs and watch every process. The vendor install guide had one line that solved every error: `oc adm policy add-scc-to-user privileged -z default`. A teammate ran it in all three claims projects on a Friday evening, the agent pods came up, and everyone went home.

Six weeks later an internal audit pulled a list of running pods and the SCC that admitted each one. Nine claims API pods showed `openshift.io/scc: privileged`. Their Helm chart asked for `runAsUser: 0`, which restricted-v2 would have rejected, but the `default` service account could now use privileged, so OpenShift happily admitted them as fully privileged containers. Any developer with edit rights in those projects could also start a pod that mounted the node's root disk. Tara had two days to close the finding without breaking the threat detection agent on all 36 nodes.

![Map of this topic. A black header node reads Privileged SCC and points to six parts in a dashed box. What it allows, nearly every check off. Granting it safely, one service account in one project. How admission picks, a sorted list where the first match wins. Tara's audit, 9 pods quietly privileged. Who really needs it, node agents, CSI and CNI. Interview questions, what they really ask.](../images/openshift-privileged-scc/1796024554497-885815001.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Privileged SCC Is

> 💡 **In one line**
> 
> The privileged SCC is the default Security Context Constraint in OpenShift that switches off almost every pod security check, allowing privileged containers, any user ID, all Linux capabilities, host namespaces and any volume type, including hostPath.

A **Security Context Constraint** (SCC) is a cluster level object in the `security.openshift.io` API group that decides which security settings a pod may request. OpenShift ships several of them, from the strict `restricted-v2` that normal workloads get, to `anyuid`, `hostnetwork`, `hostaccess` and, at the far end, `privileged`.

A container admitted under privileged can run as root, set `privileged: true`, share the node's process, network and IPC namespaces, mount any host path and add any capability. A privileged container can see the node's devices and, in practice, can take over the node. That is exactly what a node agent or storage driver needs, and exactly what an application never should have.

> Granting privileged to a service account is like handing out the node's root password. Do it on purpose, to one identity, in one project.

---

## 2. Reading the Privileged SCC

Start by looking at the object itself. The output below is from an OpenShift 4.18 cluster; column spacing is trimmed.

```bash
oc get scc privileged restricted-v2
```

*Compare the two ends of the scale side by side.*

```plaintext
NAME            PRIV    CAPS                   SELINUX     RUNASUSER        FSGROUP     SUPGROUP   PRIORITY     READONLYROOTFS   VOLUMES
privileged      true    ["*"]                  RunAsAny    RunAsAny         RunAsAny    RunAsAny   <no value>   false            ["*"]
restricted-v2   false   ["NET_BIND_SERVICE"]   MustRunAs   MustRunAsRange   MustRunAs   RunAsAny   <no value>   false            ["configMap","csi","downwardAPI","emptyDir","ephemeral","persistentVolumeClaim","projected","secret"]
```

```bash
oc get scc privileged -o yaml
```

*Trimmed to the fields that matter: the allow flags, the strategies and the users and groups lists.*

```plaintext
allowHostDirVolumePlugin: true
allowHostIPC: true
allowHostNetwork: true
allowHostPID: true
allowHostPorts: true
allowPrivilegeEscalation: true
allowPrivilegedContainer: true
allowedCapabilities:
- '*'
allowedUnsafeSysctls:
- '*'
apiVersion: security.openshift.io/v1
groups:
- system:cluster-admins
- system:nodes
- system:masters
kind: SecurityContextConstraints
metadata:
  name: privileged
priority: null
readOnlyRootFilesystem: false
requiredDropCapabilities: null
runAsUser:
  type: RunAsAny
seLinuxContext:
  type: RunAsAny
seccompProfiles:
- '*'
users:
- system:admin
- system:serviceaccount:openshift-infra:build-controller
volumes:
- '*'
```

| Field | privileged | restricted-v2 | What it means |
|---|---|---|---|
| allowPrivilegedContainer | true | false | privileged: true gives the container full device and kernel access |
| allowHostPID, allowHostNetwork, allowHostIPC | true | false | The pod can share the node's process, network and IPC namespaces |
| allowHostDirVolumePlugin | true | false | hostPath volumes can mount any folder of the node |
| allowedCapabilities | * | NET_BIND_SERVICE | Which Linux capabilities a container may add |
| runAsUser | RunAsAny | MustRunAsRange | Any UID including 0, versus a UID from the project's range |
| seLinuxContext | RunAsAny | MustRunAs | Any SELinux label, versus the project's MCS label |
| volumes | * | 8 safe types | Every volume type is allowed |

Notice the `groups` list. Cluster admins, nodes and masters can use privileged directly, which is why a cluster admin running `oc debug node/worker-3` gets a privileged debug pod without any extra grant. Ordinary users and service accounts are not on the list.

---

## 3. How Admission Picks an SCC

When a pod is created, the SCC admission plugin does not simply take the most powerful SCC available. It builds a list of every SCC that the requesting user or the pod's service account is allowed to `use`, sorts that list and tries them one by one.

![Flow from top to bottom. A pod create request comes from a Deployment or DaemonSet. Collect usable SCCs, those where RBAC grants the use verb to the user or service account. In yellow, sort the list by priority, then most restrictive, then name. In yellow, try each SCC in order, and the first one that validates wins. In black, the pod is admitted and gets the annotation openshift.io/scc.](../images/openshift-privileged-scc/1796024555644-873578054.png)

*Admission walks a sorted list and stops at the first SCC that accepts the pod.*

1. **Higher priority first.** An empty priority counts as zero. `anyuid` has priority 10, which is why granting anyuid makes it win over restricted-v2.
2. **Then most restrictive first.** Among equal priority, the SCC that allows less is tried earlier. Privileged sorts last.
3. **Then by name** as a tie breaker.
4. **First match wins.** The chosen SCC may also fill in defaults, such as a UID from the project's range, and its name is written to the `openshift.io/scc` annotation.

This explains Tara's audit. A claims pod with no special settings still matched restricted-v2 first. A pod asking for `runAsUser: 0` failed restricted-v2, and the next usable SCC on the list was privileged, so it was admitted there. Nothing failed, so nobody noticed.

---

## 4. Who Genuinely Needs Privileged

| Workload | Why | Usually needs full privileged? |
|---|---|---|
| Runtime security and monitoring agents | Read host processes, kernel events and logs | Often yes, follow the vendor's certified operator |
| CSI storage drivers on nodes | Mount and format block devices on the host | Yes, and the operator sets it up |
| CNI and network plugins | Change host routing and network interfaces | Yes, managed by the platform |
| oc debug node sessions | chroot /host to fix a node | Yes, admins only |
| An app that wants UID 0 | Image was built to run as root | No, fix the image or use a narrower SCC |
| A sidecar that needs NET_ADMIN | Changes routes in its own pod network | No, a custom SCC with one capability |

If the answer is not clearly a node level job, privileged is the wrong tool. The next two topics, Custom SCC and Linux capabilities, show how to give exactly the one extra permission a workload needs.

---

## 5. Granting It Safely

Use of an SCC is controlled by RBAC. A subject may use an SCC when some role grants the verb `use` on the resource `securitycontextconstraints` with that SCC's name. OpenShift ships a ClusterRole for each default SCC, named `system:openshift:scc:<name>`. Binding it with a *RoleBinding* limits the grant to one project.

The quick command form looks like this. The `-z` flag means a service account in the current or named project.

```bash
oc adm policy add-scc-to-user privileged -z node-agent -n node-agents
```

```plaintext
clusterrole.rbac.authorization.k8s.io/system:openshift:scc:privileged added: "node-agent"
```

For GitOps, write the same grant as YAML so it lives in Git and gets reviewed. This file creates the project with explicit pod security labels, the dedicated service account and the RoleBinding.

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: node-agents
  labels:
    security.openshift.io/scc.podSecurityLabelSync: "false"
    pod-security.kubernetes.io/enforce: privileged
    pod-security.kubernetes.io/audit: privileged
    pod-security.kubernetes.io/warn: privileged
---
apiVersion: v1
kind: ServiceAccount
metadata:
  name: node-agent
  namespace: node-agents
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: node-agent-use-privileged
  namespace: node-agents
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: system:openshift:scc:privileged
subjects:
  - kind: ServiceAccount
    name: node-agent
    namespace: node-agents
```

*node-agents.yaml: one project, one service account, one RoleBinding.*

- **Pod security labels:** OpenShift also runs Kubernetes Pod Security Admission. By default a label syncer sets a project's labels from the SCCs its service accounts can use. Here sync is switched off and the labels are set to `privileged` by hand, so the intent is visible in Git.
- **RoleBinding, not ClusterRoleBinding:** the grant works only for pods in `node-agents`.
- **A named service account:** never `default`, because every pod without a service account uses `default`.

---

## 6. Tara's Fix, Step by Step

![Two rows. Top row from left to right: own project node-agents, then a dedicated service account node-agent, then in yellow a RoleBinding to use the privileged SCC. The RoleBinding leads to the second row: in yellow a DaemonSet with required-scc privileged, then in black, agent pods run while app projects stay restricted.](../images/openshift-privileged-scc/1796024556733-801820747.png)

*The privileged grant is fenced into one project and one identity.*

Tara moved the agent out of the claims projects into its own project and pinned the SCC on the pod template. The `openshift.io/required-scc` annotation, available in current OpenShift 4 releases, tells admission to use that SCC or fail, instead of walking the list.

```yaml
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: node-agent
  namespace: node-agents
spec:
  selector:
    matchLabels:
      app: node-agent
  template:
    metadata:
      labels:
        app: node-agent
      annotations:
        openshift.io/required-scc: privileged
    spec:
      serviceAccountName: node-agent
      hostPID: true
      containers:
        - name: agent
          image: registry.example.com/secops/node-agent:2.4.1
          securityContext:
            privileged: true
          resources:
            requests:
              cpu: 100m
              memory: 128Mi
            limits:
              memory: 256Mi
          volumeMounts:
            - name: host-logs
              mountPath: /host/var/log
              readOnly: true
      volumes:
        - name: host-logs
          hostPath:
            path: /var/log
            type: Directory
      tolerations:
        - operator: Exists
```

*node-agent-ds.yaml: host logs mounted read only, and the toleration lets the agent run on every node.*

1. Apply `node-agents.yaml` and `node-agent-ds.yaml`, then wait for 36 agent pods.
2. Remove the old grant from each claims project: `oc adm policy remove-scc-from-user privileged -z default -n claims-api`.
3. Delete the old agent DaemonSets from the claims projects.
4. Fix the claims Helm chart to drop `runAsUser: 0`, and roll out the nine pods again under restricted-v2.
5. Run the audit command from the next section and attach the clean output to the finding.

```bash
oc adm policy remove-scc-from-user privileged -z default -n claims-api
oc get pods -n node-agents -o custom-columns='NAME:.metadata.name,NODE:.spec.nodeName,SCC:.metadata.annotations.openshift\.io/scc' | head -4
```

```plaintext
clusterrole.rbac.authorization.k8s.io/system:openshift:scc:privileged removed: "default"
NAME               NODE        SCC
node-agent-4kq7m   worker-01   privileged
node-agent-9xw2c   worker-02   privileged
node-agent-bt5rd   worker-03   privileged
```

---

## 7. Auditing Who Uses Privileged

Two questions matter in any audit: which pods are running privileged right now, and who could start one tomorrow.

```bash
oc get pods -A -o custom-columns='NS:.metadata.namespace,POD:.metadata.name,SCC:.metadata.annotations.openshift\.io/scc' --no-headers | awk '$3=="privileged" && $1 !~ /^openshift-/'
```

*Running pods admitted by privileged, outside the platform's own openshift- projects.*

```plaintext
node-agents   node-agent-4kq7m   privileged
node-agents   node-agent-9xw2c   privileged
node-agents   node-agent-bt5rd   privileged
```

```bash
oc adm policy who-can use scc privileged -n claims-api
```

*Lists every user, group and service account that can use the SCC in that project. Long output is normal because platform components appear too.*

```bash
oc adm policy scc-subject-review -f claims-api-deploy.yaml -n claims-api
```

*Before deploying, ask which SCC would admit this workload.*

```plaintext
RESOURCE                 ALLOWED BY
Deployment/claims-api    restricted-v2
```

> 💡 **What changed**
> 
> Tara did not remove privileged from the cluster or fight the vendor. The same agent still runs fully privileged on all 36 nodes. What changed is that exactly one service account, in one project that only the platform team can edit, holds the grant, and the claims pods are back on restricted-v2.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: admission tries more restrictive SCCs first, so a pod lands on privileged only when nothing stricter fits, which hides the problem.
- Reality: a grant to the default service account covers every pod in the project that does not name its own service account.
- Reality: most apps that ask for privileged need one capability or a fixed UID, which a custom SCC gives safely.
- Reality: the privileged SCC is a normal part of OpenShift, used by node level operators every day.

**❌ Cons**

- Myth: granting privileged only affects the pods that ask for it.
- Myth: adding the SCC to default is fine because only our tool uses it.
- Myth: if a pod fails SCC checks, privileged is the standard fix.
- Myth: the privileged SCC should be deleted to make the cluster secure.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Granting privileged to the default service account | Every pod in the project can become privileged | Create a named service account and grant only that |
| Using a ClusterRoleBinding for the SCC role | The grant works in every project | Use a RoleBinding in one project |
| Running the agent in application projects | App developers can edit pods that run privileged | Give node agents their own project |
| Editing the privileged SCC itself | Upgrades and platform components can break | Never modify default SCCs; create a custom one |
| Never checking the openshift.io/scc annotation | Pods move to a stronger SCC silently | Audit annotations and use required-scc |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does the privileged SCC allow? | Privileged containers, any UID, all capabilities, host namespaces, hostPath and every volume type |
| How does OpenShift choose an SCC for a pod? | Usable SCCs via RBAC use verb, sorted by priority, restrictiveness and name, first match wins |
| How do you grant an SCC to one workload? | Dedicated service account, RoleBinding to system:openshift:scc:name, or oc adm policy with -z |
| How do you find which SCC admitted a pod? | The openshift.io/scc annotation on the pod |
| When is privileged acceptable? | Node level agents, CSI and CNI drivers, debug sessions, always isolated |

#### A weak answer and a strong one

> The privileged SCC lets pods run as root. If a pod does not start, I add privileged to the service account and it works.

> Privileged turns off nearly every check: privileged containers, any UID, all capabilities, host PID and network, hostPath. Admission sorts usable SCCs by priority and restrictiveness, so a pod lands on privileged only when nothing stricter fits, which hides problems. I grant it only to a named service account through a RoleBinding in a dedicated project, pin it with required-scc, and audit the openshift.io/scc annotation. In one audit I found nine app pods running privileged because of a grant to the default service account, and moved them back to restricted-v2.

The strong answer explains the mechanism, shows how to contain the grant and proves it with a real cleanup.

---

## 11. Try This Today

Install OpenShift Local (CRC) on a laptop with at least 16 GB of RAM. It is free with a Red Hat developer account. Then spend 30 minutes on this:

- **Look:** run `oc get scc` and `oc get scc privileged -o yaml` as kubeadmin and note the users and groups lists.
- **Break it:** as the developer user, create a project and apply a pod with `privileged: true`. Read the *unable to validate against any security context constraint* error.
- **Grant narrowly:** as kubeadmin, create a service account and grant privileged with `oc adm policy add-scc-to-user privileged -z <sa>`, then set `serviceAccountName` on the pod.
- **Verify:** check the `openshift.io/scc` annotation, then remove the grant with `remove-scc-from-user`.

---

## 12. Key Takeaways

- The privileged SCC switches off almost every pod security check and effectively gives access to the node.
- Admission sorts usable SCCs by priority, then restrictiveness, then name, and the first one that validates wins.
- Grant privileged only to a named service account, through a RoleBinding, in a project only the platform team controls.
- Pin it with the openshift.io/required-scc annotation and audit the openshift.io/scc annotation on running pods.
- Never edit the default SCCs; most apps that ask for privileged really need one narrow permission.
- Next up is **Custom SCC**, which shows how to build your own SCC that grants exactly one extra permission instead of everything.
