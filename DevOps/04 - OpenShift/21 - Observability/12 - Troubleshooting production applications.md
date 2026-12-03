# Troubleshooting production applications

*OpenShift › Observability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-troubleshooting-production-applications

Esha was the on call SRE at an online fashion retailer in Pune on the first night of the big festive sale. The campaign went live at 8 PM, and within five minutes traffic was six times a normal evening. At 8:06 the alert channel lit up: checkout success had dropped from 99% to 81%, and customers were seeing an *Application is not available* page right after tapping Pay.

The `checkout-api` deployment ran 12 pods on an OpenShift cluster. Four of them were restarting again and again. Someone in the war room suggested deleting all the pods. Someone else wanted to roll back a release from two days earlier. The business team said every ten minutes of failed checkouts was costing around ₹14 lakh in orders. Everyone had a theory, and nobody had looked at the evidence yet.

Esha did not guess. Esha followed the same order of checks used on every incident, and had the cause in eight minutes. This lesson teaches that order, with the exact `oc` commands and what their output really means.

![Map of this topic. A black header node, Troubleshooting production apps, points to a dashed box with six parts in two rows. A calm order, outside in, one layer at a time. Pod states, what each status means. First five commands, including describe, logs and events. Getting inside, with oc rsh and oc debug. Esha's sale night, OOMKilled under load. Interview questions, what they really ask.](../images/openshift-troubleshooting-production-applications/1796032749219-665247540.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Production Troubleshooting Really Is

> 💡 **In one line**
> 
> Troubleshooting a production application on OpenShift means following a fixed order of checks from the Route down to the container and node, collecting evidence with oc commands, restoring service first, and then fixing the real cause so it does not return.

The hard part is rarely the commands. It is staying calm while people talk over each other and charts turn red. A fixed order protects you from two classic mistakes: changing things before you know what is broken, and destroying the evidence, for example by deleting the pods whose logs and exit codes would have told you the answer.

Every incident has two goals, in this order. First, **stop the bleeding**: get users working again, even with a temporary step like a rollback or more replicas. Second, **find the real cause** and fix it properly. Mixing the two leads to long outages and repeat incidents.

---

## 2. A Calm Order: Outside In

Start where the user is and walk inward one layer at a time. Each layer either looks healthy, and you move on, or shows the problem.

![The troubleshooting order in two rows. First row: Route, does the router return 503; Service, are there any ready endpoints; Pods, status and restarts, highlighted in yellow. Second row: Container, logs, exit code and limits, highlighted in yellow; Node and dependencies, such as node pressure, the database and DNS; and the final black node, fix, verify, prevent, then write it down.](../images/openshift-troubleshooting-production-applications/1796032750483-963506124.png)

*Walk from the user inward. Most incidents are found at the pod or container layer.*

| Layer | Question to answer | Command |
|---|---|---|
| Route | Is the router reaching any pod? | oc get route checkout-api, then curl the URL |
| Service | Does the Service have ready endpoints? | oc get endpointslices -l kubernetes.io/service-name=checkout-api |
| Pods | Are pods running, ready, restarting? | oc get pods -l app=checkout-api -o wide |
| Container | Why did it exit or fail its probe? | oc describe pod, oc logs --previous |
| Cluster events | What did the scheduler and kubelet say? | oc get events --sort-by=.lastTimestamp |
| Node and dependencies | Is the node or a downstream system the problem? | oc adm top nodes, oc debug node/NAME |

The OpenShift router shows *Application is not available* when a Route has no ready pod behind it. So that page is a clue in itself: the router is fine, and the problem is somewhere below the Service.

---

## 3. Reading Pod States Like a Map

The STATUS column in `oc get pods` is the most useful single word in an incident. Learn what each value points to.

| Status or reason | What it means | Where to look next |
|---|---|---|
| CrashLoopBackOff | The container starts, exits, and kubelet waits longer before each restart | oc logs --previous and Last State in oc describe |
| OOMKilled, exit code 137 | The container used more memory than its limit and the kernel killed it | Memory limit, heap settings, a memory leak |
| Error, exit code 1 | The app exited on its own with an error | Application logs from the previous run |
| ImagePullBackOff | The node cannot pull the image | Image name and tag, pull secret, registry access |
| CreateContainerConfigError | A referenced ConfigMap or Secret is missing | oc describe pod events, the missing object name |
| Pending | No node can run the pod yet | Events: insufficient CPU or memory, quota, PVC binding |
| Running, READY 0/1 | Process is up but the readiness probe fails, so it gets no traffic | Probe path, port, timing, a dependency it checks |

> **Note**
> 
> Exit code 137 means the process received SIGKILL (128 plus 9). Combined with reason OOMKilled it means the memory limit was hit. Exit code 143 is SIGTERM (128 plus 15), which is a normal graceful stop.

---

## 4. The First Five Commands

These are the commands Esha ran, in order. The outputs below are from an OpenShift 4 cluster during the incident; your names and numbers will differ.

#### 1. Which pods are unhealthy?

```bash
oc get pods -n shop -l app=checkout-api -o wide
```

*-o wide adds the pod IP and node, which shows if failures cluster on one node.*

```plaintext
NAME                            READY   STATUS             RESTARTS       AGE   IP            NODE                         NOMINATED NODE   READINESS GATES
checkout-api-6f7d9c8b5-2kx9p    0/1     CrashLoopBackOff   7 (2m10s ago)  41m   10.129.2.44   worker-2.prod.example.com    <none>           <none>
checkout-api-6f7d9c8b5-8wq4n    0/1     Running            6 (40s ago)    41m   10.128.4.19   worker-5.prod.example.com    <none>           <none>
checkout-api-6f7d9c8b5-d7m2c    1/1     Running            0              41m   10.131.0.52   worker-1.prod.example.com    <none>           <none>
```

Restarts on different nodes, so one bad node is unlikely. The problem is in the pods themselves.

#### 2. Why did the last container stop?

```bash
oc describe pod checkout-api-6f7d9c8b5-2kx9p -n shop | grep -A 14 'State:'
```

```plaintext
    State:          Waiting
      Reason:       CrashLoopBackOff
    Last State:     Terminated
      Reason:       OOMKilled
      Exit Code:    137
      Started:      Fri, 06 Nov 2026 20:04:51 +0530
      Finished:     Fri, 06 Nov 2026 20:07:02 +0530
    Ready:          False
    Restart Count:  7
    Limits:
      cpu:     1
      memory:  1Gi
    Requests:
      cpu:      500m
      memory:   1Gi
```

#### 3. What did the app say before it died?

```bash
oc logs checkout-api-6f7d9c8b5-2kx9p -n shop --previous --tail=5
```

*--previous reads the container that just crashed. Without it you only see the fresh one that has barely started.*

```plaintext
2026-11-06 20:06:58.117  INFO 1 --- [nio-8080-exec-87] c.s.checkout.CartService : priced cart 7c1e... items=14
2026-11-06 20:06:59.402  WARN 1 --- [nio-8080-exec-91] c.s.checkout.PaymentClient : gateway latency 2840 ms
2026-11-06 20:07:00.921  INFO 1 --- [nio-8080-exec-12] c.s.checkout.CartService : priced cart 91ab... items=3
2026-11-06 20:07:01.660  WARN 1 --- [nio-8080-exec-44] c.s.checkout.PaymentClient : gateway latency 3115 ms
2026-11-06 20:07:01.998  INFO 1 --- [nio-8080-exec-60] c.s.checkout.CartService : priced cart 0d42... items=8
```

No Java `OutOfMemoryError` in the log. That matters: the JVM heap did not run out. The whole container went past 1Gi, and the kernel killed it from outside.

#### 4. What does the cluster say?

```bash
oc get events -n shop --sort-by=.lastTimestamp | tail -4
```

```plaintext
LAST SEEN   TYPE      REASON      OBJECT                              MESSAGE
3m          Warning   Unhealthy   pod/checkout-api-6f7d9c8b5-8wq4n    Readiness probe failed: HTTP probe failed with statuscode: 503
2m          Warning   BackOff     pod/checkout-api-6f7d9c8b5-2kx9p    Back-off restarting failed container checkout-api in pod checkout-api-6f7d9c8b5-2kx9p_shop(5b1d0c3e-6a2f-4f0e-9d4b-2f6c1a7e8b90)
1m          Normal    Pulled      pod/checkout-api-6f7d9c8b5-2kx9p    Container image "image-registry.openshift-image-registry.svc:5000/shop/checkout-api:2.14.1" already present on machine
40s         Normal    Started     pod/checkout-api-6f7d9c8b5-8wq4n    Started container checkout-api
```

#### 5. How much are the healthy pods using?

```bash
oc adm top pods -n shop -l app=checkout-api --sort-by=memory | head -4
```

```plaintext
NAME                           CPU(cores)   MEMORY(bytes)
checkout-api-6f7d9c8b5-d7m2c   874m         1007Mi
checkout-api-6f7d9c8b5-k3p8z   812m         998Mi
checkout-api-6f7d9c8b5-x9t4r   790m         991Mi
```

The healthy pods were a few MiB away from the same fate. The image set `-Xmx900m`, and under sale traffic the threads, metaspace and network buffers outside the heap pushed the total past 1Gi.

---

## 5. When the Route Returns 503

If users see the router's error page, check whether the Service has any ready endpoints. EndpointSlices replace the older Endpoints API, which recent Kubernetes versions mark as deprecated.

```bash
oc get endpointslices -n shop -l kubernetes.io/service-name=checkout-api
```

```plaintext
NAME                 ADDRESSTYPE   PORTS   ENDPOINTS                             AGE
checkout-api-7xk2p   IPv4          8080    10.131.0.52,10.128.6.31 + 6 more...   211d
```

Only pods that pass readiness are listed as ready. If the slice is empty, every pod is failing readiness, or the Service selector does not match the pod labels. Compare them directly.

```bash
oc get svc checkout-api -n shop -o jsonpath='{.spec.selector}{"\n"}'
oc get pods -n shop --show-labels | head -3
```

Two more checks catch common Route problems: the Route's `targetPort` must name a real Service port, and if TLS is `reencrypt` or `passthrough` the pod must actually serve TLS on that port.

---

## 6. Getting Inside: oc rsh, oc exec and oc debug

Sometimes you need to look from inside the pod or the node. OpenShift gives you three tools, each for a different situation.

| Command | Use it when | Watch out for |
|---|---|---|
| oc rsh pod/NAME | Pod is running and you want a shell | Minimal images may have no curl or ps |
| oc exec NAME -- CMD | You need one command, such as checking an env var | Changes inside the pod vanish on restart |
| oc debug deployment/NAME | Pod crashes too fast to rsh into | Creates a copy with a shell instead of the normal command |
| oc debug node/NAME | You suspect the node itself | Needs cluster admin; run chroot /host first |
| oc adm must-gather | Red Hat support asks for cluster data | Collects a lot; check what you share |

```bash
oc exec -n shop checkout-api-6f7d9c8b5-d7m2c -- printenv JAVA_TOOL_OPTIONS JAVA_OPTS
oc debug deployment/checkout-api -n shop
oc debug node/worker-2.prod.example.com -- chroot /host journalctl -u kubelet --since '20 min ago' --no-pager | tail -20
```

*oc debug deployment starts a debug copy of the pod with the same image, volumes and env but a shell in place of the app, so you can test the start command by hand.*

---

## 7. Esha's Incident, Start to Finish

![Decision tree from pod status. A black node asks what oc get pods shows. Three branches: CrashLoopBackOff, the container keeps exiting, highlighted in yellow; Pending, never scheduled; and Running with 0 of 1 ready, probe failing. Under CrashLoopBackOff: check the Last State reason, OOMKilled or Error, and logs with previous. Under Pending: read the events for CPU, memory, quota or PVC. Under Running not ready: test the probe path for slow start or a dependency that is down.](../images/openshift-troubleshooting-production-applications/1796032751935-156799609.png)

*The status tells you which branch to follow. Each branch has one next command.*

1. **8:06, scope:** the 503 page and 81% success point below the router. Only `checkout-api` is affected.
2. **8:08, evidence:** `oc get pods` shows CrashLoopBackOff on several nodes; `oc describe` shows OOMKilled, exit code 137, limit 1Gi.
3. **8:11, confirm:** no OutOfMemoryError in `logs --previous`, and healthy pods sit near 1000Mi in `oc adm top`.
4. **8:14, stop the bleeding:** raise the memory limit and let the JVM size its heap from it. A rollback would not help, because the old release used the same limits.
5. **8:22, verify:** all 12 pods 1/1 Ready, zero restarts for 10 minutes, checkout success back to 99.3%.
6. **Next day, prevent:** load test with sale level traffic, add a memory alert at 85% of the limit, and write a blameless postmortem.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout-api
  namespace: shop
spec:
  replicas: 12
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
          image: image-registry.openshift-image-registry.svc:5000/shop/checkout-api:2.14.1
          ports:
            - containerPort: 8080
          env:
            - name: JAVA_TOOL_OPTIONS
              value: "-XX:MaxRAMPercentage=70"
          resources:
            requests:
              cpu: 500m
              memory: 2Gi
            limits:
              memory: 2Gi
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
            failureThreshold: 3
          livenessProbe:
            httpGet:
              path: /actuator/health/liveness
              port: 8080
            periodSeconds: 10
            failureThreshold: 3
```

*The fixed Deployment. The hard coded -Xmx900m was removed from the image, so the heap is now 70% of the 2Gi limit and the rest is left for threads and buffers. The startup probe gives the JVM up to 2 minutes before liveness checks begin.*

> 💡 **What changed**
> 
> Esha never guessed. The 503 page pointed below the router, the status pointed at the container, the exit code pointed at memory and the missing OutOfMemoryError pointed outside the heap. Each command removed one possibility, and the fix landed 16 minutes after the first alert.

---

## 8. Common Myths

**✅ Pros**

- Reality: deleting crashing pods throws away the exit code and previous logs you need.
- Reality: OOMKilled means the container limit was hit, which can happen with no Java OutOfMemoryError at all.
- Reality: rolling back only helps if the last change caused the problem; check first.
- Reality: the router's 503 page usually means no ready pods, not a broken router.

**❌ Cons**

- Myth: when pods misbehave, delete them all and let them come back fresh.
- Myth: if the app does not log an out of memory error, memory is not the problem.
- Myth: rollback is always the safest first step.
- Myth: a 503 from the Route means the OpenShift router is down.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running oc logs without --previous | You read a fresh container that has not failed yet | Use --previous for any pod with restarts |
| Changing several things at once | You never learn which change fixed it | One change, then verify, then the next |
| Ignoring events | Scheduling, probe and pull errors stay hidden | Run oc get events --sort-by=.lastTimestamp early |
| Setting -Xmx close to the memory limit | Off heap memory pushes the container into OOMKilled | Use MaxRAMPercentage and leave headroom |
| Liveness probe on a slow starting app | Pods are killed before they finish starting | Add a startupProbe with enough failureThreshold |

---

## 10. Interview Questions on This Topic

Expect at least one scenario question like this in any OpenShift or Kubernetes interview.

| Question | What a strong answer includes |
|---|---|
| A pod is in CrashLoopBackOff. What do you do? | describe for Last State and exit code, logs --previous, events, then the matching fix |
| What does exit code 137 mean? | SIGKILL; with OOMKilled the memory limit was exceeded |
| Users see Application is not available. Where do you look? | Route to Service to EndpointSlices, readiness, selector and port mismatches |
| Pod is Running but not Ready. Why? | Readiness probe failing: wrong path or port, slow start, dependency down |
| How do you debug a pod that crashes instantly? | oc debug deployment/NAME to get a shell in a copy, then run the start command by hand |

#### A weak answer and a strong one

> I would check the logs and restart the pod. If that does not work, I would roll back.

> I go outside in. The 503 page tells me the router has no ready endpoints, so I check pods: CrashLoopBackOff on several nodes rules out one bad node. oc describe shows OOMKilled and exit code 137, logs --previous shows no OutOfMemoryError, so memory outside the heap is the cause. I restore service by raising the limit and letting the JVM size its heap, verify with zero restarts, then add a memory alert and a load test so it cannot surprise us again.

The strong answer follows an order, explains what each piece of evidence ruled out, and separates stopping the bleeding from preventing a repeat.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local, and break things on purpose.

- **Crash loop:** run `oc create deployment crash --image=registry.access.redhat.com/ubi9/ubi-minimal -- sh -c 'echo starting; sleep 5; exit 1'`, wait a minute, then read `oc describe` and `oc logs --previous`.
- **Bad image:** run `oc create deployment badimg --image=registry.access.redhat.com/ubi9/ubi-minimal:no-such-tag` and find the reason in `oc get events`.
- **Debug copy:** run `oc debug deployment/crash` and start the command by hand inside the shell.
- **Clean up:** delete both deployments with `oc delete deployment crash badimg`, then write down the status, exit code and event you saw for each.

---

## 12. Key Takeaways

- Follow one order every time: Route, Service, pods, container, node and dependencies.
- Restore service first, then find and fix the real cause, then prevent a repeat.
- Pod status and exit codes point to the next command: 137 with OOMKilled means the memory limit, not always the heap.
- Never delete failing pods before reading `oc describe`, `oc logs --previous` and events.
- Use `oc debug deployment` for pods that crash too fast, and `oc debug node` for node level checks.
- Next up is **Horizontal Pod Autoscaler**, which adds and removes pods automatically as load changes, so a sale night spike does not depend on someone scaling by hand.
