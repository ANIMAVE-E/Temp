# Readiness probes

*OpenShift › Deployments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-readiness-probes

Avni was an SRE at an edtech company in Noida. Every evening at 7 PM about 60,000 students joined live mock tests, and their answers went to `quiz-service`, a Python FastAPI app running as 6 pods on an OpenShift 4.16 cluster. When a pod started, it loaded 12,000 questions and answer keys from Redis into memory. That took about 25 seconds, but the web server opened port 8000 in under 2 seconds.

The Deployment had no readiness probe. So OpenShift marked each new pod ready as soon as its container started, and the router began sending it answer submissions straight away. For the next 25 seconds those requests hit an empty cache and failed with HTTP 500. Every rollout during test hours cost around 1,400 failed submissions, and the support team spent the next morning answering angry parents. The developers had started asking for a rule: no deploys after 5 PM.

Avni did not want a deploy freeze. The pods were fine after 25 seconds. They just needed a way to tell OpenShift "not yet".

![Map of this topic. A black header node reads Readiness probes and points to six parts in a dashed box. What it does, gates traffic only. What to check inside /ready. Traffic flow, endpoints and router. Rollouts, Avni's deploy errors fixed. Writing one, YAML and timing. Interview questions, what they really ask.](../images/openshift-readiness-probes/1796026497150-841456621.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Readiness Probe Does

> 💡 **In one line**
> 
> A readiness probe is a check the kubelet runs against a container again and again for its whole life, and its only job is to decide whether the pod should receive traffic from Services and Routes right now.

The key word is **traffic**. When a readiness probe fails, OpenShift does not restart anything. The pod keeps running, the probe keeps running, and the pod is simply taken out of the list of endpoints that receive requests. When the probe passes again, the pod goes back in.

That makes readiness the right tool for any situation where a container is alive but should not serve requests yet, or for a while: warming a cache, loading a model, waiting for a migration lock, or shedding load when it is overloaded.

> **Note**
> 
> Readiness also decides the READY column in `oc get pods`. A pod showing `0/1 Running` is a running container whose readiness probe has not passed.

---

## 2. How Traffic Follows Readiness

A Service does not send traffic to pods directly. The control plane keeps EndpointSlices for each Service, listing every matching pod's IP with a `ready` condition. kube-proxy or OVN-Kubernetes, and the OpenShift router behind your Route, only send requests to endpoints marked ready.

![Readiness flow from top to bottom. A white node reads kubelet runs the probe every periodSeconds. A yellow decision checks the probe result. If it passes, the pod is ready true in the EndpointSlice, and then a black node shows the Service and Route sending it traffic. If it fails 3 times, the pod is ready false and pulled out of rotation, and a grey node shows the pod keeps running with no restart and keeps probing.](../images/openshift-readiness-probes/1796026498920-455085773.png)

*Failing readiness removes a pod from rotation. It never restarts the container.*

You can see this yourself. During a rollout, Avni ran this against the Service. The output is from an OpenShift 4.16 cluster; your pod names will differ.

```bash
oc get endpointslice -n exams -l kubernetes.io/service-name=quiz-service \
  -o jsonpath='{range .items[*].endpoints[*]}{.targetRef.name}{"\t"}{.conditions.ready}{"\n"}{end}'
```

*Lists each pod behind the Service and whether it is ready.*

```plaintext
quiz-service-6b8d7c5f9-2kqzt	true
quiz-service-6b8d7c5f9-p9xrm	true
quiz-service-6b8d7c5f9-w4hln	true
quiz-service-6b8d7c5f9-x7dcb	true
quiz-service-6b8d7c5f9-zr2mf	true
quiz-service-7c9f8d6b4-tn5wh	false
```

The new pod `tn5wh` is listed, but with `ready` false, so it gets no requests. If every pod behind a Route is unready at the same time, the router has nowhere to send traffic and returns its standard 503 page, "Application is not available". Remember that, because it matters in section 6.

---

## 3. The Four Probe Types

| Type | Passes when | Good for | Watch out for |
|---|---|---|---|
| httpGet | HTTP status is 200 to 399 | Web apps and APIs with a /ready endpoint | Redirects to a login page still count as success |
| tcpSocket | A TCP connection opens on the port | Databases, brokers, apps without HTTP | An open port says nothing about warm caches |
| exec | The command exits with code 0 | Workers, file based ready flags | Each run starts a process, so keep it light |
| grpc | The gRPC health service reports SERVING | gRPC services | The app must implement grpc.health.v1 |

For `quiz-service` a TCP check would have been useless: port 8000 opened in 2 seconds, long before the cache was ready. Avni needed an HTTP endpoint that answered honestly.

---

## 4. Timing Fields and Their Defaults

| Field | Default | What it controls |
|---|---|---|
| initialDelaySeconds | 0 | Wait after the container starts before the first check |
| periodSeconds | 10 | How often the kubelet runs the check |
| timeoutSeconds | 1 | How long one check may take before it counts as failed |
| failureThreshold | 3 | Failures in a row before the pod is marked unready |
| successThreshold | 1 | Successes in a row before an unready pod is marked ready again |

Two numbers are worth working out for every service. Time to leave rotation when something breaks is about `failureThreshold × periodSeconds`, so 3 × 5 = 15 seconds with Avni's settings. Time to enter rotation after boot is the moment the app is really ready, rounded up to the next check. A short period means a warmed pod starts earning traffic sooner.

Unlike liveness and startup probes, readiness may use a `successThreshold` above 1. A value of 2 stops a flapping pod from jumping back into rotation after one lucky check.

---

## 5. Writing the Probe

#### The app side

The developers added a `/ready` endpoint that returns 503 until the cache is loaded. This is the relevant part of the app.

```python
from fastapi import FastAPI, Response

app = FastAPI()
state = {"cache_loaded": False}


@app.get("/ready")
def ready(response: Response):
    if not state["cache_loaded"]:
        response.status_code = 503
        return {"status": "warming"}
    return {"status": "ready"}


@app.get("/healthz")
def healthz():
    return {"status": "alive"}
```

*The startup task sets cache_loaded to True after all 12,000 questions are in memory.*

#### The Deployment side

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: quiz-service
  namespace: exams
spec:
  replicas: 6
  minReadySeconds: 10
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
  selector:
    matchLabels:
      app: quiz-service
  template:
    metadata:
      labels:
        app: quiz-service
    spec:
      containers:
        - name: quiz-service
          image: image-registry.openshift-image-registry.svc:5000/exams/quiz-service:3.2.0
          ports:
            - name: http
              containerPort: 8000
          readinessProbe:
            httpGet:
              path: /ready
              port: http
            periodSeconds: 5
            timeoutSeconds: 2
            failureThreshold: 3
            successThreshold: 1
```

*No initialDelaySeconds is needed: the endpoint itself says when the pod is ready.*

For a quick change without editing YAML, `oc set probe` does the same job, and it triggers a new rollout.

```bash
oc set probe deployment/quiz-service -n exams --readiness \
  --get-url=http://:8000/ready --period-seconds=5 \
  --timeout-seconds=2 --failure-threshold=3
```

```plaintext
deployment.apps/quiz-service probes updated
```

```bash
oc set probe deployment/redis-cache --readiness --open-tcp=6379 --period-seconds=10
oc set probe deployment/report-worker --readiness --period-seconds=10 -- cat /tmp/ready
oc set probe deployment/quiz-service --readiness --remove
```

*A TCP probe, an exec probe (the command goes after --), and removing a probe.*

---

## 6. What to Check Inside the Ready Endpoint

This is where most real outages come from. The question to ask is: if this check fails, does taking this one pod out of rotation help?

| Check inside /ready | Good idea? | Why |
|---|---|---|
| Cache or model loaded in this pod | Yes | Only this pod is affected and it recovers by itself |
| Thread pool or queue in this pod is full | Yes, with care | Shifts load to other pods for a few seconds |
| Shared database reachable | Usually no | When it blips, every pod goes unready together and the Route returns 503 to everyone |
| Downstream payment or SMS API reachable | No | An outside outage takes your whole service out |
| A slow full health report with many checks | No | Timeouts at 1 second make healthy pods flap |

Avni had seen this go wrong at a previous job. A team added a database ping to readiness, the database failed over for 20 seconds, and all 8 pods dropped out together. Users got the router's 503 page instead of a friendly error from the app, and the incident took longer to understand because the pods themselves looked fine. Keep readiness about the pod's own ability to serve, and let the app return proper errors when a shared dependency is down.

---

## 7. Readiness and Rollouts: Avni's Fix

Readiness is also what makes a rolling update safe. A new pod only counts as available after it passes readiness and then stays ready for `minReadySeconds`. Only then does the rollout remove an old pod and start the next new one.

![Rollout gated by readiness, in two rows. First row from left to right: a new pod starts at 0/1 with no traffic. The cache warms and the /ready endpoint returns 503. The probe passes, highlighted in yellow, and the pod turns 1/1. Second row: traffic arrives and the pod counts as available, highlighted in yellow. Then a black node shows the old pod removed and the rollout moves on.](../images/openshift-readiness-probes/1796026499655-922701753.png)

*With a readiness probe, an old pod is removed only after its replacement is truly ready.*

This is what Avni saw on the first rollout after the change, from `oc get pods -w` and `oc describe pod`:

```bash
oc get pods -n exams -l app=quiz-service -w
```

```plaintext
NAME                           READY   STATUS    RESTARTS   AGE
quiz-service-7c9f8d6b4-tn5wh   0/1     Running   0          6s
quiz-service-7c9f8d6b4-tn5wh   0/1     Running   0          21s
quiz-service-7c9f8d6b4-tn5wh   1/1     Running   0          27s
```

```plaintext
    Readiness:  http-get http://:http/ready delay=0s timeout=2s period=5s #success=1 #failure=3
  Warning  Unhealthy  14s (x5 over 34s)  kubelet  Readiness probe failed: HTTP probe failed with statuscode: 503
```

The Unhealthy warnings during boot are expected. They are the probe doing its job, saying "not yet" five times while the cache loads.

1. **Add the endpoint:** developers ship `/ready` returning 503 until the cache is loaded.
2. **Add the probe:** httpGet on `/ready`, every 5 seconds, timeout 2, failureThreshold 3.
3. **Protect capacity:** set `maxUnavailable: 0` and `maxSurge: 1` so 6 ready pods always serve.
4. **Add a buffer:** `minReadySeconds: 10` so a pod that fails right after warming does not count.
5. **Test at peak:** roll out during a 7 PM test and watch the router's 5xx graph stay flat.

> 💡 **What changed**
> 
> The app still took 25 seconds to warm up. The only change was that it could now say so, and OpenShift listened. The next nine deploys during test hours produced zero failed submissions, and the deploy freeze idea was dropped.

---

## 8. Common Myths

**✅ Pros**

- Reality: a failing readiness probe only removes the pod from rotation; restarts come from liveness.
- Reality: readiness runs for the whole life of the container, not just at startup.
- Reality: an open port often comes long before the app can really serve requests.
- Reality: readiness checks on shared dependencies can take every pod out at once.

**❌ Cons**

- Myth: OpenShift restarts a pod when its readiness probe fails.
- Myth: once a pod is ready, the readiness probe stops.
- Myth: a TCP probe on the app port is just as good as an HTTP ready endpoint.
- Myth: the more dependencies /ready checks, the safer the service.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No readiness probe on a web service | Traffic hits pods before they can serve | Add an httpGet probe on a real ready endpoint |
| Same endpoint for readiness and liveness | A busy pod gets restarted instead of rested | Use /ready for readiness and a cheap /healthz for liveness |
| Checking the shared database in /ready | One database blip makes the Route return 503 | Check only what this pod controls |
| Leaving timeoutSeconds at 1 for a slow endpoint | Healthy pods flap in and out | Make the endpoint fast and set a realistic timeout |
| Using a long initialDelaySeconds instead | Fast starts wait for nothing, slow starts still fail | Let the endpoint report readiness and keep the delay at 0 |

---

## 10. Interview Questions on This Topic

Every OpenShift and Kubernetes interview asks about probes. Readiness is where they check if you understand traffic, not just YAML.

| Question | What a strong answer includes |
|---|---|
| What happens when a readiness probe fails? | Pod marked unready in EndpointSlices, no traffic, no restart |
| Readiness vs liveness? | Readiness gates traffic; liveness restarts a stuck container |
| Should /ready check the database? | Usually no; shared dependency failures make all pods unready at once |
| Users get 503 Application is not available during deploys. Why? | No ready endpoints behind the Route; missing or wrong readiness, maxUnavailable too high |
| How does readiness affect a rolling update? | New pods must be ready and stay ready minReadySeconds before old ones go |

#### A weak answer and a strong one

> A readiness probe checks if the pod is ready. If it fails, Kubernetes restarts the pod.

> A readiness probe decides whether a pod receives traffic. If it fails failureThreshold times, the pod is marked not ready in the EndpointSlice and the Service and router stop sending it requests, but nothing restarts. It also gates rolling updates. On a quiz service that warmed a cache for 25 seconds, adding a /ready endpoint that returned 503 until the cache loaded took us from about 1,400 failed requests per deploy to zero.

The weak answer mixes up readiness and liveness, which interviewers treat as a red flag. The strong answer explains the mechanism and backs it with numbers.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift, or OpenShift Local. You will make a pod go unready without restarting it.

- **Step 1:** create an app: `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24 --replicas=2` and `oc expose deployment web --port=8080`.
- **Step 2:** add a probe: `oc set probe deployment/web --readiness --period-seconds=5 -- cat /tmp/ready`. Watch `oc get pods -w`: the new pods stay at 0/1.
- **Step 3:** mark one pod ready: `oc exec POD_NAME -- touch /tmp/ready`. Within about 5 seconds it turns 1/1.
- **Step 4:** check the EndpointSlice with the jsonpath command from section 2, then run `oc exec POD_NAME -- rm /tmp/ready` and watch the pod go 0/1 while RESTARTS stays 0.
- **Step 5:** clean up with `oc delete deployment,service web`.

---

## 12. Key Takeaways

- A readiness probe decides whether a pod gets traffic, for the whole life of the container.
- Failing readiness removes the pod from EndpointSlices and the router; it never restarts anything.
- httpGet on an honest /ready endpoint beats a TCP check for apps that need warm up time.
- Keep /ready about the pod itself; shared dependency checks can take every pod out together.
- Rolling updates wait for readiness, so a good probe makes deploys safe at peak hours.
- Next up is **Liveness probes**, which covers the probe that does restart containers, and how to use it without causing restart storms.
