# Blue-Green Deployment (Concept)

*Kubernetes › Rolling Updates*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-blue-green-deployment-concept

Esha was an SRE at a bus ticket booking company in Hyderabad. Two days before Sankranti, the busiest week of the year, the team shipped version 5.4 of `booking-api`, which ran as 12 Pods on Kubernetes. The rolling update finished cleanly in six minutes. Twenty minutes later the support dashboard turned red: a change in seat locking was letting two passengers book the same seat on overnight buses to Vijayawada and Bengaluru.

Esha ran `kubectl rollout undo`. The rollback was another rolling update, so it replaced Pods batch by batch while the warm up of each JVM took its time. For seven more minutes some requests hit the bad version and some hit the good one. By the time it was over, 2,400 seats were double booked, the call centre was flooded, and refunds and goodwill coupons cost about ₹6.5 lakh.

In the postmortem the CTO asked one question: why did going back take as long as going forward? The answer was that the old version no longer existed. It had to be rebuilt Pod by Pod. Blue-green deployment fixes exactly that, by keeping the old version fully running until you are sure you no longer need it.

![Map of this topic. A black header node named Blue-Green Deployment points to six parts. Two full copies, one live and one waiting. Kubernetes objects, Deployments and a Service. A release step by step, deploy, test and switch. Rollback in seconds, flip the selector back. The hard parts, database and cost. And interview questions, what they really ask.](../images/kubernetes-blue-green-deployment-concept/1796029406439-38218153.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Blue-Green Deployment Is

> 💡 **In one line**
> 
> Blue-green deployment runs two complete copies of an application, blue with the current version and green with the new one, and moves all live traffic from one to the other in a single switch, so rollback is just switching back.

The colours mean nothing by themselves. They are just names for two slots. Whichever slot serves users right now is **live**; the other is **idle** and receives the next release. After a successful release the roles swap, and the next version goes into the slot that just went idle.

The key difference from a rolling update is *when* the old and new versions share traffic. In a rolling update they share it for the whole rollout. In blue-green they never share it: every user is on blue until the switch, and on green right after it.

---

## 2. How Blue-Green Maps to Kubernetes

Kubernetes has no built in blue-green strategy. A Deployment offers only RollingUpdate and Recreate. You build blue-green out of objects you already know, and the trick is a label.

![Blue-green in Kubernetes. Users come in through Ingress to the Live Service booking-api, highlighted in yellow, whose selector is slot: blue. That Service sends traffic to the Blue Deployment, version 5.3 with 12 Pods, shown in black as live. A dashed arrow labelled after the switch goes from the same Service to the Green Deployment, version 5.4 with 12 Pods, tested. A second node, the Preview Service named booking-api-preview with selector slot: green, points only at the Green Deployment so the team can test it.](../images/kubernetes-blue-green-deployment-concept/1796029407226-615349366.png)

*One Service decides which slot is live. Changing its selector is the whole switch.*

- **Two Deployments:** `booking-api-blue` and `booking-api-green`, identical except for the image and a `slot` label.
- **A live Service:** `booking-api` selects `app: booking-api` plus `slot: blue`. The Ingress points at this Service and never changes.
- **A preview Service:** `booking-api-preview` selects the idle slot, so testers and smoke tests can reach the new version before users do.
- **The switch:** edit one line in the live Service's selector. Endpoints update within seconds and new connections go to the other slot.

---

## 3. The Manifests

Here is the green Deployment and both Services. The blue Deployment is the same file with `green` replaced by `blue` and the older image tag.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: booking-api-green
  namespace: booking
spec:
  replicas: 12
  selector:
    matchLabels:
      app: booking-api
      slot: green
  template:
    metadata:
      labels:
        app: booking-api
        slot: green
    spec:
      containers:
        - name: booking-api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/booking-api:5.4.0
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 500m
              memory: 1Gi
          readinessProbe:
            httpGet:
              path: /ready
              port: 8080
            periodSeconds: 5
---
apiVersion: v1
kind: Service
metadata:
  name: booking-api
  namespace: booking
spec:
  selector:
    app: booking-api
    slot: blue
  ports:
    - port: 80
      targetPort: 8080
---
apiVersion: v1
kind: Service
metadata:
  name: booking-api-preview
  namespace: booking
spec:
  selector:
    app: booking-api
    slot: green
  ports:
    - port: 80
      targetPort: 8080
```

*booking-api-green.yaml: the idle slot plus the live and preview Services.*

- **slot label in the selector:** each Deployment owns only its own Pods, because the selectors differ. Never let two Deployments share an identical selector.
- **Same replica count:** green runs at full size, 12 Pods, so it can take 100% of traffic the moment you switch.
- **readinessProbe:** green Pods join the preview endpoints only when ready, so tests hit warmed up Pods.
- **Live Service selector:** the only line that changes at switch time.

---

## 4. Running a Release Step by Step

![Blue-green release flow in two rows. First row: deploy green at full size with no traffic. Test green through the preview Service. Switch the selector from slot blue to green, highlighted in yellow. Second row: watch for 30 minutes, errors, latency and orders. If there is a problem, switch back to blue, highlighted in yellow. If all is good, scale blue to 0, shown as the black final outcome.](../images/kubernetes-blue-green-deployment-concept/1796029407916-921770632.png)

*Blue stays running until green has proved itself under real traffic.*

#### Deploy and test green

```bash
kubectl apply -f booking-api-green.yaml
kubectl rollout status deployment/booking-api-green -n booking --timeout=10m
kubectl port-forward -n booking svc/booking-api-preview 8080:80
```

*Create the idle slot, wait until all 12 Pods are available, then open a tunnel to the preview Service.*

In a second terminal, call the app through the tunnel. The `/version` endpoint here is the team's own; use whatever your app exposes.

```bash
curl -s localhost:8080/version
```

```plaintext
{"version":"5.4.0","commit":"a91f3c2"}
```

#### Switch live traffic

```bash
kubectl patch service booking-api -n booking \
  -p '{"spec":{"selector":{"app":"booking-api","slot":"green"}}}'
kubectl get service booking-api -n booking -o jsonpath='{.spec.selector}'
```

*Point the live Service at green, then print its selector to confirm.*

On any recent cluster the output looks like this:

```plaintext
service/booking-api patched
{"app":"booking-api","slot":"green"}
```

Check that the endpoints really moved. The Pod IPs should now be green Pod IPs:

```bash
kubectl get endpointslices -n booking -l kubernetes.io/service-name=booking-api
kubectl get pods -n booking -l slot=green -o wide | head -3
```

```plaintext
NAME                ADDRESSTYPE   PORTS   ENDPOINTS                               AGE
booking-api-7xk2p   IPv4          8080    10.0.42.17,10.0.43.5,10.0.44.91 + 9 more...   41d
NAME                                 READY   STATUS    RESTARTS   AGE   IP            NODE
booking-api-green-5c8d7f9b6d-2lq8x   1/1     Running   0          14m   10.0.42.17    ip-10-0-42-201.ap-south-1.compute.internal
booking-api-green-5c8d7f9b6d-8tnvm   1/1     Running   0          14m   10.0.43.5     ip-10-0-43-77.ap-south-1.compute.internal
```

---

## 5. Rollback in Seconds: Esha's Next Release

A month later the team shipped version 5.5 the blue-green way. Preview tests passed. Esha switched the selector at 3:05 PM. At 3:11 PM the payment success rate dropped from 97% to 81% for one bank's UPI flow, a bug no test had covered.

```bash
kubectl patch service booking-api -n booking \
  -p '{"spec":{"selector":{"app":"booking-api","slot":"blue"}}}'
```

*The entire rollback: one patch back to blue.*

Blue had never stopped running. Its 12 Pods were warm, ready and already in the cluster, so traffic was back on 5.4 within seconds. About 90 bookings were affected instead of 2,400. The team fixed the bug in green, tested it again through preview and switched the next morning.

> 💡 **What changed**
> 
> Version 5.5 had a bug just like 5.4 did. The difference was that the safe version was still running at full size. Rollback stopped being a deployment and became a one line change to a Service.

---

## 6. Blue-Green Compared With Other Strategies

|  | RollingUpdate | Recreate | Blue-Green | Canary |
|---|---|---|---|---|
| Downtime | None | Short gap | None | None |
| Old and new share traffic | Yes, during rollout | Never | Never, one switch | Yes, by small percentage |
| Extra capacity | maxSurge only | None | Double during release | A few extra Pods |
| Rollback speed | Minutes, another rollout | Minutes, plus a gap | Seconds, switch back | Seconds, send 0% to canary |
| Test new version before users | No | No | Yes, through preview | Partly, on a few users |
| Built into Deployment | Yes | Yes | No, Services or a tool | No, a tool or mesh |

---

## 7. The Hard Parts and Making It Production Ready

Blue-green sounds simple, and the switch is. The difficulty sits around it.

| Challenge | Why it bites | How teams handle it |
|---|---|---|
| Shared database | Blue and green use the same database; a breaking schema change breaks blue, so rollback fails | Expand and contract: add new columns first, remove old ones a release later |
| Double capacity | 24 Pods instead of 12 during the release | Cluster Autoscaler or Karpenter adds nodes briefly; scale blue down after |
| Long lived connections | Existing keep alive and WebSocket connections stay on blue Pods after the switch | Drain them by restarting clients or closing idle connections on the server |
| Background jobs | Workers in both slots may pick the same queue messages | Run workers only in the live slot or make jobs idempotent |
| Config drift | Blue and green differ in more than the image | Generate both from one template with Helm or Kustomize |

#### Automating it with Argo Rollouts

Editing selectors by hand works, but many teams use **Argo Rollouts**, an open source controller that adds a `Rollout` resource with a built in blue-green strategy. It manages the selectors for you.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Rollout
metadata:
  name: booking-api
  namespace: booking
spec:
  replicas: 12
  revisionHistoryLimit: 3
  selector:
    matchLabels:
      app: booking-api
  template:
    metadata:
      labels:
        app: booking-api
    spec:
      containers:
        - name: booking-api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/booking-api:5.5.1
          ports:
            - containerPort: 8080
  strategy:
    blueGreen:
      activeService: booking-api
      previewService: booking-api-preview
      autoPromotionEnabled: false
      scaleDownDelaySeconds: 1800
```

*rollout.yaml: activeService is the live Service and previewService points at the new version until promotion.*

- **autoPromotionEnabled: false:** the switch waits for a human or pipeline to run `kubectl argo rollouts promote booking-api -n booking`.
- **scaleDownDelaySeconds: 1800:** the old version keeps running for 30 minutes after promotion, which is your instant rollback window. The default is 30 seconds.

---

## 8. Common Myths

**✅ Pros**

- Reality: Kubernetes has no blue-green strategy type; you build it with Services or a tool like Argo Rollouts.
- Reality: rollback is instant only if the database schema still works for the old version.
- Reality: the extra cost lasts only for the release window when you scale the idle slot down afterwards.
- Reality: blue-green tests the full version first, but all users still move at once.

**❌ Cons**

- Myth: you enable blue-green with a field in the Deployment spec.
- Myth: blue-green makes every rollback instant, whatever changed.
- Myth: blue-green always doubles your cloud bill.
- Myth: blue-green exposes the new version to only a few users first.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Same selector on both Deployments | Each Deployment fights over the other's Pods | Add a slot label to every selector |
| Switching before green is fully ready | Some requests fail or hit cold Pods | Wait for rollout status and test through preview |
| Dropping a column in the same release | Switching back to blue fails on missing columns | Use expand and contract migrations |
| Deleting blue right after the switch | Rollback becomes a full redeploy again | Keep blue running for a watch window |
| Pointing the Ingress at a slot | Every switch needs an Ingress change | Keep the Ingress on the live Service |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is blue-green deployment? | Two full environments, one live, switch all traffic at once, rollback by switching back |
| How do you do it in Kubernetes? | Two Deployments with a slot label, live and preview Services, patch the selector, or Argo Rollouts |
| Blue-green vs canary? | All traffic at once versus a small percentage first; blue-green needs double capacity |
| What breaks rollback? | Breaking schema changes, shared queues, long lived connections still on old Pods |
| What does it cost? | Double capacity for the release window and some extra tooling |

#### A weak answer and a strong one

> Blue-green means we have two servers, blue and green, and we deploy to one of them.

> Blue-green keeps two full copies of the app. Users stay on blue while green gets the new version and is tested through a preview Service. Then I change the live Service selector so all traffic moves at once, and rollback is switching it back. Kubernetes has no built in strategy for it, so I use two Deployments with a slot label or Argo Rollouts. The catch is the database: schema changes must be backward compatible, or blue cannot take traffic again.

---

## 11. Try This Today

Build a tiny blue-green switch on a free kind or minikube cluster in about 20 minutes.

- **Two slots:** `kubectl create deployment web-blue --image=nginx:1.27 --replicas=2` and `kubectl create deployment web-green --image=nginx:1.28 --replicas=2`.
- **Live Service:** `kubectl expose deployment web-blue --name=web --port=80`, which selects `app=web-blue`.
- **Check the version:** `kubectl run tmp --rm -it --image=curlimages/curl:8.10.1 --restart=Never -- curl -sI http://web` and read the `Server` header.
- **Switch:** `kubectl patch service web -p '{"spec":{"selector":{"app":"web-green"}}}'`, run the curl again and see the header change to nginx 1.28.
- **Roll back:** patch the selector back to `web-blue` and time how long it takes.

---

## 12. Key Takeaways

- Blue-green runs two full copies and moves all traffic in one switch.
- In Kubernetes it is two Deployments with a slot label and a Service whose selector decides the live slot.
- Test green through a preview Service before users see it.
- Rollback is switching back, which is instant only while blue is running and the schema still suits it.
- The costs are double capacity during the release, careful migrations and draining long lived connections.
- Next up is **Canary Deployment (Concept)**, which sends a new version to a small slice of users first instead of everyone at once.
