# Startup probes

*OpenShift › Deployments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-startup-probes

Navya was a platform engineer at a logistics company in Hyderabad. The team ran a Spring Boot service called `route-engine` on an OpenShift 4.16 cluster. On every start it loaded a 1.8 GB road graph for 40 warehouses into memory, which took between 140 and 210 seconds depending on how busy the node was. The Deployment had a liveness probe with `initialDelaySeconds: 60`, `periodSeconds: 10` and `failureThreshold: 3`.

For months nobody noticed the problem, because the pods rarely restarted. Then at 11 PM on a Tuesday the cluster team drained worker nodes for an upgrade. All three route-engine pods restarted at roughly the same time, and at about 90 seconds the liveness probe killed each one while it was still loading. They came back, loaded again, and were killed again. The pods sat in `CrashLoopBackOff` for 35 minutes, and night shift dispatchers could not plan a single delivery route.

The quick fix that night was to raise the liveness `failureThreshold` to 25. It worked, but two weeks later a pod hung on a database lock in the middle of the day and OpenShift took more than four minutes to restart it. Navya realised the team was using one tool for two different jobs. The right tool for the slow first boot is a **startup probe**.

![Map of this topic. A black header node reads Startup probes and points to six parts. What it does, guards the slow first boot. Three probes, who runs when. Adding it, YAML or oc set probe. Picking numbers, the budget formula. Debugging failures, Navya's crash loop fixed. And interview questions, what they really ask.](../images/openshift-startup-probes/1796026173357-467326985.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Startup Probe Is

> 💡 **In one line**
> 
> A startup probe is a health check that the kubelet runs only while a container is starting; until it succeeds, liveness and readiness probes are switched off, and if it keeps failing past its limit the container is killed and restarted.

OpenShift runs on Kubernetes, so probes in OpenShift are plain Kubernetes probes defined in the pod template of a Deployment, StatefulSet or DaemonSet. The `startupProbe` field has been stable since Kubernetes 1.20, so every supported OpenShift 4 release has it.

The kubelet on the node runs the probe, not the API server and not your app. It supports four check types, the same as the other probes:

- **httpGet:** an HTTP GET to a path and port on the pod. Any status from 200 to 399 counts as success.
- **tcpSocket:** success if a TCP connection to the port opens. Good for databases and brokers with no HTTP endpoint.
- **exec:** runs a command inside the container. Exit code 0 is success.
- **grpc:** calls the standard gRPC health checking service on a port.

> Liveness asks: are you stuck? Readiness asks: can you take traffic? Startup asks: have you finished booting yet?

---

## 2. Why Liveness Alone Breaks Slow Apps

Before startup probes existed, teams had two bad choices for slow starting apps, and Navya tried both.

| Approach | What happens at boot | What happens later when the app hangs |
|---|---|---|
| Short liveness settings (delay 60s, 3 failures, every 10s) | App is killed at about 90s, before it finishes loading | Hung app restarted within about 30s, which is good |
| Long initialDelaySeconds (240s) | Liveness waits 240s even when boot takes 90s | Fine once running, but every restart wastes minutes |
| High failureThreshold (25 failures) | App survives a 250s boot | Hung app keeps running for over 4 minutes before restart |
| Startup probe plus normal liveness | Up to 300s allowed for boot, checked every 10s | Hung app restarted within about 30s |

The startup probe splits the two concerns. It can be patient because it matters once per start, and liveness can stay strict.

---

## 3. How the Kubelet Runs Startup, Liveness and Readiness

When a container starts, the kubelet checks whether it has a startup probe. If it does, that is the only probe that runs. Liveness and readiness are held back, and the pod shows `0/1` ready the whole time.

![Flow of the three probes from top to bottom. The container starts and the kubelet begins probing. The startup probe runs, highlighted in yellow, while liveness and readiness wait. After failureThreshold failures in a row, too many failures, the container is killed and restarted according to restartPolicy, shown in grey. On the first success, the startup probe stops and is done for this start. Then two probes take over: the liveness probe, which restarts a hung container, and the readiness probe, shown in black, which adds the pod to the Service endpoints.](../images/openshift-startup-probes/1796026174061-765847677.png)

*The startup probe is a gate. Nothing else is checked until it opens.*

- **Before success:** only the startup probe runs, every `periodSeconds`. The pod gets no Service traffic.
- **On first success:** the startup probe is done for this container start. `successThreshold` must be 1 for startup and liveness probes.
- **After success:** liveness and readiness begin with their own settings. If a later liveness failure restarts the container, the startup probe runs again for the new start.
- **On too many failures:** the kubelet kills the container and records the event, exactly like a liveness failure.

---

## 4. Writing a Startup Probe in a Deployment

Here is Navya's final route-engine Deployment. Spring Boot Actuator exposes `/actuator/health/liveness` and `/actuator/health/readiness` when it detects Kubernetes, and the Spring Boot docs suggest reusing the liveness endpoint for the startup probe.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: route-engine
  namespace: fleet-prod
spec:
  replicas: 3
  selector:
    matchLabels:
      app: route-engine
  template:
    metadata:
      labels:
        app: route-engine
    spec:
      containers:
        - name: route-engine
          image: image-registry.openshift-image-registry.svc:5000/fleet-prod/route-engine:2.4.1
          ports:
            - name: http
              containerPort: 8080
          resources:
            requests:
              cpu: 500m
              memory: 2Gi
            limits:
              memory: 3Gi
          startupProbe:
            httpGet:
              path: /actuator/health/liveness
              port: http
            periodSeconds: 10
            timeoutSeconds: 3
            failureThreshold: 30
          livenessProbe:
            httpGet:
              path: /actuator/health/liveness
              port: http
            periodSeconds: 10
            timeoutSeconds: 3
            failureThreshold: 3
          readinessProbe:
            httpGet:
              path: /actuator/health/readiness
              port: http
            periodSeconds: 5
            timeoutSeconds: 3
            failureThreshold: 3
```

*The startup probe allows 30 checks, 10 seconds apart. Liveness keeps tight settings because it only starts after boot.*

- **port: http:** refers to the named container port, so changing the port number later needs one edit, not three.
- **timeoutSeconds: 3:** the default is 1 second. A JVM under load at boot can easily take longer to answer, so a slightly bigger timeout avoids false failures.
- **initialDelaySeconds:** left out on purpose. It defaults to 0, and the startup probe already covers the waiting.

Apply it and look at the probe lines. On an OpenShift 4.16 cluster the output looks like this; your pod names and IPs will differ.

```bash
oc apply -f route-engine.yaml
oc describe pod -l app=route-engine | grep -E 'Liveness|Readiness|Startup'
```

```plaintext
    Liveness:     http-get http://:http/actuator/health/liveness delay=0s timeout=3s period=10s #success=1 #failure=3
    Readiness:    http-get http://:http/actuator/health/readiness delay=0s timeout=3s period=5s #success=1 #failure=3
    Startup:      http-get http://:http/actuator/health/liveness delay=0s timeout=3s period=10s #success=1 #failure=30
```

---

## 5. Adding Probes With oc set probe

You do not always have the YAML handy. The `oc` CLI has a `set probe` command that edits the pod template for you and triggers a new rollout.

```bash
oc set probe deployment/route-engine --startup \
  --get-url=http://:8080/actuator/health/liveness \
  --period-seconds=10 --failure-threshold=30 --timeout-seconds=3
```

*`--startup` picks the probe type. `--liveness` and `--readiness` work the same way.*

```plaintext
deployment.apps/route-engine probes updated
```

Other check types use different flags. A TCP check suits a database, and an exec check runs a command after the `--` separator.

```bash
oc set probe statefulset/postgres --startup --open-tcp=5432 --period-seconds=5 --failure-threshold=24
oc set probe deployment/batch-worker --startup --period-seconds=5 --failure-threshold=12 -- cat /tmp/ready
oc set probe deployment/route-engine --startup --remove
```

In the web console, open the Deployment, choose **Actions** then **Add Health Checks**, and you will find Readiness, Liveness and Startup probe sections with the same fields.

> **Note**
> 
> Every change to a probe changes the pod template, so OpenShift rolls out new pods. On a busy production Deployment, make probe changes in Git and roll them out at a calm time, not in the middle of an incident.

---

## 6. Choosing failureThreshold and periodSeconds

The only formula you need: the longest boot a startup probe allows is about `initialDelaySeconds + failureThreshold × periodSeconds`. Measure your slowest real start, add a safety margin of 30 to 50 percent, and pick numbers that fit.

| Kind of app | Typical slowest start | Example startup settings | Boot budget |
|---|---|---|---|
| Small Go or Node.js API | 5 to 15 seconds | period 5, failureThreshold 6 | 30 seconds |
| Spring Boot service | 40 to 90 seconds | period 10, failureThreshold 15 | 150 seconds |
| Navya's route-engine | 140 to 210 seconds | period 10, failureThreshold 30 | 300 seconds |
| Database replaying WAL after a crash | 1 to 10 minutes | period 10, failureThreshold 90 | 900 seconds |

Keep `periodSeconds` short, 5 or 10 seconds, and raise `failureThreshold` instead. A short period means the pod is marked started soon after it really finishes booting. A 60 second period would make a 70 second boot look like a 120 second boot.

To find the slowest real start, check the logs. Spring Boot prints a line such as `Started RouteEngineApplication in 187.4 seconds`.

---

## 7. Watching It Work and Debugging Failures

Navya rolled out the new Deployment and watched the pods. During boot the pod is Running but not ready, which is exactly what should happen.

```bash
oc get pods -l app=route-engine -w
```

```plaintext
NAME                            READY   STATUS    RESTARTS   AGE
route-engine-6d8f7c9b54-k2xqp   0/1     Running   0          45s
route-engine-6d8f7c9b54-k2xqp   0/1     Running   0          3m12s
route-engine-6d8f7c9b54-k2xqp   1/1     Running   0          3m18s
```

When restarts do happen, the Events tell you which probe did it. The kubelet writes a different message for each probe type. This is what the old liveness only setup produced on the night of the outage:

```bash
oc describe pod route-engine-7b9c5d6f48-tr8wn | tail -6
```

```plaintext
  Warning  Unhealthy  2m10s (x9 over 6m30s)  kubelet  Liveness probe failed: Get "http://10.128.2.45:8080/actuator/health/liveness": dial tcp 10.128.2.45:8080: connect: connection refused
  Normal   Killing    2m10s (x3 over 5m50s)  kubelet  Container route-engine failed liveness probe, will be restarted
  Normal   Pulled     2m9s (x4 over 7m)      kubelet  Container image "image-registry.openshift-image-registry.svc:5000/fleet-prod/route-engine:2.4.1" already present on machine
  Normal   Created    2m9s (x4 over 7m)      kubelet  Created container route-engine
  Normal   Started    2m9s (x4 over 7m)      kubelet  Started container route-engine
  Warning  BackOff    40s (x6 over 3m)       kubelet  Back-off restarting failed container route-engine in pod route-engine-7b9c5d6f48-tr8wn_fleet-prod(5c1e7a2b-9f43-4d8e-a6b1-2e7c0d9f4a13)
```

With a startup probe in place, a boot that runs past the budget shows `Startup probe failed` and `failed startup probe, will be restarted` instead. Then use `oc logs --previous` to read the log of the container that was killed and decide whether it was still loading or had actually crashed.

![Debugging flow from top to bottom. A black node reads pod keeps restarting during rollout. Next, run oc describe pod and read the Events. A yellow decision asks which probe failed. If liveness failed, add a startup probe so liveness stops killing the boot. If startup failed, run oc logs with the previous flag to see whether it was still booting. If yes, still loading, raise failureThreshold for a bigger startup budget, shown in yellow. If no, it crashed, fix the app, shown in grey, because the probe numbers are fine.](../images/openshift-startup-probes/1796026174889-65179066.png)

*The Events name the probe. The previous container log tells you whether to tune the probe or fix the code.*

#### Navya's rollout, done properly

1. **Measure:** restart route-engine five times on a busy node and record the Started line. The worst was 214 seconds.
2. **Budget:** add about 40 percent, giving 300 seconds, so `periodSeconds: 10` and `failureThreshold: 30`.
3. **Reset liveness:** put liveness back to 3 failures every 10 seconds with no initial delay.
4. **Commit and roll out:** change the YAML in Git and let the GitOps sync apply it during a quiet hour.
5. **Test the bad day:** drain one worker node and watch the pod stay at 0/1 for about 3 minutes, then go 1/1 with 0 restarts.
6. **Alert on it:** add an alert on repeated container restarts so a probe that starts failing gets noticed before users do.

> 💡 **What changed**
> 
> Navya did not make the app start faster. The startup probe simply told OpenShift how long a healthy boot can take, which let liveness go back to catching real hangs in about 30 seconds instead of four minutes.

---

## 8. Common Myths

**✅ Pros**

- Reality: the startup probe runs only during boot; after its first success it stops for that container.
- Reality: a long initialDelaySeconds wastes time on every start, even fast ones, while a startup probe finishes as soon as the app is up.
- Reality: a pod with a startup probe gets no traffic until both startup and readiness succeed.
- Reality: fast apps that boot in a few seconds usually do not need one at all.

**❌ Cons**

- Myth: a startup probe keeps checking the app for its whole life.
- Myth: a big initialDelaySeconds on liveness does the same job.
- Myth: the startup probe sends traffic to the pod once it passes.
- Myth: every container must have all three probes.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Raising liveness failureThreshold for a slow boot | Hung pods take minutes to restart later | Add a startup probe and keep liveness strict |
| Using a 60 second periodSeconds | Pods are marked started up to a minute late | Use 5 or 10 seconds and raise failureThreshold |
| Sizing the budget from a laptop start | Busy nodes boot slower and pods crash loop | Measure the slowest start on a real cluster node |
| Pointing the probe at an endpoint that checks the database | A database blip restarts every pod | Probe a cheap endpoint that checks only the app itself |
| Setting successThreshold above 1 | The API server rejects the Deployment | Leave successThreshold at 1 for startup and liveness |

---

## 10. Interview Questions on This Topic

Probes come up in almost every OpenShift or Kubernetes interview, and startup probes are where interviewers check whether you have run real slow apps.

| Question | What a strong answer includes |
|---|---|
| What is a startup probe for? | Protecting slow booting containers; liveness and readiness are disabled until it succeeds |
| How long does a startup probe wait? | About initialDelaySeconds plus failureThreshold times periodSeconds |
| Why not just raise initialDelaySeconds? | It delays every start and does not adapt; the startup probe ends as soon as the app is up |
| Pods are in CrashLoopBackOff after a rollout. How do you check probes? | oc describe pod Events, which probe failed, oc logs --previous |
| Can successThreshold be 3 on a startup probe? | No, it must be 1 for startup and liveness probes |

#### A weak answer and a strong one

> A startup probe checks if the app has started. You use it when the app is slow.

> A startup probe gates the other probes. While it runs, liveness and readiness are off, and the container is killed only if it fails failureThreshold times. I size it from the slowest measured boot: our Spring Boot route service took up to 214 seconds, so I used 30 failures every 10 seconds for a 300 second budget, and put liveness back to 3 failures so a hung pod restarts in about 30 seconds.

The strong answer explains how the probes interact, gives the formula and shows numbers from real work.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift, or OpenShift Local on your laptop. This Deployment fakes a 45 second boot, and its startup budget is deliberately too small.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: slow-start
spec:
  replicas: 1
  selector:
    matchLabels:
      app: slow-start
  template:
    metadata:
      labels:
        app: slow-start
    spec:
      containers:
        - name: app
          image: registry.access.redhat.com/ubi9/ubi-minimal:latest
          command: ["sh", "-c", "sleep 45; touch /tmp/started; sleep infinity"]
          startupProbe:
            exec:
              command: ["cat", "/tmp/started"]
            periodSeconds: 5
            failureThreshold: 6
          livenessProbe:
            exec:
              command: ["cat", "/tmp/started"]
            periodSeconds: 10
            failureThreshold: 3
```

*A 30 second budget (6 x 5) for a 45 second boot. It will fail on purpose.*

- **Step 1:** apply it with `oc apply -f slow-start.yaml` and watch with `oc get pods -w`. You should see restarts.
- **Step 2:** run `oc describe pod -l app=slow-start` and find the *Startup probe failed* events.
- **Step 3:** fix it with `oc set probe deployment/slow-start --startup --period-seconds=5 --failure-threshold=12 -- cat /tmp/started`.
- **Step 4:** watch the new pod stay at 0/1 for about 45 seconds and then turn 1/1 with 0 restarts. Delete it with `oc delete deployment slow-start`.

---

## 12. Key Takeaways

- A startup probe runs only while a container boots, and it holds liveness and readiness until it succeeds.
- The boot budget is about initialDelaySeconds plus failureThreshold times periodSeconds.
- Keep periodSeconds short and raise failureThreshold, sized from the slowest real start plus a margin.
- Liveness can then stay strict, so hung pods restart in seconds, not minutes.
- oc describe pod Events tell you which probe failed, and oc logs --previous tells you why.
- Next up is **Container image fundamentals**, which opens the Container Images module by explaining what an image really is: layers, manifests, digests and registries.
