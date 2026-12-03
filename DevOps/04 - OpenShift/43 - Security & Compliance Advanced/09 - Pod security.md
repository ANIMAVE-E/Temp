# Pod security

*OpenShift › Security & Compliance Advanced*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-pod-security-2

Saanvi ran the OpenShift platform team at a general insurance company in Pune. Over three years the cluster had grown to 38 application namespaces and about 210 pods for claims, renewals and agent payouts. Before a regulator review, the security team sent Saanvi a short, uncomfortable email. 61 application pods were running under the `anyuid` SCC, which meant many of them ran as root inside the container. Four pods were running as fully `privileged`. Nobody could say who had approved any of it.

The history was easy to guess. Whenever a pod failed with a security error, someone ran `oc adm policy add-scc-to-user anyuid -z default` and moved on. Saanvi had three weeks to bring the numbers down without breaking a system that processed about 9,000 claims a day.

![Map of this topic. A black header node reads Pod security and points to six parts in a dashed box. Two gatekeepers, SCC and Pod Security Admission. A pod spec that passes restricted, line by line. How admission works, priority, mutation and labels. Saanvi's cleanup, 61 anyuid pods down to 3. Built in SCCs, from restricted-v2 to privileged. Custom SCCs, least privilege on purpose.](../images/openshift-pod-security-2/1796022716136-287672773.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Pod Security Means on OpenShift

> 💡 **In one line**
> 
> Pod security on OpenShift is the set of admission checks that decide what a pod is allowed to do on its node, such as which user it runs as, which Linux capabilities it keeps and which host resources it can touch, enforced by Security Context Constraints and by Kubernetes Pod Security Admission.

Two gatekeepers look at every pod. The first is the **Security Context Constraints** (SCC) admission plugin. It does not only say yes or no. It also *fills in* missing settings, such as the user ID and the SELinux label.

The second is **Pod Security Admission** (PSA), the upstream Kubernetes feature that replaced PodSecurityPolicy. PSA reads labels on the namespace and compares the pod against one of three Pod Security Standards: `privileged`, `baseline` or `restricted`. It never changes the pod. It can reject it, show a warning to the person applying it, or write an audit event.

---

## 2. How a Pod Gets Admitted

When a ReplicaSet asks the API server to create a pod, the SCC plugin runs first. It collects every SCC the pod's service account is allowed to `use` through RBAC. It sorts them by the `priority` field, highest first, and among equal priority it prefers the most restrictive. Then it tries each one in order. The first SCC that the pod spec can satisfy wins. The plugin fills in defaults from that SCC and stamps the name on the pod in the `openshift.io/scc` annotation.

![Admission flow from top to bottom. A pod create request from a ReplicaSet or oc apply. SCC admission lists the SCCs the service account may use. In yellow, the candidates are sorted by priority, then most restrictive. In yellow, the first SCC that validates fills defaults and adds openshift.io/scc. Pod Security Admission checks the namespace enforce label. In black, the pod is stored and scheduled with warn and audit recorded.](../images/openshift-pod-security-2/1796022716860-31602639.png)

*SCC admission mutates and validates first. Pod Security Admission only validates, using namespace labels.*

This explains Saanvi's first surprise. `anyuid` has priority 10, while `restricted-v2` has none. Once a service account can use `anyuid`, every pod it creates is tried against `anyuid` first, even pods that run fine as non root. One grant for one stubborn image moved every workload in the namespace to a weaker SCC.

> **Note**
> 
> Grants to `-z default` are the worst kind, because every pod that names no service account uses `default`.

---

## 3. The Built In SCCs You Will Meet

Start by listing what the cluster has. Custom columns keep the output readable. This is from an OpenShift 4.16 cluster; newer 4.x releases show the same core set.

```bash
oc get scc -o custom-columns=NAME:.metadata.name,PRIV:.allowPrivilegedContainer,RUNASUSER:.runAsUser.type,PRIORITY:.priority
```

*Name, whether privileged containers are allowed, the user ID strategy and the priority of each SCC.*

```plaintext
NAME                              PRIV    RUNASUSER          PRIORITY
anyuid                            false   RunAsAny           10
hostaccess                        false   MustRunAsRange     <none>
hostmount-anyuid                  false   RunAsAny           <none>
hostnetwork                       false   MustRunAsRange     <none>
hostnetwork-v2                    false   MustRunAsRange     <none>
machine-api-termination-handler   false   RunAsAny           <none>
node-exporter                     true    RunAsAny           <none>
nonroot                           false   MustRunAsNonRoot   <none>
nonroot-v2                        false   MustRunAsNonRoot   <none>
privileged                        true    RunAsAny           <none>
restricted                        false   MustRunAsRange     <none>
restricted-v2                     false   MustRunAsRange     <none>
```

| SCC | User it runs as | Capabilities | Typical use |
|---|---|---|---|
| restricted-v2 | A UID from the namespace range | Drops ALL, may add NET_BIND_SERVICE | Default for every authenticated user's pods |
| nonroot-v2 | Any UID except 0, set by the image or spec | Drops ALL, may add NET_BIND_SERVICE | Images built for a fixed non root user |
| anyuid | Any UID, including root | Container runtime defaults | Legacy images that insist on root |
| hostnetwork-v2 | A UID from the namespace range | Drops ALL, may add NET_BIND_SERVICE | Pods that need the node's network |
| privileged | Anything | All | Cluster components and node agents only |

The `-v2` versions arrived in OpenShift 4.11 to line up with the restricted Pod Security Standard. They also force `allowPrivilegeEscalation: false` and the `runtime/default` seccomp profile. The older `restricted` SCC still exists, but new clusters do not grant it to users.

---

## 4. What restricted-v2 Actually Does to a Pod

The magic of `restricted-v2` lives in three namespace annotations that OpenShift writes when a project is created.

```bash
oc get namespace claims -o jsonpath='{.metadata.annotations}' | jq .
```

*Show the annotations OpenShift gave the claims namespace.*

```plaintext
{
  "openshift.io/description": "",
  "openshift.io/display-name": "",
  "openshift.io/requester": "saanvi",
  "openshift.io/sa.scc.mcs": "s0:c26,c15",
  "openshift.io/sa.scc.supplemental-groups": "1000680000/10000",
  "openshift.io/sa.scc.uid-range": "1000680000/10000"
}
```

Every namespace gets its own block of 10,000 user IDs and its own SELinux MCS label. A pod under `restricted-v2` runs as the first UID of that block unless it asks for another one inside the range. Because namespaces never share a UID or MCS label, a process that escapes one container still cannot read files labelled for another namespace.

```bash
oc exec deploy/claims-api -n claims -- id
```

*Check which user the container really runs as.*

```plaintext
uid=1000680000(1000680000) gid=0(root) groups=0(root),1000680000
```

The group is 0 on purpose. OpenShift images are expected to give group 0 the owner's rights on any path they write to, so a random UID can still write there.

---

## 5. Pod Security Admission and Label Sync

PSA reads three namespace labels: `enforce` rejects violating pods, `warn` warns the client and `audit` annotates the audit log event. On current 4.x releases the cluster wide default enforces `privileged` and uses `restricted` for warn and audit, so violations appear as warnings first. Plan as if enforcement will tighten later.

OpenShift also runs a **label synchronization** controller that keeps the audit and warn labels in step with the SCCs a namespace's service accounts can use. It skips `openshift-` namespaces. To own the labels yourself, switch sync off.

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: claims
  labels:
    security.openshift.io/scc.podSecurityLabelSync: "false"
    pod-security.kubernetes.io/enforce: restricted
    pod-security.kubernetes.io/warn: restricted
    pod-security.kubernetes.io/audit: restricted
```

*Saanvi's target state for the claims namespace: sync off, restricted enforced.*

Never flip `enforce` blind. A server side dry run tells you which running pods would fail, without changing anything.

```bash
oc label namespace claims pod-security.kubernetes.io/enforce=restricted --overwrite --dry-run=server
```

```plaintext
Warning: existing pods in namespace "claims" violate the new PodSecurity enforce level "restricted:latest"
Warning: claims-api-6c9d8f7b5-2xkqp (and 2 other pods): allowPrivilegeEscalation != false, unrestricted capabilities, runAsNonRoot != true, seccompProfile
namespace/claims labeled (server dry run)
```

Existing pods keep running when you set `enforce`. Only new pods are blocked, so the failure arrives at the next rollout or node drain, often at night.

---

## 6. A Pod Spec That Passes restricted

Here is the claims API deployment after the cleanup. It passes both `restricted-v2` and the restricted standard on its own.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-api
  namespace: claims
spec:
  replicas: 3
  selector:
    matchLabels:
      app: claims-api
  template:
    metadata:
      labels:
        app: claims-api
      annotations:
        openshift.io/required-scc: restricted-v2
    spec:
      serviceAccountName: claims-api
      securityContext:
        runAsNonRoot: true
        seccompProfile:
          type: RuntimeDefault
      containers:
        - name: api
          image: image-registry.openshift-image-registry.svc:5000/claims/claims-api:2.4.1
          ports:
            - containerPort: 8080
          securityContext:
            allowPrivilegeEscalation: false
            readOnlyRootFilesystem: true
            capabilities:
              drop:
                - ALL
          volumeMounts:
            - name: tmp
              mountPath: /tmp
      volumes:
        - name: tmp
          emptyDir: {}
```

*Validated with kubeconform and yamllint.*

- **openshift.io/required-scc:** on recent 4.x releases this pins the SCC by name, so a new grant can never silently move this pod to a weaker one.
- **serviceAccountName:** its own account instead of `default`, so grants stay targeted.
- **runAsNonRoot and seccompProfile:** required by the restricted standard. No `runAsUser`: OpenShift assigns one.
- **allowPrivilegeEscalation: false and drop ALL:** the two settings PSA complains about most often.
- **readOnlyRootFilesystem:** not required by PSA, but it stops an attacker writing tools into the container. The `emptyDir` gives a writable `/tmp`.

---

## 7. Saanvi's Cleanup, Step by Step

Saanvi started by measuring. This script counts application pods by the SCC that admitted them, skipping platform namespaces.

```bash
#!/usr/bin/env bash
set -euo pipefail
oc get pods -A -o jsonpath='{range .items[*]}{.metadata.namespace}{" "}{.metadata.annotations.openshift\.io/scc}{"\n"}{end}' \
  | grep -Ev '^(openshift|kube)' \
  | awk '{print $2}' | sort | uniq -c | sort -rn
```

*scc-report.sh, checked with shellcheck.*

```plaintext
    142 restricted-v2
     61 anyuid
      4 privileged
      3 nonroot-v2
```

Then Saanvi found who held the grants and asked OpenShift which SCC each deployment would get if the grant disappeared.

```bash
oc adm policy who-can use scc anyuid
oc adm policy scc-subject-review -f claims-api-deploy.yaml -z claims-api -n claims
```

*The first lists users and service accounts that can use anyuid. The second simulates admission for one service account.*

```plaintext
RESOURCE                ALLOWED BY
Deployment/claims-api   restricted-v2
```

1. **Measure:** save the report counts as the baseline.
2. **Remove the broad grants:** `oc adm policy remove-scc-from-user anyuid -z default -n claims`, and the same in 11 other namespaces, once subject reviews showed most deployments fit `restricted-v2`.
3. **Fix images that really needed root:** 9 were rebuilt so group 0 owned their writable folders.
4. **Use nonroot-v2 for fixed UIDs:** two vendor images expected UID 1001.
5. **Delete the privileged pods:** all four were forgotten debug pods. `oc debug` covers that need.
6. **Write one custom SCC:** for a vendor tool that starts as root, described next.
7. **Lock it in:** dry run, then enforce `restricted` on 35 namespaces and `baseline` on reports.

---

## 8. Custom SCCs When a Workload Truly Needs More

![Decision flow starting from a pod rejected by restricted-v2, in black. Yellow question: can the image run as any random UID? If yes after a fix, fix the image so group 0 owns writable paths, and it stays on restricted-v2, in black. If no, yellow question: is a fixed non root UID enough? If yes, nonroot-v2 for its own service account. If it needs root, a grey custom SCC with root but few capabilities.](../images/openshift-pod-security-2/1796022717580-194963507.png)

*Reach for a custom SCC last, and only after the image and nonroot-v2 options are ruled out.*

The reporting tool's entrypoint used `gosu` to switch from root to its own user, and the vendor would not change it for a year. Saanvi wrote an SCC that allows root but keeps only the three capabilities the tool needs.

```yaml
apiVersion: security.openshift.io/v1
kind: SecurityContextConstraints
metadata:
  name: reports-legacy-root
allowHostDirVolumePlugin: false
allowHostIPC: false
allowHostNetwork: false
allowHostPID: false
allowHostPorts: false
allowPrivilegeEscalation: false
allowPrivilegedContainer: false
readOnlyRootFilesystem: false
allowedCapabilities:
  - CHOWN
  - SETUID
  - SETGID
requiredDropCapabilities:
  - ALL
defaultAddCapabilities: []
runAsUser:
  type: RunAsAny
seLinuxContext:
  type: MustRunAs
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
  - downwardAPI
  - emptyDir
  - persistentVolumeClaim
  - projected
  - secret
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: use-reports-legacy-root
  namespace: reports
rules:
  - apiGroups:
      - security.openshift.io
    resources:
      - securitycontextconstraints
    resourceNames:
      - reports-legacy-root
    verbs:
      - use
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: report-runner-legacy-root
  namespace: reports
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: use-reports-legacy-root
subjects:
  - kind: ServiceAccount
    name: report-runner
    namespace: reports
```

*A narrow SCC, granted through a namespaced Role to one service account.*

- **priority: null:** so it never jumps ahead of `restricted-v2` for other pods that happen to share the account.
- **users and groups empty:** access comes only through RBAC, which is reviewable in Git.
- **requiredDropCapabilities: ALL:** everything is dropped first, then only CHOWN, SETUID and SETGID may be added back by the pod spec.

The pod template sets `openshift.io/required-scc: reports-legacy-root` and adds those three capabilities. A root pod cannot meet the restricted standard, so the reports namespace enforces `baseline`, which allows root but blocks host access and privileged mode.

> 💡 **Why this beats anyuid**
> 
> Both let the tool run as root. But the custom SCC keeps only three capabilities, forces the runtime seccomp profile, blocks privilege escalation and applies to one service account. A compromised container gets a much smaller box.

---

## 9. Myths and Mistakes

#### Myth vs reality

**✅ Pros**

- Reality: Pod Security Admission checks pods on OpenShift too, alongside SCCs.
- Reality: one anyuid grant changes the SCC for every pod that account creates.
- Reality: setting enforce does not stop running pods; it bites at the next rollout.
- Reality: most images run as a random UID once group 0 owns writable paths.

**❌ Cons**

- Myth: OpenShift only uses SCCs, so PSA labels do not matter.
- Myth: granting anyuid only affects the one pod that needed it.
- Myth: a new enforce label immediately kills violating pods.
- Myth: containers must run as root to write files.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Granting anyuid to the default service account | Every pod in the namespace gets a weaker SCC | Give each workload its own service account |
| Hardcoding runAsUser: 1000 in a spec | restricted-v2 rejects it because 1000 is outside the namespace range | Leave runAsUser out and let OpenShift assign a UID |
| Setting enforce labels without a dry run | Pods fail at the next deploy or node drain | Run oc label with --dry-run=server first |
| Editing the built in SCCs | Upgrades can reset them; every namespace is affected | Create a custom SCC instead |
| Leaving debug pods with privileged access | A permanent open door onto the node | Use oc debug and remove the grant afterwards |

---

## 10. Interview Questions on This Topic

Senior OpenShift interviews usually include a pod that will not start.

| Question | What a strong answer includes |
|---|---|
| How does OpenShift choose an SCC? | Usable SCCs sorted by priority then restrictiveness; first that validates wins |
| SCC versus Pod Security Admission? | SCC mutates and validates via RBAC; PSA only validates via namespace labels |
| A pod fails with runAsUser must be in the ranges. Why? | The spec sets a UID outside the namespace uid-range annotation under restricted-v2 |
| How do you safely enforce restricted? | Dry run the label, fix workloads, turn off sync, then enforce |
| When is a custom SCC justified? | After image fixes and nonroot-v2 fail; keep priority null and grant through a Role |

#### A weak answer and a strong one

> If a pod fails security checks on OpenShift, I give its service account the anyuid SCC and it starts working.

> I read the event to see why it was rejected, then run scc-subject-review. Usually the image writes to a root owned folder, so I give group 0 write access and it runs under restricted-v2. If it needs a fixed non root UID, nonroot-v2 on its own service account. A custom SCC with priority null is my last step. At my last job this took 61 anyuid pods down to 3.

The weak answer weakens the whole namespace. The strong one shows a diagnosis order and a measured result.

---

## 11. Try This Today

Use OpenShift Local, free with a Red Hat developer account. It runs a single node cluster on a laptop with plenty of memory; check the minimums on its download page.

- **Create a project:** `oc new-project psa-lab` and note its UID range annotation.
- **Deploy a root image:** `oc create deployment web --image=docker.io/library/nginx:1.27` and watch it crash. `oc logs deploy/web` shows permission denied errors from the random UID.
- **Try the unprivileged build:** replace it with `docker.io/nginxinc/nginx-unprivileged:1.27`, which listens on 8080, and check `oc exec deploy/web -- id`.
- **Dry run enforcement:** run `oc label namespace psa-lab pod-security.kubernetes.io/enforce=restricted --overwrite --dry-run=server` and read the warnings.

---

## 12. Key Takeaways

- Every pod passes two gates: SCC admission, which mutates and validates, and Pod Security Admission, which validates against namespace labels.
- Because of SCC priority, one anyuid grant can weaken every pod a service account creates.
- restricted-v2 runs pods as a namespace range UID with capabilities dropped and runtime seccomp.
- Dry run enforce labels first, and pin key workloads with openshift.io/required-scc.
- Fix the image first, use nonroot-v2 second, and write a narrow custom SCC last. That took Saanvi from 61 anyuid pods to 3 and from 4 privileged pods to zero.
- Next up is **Container security**, which looks inside the container at CRI-O, SELinux, seccomp and well built images.
