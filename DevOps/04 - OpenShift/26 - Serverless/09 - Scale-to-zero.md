# Scale-to-zero

*OpenShift › Serverless*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-scale-to-zero

Samar ran the platform team at an edtech company in Hyderabad. The OpenShift cluster on AWS hosted 38 internal services: report generators, admin panels, a certificate maker, webhook receivers. Each one ran 2 replicas around the clock, so 76 pods sat on six worker nodes. Most of those services were used for a few minutes a day, and the cluster cost about ₹3.6 lakh a month.

Finance asked for a 30% cut. A teammate wrote a CronJob that scaled every Deployment to 0 at 10 PM and back to 2 at 8 AM. It worked for exactly two nights. On the third night a payment partner sent 14 refund webhooks at 2:15 AM to a receiver that had no pods. The router returned 503, the partner gave up after three tries, and the support team spent the morning matching refunds by hand.

Samar needed services that sleep when nobody is using them but wake up by themselves when a request arrives, even at 2 AM. That is exactly what scale-to-zero in OpenShift Serverless does.

![Map of this topic. A black header node reads Scale-to-zero and points to six parts. Zero pods when idle, pay only for real use. The settings, grace, retention and min-scale. Waking up, the activator buffers. Cold starts, measure and shrink them. Going to sleep, about 60 to 90 seconds. Interview questions, what they really ask.](../images/openshift-scale-to-zero/1796031736080-508406114.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Scale-to-zero Means

> 💡 **In one line**
> 
> Scale-to-zero means a Knative revision with no traffic is reduced to zero pods, and the first new request is held by the activator until a fresh pod is ready, so the caller gets a normal response, only a little slower.

In OpenShift Serverless this is on by default. A Knative Service with no `min-scale` annotation will drop to zero pods after about a minute of silence. The URL and the Route stay in place, DNS keeps working, and the service looks alive to every caller. Only the pods are gone.

The difference from Samar's CronJob is the wake up path. Scaling a Deployment to 0 removes the endpoint, so requests fail. Knative swaps in a component called the **activator** that accepts requests while no pods exist.

---

## 2. When Scale-to-zero Pays Off

Scale-to-zero is a trade: you save capacity and accept a cold start on the first request. It suits some workloads very well and others not at all.

| Workload | Good fit? | Why |
|---|---|---|
| Internal admin tools and report builders | Yes | Used in short bursts, a 2 to 4 second first load is fine |
| Webhook receivers | Yes, if the sender waits | Most senders wait several seconds and retry on failure |
| Preview environments per pull request | Yes | Dozens exist, few are open at once |
| Customer facing checkout or login | Usually no | Users notice cold starts; keep min-scale 1 or more |
| Apps that take 60 seconds to boot | No | Every cold start becomes a timeout |
| Background workers pulling from a queue | Not by itself | No HTTP request arrives to wake them |

The rupee maths is straightforward. A pod that is idle 20 hours a day still reserves its CPU and memory requests on a node. Remove it for those 20 hours and the cluster needs fewer nodes.

---

## 3. Waking Up: the Request Path

![Two rows. Top row: a request arrives while zero pods are running, the activator holds the request, highlighted in yellow, and the autoscaler scales to 1. An arrow goes down to the bottom row. Bottom row: the pod starts and reports ready, the activator forwards the request, highlighted in yellow, and the response is sent, then traffic goes direct, shown in black.](../images/openshift-scale-to-zero/1796031737261-657545546.png)

*The activator is the reason a sleeping service never returns 503.*

Each revision has a **ServerlessService** (short name `sks`) that decides where traffic goes. In **Proxy** mode the endpoints point at the activator pods in the `knative-serving` namespace. In **Serve** mode they point straight at the revision's pods.

1. A request reaches the router, then the Knative ingress, then the activator because the SKS is in Proxy mode.
2. The activator buffers the request and reports the waiting traffic to the autoscaler.
3. The autoscaler sets the desired scale to 1 or more, and the Deployment creates a pod.
4. The queue-proxy sidecar probes the app and reports ready.
5. The activator sends the buffered request to the pod and returns the response.
6. Once there is enough spare capacity, the SKS switches to Serve mode and the activator steps out of the path.

You can see the state directly. On an OpenShift 4.20 cluster with OpenShift Serverless, a sleeping revision looks like this; names will differ.

```bash
oc get kpa -n internal-tools
oc get sks report-builder-00004 -n internal-tools -o jsonpath='{.spec.mode}{"\n"}'
```

```plaintext
NAME                   DESIREDSCALE   ACTUALSCALE   READY   REASON
report-builder-00004   0              0             False   NoTraffic
Proxy
```

---

## 4. Going to Sleep

![Timeline from top to bottom. The last request is served and the pod is still running. The stable window passes, 60 seconds with no traffic. The desired scale becomes 0 and the activator is put back in the path, highlighted in yellow. Retention and grace, the last pod is kept briefly. Finally the pod is terminated and the revision is at zero pods, shown in black.](../images/openshift-scale-to-zero/1796031738405-733304330.png)

*With default settings a quiet revision reaches zero pods roughly 60 to 90 seconds after its last request.*

- **Stable window:** 60 seconds by default. The autoscaler needs a full window with no requests before it decides on zero.
- **Activator in path:** before removing the last pod, Knative switches the SKS to Proxy mode so new requests have somewhere to land.
- **scale-to-zero-grace-period:** 30 seconds by default. The longest Knative waits for the activator to be in place before removing the last pod.
- **scale-to-zero-pod-retention-period:** 0 seconds by default. A minimum time to keep the last pod after the decision, useful when traffic comes back in waves.

> **Note**
> 
> Old revisions that no Route sends traffic to also drop to zero. After a rollout you do not need to clean up old revisions just to free their pods.

---

## 5. The Settings

Cluster wide switches live in the `KnativeServing` resource. These are the defaults written out, with one change: `allow-zero-initial-scale` is turned on so revisions may start with no pods.

```yaml
apiVersion: operator.knative.dev/v1beta1
kind: KnativeServing
metadata:
  name: knative-serving
  namespace: knative-serving
spec:
  config:
    autoscaler:
      enable-scale-to-zero: "true"
      scale-to-zero-grace-period: "30s"
      scale-to-zero-pod-retention-period: "0s"
      allow-zero-initial-scale: "true"
```

*Setting enable-scale-to-zero to false keeps at least one pod for every revision in the cluster.*

Per service settings go on the revision template. Samar used two patterns.

```yaml
apiVersion: serving.knative.dev/v1
kind: Service
metadata:
  name: refund-webhook
  namespace: internal-tools
spec:
  template:
    metadata:
      annotations:
        autoscaling.knative.dev/min-scale: "0"
        autoscaling.knative.dev/initial-scale: "0"
        autoscaling.knative.dev/scale-to-zero-pod-retention-period: "5m"
        autoscaling.knative.dev/max-scale: "5"
    spec:
      containers:
        - image: image-registry.openshift-image-registry.svc:5000/internal-tools/refund-webhook:2.3.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
          resources:
            requests:
              cpu: 100m
              memory: 128Mi
```

*Sleeps when idle, starts a new revision with zero pods, and keeps the last pod for 5 minutes because refunds arrive in small bursts.*

| Annotation | Value | Effect |
|---|---|---|
| min-scale | "0" | Allows scale to zero (the default) |
| min-scale | "1" | Always keeps one warm pod, no cold starts |
| initial-scale | "0" | New revision is not started until traffic arrives (needs allow-zero-initial-scale) |
| scale-to-zero-pod-retention-period | "5m" | Last pod lives at least 5 minutes after the zero decision |

---

## 6. Cold Starts: Measure and Shrink Them

A cold start is everything between the activator receiving the request and the pod answering: scheduling, image pull if the node does not have it, container start, app boot and the readiness check. Measure it instead of guessing.

```bash
URL=https://refund-webhook-internal-tools.apps.prod.example.com/healthz
curl -s -o /dev/null -w "status %{http_code} total %{time_total}s\n" "$URL"
curl -s -o /dev/null -w "status %{http_code} total %{time_total}s\n" "$URL"
```

*Run this after the service has been idle for two minutes. The first call is cold, the second is warm.*

```plaintext
status 200 total 3.412s
status 200 total 0.084s
```

In another terminal, `oc get pods -n internal-tools -w` shows the pod appear and later disappear. The 2/2 is the app container plus the queue-proxy.

```plaintext
NAME                                               READY   STATUS              RESTARTS   AGE
refund-webhook-00002-deployment-7c9f6d5b8-xk2pq    0/2     Pending             0          0s
refund-webhook-00002-deployment-7c9f6d5b8-xk2pq    0/2     ContainerCreating   0          0s
refund-webhook-00002-deployment-7c9f6d5b8-xk2pq    1/2     Running             0          2s
refund-webhook-00002-deployment-7c9f6d5b8-xk2pq    2/2     Running             0          3s
refund-webhook-00002-deployment-7c9f6d5b8-xk2pq    2/2     Terminating         0          6m4s
```

The pod lived about six minutes: one stable window, then the 5 minute retention period. Ways to make the cold part shorter:

- **Small images:** a 90 MB image pulls far faster than a 900 MB one. Use UBI minimal or distroless bases.
- **Fast runtimes:** Go, Node.js and Quarkus native builds often start in well under a second; a large Spring Boot app may need 10 seconds or more.
- **Lazy work:** open database pools and warm caches after the readiness check passes, not before.
- **Retention period:** if traffic comes every few minutes, a short retention period avoids repeated cold starts.

---

## 7. Samar's Rollout, Replayed Properly

1. **Sort the services:** 34 tools and receivers could sleep; checkout and the login proxy could not.
2. **Convert to Knative Services:** same images, same ports, with `max-scale` on each.
3. **Keep two warm:** `min-scale: "1"` on the two latency sensitive services.
4. **Tune the webhook:** retention of 5 minutes, and a check that the partner waits 10 seconds per attempt.
5. **Measure cold starts:** the slowest service took 7 seconds, so its image was slimmed from 1.1 GB to 240 MB.
6. **Delete the CronJob:** nothing needs to scale services by the clock any more.

A month later the cluster averaged 9 running pods for those services during office hours and 2 at night. Two worker nodes were removed, saving about ₹1.1 lakh a month. At 3 AM the next refund webhook woke its receiver in 3.4 seconds and returned 200 on the first try.

> 💡 **What changed**
> 
> The CronJob guessed when traffic would come. Knative reacts to traffic when it actually comes. The activator turns "no pods" from an outage into a short delay.

---

## 8. Common Myths

**✅ Pros**

- Reality: the Route and URL stay; the activator accepts requests while there are no pods.
- Reality: cold starts are often 2 to 4 seconds for a small, well built image.
- Reality: it is on by default and you opt out per service with min-scale.
- Reality: queue consumers need event driven wake ups, not just HTTP scale-to-zero.

**❌ Cons**

- Myth: a service at zero pods is down and returns errors.
- Myth: cold starts always take 30 seconds or more.
- Myth: you must turn scale-to-zero on for each service.
- Myth: any workload can scale to zero, including queue workers.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Scaling Deployments to 0 with a CronJob | Requests hit no endpoints and fail with 503 | Use a Knative Service and let the activator buffer |
| Scale-to-zero on customer facing paths | First user after a quiet spell waits seconds | Set min-scale to 1 for those services |
| Huge images with slow app boot | Cold starts exceed caller timeouts | Slim the image and move slow setup after readiness |
| Setting initial-scale 0 without the cluster flag | The revision still starts with a pod | Enable allow-zero-initial-scale in KnativeServing |
| Using the HPA class and expecting zero | One pod always stays | Keep the default KPA class |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does a service at zero pods answer a request? | SKS in Proxy mode, activator buffers, autoscaler scales up, request forwarded |
| How long until a revision scales to zero? | One 60 second stable window plus grace and retention, so roughly 60 to 90 seconds by default |
| How do you stop a service scaling to zero? | min-scale 1 on the revision, or enable-scale-to-zero false cluster wide |
| What makes up a cold start? | Scheduling, image pull, container start, app boot, readiness |
| When would you avoid scale-to-zero? | Customer facing low latency paths and apps with very slow startup |

#### A weak answer and a strong one

> Scale-to-zero means Knative deletes pods when there is no traffic to save money.

> After a 60 second stable window with no requests, the KPA sets the revision to zero and switches its ServerlessService to Proxy mode, so the activator receives traffic. The next request is buffered, the autoscaler starts a pod, and the activator forwards the request once the queue-proxy reports ready. I used it for 34 internal services and kept min-scale 1 on two latency sensitive ones, which removed two worker nodes.

The strong answer explains the wake up path and shows judgment about where not to use it.

---

## 11. Try This Today

Free options: the Developer Sandbox for Red Hat OpenShift if Serverless is enabled there, or `kn quickstart kind` on your laptop.

- **Deploy:** `kn service create sleepy --image ghcr.io/knative/helloworld-go:latest`.
- **Watch:** run `oc get pods -w` (or `kubectl get pods -w`) and wait about 90 seconds for the pod to terminate.
- **Wake it:** call the URL with the `curl -w` command above twice and compare cold and warm times.
- **Change it:** `kn service update sleepy --scale-min 1`, wait two minutes, and confirm the pod stays.

---

## 12. Key Takeaways

- Scale-to-zero is on by default for Knative Services using the KPA.
- The activator buffers requests while a revision has zero pods, so callers get a slow response instead of an error.
- A quiet revision reaches zero roughly 60 to 90 seconds after its last request with default settings.
- min-scale, initial-scale and the retention period control the trade between cost and cold starts.
- Measure cold starts, slim images, and keep latency sensitive services warm.
- Next up is **Events**, which introduces CloudEvents and how Knative Eventing moves them between services.
