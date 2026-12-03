# Canary deployments

*OpenShift › Service Mesh*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-canary-deployments

Esha is a platform engineer at an insurance comparison company in Pune. Its `quote-engine` service prices two wheeler and car policies, runs as 8 pods on OpenShift, and answers about 450 requests a second at peak. Nobody outside the cluster calls it directly. The `checkout` service calls it over the internal address `quote-engine.quotes.svc` every time a customer clicks Buy.

In August the pricing team shipped version 3.2 with a new premium formula. A rounding bug made two wheeler policies ₹312 cheaper than they should have been. Every pod got the new version within four minutes, and it took two hours for finance to notice. By then 6,400 policies had been sold at the wrong price, a loss of almost ₹20 lakh.

Esha had already done canary releases with OpenShift Route weights for public websites. That trick did not help here, because `quote-engine` has no Route at all. The traffic that needed splitting was one service calling another inside the cluster. For version 3.3, Esha used OpenShift Service Mesh to send only a small, controlled share of internal calls to the new code first.

![Map of this topic. A black header node, Canary deployments, points to six parts in two rows. What a mesh canary is, a small slice of real traffic. Watching the canary, with Kiali and Prometheus. Why the mesh helps, internal calls get split too. Automating the steps with Argo Rollouts. The YAML, subsets and weights. Interview questions, what they really ask.](../images/openshift-canary-deployments/1796031335197-406327373.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Canary Deployment Is in a Service Mesh

> 💡 **In one line**
> 
> A canary deployment runs the new version next to the old one and sends it only a small share of real traffic, so problems show up on a few requests instead of all of them, and a service mesh lets you set that share per request with routing rules instead of pod counts.

In OpenShift Service Mesh, every pod gets an Envoy sidecar, and the control plane `istiod` sends routing rules to all of them. When `checkout` calls `quote-engine`, the checkout sidecar picks the version. Two Istio objects drive that choice:

- **DestinationRule:** defines named *subsets* of a service, usually by a pod label such as `version`.
- **VirtualService:** says how much traffic goes to each subset, and can match on headers, paths and more.

---

## 2. Why the Mesh Helps When Route Weights Are Not Enough

OpenShift gives you more than one way to run a canary. They differ in where the split happens.

| Approach | Where traffic is split | Precision | Good fit |
|---|---|---|---|
| Replica ratio | Service load balancing across pods | Coarse, 1 canary pod out of 10 is about 10% | Quick tests with no extra tools |
| Route alternateBackends | The OpenShift router at the edge | Percent weights, but only for traffic entering through the Route | Public websites and APIs |
| Service Mesh VirtualService | Every caller's Envoy sidecar | Any weight, plus header based rules, for internal and external calls | Service to service calls like checkout to quote-engine |
| Argo Rollouts with the mesh | Sidecars, with weights changed by a controller | Same as the mesh, plus automatic steps and rollback | Teams that release often and want repeatable steps |

The key row for Esha is the third. A Route only sees traffic from outside. The mesh sees every call between services with sidecars, so the split applies to `checkout` calling `quote-engine` too.

There is a second win. With replica ratios, 1% to the canary needs 100 pods. With a VirtualService, one canary pod can take 1% or 50%, because the weight lives in the rule, not the pod count.

---

## 3. How the Traffic Split Works

![Architecture from top to bottom. istiod, in black, pushes routing rules to the checkout pod, which holds the app plus an Envoy sidecar. Inside the sidecar, the VirtualService rules, in yellow, pick a subset for each request. 95 percent goes to subset stable, version 3.2 with 8 pods. 5 percent goes to subset canary, version 3.3 with 1 pod, in yellow.](../images/openshift-canary-deployments/1796031336051-63209064.png)

*The split happens inside the caller's sidecar, not at a central load balancer.*

There is no extra hop. The checkout app still calls `quote-engine:8080`. Its sidecar intercepts the call, picks a subset using the rules from `istiod` and connects straight to a pod in it. The application code does not change.

Both namespaces must be in the mesh and every pod needs a sidecar. On OpenShift Service Mesh 3 with the default revision, label the namespace and restart the workloads.

```bash
oc label namespace quotes istio-injection=enabled
oc rollout restart deployment -n quotes
oc get pods -n quotes -l app=quote-engine
```

*Label the namespace for sidecar injection, restart the pods, then check them.*

On an OpenShift 4.19 cluster with Service Mesh 3 the output looks like this; pod names will differ. `2/2` means the app container and the Envoy sidecar are both ready.

```plaintext
NAME                                  READY   STATUS    RESTARTS   AGE
quote-engine-v3-2-6d8f9c7b54-4kq2x    2/2     Running   0          52s
quote-engine-v3-2-6d8f9c7b54-9wzlm    2/2     Running   0          52s
quote-engine-v3-2-6d8f9c7b54-hr7dt    2/2     Running   0          51s
quote-engine-v3-3-58c4b9d6f7-tn5vq    2/2     Running   0          49s
```

The output is trimmed. Both Deployments carry `app: quote-engine`, so one Service selects all the pods. Only the `version` label differs.

---

## 4. The YAML: Subsets, Weights and a Door for Testers

First, the DestinationRule names the two subsets by their `version` label.

```yaml
apiVersion: networking.istio.io/v1
kind: DestinationRule
metadata:
  name: quote-engine
  namespace: quotes
spec:
  host: quote-engine.quotes.svc.cluster.local
  subsets:
    - name: stable
      labels:
        version: v3.2
    - name: canary
      labels:
        version: v3.3
```

*destinationrule.yaml: two named groups of pods behind one Service.*

The VirtualService has two HTTP rules, checked top to bottom. The first sends any request with `x-canary: true` to the canary. The second splits the rest 95 to 5.

```yaml
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata:
  name: quote-engine
  namespace: quotes
spec:
  hosts:
    - quote-engine.quotes.svc.cluster.local
  http:
    - name: testers
      match:
        - headers:
            x-canary:
              exact: "true"
      route:
        - destination:
            host: quote-engine.quotes.svc.cluster.local
            subset: canary
    - name: primary
      route:
        - destination:
            host: quote-engine.quotes.svc.cluster.local
            subset: stable
          weight: 95
        - destination:
            host: quote-engine.quotes.svc.cluster.local
            subset: canary
          weight: 5
```

*virtualservice.yaml: weights in one rule must add up to 100.*

![Decision flow for one request. A request leaves checkout for quote-engine. A yellow decision asks whether the header x-canary equals true. If yes, it goes to the canary subset, in black, where testers always land. If no, the weighted rule applies, 95 stable and 5 canary. From there, most customers reach the stable subset, and a small random slice, in yellow, reaches the canary subset.](../images/openshift-canary-deployments/1796031336805-4383024.png)

*Rules are checked top to bottom. The header rule wins before any weights are used.*

#### The header only works if it travels

The mesh does not copy headers from one call to the next. If a tester sends `x-canary: true` to checkout, the checkout code must forward it when calling `quote-engine`, just like tracing headers.

#### Shifting the weights

Once the canary looks healthy, change the weights. In a GitOps setup you would change the file in Git instead.

```bash
oc patch virtualservice quote-engine -n quotes --type=json \
  -p '[{"op":"replace","path":"/spec/http/1/route/0/weight","value":75},{"op":"replace","path":"/spec/http/1/route/1/weight","value":25}]'
oc get virtualservice quote-engine -n quotes -o jsonpath='{.spec.http[1].route[*].weight}{"\n"}'
```

*Index 1 is the primary rule, because the testers rule is index 0.*

```plaintext
virtualservice.networking.istio.io/quote-engine patched
75 25
```

Rolling back is the same command with weights 100 and 0. The new value reaches every sidecar within seconds, with no pod restarts.

---

## 5. Watching the Canary

Every sidecar reports standard Istio metrics labelled with the destination `version`, so you can compare the two side by side.

#### Kiali

In Kiali, open the *Traffic Graph*, pick the `quotes` namespace and choose the *Versioned app graph*. You see two edges from `checkout` into `quote-engine`, one per version, with request rate and error percentage.

#### Prometheus

For numbers you can alert on, query the mesh metrics. In the OpenShift console, go to *Observe* then *Metrics* and run this query for the 5xx error rate per version:

```plaintext
sum by (destination_version) (rate(istio_requests_total{reporter="destination",destination_workload_namespace="quotes",destination_app="quote-engine",response_code=~"5.."}[5m]))
/
sum by (destination_version) (rate(istio_requests_total{reporter="destination",destination_workload_namespace="quotes",destination_app="quote-engine"}[5m]))
```

*Share of requests per version that ended in a 5xx response over the last 5 minutes.*

Thirty minutes into Esha's 5% stage, the result looked like this:

```plaintext
{destination_version="v3.2"}   0.0011
{destination_version="v3.3"}   0.0009
```

Both versions were near 0.1% errors. But the August bug returned HTTP 200 with a wrong price, so the team also exported an app metric, the average premium per quote, labelled by version. Judge a canary on the metric that would have caught the last incident.

> **Note**
> 
> Compare the canary with the stable version at the same time, not with yesterday. Traffic at 9 PM looks nothing like traffic at 3 AM, and a side by side view removes that noise.

---

## 6. Automating the Steps With Argo Rollouts

People forget steps at midnight. Argo Rollouts is a controller that replaces a Deployment with a `Rollout` and moves the mesh weights for you. The OpenShift GitOps operator can install it through a `RolloutManager` resource.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Rollout
metadata:
  name: quote-engine
  namespace: quotes
spec:
  replicas: 8
  selector:
    matchLabels:
      app: quote-engine
  template:
    metadata:
      labels:
        app: quote-engine
    spec:
      containers:
        - name: quote-engine
          image: quay.io/insurequote/quote-engine:3.3.0
          ports:
            - containerPort: 8080
  strategy:
    canary:
      trafficRouting:
        istio:
          virtualService:
            name: quote-engine
            routes:
              - primary
          destinationRule:
            name: quote-engine
            canarySubsetName: canary
            stableSubsetName: stable
      steps:
        - setWeight: 5
        - pause:
            duration: 30m
        - setWeight: 25
        - pause:
            duration: 30m
        - setWeight: 50
        - pause: {}
        - setWeight: 100
```

*rollout.yaml: 5% for 30 minutes, 25% for 30 minutes, then 50% until a person promotes it.*

Argo Rollouts edits the `primary` rule at each step and adds its own pod template hash to the two subsets. The empty `pause: {}` waits for a human, who uses the Argo Rollouts kubectl plugin.

```bash
kubectl argo rollouts promote quote-engine -n quotes
kubectl argo rollouts abort quote-engine -n quotes
```

*promote moves past the current pause; abort sends all traffic back to stable.*

```plaintext
rollout 'quote-engine' promoted
rollout 'quote-engine' aborted
```

An `AnalysisTemplate` can run a Prometheus query at every step and abort on its own. Start with manual pauses and automate the judgement once you trust your queries.

---

## 7. Esha's Release, Replayed Properly

1. **Mesh first:** added the `quotes` and `checkout` namespaces to the mesh and confirmed every pod showed `2/2`.
2. **Deploy beside, not over:** one v3.3 pod next to eight v3.2 pods, with a VirtualService sending 0% to the canary.
3. **Testers first:** the QA team bought 40 test policies with `x-canary: true` and compared prices with a spreadsheet.
4. **Five percent:** real customers on v3.3 for 30 minutes, watching errors, p99 latency and average premium per version.
5. **Step up:** 25%, then 50%, with a check at each step.
6. **Promote:** 100% to v3.3, and the old Deployment scaled down the next morning.

At the 5% stage the average two wheeler premium on v3.3 was ₹187 lower than on v3.2. Errors and latency were fine; only the business metric moved. Esha set the canary weight to 0 within a minute. Only 9 policies needed a correction call. The pricing team found a missing GST step, and v3.4 passed every stage cleanly two days later.

> 💡 **What changed**
> 
> The bug was just as bad as the one in August. What changed was the blast radius: the new code met 5% of internal calls instead of 100%, and the team watched a number that could actually reveal a wrong price.

---

## 8. Common Myths

**✅ Pros**

- Reality: weights in a VirtualService are independent of pod counts, so one pod can take 1%.
- Reality: the mesh splits internal service to service calls too, not just edge traffic.
- Reality: a canary is only as good as the metrics you compare, including business metrics.
- Reality: header routing lets testers reach the canary before any customer does.

**❌ Cons**

- Myth: to send 5% of traffic to a canary you need 20 pods.
- Myth: canary releases only work for services with a public Route.
- Myth: if the canary returns no 5xx errors, it is safe to promote.
- Myth: the only way to test a canary is to expose it to random users.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Caller namespace not in the mesh | No sidecar on the caller, so the VirtualService is ignored and traffic follows plain Service load balancing | Check that callers show 2/2 before trusting the weights |
| Subset labels that match no pods | Requests to that subset fail with 503 errors | Check pod labels with oc get pods --show-labels |
| Header rule placed after the weighted rule | The weighted rule catches everything first, so testers land randomly | Put specific match rules above the catch all |
| Not forwarding the canary header | Testers hit checkout fine but quote-engine never sees the header | Forward it like tracing headers in every hop |
| Judging only on HTTP errors | Wrong answers with status 200 sail through | Add a business metric labelled by version |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a canary deployment? | New version beside old, small share of real traffic, compare, then step up or roll back |
| How does Istio split traffic? | DestinationRule subsets by label, VirtualService weights, enforced in each caller's sidecar |
| Route weights or mesh weights? | Routes only cover edge traffic; the mesh also covers internal calls and header rules |
| How do you decide to promote? | Side by side metrics per version: errors, latency and a business metric, with set thresholds |
| How do you automate it? | Argo Rollouts or Flagger moving weights in steps, with analysis that can abort |

#### A weak answer and a strong one

> Canary means we deploy to some pods first and if it works we deploy to all.

> A canary runs the new version beside the old one and gives it a small share of real traffic. In a service mesh, a DestinationRule defines stable and canary subsets and a VirtualService sets the weights, so even internal calls get split and one pod can take 5%. I compare both versions side by side on errors, p99 latency and a business metric. In my last project a canary at 5% showed premiums ₹187 lower than stable with zero errors, and we rolled back in a minute.

The strong answer names the objects, says where the split happens and how the decision is made, and ends with a real outcome.

---

## 11. Try This Today

Practise the same objects for free on your laptop with kind and upstream Istio, which OpenShift Service Mesh is built on.

- **Create a cluster:** install kind and run `kind create cluster --name mesh`.
- **Install Istio:** download istioctl from the Istio site and run `istioctl install --set profile=demo -y`, then `kubectl label namespace default istio-injection=enabled`.
- **Deploy Bookinfo:** from the Istio download folder apply `samples/bookinfo/platform/kube/bookinfo.yaml` and `samples/bookinfo/networking/destination-rule-all.yaml`. The reviews service has three versions, perfect for a canary.
- **Run the canary:** write a VirtualService for `reviews` that sends 95% to subset v1 and 5% to v3, then move it to 50 and 50.
- **Add a tester rule:** match the header `end-user` for one name and send only that user to v3, then check the result in Kiali if you installed the addon.

---

## 12. Key Takeaways

- A canary sends a small share of real traffic to the new version and grows it only while the numbers stay healthy.
- In OpenShift Service Mesh, a DestinationRule defines subsets and a VirtualService sets weights and header rules.
- The split happens in each caller's Envoy sidecar, so internal service to service calls can be canaried too.
- Weights do not depend on pod counts, and rolling back is a weight change that takes seconds.
- Compare versions side by side on errors, latency and at least one business metric.
- Argo Rollouts can move the weights in steps and stop on a bad signal.
- Next up is **API gateways**, which explains how one front door can route, protect and shape every API call coming into the cluster.
