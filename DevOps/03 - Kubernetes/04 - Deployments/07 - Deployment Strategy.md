# Deployment Strategy

*Kubernetes › Deployments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-deployment-strategy

Saanvi was a site reliability engineer at a stock broking app in Mumbai. Indian markets open at 9:15 AM, and in the first ten minutes the order router handles more traffic than in most full afternoons. One Tuesday a release of the order router went out at 9:05 AM with the default RollingUpdate strategy. Version 4.6.0 changed the shape of one JSON field that the mobile app read, and the new app build that understood it was already live in the Play Store.

For six minutes, while the rollout replaced 10 Pods two at a time, requests bounced between old and new Pods. Users on the new app build hit old Pods and saw blank order screens. About 40,000 users were affected, and the support team logged 1,900 complaints before 9:30 AM. The release itself was fine. The strategy was wrong for that change. Saanvi spent the next week writing down which strategy each service should use, and this topic follows that work.

![Map of this topic. A black header node labelled Deployment Strategy points to six parts. RollingUpdate, with maxSurge and maxUnavailable. Recreate, stop all and then start. Blue green, switch the Service. Canary, a small slice first. Strategy at work, Saanvi's market open. Interview questions, what they really ask.](../images/kubernetes-deployment-strategy/1796028795780-194902061.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Deployment Strategy Is

> 💡 **In one line**
> 
> A deployment strategy is the plan for replacing running Pods of the old version with Pods of the new version: how many change at once, whether both versions ever run together, and how fast you can go back.

A Kubernetes Deployment supports exactly two values in `spec.strategy.type`: **RollingUpdate**, the default, and **Recreate**. Blue green and canary are not fields you can set on a Deployment. They are patterns that teams build from two Deployments, Services and traffic rules, or with tools like Argo Rollouts and Flagger.

Each strategy trades three things against each other: downtime, extra capacity and risk. No single choice is best for every service, which is exactly what Saanvi learned on that Tuesday.

> The question is never which strategy is best. It is which strategy fits this change to this service.

---

## 2. RollingUpdate: Replace a Few at a Time

RollingUpdate brings up new Pods and removes old ones in small batches, so the service stays up. Two fields control the pace.

- **maxSurge:** how many extra Pods may exist above the desired count during the rollout. Default 25%, rounded up.
- **maxUnavailable:** how many Pods below the desired count may be unavailable. Default 25%, rounded down.

With 10 replicas and the defaults, Kubernetes may run up to 13 Pods and must keep at least 8 available. Saanvi's team now uses `maxUnavailable: 0` so full capacity is never lost during market hours.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-router
  namespace: trading
spec:
  replicas: 10
  minReadySeconds: 15
  selector:
    matchLabels:
      app: order-router
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 2
      maxUnavailable: 0
  template:
    metadata:
      labels:
        app: order-router
    spec:
      containers:
        - name: order-router
          image: registry.example.com/trading/order-router:4.6.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /ready
              port: 8080
            periodSeconds: 5
```

*order-router: at most 2 extra Pods, never fewer than 10 available, and each new Pod must stay ready for 15 seconds.*

```bash
kubectl -n trading get deployment order-router -o jsonpath='{.spec.strategy}{"\n"}'
```

On a cluster where nobody set the strategy, the output shows the defaults the API server filled in.

```plaintext
{"rollingUpdate":{"maxSurge":"25%","maxUnavailable":"25%"},"type":"RollingUpdate"}
```

| Setting | Effect | Good for |
|---|---|---|
| maxSurge 25%, maxUnavailable 25% | Balanced speed, small capacity dip | Most stateless services |
| maxSurge 2, maxUnavailable 0 | Never below full capacity, needs spare room | Busy services at peak hours |
| maxSurge 0, maxUnavailable 1 | No extra Pods, one down at a time | Tight clusters with no spare room |
| maxSurge 100%, maxUnavailable 0 | Starts a full new set, then removes old | Fast switch when capacity is cheap |

> **Note**
> 
> RollingUpdate always runs old and new versions side by side for a while. It is safe only when both versions can serve the same clients and read the same data. Readiness probes and minReadySeconds decide when a new Pod counts as available, so a rollout is only as safe as its probe.

---

## 3. Recreate: Stop Everything, Then Start

Recreate deletes every old Pod first and creates new Pods only after the old ones are gone. There is a gap with zero Pods, so there is downtime. In return, two versions never run at the same time.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: contract-notes
  namespace: trading
spec:
  replicas: 1
  selector:
    matchLabels:
      app: contract-notes
  strategy:
    type: Recreate
  template:
    metadata:
      labels:
        app: contract-notes
    spec:
      containers:
        - name: contract-notes
          image: registry.example.com/trading/contract-notes:2.1.0
          volumeMounts:
            - name: work
              mountPath: /var/lib/notes
      volumes:
        - name: work
          persistentVolumeClaim:
            claimName: contract-notes-work
```

*contract-notes: one Pod with a ReadWriteOnce volume, so the new Pod cannot start until the old one releases it.*

Recreate fits when running both versions together is impossible or dangerous:

- A ReadWriteOnce volume that only one node can mount at a time, where a surge Pod on another node would hang.
- A singleton worker that must never process the same job twice.
- A release that changes a schema or file format the old version cannot read, inside a planned maintenance window.

For contract-notes, the night batch that builds contract notes after trading closes, a 40 second gap at 11 PM costs nothing, so Recreate is the simple and correct choice.

---

## 4. Blue Green: Switch the Service in One Step

Blue green runs two full Deployments: blue is the current version, green is the new one. Both carry `app: order-router`, plus a `track` label of blue or green, and each Deployment's selector includes its track so the two never adopt each other's Pods. The Service selects only one track, so all new traffic goes to one version at a time.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: order-router
  namespace: trading
spec:
  selector:
    app: order-router
    track: blue
  ports:
    - port: 80
      targetPort: 8080
```

*The Service selects the blue track. Green runs fully but receives no user traffic yet.*

Saanvi's team starts green, tests it with `kubectl port-forward` and a smoke test suite, and then switches the selector.

```bash
kubectl -n trading patch service order-router -p '{"spec":{"selector":{"app":"order-router","track":"green"}}}'
kubectl -n trading get endpointslices -l kubernetes.io/service-name=order-router
```

*One patch moves the Service to green. The EndpointSlice now lists the green Pod IPs.*

```plaintext
service/order-router patched
NAME                 ADDRESSTYPE   PORTS   ENDPOINTS                             AGE
order-router-7xk2p   IPv4          8080    10.42.3.18,10.42.5.22,10.42.1.9 + 7 more...   92d
```

![Blue green layout from top to bottom. Users send mobile app requests to a black node, Service order-router with selector track green. A solid arrow goes to a yellow node, green Deployment, version 2, now live. A dotted arrow goes to a white node, blue Deployment, version 1, kept warm but getting no new traffic. The blue Deployment leads to a grey node, rollback path, patch the selector back to blue.](../images/kubernetes-deployment-strategy/1796028796632-940515246.png)

*One selector change moves new traffic. Blue stays warm for an instant rollback.*

Rollback is the same patch with `track: blue`, which takes effect in seconds because the blue Pods are still running. The cost is double capacity during the release. Existing keep alive connections can stay on blue Pods until they close, so the switch is near instant rather than perfectly atomic.

---

## 5. Canary: Send a Small Slice First

A canary release sends a small share of real traffic, say 5%, to the new version, watches error rate and latency, and increases the share only if the numbers stay healthy. A bad release then hurts 5% of users for ten minutes instead of everyone.

#### Simple canary with replica counts

Run 19 stable Pods and 1 canary Pod behind the same Service label, and roughly 5% of requests reach the canary. It works with nothing extra, but the split depends on Pod counts and is only approximate.

#### Exact weights with the Gateway API

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: pricing
  namespace: trading
spec:
  parentRefs:
    - name: public-gateway
      namespace: infra
  hostnames:
    - api.example.com
  rules:
    - matches:
        - path:
            type: PathPrefix
            value: /v1/quotes
      backendRefs:
        - name: pricing-stable
          port: 80
          weight: 95
        - name: pricing-canary
          port: 80
          weight: 5
```

*HTTPRoute sends 95% of quote requests to the stable Service and 5% to the canary Service.*

The Gateway API is the current Kubernetes standard for routing, and most gateway controllers support weighted `backendRefs`. Moving to 25% is a change to two numbers.

#### Automated steps with Argo Rollouts

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Rollout
metadata:
  name: pricing
  namespace: trading
spec:
  replicas: 10
  selector:
    matchLabels:
      app: pricing
  template:
    metadata:
      labels:
        app: pricing
    spec:
      containers:
        - name: pricing
          image: registry.example.com/trading/pricing:3.0.0
          ports:
            - containerPort: 8080
  strategy:
    canary:
      steps:
        - setWeight: 10
        - pause: {duration: 10m}
        - setWeight: 50
        - pause: {duration: 10m}
        - setWeight: 100
```

*An Argo Rollouts canary: 10%, wait 10 minutes, 50%, wait 10 minutes, then 100%.*

Argo Rollouts replaces the Deployment with a Rollout object. Without a traffic router it approximates weights with replica counts; with one, such as the Gateway API plugin or a service mesh, it sets exact weights. An AnalysisTemplate can query Prometheus at each step and abort the rollout automatically if errors rise.

![Canary flow from top to bottom. Canary at 5 percent, version 2 gets a small slice. Then a yellow node, check metrics, errors and p95 latency. The check splits two ways: healthy, raise to 25 percent, then 50 percent and check again; or a grey node, bad numbers, abort and go back to 0 percent. The healthy path leads to a black node, promote to 100 percent, version 2 is the new stable.](../images/kubernetes-deployment-strategy/1796028797315-277292553.png)

*Each step widens the slice only after the metrics pass.*

---

## 6. Choosing a Strategy

| Strategy | Downtime | Extra capacity | Both versions live? | Rollback speed | Best for |
|---|---|---|---|---|---|
| RollingUpdate | None if probes are good | Up to maxSurge | Yes, during rollout | A reverse rollout, minutes | Most compatible changes |
| Recreate | Yes, a short gap | None | Never | Another full restart | RWO volumes, singletons, windows |
| Blue green | None | Double during release | No, one track at a time | One selector patch, seconds | Breaking changes, big releases |
| Canary | None | A few Pods | Yes, on purpose | Set canary weight to 0 | Risky logic, large user bases |

---

## 7. Saanvi's Release, Replayed Properly

Three weeks later version 4.7.0 of the order router changed the same JSON field again. This time the team picked the strategy before picking the release time.

1. **Classify the change:** the response shape changes for app clients, so old and new Pods must never serve the same user mix. RollingUpdate is ruled out.
2. **Deploy green at 8:30 AM:** 10 green Pods start next to 10 blue Pods; the cluster has room because the node group was raised to 14 nodes the night before.
3. **Test green directly:** smoke tests run through `kubectl port-forward` against green while users stay on blue.
4. **Switch at 8:50 AM:** one `kubectl patch service` moves new traffic to green, 25 minutes before the market opens.
5. **Watch the open:** error rate stays at 0.2% through 9:15 AM, with blue kept warm until 11 AM.
6. **Clean up:** blue is scaled to zero at 11 AM and the node group returns to 10 nodes.

The pricing service, where a logic bug could show wrong quotes, now goes out as an Argo Rollouts canary, and simple bug fixes on stateless services still use RollingUpdate with `maxUnavailable: 0`.

> 💡 **What changed**
> 
> The code and the cluster were the same. What changed was a rule: before every release, ask whether old and new versions can safely serve users at the same time. If yes, roll. If no, switch in one step. If the risk is in the logic, send a small slice first.

---

## 8. Common Myths

**✅ Pros**

- Reality: Deployments only support RollingUpdate and Recreate; blue green and canary are built on top.
- Reality: RollingUpdate runs both versions together, so incompatible changes still break users.
- Reality: blue green rollback is fast only while the blue Pods are still running.
- Reality: a canary helps only if someone or something actually watches the metrics.

**❌ Cons**

- Myth: you can set strategy type Canary or BlueGreen on a Deployment.
- Myth: RollingUpdate means zero risk because there is no downtime.
- Myth: blue green gives instant rollback no matter what you do afterwards.
- Myth: sending 5% to the new version is safe by itself.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| RollingUpdate for a breaking API change | Clients bounce between versions and break | Use blue green or make the change backward compatible |
| No readiness probe | Pods count as ready before the app can serve | Add a real readiness probe and minReadySeconds |
| Recreate on a busy public service | Users see errors during the gap | Use RollingUpdate with maxUnavailable 0 |
| Deleting blue right after the switch | No fast rollback when a bug appears later | Keep blue warm for a set time |
| Canary with no metrics or alerts | A bad canary quietly grows to 100% | Define error and latency checks for each step |

---

## 10. Interview Questions on This Topic

Strategy questions are a favourite in DevOps and SRE interviews, because they test judgement and not just commands.

| Question | What a strong answer includes |
|---|---|
| Which strategies does a Deployment support? | RollingUpdate default and Recreate; blue green and canary are patterns |
| Explain maxSurge and maxUnavailable | Extra Pods allowed vs Pods allowed down, 25% defaults, rounding |
| When would you choose Recreate? | RWO volumes, singletons, incompatible versions, planned downtime |
| Blue green vs canary? | One step switch with double capacity vs gradual slice with metrics |
| How do you automate a canary? | Argo Rollouts or Flagger, weighted routing, analysis on metrics |

#### A weak answer and a strong one

> Kubernetes has rolling, recreate, blue green and canary, and I use rolling because it has no downtime.

> A Deployment only has RollingUpdate and Recreate. RollingUpdate is tuned with maxSurge and maxUnavailable and runs both versions together, so I use it for backward compatible changes. Recreate fits RWO volumes or singletons. For breaking changes I run blue green with two Deployments and switch the Service selector, and for risky logic I use an Argo Rollouts canary with Prometheus analysis at each step.

The strong answer separates built-in strategies from patterns and ties each one to a kind of change. That is the judgement interviewers are really testing.

---

## 11. Try This Today

Try three strategies on a free local cluster in about 30 minutes.

- **Create a cluster:** run `kind create cluster` or `minikube start`.
- **RollingUpdate:** `kubectl create deployment web --image=nginx:1.26 --replicas=6`, then `kubectl set image deployment/web nginx=nginx:1.27` and watch with `kubectl get pods -w`.
- **Recreate:** run `kubectl patch deployment web -p '{"spec":{"strategy":{"type":"Recreate","rollingUpdate":null}}}'`, change the image again and notice every Pod stops first.
- **Blue green:** create `web-blue` and `web-green` Deployments with a `track` label, point one Service at blue, then patch its selector to green and check the EndpointSlice.

---

## 12. Key Takeaways

- A Deployment supports only RollingUpdate, the default, and Recreate.
- maxSurge and maxUnavailable set the pace of a rolling update, with 25% defaults.
- Recreate has downtime but never runs two versions together.
- Blue green switches a Service selector in one step and keeps the old version warm for rollback.
- Canary sends a small slice first and needs metrics, weighted routing or a tool like Argo Rollouts.
- Next up is **Revision History**, which explains how Kubernetes stores past versions of a Deployment and how many it keeps.
