# Pod security

*OpenShift › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-pod-security

Om was an SRE at an edtech company in Hyderabad that ran online mock tests for engineering entrance exams. On a Sunday morning, about 2 lakh students were writing a full length test, and every submitted paper went into a queue for the `grading-worker` service on OpenShift 4.16. At 10:05 AM, the team rolled out a new version of the worker from an updated Helm chart.

The Deployment showed `0/6` ready. `oc get pods` showed nothing at all, not even a crashing pod. For 35 minutes, the grading queue grew past 90,000 papers while three engineers restarted things and checked the image registry. The real answer was sitting in an event on the ReplicaSet: the new chart set `runAsUser: 999`, and OpenShift refused to create the pods. Worse, the CI logs had printed Pod Security warnings about the same chart for two weeks, and nobody had read them.

![Map of this topic. A black header node, Pod security, points to six parts in a dashed box. Two gatekeepers, PSA and SCC, in yellow. Passing restricted, a pod spec that works, in yellow. Security standards, privileged, baseline and restricted. Reading rejections, events and dry runs. Namespace labels, enforce, warn and audit. And interview questions, what they really ask, in grey.](../images/openshift-pod-security/1796024634252-191608798.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Pod Security Means

> 💡 **In one line**
> 
> Pod security is the admission time check that decides whether a pod's requested privileges, such as its user, capabilities, host access and volumes, are allowed in its namespace, so that a risky pod is rejected before it ever reaches a node.

The previous lesson was about the container: the image and the running process. Pod security is one step earlier. It looks at the pod spec you send to the API server and answers a yes or no question. Does this pod ask for anything the namespace does not allow?

On OpenShift, two separate admission controllers answer that question. **Pod Security Admission** (PSA) is the upstream Kubernetes feature that checks pods against the Pod Security Standards. **Security Context Constraints** (SCCs) are the OpenShift feature you met earlier in this module. A pod must satisfy both.

---

## 2. Two Gatekeepers at Admission

![Admission flow from top to bottom. A ReplicaSet creates a pod and the request reaches the API server. SCC admission picks an SCC the pod fits and fills in the UID, in yellow. Pod Security Admission then checks the pod against the namespace labels, in yellow. If both pass, the pod is stored and scheduled with an SCC annotation, shown in black. Dotted lines from both checks lead to the rejected case in grey, a FailedCreate event on the ReplicaSet.](../images/openshift-pod-security/1796024635498-295385090.png)

*SCC admission mutates the pod first, then PSA validates the result. A pod rejected by either never appears in oc get pods.*

|  | Pod Security Admission | Security Context Constraints |
|---|---|---|
| Comes from | Upstream Kubernetes | OpenShift |
| Configured by | Labels on the namespace | SCC objects plus RBAC on users and service accounts |
| Can change the pod | No, only allows, warns or denies | Yes, fills in UID, SELinux labels and fsGroup |
| Modes | enforce, warn, audit | Admit or reject |
| Default on OpenShift 4.x | privileged enforced globally, restricted for warn and audit | restricted-v2 for normal users |

Because the default PSA enforcement is *privileged*, SCCs do most of the blocking on a typical cluster today. PSA mostly shows up as warnings, which is exactly what Om's team ignored. Red Hat has said stricter global enforcement is planned, so treating those warnings as future errors is the safe habit.

---

## 3. The Pod Security Standards

PSA checks a pod against one of three profiles defined by Kubernetes.

| Profile | What it blocks | Typical use |
|---|---|---|
| privileged | Nothing | Cluster infrastructure such as network and storage drivers |
| baseline | Privileged containers, hostNetwork, hostPID, hostPath volumes, extra capabilities like NET_ADMIN | Older apps that cannot be fully hardened yet |
| restricted | Everything in baseline, plus root users, privilege escalation, missing seccomp and any capability except NET_BIND_SERVICE | Normal application workloads |

The `restricted` profile lines up closely with the `restricted-v2` SCC. A pod that passes one usually passes the other, as long as it does not pick its own UID.

---

## 4. Namespace Labels and the Label Synchroniser

PSA reads three labels on the namespace, one per mode. **enforce** rejects the pod, **warn** prints a warning to the client, and **audit** writes an annotation into the API audit log.

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: exams
  labels:
    pod-security.kubernetes.io/enforce: restricted
    pod-security.kubernetes.io/warn: restricted
    pod-security.kubernetes.io/audit: restricted
```

*Setting enforce yourself turns PSA from a warning into a hard gate for this namespace.*

You usually do not have to write the warn and audit labels by hand. OpenShift runs a **label synchroniser** that looks at which SCCs the service accounts in a namespace can use and sets the warn and audit labels to match. If someone grants `anyuid` to a service account, the labels relax to match. Namespaces whose names start with `openshift-` are skipped. The outputs below are from an OpenShift 4.16 cluster; the version values can differ by release.

```bash
oc get ns exams --show-labels
```

*Shows every label on the namespace, including the ones the synchroniser wrote.*

```plaintext
NAME    STATUS   AGE   LABELS
exams   Active   41d   kubernetes.io/metadata.name=exams,pod-security.kubernetes.io/audit=restricted,pod-security.kubernetes.io/audit-version=latest,pod-security.kubernetes.io/warn=restricted,pod-security.kubernetes.io/warn-version=latest
```

To stop the synchroniser from touching a namespace, set `security.openshift.io/scc.podSecurityLabelSync=false` on it. Do that only when you manage the labels yourself, for example through GitOps.

---

## 5. Writing a Pod That Passes Restricted

Here is the part of the new chart that broke Om's rollout. It came from an upstream project that assumed plain Kubernetes.

```yaml
securityContext:
  runAsUser: 999
  fsGroup: 999
containers:
  - name: worker
    image: quay.io/learnfast/grading-worker:3.2.0
```

*The pod spec from the chart, trimmed. UID 999 and group 999 are outside the namespace ranges.*

And here is the version that passes both PSA `restricted` and the `restricted-v2` SCC.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: grading-worker
  namespace: exams
spec:
  replicas: 6
  selector:
    matchLabels:
      app: grading-worker
  template:
    metadata:
      labels:
        app: grading-worker
    spec:
      serviceAccountName: grading-worker
      automountServiceAccountToken: false
      securityContext:
        runAsNonRoot: true
        seccompProfile:
          type: RuntimeDefault
      containers:
        - name: worker
          image: quay.io/learnfast/grading-worker:3.2.0
          securityContext:
            allowPrivilegeEscalation: false
            capabilities:
              drop: ["ALL"]
          resources:
            requests:
              cpu: 500m
              memory: 512Mi
            limits:
              memory: 1Gi
```

- **Pod level securityContext:** settings that apply to every container: `runAsNonRoot`, `seccompProfile`, `fsGroup`, `supplementalGroups`.
- **Container level securityContext:** settings for one container: capabilities, `allowPrivilegeEscalation`, `readOnlyRootFilesystem`. A container value overrides the pod value when both are set.
- **No runAsUser or fsGroup:** the SCC fills both in from the namespace annotations, so the pod always gets valid values.
- **Own service account:** a dedicated `grading-worker` account means any SCC grant later affects only this app.
- **automountServiceAccountToken: false:** the worker never calls the Kubernetes API, so it should not carry a token an attacker could steal.

---

## 6. Reading a Rejection

A rejected pod is never saved, so there is nothing to `oc describe`. The error lives on the object that tried to create it, the ReplicaSet.

![Debugging flow in two rows. First row, left to right: the Deployment shows 0 of 6 with no pods listed, then check events for reason FailedCreate, in yellow, then read the message to see which field failed. Second row: fix the securityContext rather than the SCC, in yellow, then verify before deploy with scc-subject-review, shown in black as the outcome.](../images/openshift-pod-security/1796024636523-178824942.png)

*When pods are missing rather than crashing, look at admission first.*

```bash
oc get events -n exams --field-selector reason=FailedCreate
```

*Lists only the creation failures, so the important line is not lost among normal events.*

```plaintext
LAST SEEN   TYPE      REASON         OBJECT                                MESSAGE
2m          Warning   FailedCreate   replicaset/grading-worker-7d4b9c6f8   Error creating: pods "grading-worker-7d4b9c6f8-" is forbidden: unable to validate against any security context constraint: [provider "anyuid": Forbidden: not usable by user or serviceaccount, provider restricted-v2: .spec.securityContext.fsGroup: Invalid value: []int64{999}: 999 is not an allowed group, provider restricted-v2: .containers[0].runAsUser: Invalid value: 999: must be in the ranges: [1000750000, 1000759999], ...]
```

The message lists every SCC it tried and why each one said no. Read the `restricted-v2` entries: they name the exact fields to fix. Before the next rollout, you can test a manifest without creating anything.

```bash
oc adm policy scc-subject-review -f grading-worker.yaml
oc label --dry-run=server --overwrite ns exams pod-security.kubernetes.io/enforce=restricted
```

*The first shows which SCC would admit the pod. The second asks PSA which running pods would break if you enforced restricted.*

```plaintext
RESOURCE                    ALLOWED BY
Deployment/grading-worker   restricted-v2
namespace/exams labeled (server dry run)
```

> **Note**
> 
> If the dry run prints lines starting with `Warning: existing pods in namespace "exams" violate the new PodSecurity enforce level`, fix those pods before you set enforce for real. Here the output is clean.

---

## 7. Om's Rollout, Replayed Properly

1. **Spot the pattern:** 0 ready and no pods at all means admission, not the image or the app.
2. **Read the event:** `oc get events --field-selector reason=FailedCreate` names runAsUser 999 and fsGroup 999 within a minute.
3. **Fix the chart values:** remove the hardcoded UID and group, add the restricted securityContext.
4. **Roll out:** the six workers start and the 90,000 paper backlog drains in about 12 minutes.
5. **Gate CI:** run `scc-subject-review` on rendered manifests and fail the pipeline on any PSA warning.
6. **Turn on enforce:** after a clean server dry run, label the namespace `enforce=restricted` through GitOps.

> 💡 **What changed**
> 
> The cluster had been protecting itself correctly the whole time. What changed was where the team looked: events for missing pods, warnings in CI treated as failures, and a test of every manifest before it reached production.

Three weeks later another chart update tried to add `hostPath`. The pipeline failed on a Tuesday afternoon, and the next Sunday test ran without a single grading delay.

---

## 8. Common Myths

**✅ Pros**

- Reality: OpenShift runs both PSA and SCC, and a pod must pass both.
- Reality: PSA warnings today point at pods that stricter enforcement will reject later.
- Reality: OpenShift picks the UID and fsGroup itself, so leaving them out is the portable choice.
- Reality: admission rejections show up as events on the ReplicaSet, not as pods.

**❌ Cons**

- Myth: OpenShift replaced SCC with Pod Security Admission, so SCCs no longer matter.
- Myth: PSA warnings are just noise and can be ignored.
- Myth: every pod spec should set runAsUser to be safe.
- Myth: if no pod appears, the scheduler or the image must be broken.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Looking only at oc get pods | Rejected pods never appear, so time is wasted | Check FailedCreate events on the ReplicaSet |
| Granting anyuid to fix one chart | Labels relax and every pod using that account can run as root | Override the chart's securityContext values |
| Setting enforce without a dry run | Existing workloads fail on their next restart | Run oc label with --dry-run=server first |
| Disabling label sync everywhere | Warn and audit labels drift from what SCCs allow | Disable it only where GitOps owns the labels |
| Mounting the API token in every pod | A stolen token can call the API | Set automountServiceAccountToken: false when unused |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do PSA and SCC differ? | Upstream labels versus OpenShift objects, PSA only validates, SCC can mutate the pod |
| What are the three Pod Security Standards? | privileged, baseline, restricted, with examples of what each blocks |
| A Deployment shows 0 ready and no pods. What next? | FailedCreate events on the ReplicaSet, read the SCC and PSA messages |
| What does the label synchroniser do? | Sets warn and audit labels from the SCCs service accounts can use |
| How do you safely turn on enforce? | Server side dry run of the label, fix violators, then apply through GitOps |

#### A weak answer and a strong one

> If a pod is blocked for security I give the service account anyuid or privileged so it can start.

> Pods on OpenShift pass two admission checks: Pod Security Admission, driven by namespace labels, and SCCs, which also fill in the UID and SELinux labels. When pods go missing I read FailedCreate events on the ReplicaSet, fix the securityContext so it fits restricted-v2, and verify with scc-subject-review. Before enforcing restricted on a namespace I run a server side dry run of the label. That approach once turned a 35 minute outage into a one minute diagnosis.

The strong answer explains both gatekeepers, gives a debugging path and avoids the shortcut of granting more privilege.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local.

- **See the labels:** run `oc get ns $(oc project -q) --show-labels` and find the PSA labels.
- **Trigger a warning:** create a pod without a securityContext and read the `would violate PodSecurity` warning in your terminal.
- **Trigger a rejection:** create a Deployment with `runAsUser: 999`, then find the FailedCreate event.
- **Fix and verify:** apply the Deployment from section 5 and check the `openshift.io/scc` annotation on the new pods.

---

## 12. Key Takeaways

- Every pod on OpenShift passes Pod Security Admission and SCC admission before it is saved.
- PSA uses privileged, baseline and restricted profiles with enforce, warn and audit labels on the namespace.
- The label synchroniser sets warn and audit labels from the SCCs service accounts can use.
- Leave runAsUser and fsGroup unset and let OpenShift fill them in from the namespace ranges.
- Missing pods mean admission: read FailedCreate events and test manifests with scc-subject-review.
- Next up is **Secrets**, which shows how OpenShift stores passwords and keys, who can read them and how to keep them encrypted.
