# Pod lifecycle

*OpenShift › Pods & Workloads*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-pod-lifecycle

Rohan was an SRE at an online grocery company in Hyderabad. The checkout service ran as 6 pods of a Spring Boot app on OpenShift, and the team deployed it three or four times a week. Every single deployment came with the same side effect: for 30 to 40 seconds, a slice of customers saw a 503 page at the payment step.

Most weeks people shrugged. Then on the first evening of the Diwali sale a small fix went out at 7:15 PM. Monitoring showed 1,200 failed checkout requests in under a minute, worth about ₹9 lakh in orders that had to be retried or were lost. The product head wanted to know why a two line change could break checkout at all.

Rohan spent the next morning watching pods start and stop, second by second. The answer was not in the code. It was in how the pods were born, how OpenShift decided they were ready, and how they died. That journey is the pod lifecycle.

![Map of this topic. A black header node reads Pod lifecycle and points to six parts. Birth to death, the full journey. Graceful shutdown, how pods stop. Starting up, init and hooks. Restarts, CrashLoopBackOff. Probes, three health checks. And interview questions, what they really ask.](../images/openshift-pod-lifecycle/1796026972262-347362433.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Pod Lifecycle Is

> 💡 **In one line**
> 
> The pod lifecycle is the sequence every pod goes through, from being scheduled and starting its init and main containers, through health probes and possible restarts, to a graceful shutdown when it is deleted or replaced.

Pods are not meant to live forever. OpenShift creates them, checks them, restarts their containers when they fail, and throws them away during every rollout, node drain or scale down. A Deployment with 6 replicas might create and destroy dozens of pods in a single week.

Each stage has a setting you control: init containers, hooks, probes, a restart policy and a grace period. If you leave them at defaults, OpenShift makes guesses that are fine for a demo and painful for a checkout page. The next topic, Pod phases, zooms into the five phase values a pod reports. This topic follows the whole journey.

---

## 2. The Journey From Start to Ready

![Startup journey from top to bottom. Pending, where the pod is scheduled and the image is pulled. Init containers, which run to completion in order. The main container starts and the postStart hook runs. The startup probe waits for a slow app, highlighted in yellow. Readiness and liveness probes are then checked on a timer, highlighted in yellow. Finally, in black, the pod is Ready and added to the Service endpoints.](../images/openshift-pod-lifecycle/1796026972927-933426485.png)

*A pod only gets traffic at the very last step, when readiness passes.*

1. **Scheduling:** the scheduler picks a node with room for the pod's requests. Until then the pod is Pending.
2. **Setup:** the kubelet asks CRI-O to pull images, and OVN-Kubernetes gives the pod an IP.
3. **Init containers:** each runs to completion, one after another. If one fails, it is retried and the main containers wait.
4. **Main containers:** start together. A `postStart` hook, if set, runs right after the container starts.
5. **Probes:** the startup probe runs first. Once it passes, readiness and liveness probes take over.
6. **Ready:** when readiness passes, the pod IP is added to the Service's endpoints and real traffic arrives.

You can watch this happen live. The output below is from an OpenShift 4.18 cluster during one of Rohan's test rollouts; your pod names will differ.

```bash
oc get pods -l app=checkout -w
```

*-w keeps watching and prints a new line every time the pod changes.*

```plaintext
NAME                       READY   STATUS            RESTARTS   AGE
checkout-6c9f7d8b5-x2kqp   0/1     Pending           0          0s
checkout-6c9f7d8b5-x2kqp   0/1     Init:0/1          0          1s
checkout-6c9f7d8b5-x2kqp   0/1     PodInitializing   0          5s
checkout-6c9f7d8b5-x2kqp   0/1     Running           0          7s
checkout-6c9f7d8b5-x2kqp   1/1     Running           0          33s
```

Look at the last two lines. The container was *Running* at 7 seconds but only *ready*, `1/1`, at 33 seconds. Those 26 seconds are the JVM warming up. Before Rohan's fix, the pod had no readiness probe, so OpenShift treated it as ready at 7 seconds and sent customers to an app that could not answer yet.

---

## 3. Init Containers and Hooks

An **init container** does a job that must finish before the app starts: wait for a database, run a schema check, or fetch a config file. A **hook** runs inside the main container at a specific moment.

| Tool | When it runs | Blocks what | Typical use |
|---|---|---|---|
| Init container | Before any main container starts | Every main container | Wait for a database, prepare files |
| postStart hook | Right after the container starts | The container reaching Running | Register with an external system |
| preStop hook | When the pod is asked to stop, before SIGTERM | The SIGTERM signal | Pause so traffic can drain |

There is no promise that `postStart` runs before the app's own entrypoint, because both start at the same time. Keep it short, and never put slow work in it, or the container will look stuck.

---

## 4. Probes Decide When a Pod Is Healthy

Probes are how OpenShift asks a container "are you alright?". There are three, and each has a different consequence when it fails.

| Probe | Question it asks | If it fails |
|---|---|---|
| startupProbe | Has the app finished starting? | Container is restarted after failureThreshold attempts |
| readinessProbe | Can it take traffic right now? | Pod is removed from Service endpoints; no restart |
| livenessProbe | Is it stuck and beyond saving? | Container is restarted |

Here is the checkout Deployment after Rohan's changes. Spring Boot exposes separate liveness and readiness health groups through Actuator, which suits these probes well.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
spec:
  replicas: 6
  selector:
    matchLabels:
      app: checkout
  template:
    metadata:
      labels:
        app: checkout
    spec:
      terminationGracePeriodSeconds: 45
      initContainers:
        - name: wait-for-db
          image: registry.access.redhat.com/ubi9/ubi-minimal:latest
          command: ["bash", "-c", "until (echo > /dev/tcp/orders-db/5432) 2>/dev/null; do sleep 2; done"]
      containers:
        - name: app
          image: quay.io/shopkart/checkout:4.2.0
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
          livenessProbe:
            httpGet:
              path: /actuator/health/liveness
              port: 8080
            periodSeconds: 10
            failureThreshold: 3
          lifecycle:
            preStop:
              exec:
                command: ["sh", "-c", "sleep 10"]
          resources:
            requests:
              cpu: 500m
              memory: 768Mi
            limits:
              memory: 1Gi
```

*checkout-deployment.yaml*

- **wait-for-db:** loops until a TCP connection to port 5432 on `orders-db` succeeds, so the app never starts against a missing database.
- **startupProbe:** allows up to 24 tries 5 seconds apart, so 120 seconds to start. Liveness and readiness do not run until it passes.
- **readinessProbe:** two failures in a row take the pod out of the Service, without restarting it.
- **livenessProbe:** three failures 10 seconds apart restart a frozen container.
- **preStop and terminationGracePeriodSeconds:** covered in section 6; they are what fixed the errors during rollouts.

> **Note**
> 
> The old Deployment had a liveness probe with `initialDelaySeconds: 10` and no startup probe. On a busy node the JVM sometimes took 35 seconds, so liveness killed the container before it ever started. That is a common source of restart loops on Java apps.

---

## 5. Restarts and CrashLoopBackOff

When a container exits or fails liveness, the pod's `restartPolicy` decides what happens. Deployments always use `Always`. Jobs use `OnFailure` or `Never`.

If a container keeps failing, the kubelet waits longer each time before restarting it: 10 seconds, then 20, then 40, doubling up to a cap of 5 minutes. While it waits, the status shows `CrashLoopBackOff`. The delay resets once a container runs cleanly for 10 minutes.

```bash
oc get pod checkout-6c9f7d8b5-p8vtn -o jsonpath='{.status.containerStatuses[0].lastState.terminated}{"\n"}'
```

*Shows why the previous run of the container ended.*

```plaintext
{"containerID":"cri-o://5b1e4c0d9a7f","exitCode":137,"finishedAt":"2026-11-21T13:45:52Z","reason":"OOMKilled","startedAt":"2026-11-21T13:44:03Z"}
```

| Exit code or reason | What it usually means |
|---|---|
| 0, Completed | The process finished normally |
| 1, Error | The app exited with an error; read oc logs --previous |
| 137, OOMKilled | The container went over its memory limit and was killed |
| 137, Error | Killed with SIGKILL, often after the grace period ran out |
| 143 | The process was ended by SIGTERM, which is normal during shutdown |

Exit code 137 is 128 plus 9, the number of SIGKILL. Exit code 143 is 128 plus 15, the number of SIGTERM. Knowing these two saves a lot of guessing in incidents.

---

## 6. How a Pod Dies Gracefully

This was the second half of Rohan's problem. During a rollout, old pods are deleted. What happens next is a race between the network and the app.

![Shutdown flow in two rows. Top row: a delete or rollout marks the pod Terminating. Endpoints are updated so no new traffic is sent, highlighted in yellow. The preStop hook runs and sleeps 10 seconds. Bottom row: SIGTERM is sent and the app finishes its requests, highlighted in yellow. Then, in black, the pod is gone, with SIGKILL sent if it is still running after the grace period.](../images/openshift-pod-lifecycle/1796026974632-589443818.png)

*Removing the pod from endpoints and running preStop happen at the same time, so the sleep gives the network time to catch up.*

1. **Marked Terminating:** the API server sets a deletion timestamp and the grace period clock starts.
2. **Endpoints updated:** the pod is removed from the Service, and routers and node proxies stop sending new requests. This takes a few seconds to reach everywhere.
3. **preStop runs:** at the same time, the kubelet runs the hook. A short sleep keeps the app serving while the network catches up.
4. **SIGTERM:** after preStop, the main process gets SIGTERM and should finish in flight requests and exit.
5. **SIGKILL:** if anything is still running when `terminationGracePeriodSeconds` (default 30) runs out, the kubelet sends SIGKILL.

Without a preStop hook, the app got SIGTERM in the same second the pod was removed from endpoints. The router still had the old pod in its list for a moment, so new requests hit a closing app and got 503. That is what the Diwali customers saw.

The grace period covers preStop too. With a 10 second sleep and a 45 second grace period, the app has about 35 seconds after SIGTERM. Spring Boot needs `server.shutdown=graceful` so it stops taking new requests and finishes the ones in flight.

> 💡 **What changed for Rohan**
> 
> With a startup probe, a readiness probe, a 10 second preStop sleep, a 45 second grace period and graceful shutdown switched on, Rohan ran 20 test rollouts against a load test at 300 requests per second. Errors during rollout fell from about 2,000 to zero. The next sale weekend had eleven deployments and not a single failed checkout from any of them.

---

## 7. Reading the Lifecycle From Events

Events tell the lifecycle story in order. They are the first thing to check when a pod is slow to become ready.

```bash
oc get events --field-selector involvedObject.name=checkout-6c9f7d8b5-x2kqp --sort-by=.lastTimestamp
```

```plaintext
LAST SEEN   TYPE      REASON           OBJECT                         MESSAGE
40s         Normal    Scheduled        pod/checkout-6c9f7d8b5-x2kqp   Successfully assigned shopkart-prod/checkout-6c9f7d8b5-x2kqp to worker-3.ocp.prod.internal
39s         Normal    AddedInterface   pod/checkout-6c9f7d8b5-x2kqp   Add eth0 [10.130.4.18/23] from ovn-kubernetes
38s         Normal    Started          pod/checkout-6c9f7d8b5-x2kqp   Started container wait-for-db
34s         Normal    Started          pod/checkout-6c9f7d8b5-x2kqp   Started container app
22s         Warning   Unhealthy        pod/checkout-6c9f7d8b5-x2kqp   Startup probe failed: Get "http://10.130.4.18:8080/actuator/health/liveness": dial tcp 10.130.4.18:8080: connect: connection refused
```

The startup probe warning is expected while the JVM boots. It becomes a problem only if it keeps repeating until the failure threshold, at which point the container restarts.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: Running only means a container process started; Ready means it can take traffic.
- Reality: a failed readiness probe removes the pod from traffic but never restarts it.
- Reality: OpenShift sends SIGTERM first and waits for the grace period before SIGKILL.
- Reality: a startup probe protects slow apps without delaying liveness forever.

**❌ Cons**

- Myth: once a pod shows Running, it is ready for users.
- Myth: readiness and liveness probes do the same job.
- Myth: deleting a pod kills its processes instantly.
- Myth: a big initialDelaySeconds is the best way to handle slow starts.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No readiness probe | Traffic reaches pods before the app is up | Add a readiness probe on a real health endpoint |
| Liveness probe checks the database | A database blip restarts every pod at once | Liveness checks only the process itself |
| No preStop delay | 503 errors for a few seconds on every rollout | Add a short preStop sleep |
| App ignores SIGTERM | Every shutdown ends in SIGKILL and exit 137 | Handle SIGTERM and enable graceful shutdown |
| Grace period shorter than preStop plus drain | Requests cut off mid flight | Set terminationGracePeriodSeconds above both |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Readiness versus liveness? | Readiness controls traffic with no restart; liveness restarts a stuck container |
| Why use a startup probe? | Slow starting apps get time to boot before liveness can kill them |
| What happens when you delete a pod? | Terminating, endpoints removed, preStop, SIGTERM, grace period, SIGKILL |
| What does CrashLoopBackOff mean? | Repeated failures with exponential restart delay up to 5 minutes |
| What is exit code 137? | SIGKILL, often OOMKilled or the grace period running out |

#### A weak answer and a strong one

> When you delete a pod, OpenShift kills it and starts a new one. Probes check if it is healthy.

> Deleting a pod marks it Terminating, removes it from endpoints and runs preStop at the same time, then sends SIGTERM and waits up to terminationGracePeriodSeconds before SIGKILL. On a Spring Boot checkout service I fixed rollout 503s with a 10 second preStop sleep, graceful shutdown, a 45 second grace period and a readiness probe on the Actuator readiness group.

The strong answer walks through the steps in order, explains the race between endpoints and SIGTERM, and backs it with a real fix and real numbers.

---

## 10. Try This Today

This works on the free Red Hat Developer Sandbox or on OpenShift Local.

- **Watch startup:** in one terminal run `oc get pods -w`; in another create a Deployment with `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24`.
- **Read events:** run `oc get events --sort-by=.lastTimestamp` and match each line to a stage in this lesson.
- **Trigger a crash:** create `oc create deployment crash --image=registry.access.redhat.com/ubi9/ubi-minimal -- false` and watch the restart delay grow.
- **Watch shutdown:** delete a web pod with `oc delete pod NAME` and see it move through Terminating while a new one starts.

---

## 11. Key Takeaways

- Every pod goes through scheduling, init containers, main containers, probes and, finally, termination.
- Running is not the same as Ready; only readiness puts a pod into Service endpoints.
- Use a startup probe for slow apps, readiness for traffic and liveness only for truly stuck processes.
- Graceful shutdown is preStop, then SIGTERM, then SIGKILL after terminationGracePeriodSeconds.
- CrashLoopBackOff is a growing restart delay; exit codes 137 and 143 tell you how the last run ended.
- Next up is **Pod phases**, which explains Pending, Running, Succeeded, Failed and Unknown, and how they differ from the status column you see in oc get pods.
