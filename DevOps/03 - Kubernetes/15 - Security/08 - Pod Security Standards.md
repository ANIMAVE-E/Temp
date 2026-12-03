# Pod Security Standards

*Kubernetes › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-pod-security-standards

Aadhya was the platform engineer at a logistics SaaS company in Pune. The Kubernetes cluster ran about 220 Pods across 31 namespaces for 14 product teams. Then a large bank client sent a security questionnaire with one blunt line: prove that no container in production runs privileged. Aadhya ran a scan that evening and found 37 Pods running as root and 4 running fully privileged, two of them in the `orders` namespace.

Wanting it fixed fast, Aadhya added one label on Friday evening: `pod-security.kubernetes.io/enforce=restricted` on the `orders` namespace. Nothing broke, so it looked like a win. On Monday at 10:20 AM the cluster autoscaler removed an underused node. The four tracking API Pods on it needed replacements, and the API server refused every single one. For 26 minutes, the parcel tracking API ran on one Pod out of four, with p95 latency at 4 seconds and customers refreshing tracking pages in frustration. The label was right. The way it was rolled out was not.

![Map of this topic. A black header node, Pod Security Standards, points to six parts. The three levels: privileged, baseline and restricted. Passing Restricted: a hardened pod spec. Labels and modes: enforce, audit and warn. Safe rollout: Aadhya's Monday outage. How admission works: checked at the API server. Interview questions: what they really ask.](../images/kubernetes-pod-security-standards/1796029180938-489515793.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Pod Security Standards Actually Are

> 💡 **In one line**
> 
> Pod Security Standards are three official security levels for Pods (privileged, baseline and restricted), and Pod Security Admission is the built in admission controller that checks every new Pod in a namespace against the level set by that namespace's labels.

Two names get mixed up all the time. **Pod Security Standards** (PSS) is the written policy: a list of which Pod settings are allowed at each level. **Pod Security Admission** (PSA) is the code inside the API server that enforces it. PSA has been stable since Kubernetes 1.25, the same release that removed the old **PodSecurityPolicy** object. If you see PodSecurityPolicy in a blog post, that post is out of date.

The previous topic, Security Context, showed how to harden one Pod. PSS answers a different question: how do you make sure every Pod from every team is hardened, without reviewing each YAML file by hand?

---

## 2. The Three Levels

Each level is stricter than the one before it. Restricted includes every Baseline rule and adds more.

| Level | Who it is for | What it blocks (examples) |
|---|---|---|
| privileged | System workloads such as CNI plugins, CSI drivers and log agents | Nothing at all. It is the same as having no policy |
| baseline | Most ordinary apps, with minimal changes | privileged: true, hostNetwork, hostPID, hostIPC, hostPath volumes, hostPort, adding risky capabilities like SYS_ADMIN, seccomp Unconfined |
| restricted | Security sensitive apps and new services | Everything Baseline blocks, plus running as root, allowPrivilegeEscalation not set to false, missing seccomp profile, capabilities not dropped, volume types outside an allowed list |

Baseline stops the known ways to escape onto the node. It still allows a container to run as root. Restricted asks for the full set of hardening fields that a careful engineer would set anyway: `runAsNonRoot: true`, `allowPrivilegeEscalation: false`, `capabilities.drop: ["ALL"]` and `seccompProfile.type: RuntimeDefault`. Under Restricted the only capability you may add back is `NET_BIND_SERVICE`.

---

## 3. How Pod Security Admission Checks Every Pod

PSA runs inside the API server, after authentication and RBAC. It reads the labels on the Pod's namespace and compares the Pod spec with the level each label asks for.

![Flow of a request through Pod Security Admission, from top to bottom. kubectl apply sends a Pod or Deployment, the API server runs login and RBAC checks, then Pod Security Admission, highlighted in yellow, reads the namespace labels. A row below shows three outcomes: enforce violated means the Pod is rejected with a 403, warn violated means the client sees a warning, and audit violated means a note is added to the audit log. The warn and audit paths both continue to the black final node: saved to etcd, and the scheduler places the Pod.](../images/kubernetes-pod-security-standards/1796029181672-60282125.png)

*Only enforce can block a Pod. Warn and audit report problems and let the Pod through.*

You configure it with up to six labels on a namespace: a level and a version for each of the three modes.

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: orders
  labels:
    pod-security.kubernetes.io/enforce: baseline
    pod-security.kubernetes.io/enforce-version: v1.33
    pod-security.kubernetes.io/warn: restricted
    pod-security.kubernetes.io/warn-version: latest
    pod-security.kubernetes.io/audit: restricted
    pod-security.kubernetes.io/audit-version: latest
```

*This namespace blocks anything worse than Baseline, and reports anything that would fail Restricted.*

- **enforce:** a violating Pod is rejected. It never reaches etcd.
- **warn:** the Pod is accepted, and kubectl prints a warning to whoever applied it.
- **audit:** the Pod is accepted, and the API server audit log entry gets an annotation listing the violations.
- **The version labels:** pin the rules to a Kubernetes minor version, such as `v1.33`. `latest` follows whatever the API server runs, so an upgrade can quietly tighten the rules.

You can also set labels straight from the command line, which is how most teams roll this out.

```bash
kubectl label namespace orders pod-security.kubernetes.io/warn=restricted --overwrite
kubectl get namespace orders --show-labels
```

---

## 4. What Rejections and Warnings Look Like

Here is a debug Pod with `privileged: true` and `hostNetwork: true` applied to a namespace that enforces Baseline. The output is from a kind cluster on Kubernetes 1.33; the wording is the same on EKS, AKS and GKE.

```bash
kubectl apply -f debug-pod.yaml -n orders
```

```plaintext
Error from server (Forbidden): error when creating "debug-pod.yaml": pods "debug" is forbidden: violates PodSecurity "baseline:v1.33": host namespaces (hostNetwork=true), privileged (container "debug" must not set securityContext.privileged=true)
```

Warn mode is friendlier. When a Deployment's Pod template would fail Restricted, kubectl shows the reason and still creates the object.

```plaintext
Warning: would violate PodSecurity "restricted:latest": allowPrivilegeEscalation != false (container "api" must set securityContext.allowPrivilegeEscalation=false), unrestricted capabilities (container "api" must set securityContext.capabilities.drop=["ALL"]), runAsNonRoot != true (pod or container "api" must set securityContext.runAsNonRoot=true), seccompProfile (pod or container "api" must set securityContext.seccompProfile.type to "RuntimeDefault" or "Localhost")
deployment.apps/tracking-api configured
```

#### The Deployment trap

This is exactly what hit Aadhya. **Enforce checks Pods, not Deployments.** A Deployment with a bad template is accepted happily. The failure only appears later, when the ReplicaSet controller tries to create a Pod: after a node goes away, a rollout starts or a Pod is evicted. Existing Pods are never touched when you add the label.

```bash
kubectl get deploy tracking-api -n orders
kubectl describe rs -n orders -l app=tracking-api | tail -3
```

```plaintext
NAME           READY   UP-TO-DATE   AVAILABLE   AGE
tracking-api   1/4     1            1           41d
  Type     Reason        Age                 From                   Message
  ----     ------        ----                ----                   -------
  Warning  FailedCreate  2m (x14 over 26m)   replicaset-controller  Error creating: pods "tracking-api-5d7f8c9b6-xk2lp" is forbidden: violates PodSecurity "restricted:latest": allowPrivilegeEscalation != false, unrestricted capabilities, runAsNonRoot != true, seccompProfile
```

> **Note**
> 
> When a Deployment is stuck below its replica count and kubectl get pods shows nothing wrong, look at the ReplicaSet events. FailedCreate with violates PodSecurity means admission blocked the Pods before they existed.

---

## 5. Writing a Pod That Passes Restricted

This is the tracking API Deployment after Aadhya fixed it. Every field that Restricted checks is set explicitly.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: tracking-api
  namespace: orders
spec:
  replicas: 4
  selector:
    matchLabels:
      app: tracking-api
  template:
    metadata:
      labels:
        app: tracking-api
    spec:
      securityContext:
        runAsNonRoot: true
        runAsUser: 10001
        seccompProfile:
          type: RuntimeDefault
      containers:
        - name: api
          image: registry.example.com/orders/tracking-api:2.14.0
          ports:
            - containerPort: 8080
          securityContext:
            allowPrivilegeEscalation: false
            readOnlyRootFilesystem: true
            capabilities:
              drop: ["ALL"]
          volumeMounts:
            - name: tmp
              mountPath: /tmp
      volumes:
        - name: tmp
          emptyDir: {}
```

*Pod level fields apply to every container. Container level fields are checked per container, including init containers.*

- **runAsNonRoot and runAsUser:** the kubelet refuses to start the container if the image would run as UID 0. Restricted also rejects an explicit `runAsUser: 0`.
- **seccompProfile RuntimeDefault:** applies the container runtime's default system call filter.
- **allowPrivilegeEscalation false:** stops a process from gaining more privileges than its parent, for example through setuid binaries.
- **capabilities drop ALL:** removes every Linux capability. That is why the app listens on 8080 and not 80.
- **readOnlyRootFilesystem:** is not required by Restricted, but it is a good habit. The `emptyDir` at /tmp gives the app a writable scratch space.

The image matters too. If the Dockerfile never sets a non root `USER`, the app may fail to write to folders owned by root. Fix the image, not the policy.

---

## 6. Aadhya's Rollout, Done Properly

After the Monday outage, Aadhya removed the enforce label, restored the Pods and started again with a plan that cannot surprise anyone.

![Safe rollout flow in two rows. Top row: label warn and audit at restricted level, then a server dry run that lists violating Pods, highlighted in yellow, then fix Pod specs with securityContext changes. Second row: watch for a week using warnings and the audit log, then the black final step, set enforce with a pinned version.](../images/kubernetes-pod-security-standards/1796029182628-632697442.png)

*Warn and audit find the problems first. Enforce comes last, when there is nothing left to break.*

1. **Report only:** set `warn=restricted` and `audit=restricted` on every app namespace. Nothing is blocked.
2. **Ask the API server what would fail:** run a server side dry run of the enforce label.
3. **Fix the specs:** each team adds the securityContext fields and rebuilds images that ran as root.
4. **Watch:** for a week, CI fails any pipeline whose `kubectl apply` output contains `would violate PodSecurity`.
5. **Enforce with a pin:** set `enforce=restricted` and `enforce-version=v1.33`, then retest before each cluster upgrade.

```bash
kubectl label --dry-run=server --overwrite namespace orders pod-security.kubernetes.io/enforce=restricted
```

*The dry run checks every running Pod in the namespace against the new level and changes nothing.*

```plaintext
Warning: existing pods in namespace "orders" violate the new PodSecurity enforce level "restricted:latest"
Warning: tracking-api-5d7f8c9b6-9qwtz (and 3 other pods): allowPrivilegeEscalation != false, unrestricted capabilities, runAsNonRoot != true, seccompProfile
Warning: redis-cache-0: runAsNonRoot != true, seccompProfile
namespace/orders labeled (server dry run)
```

Three weeks later, 29 of the 31 namespaces enforced Restricted. Monitoring and the CNI stayed on privileged in their own namespaces, with a written reason. Aadhya answered the bank's questionnaire with the namespace labels and the audit report, and the next node scale down replaced Pods in under a minute.

> 💡 **Why the second attempt worked**
> 
> The policy was identical both times. What changed was the order: measure with warn and audit, fix, and only then enforce. A label that blocks Pods should be the last step of a rollout, never the first.

---

## 7. Cluster Defaults, Exemptions and When You Need More

Namespace labels are per namespace. On a self managed cluster you can also set a default for namespaces with no labels, plus exemptions, in a file passed to the API server with `--admission-control-config-file`.

```yaml
apiVersion: apiserver.config.k8s.io/v1
kind: AdmissionConfiguration
plugins:
  - name: PodSecurity
    configuration:
      apiVersion: pod-security.admission.config.k8s.io/v1
      kind: PodSecurityConfiguration
      defaults:
        enforce: "baseline"
        enforce-version: "latest"
        audit: "restricted"
        audit-version: "latest"
        warn: "restricted"
        warn-version: "latest"
      exemptions:
        usernames: []
        runtimeClasses: []
        namespaces: ["kube-system"]
```

*Exemptions can name users, RuntimeClasses or namespaces. Keep the list short and reviewed.*

On managed services such as Amazon EKS, AKS and GKE you usually cannot pass API server flags, so namespace labels are the main tool there. OpenShift has its own Security Context Constraints and syncs PSA labels for you.

| Need | Pod Security Admission | Kyverno, Gatekeeper or ValidatingAdmissionPolicy |
|---|---|---|
| Block privileged and root Pods | Yes, built in, nothing to install | Yes |
| Allow images only from your registry | No | Yes |
| Require resource limits or labels | No | Yes |
| Custom exception for one Deployment | No, only namespace, user or RuntimeClass | Yes, fine grained |
| Setup effort | One label | Write and maintain policies |

---

## 8. Common Myths

**✅ Pros**

- Reality: enforce only checks new Pods. Running Pods keep running until they are replaced.
- Reality: Baseline still allows root inside the container. Only Restricted requires non root.
- Reality: PSA is built into the API server since 1.25. There is nothing to install.
- Reality: Deployments are accepted even with a bad template. The Pods are rejected later.

**❌ Cons**

- Myth: adding the enforce label immediately kills non compliant Pods.
- Myth: Baseline means containers no longer run as root.
- Myth: you need to install PodSecurityPolicy or an operator to use it.
- Myth: if kubectl apply on a Deployment succeeds, its Pods will start.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Setting enforce first | Replacement Pods fail days later during a scale down or rollout | Start with warn and audit, then a server dry run |
| Leaving enforce-version on latest | A cluster upgrade quietly tightens the rules | Pin enforce to a tested minor version |
| Labelling kube-system as restricted | CNI and log agents cannot start on new nodes | Keep system namespaces on privileged, documented |
| Checking only kubectl get pods | Rejected Pods never appear, so nothing looks wrong | Read ReplicaSet events for FailedCreate |
| Forgetting init containers | The app passes but an init container still runs as root | Set securityContext on init containers too |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What replaced PodSecurityPolicy? | Pod Security Admission, stable in 1.25, enforcing the Pod Security Standards through namespace labels |
| Baseline vs Restricted? | Baseline blocks host access and privileged mode; Restricted adds non root, no escalation, drop ALL, seccomp |
| What do enforce, warn and audit do? | Reject, warn the client, or annotate the audit log; one namespace can use all three at different levels |
| A Deployment shows 1/4 ready after labelling. Why? | Enforce rejects new Pods; check ReplicaSet FailedCreate events |
| How would you roll this out safely? | Warn and audit first, server dry run, fix specs, then enforce with a pinned version |

#### A weak answer and a strong one

> Pod Security Standards make Pods secure. You put a label on the namespace and it blocks bad Pods.

> PSS defines three levels, privileged, baseline and restricted. Pod Security Admission enforces them per namespace through labels, with enforce, warn and audit modes that can each use a different level. Enforce checks Pods, not Deployments, so I always start with warn and audit, run kubectl label with dry-run=server to list violating Pods, fix the specs, and only then enforce with a pinned version.

The strong answer names the levels and modes, knows the Deployment trap and describes a rollout that will not cause an outage.

---

## 11. Try This Today

Everything below runs free on your laptop with kind and Docker in about 20 minutes.

- **Create a cluster:** `kind create cluster --name pss-lab`, then `kubectl create namespace lab`.
- **Warn first:** label `lab` with `warn=restricted` and run `kubectl create deployment web --image=nginx -n lab`. Read every warning line.
- **Dry run enforce:** run the `--dry-run=server` label command from Section 6 and see which Pods it lists.
- **Break it on purpose:** set `enforce=restricted`, delete one web Pod, then run `kubectl describe rs -n lab` and find the FailedCreate event.
- **Fix it:** switch the image to `nginxinc/nginx-unprivileged`, add the securityContext fields from Section 5 and watch all Pods become Ready.

---

## 12. Key Takeaways

- Pod Security Standards define three levels: privileged, baseline and restricted.
- Pod Security Admission enforces them through namespace labels, built in since Kubernetes 1.25.
- enforce rejects Pods, warn tells the client and audit writes to the audit log.
- Enforce checks Pods, not Deployments, so failures appear later as FailedCreate events on the ReplicaSet.
- Roll out with warn and audit, a server dry run and fixed specs before enforcing a pinned version.
- Next up is **Liveness Probe**, which shows how Kubernetes notices a container that is running but stuck, and restarts it for you.
