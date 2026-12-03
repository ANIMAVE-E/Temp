# Canary Deployment (Concept)

*Kubernetes › Rolling Updates*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-canary-deployment-concept

Harsh was an SRE at a quick commerce startup in Gurugram that promised groceries in 10 minutes across six cities. The `checkout-api` service ran as 20 Pods on Kubernetes and handled about 1,800 orders a minute in the evening peak. Releases were rolling updates, and the team trusted them. Unit tests, integration tests and a staging run all had to pass first.

Version 7.4 changed how coupons were validated. Everything passed. The rolling update finished in five minutes at 7:20 PM. What no test covered was an older Android app build, still used by about 12% of customers, which sent the coupon code in a slightly different format. For those users every checkout with a coupon failed. Alerts fired 14 minutes later, the rollback took another six, and by then about 26,000 checkouts had failed, roughly ₹18 lakh of orders lost on a single evening.

In the review, Harsh wrote one line on the whiteboard: *we tested everything except real users*. The fix was not more staging tests. It was letting a small slice of real users try every release first, and letting their numbers decide whether everyone else gets it. That is a canary deployment.

![Map of this topic. A black header node named Canary Deployment points to six parts. A small slice first, 5% of users and not all. Replica ratio canary in plain Kubernetes. Exact weights with a Gateway API HTTPRoute. Metrics decide, canary versus stable. Progressive steps with Argo Rollouts automation. And interview questions, what they really ask.](../images/kubernetes-canary-deployment-concept/1796029629761-395251288.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Canary Deployment Is

> 💡 **In one line**
> 
> A canary deployment sends a new version to a small share of real traffic first, compares its health with the current stable version, and only then raises the share step by step to 100%, or pulls it back to 0% if the numbers get worse.

The name comes from coal miners who carried a canary into the mine. If the air was bad, the bird reacted long before the miners did. Your canary Pods play the same role: a few users meet the problem early, and everyone else is protected.

Compare this with the previous topic. Blue-green tests the new version privately and then moves *everyone* at once. Canary moves a *few* real users first. Blue-green answers "does it start and pass tests?" Canary answers "does it behave well with real users, real devices and real data?" Harsh's coupon bug passed every private test, so only canary would have caught it early.

---

## 2. The Simplest Canary: A Replica Ratio

Plain Kubernetes has no canary strategy in a Deployment, but you can build a rough canary with labels. Run two Deployments whose Pods share the `app` label, and point one Service at that label only. The Service spreads connections across all ready Pods, so the canary's share is roughly its share of Pods.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout-api-canary
  namespace: shop
spec:
  replicas: 1
  selector:
    matchLabels:
      app: checkout-api
      track: canary
  template:
    metadata:
      labels:
        app: checkout-api
        track: canary
    spec:
      containers:
        - name: checkout-api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/checkout-api:7.4.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /ready
              port: 8080
---
apiVersion: v1
kind: Service
metadata:
  name: checkout-api
  namespace: shop
spec:
  selector:
    app: checkout-api
  ports:
    - port: 80
      targetPort: 8080
```

*The canary Deployment uses track: canary; the stable one uses track: stable. The Service selects only app, so it reaches both.*

```bash
kubectl get pods -n shop -l app=checkout-api -L track | head -4
kubectl get pods -n shop -l app=checkout-api,track=canary --no-headers | wc -l
```

*List Pods with the track label as a column, then count the canary Pods.*

With 19 stable Pods and 1 canary, the output on a running cluster looks like this; your Pod names will differ:

```plaintext
NAME                                   READY   STATUS    RESTARTS   AGE   TRACK
checkout-api-canary-6b7f9d5c4f-q7m2d   1/1     Running   0          3m    canary
checkout-api-stable-8c5d6b7f9a-2hx4k   1/1     Running   0          6d    stable
checkout-api-stable-8c5d6b7f9a-5pn8w   1/1     Running   0          6d    stable
1
```

That gives about 5% of connections to the canary. It is simple and needs nothing extra, but it has limits. The share moves in steps of one Pod, so 1% needs 100 Pods. Balancing happens per connection, not per request. And the same user may hit stable on one request and canary on the next.

---

## 3. Exact Weights with Gateway API

For a precise split, let the traffic layer decide instead of the Pod count. The modern Kubernetes way is the **Gateway API**, whose `HTTPRoute` can send weighted traffic to several Services. Most current ingress controllers and service meshes support it, including Envoy Gateway, Istio, NGINX Gateway Fabric and GKE Gateway.

![Canary traffic flow from top to bottom. Users from the shop app and website reach the HTTPRoute, highlighted in yellow, with weights stable 95 and canary 5. An arrow labelled 95% goes to the stable Pods, version 7.5 with 20 Pods. An arrow labelled 5% goes to the canary Pods, version 7.6 with 1 Pod. Both groups send their metrics to Prometheus, shown in black, which records errors and latency by track.](../images/kubernetes-canary-deployment-concept/1796029631011-140114540.png)

*The route splits traffic by weight, and Prometheus compares the two tracks side by side.*

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: checkout-api
  namespace: shop
spec:
  parentRefs:
    - name: public-gateway
      namespace: gateway-system
  hostnames:
    - api.shop.example.in
  rules:
    - matches:
        - headers:
            - name: x-canary
              value: always
      backendRefs:
        - name: checkout-api-canary
          port: 80
    - backendRefs:
        - name: checkout-api-stable
          port: 80
          weight: 95
        - name: checkout-api-canary
          port: 80
          weight: 5
```

*httproute.yaml: testers who send the x-canary header always reach the canary; everyone else is split 95 to 5.*

- **backendRefs with weight:** weights are relative, so 95 and 5 mean 95% and 5% of requests. Changing them needs no Pod changes at all.
- **Two Services:** `checkout-api-stable` selects `track: stable` and `checkout-api-canary` selects `track: canary`.
- **Header match:** the first rule is more specific, so it wins. Your QA team can test the canary on purpose before any customer does.

```bash
kubectl get httproute checkout-api -n shop -o jsonpath='{.spec.rules[1].backendRefs[*].weight}'
```

*Print the current weights of the default rule.*

```plaintext
95 5
```

---

## 4. Letting Metrics Decide

A canary is only useful if you compare it. Sending 5% of traffic to a new version and then not looking is just a slower rolling update. Pick a few signals that reflect real user pain, and compare canary against stable over the same time window.

| Signal | Example threshold | Why it matters |
|---|---|---|
| HTTP 5xx error rate | Canary not more than 1 percentage point above stable | Direct sign of failures |
| p99 latency | Canary within 20% of stable | Slow is often the first symptom |
| Business metric | Checkout success rate within 1% of stable | Catches bugs that return 200 but do the wrong thing |
| Pod restarts | Zero on canary | Crashes and OOM kills |

If your app exports a standard request counter with a `track` label, this PromQL query gives the canary's 5xx error ratio over five minutes. Swap the label value to get the stable one.

```plaintext
sum(rate(http_requests_total{app="checkout-api",track="canary",status=~"5.."}[5m]))
/
sum(rate(http_requests_total{app="checkout-api",track="canary"}[5m]))
```

*PromQL for the canary error ratio. Metric and label names depend on how your app is instrumented.*

Run for stable and canary during a later release, 7.6, the two results were roughly:

```plaintext
track="stable"   0.004
track="canary"   0.068
```

An error ratio of 0.4% against 6.8% is not a close call. The canary is clearly worse, and it should be pulled back without debate.

> **Note**
> 
> Compare against stable, not against a fixed number. If a payment gateway has a bad evening, both tracks get worse together, and a canary that matches stable is not the problem.

---

## 5. Progressive Steps and Automation

Changing weights by hand and staring at Grafana works for a first try. Teams that release daily automate it. **Argo Rollouts** and **Flagger** are the two common open source controllers for this. Here is an Argo Rollouts canary with steps.

![Progressive canary from top to bottom. The canary starts at 5% for 15 minutes, highlighted in yellow. Then compare metrics, canary versus stable. If healthy, raise to 25%, then 50%. If worse, go to the grey abort node, weight back to 0. After raising, compare again at every step, highlighted in yellow. If worse, abort. If healthy, promote to 100% and the canary becomes stable, shown in black.](../images/kubernetes-canary-deployment-concept/1796029631999-146305130.png)

*Each step widens the slice only after the numbers stay healthy.*

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Rollout
metadata:
  name: checkout-api
  namespace: shop
spec:
  replicas: 20
  selector:
    matchLabels:
      app: checkout-api
  template:
    metadata:
      labels:
        app: checkout-api
    spec:
      containers:
        - name: checkout-api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/checkout-api:7.6.0
          ports:
            - containerPort: 8080
  strategy:
    canary:
      stableService: checkout-api-stable
      canaryService: checkout-api-canary
      trafficRouting:
        plugins:
          argoproj-labs/gatewayAPI:
            httpRoute: checkout-api
            namespace: shop
      steps:
        - setWeight: 5
        - pause:
            duration: 15m
        - setWeight: 25
        - pause:
            duration: 15m
        - setWeight: 50
        - pause:
            duration: 15m
```

*rollout.yaml: with the Gateway API plugin installed, Argo Rollouts edits the HTTPRoute weights for you at each step.*

- **setWeight:** sets the share of traffic for the canary at that step.
- **pause with duration:** waits before the next step. A pause with no duration waits for a person to promote.
- **After the last step:** the controller sends 100% to the new version, which then becomes stable.

Day to day, these plugin commands do the work:

```bash
kubectl argo rollouts get rollout checkout-api -n shop
kubectl argo rollouts promote checkout-api -n shop
kubectl argo rollouts abort checkout-api -n shop
```

*See status, skip the current pause, or send all traffic back to stable.*

During the first pause, `get rollout` prints something like this (trimmed):

```plaintext
Name:            checkout-api
Namespace:       shop
Status:          ॥ Paused
Message:         CanaryPauseStep
Strategy:        Canary
  Step:          1/6
  SetWeight:     5
  ActualWeight:  5
Images:          123456789012.dkr.ecr.ap-south-1.amazonaws.com/checkout-api:7.5.2 (stable)
                 123456789012.dkr.ecr.ap-south-1.amazonaws.com/checkout-api:7.6.0 (canary)
```

Argo Rollouts can also run an `AnalysisTemplate` that executes queries like the PromQL above at each step and aborts on its own when a threshold fails. That removes the human from the loop at 11 PM.

---

## 6. Harsh's Release, Done Properly

The team moved `checkout-api` to Argo Rollouts. A month later, release 7.6 changed delivery slot validation and, once again, broke only for an older app build that no test covered.

1. **Split the Services:** create `checkout-api-stable` and `checkout-api-canary`, and point the HTTPRoute at both.
2. **Define the steps:** 5% for 15 minutes, 25% for 15, 50% for 15, then full promotion.
3. **Add analysis:** abort if the canary's 5xx ratio or checkout failure rate is more than one percentage point worse than stable.
4. **Test on purpose:** QA sends the `x-canary` header from old and new Android builds before any customer sees the release.
5. **Release:** push the new image tag through Git; Argo CD syncs and Argo Rollouts starts at 5%.
6. **Watch the abort:** at 7:15 PM, within eight minutes the analysis saw 6.8% errors on the canary against 0.4% on stable and aborted on its own.

> 💡 **What changed**
> 
> Another hidden bug shipped, but it met about 700 checkouts instead of every customer. Around 80 failed before the automatic abort, compared with 26,000 the first time. The developers fixed the validation, and 7.6.1 went through all steps cleanly the next evening.

---

## 7. Canary Compared With Other Strategies

|  | RollingUpdate | Blue-Green | Canary |
|---|---|---|---|
| Who sees the new version first | Everyone, batch by batch | Testers, then everyone at once | A small share of real users |
| Traffic control | None, by Pod count | All or nothing | Exact percentages with a route |
| Decision based on | Readiness probes | Preview tests | Live metrics, canary vs stable |
| Extra capacity | maxSurge | Double | A few Pods |
| Rollback | Another rollout | Switch back | Weight back to 0 |
| Needs extra tooling | No | Services or Argo Rollouts | Gateway or mesh, ideally a controller |

---

## 8. Common Myths

**✅ Pros**

- Reality: a canary without a metric comparison is just a slow rolling update.
- Reality: replica ratio works, but exact small percentages need a Gateway, mesh or ingress that supports weights.
- Reality: low traffic services may need hours or a bigger slice to gather enough requests.
- Reality: canary and blue-green solve different problems and are often combined.

**❌ Cons**

- Myth: sending 5% of traffic to the new version is enough on its own.
- Myth: Kubernetes Deployments can do a 1% canary by themselves.
- Myth: 15 minutes at 5% is always enough data to decide.
- Myth: canary replaces blue-green completely.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No track label in metrics | You cannot tell canary errors from stable ones | Add a track or version label to every metric |
| Thresholds against fixed numbers | A shared outage aborts good releases | Compare canary against stable in the same window |
| Breaking schema change in the canary | Stable Pods fail at 95% of traffic | Use backward compatible migrations |
| Canary on a service with tiny traffic | Too few requests to see anything | Use a longer pause or a larger slice |
| Forgetting sticky sessions | A user bounces between versions mid checkout | Route by header or cookie when consistency matters |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a canary deployment? | Small share of real traffic first, compare metrics, step up or abort |
| How do you do it in Kubernetes? | Replica ratio with shared labels, or weighted HTTPRoute, mesh, Argo Rollouts or Flagger |
| Canary vs blue-green? | Gradual real user exposure versus all at once after private tests |
| Which metrics would you watch? | Error rate, p99 latency, a business metric, compared with stable |
| When is canary a poor fit? | Very low traffic, breaking schema changes, or users who must stay on one version |

#### A weak answer and a strong one

> Canary means we deploy to a few servers first and if it works we deploy to all.

> A canary sends a small slice of real traffic, say 5%, to the new version. I split it with weighted backendRefs on a Gateway API HTTPRoute, and Argo Rollouts raises the weight in steps. At each step an analysis compares the canary's error rate, p99 latency and checkout success with stable, and aborts on its own if it is worse. In my last team that caught a validation bug at 5%, after a similar bug had cost us 26,000 failed checkouts with a plain rolling update.

---

## 11. Try This Today

See a replica ratio canary on a free kind or minikube cluster in about 20 minutes.

- **Stable:** `kubectl create deployment web-stable --image=nginx:1.27 --replicas=9`.
- **Canary:** `kubectl create deployment web-canary --image=nginx:1.28 --replicas=1`.
- **Shared label:** add `svc: web` to both Pod templates with `kubectl patch deployment web-stable -p '{"spec":{"template":{"metadata":{"labels":{"svc":"web"}}}}}'`, then the same for `web-canary`.
- **One Service:** `kubectl create service clusterip web --tcp=80:80`, then `kubectl set selector service web svc=web`.
- **Measure:** `kubectl run tmp --rm -it --image=curlimages/curl:8.10.1 --restart=Never -- sh -c 'for _ in $(seq 1 100); do curl -sI http://web | grep Server; done | sort | uniq -c'` and check that roughly 10 of 100 responses come from nginx 1.28.

---

## 12. Key Takeaways

- A canary sends a small share of real traffic to the new version first.
- Plain Kubernetes gives a rough canary by replica ratio; exact weights need a Gateway API HTTPRoute, a mesh or similar.
- Metrics decide: compare canary against stable on errors, latency and a business metric.
- Argo Rollouts or Flagger automate the steps, the analysis and the abort.
- Canary catches bugs that only real users, devices and data reveal, at a fraction of the cost.
- Next up is **Zero-Downtime Deployment**, which brings probes, graceful shutdown and these strategies together so users never notice a release.
