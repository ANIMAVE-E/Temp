# Deployment strategies

*OpenShift › Deployments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-deployment-strategies

Amaira was a DevOps engineer at a stock broking startup in Mumbai with about 3 lakh active traders. The order service ran as 6 pods on OpenShift. Version 3 of the service changed how orders were stored: it renamed a database column and wrote orders in a new format that version 2 could not read. The team planned the release for 9:00 AM, fifteen minutes before the market opened.

Nobody thought about the deployment strategy. The Deployment used the default, a rolling update, so for about 6 minutes old and new pods ran side by side. Version 2 pods tried to read orders written by version 3 pods and threw errors. 1,200 orders failed in the first minutes of trading, and the support team took 400 angry calls before lunch. The code was correct. The way it was released was not.

![Map of this topic. A black header node reads Deployment strategies and points to six parts. Two built in types: RollingUpdate and Recreate. Canary releases: route weights 90 and 10. Recreate: stop all, then start. Choosing one: Amaira's market open fix. Blue green: switch the route at once. Interview questions: what they really ask.](../images/openshift-deployment-strategies/1796026559255-765881489.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Deployment Strategy Is

> 💡 **In one line**
> 
> A deployment strategy is the plan for how running pods of the old version are replaced by pods of the new version, which decides whether users see downtime, whether two versions run at once, how much extra capacity you need and how fast you can roll back.

Every release has the same goal: users end up on the new version. The strategy decides the path. Some paths are fast and cheap but cause a short outage. Some keep the app up but run two versions together. Some cost double the pods for a while but let you switch back in one second.

On OpenShift you will meet strategies at two levels. The **Deployment object** itself supports two types, `RollingUpdate` and `Recreate`. The patterns people call **blue green** and **canary** are built on top, using two Deployments plus Services and a Route that decides where traffic goes.

> The strategy is a business decision dressed up as a YAML field.

---

## 2. The Two Built In Types

The `spec.strategy` field of a Deployment picks the type. If you leave it out, OpenShift uses a rolling update with 25% surge and 25% unavailable.

```yaml
spec:
  replicas: 6
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 25%
      maxUnavailable: 25%
```

*The default strategy written out in full.*

```bash
oc get deployment order-service -o jsonpath='{.spec.strategy}{"\n"}'
```

*Check which strategy a live Deployment uses.*

```plaintext
{"rollingUpdate":{"maxSurge":"25%","maxUnavailable":"25%"},"type":"RollingUpdate"}
```

- **RollingUpdate:** starts new pods and removes old ones a few at a time. With 6 replicas and 25%, up to 2 extra pods can start (rounded up) and at most 1 pod can be unavailable (rounded down). No downtime if readiness probes are right, but both versions serve traffic for a while.
- **Recreate:** scales the old ReplicaSet to zero, waits for those pods to terminate, then starts the new ones. Only one version ever runs, at the cost of a gap where nothing serves requests.

The older `DeploymentConfig` also had a `Custom` strategy and lifecycle hooks. DeploymentConfig is deprecated since OpenShift 4.14, so for new apps you use a Deployment and build anything extra around it. The next topic, **Rolling deployment**, covers the rolling settings in depth.

---

## 3. Recreate: When Two Versions Cannot Live Together

Recreate is the right choice when old and new code must never run at the same moment. Typical cases are breaking database changes, apps that hold an exclusive lock on a file or a `ReadWriteOnce` volume, and singletons like a scheduler that must not run twice.

```yaml
spec:
  replicas: 6
  strategy:
    type: Recreate
```

*No rollingUpdate block. Recreate does not take one.*

If you switch an existing Deployment with a patch, remove the rolling settings in the same patch. Otherwise the API server refuses it.

```bash
oc patch deployment/order-service --type=merge -p '{"spec":{"strategy":{"type":"Recreate","rollingUpdate":null}}}'
```

*Setting rollingUpdate to null deletes the old block.*

Leave out `"rollingUpdate":null` and you get this error, because the old defaults are still stored on the object:

```plaintext
The Deployment "order-service" is invalid: spec.strategy.rollingUpdate: Forbidden: may not be specified when strategy `type` is 'Recreate'
```

> **Note**
> 
> Recreate means real downtime, usually as long as the slowest pod takes to stop plus the new pods take to become ready. Plan it in a quiet window and show a maintenance page if users will notice.

---

## 4. Blue Green: Two Environments and One Switch

In blue green you run the current version (blue) and the new version (green) as two separate Deployments, each with its own Service. The Route points at blue. You deploy green, test it through a private route, then point the public Route at green. Rollback is pointing it back.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: orders-green
spec:
  selector:
    app: order-service
    version: green
  ports:
    - port: 8080
      targetPort: 8080
```

*A Service that selects only the green pods by their version label.*

```bash
oc set route-backends orders orders-green=100 orders-blue=0
oc set route-backends orders
```

*Move all traffic to green in one command, then print the current split.*

```plaintext
NAME           KIND     TO            WEIGHT
routes/orders  Service  orders-green  100 (100%)
routes/orders  Service  orders-blue   0 (0%)
```

The cost is capacity: for a while you run 12 pods instead of 6. The benefit is that the switch takes about a second and so does the rollback. Blue green still runs two versions against the same database, so it does not fix a breaking schema change on its own.

---

## 5. Canary: Let a Few Users Go First

A canary sends a small share of real traffic to the new version and watches error rates and latency before sending more. OpenShift Routes support this natively with weighted backends.

![Traffic flow from top to bottom. Users reach orders.apps.prod.tradekart.in, which goes to the yellow Route orders node with weights set on its backends. The Route sends 90 percent to a white node, Service orders-v1 with stable pods on version 2, and 10 percent to a black node, Service orders-v2 with canary pods on version 3.](../images/openshift-deployment-strategies/1796026559885-329960131.png)

*The Route splits traffic between two Services. Changing the weights moves users with no redeploy.*

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: orders
spec:
  host: orders.apps.prod.tradekart.in
  to:
    kind: Service
    name: orders-v1
    weight: 90
  alternateBackends:
    - kind: Service
      name: orders-v2
      weight: 10
  port:
    targetPort: 8080
  tls:
    termination: edge
```

*A Route can list up to three alternate backends next to the main one.*

```bash
oc set route-backends orders orders-v1=90 orders-v2=10
oc set route-backends orders --adjust orders-v2=+15%
```

*Start at 10%, then move another 15% to the canary once metrics look healthy.*

Weights are relative numbers from 0 to 256, and the router turns them into shares. The split is per connection, so with sticky session cookies a user tends to stay on one version. For finer control, such as sending only users with a certain header, teams use OpenShift Service Mesh or Argo Rollouts, which Red Hat OpenShift GitOps can install.

---

## 6. Choosing a Strategy

| Strategy | Downtime | Extra pods | Two versions at once | Rollback speed | Good for |
|---|---|---|---|---|---|
| Rolling update | None if probes are right | A few (maxSurge) | Yes, for minutes | Another rollout | Most stateless services |
| Recreate | Yes, short gap | None | Never | Another full restart | Breaking schema, RWO volumes, singletons |
| Blue green | None | Double for a while | Deployed yes, serving no | About a second | Risky releases needing instant undo |
| Canary | None | A few canary pods | Yes, on purpose | Set weight to 0 | Testing with real users gradually |

![Decision tree from top to bottom. The first yellow question asks: can old and new versions run together? If no, choose Recreate and accept a short outage. If yes, the second yellow question asks: need an instant switch and instant rollback? If yes, choose Blue green with two full environments. If no, the third yellow question asks: test on a small share of users first? If yes, choose Canary with route weights. If no, choose the black Rolling update node, the default.](../images/openshift-deployment-strategies/1796026560612-152308787.png)

*Answer the questions in order. The first one rules out everything except Recreate.*

> 💡 **The first question matters most**
> 
> Every strategy except Recreate runs two versions against shared things such as the database, caches and message queues. If version N and N+1 cannot share them, no amount of route weights will save you. Fix that with backward compatible changes first, then choose the strategy.

---

## 7. Amaira's Release, Done Properly

For the next breaking release Amaira wrote a plan the whole team could follow, and it shipped with zero failed orders.

1. **Split the change:** release 3.0 adds the new column and writes to both old and new columns, so versions 2 and 3 can run together.
2. **Canary first:** deploy `order-service-v3` beside v2 and run `oc set route-backends orders orders-v1=95 orders-v2=5` at 8:30 AM.
3. **Watch:** compare error rate and p95 latency of both Services in the monitoring dashboard for 20 minutes.
4. **Step up:** 25%, then 50%, then 100% as each step stays healthy.
5. **Clean up:** scale v2 to zero after the market closes at 3:30 PM, keeping it for one day as a fallback.
6. **Finish the migration:** a later release drops the old column, now safe because no v2 pod is left.

The difference was not a new tool. It was asking the first question in the decision tree before the release instead of after 1,200 failed orders.

---

## 8. Common Myths

**✅ Pros**

- Reality: a rolling update runs two versions together, so it needs backward compatible changes.
- Reality: the Deployment object only knows RollingUpdate and Recreate; blue green and canary are patterns around it.
- Reality: Recreate is a valid choice when a short planned outage is safer than mixed versions.
- Reality: OpenShift Routes do weighted canaries without any extra product.

**❌ Cons**

- Myth: rolling updates are always zero risk because there is no downtime.
- Myth: you set type: BlueGreen or type: Canary in the Deployment YAML.
- Myth: Recreate is an old fashioned strategy nobody should use.
- Myth: canary releases need a service mesh.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rolling out a breaking schema change | Old pods fail on new data | Make changes backward compatible or use Recreate |
| Switching to Recreate with only type changed | API server returns Forbidden | Set rollingUpdate to null in the same patch |
| Blue green without enough quota | Green pods stay Pending | Check ResourceQuota for double pods first |
| Canary with no metrics to compare | Bad version reaches 100% anyway | Watch error rate and latency per Service |
| Deleting blue right after the switch | No instant rollback left | Keep blue scaled down for a day |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Which strategies does a Deployment support? | RollingUpdate (default, 25% and 25%) and Recreate |
| When would you choose Recreate? | Versions cannot coexist: breaking schema, RWO volume, singleton jobs |
| How do you do blue green on OpenShift? | Two Deployments and Services, switch the Route backend, keep blue for rollback |
| How do you do a canary on OpenShift? | Route alternateBackends with weights, oc set route-backends, watch metrics |
| What do all non Recreate strategies need? | Backward compatible changes to shared data and APIs |

#### A weak answer and a strong one

> We use rolling updates because they give zero downtime. Blue green and canary are for big companies.

> A Deployment has two types: RollingUpdate, the default, and Recreate. Blue green and canary are patterns: two Deployments with their own Services, and the Route decides the split using weights, which I change with oc set route-backends. I pick by asking first whether two versions can run together. If not, I either make the change backward compatible or use Recreate in a maintenance window.

The strong answer separates built in types from patterns, names the OpenShift mechanism and shows a clear way of deciding.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift. It takes about 30 minutes.

- **Two versions:** create `hello-v1` and `hello-v2` Deployments with `oc new-app`, each using a different small web image or message, and expose them as Services.
- **One Route:** run `oc expose service hello-v1 --name=hello`, then `oc set route-backends hello hello-v1=90 hello-v2=10`.
- **Measure:** run `for _ in $(seq 1 50); do curl -s http://$(oc get route hello -o jsonpath='{.spec.host}'); done | sort | uniq -c` and count the split.
- **Switch:** set the weights to 0 and 100 for a blue green cutover, then patch one Deployment to Recreate and watch `oc get pods -w` during a restart.

---

## 12. Key Takeaways

- A deployment strategy decides downtime, extra capacity, mixed versions and rollback speed.
- Deployments support only RollingUpdate, the default with 25% surge and unavailable, and Recreate.
- Blue green and canary on OpenShift are built with two Deployments, two Services and Route weights.
- Always ask first whether two versions can run together; if not, make the change compatible or use Recreate.
- Keep the old version around until the new one has proven itself.
- Next up is **Rolling deployment**, which digs into maxSurge, maxUnavailable, minReadySeconds and progress deadlines so the default strategy works the way you expect.
