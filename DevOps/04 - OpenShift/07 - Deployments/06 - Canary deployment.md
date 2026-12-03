# Canary deployment

*OpenShift › Deployments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-canary-deployment

Anika is an SRE at a food delivery startup in Hyderabad. The search service, which ranks restaurants as people type, runs as 10 pods on OpenShift and takes about 3,000 requests a second at dinner time. Last quarter the team shipped a new ranking model to every pod at once with a normal rolling update. It passed every test in staging.

In production, p99 latency jumped from 180 ms to 1.4 seconds. Staging had a few thousand restaurants; production had 2.6 lakh, and one new query did a full scan on the big index. For 40 minutes every diner in every city felt a slow app, and orders dropped about 8% before the rollback finished.

The ranking team was about to ship version 7.4 with another new model. Anika's rule this time was simple: real traffic would see it first, but only a small slice of it, and the slice would grow only while the numbers stayed healthy. That is a canary deployment, and OpenShift Routes can do it with no extra tools.

![Map of this topic. A black header node, Canary deployment, points to six parts. What a canary is, a small share first. Route weights, alternateBackends. The YAML, two Services and one Route. Watching the canary, errors, latency and versions. Promote or abort, step up or go back to 0. Interview questions, what they really ask.](../images/openshift-canary-deployment/1796026696688-662450124.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Canary Deployment Is

> 💡 **In one line**
> 
> A canary deployment sends a small, controlled share of real production traffic to the new version while the old version serves the rest, then raises that share step by step only while error rate and latency stay healthy, and drops it to zero the moment they do not.

The name comes from coal mines, where a canary warned miners about bad air before it hurt them. Here the canary version meets real users, real data and real load, but only a few of them. If it is sick, 5% of users notice for a few minutes instead of 100% for 40 minutes.

Like blue-green, canary is a pattern, not a Deployment strategy field. On OpenShift you build it from two Deployments, two Services and one Route that splits traffic by weight.

> Blue-green asks: is the new version ready for everyone? Canary asks: is it ready for a few more people than it has now?

---

## 2. How Route Weights Split Traffic

An OpenShift Route normally sends traffic to one Service in `spec.to`. It can also list up to three more Services in `spec.alternateBackends`, so one Route can serve up to four Services. Each Service gets a `weight` from 0 to 256, and the router splits new traffic in proportion to those weights.

![Canary traffic split on OpenShift. Diners searching send 3,000 requests a second to the Route named search, shown in black, with weights 95 and 5. 95 percent goes to Service search-stable, version 7.3 with 10 pods. 5 percent goes to Service search-canary, version 7.4 with 1 pod, highlighted in yellow. Both Services feed a grey Prometheus node that compares both versions.](../images/openshift-canary-deployment/1796026697446-549708887.png)

*The Route weights decide the split, not the number of pods.*

- **Weight per Service:** the share is set at the Service level. The router then spreads each Service's share across its own pods.
- **Pods do not change the split:** search-canary can have 1 pod and still get exactly 5%, as long as that pod can handle the load.
- **Weight 0:** the Service stays in the Route but gets no new traffic. This is your instant abort.
- **Sticky cookies:** for HTTP and edge routes the router sets a cookie, so a browser that lands on the canary usually stays there. Users get a consistent experience instead of flipping between versions.

> **Note**
> 
> Route weights only control traffic that enters through the OpenShift router. Service to service calls inside the cluster go straight to Services and ignore these weights. For canaries on internal traffic, teams use Red Hat OpenShift Service Mesh, which is based on Istio and can split by percentage or by header at the request level.

---

## 3. The YAML: Stable, Canary and a Weighted Route

The stable Deployment already runs 10 pods of 7.3 with the label `track: stable`. The canary is a second Deployment with one pod of 7.4.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: search-canary
  namespace: search
spec:
  replicas: 1
  selector:
    matchLabels:
      app: search
      track: canary
  template:
    metadata:
      labels:
        app: search
        track: canary
    spec:
      containers:
        - name: search
          image: quay.io/thalirun/search:7.4.0
          ports:
            - name: http
              containerPort: 8080
          readinessProbe:
            httpGet:
              path: /ready
              port: 8080
            periodSeconds: 5
          resources:
            requests:
              cpu: "1"
              memory: 2Gi
            limits:
              memory: 2Gi
---
apiVersion: v1
kind: Service
metadata:
  name: search-canary
  namespace: search
spec:
  selector:
    app: search
    track: canary
  ports:
    - name: http
      port: 8080
      targetPort: 8080
```

*The canary Deployment and its own Service. search-stable has the same shape with track: stable and 10 replicas.*

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: search
  namespace: search
spec:
  host: search.thalirun.in
  to:
    kind: Service
    name: search-stable
    weight: 95
  alternateBackends:
    - kind: Service
      name: search-canary
      weight: 5
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

*One Route, two backends. Changing the two weight values is the whole release.*

- **track label:** keeps stable and canary pods separate, so each Service selects only its own version.
- **to and alternateBackends:** the primary Service and the extra ones. Weights are relative, so 95 and 5 means 95% and 5%.
- **Resources on the canary:** one pod taking 5% of 3,000 requests a second gets about 150 requests a second. Size it for that, or it fails for the wrong reason.

---

## 4. Shifting Weights From the Command Line

You can edit the YAML, but `oc set route-backends` is quicker during a release. With no weights it shows the current split.

```bash
oc set route-backends search -n search search-stable=95 search-canary=5
oc set route-backends search -n search
```

On Anika's OpenShift 4.18 cluster the output looks like this:

```plaintext
route.route.openshift.io/search backends updated
NAME           KIND     TO             WEIGHT
routes/search  Service  search-stable  95 (95%)
routes/search  Service  search-canary  5 (5%)
```

To check the real split from outside, send requests without cookies and count the versions. curl does not keep cookies unless you ask it to, so each request is a fresh client.

```bash
for _ in $(seq 1 200); do
  curl -s https://search.thalirun.in/version
  echo
done | sort | uniq -c
```

```plaintext
    189 {"version":"7.3.0"}
     11 {"version":"7.4.0"}
```

11 out of 200 is 5.5%, which is what a 5% weight looks like on a small sample. Aborting is one command: `oc set route-backends search -n search search-stable=100 search-canary=0`.

---

## 5. Gates: Deciding When to Move On

A canary is only as good as the numbers you check before each step. Anika wrote down the gates before the release, not during it.

| Step | Canary weight | Hold for | Move on only if |
|---|---|---|---|
| 1 | 5% | 30 minutes | 5xx rate under 0.5% and p99 under 300 ms on the canary |
| 2 | 25% | 30 minutes | Same gates, and canary CPU under 70% of its request |
| 3 | 50% | 1 hour | Same gates through the dinner peak |
| 4 | 100% | Until next release | Scale canary up, then make 7.4 the new stable |

![Canary rollout steps. Top row: 5 percent for 30 minutes, then 25 percent for 30 minutes, then 50 percent for 1 hour. After that, a yellow gate check at every step looks at errors and p99 latency. If healthy, promote, and the canary becomes stable, shown in black. If unhealthy, abort and set the canary weight back to 0.](../images/openshift-canary-deployment/1796026698124-963546732.png)

*Each step has to earn the next one.*

With user workload monitoring turned on, the app's metrics land in the cluster's Prometheus and can be queried through the Thanos Querier route. This script steps the weights and aborts on a bad error rate. The metric and label names depend on what your app exposes and how its ServiceMonitor is set up, and your user needs the cluster-monitoring-view role or similar.

```bash
#!/usr/bin/env bash
set -euo pipefail

NS="search"
ROUTE="search"
THANOS="https://$(oc get route thanos-querier -n openshift-monitoring -o jsonpath='{.spec.host}')"
TOKEN="$(oc whoami -t)"
QUERY='sum(rate(http_requests_total{namespace="search",service="search-canary",code=~"5.."}[5m])) / sum(rate(http_requests_total{namespace="search",service="search-canary"}[5m]))'

error_rate() {
  curl -s -H "Authorization: Bearer ${TOKEN}" \
    --data-urlencode "query=${QUERY}" "${THANOS}/api/v1/query" \
    | jq -r '.data.result[0].value[1] // "0"'
}

for w in 5 25 50 100; do
  oc set route-backends "$ROUTE" -n "$NS" "search-stable=$((100 - w))" "search-canary=${w}"
  echo "canary at ${w}%"
  sleep 1800
  rate="$(error_rate)"
  if awk -v r="$rate" 'BEGIN { exit !(r > 0.005) }'; then
    oc set route-backends "$ROUTE" -n "$NS" search-stable=100 search-canary=0
    echo "error rate ${rate} is above 0.5%, canary set to 0" >&2
    exit 1
  fi
done
```

*canary.sh steps the weights every 30 minutes and puts all traffic back on stable if the canary's 5xx rate crosses 0.5%.*

For anything beyond a simple script, Red Hat OpenShift GitOps can install Argo Rollouts, which runs canary steps and Prometheus analysis as part of a `Rollout` resource and can drive OpenShift Route weights through a traffic router plugin.

---

## 6. Canary Compared With Blue-Green and Rolling

|  | Rolling update | Blue-green | Canary |
|---|---|---|---|
| Who sees the new version first | Whoever hits the new pods | Everyone at once after the switch | A small, chosen share |
| Control over the share | Only through pod counts | All or nothing | Exact weights from 0 to 100% |
| Damage from a bad release | Grows as pods roll | Everyone until you switch back | Limited to the canary share |
| Extra capacity | A few surge pods | Double during release | Only the canary pods |
| Time to finish | Minutes | Minutes plus soak | Often hours, by design |
| Best for | Routine low risk changes | Big changes needing instant rollback | Risky changes that need real traffic |

---

## 7. How Anika's Release Actually Went

1. **6:30 PM:** canary pod ready, Route set to 95 and 5.
2. **6:41 PM:** the dashboard shows canary p99 at 900 ms against 180 ms on stable. The 5xx rate is fine, but the latency gate fails.
3. **6:42 PM:** Anika sets the canary weight to 0. Only about 5% of searches saw slow results, for about 11 minutes.
4. **Next day:** the ranking team finds a missing index on the new model's lookup table and fixes it.
5. **6:30 PM to 9:00 PM:** a fresh canary passes 5%, 25% and 50% through the dinner peak with p99 at 175 ms.
6. **9:05 PM:** 7.4 becomes the stable image, the canary Deployment scales to 0, and orders stay flat all evening.

> 💡 **What changed**
> 
> The new model had the same kind of bug as last quarter. The difference was the blast radius: a slow app for every diner in every city for 40 minutes became a slow search for one in twenty diners for 11 minutes.

---

## 8. Common Myths

**✅ Pros**

- Reality: Route weights control the split, so a canary with 1 pod can still get exactly 5%.
- Reality: OpenShift Routes do weighted canaries out of the box; a mesh adds header and internal routing.
- Reality: the gates must be written down before the release, or people talk themselves past bad numbers.
- Reality: canaries catch problems that only appear with production data and load.

**❌ Cons**

- Myth: you need 20 pods to send 5% of traffic to a canary.
- Myth: you cannot do canary on OpenShift without installing a service mesh.
- Myth: watching the graphs and deciding on the spot is good enough.
- Myth: if staging passed, a canary adds nothing.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Comparing canary to last week's numbers | Normal daily changes look like regressions or hide them | Compare canary and stable side by side, at the same time |
| Under sizing the single canary pod | It fails on load, not on code, and you abort for nothing | Size the canary for its share of real traffic |
| Holding each step for 2 minutes | Slow leaks and cache effects never show up | Hold long enough to cover real traffic patterns |
| Testing the split with a browser | The sticky cookie keeps you on one version | Use cookie free requests like curl to check the split |
| Breaking schema changes in the canary | Stable pods fail on the new schema | Keep migrations backward compatible during the canary |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a canary deployment? | Small share of real traffic first, raised in steps behind metric gates, instant abort |
| How do you do it on OpenShift? | Two Deployments and Services, Route alternateBackends with weights, oc set route-backends |
| What do you measure? | Error rate and latency on canary versus stable at the same time, plus saturation |
| Canary vs blue-green? | Canary limits blast radius gradually; blue-green switches everyone and rolls back instantly |
| What about internal traffic? | Route weights only affect router traffic; a service mesh handles service to service canaries |

#### A weak answer and a strong one

> Canary means you release to some users first and if it works you release to everyone.

> A canary sends a small, controlled share of real traffic to the new version. On OpenShift I run stable and canary as separate Deployments and Services and put both on one Route with alternateBackends, starting at 95 and 5. Before each step I compare canary and stable error rate and p99 against written gates. Once that caught a latency regression at 5% and we set the weight to 0 within a minute, so only about 5% of searches were affected.

The strong answer names the real objects, explains the gates, and shows the blast radius was actually limited.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift. Plan on 30 minutes.

1. Create two Deployments from `quay.io/openshift/origin-hello-openshift` named `hello-stable` and `hello-canary`, and set `RESPONSE=stable` and `RESPONSE=canary` with `oc set env`.
2. Expose each one on port 8080 with `oc expose deployment`.
3. Create a Route with `oc expose service hello-stable --name=hello`.
4. Run `oc set route-backends hello hello-stable=90 hello-canary=10`.
5. Use the curl loop from Section 4 with `sort | uniq -c` to count responses over 200 requests.
6. Change the weights to 50 and 50, then to 100 and 0, and watch the counts follow.

---

## 12. Key Takeaways

- A canary sends a small share of real traffic to the new version and grows it only while gates pass.
- OpenShift Routes split traffic by Service weight with alternateBackends, up to four Services per Route.
- oc set route-backends changes the split in one command, and weight 0 is the instant abort.
- Compare canary and stable side by side against gates you wrote down before the release.
- Next up is **Rolling updates**, which looks closely at maxSurge, maxUnavailable and probes, the settings that make the default strategy safe.
