# Best Practices

*Kubernetes › YAML & Manifest Files*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-best-practices

Vanya was the site reliability engineer at an insurance tech company in Gurugram. The claims API ran on Amazon EKS with 3 replicas, and on paper that looked safe. On a Monday at 10:05 AM the team started a routine Kubernetes version upgrade, which replaces worker nodes one at a time. The first node drained in seconds. All 3 claims Pods had been scheduled on that same node.

The Pods were evicted together. Their replacements started on new nodes, but the app took 70 seconds to warm up and had no readiness probe, so the Service sent traffic to Pods that could not answer yet. Some new Pods were then killed by a liveness check that was too strict for the slow start. For 18 minutes the claims API returned errors, and about 4,200 claim submissions from agents and customers failed. The same week a security review found every container running as root with images tagged `latest`.

Nothing in the cluster was broken. The manifests simply left out the habits that make workloads safe to run, upgrade and audit. This final lesson of the course collects those habits into one checklist you can apply to any manifest.

![Map of this topic. A black header node named Best Practices points to six parts. Resources and images, requests, limits and pinned tags. Stay up during drains, PDB and topology spread. Health probes, startup, readiness and liveness. Validate before apply, CI, diff and Git. Security defaults, non root and the restricted profile. And interview questions, what they really ask.](../images/kubernetes-best-practices/1796031326841-791244421.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Best Practice Means for Manifests

> 💡 **In one line**
> 
> Kubernetes manifest best practices are a small set of settings and habits, such as resource requests, probes, security contexts, disruption budgets and validation in CI, that make a workload predictable to schedule, safe to update and hard to break by accident.

Kubernetes accepts a Deployment with just a name, a selector and an image. That minimal manifest runs, but it gives the scheduler no idea how big the Pod is, gives the Service no idea when the Pod is ready, and gives an attacker root inside the container. Every best practice in this lesson fills one of those gaps.

Think of it as a production readiness review. Before a manifest reaches a real cluster, it should answer five questions: how much does it need, how do we know it is healthy, what is it allowed to do, how does it survive maintenance, and who checked it.

---

## 2. Resources and Image Tags

#### Set requests on every container

The scheduler places Pods using **requests**. Without them it treats the Pod as tiny and can pack too many onto one node. **Limits** cap what a container may use. A container that goes over its memory limit is killed with `OOMKilled`; CPU over the limit is throttled, not killed.

```yaml
containers:
  - name: app
    image: registry.example.in/claims-api:3.8.2
    imagePullPolicy: IfNotPresent
    resources:
      requests:
        cpu: 300m
        memory: 512Mi
      limits:
        memory: 512Mi
```

*Requests from measured usage. Memory limit equals the memory request, so the Pod cannot grow into its neighbours' memory.*

| QoS class | When you get it | What it means under pressure |
|---|---|---|
| Guaranteed | Every container sets CPU and memory requests equal to limits | Evicted last when the node runs short |
| Burstable | At least one request or limit set, but not Guaranteed | Evicted after BestEffort Pods |
| BestEffort | No requests or limits at all | Evicted first |

Many teams set a memory limit but no CPU limit, because CPU limits can throttle latency sensitive apps even when the node has idle CPU. Whatever you pick, base the numbers on real usage from `kubectl top pods` or your monitoring, not on a guess.

#### Pin the image

A tag like `latest` can point to a different image tomorrow, so the same manifest may run different code on different nodes. Use a version tag like `3.8.2`, or pin by digest such as `claims-api:3.8.2@sha256:...` for strict environments. A pinned tag also makes `kubectl rollout undo` meaningful, because the previous template points at a real previous version.

---

## 3. Health Probes That Match the App

Probes tell Kubernetes about health. Each type has a different job, and Vanya's outage hit two of them.

- **startupProbe:** protects a slow starting app. Liveness and readiness checks wait until it succeeds. Here 24 failures times 5 seconds gives up to 2 minutes to start.
- **readinessProbe:** decides whether the Pod receives Service traffic. Failing it removes the Pod from endpoints but does not restart it.
- **livenessProbe:** restarts a container that is stuck. Keep it simple and cheap, and never make it depend on a database or another service.

```yaml
startupProbe:
  httpGet:
    path: /healthz
    port: http
  periodSeconds: 5
  failureThreshold: 24
readinessProbe:
  httpGet:
    path: /ready
    port: http
  periodSeconds: 5
  failureThreshold: 3
livenessProbe:
  httpGet:
    path: /healthz
    port: http
  periodSeconds: 10
  failureThreshold: 3
```

*Container level probes. The app exposes `/ready` for traffic decisions and `/healthz` for basic process health.*

Measure the real startup time before choosing numbers. The claims API took 70 seconds, so a liveness probe that started checking after 10 seconds and killed after 30 was guaranteed to fail during a cold start.

---

## 4. Security Defaults

Containers should run with the least privilege that still works. Kubernetes publishes the **Pod Security Standards** in three levels: privileged, baseline and restricted. The built in Pod Security Admission controller enforces them per namespace with a label.

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: claims
  labels:
    pod-security.kubernetes.io/enforce: restricted
    pod-security.kubernetes.io/enforce-version: latest
```

*Pods in the claims namespace must now meet the restricted profile, or they are rejected.*

The restricted profile requires a non root user, `allowPrivilegeEscalation: false`, all Linux capabilities dropped, and a seccomp profile of `RuntimeDefault` or `Localhost`. If a Deployment breaks those rules, apply prints a warning, and the ReplicaSet cannot create Pods. On Vanya's cluster the old manifest gave this:

```plaintext
Warning: would violate PodSecurity "restricted:latest": allowPrivilegeEscalation != false (container "app" must set securityContext.allowPrivilegeEscalation=false), unrestricted capabilities (container "app" must set securityContext.capabilities.drop=["ALL"]), runAsNonRoot != true (pod or container "app" must set securityContext.runAsNonRoot=true), seccompProfile (pod or container "app" must set securityContext.seccompProfile.type to "RuntimeDefault" or "Localhost")
deployment.apps/claims-api configured
```

Two more habits help. Set `readOnlyRootFilesystem: true` and mount an emptyDir for the few paths the app writes to, such as `/tmp`. And set `automountServiceAccountToken: false` for apps that never call the Kubernetes API, so a compromised container has no token to steal. Keep Secrets out of Git in plain text; use an external secrets tool or encrypted files instead.

---

## 5. Stay Up During Drains and Rollouts

Three replicas only protect you if they do not all fail together. Two settings make that true.

- **PodDisruptionBudget:** tells the eviction API how many Pods must stay available. With `minAvailable: 2` out of 3, a drain can evict only one claims Pod at a time.
- **topologySpreadConstraints:** asks the scheduler to spread Pods across zones or nodes, so one node or one zone cannot hold every replica.
- **Rolling update settings:** `maxUnavailable: 0` with `maxSurge: 1` means a new Pod must be ready before an old one goes away.

![A safe node drain in two rows. First row: kubectl drain starts a node upgrade. The eviction API, in yellow, checks the PodDisruptionBudget. One Pod is evicted while 2 of 3 are still serving. Second row: a replacement Pod is spread to another zone. The final black node shows readiness passing, after which the next eviction is allowed.](../images/kubernetes-best-practices/1796031327603-336547716.png)

*The PDB turns an all at once eviction into one Pod at a time, gated on readiness.*

When a drain would break the budget, kubectl waits and retries instead of evicting. During Vanya's next upgrade, the second node drained while the Pod moved off the first node was still starting, so the budget was already used up. The output looked like this, from a kubectl 1.34 client; names will differ:

```bash
kubectl drain ip-10-20-31-14.ap-south-1.compute.internal --ignore-daemonsets --delete-emptydir-data
```

```plaintext
node/ip-10-20-31-14.ap-south-1.compute.internal cordoned
evicting pod claims/claims-api-6d8f7b9c5c-q2x7m
error when evicting pods/"claims-api-6d8f7b9c5c-q2x7m" -n "claims" (will retry after 5s): Cannot evict pod as it would violate the pod's disruption budget.
evicting pod claims/claims-api-6d8f7b9c5c-q2x7m
pod/claims-api-6d8f7b9c5c-q2x7m evicted
node/ip-10-20-31-14.ap-south-1.compute.internal drained
```

> **Note**
> 
> A PDB with minAvailable equal to the replica count blocks drains forever. Always leave room for at least one Pod to be evicted.

---

## 6. Validate Before You Apply

The cheapest place to catch a bad manifest is the pull request. Keep every manifest in Git, and let the pipeline check it before anyone merges.

```yaml
name: manifests
on:
  pull_request:
    paths:
      - "k8s/**"
jobs:
  validate:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - name: Lint YAML
        run: pipx run yamllint -d relaxed k8s/
      - name: Install kubeconform
        run: |
          curl -sSL -o kc.tar.gz https://github.com/yannh/kubeconform/releases/download/v0.6.7/kubeconform-linux-amd64.tar.gz
          tar xzf kc.tar.gz kubeconform
          sudo mv kubeconform /usr/local/bin/
      - name: Validate schemas
        run: kubeconform -strict -summary k8s/
```

*.github/workflows/manifests.yml: runs on every pull request that touches the k8s folder.*

![Manifest checks before they reach the cluster, in two rows. First row: a pull request changes the k8s folder. yamllint checks syntax and indentation. kubeconform, in yellow, checks every object against the Kubernetes schema in strict mode. Second row: a human reviews the diff and merges. The final black node shows the change applied from Git so the cluster matches the repository.](../images/kubernetes-best-practices/1796031328513-477403986.png)

*Machines catch typos and wrong fields; humans review intent.*

Against a real cluster, two more checks are worth running before apply:

```bash
kubectl diff -f k8s/claims-api/
kubectl apply -f k8s/claims-api/ --dry-run=server
```

*`diff` shows what will change. A server dry run passes the objects through admission, including Pod Security, without saving them.*

Teams that go one step further use GitOps tools such as Argo CD or Flux, which apply what is in Git and flag drift when someone changes the cluster by hand. Either way, Git becomes the single source of truth.

---

## 7. Vanya's Manifest, Rebuilt

Vanya rewrote the claims API manifest using every habit above. Two weeks later the next node upgrade ran during business hours with zero failed claims.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-api
  namespace: claims
  labels:
    app.kubernetes.io/name: claims-api
    app.kubernetes.io/part-of: claims
spec:
  replicas: 3
  revisionHistoryLimit: 5
  selector:
    matchLabels:
      app.kubernetes.io/name: claims-api
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
  template:
    metadata:
      labels:
        app.kubernetes.io/name: claims-api
        app.kubernetes.io/part-of: claims
    spec:
      serviceAccountName: claims-api
      automountServiceAccountToken: false
      terminationGracePeriodSeconds: 40
      securityContext:
        runAsNonRoot: true
        runAsUser: 10001
        seccompProfile:
          type: RuntimeDefault
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: topology.kubernetes.io/zone
          whenUnsatisfiable: ScheduleAnyway
          labelSelector:
            matchLabels:
              app.kubernetes.io/name: claims-api
      containers:
        - name: app
          image: registry.example.in/claims-api:3.8.2
          ports:
            - name: http
              containerPort: 8080
          resources:
            requests:
              cpu: 300m
              memory: 512Mi
            limits:
              memory: 512Mi
          securityContext:
            allowPrivilegeEscalation: false
            readOnlyRootFilesystem: true
            capabilities:
              drop: ["ALL"]
          startupProbe:
            httpGet:
              path: /healthz
              port: http
            periodSeconds: 5
            failureThreshold: 24
          readinessProbe:
            httpGet:
              path: /ready
              port: http
            periodSeconds: 5
          livenessProbe:
            httpGet:
              path: /healthz
              port: http
            periodSeconds: 10
          volumeMounts:
            - name: tmp
              mountPath: /tmp
      volumes:
        - name: tmp
          emptyDir: {}
---
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: claims-api
  namespace: claims
spec:
  minAvailable: 2
  selector:
    matchLabels:
      app.kubernetes.io/name: claims-api
```

*claims-api.yaml: the production ready Deployment and its PodDisruptionBudget.*

1. **Measure first:** a week of metrics showed about 220m CPU and 380 MiB memory per Pod, so requests became 300m and 512Mi.
2. **Pin the image:** `latest` became `3.8.2`, built and tagged by the pipeline.
3. **Probe honestly:** a startup probe allows 2 minutes, readiness gates traffic, liveness only checks the process.
4. **Lock it down:** non root user, no privilege escalation, all capabilities dropped, read only root filesystem, namespace set to restricted.
5. **Spread and budget:** Pods spread across zones, a PDB keeps 2 of 3 running, rollouts never drop below 3 ready Pods.
6. **Gate in CI:** yamllint and kubeconform on every pull request, then `kubectl diff` before the merge goes out.

> 💡 **Why it held**
> 
> The upgrade itself did not change. The same nodes were drained in the same order. What changed was that the manifest now told Kubernetes how big the Pods were, when they were ready, and how many had to stay up. With that information, the platform did the safe thing on its own.

---

## 8. Common Myths

**✅ Pros**

- Reality: three replicas on one node fail together; spread and a PDB make replicas real.
- Reality: a liveness probe that checks dependencies can restart healthy Pods during a database blip.
- Reality: the restricted profile works for most apps after small changes like a writable emptyDir.
- Reality: CI checks take seconds and catch most typos long before a cluster sees them.

**❌ Cons**

- Myth: more replicas alone means high availability.
- Myth: a liveness probe should test everything the app depends on.
- Myth: running as non root breaks most real applications.
- Myth: validation slows teams down, so apply and fix in the cluster.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No resource requests | Pods pile onto one node and get evicted first | Set requests from measured usage |
| Using the latest tag | Different nodes run different code; rollback is meaningless | Pin a version tag or digest |
| Liveness probe with no startup probe | Slow apps are killed during every cold start | Add a startup probe sized to real startup time |
| PDB minAvailable equal to replicas | Node drains hang forever | Allow at least one Pod to be evicted |
| Running containers as root | A container escape has far more power | runAsNonRoot, drop ALL capabilities, restricted namespace |
| Editing live objects with kubectl edit | Git and the cluster drift apart | Change Git, review, then apply |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What do you check in a manifest before production? | Requests, pinned image, three probes, security context, PDB, spread, validation |
| Requests vs limits? | Requests for scheduling, limits as caps; memory over limit is OOMKilled, CPU is throttled |
| Readiness vs liveness vs startup? | Traffic gating, restart on hang, protection for slow starts |
| How do you keep an app up during node upgrades? | PDB, topology spread, maxUnavailable 0, readiness probes |
| How do you enforce security standards? | Pod Security Admission labels, restricted profile, CI checks |

#### A weak answer and a strong one

> I make sure the Deployment has enough replicas and the image builds correctly.

> I go through a checklist: requests set from real metrics and a memory limit, a pinned image tag, a startup probe sized to the real boot time with readiness and liveness doing separate jobs, a restricted security context, a PDB and zone spread so drains take one Pod at a time, and kubeconform plus kubectl diff in the pipeline. I learned the PDB part the hard way when all three replicas sat on one node during an upgrade.

The strong answer is a concrete checklist in a sensible order, and it ends with a real outage that explains why each item matters.

---

## 11. Try This Today

About 40 minutes on a free kind or minikube cluster.

- **Restrict a namespace:** create a namespace with the `pod-security.kubernetes.io/enforce: restricted` label, apply a plain nginx Deployment there, and read the warning.
- **Fix it:** switch to `nginxinc/nginx-unprivileged:1.27`, which listens on 8080 as a non root user, then add the security context from Vanya's manifest and an emptyDir for `/tmp`.
- **Add a PDB:** set 3 replicas and `minAvailable: 2`, then on a multi node kind cluster run `kubectl drain` on a worker with `--ignore-daemonsets` and watch the evictions.
- **Validate:** run `kubeconform -strict -summary` on your folder and fix anything it reports.

---

## 12. Key Takeaways

- Set requests from real usage on every container, and pin image tags so rollbacks mean something.
- Use startup, readiness and liveness probes for their separate jobs, sized to how the app really behaves.
- Run as non root with escalation off and capabilities dropped, and enforce the restricted profile per namespace.
- A PodDisruptionBudget, topology spread and maxUnavailable 0 keep replicas serving during drains and rollouts.
- Keep manifests in Git and validate them in CI with yamllint, kubeconform, kubectl diff and a server dry run.
- This completes the **Kubernetes** course. You now have the full path from your first Pod to production ready manifests, so pick one real service and run it through this checklist this week.
