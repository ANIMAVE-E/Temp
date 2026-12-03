# Pod Security

*Security (DevSecOps) › Container & Kubernetes Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-pod-security

Yash ran DevOps for a digital lending company in Gurugram with about 1.8 lakh active borrowers. Before a large bank partnership could go live, the bank sent an external penetration testing team. The cluster had passed every scan the team ran in CI, so Yash expected a quiet week.

It took the testers 25 minutes. They found a remote code execution bug in an internal PDF report service, which gave them a shell inside its container. The container ran as root, and its pod mounted the node's `/var/log` directory with `hostPath` so an old log script could read it. From there the testers wrote a file onto the node, then reached the kubelet's credentials. The report said one pod had handed over the whole node. A follow up check showed 41 of 63 pods ran as root and 6 used `hostPath`. The bank gave Yash three weeks to fix it, or the ₹40 crore lending partnership would wait.

![Map of this topic. A black header node labelled Pod Security points to six parts. Three standards, from privileged to restricted. A restricted pod and its securityContext. Risky settings such as root and hostPath. Safe rollout, Yash's deadline. Admission labels, set per namespace. And interview questions, what they really ask.](../images/security-devsecops-pod-security/1796024496278-166945154.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Pod Security Is

> 💡 **In one line**
> 
> Pod security is the set of rules that limit what a pod may do on its node, such as running as root, using host namespaces or mounting host paths, enforced in Kubernetes by the built in Pod Security Admission controller using the three Pod Security Standards.

A container is only a Linux process with some isolation around it. Every container on a node shares that node's kernel. If a pod is allowed to run privileged, see the host's processes or mount the host's disk, a single bug in the app can become control of the node and everything else running on it.

RBAC, from the previous topic, decides *who* may create a pod. Pod security decides *what kind* of pod may exist at all. You need both: a perfectly scoped CI service account can still deploy a dangerous pod if nothing checks the pod spec.

---

## 2. How One Pod Can Take Over a Node

These pod settings are the usual doors from a container to its node. Each one has honest uses, mostly for system agents, but almost no business application needs them.

| Setting | What it allows | Real risk |
|---|---|---|
| privileged: true | Nearly all kernel capabilities and access to host devices | Mount the node's disk and take full control |
| hostPath volumes | Mount any directory of the node into the pod | Read kubelet credentials or write to system folders |
| hostPID, hostIPC, hostNetwork | Share the node's process, IPC or network namespace | See and signal node processes, sniff node traffic |
| Running as UID 0 | Root inside the container | Any container escape bug starts with root power |
| Added capabilities such as SYS_ADMIN | Extra kernel powers beyond the default set | Mounts and kernel tricks used in many escapes |
| allowPrivilegeEscalation: true | setuid binaries can gain more rights than the parent process | A normal user process becomes root |

Yash's report service failed on two lines at once: root user and a `hostPath` mount. Neither was needed. The log script could have read from a shared `emptyDir` volume or, better, the app could have logged to stdout.

---

## 3. The Three Pod Security Standards

Kubernetes defines three standard levels, from open to strict. You pick one per namespace.

| Level | What it allows | Blocks | Good for |
|---|---|---|---|
| privileged | Everything | Nothing | kube-system, CNI and storage drivers that truly need the host |
| baseline | Most normal pods, including running as root | privileged, hostPath, host namespaces, host ports, risky added capabilities | Third party tools you cannot change yet |
| restricted | Only hardened pods | Everything baseline blocks, plus root users, privilege escalation, any capability except NET_BIND_SERVICE, and missing seccomp | Your own application namespaces |

To pass **restricted**, a pod must set `runAsNonRoot: true`, `allowPrivilegeEscalation: false`, drop `ALL` capabilities, use a seccomp profile of `RuntimeDefault` or `Localhost`, and use only safe volume types such as `configMap`, `secret`, `emptyDir`, `projected` and `persistentVolumeClaim`.

---

## 4. Pod Security Admission: Labels on a Namespace

Pod Security Admission (PSA) is built into the API server and has been stable since Kubernetes 1.25, the same release that removed the old PodSecurityPolicy. You turn it on per namespace with labels. There are three modes, and you can use all three together.

- **enforce:** pods that break the level are rejected.
- **audit:** violations are allowed but recorded in the API server audit log.
- **warn:** violations are allowed but the user sees a warning in kubectl.

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: loans
  labels:
    pod-security.kubernetes.io/enforce: restricted
    pod-security.kubernetes.io/enforce-version: v1.33
    pod-security.kubernetes.io/audit: restricted
    pod-security.kubernetes.io/warn: restricted
```

*Pinning `enforce-version` means a cluster upgrade cannot suddenly tighten the rules and block deployments. Bump it on purpose after testing.*

One behaviour surprises everyone the first time. PSA checks **pods**, not Deployments. A Deployment with a bad pod template is accepted, then its ReplicaSet quietly fails to create pods. That is why the `warn` label matters: it shows the warning on the Deployment at apply time.

![Path of a pod through Pod Security Admission from top to bottom. kubectl apply, and the Deployment is accepted. The ReplicaSet controller asks for a new pod. Pod Security Admission, highlighted in yellow, reads the namespace labels. If the pod violates the enforce level, it goes to a grey node, pod rejected, with a FailedCreate event. If it passes, the scheduler picks a node, and the final black node shows the pod running within safe limits.](../images/security-devsecops-pod-security/1796024497131-123600300.png)

*The Deployment is accepted either way. The check happens when the pod itself is created.*

```bash
kubectl describe replicaset -n loans -l app=report-service | tail -3
```

```plaintext
  Type     Reason        Age                From                   Message
  ----     ------        ----               ----                   -------
  Warning  FailedCreate  12s (x4 over 30s)  replicaset-controller  Error creating: pods "report-service-6d8f7c9b54-kq2vx" is forbidden: violates PodSecurity "restricted:v1.33": allowPrivilegeEscalation != false (container "app" must set securityContext.allowPrivilegeEscalation=false), runAsNonRoot != true (pod or container "app" must set securityContext.runAsNonRoot=true)
```

---

## 5. A Pod That Passes Restricted

Here is the fixed report service. The security settings sit in two places: pod level for things that apply to every container, and container level for the rest.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: report-service
  namespace: loans
spec:
  replicas: 2
  selector:
    matchLabels:
      app: report-service
  template:
    metadata:
      labels:
        app: report-service
    spec:
      automountServiceAccountToken: false
      securityContext:
        runAsNonRoot: true
        runAsUser: 10001
        runAsGroup: 10001
        fsGroup: 10001
        seccompProfile:
          type: RuntimeDefault
      containers:
        - name: app
          image: registry.example.com/loans/report-service:2.4.1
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

*The app listens on 8080, so it never needs root to bind a low port. `readOnlyRootFilesystem` is not required by restricted, but it stops attackers writing tools into the container.*

`runAsNonRoot` only checks; it does not change the user. If the image's default user is root and you do not set `runAsUser`, the pod fails with *container has runAsNonRoot and image will run as root*. The clean fix is in the image itself.

```dockerfile
FROM eclipse-temurin:21-jre-alpine
RUN addgroup -S -g 10001 app && adduser -S -u 10001 -G app app
WORKDIR /app
COPY --chown=10001:10001 target/report-service.jar app.jar
USER 10001
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
```

*A numeric `USER` lets the kubelet prove the user is not root. A name like `USER app` cannot be verified and fails with a non numeric user error.*

---

## 6. Rolling It Out Without Breaking Production

Switching a busy namespace straight to enforce is how you cause an outage. Yash followed a safer path.

![Safe rollout of Pod Security in two rows. Top row: label warn and audit, nothing is blocked yet. Then fix workloads with securityContext and image changes. Then a server dry run, highlighted in yellow, until zero warnings are left. Second row: turn on enforce with restricted and a pinned version, highlighted in yellow, leading to the final black node, a guarded namespace where new risky pods are refused.](../images/security-devsecops-pod-security/1796024497929-918473824.png)

*Warn first, fix, prove with a dry run, then enforce.*

The server side dry run is the most useful command here. It asks the API server to evaluate a label change against every running pod without applying it. The output below is from Yash's EKS cluster before the fixes.

```bash
kubectl label --dry-run=server --overwrite namespace loans pod-security.kubernetes.io/enforce=restricted
```

```plaintext
Warning: existing pods in namespace "loans" violate the new PodSecurity enforce level "restricted:latest"
Warning: report-service-5b7f9d8c4-h8zqm (and 1 other pod): allowPrivilegeEscalation != false, unrestricted capabilities, hostPath volumes, restricted volume types, runAsNonRoot != true, seccompProfile
Warning: loan-api-7c9f6d5b8-2xkpl (and 3 other pods): allowPrivilegeEscalation != false, unrestricted capabilities, runAsNonRoot != true, seccompProfile
namespace/loans labeled (server dry run)
```

Existing pods are never killed when you add an enforce label. Only new pods are checked, which is exactly why a dry run first is so important: the next deploy or node drain is when things would break.

> **Note**
> 
> Pod Security Admission is deliberately simple: three levels, set per namespace. For finer rules, such as only allowing images from your own registry or requiring resource limits, teams add a policy engine like Kyverno or OPA Gatekeeper. On OpenShift, the same job is done by Security Context Constraints, and normal pods get the restricted-v2 SCC by default.

---

## 7. Yash's Cluster, Fixed Properly

Three weeks was enough once the work was split into clear steps.

1. **Measure:** server dry runs with `restricted` on all 14 namespaces gave a list of every failing pod and why.
2. **Warn everywhere:** added `warn` and `audit` labels for `restricted`, so developers saw problems on every apply.
3. **Fix images:** added numeric `USER` lines to 11 Dockerfiles and moved apps off ports below 1024.
4. **Fix specs:** one shared Helm helper added the restricted `securityContext` to every chart.
5. **Remove hostPath:** apps now log to stdout and Fluent Bit, running in its own namespace at `privileged`, collects the logs.
6. **Enforce:** application namespaces at `restricted`, the monitoring namespace at `baseline`, versions pinned.

When the testers returned, they used the same PDF bug and got a shell again. This time they found user 10001, no capabilities, a read only file system and no host mounts. Their attempt to start a privileged debug pod with a stolen token was refused at the API server. The retest marked the node takeover finding as closed, and the bank partnership went live on schedule.

> 💡 **What changed**
> 
> The application bug was still there on retest day, and that is the point. Pod security assumes apps will have bugs and makes sure one broken container stays one broken container, not a broken node.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: containers share the host kernel, so root in a container is a real risk.
- Reality: PodSecurityPolicy was removed in 1.25; Pod Security Admission replaced it.
- Reality: enforce only checks new pods, so a dry run is needed before every change.
- Reality: most apps run fine under restricted after small image and spec changes.

**❌ Cons**

- Myth: root inside a container is harmless because it is isolated.
- Myth: PodSecurityPolicy is still the way to secure pods.
- Myth: adding an enforce label instantly removes risky running pods.
- Myth: restricted is too strict for real applications.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Setting only the enforce label | Deployments apply fine but pods never start | Always add warn and audit too |
| Using a named USER in the image | runAsNonRoot cannot verify it and the pod fails | Use a numeric UID like 10001 |
| Not pinning enforce-version | A cluster upgrade tightens rules without warning | Pin to your version and bump on purpose |
| Putting everything at privileged to unblock a deploy | Every namespace becomes a node takeover risk | Use privileged only for system agents |
| Read only root without a writable /tmp | Apps crash when writing temp files | Mount an emptyDir at /tmp |

---

## 9. Interview Questions on This Topic

Expect at least one of these in any Kubernetes security round.

| Question | What a strong answer includes |
|---|---|
| What replaced PodSecurityPolicy? | Pod Security Admission with privileged, baseline and restricted levels |
| Three PSA modes? | enforce rejects, audit logs, warn shows a kubectl warning |
| Why does my Deployment have no pods? | PSA rejects pods, not Deployments; check ReplicaSet FailedCreate events |
| What does restricted require? | Non root, no privilege escalation, drop ALL, seccomp RuntimeDefault, safe volumes |
| How do you roll it out safely? | warn and audit first, fix, server dry run, then enforce with a pinned version |

#### A weak answer and a strong one

> Pod security means we do not run containers as root and we use security contexts.

> I label each namespace with a Pod Security Standard through Pod Security Admission: restricted for our apps, baseline for tools we cannot change and privileged only for system agents. Restricted forces non root, no privilege escalation, dropped capabilities and seccomp. I roll out with warn and audit, check with a server side dry run and then enforce with a pinned version. In my last role this closed a pen test finding where one root pod with hostPath reached the node.

---

## 10. Try This Today

About 30 minutes on a laptop, at no cost.

- **Create a cluster:** `kind create cluster --name psa-lab`, then `kubectl create namespace loans`.
- **Turn on enforce:** `kubectl label namespace loans pod-security.kubernetes.io/enforce=restricted`.
- **Try a bad pod:** `kubectl run bad -n loans --image=nginx` and read the Forbidden message line by line.
- **Fix it:** apply the Deployment from section 5 with an image you can run, such as `nginxinc/nginx-unprivileged`, keeping the restricted securityContext, and confirm the pods start.
- **Stretch goal:** add the `warn` label to the `default` namespace and run a server side dry run against it.

---

## 11. Key Takeaways

- Containers share the node's kernel, so pod settings decide whether one bug stays inside one container.
- privileged, hostPath, host namespaces, root users and extra capabilities are the main paths to a node.
- Pod Security Admission applies privileged, baseline or restricted per namespace in enforce, audit and warn modes.
- PSA checks pods, not Deployments, so look for FailedCreate events when pods do not appear.
- Roll out with warn and audit, prove with a server dry run, then enforce with a pinned version.
- Next up is **Network Policies**, which control which pods may talk to which, so a compromised pod cannot reach everything on the network.
