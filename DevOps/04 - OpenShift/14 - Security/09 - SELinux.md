# SELinux

*OpenShift › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-selinux

Zara was a platform engineer at a hospital software company in Hyderabad. Its billing and admissions system ran for 14 hospitals on an OpenShift cluster with 12 worker nodes. A vendor's billing agent, installed as a DaemonSet, wrote audit logs to `/var/log/hms` on every node. A new rule from the hospitals' auditors said those logs had to reach the central log store within 5 minutes, and Zara had two days to build a small shipper.

The shipper's pods started fine and then printed the same line every second: `open /host/var/log/hms/billing.log: permission denied`. The files were mode 644, readable by everyone. The shipper even had a custom SCC that allowed the host path. In the team chat someone wrote, "It is SELinux. Run setenforce 0 on the nodes and move on." That would have switched off one of the strongest protections on 12 nodes that handled patient billing. Zara decided to find out what SELinux was actually saying.

![Map of this topic. A black header node reads SELinux on OpenShift and points to six parts in a dashed box. Labels everywhere, user, role, type and level. Reading AVC denials, ausearch on the node. container_t and MCS, one label per project. Zara's log shipper, a profile, not setenforce 0. Volumes and relabelling, what CRI-O does on mount. Interview questions, what they really ask.](../images/openshift-selinux/1796024665425-757855664.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What SELinux Is

> 💡 **In one line**
> 
> SELinux (Security Enhanced Linux) is a kernel feature that puts a label on every process and every file and allows an action only if a loaded policy says that process label may do that action on that file label, even when normal Linux permissions would allow it.

Normal Linux permissions are called **DAC**, discretionary access control. The owner of a file decides who can read it, and root can override almost anything. SELinux adds **MAC**, mandatory access control. The policy is loaded by the system, and not even root inside a container can change it.

On OpenShift this is not optional. Red Hat Enterprise Linux CoreOS (RHCOS), the operating system on every control plane node and on most worker nodes, runs SELinux in **enforcing** mode. Container isolation on OpenShift is designed with SELinux in mind, so turning it off is not a supported way to fix a problem.

```bash
oc debug node/worker-2 -- chroot /host getenforce
```

*Start a debug pod on a node and check the SELinux mode of the host.*

```plaintext
Starting pod/worker-2-debug-7xk4p ...
To use host binaries, run `chroot /host`
Enforcing

Removing debug pod ...
```

---

## 2. How a Label Is Built

Every label has four parts separated by colons: `user:role:type:level`. Here is the label of a container process and of a file inside it.

| Part | Example on a container process | What it means |
|---|---|---|
| user | system_u | SELinux user, not the Linux user; rarely matters for containers |
| role | system_r | Role for processes; files use object_r |
| type | container_t | The main rule key. Policy says what container_t may touch |
| level | s0:c4,c27 | Sensitivity s0 plus MCS categories that separate containers |

The **type** part is called type enforcement and does most of the work. The policy says a process of type `container_t` may read and write files of type `container_file_t`, but not `var_log_t`, `etc_t` or `user_home_t` on the host. So even a container process running as root cannot open `/etc/shadow` on the node if it somehow reaches it.

The **level** part carries **MCS**, multi category security. Two random categories such as `c4,c27` are added to the label. A process can only touch files whose categories it also holds. Two processes both of type `container_t` are still kept apart if their categories differ.

![Access check from top to bottom. A process with label container_t:s0:c4,c27 opens a file. Step 1, the DAC check on UID, GID and mode bits. In yellow, step 2, type rules: may container_t read this type? In yellow, step 3, the MCS check: do the categories match? In black, access is granted only if all three say yes.](../images/openshift-selinux/1796024666232-16132946.png)

*SELinux never grants access that normal permissions refuse. It only adds more reasons to say no.*

---

## 3. One MCS Label Per Project

Plain Podman gives each container its own random categories. OpenShift gives them per **project**. When a project is created, OpenShift writes the categories into a namespace annotation, next to the UID range from the previous lesson.

```bash
oc get namespace observability -o jsonpath='{.metadata.annotations.openshift\.io/sa\.scc\.mcs}{"\n"}'
```

```plaintext
s0:c27,c4
```

The `restricted-v2` SCC uses `seLinuxContext: MustRunAs`, so every pod in the project gets `seLinuxOptions.level` set to that value. Check it from inside a running pod. The kernel always prints categories in sorted order, so `c27,c4` shows as `c4,c27`.

```bash
oc exec deploy/metrics-proxy -n observability -- cat /proc/self/attr/current
```

```plaintext
system_u:system_r:container_t:s0:c4,c27
```

Pods in the same project share a label, so they can share a volume. Pods in another project, with say `s0:c15,c26`, cannot read those files even if the mode is 777 and the UID matches. That is a strong second wall between tenants.

---

## 4. What Happens to Volumes

Files in the container image get the type `container_file_t` and the pod's categories when the container starts. For volumes, CRI-O asks for a **relabel** when it mounts them: the files are given the pod's label so the pod can use them.

| Volume type | What SELinux sees | Things to watch |
|---|---|---|
| emptyDir, configMap, secret | Labelled for the pod automatically | Nothing, they just work |
| Block PVC (most cloud disks, Ceph RBD) | Relabelled to the pod's label on mount | Huge volumes with millions of files can slow pod start |
| Shared file PVC (NFS and similar) | Often one label for the whole mount | Policy booleans and the storage driver decide access |
| hostPath | Keeps the host's own label, for example var_log_t | container_t is denied unless policy allows that type |

> **Note**
> 
> A block volume restored from a backup taken in another project carries that project's categories. When a pod in the new project mounts it, the relabel fixes it. Problems start when two projects try to use the same volume at the same time, because each mount pulls the label to its own categories.

---

## 5. Reading an AVC Denial

When SELinux blocks something, the kernel writes an **AVC** (access vector cache) record to the node's audit log. The app only sees "permission denied", which looks exactly like a DAC problem. The audit log tells you which wall was hit.

Zara first checked DAC, then went to the node where a shipper pod was failing. The outputs below are from an OpenShift 4.16 worker; your IDs and numbers will differ.

```bash
oc debug node/worker-2 -- chroot /host ls -lnZ /var/log/hms
```

*Numeric owners, mode bits and SELinux labels of the vendor's log files.*

```plaintext
-rw-r--r--. 1 0 0 system_u:object_r:var_log_t:s0 18423904 Nov 23 06:11 billing.log
-rw-r--r--. 1 0 0 system_u:object_r:var_log_t:s0  2211840 Nov 23 06:10 admissions.log
```

Mode 644 means DAC allows anyone to read. So the denial had to come from SELinux. `ausearch` filters the audit log by message type.

```bash
oc debug node/worker-2 -- chroot /host ausearch -m AVC -ts recent
```

```plaintext
----
time->Mon Nov 23 06:12:07 2026
type=AVC msg=audit(1795414327.412:2211): avc:  denied  { read } for  pid=48211 comm="hms-shipper" name="billing.log" dev="nvme0n1p4" ino=25165921 scontext=system_u:system_r:container_t:s0:c4,c27 tcontext=system_u:object_r:var_log_t:s0 tclass=file permissive=0
```

- **denied { read }:** the action that was blocked.
- **comm and pid:** which process tried it, here Zara's shipper.
- **scontext:** the process label: `container_t` with the project categories.
- **tcontext:** the file label: `var_log_t`, a host type. This is a type enforcement denial, not an MCS one.
- **permissive=0:** the node is enforcing, so the read really failed.

![Troubleshooting flow starting from permission denied in a pod, in black. Yellow question: do the mode bits allow it, checked with ls -ln on the path? If no, fix the UID or GID with group 0 or fsGroup. If yes, yellow question: is an AVC denial logged, found with ausearch -m AVC? If the tcontext is container_file_t, it is an MCS mismatch, usually a volume shared across projects. If the tcontext is a host type, the answer is a grey custom SELinux profile through the Security Profiles Operator.](../images/openshift-selinux/1796024666968-163390748.png)

*Check DAC first, then read the AVC record. The tcontext tells you which fix you need.*

---

## 6. Fixing It Properly With a Custom Profile

The wrong fixes were all on the table: `setenforce 0` on 12 nodes, the `privileged` SCC, or running `chcon` on the host folder and fighting the vendor's agent every time it recreated a file. Zara chose a narrow SELinux policy that adds exactly one permission: read `var_log_t`.

The **Security Profiles Operator**, installed from OperatorHub, lets you write SELinux policy as a Kubernetes resource. It compiles the policy and installs it on every node.

```yaml
apiVersion: security-profiles-operator.x-k8s.io/v1alpha2
kind: SelinuxProfile
metadata:
  name: hms-logs
  namespace: observability
spec:
  inherit:
    - kind: System
      name: container
  allow:
    var_log_t:
      dir:
        - open
        - read
        - getattr
        - search
      file:
        - open
        - read
        - getattr
        - lock
        - map
```

*Start from the standard container policy and allow read only access to var_log_t.*

```bash
oc get selinuxprofile -n observability
```

```plaintext
NAME       USAGE                            STATE
hms-logs   hms-logs_observability.process   Installed
```

The `USAGE` column is the new SELinux type to put in the pod. Under `restricted-v2` the pod could not choose its own type, so the shipper's custom SCC changes one strategy and nothing else.

```yaml
apiVersion: security.openshift.io/v1
kind: SecurityContextConstraints
metadata:
  name: hms-log-reader
allowHostDirVolumePlugin: true
allowHostIPC: false
allowHostNetwork: false
allowHostPID: false
allowHostPorts: false
allowPrivilegeEscalation: false
allowPrivilegedContainer: false
readOnlyRootFilesystem: true
requiredDropCapabilities:
  - ALL
runAsUser:
  type: MustRunAsRange
seLinuxContext:
  type: RunAsAny
fsGroup:
  type: MustRunAs
supplementalGroups:
  type: RunAsAny
seccompProfiles:
  - runtime/default
priority: null
users: []
groups: []
volumes:
  - configMap
  - emptyDir
  - hostPath
  - projected
  - secret
```

*seLinuxContext RunAsAny lets a pod pick its SELinux type, so grant this SCC to one service account only.*

```yaml
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: hms-shipper
  namespace: observability
spec:
  selector:
    matchLabels:
      app: hms-shipper
  template:
    metadata:
      labels:
        app: hms-shipper
      annotations:
        openshift.io/required-scc: hms-log-reader
    spec:
      serviceAccountName: hms-shipper
      containers:
        - name: shipper
          image: quay.io/example/hms-shipper:1.2.0
          securityContext:
            allowPrivilegeEscalation: false
            readOnlyRootFilesystem: true
            capabilities:
              drop:
                - ALL
            seLinuxOptions:
              type: hms-logs_observability.process
          volumeMounts:
            - name: hms-logs
              mountPath: /host/var/log/hms
              readOnly: true
      volumes:
        - name: hms-logs
          hostPath:
            path: /var/log/hms
            type: Directory
```

*Validated with kubeconform and yamllint.*

```bash
oc adm policy add-scc-to-user hms-log-reader -z hms-shipper -n observability
oc rollout status ds/hms-shipper -n observability
```

```plaintext
clusterrole.rbac.authorization.k8s.io/system:openshift:scc:hms-log-reader added: "hms-shipper"
daemon set "hms-shipper" successfully rolled out
```

---

## 7. Zara's Fix, Step by Step

1. **Rule out DAC:** `ls -lnZ` showed mode 644, so the UID was not the problem.
2. **Read the AVC:** `ausearch -m AVC -ts recent` showed `container_t` denied `read` on `var_log_t`.
3. **Write the smallest policy:** a `SelinuxProfile` that inherits `container` and adds read only access to one type.
4. **Scope the SCC:** a custom SCC with `seLinuxContext: RunAsAny`, granted only to `hms-shipper` and pinned with `openshift.io/required-scc`.
5. **Mount read only:** the hostPath volume is `readOnly: true`, so even the new policy cannot be used to change the logs.
6. **Verify:** `ausearch -m AVC -ts recent` returned `<no matches>` and logs arrived in the central store in under a minute.

> 💡 **Why this beats setenforce 0**
> 
> Permissive mode would remove SELinux for every container on 12 nodes, including the vendor's privileged agent and every patient facing app. The custom profile gives one process one extra permission on one file type, and everything else stays confined.

---

## 8. Myths and Mistakes

#### Myth vs reality

**✅ Pros**

- Reality: SELinux stops a container escape from reading host files even as root.
- Reality: the AVC record says exactly what was denied and why.
- Reality: MCS keeps projects apart even when UIDs and mode bits match.
- Reality: a custom profile adds one permission without weakening anything else.

**❌ Cons**

- Myth: SELinux is just an old annoyance you turn off on day one.
- Myth: permission denied always means the UID or mode bits are wrong.
- Myth: running two pods as the same UID lets them share all files.
- Myth: the only way past an SELinux denial is the privileged SCC.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running setenforce 0 on nodes | All containers lose confinement; unsupported on RHCOS | Read the AVC and write a narrow profile |
| chcon on host folders | Labels are lost when files are recreated or relabelled | Allow the existing type in a SelinuxProfile |
| Granting privileged to fix a denial | The pod runs unconfined with every capability | Use a custom SCC that changes one strategy |
| Sharing a PVC between projects | Each mount relabels it to its own categories | One project owns the data; others use an API |
| Only reading the pod log | Permission denied looks like a DAC error | Check ausearch on the node too |

---

## 9. Interview Questions on This Topic

OpenShift security interviews almost always ask about SELinux, because it is a real difference from vanilla Kubernetes setups.

| Question | What a strong answer includes |
|---|---|
| What does SELinux add over file permissions? | MAC on labels, enforced even for root, on top of DAC |
| What is container_t? | The SELinux type for container processes, allowed on container_file_t only |
| How are projects kept apart? | Per project MCS categories from the sa.scc.mcs annotation, MustRunAs in restricted-v2 |
| How do you debug an SELinux denial? | oc debug node, chroot /host, ausearch -m AVC, read scontext and tcontext |
| A pod needs to read a host path. How? | Read only hostPath, custom SelinuxProfile, scoped SCC, never setenforce 0 |

#### A weak answer and a strong one

> SELinux causes permission problems in containers, so we usually set it to permissive on the nodes.

> SELinux labels every process and file, and OpenShift runs pods as container_t with MCS categories per project. When I get permission denied and mode bits allow access, I read the AVC with ausearch on the node. If tcontext is a host type, I write a SelinuxProfile through the Security Profiles Operator and grant a narrow SCC to one service account. I fixed a log shipper this way without touching enforcing mode.

The strong answer shows the order of checks, the exact tool and a least privilege fix.

---

## 10. Try This Today

Use OpenShift Local with a free Red Hat account, or a free RHEL or Fedora VM if your laptop is small. Both run SELinux in enforcing mode.

- **See labels:** on any SELinux machine run `ps -eZ | head` and `ls -Z /etc/hosts` and name each of the four parts.
- **See MCS per project:** on OpenShift Local create two projects and compare their `openshift.io/sa.scc.mcs` annotations.
- **Read a process label:** run `oc exec` into a pod and `cat /proc/self/attr/current`.
- **Trigger a denial:** on a Fedora VM run `mkdir ~/selab && echo hello > ~/selab/a.txt`, then `podman run --rm -v ~/selab:/data fedora cat /data/a.txt`. Read the denial with `sudo ausearch -m AVC -ts recent`, then add `:Z` to the volume and watch Podman relabel it so the read works.

---

## 11. Key Takeaways

- SELinux labels every process and file and checks a policy after normal permissions say yes.
- Pods run as container_t, and OpenShift gives each project its own MCS categories through the sa.scc.mcs annotation.
- Permission denied with open mode bits usually means SELinux; ausearch -m AVC on the node shows scontext and tcontext.
- For a host type, write a narrow SelinuxProfile and a scoped SCC. Zara's shipper read the billing logs without a single node leaving enforcing mode.
- Never fix SELinux with setenforce 0, chcon on the host or the privileged SCC.
- Next up is **Seccomp**, which limits which system calls a container may make, the next layer of the same defence.
