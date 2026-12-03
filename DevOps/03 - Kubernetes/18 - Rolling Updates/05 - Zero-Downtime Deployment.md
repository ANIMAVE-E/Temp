# Zero-Downtime Deployment

*Kubernetes › Rolling Updates*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-zero-downtime-deployment

Samar was the only DevOps engineer on the checkout team of an online grocery company in Hyderabad. The checkout service, a Spring Boot app, ran as 12 Pods on Amazon EKS behind an Application Load Balancer. The team shipped three times a day, and every release used the default RollingUpdate strategy. On paper, that meant zero downtime.

The dashboards told a different story. Every deploy produced a burst of 502 and 503 errors lasting about 90 seconds, roughly 180 failed requests each time. About 40 of those were customers pressing Pay. The finance team estimated ₹2.6 lakh of abandoned carts in a single week, and the product manager asked the question nobody wanted: "If Kubernetes does rolling updates, why do customers see errors?"

The honest answer: a rolling update only controls the order in which Pods are swapped. Whether a request gets dropped depends on smaller settings around startup, shutdown and the load balancer. This topic walks through them the way Samar fixed it.

![Map of this topic. A black header node reads Zero-Downtime Deployment and points to six parts. Where requests die, the four gaps. Beyond the Pod, the ALB and the database. Safe startup, probes come first. Proving it, Samar's checkout fix. Safe shutdown, preStop and SIGTERM. And interview questions, what they really ask.](../images/kubernetes-zero-downtime-deployment/1796029253187-30961935.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Zero-Downtime Deployment Means

> 💡 **In one line**
> 
> Zero-downtime deployment means replacing every Pod of a running service with a new version while every user request, including the ones already in progress, still gets a correct response.

Notice the bar. It is not "some Pods were always running". It is "no request failed because of the deploy". A Deployment with 12 healthy Pods can still drop requests if a new Pod gets traffic too early, or an old Pod dies halfway through answering someone.

Kubernetes gives you all the pieces to reach that bar, but none of them is fully switched on by default. The default grace period is 30 seconds, there is no readiness probe unless you write one, and there is no preStop hook at all. Zero downtime is something you configure, not something you get.

---

## 2. The Four Gaps Where Requests Die

Almost every dropped request during a rollout falls into one of these gaps.

| Gap | What happens | What closes it |
|---|---|---|
| New Pod gets traffic too early | Container is running but the app is still booting, so requests fail | startupProbe and readinessProbe |
| Old Pod killed mid-request | App exits on SIGTERM without finishing work in progress | Graceful shutdown in the app plus a long enough grace period |
| Endpoint removal race | Pod starts shutting down while kube-proxy or the load balancer still routes to it | A preStop sleep before SIGTERM |
| Too few Pods during the swap | Capacity drops, the remaining Pods overload and time out | maxUnavailable: 0, maxSurge and a PodDisruptionBudget |

A fifth gap has nothing to do with Pods: old and new versions must run side by side against the same database. Section 6 covers it.

---

## 3. Safe Startup: Probes and minReadySeconds

A new Pod should receive traffic only when it can actually serve it. Here is the Deployment Samar ended up with. Each setting is explained below.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
  namespace: shop
spec:
  replicas: 12
  minReadySeconds: 10
  progressDeadlineSeconds: 600
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 3
      maxUnavailable: 0
  selector:
    matchLabels:
      app: checkout
  template:
    metadata:
      labels:
        app: checkout
    spec:
      terminationGracePeriodSeconds: 45
      containers:
        - name: checkout
          image: registry.example.in/checkout:7.4.1
          ports:
            - containerPort: 8080
          startupProbe:
            httpGet:
              path: /actuator/health/liveness
              port: 8080
            periodSeconds: 5
            failureThreshold: 24
          readinessProbe:
            httpGet:
              path: /actuator/health/readiness
              port: 8080
            periodSeconds: 5
            failureThreshold: 2
          lifecycle:
            preStop:
              sleep:
                seconds: 15
          resources:
            requests:
              cpu: 500m
              memory: 1Gi
```

*checkout-deployment.yaml: rollout settings, probes and a preStop hook for a Spring Boot service.*

- **startupProbe:** gives a slow app up to 120 seconds (24 checks every 5 seconds) to boot. Readiness and liveness checks wait until it passes.
- **readinessProbe:** decides whether the Pod's IP sits in the Service's EndpointSlice. Only Ready Pods get traffic from the Service.
- **minReadySeconds: 10:** the Pod must stay Ready for 10 seconds before the Deployment counts it as Available. A Pod that passes one check and then crashes does not count.
- **maxUnavailable: 0 and maxSurge: 3:** up to 3 extra Pods start first, and an old Pod leaves only after a new one is Available, so capacity never drops below 12.

![Startup chain of a new Pod from top to bottom. Container starts and the JVM begins warming up. The startupProbe passes because the app has finished booting. The readinessProbe passes and the Pod joins the EndpointSlice, highlighted in yellow. minReadySeconds keeps it Ready for 10 seconds. Finally the Pod counts as Available, shown in black, and one old Pod may now leave.](../images/kubernetes-zero-downtime-deployment/1796029253981-376696529.png)

*A new Pod must clear every step before the Deployment removes an old one.*

The Spring Boot side needs two things: the probe endpoints, and graceful shutdown so that SIGTERM finishes in-flight requests instead of cutting them off.

```yaml
server:
  shutdown: graceful
spring:
  lifecycle:
    timeout-per-shutdown-phase: 25s
management:
  endpoint:
    health:
      probes:
        enabled: true
```

*application.yaml: graceful shutdown and Kubernetes probe endpoints in Spring Boot.*

---

## 4. Safe Shutdown: preStop, SIGTERM and the Grace Period

When an old Pod is deleted, two things start at the same moment and nothing makes them wait for each other. The control plane removes the Pod from the EndpointSlice, and every node's kube-proxy plus any external load balancer must then catch up. In parallel, the kubelet starts stopping the container.

![Shutdown of an old Pod. A black node, Pod deleted and marked Terminating, splits into two paths. On the endpoint path, the EndpointSlice drops the Pod, then routing updates as kube-proxy and the ALB stop sending traffic. On the kubelet path, highlighted in yellow, the preStop hook sleeps 15 seconds, then SIGTERM reaches the app, which finishes in-flight requests. Both paths meet at a black node, clean exit before the 45 second grace period ends.](../images/kubernetes-zero-downtime-deployment/1796029254711-671134686.png)

*The preStop sleep gives the endpoint path time to finish before the app stops accepting work.*

Without a preStop hook, the app gets SIGTERM at once and stops listening, while kube-proxy and the load balancer keep sending requests for a few more seconds. That was Samar's 502 burst.

| Phase | Time used | Why |
|---|---|---|
| preStop sleep | 15 seconds | Lets the EndpointSlice change reach every node and the ALB |
| Spring graceful shutdown | Up to 25 seconds | Finishes requests already in progress |
| Safety margin | 5 seconds | Room for slow requests and JVM exit |
| terminationGracePeriodSeconds | 45 seconds total | After this the kubelet sends SIGKILL |

The grace period countdown starts when the Pod is marked Terminating and includes the preStop time. If you set a 15 second sleep and leave the grace period at the default 30, the app has only 15 seconds left to drain.

> **Note**
> 
> The `sleep` action under preStop is built into Kubernetes and is on by default from version 1.30. On older clusters people use `exec` with `sleep 15`, which fails on distroless images that have no sleep binary inside.

---

## 5. Keeping Capacity Up: Surge, Unavailable and PDBs

Rollouts are not the only time Pods disappear. Node upgrades, cluster autoscaler scale downs and `kubectl drain` evict Pods too. These are called voluntary disruptions, and a **PodDisruptionBudget** limits how many Pods they can take at once.

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: checkout
  namespace: shop
spec:
  maxUnavailable: 1
  selector:
    matchLabels:
      app: checkout
```

*checkout-pdb.yaml: never evict more than one checkout Pod at a time.*

| Setting | Protects against | Does not cover |
|---|---|---|
| maxUnavailable: 0 in the Deployment | Losing capacity during your own rollout | Node drains and autoscaler evictions |
| maxSurge | Slow rollouts, by adding new Pods first | Clusters with no spare CPU or memory |
| PodDisruptionBudget | Drains and evictions through the Eviction API | Rollouts, node crashes, OOM kills |

One trap: with `maxUnavailable: 0`, surge Pods need spare capacity. Without it they sit in Pending and the rollout stalls until `progressDeadlineSeconds` marks it failed. Users are fine, but the release never finishes.

---

## 6. Beyond the Pod: Load Balancers and Database Changes

On EKS with the AWS Load Balancer Controller and `target-type: ip`, the ALB sends traffic straight to Pod IPs. kube-proxy is not in that path at all, so the ALB's own target registration matters.

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: checkout
  namespace: shop
  annotations:
    alb.ingress.kubernetes.io/scheme: internet-facing
    alb.ingress.kubernetes.io/target-type: ip
    alb.ingress.kubernetes.io/target-group-attributes: deregistration_delay.timeout_seconds=30
spec:
  ingressClassName: alb
  rules:
    - host: checkout.example.in
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: checkout
                port:
                  number: 80
```

*checkout-ingress.yaml: ALB routes to Pod IPs and drains a deregistered target for up to 30 seconds.*

- **Deregistration delay:** when a Pod is terminating, the controller deregisters its IP and the ALB keeps in-flight requests alive for up to 30 seconds while sending no new ones.
- **Pod readiness gates:** label the namespace with `kubectl label namespace shop elbv2.k8s.aws/pod-readiness-gate-inject=enabled` and new Pods stay not Ready until the ALB reports their target as healthy. Without it, a rollout can finish before the ALB has a single healthy new target.

The database is the other half. During a rollout, version 7.4.0 and 7.4.1 serve traffic together. If 7.4.1 renames a column, every request that lands on an old Pod fails. Teams use the **expand and contract** pattern: first release a change that adds the new column and writes to both, then switch reads, and only in a later release drop the old column.

> 💡 **The mental model**
> 
> A rollout is safe only when each Pod is ready before it is added, done before it is removed, and compatible with every other version running next to it. Probes handle the first, preStop and graceful shutdown handle the second, and backward compatible changes handle the third.

---

## 7. Proving It: Samar's Checkout Fix

Reading YAML is not proof. Samar wrote a small script that hits the service in a loop through the real ALB and counts anything that is not HTTP 200.

```bash
#!/usr/bin/env bash
set -euo pipefail

url="${1:?usage: deploy-probe.sh URL [seconds]}"
duration="${2:-180}"
end=$((SECONDS + duration))
ok=0
failed=0

while (( SECONDS < end )); do
  status=$(curl -s -o /dev/null -w '%{http_code}' --max-time 3 "$url" || true)
  if [[ "$status" == "200" ]]; then
    ok=$((ok + 1))
  else
    failed=$((failed + 1))
    echo "$(date +%T) got HTTP $status"
  fi
done

echo "total=$((ok + failed)) ok=$ok failed=$failed"
```

*deploy-probe.sh: counts failed requests while a rollout runs.*

Samar ran it in the background from a laptop against the staging URL, triggered a rollout, and waited for both to finish.

```bash
./deploy-probe.sh https://checkout.staging.example.in/actuator/health/readiness 180 &
kubectl -n shop rollout restart deployment/checkout
kubectl -n shop rollout status deployment/checkout --timeout=10m
wait
```

Before the fix, on the staging EKS cluster, the probe output looked like this. Your timestamps and counts will differ.

```plaintext
14:02:41 got HTTP 502
14:02:41 got HTTP 502
14:02:58 got HTTP 503
14:03:20 got HTTP 502
total=2214 ok=2187 failed=27
```

After applying the new Deployment, the Spring settings, the readiness gate label and the PDB, the same test with the same 12 replicas showed this.

```plaintext
deployment.apps/checkout restarted
Waiting for deployment "checkout" rollout to finish: 3 out of 12 new replicas have been updated...
Waiting for deployment "checkout" rollout to finish: 9 out of 12 new replicas have been updated...
Waiting for deployment "checkout" rollout to finish: 11 of 12 updated replicas are available...
deployment "checkout" successfully rolled out
total=2198 ok=2198 failed=0
```

The steps Samar followed, in order:

1. **Measure first:** run the probe script during a normal rollout and record the failure count.
2. **Fix startup:** add a startupProbe, a real readinessProbe and `minReadySeconds`.
3. **Fix capacity:** set `maxUnavailable: 0` with a surge, and add a PodDisruptionBudget.
4. **Fix shutdown:** enable graceful shutdown in the app, add a preStop sleep and raise the grace period to cover both.
5. **Fix the edge:** enable ALB readiness gates and check the deregistration delay.
6. **Measure again:** repeat the test until three rollouts in a row show zero failures.

The next week the team shipped at 7 PM, during the evening grocery rush, and the 502 graph stayed flat. The ₹2.6 lakh problem turned into a single line in the release checklist: run the probe.

---

## 8. Common Myths

**✅ Pros**

- Reality: RollingUpdate only orders the swap; probes and graceful shutdown decide whether requests survive it.
- Reality: the endpoint removal and SIGTERM happen in parallel, so a short preStop delay is usually needed.
- Reality: a liveness probe restarts broken containers; the readiness probe is what decides who gets traffic.
- Reality: zero downtime also needs backward compatible database and API changes between versions.

**❌ Cons**

- Myth: using a Deployment automatically gives you zero downtime.
- Myth: Kubernetes stops routing to a Pod before it sends SIGTERM.
- Myth: a liveness probe is enough to protect users during a rollout.
- Myth: if the YAML is perfect, any code change can roll out safely.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Readiness probe hits the same URL as liveness, or none at all | Pods get traffic before warm up, or are never pulled out when overloaded | Use a separate readiness endpoint that checks the app can serve |
| preStop sleep longer than the grace period | SIGKILL arrives while the app is still draining | Make the grace period cover the sleep plus the app's shutdown time |
| Shell form CMD in the Dockerfile | sh is PID 1 and may not pass SIGTERM to the app, so it is killed at the deadline | Use exec form, for example CMD ["java", "-jar", "app.jar"] |
| Readiness checks the database and every dependency | One slow dependency marks every Pod unready at once | Check only what this Pod needs to answer requests |
| Testing with kubectl port-forward | port-forward talks to one Pod, so the test breaks when that Pod is replaced | Test through the real Service, Ingress or load balancer |

---

## 10. Interview Questions on This Topic

This often comes up as "your deploys cause errors, what do you check?"

| Question | What a strong answer includes |
|---|---|
| Why can a RollingUpdate still drop requests? | Early traffic to unready Pods, SIGTERM before endpoint removal, no graceful shutdown |
| What does a preStop sleep solve? | The race between EndpointSlice and load balancer updates and container shutdown |
| How do terminationGracePeriodSeconds and preStop relate? | The grace period includes preStop time; SIGKILL follows when it ends |
| Readiness vs liveness vs startup probe? | Traffic gate, restart trigger, and boot time protection |
| Does a PDB protect rollouts? | No, it limits voluntary evictions like drains; rollouts use maxUnavailable |
| How do you prove zero downtime? | Continuous traffic through the real entry point during a rollout, counting non 200 responses |

#### A weak answer and a strong one

> I use a RollingUpdate Deployment and add a liveness probe, so Kubernetes keeps the app up during deploys.

> A RollingUpdate only orders the swap. I add a startup and readiness probe so new Pods get traffic only when ready, set maxUnavailable to 0 with a surge, enable graceful shutdown in the app, and add a preStop sleep because endpoint removal and SIGTERM happen in parallel. The grace period covers both. On EKS I also enable ALB readiness gates. Then I prove it with a traffic loop during a rollout; last quarter that took our checkout errors per deploy from 27 to zero.

---

## 11. Try This Today

- **Create a cluster:** install kind and run `kind create cluster --name zdt`.
- **Deploy:** create a Deployment of `nginx:1.27` with 4 replicas and a ClusterIP Service called `web`, with no probes and no preStop hook.
- **Load it:** start a shell inside the cluster with `kubectl run probe -it --rm --image=nicolaka/netshoot -- bash`, paste `deploy-probe.sh`, and run it against `http://web` for 120 seconds.
- **Roll out:** in another terminal run `kubectl rollout restart deployment/web` a few times and note the failure count.
- **Fix and repeat:** add a readinessProbe on port 80, a preStop sleep of 5 seconds, `maxUnavailable: 0`, and run the same test. Compare the two numbers.

---

## 12. Key Takeaways

- Zero downtime means no request fails because of a deploy, not just that some Pods stayed up.
- startupProbe, readinessProbe and minReadySeconds keep traffic away from new Pods until they can really serve it.
- Endpoint removal and SIGTERM run in parallel, so a preStop sleep plus graceful shutdown in the app closes the race.
- terminationGracePeriodSeconds includes the preStop time and must cover the whole drain.
- maxUnavailable: 0 protects rollouts, PodDisruptionBudgets protect drains, and expand and contract protects the database.
- Next up is **kubectl logs**, which shows how to read what your containers are printing, follow it live and find out why a Pod crashed.
