# Blue-green deployment

*OpenShift › Deployments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-blue-green-deployment

Vihaan runs the platform team at KiranaCart, an online grocery company in Bengaluru. The checkout service runs as 8 pods on an OpenShift 4.18 cluster and handles about 1,200 orders a minute on a sale evening. During the Diwali sale last year, a rolling update shipped version 4.11 of checkout with a bug in the coupon code. Half the pods were new by the time the error graphs turned red.

Rolling back took 9 minutes. The old pods had to come back one by one, each waiting for its readiness probe, while the new ones kept failing orders. By the end, about 3,400 orders had failed and support had a long night. In the review, the head of engineering asked one question: why does going back take as long as going forward?

Vihaan's answer for the next big release was a blue-green deployment. Both versions would be fully running before a single customer touched the new one, and going back would be one command. This lesson builds exactly that on OpenShift.

![Map of this topic. A black header node, Blue-green deployment, points to six parts. Two live versions, blue serves and green waits. The switch, one route patch. The YAML, Deployments, Services and Route. Testing green, preview route first. Rollback in seconds, point back to blue. Interview questions, what they really ask.](../images/openshift-blue-green-deployment/1796026535919-996275710.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Blue-Green Deployment Is

> 💡 **In one line**
> 
> Blue-green is a release pattern where you run the current version (blue) and the new version (green) side by side at full size, test green privately, then move all traffic to green in one step, keeping blue running so you can switch back instantly.

Blue-green is not a value you set in `spec.strategy`. A Kubernetes Deployment only knows `RollingUpdate` and `Recreate`. Blue-green is a pattern you build from ordinary OpenShift objects: two Deployments, two Services and a Route that points at one of them. The colours are just names; what matters is that one copy is live and the other is idle.

The big idea is that the switch and the rollback are the same tiny action. You never wait for pods to start during a switch, because they are already running and ready.

> A rolling update changes the pods. A blue-green release changes only where the traffic goes.

---

## 2. How Traffic Flows in Blue-Green on OpenShift

![Blue-green architecture on OpenShift. Shoppers reach checkout.kiranacart.in. The Route named checkout, shown in black, uses spec.to to pick one Service. Today it sends live traffic to Service checkout-blue, version 4.11 with 8 pods, highlighted in yellow. A dashed arrow marked after switch goes to Service checkout-green, version 4.12 with 8 pods. A grey Route named checkout-preview, for testers only, also points to checkout-green. Both Services use one shared database whose schema works for both versions.](../images/openshift-blue-green-deployment/1796026536687-187049843.png)

*The Route decides which colour is live. The preview Route lets testers reach green before customers do.*

- **Route checkout:** the public entry point on the OpenShift router. Its `spec.to` names exactly one Service, and that Service is the live colour.
- **Service checkout-blue and checkout-green:** each selects the pods of one Deployment through a `version` label.
- **Route checkout-preview:** a second hostname pointing at green, used for smoke tests and QA before the switch.
- **Shared database:** both colours talk to the same database, so the schema must work for both versions at once.

> **Note**
> 
> A Route only controls traffic that enters through the OpenShift router. Pods inside the cluster that call `checkout-blue.shop.svc` directly are not moved by a Route patch. If internal callers matter, switch a shared Service selector instead, as Section 5 shows.

---

## 3. The YAML: Two Deployments, Two Services, One Route

Blue is already running version 4.11. Green is the same Deployment with a new name, a new `version` label and the new image.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout-green
  namespace: shop
  labels:
    app: checkout
    version: green
spec:
  replicas: 8
  selector:
    matchLabels:
      app: checkout
      version: green
  template:
    metadata:
      labels:
        app: checkout
        version: green
    spec:
      containers:
        - name: checkout
          image: quay.io/kiranacart/checkout:4.12.0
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
              cpu: 500m
              memory: 768Mi
            limits:
              memory: 1Gi
```

*The green Deployment. Blue is identical except for its name, the version label and the 4.11 image.*

```yaml
apiVersion: v1
kind: Service
metadata:
  name: checkout-blue
  namespace: shop
spec:
  selector:
    app: checkout
    version: blue
  ports:
    - name: http
      port: 8080
      targetPort: 8080
---
apiVersion: v1
kind: Service
metadata:
  name: checkout-green
  namespace: shop
spec:
  selector:
    app: checkout
    version: green
  ports:
    - name: http
      port: 8080
      targetPort: 8080
---
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: checkout
  namespace: shop
spec:
  host: checkout.kiranacart.in
  to:
    kind: Service
    name: checkout-blue
    weight: 100
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

*One Service per colour and a single public Route that currently points at blue.*

- **version label:** the only thing that separates blue pods from green pods. Each Service selects one value.
- **spec.to.name:** the field you change to switch colours. Everything else in the Route stays the same.
- **tls.termination: edge:** the router ends TLS, so the certificate does not change when the colour changes.

---

## 4. Testing Green Before Anyone Sees It

Vihaan applies the green Deployment and waits for all 8 pods. Then a preview Route gives testers a private hostname.

```bash
oc apply -f checkout-green.yaml
oc rollout status deployment/checkout-green -n shop --timeout=5m
oc create route edge checkout-preview -n shop \
  --service=checkout-green --hostname=checkout-preview.apps.prod.kiranacart.in
curl -s https://checkout-preview.apps.prod.kiranacart.in/version
```

On the KiranaCart cluster the output looks like this; your names will differ.

```plaintext
deployment.apps/checkout-green created
Waiting for deployment "checkout-green" rollout to finish: 6 of 8 updated replicas are available...
Waiting for deployment "checkout-green" rollout to finish: 7 of 8 updated replicas are available...
deployment "checkout-green" successfully rolled out
route.route.openshift.io/checkout-preview created
{"service":"checkout","version":"4.12.0"}
```

QA runs the full coupon test suite against the preview hostname: 140 test orders in 12 minutes, all passing. Customers are still on blue the whole time and see nothing.

---

## 5. The Switch and the Rollback

#### Switching the Route

```bash
oc patch route/checkout -n shop --type=merge \
  -p '{"spec":{"to":{"name":"checkout-green"}}}'
oc get route checkout -n shop
```

```plaintext
route.route.openshift.io/checkout patched
NAME       HOST/PORT                PATH   SERVICES         PORT   TERMINATION     WILDCARD
checkout   checkout.kiranacart.in          checkout-green   http   edge/Redirect   None
```

The router reloads its configuration within a few seconds and new requests go to green. Rolling back is the same command with `checkout-blue`. No pods start or stop in either direction.

#### A safer switch script

Vihaan wraps the switch in a script so nobody points the Route at a colour that is not fully ready.

```bash
#!/usr/bin/env bash
set -euo pipefail

NS="shop"
ROUTE="checkout"
TARGET="${1:?usage: ./switch.sh blue|green}"

if [[ "$TARGET" != "blue" && "$TARGET" != "green" ]]; then
  echo "target must be blue or green" >&2
  exit 1
fi

want=$(oc get deployment "checkout-${TARGET}" -n "$NS" -o jsonpath='{.spec.replicas}')
ready=$(oc get deployment "checkout-${TARGET}" -n "$NS" -o jsonpath='{.status.availableReplicas}')

if [[ "${ready:-0}" -lt "$want" ]]; then
  echo "checkout-${TARGET} has ${ready:-0}/${want} pods available, not switching" >&2
  exit 1
fi

oc patch route "$ROUTE" -n "$NS" --type=merge \
  -p "{\"spec\":{\"to\":{\"name\":\"checkout-${TARGET}\"}}}"
oc get route "$ROUTE" -n "$NS" -o jsonpath='{.spec.to.name}{"\n"}'
```

*switch.sh refuses to switch unless every pod of the target colour is available.*

#### Switching a Service selector instead

If other pods call checkout inside the cluster, give them one stable Service named `checkout` and switch its selector. The public Route then points at that Service too, so one patch moves both internal and external traffic.

```bash
oc patch service/checkout -n shop --type=merge \
  -p '{"spec":{"selector":{"app":"checkout","version":"green"}}}'
```

---

## 6. Blue-Green Compared With Other Strategies

|  | Rolling update | Recreate | Blue-green |
|---|---|---|---|
| Downtime | None if probes are right | Short outage on every release | None |
| Versions live together | Yes, mixed during rollout | Never | Only one gets traffic at a time |
| Extra capacity needed | A few surge pods | None | Double, for the release window |
| Rollback speed | Minutes, pods restart | Minutes plus another outage | Seconds, one patch |
| Test new version with real infra first | No | No | Yes, through a preview route |
| Built in to Deployment | Yes, the default | Yes | No, built from Routes and Services |

The cost line matters. For the sale release, KiranaCart paid for 8 extra pods of 500m CPU each for about an hour. That was a few hundred rupees of compute against thousands of failed orders the year before.

---

## 7. The Release, Step by Step

![Blue-green release flow in two rows. Top row: deploy green beside live blue. Test green on the preview route. Switch the route, one patch moves all traffic, highlighted in yellow. Bottom row: watch for 30 minutes, errors and latency. Keep blue warm as the instant way back, highlighted in yellow. Scale blue to 0, release finished, shown in black.](../images/openshift-blue-green-deployment/1796026537606-854338531.png)

*The switch is the shortest step. Most of the time goes into testing and watching.*

1. Make any database change backward compatible first, so 4.11 and 4.12 both work on the new schema.
2. Apply the green Deployment and wait for `oc rollout status` to succeed.
3. Create the preview Route and run smoke and QA tests against it.
4. Run `./switch.sh green` during a normal traffic period, not at the peak.
5. Watch error rate, latency and order count in the dashboard for 30 minutes.
6. If anything looks wrong, run `./switch.sh blue`. If all is well, run `oc scale deployment/checkout-blue -n shop --replicas=0`.
7. Next release, the colours swap roles: blue gets the new image and green is live.

This is how the next sale went. Vihaan switched to 4.12 at 4 PM, three hours before the peak. At 4:06 PM the dashboard showed a small rise in payment timeouts for one bank's UPI flow. Vihaan ran `./switch.sh blue`, and within about five seconds traffic was back on 4.11. The team fixed the timeout setting, redeployed green, tested it on the preview Route again and switched at 5:10 PM. Total failed orders for the day from the release: 31.

> 💡 **What changed**
> 
> The code bug could still happen. What changed is how long it hurts. A bad release on blue-green is one patch away from being undone, so the damage is measured in seconds, not in thousands of orders.

---

## 8. Common Myths

**✅ Pros**

- Reality: blue-green is a pattern built from Routes, Services and Deployments, not a strategy field.
- Reality: the database is usually shared, so schema changes must work for both versions.
- Reality: extra capacity is only needed during the release window; blue scales to zero after.
- Reality: Argo Rollouts, available through OpenShift GitOps, can automate the same switch.

**❌ Cons**

- Myth: you enable blue-green by setting spec.strategy.type to BlueGreen.
- Myth: blue and green each get their own database, so data is never an issue.
- Myth: blue-green always doubles your cloud bill for good.
- Myth: blue-green only works if you write your own scripts forever.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Dropping a column in the same release | Rollback to blue breaks because blue needs the column | Expand first, remove old columns in a later release |
| Switching before green is fully ready | Some requests fail on pods still starting | Check availableReplicas or use a switch script |
| Scaling blue to zero right after the switch | Rollback now needs a cold start | Keep blue running for a soak period |
| Only patching the Route | Internal callers on the blue Service stay on blue | Switch a shared Service selector for internal traffic |
| Forgetting background workers | Blue and green both process the same queue jobs | Pause or scale down workers on the idle colour |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is blue-green deployment? | Two full environments, one live, switch traffic in one step, instant rollback |
| How do you build it on OpenShift? | Two Deployments and Services, Route spec.to or a Service selector switch |
| How do you handle the database? | Shared DB, backward compatible expand and contract migrations |
| What are the downsides? | Double capacity during release, care with queues, sessions and schema |
| Blue-green vs canary? | Blue-green moves all traffic at once; canary moves a small share first |

#### A weak answer and a strong one

> Blue-green means you have two environments and you switch between them. It gives zero downtime.

> Blue-green runs the current and new versions side by side at full size. On OpenShift I keep two Deployments and two Services, test green on a preview Route, then patch the public Route's spec.to to green. Rollback is the same patch back to blue. The hard part is the database, so migrations must be backward compatible. On a Diwali release we used it to cut rollback from 9 minutes to a few seconds.

The strong answer names the actual objects, explains the rollback, raises the database problem without being asked, and finishes with a real result.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift. Plan on 30 minutes.

- **Create blue:** `oc create deployment hello-blue --image=quay.io/openshift/origin-hello-openshift` and `oc expose deployment hello-blue --port=8080`.
- **Create green:** repeat with the name `hello-green` and set `RESPONSE=green` with `oc set env deployment/hello-green RESPONSE=green`. Set `RESPONSE=blue` on blue the same way.
- **Expose:** `oc expose service hello-blue --name=hello` and open the Route host shown by `oc get route hello`.
- **Switch:** patch the Route's `spec.to.name` to `hello-green`, refresh, then switch back and time how long each change takes.

---

## 12. Key Takeaways

- Blue-green runs two full versions and moves all traffic from one to the other in one step.
- On OpenShift it is built from two Deployments, two Services and a Route whose spec.to picks the live colour.
- Test green on a preview Route first, and keep blue running so rollback is a single patch.
- Database changes must work for both colours, and internal callers need a Service selector switch.
- Next up is **Canary deployment**, which sends a small share of real traffic to the new version first and grows it only while the numbers stay healthy.
