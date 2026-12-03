# Knative Serving

*OpenShift › Serverless*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-knative-serving

Saanvi was the SRE on the checkout team at a food delivery startup in Hyderabad. The coupon validation service was small, but every order passed through it. For most of the day it handled about 20 requests a second. Between 12:30 PM and 2 PM, when offices ordered lunch, it jumped to 900 requests a second within a few minutes.

The service ran as a normal Deployment with a HorizontalPodAutoscaler on CPU. One Monday the HPA took almost three minutes to react, because CPU averages climbed slowly while requests queued up. During those three minutes about 1,800 checkouts failed with 503 errors. Two weeks later a new coupon version went to 100% of users in one shot and broke flat discount codes for 40 minutes. Saanvi's team had already installed OpenShift Serverless. Now Saanvi needed to understand Knative Serving properly: how it scales, and how it ships new versions without betting everything at once.

![Map of this topic. In the centre is Knative Serving. Around it are six parts: four resources, Service, Configuration, Revision and Route. The data path, activator and queue-proxy. Writing a ksvc, annotations that matter. The autoscaler, stable and panic modes. Safe rollouts, tags and traffic splits. And interview questions, what they really ask.](../images/openshift-knative-serving/1796031813805-759002391.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Knative Serving Is

> 💡 **In one line**
> 
> Knative Serving is the part of Knative that runs stateless request driven containers, keeps every version as an immutable revision, routes traffic between revisions by percentage, and scales each revision by the number of requests it is handling, all the way down to zero.

You write one object, a Knative Service. Serving turns it into the Kubernetes Deployments, Services, OpenShift Routes and ingress configuration needed to reach it. On OpenShift, Serving is installed by the OpenShift Serverless Operator when you create a `KnativeServing` resource in the `knative-serving` namespace.

Serving is built for HTTP/1.1, HTTP/2, gRPC and WebSocket workloads. A pod gets traffic only through requests, so the platform always knows how busy each revision is. That is what lets it scale on real demand instead of CPU.

---

## 2. The Four Resources

Every Knative Service owns three child resources. You rarely edit them directly, but you will read them every time something goes wrong.

| Resource | Short name | What it holds | Changes when |
|---|---|---|---|
| Service | ksvc | Your full desired state: template plus traffic rules | You edit it |
| Configuration | config | The latest pod template | The template inside the ksvc changes |
| Revision | rev | A frozen snapshot of code and config | Never; a new one is created instead |
| Route | route | Which revisions get what share of traffic, and the URL | The traffic block changes |

![Knative Serving resources from top to bottom. At the top, in black, the Knative Service, the one object you write. Below it is the Configuration, which holds the latest template of the app. The Configuration creates two revisions: coupon-00001, a frozen snapshot of version 2.3 in white, and coupon-00002, a frozen snapshot of version 2.4 in yellow. At the bottom is the Route, which holds the traffic rules and URL and is also owned by the Service. It is linked to coupon-00001 with a 90% share and to coupon-00002 with a 10% share under the tag candidate.](../images/openshift-knative-serving/1796031815025-699742152.png)

*The Configuration creates revisions; the Route decides which ones get traffic.*

Any change to the template, even one environment variable, creates a new revision named like `coupon-00002`. Changing only the traffic block does not. Each revision gets its own Deployment, so rolling back is just pointing traffic at an older revision that still exists.

```bash
oc get ksvc,configuration,revision,route -n checkout
```

*Lists all four resource types for the namespace in one call.*

On an OpenShift cluster with OpenShift Serverless the output looks like this; names, URLs and replica counts will differ.

```plaintext
NAME                                 URL                                           LATESTCREATED   LATESTREADY    READY   REASON
service.serving.knative.dev/coupon   http://coupon-checkout.apps.ocp.example.com   coupon-00001    coupon-00001   True

NAME                                       LATESTCREATED   LATESTREADY    READY   REASON
configuration.serving.knative.dev/coupon   coupon-00001    coupon-00001   True

NAME                                        CONFIG NAME   GENERATION   READY   REASON   ACTUAL REPLICAS   DESIRED REPLICAS
revision.serving.knative.dev/coupon-00001   coupon        1            True             2                 2

NAME                               URL                                           READY   REASON
route.serving.knative.dev/coupon   http://coupon-checkout.apps.ocp.example.com   True
```

---

## 3. The Data Path: Activator and Queue-Proxy

Three pieces decide what happens to each request.

- **Ingress:** on OpenShift Serverless, the Kourier gateway in `knative-serving-ingress`, reached through an OpenShift Route. It applies the traffic percentages from the Route.
- **Activator:** a shared component in `knative-serving`. It buffers requests for revisions with zero pods and absorbs sudden bursts until enough pods exist. When a revision has plenty of spare capacity, the activator steps out of the path and traffic goes straight to the pods.
- **queue-proxy:** a sidecar injected into every revision pod. It counts requests in flight, enforces the hard concurrency limit, reports metrics to the autoscaler and drains requests cleanly when the pod shuts down.

> **Note**
> 
> Because queue-proxy sits in front of your app inside the pod, health checks, timeouts and concurrency limits work the same way for every language. Your app only needs to listen on one port and answer HTTP.

---

## 4. Writing a Knative Service With Real Settings

Here is the coupon service the way Saanvi ended up keeping it in Git.

```yaml
apiVersion: serving.knative.dev/v1
kind: Service
metadata:
  name: coupon
  namespace: checkout
spec:
  template:
    metadata:
      annotations:
        autoscaling.knative.dev/min-scale: "2"
        autoscaling.knative.dev/max-scale: "30"
        autoscaling.knative.dev/target: "20"
    spec:
      containerConcurrency: 50
      timeoutSeconds: 30
      containers:
        - image: quay.io/foodlane/coupon:2.3.1
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
            limits:
              memory: 512Mi
```

*Annotations go on the revision template, not on the ksvc metadata, because autoscaling is set per revision.*

- **min-scale "2":** never go below two pods. Checkout is latency sensitive, so it should never cold start.
- **max-scale "30":** a ceiling that protects the database behind the service and the cluster budget.
- **target "20":** a soft goal of 20 requests in flight per pod. The autoscaler aims for this, it does not enforce it.
- **containerConcurrency: 50:** a hard limit. queue-proxy never lets more than 50 requests reach one pod at a time; extra requests wait. The default 0 means no limit.
- **timeoutSeconds: 30:** the longest a request may take. The default is 300 seconds.
- **readinessProbe:** no port is needed, queue-proxy sends the probe to the container port for you.

---

## 5. How the Autoscaler Decides

The default autoscaler is the Knative Pod Autoscaler (KPA). Every pod's queue-proxy reports how many requests it is handling, and the autoscaler works out the desired pod count from that.

![Autoscaler decision flow from top to bottom. The queue-proxy in each pod reports requests in flight. The autoscaler, in yellow, divides requests in flight by the target. It then asks whether demand doubled in the last 6 seconds. If yes, it enters panic mode, in yellow, and scales up fast but never down. If no, it uses stable mode with a 60 second average. Both paths end at the revision Deployment, in black, whose replica count is updated.](../images/openshift-knative-serving/1796031818394-621102086.png)

*Stable mode smooths normal traffic; panic mode reacts to sudden spikes within seconds.*

Two numbers matter. By default the autoscaler aims to use 70% of the target, which leaves headroom. Saanvi's lunch rush gave 900 requests a second at about 120 ms each, so roughly 108 requests in flight. With a target of 20 at 70%, each pod should carry 14, and 108 divided by 14 is 7.7, so the autoscaler asks for 8 pods.

- **Stable window:** 60 seconds by default. Normal scaling decisions use the average over this window.
- **Panic window:** 10% of the stable window, so 6 seconds. If demand over these 6 seconds needs at least twice the current pods, the autoscaler enters panic mode and scales up immediately.
- **Scale to zero grace period:** 30 seconds by default. Once a revision is idle, this is the upper limit on how long its last pod is kept while the activator moves back into the request path.

Cluster wide defaults live in the `KnativeServing` resource. The Operator owns the `config-autoscaler` ConfigMap, so edits made directly to it are overwritten.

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
      stable-window: "60s"
      scale-to-zero-grace-period: "30s"
      enable-scale-to-zero: "true"
```

*These are the upstream defaults written out. Change them here, never by editing the ConfigMap by hand.*

|  | KPA (default) | HPA class |
|---|---|---|
| Annotation | autoscaling.knative.dev/class: kpa.autoscaling.knative.dev | autoscaling.knative.dev/class: hpa.autoscaling.knative.dev |
| Scales on | Concurrency or requests per second | CPU or memory |
| Scale to zero | Yes | No |
| Reaction to spikes | Panic mode within seconds | Slower, follows resource averages |
| Good for | Request bound web services | CPU heavy work where requests are uneven |

---

## 6. Rolling Out a New Version Safely

By default every new revision gets 100% of traffic as soon as it is ready. That default is what burned Saanvi's team. The fix is to pin traffic first, then shift it in steps.

```bash
kn service update coupon -n checkout --traffic coupon-00001=100
kn service update coupon -n checkout --image quay.io/foodlane/coupon:2.4.0
kn service update coupon -n checkout --tag coupon-00002=candidate
kn service update coupon -n checkout --traffic coupon-00001=90 --traffic coupon-00002=10
kn revision list -s coupon -n checkout
```

*Pin the old revision, deploy the new image at 0%, give it a test URL with a tag, then send it 10% of real traffic.*

```plaintext
NAME           SERVICE   TRAFFIC   TAGS        GENERATION   AGE   CONDITIONS   READY   REASON
coupon-00002   coupon    10%       candidate   2            6m    4 OK / 4     True
coupon-00001   coupon    90%                   1            9d    4 OK / 4     True
```

The tag creates an extra URL, `http://candidate-coupon-checkout.apps.ocp.example.com`, that always reaches only `coupon-00002`. The QA team can test there before any customer sees it. When the metrics look clean, `kn service update coupon --traffic @latest=100` hands everything to the newest revision again. If they do not, one command sends 100% back to `coupon-00001`, which is still running.

---

## 7. Saanvi's Lunch Rush, Handled Properly

1. **Move the service:** replace the Deployment, Service, Route and HPA with one Knative Service in Git.
2. **Set the floor and ceiling:** min-scale 2 for checkout latency, max-scale 30 to protect the database.
3. **Set the target from data:** load tests showed one pod handled 25 requests in flight well, so the target became 20.
4. **Protect each pod:** containerConcurrency 50 stops a single pod from drowning during a burst.
5. **Ship carefully:** every release goes out pinned at 0%, then tagged, then 10%, then 50%, then 100%.
6. **Check the result:** the next Monday lunch rush went from 2 to 9 pods in about 12 seconds, with zero 503 errors.

> 💡 **What changed**
> 
> The old HPA waited for CPU to rise, which happens after requests are already queuing. Knative Serving scales on the requests themselves, so it sees the rush the moment it starts. And because every version is a revision, a bad release became a 10% problem for a few minutes instead of a 100% problem for 40.

---

## 8. Common Myths

**✅ Pros**

- Reality: min-scale keeps pods warm, so a Serving app can have no cold starts at all.
- Reality: old revisions stay until you delete them or garbage collection removes them, so a rollback is one traffic change.
- Reality: the target is a soft goal; containerConcurrency is the hard per pod limit.
- Reality: Serving handles gRPC, HTTP/2 and WebSockets, not only simple REST calls.

**❌ Cons**

- Myth: Knative Serving always scales to zero, so it cannot host checkout traffic.
- Myth: a rollback means rebuilding and redeploying the old image.
- Myth: the target annotation stops a pod from ever getting more requests.
- Myth: Serving only works for tiny JSON APIs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting autoscaling annotations on the ksvc metadata | They are ignored and the defaults apply | Put them under spec.template.metadata.annotations |
| Deploying a new image with @latest at 100% | A bad version reaches every user at once | Pin traffic to a named revision, then split |
| Editing config-autoscaler by hand on OpenShift | The Operator reverts the change | Set values under spec.config in KnativeServing |
| Setting containerConcurrency: 1 for a normal web app | Pod count explodes during small bursts | Use 1 only for apps that truly cannot share a pod |
| Leaving max-scale unset | A traffic spike can overwhelm the database behind it | Always set a max-scale that downstream systems can handle |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Name the Knative Serving resources | Service owns Configuration and Route; Configuration creates immutable Revisions |
| What creates a new revision? | Any change to the template; traffic only changes do not |
| How does the KPA decide pod count? | Requests in flight divided by target at 70% utilisation, 60s stable and 6s panic windows |
| target versus containerConcurrency? | Soft autoscaling goal versus hard per pod limit enforced by queue-proxy |
| How do you canary on Knative? | Pin traffic, deploy at 0%, tag for testing, then shift percentages in the traffic block |

#### A weak answer and a strong one

> Knative Serving autoscales pods based on traffic and you can do canary deployments with it.

> A Knative Service owns a Configuration, which creates an immutable revision on every template change, and a Route that splits traffic between revisions. The KPA scales on requests in flight reported by queue-proxy, with a 60 second stable window and a 6 second panic window. For our checkout service I set min-scale 2, target 20 from load tests and containerConcurrency 50, and we ship each release pinned at 0%, then tagged, then 10%.

The strong answer explains the mechanism behind both features and backs every setting with a reason. That is what separates someone who used Serving from someone who read about it.

---

## 11. Try This Today

Use the free `kn quickstart kind` cluster from the previous topic and spend 30 minutes on these.

- **Create:** `kn service create demo --image ghcr.io/knative/helloworld-go:latest --port 8080 --env TARGET=v1`, then run `kubectl get ksvc,configuration,revision,route`.
- **Make a revision:** `kn service update demo --env TARGET=v2` and watch `kn revision list` show demo-00002.
- **Split traffic:** `kn service update demo --traffic demo-00001=50 --traffic demo-00002=50`, then curl the URL ten times and count v1 and v2.
- **Load test:** install `hey` and run `hey -z 30s -c 50 URL` while `kubectl get pods -w` shows new pods arrive.

---

## 12. Key Takeaways

- A Knative Service owns a Configuration and a Route; the Configuration creates an immutable revision on every template change.
- The activator buffers requests at zero and during bursts; queue-proxy in every pod counts requests and enforces concurrency.
- The KPA scales on requests in flight, with a 60 second stable window and a 6 second panic window for spikes.
- Set autoscaling annotations on the revision template, and set cluster defaults in the KnativeServing resource.
- Pin traffic, tag, then split by percentage to roll out a new revision safely and roll back in one command.
- Next up is **Knative Eventing**, which shows how brokers, triggers and sources deliver CloudEvents to services like these.
