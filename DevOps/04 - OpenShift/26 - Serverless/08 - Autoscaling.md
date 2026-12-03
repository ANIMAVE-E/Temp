# Autoscaling

*OpenShift › Serverless*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-autoscaling

Harsh was the only platform engineer at a concert ticketing startup in Pune. The checkout service ran on OpenShift as a normal Deployment with a HorizontalPodAutoscaler: 3 pods minimum, scale out when CPU crosses 70%. On a quiet day it handled about 40 requests per second and nobody thought about it.

Then a popular band announced a Mumbai show and tickets opened at 12:00 noon. Traffic jumped from 40 to 900 requests per second in under a minute. The checkout code spent most of its time waiting on the payment gateway, so CPU sat at 35% while requests piled up inside each pod. The HPA saw nothing worth reacting to. Latency climbed past 8 seconds, the router started timing out, and 2,300 checkouts failed in the first ten minutes. Harsh watched the CPU graph stay calm while the support inbox exploded.

The lesson Harsh took away was simple: CPU was the wrong signal. The thing that actually hurt was the number of requests waiting at the same time. OpenShift Serverless scales on exactly that, and this topic shows how.

![Map of this topic. A black header node reads Autoscaling and points to six parts. Request driven scaling, pods follow traffic. Stable and panic mode, 60 second and 6 second views. The moving parts, queue-proxy, autoscaler and activator. Bounds and classes, min, max, KPA or HPA. Targets and metrics, concurrency or rps. Interview questions, what they really ask.](../images/openshift-autoscaling/1796031580676-300177499.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Autoscaling Means in OpenShift Serverless

> 💡 **In one line**
> 
> Autoscaling in OpenShift Serverless is Knative Serving watching how many requests each revision is handling right now and changing the number of pods within seconds, so capacity follows real traffic instead of CPU graphs.

OpenShift Serverless is Red Hat's build of Knative. When you deploy a Knative Service, every revision gets its own Deployment, and Knative owns its replica count. You never write a separate HPA object. The default engine is the **Knative Pod Autoscaler** (KPA), which scales on request concurrency or requests per second and can go all the way down to zero pods.

Plain Kubernetes HPA asks "how busy is the CPU?". KPA asks "how many requests are in flight per pod?". For web services that wait on databases, payment gateways or other APIs, the second question is the one that matches user pain.

---

## 2. The Moving Parts

Four components work together. You configure them through annotations, but it helps to know who does what when something looks wrong.

![Two rows. Top row: a request arrives from the Route, passes through the queue-proxy sidecar which counts in flight requests, highlighted in yellow, and reaches the app container which does the real work. An arrow labelled metrics goes from the queue-proxy down to the bottom row. Bottom row: the autoscaler computes desired pods, highlighted in yellow, then the PodAutoscaler stores the desired scale, then the Deployment has its replica count updated, shown in black.](../images/openshift-autoscaling/1796031581357-892986977.png)

*The queue-proxy measures, the autoscaler decides, and the Deployment changes size.*

- **queue-proxy:** a sidecar Knative injects into every pod. Every request passes through it, so it knows exactly how many are in flight and reports that number.
- **Autoscaler:** runs in the `knative-serving` namespace, collects those numbers and recalculates the desired pod count every 2 seconds by default.
- **PodAutoscaler:** a custom resource (short name `kpa`) per revision that holds the desired and actual scale. It is the first place to look when scaling seems stuck.
- **Activator:** a shared component that buffers requests when a revision has no pods or too little spare room, and reports that waiting traffic to the autoscaler so it can scale up fast.

---

## 3. Concurrency, RPS and Targets

KPA supports two metrics, chosen with the `autoscaling.knative.dev/metric` annotation.

| Setting | Where it lives | Default | What it means |
|---|---|---|---|
| metric: concurrency | Revision annotation | Yes, for KPA | Scale on requests in flight at the same moment |
| metric: rps | Revision annotation | No | Scale on requests per second per pod |
| target | Revision annotation | 100 (cluster default) | Soft goal per pod for the chosen metric |
| target-utilization-percentage | Revision annotation | 70 | Scale out before pods hit the full target |
| containerConcurrency | Revision spec field | 0 (no limit) | Hard cap; extra requests wait in the queue-proxy |

The **target** is a soft goal. The autoscaler tries to keep each pod near it but will let a pod go above it for a moment. **containerConcurrency** is a hard limit enforced by the queue-proxy: request number 51 on a pod with a limit of 50 waits, no matter what.

The maths is easy to check by hand. Harsh's checkout calls take about 0.2 seconds, so 900 requests per second means about 180 requests in flight. With a target of 20 and utilization of 70%, each pod is planned for 14 concurrent requests. 180 divided by 14 is 12.9, so the autoscaler asks for 13 pods.

---

## 4. Configuring a Service

Autoscaling settings go on the revision template, so every change creates a new revision with the new behaviour. This is the checkout service Harsh ended up with.

```yaml
apiVersion: serving.knative.dev/v1
kind: Service
metadata:
  name: checkout
  namespace: tickets
spec:
  template:
    metadata:
      annotations:
        autoscaling.knative.dev/class: kpa.autoscaling.knative.dev
        autoscaling.knative.dev/metric: concurrency
        autoscaling.knative.dev/target: "20"
        autoscaling.knative.dev/target-utilization-percentage: "70"
        autoscaling.knative.dev/min-scale: "2"
        autoscaling.knative.dev/max-scale: "40"
        autoscaling.knative.dev/window: "60s"
    spec:
      containerConcurrency: 50
      containers:
        - image: image-registry.openshift-image-registry.svc:5000/tickets/checkout:1.8.2
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
            limits:
              memory: 512Mi
```

*Annotation values are strings, so numbers must be quoted. The annotations sit under spec.template.metadata, not the Service's own metadata.*

The same settings with the `kn` CLI, handy for quick experiments:

```bash
kn service update checkout -n tickets \
  --scale-target 20 \
  --scale-utilization 70 \
  --scale-min 2 \
  --scale-max 40 \
  --concurrency-limit 50
```

Cluster wide defaults live in the `KnativeServing` custom resource. Edit it with `oc edit knativeserving knative-serving -n knative-serving`. The operator writes these into the `config-autoscaler` ConfigMap, so never edit that ConfigMap by hand; the operator will overwrite it.

```yaml
apiVersion: operator.knative.dev/v1beta1
kind: KnativeServing
metadata:
  name: knative-serving
  namespace: knative-serving
spec:
  config:
    autoscaler:
      container-concurrency-target-default: "100"
      container-concurrency-target-percentage: "70"
      stable-window: "60s"
      panic-window-percentage: "10.0"
      panic-threshold-percentage: "200.0"
      max-scale-up-rate: "1000.0"
      max-scale-down-rate: "2.0"
```

*These are the upstream defaults written out. Change only what you need, and remember every service in the cluster inherits them.*

---

## 5. Stable Mode and Panic Mode

A 60 second average is great for avoiding flapping but far too slow for a ticket sale. Knative solves this with two windows looked at together.

![Decision flow from top to bottom. Every 2 seconds the autoscaler reads metrics. A yellow panic check asks whether the 6 second view needs double the pods. If yes, panic mode scales on the 6 second view, then a black box says no scale down until a calm stable window. If no, stable mode scales on the 60 second view, then a black box says the desired pods are written to the PodAutoscaler.](../images/openshift-autoscaling/1796031582120-9095867.png)

*Panic mode reacts in seconds, stable mode keeps things calm.*

- **Stable window:** 60 seconds by default. Normal scaling decisions use the average over this window.
- **Panic window:** 10% of the stable window, so 6 seconds. The autoscaler always computes this shorter view too.
- **Panic threshold:** 200% by default. If the 6 second view says the revision needs at least double its ready pods, it enters panic mode and scales on the short window.
- **While panicking:** it only scales up, never down, and leaves panic mode only after a full stable window without panic.

Two rate limits keep things sane: `max-scale-up-rate` of 1000 means one step can multiply pods by up to 1000, and `max-scale-down-rate` of 2 means one step can at most halve them.

---

## 6. Bounds and Autoscaler Classes

Bounds stop the autoscaler from doing something technically correct but expensive or slow.

- **min-scale:** the lowest pod count. Set it to 1 or more for latency sensitive services; leave it at 0 to allow scale to zero.
- **max-scale:** the ceiling. Protects your database and your cloud bill from a runaway spike or a bot.
- **initial-scale:** how many pods a new revision starts with before it is marked ready. Default 1.
- **scale-down-delay:** for example `"15m"`, keeps pods around for a while after traffic drops, useful for spiky traffic.

You can also switch a revision to the Kubernetes HPA by changing the class annotation. Pick the class per service, not per cluster.

|  | KPA (default) | HPA class |
|---|---|---|
| Annotation value | kpa.autoscaling.knative.dev | hpa.autoscaling.knative.dev |
| Metrics | concurrency, rps | cpu, memory |
| Scale to zero | Yes | No, at least one pod |
| Reaction to bursts | Seconds, with panic mode | Slower, HPA sync and stabilisation |
| Good fit | HTTP services waiting on I/O | CPU heavy work like image resizing |

```yaml
    metadata:
      annotations:
        autoscaling.knative.dev/class: hpa.autoscaling.knative.dev
        autoscaling.knative.dev/metric: cpu
        autoscaling.knative.dev/target: "70"
        autoscaling.knative.dev/min-scale: "1"
```

*With the HPA class, target means CPU percentage of the request, and Knative creates the HPA object for you.*

---

## 7. Harsh's Ticket Sale, Replayed Properly

Before the next big sale, Harsh rebuilt the checkout path and tested it with a load generator. The steps:

1. **Measure first:** average checkout latency was 0.2 seconds, mostly waiting on the gateway.
2. **Pick the metric:** concurrency, because the pain was waiting requests, not CPU.
3. **Set target 20, utilization 70:** about 14 requests per pod before scaling out.
4. **Set containerConcurrency 50:** a hard stop so one pod never drowns.
5. **Bound it:** min-scale 2 so the sale never starts cold, max-scale 40 so the database connection pool survives.
6. **Load test:** 180 concurrent clients for 60 seconds, then watch the PodAutoscaler.

```bash
hey -z 60s -c 180 https://checkout-tickets.apps.prod.example.com/api/checkout/test
oc get kpa -n tickets
oc get revisions -n tickets
```

*The test endpoint calls the payment gateway sandbox, so it behaves like a real checkout. hey is a small open source HTTP load generator.*

This is what Harsh saw on an OpenShift 4.20 cluster with OpenShift Serverless; your numbers will differ.

```plaintext
Summary:
  Total:	60.0217 secs
  Slowest:	1.2934 secs
  Fastest:	0.0581 secs
  Average:	0.2005 secs
  Requests/sec:	897.6412

Status code distribution:
  [200]	53878 responses

NAME             DESIREDSCALE   ACTUALSCALE   READY   REASON
checkout-00003   13             13            True

NAME             CONFIG NAME   GENERATION   READY   REASON   ACTUAL REPLICAS   DESIRED REPLICAS
checkout-00003   checkout      3            True             13                13
```

All 53,878 requests returned 200. The pod count went from 2 to 13 within about 10 seconds, thanks to panic mode, and drifted back to 2 roughly two minutes after the test ended. At the real sale a week later, checkout peaked at 31 pods and zero requests failed.

> 💡 **What changed**
> 
> Same code, same cluster, same pods. Harsh changed only the signal the platform scaled on. Once the autoscaler watched waiting requests instead of CPU, capacity arrived while users were still on the page.

---

## 8. Common Myths

**✅ Pros**

- Reality: Knative Services are autoscaled by default; you tune it, you do not install it.
- Reality: target is a soft goal; containerConcurrency is the hard limit.
- Reality: panic mode lets KPA react to a spike in a few seconds.
- Reality: for I/O bound services, in flight requests track user pain far better than CPU.

**❌ Cons**

- Myth: you must create an HPA for every Knative Service.
- Myth: setting target to 20 means a pod can never take request number 21.
- Myth: a 60 second window means scaling always takes a minute.
- Myth: CPU is the best scaling signal for every web service.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting annotations on the Service metadata | Nothing changes, the revision never sees them | Put them under spec.template.metadata.annotations |
| Leaving max-scale unset | A spike opens hundreds of pods and exhausts database connections | Set max-scale based on what downstream systems can take |
| Setting containerConcurrency to 1 for a normal web app | Pod count explodes and cold starts multiply | Use 1 only for truly single request workloads |
| Editing config-autoscaler directly | The operator silently reverts the change | Change spec.config.autoscaler in the KnativeServing resource |
| Using the HPA class and expecting scale to zero | One pod always stays running | Use KPA when you need scale to zero |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does Knative decide how many pods to run? | queue-proxy metrics, autoscaler every 2 seconds, desired pods from in flight requests divided by target times utilization |
| Target versus containerConcurrency? | Soft goal for scaling versus hard limit enforced by the queue-proxy |
| What is panic mode? | 6 second window, triggers at double the needed pods, scales up only, exits after a calm stable window |
| KPA or HPA, when? | KPA for request driven and scale to zero, HPA class for CPU heavy work |
| Where do you set cluster defaults? | spec.config.autoscaler in the KnativeServing resource, not the ConfigMap |

#### A weak answer and a strong one

> Knative autoscales pods automatically based on load, similar to HPA.

> Knative's KPA scales on requests in flight per pod, measured by the queue-proxy sidecar. With a target of 20 and 70% utilization, 180 concurrent requests means 13 pods. It averages over 60 seconds normally but switches to a 6 second panic window when traffic needs double the pods. I moved a checkout service off a CPU based HPA this way because it was waiting on a payment gateway and CPU never moved.

The strong answer explains the signal, shows the maths and connects it to a real decision.

---

## 11. Try This Today

You can do this free on the Developer Sandbox for Red Hat OpenShift if Serverless is enabled there, or on your laptop with `kn quickstart kind`, which builds a local kind cluster with Knative installed. Install the `hey` load generator too.

- **Deploy:** `kn service create hello --image ghcr.io/knative/helloworld-go:latest --scale-target 5 --scale-max 10`.
- **Watch:** in a second terminal run `oc get kpa -w`.
- **Load:** run `hey -z 30s -c 40 <your URL>` and see the desired scale jump towards 8 or more.
- **Change:** update with `--concurrency-limit 2`, repeat the test, and compare pod counts and latency.

---

## 12. Key Takeaways

- Knative Serving autoscales every revision by default, using the KPA and in flight requests.
- The queue-proxy measures, the autoscaler decides every 2 seconds, and the PodAutoscaler records the result.
- target is a soft goal, utilization makes it scale early, and containerConcurrency is a hard cap.
- Panic mode uses a 6 second window to react to spikes and never scales down while active.
- Bound every service with max-scale, and use min-scale when cold starts are not acceptable.
- Next up is **Scale-to-zero**, which shows how a revision drops to zero pods when idle and how the activator wakes it on the next request.
