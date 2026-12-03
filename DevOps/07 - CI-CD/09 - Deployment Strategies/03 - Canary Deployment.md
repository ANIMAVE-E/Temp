# Canary Deployment

*CI/CD › Deployment Strategies*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-canary-deployment

Kriti was a platform engineer at an online grocery company in Gurugram. The checkout service handled about 3,500 orders a minute in the evening, and the team had recently moved it to blue-green deployments. Releases were smooth, rollbacks were one command, and everyone was happy.

Then release v5.2 went out at 7:30 PM. It passed every health check and every smoke test. But it had a bug in coupon handling: orders that used two coupons sent the wrong amount to the payment gateway, which rejected them with an error. Only about 3% of orders used two coupons, so the dashboards looked almost normal. Because blue-green moves every user at once, the bug hit the whole customer base for 18 minutes before support tickets piled up, and about 1,900 checkouts failed. Kriti's manager put it simply: we need a way for a release to prove itself on a few users before it reaches everyone.

![Map of this topic. A black header node reads Canary Deployment and points to six parts. The core idea, a small share goes first. Automated analysis, metrics decide. Splitting traffic, weights and routers. Promote or abort, the kubectl argo rollouts commands. Argo Rollouts steps, 5, 25, 50 and 100 percent. Interview questions, what they really ask.](../images/ci-cd-canary-deployment/1796024826378-184617826.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Canary Deployment Actually Is

> 💡 **In one line**
> 
> Canary deployment sends a small share of real production traffic to the new version, compares its health against the stable version, and increases the share step by step only while the numbers stay good.

The name comes from coal mines, where miners once carried a canary in a cage. If gas leaked, the bird showed signs first and the miners got out. In a canary release a small group of users plays that role, and automated checks watch them closely so the problem is caught while it is still small.

- **Stable:** the current version, serving most traffic.
- **Canary:** the new version, serving a small, controlled share.
- **Weight:** the percentage of requests sent to the canary.
- **Analysis:** automated queries on metrics that decide whether to continue.
- **Promote and abort:** go to 100% on the new version, or send everything back to stable.

The key difference from blue-green is blast radius. A bug that reaches 5% of users for three minutes is a small incident. The same bug for everyone for 18 minutes is a big one.

---

## 2. How Traffic Gets Split

![Canary traffic flow from top to bottom. Users send checkout requests to the black Istio routing node, a VirtualService with weights. An arrow labelled 95 percent goes to Stable, version 5.2.0 with 10 pods. An arrow labelled 5 percent goes to Canary, version 5.3.0 with 1 pod, in yellow. Both send metrics to a grey Prometheus node that tracks success rate per version. Prometheus feeds Argo Rollouts, in yellow, which compares the numbers and sets the next weight.](../images/ci-cd-canary-deployment/1796024827319-354595165.png)

*A router splits traffic by weight; metrics from both versions decide what happens next.*

Something has to split requests by percentage. The options differ in how precise the split is.

| Method | How the split works | Precision |
|---|---|---|
| Plain Kubernetes Service | Two Deployments behind one Service; ratio of pod counts | Rough: 1 of 10 pods is about 10% |
| Istio VirtualService | Weighted routes to stable and canary Services | Exact percentages, also header based routing |
| Gateway API HTTPRoute | backendRefs with weight values | Exact, works with many gateway implementations |
| AWS ALB | Weighted target groups on a listener rule | Exact, managed by AWS |
| AWS CodeDeploy (ECS, Lambda) | Configs like CodeDeployDefault.LambdaCanary10Percent5Minutes | Fixed steps with alarm based rollback |
| Feature flags | The app decides per user or per tenant | Fine grained, needs code changes |

Kriti's cluster already ran Istio, so the canary could get exactly 5% of requests while still running only one pod.

---

## 3. A Canary With Argo Rollouts

Argo Rollouts is a Kubernetes controller that replaces a Deployment with a `Rollout` object and adds canary and blue-green strategies. Here is the checkout Rollout.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Rollout
metadata:
  name: checkout
spec:
  replicas: 10
  selector:
    matchLabels:
      app: checkout
  template:
    metadata:
      labels:
        app: checkout
    spec:
      containers:
        - name: checkout
          image: registry.example.com/checkout:5.2.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
  strategy:
    canary:
      stableService: checkout-stable
      canaryService: checkout-canary
      trafficRouting:
        istio:
          virtualService:
            name: checkout
            routes:
              - primary
      analysis:
        templates:
          - templateName: success-rate
        startingStep: 1
        args:
          - name: service-name
            value: checkout-canary
      steps:
        - setWeight: 5
        - pause: {duration: 10m}
        - setWeight: 25
        - pause: {duration: 10m}
        - setWeight: 50
        - pause: {duration: 10m}
```

*checkout-rollout.yaml. After the last step the Rollout goes to 100% on its own.*

- **stableService and canaryService:** two Services whose selectors the controller manages, one for each version.
- **trafficRouting.istio:** Argo Rollouts edits the weights on the route named primary in the checkout VirtualService.
- **steps:** 5% for 10 minutes, 25% for 10 minutes, 50% for 10 minutes, then full promotion.
- **analysis:** a background check that starts at step 1 and runs until the rollout ends. If it fails, the rollout aborts.

The VirtualService starts with all traffic on stable. The controller changes the two weights as the steps move.

```yaml
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata:
  name: checkout
spec:
  hosts:
    - checkout
  http:
    - name: primary
      route:
        - destination:
            host: checkout-stable
          weight: 100
        - destination:
            host: checkout-canary
          weight: 0
```

---

## 4. Letting Metrics Decide

A canary watched by a person staring at Grafana is slow and easy to get wrong. Argo Rollouts runs an `AnalysisTemplate`, which queries Prometheus and turns the result into pass or fail.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: AnalysisTemplate
metadata:
  name: success-rate
spec:
  args:
    - name: service-name
  metrics:
    - name: success-rate
      interval: 1m
      failureLimit: 2
      successCondition: result[0] >= 0.99
      provider:
        prometheus:
          address: http://prometheus.istio-system:9090
          query: |
            sum(rate(istio_requests_total{destination_service_name="{{args.service-name}}",response_code!~"5.*"}[2m]))
            /
            sum(rate(istio_requests_total{destination_service_name="{{args.service-name}}"}[2m]))
```

*success-rate.yaml, the share of canary requests that did not return a 5xx code.*

- **query:** non 5xx canary requests divided by all canary requests over the last 2 minutes, using metrics Istio already records.
- **successCondition:** a measurement passes when the success rate is 99% or higher.
- **interval: 1m:** measure every minute.
- **failureLimit: 2:** allow up to 2 failed measurements; a third failure fails the analysis and aborts the rollout.

![Canary decision flow from top to bottom. Set weight, 5 percent to canary. Run analysis, query every minute, in yellow. A decision node asks whether the success rate is 99 percent or more. If the check fails 3 times, abort and send all traffic back to stable, in yellow. If it passes, go to the next step, 25 percent, 50 percent, then 100 percent, shown in black.](../images/ci-cd-canary-deployment/1796024830112-249054347.png)

*Every step is a gate. The metric, not a person, decides whether traffic grows.*

> **Note**
> 
> HTTP errors catch crashes and failed calls. Add a business metric too, such as successful payments per minute, because some bugs return 200 and still lose money.

---

## 5. Running and Watching a Canary

The Argo Rollouts kubectl plugin gives you the commands. The outputs below are from the checkout Rollout during step one; your names and counts will differ.

```bash
kubectl argo rollouts set image checkout checkout=registry.example.com/checkout:5.3.0
kubectl argo rollouts get rollout checkout
```

*Setting a new image starts the canary steps.*

```plaintext
rollout "checkout" image updated
Name:            checkout
Namespace:       shop
Status:          ॥ Paused
Message:         CanaryPauseStep
Strategy:        Canary
  Step:          1/6
  SetWeight:     5
  ActualWeight:  5
Images:          registry.example.com/checkout:5.2.0 (stable)
                 registry.example.com/checkout:5.3.0 (canary)
Replicas:
  Desired:       10
  Current:       11
  Updated:       1
  Ready:         11
  Available:     11
```

Ten stable pods keep running, and one canary pod gets 5% of requests through Istio. To move faster or stop, use these.

```bash
kubectl argo rollouts promote checkout
kubectl argo rollouts abort checkout
kubectl argo rollouts get rollout checkout --watch
```

*promote skips the current pause; abort sends all traffic back to stable; --watch refreshes the view live.*

```plaintext
rollout 'checkout' promoted
rollout 'checkout' aborted
```

After an abort the Rollout shows as Degraded with stable still serving everything. Fix the code and set a new image to start again.

---

## 6. Rolling, Blue-Green and Canary Side by Side

|  | Rolling | Blue-green | Canary |
|---|---|---|---|
| Who sees the new version first | Users on replaced pods | Everyone at once | A small, chosen share |
| Extra capacity | A few pods | A full second environment | A few pods |
| Rollback speed | Minutes, pods are replaced again | Seconds, a router switch | Seconds, weight back to zero |
| Needs good metrics | Helpful | Helpful | Essential |
| Typical tooling | Kubernetes Deployment | Two Deployments, ALB, slots | Argo Rollouts, Flagger, Istio, CodeDeploy |

Canaries need enough traffic to mean something. If a service gets 20 requests a minute, 5% is one request a minute, which says nothing. For low traffic services, run each step longer or use a larger first weight.

---

## 7. Kriti's Release, Replayed

Three weeks after the incident, v5.3 went out at 7:30 PM, the same busy hour.

1. **Start small:** the pipeline sets the new image, and Istio sends 5% of checkouts to one canary pod.
2. **Measure:** every minute, the analysis compares the canary's success rate with the 99% bar.
3. **Catch it:** a regression in a rarely used wallet flow drops the canary success rate to 96.8%.
4. **Abort automatically:** after the third failed measurement Argo Rollouts sets the canary weight to 0.
5. **Count the damage:** about 40 checkouts failed, all retried by the app, instead of 1,900.
6. **Ship the fix:** v5.3.1 runs through all steps and reaches 100% after 30 quiet minutes.

> 💡 **What changed**
> 
> The release still had a bug. What changed was who found it: a few users and an automated query in three minutes, not the support team after eighteen.

---

## 8. Common Myths

**✅ Pros**

- Reality: a canary is only as good as the metrics and thresholds that judge it.
- Reality: plain Kubernetes can only approximate weights through pod counts; a mesh or gateway gives exact splits.
- Reality: canaries still need backward compatible database changes, because both versions run together.
- Reality: low traffic services need longer steps or bigger weights to get a real signal.

**❌ Cons**

- Myth: sending 5% of traffic to a new version is safe by itself.
- Myth: Kubernetes Deployments support exact canary percentages out of the box.
- Myth: canaries remove the need to care about schema changes.
- Myth: a 10 minute step at 5% works the same for every service.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No automated analysis | Nobody notices the bad canary in time | Use an AnalysisTemplate with clear thresholds |
| Only checking 5xx errors | Silent business bugs pass every step | Add business metrics like payments per minute |
| Mixing stable and canary in one metric | A small canary hides in the average | Label metrics per version and query the canary |
| Steps too short | Too few requests to judge | Size steps by request count, not just minutes |
| Sticky users bouncing between versions | Sessions break and carts vanish | Keep sessions external or route by header or cookie |
| Skipping straight to 100% | The canary becomes a big bang release | Keep at least two growing steps |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a canary deployment? | Small share of real traffic first, compare metrics, grow in steps |
| How do you split traffic exactly? | Service mesh or gateway weights, ALB weighted target groups, not pod counts |
| What metrics decide promotion? | Error rate, latency, saturation and at least one business metric, per version |
| How does automatic rollback work? | Analysis fails beyond failureLimit, controller aborts and sets weight to 0 |
| When is canary a poor fit? | Very low traffic, or changes that cannot run side by side |

#### A weak answer and a strong one

> Canary is when we release to some users first and check if it works, then release to everyone.

> A canary sends a small share of real traffic, say 5%, to the new version and grows it in steps like 25 and 50 percent. I use Argo Rollouts with Istio for exact weights and an AnalysisTemplate that queries Prometheus every minute for the canary's success rate and a payments metric. If it fails more than twice, the controller aborts and all traffic returns to stable. In our checkout service this cut a bad release from about 1,900 failed orders to around 40.

The strong answer covers the split, the steps, the metrics, the automatic abort and a real result.

---

## 11. Try This Today

Try a canary for free on a local kind or minikube cluster in about 40 minutes.

- **Install:** Argo Rollouts with `kubectl create namespace argo-rollouts` and the install.yaml from the project's GitHub releases, plus the kubectl plugin.
- **Create:** a Rollout of `nginx:1.27` with 5 replicas and steps setWeight 20, pause with no duration, setWeight 60, pause 30s.
- **Update:** `kubectl argo rollouts set image` to `nginx:1.28` and watch with `get rollout --watch`; it stops at 20%.
- **Decide:** run `promote` to continue, or set the image again and run `abort` to see traffic return to stable.

Without a mesh, Argo Rollouts approximates the weight using pod counts, which is exactly the rough split from section 2.

---

## 12. Key Takeaways

- A canary sends a small share of real traffic to the new version and grows it only while metrics stay healthy.
- Exact weights need a router: Istio, Gateway API, an ALB or CodeDeploy. Plain Kubernetes only approximates with pod counts.
- Automated analysis with clear thresholds and failure limits is what makes a canary safe.
- Watch error rate, latency and a business metric for the canary on its own.
- Canaries limit blast radius, but both versions still share data, so changes must stay compatible.
- Next up is **Recreate Deployment**, which stops every old instance before starting the new ones and shows when that simple approach is the right call.
