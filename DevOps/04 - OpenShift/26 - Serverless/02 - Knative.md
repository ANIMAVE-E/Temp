# Knative

*OpenShift › Serverless*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-knative

Aarav was a platform engineer at an edtech company in Pune that ran everything on a self managed OpenShift cluster on AWS. Over three years the product teams had shipped 46 small services: PDF certificate generators, webhook receivers for the payment gateway, a service that resized profile photos, a nightly report mailer. Each one was a normal Deployment with two replicas, a Service and a Route, and each one sat there all day whether anyone called it or not.

When finance asked why the cluster bill had reached ₹3.4 lakh a month, Aarav pulled the numbers. 31 of those 46 services handled fewer than 200 requests a day. Together they held 62 pods, about 31 GB of requested memory and four worker nodes that were mostly waiting. The photo resizer got 90% of its traffic between 7 PM and 10 PM, when students uploaded assignments, and almost nothing the rest of the day. Aarav wanted these apps to run only when there was work to do, without rewriting them for AWS Lambda. The answer was already sitting in the OperatorHub: Knative.

![Map of this topic. In the centre is Knative. Around it are six parts: what Knative is, serverless on Kubernetes. Three building blocks, Serving, Eventing and Functions. Knative on OpenShift, the Serverless Operator. First Knative Service, kn service create. Scale to zero, Aarav's idle services. And interview questions, what they really ask.](../images/openshift-knative/1796031585338-361230994.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Knative Actually Is

> 💡 **In one line**
> 
> Knative is an open source project that adds serverless features to Kubernetes, such as request driven autoscaling including scale to zero, automatic routing with versioned revisions, and an event delivery system, so you deploy a container and the platform handles the rest.

Google started Knative in 2018 with help from IBM, Red Hat, VMware and others. It is now a Cloud Native Computing Foundation project. Knative is not a separate platform you run beside Kubernetes. It is a set of controllers and custom resources that you install *into* a cluster. You keep using the same nodes, the same container images, the same RBAC and the same monitoring.

On OpenShift, Red Hat ships Knative as **OpenShift Serverless**, which you met in the previous topic. OpenShift Serverless is the supported, tested build of upstream Knative plus an Operator that installs and upgrades it. When an OpenShift engineer says "Knative" and "Serverless" in the same breath, they usually mean the same thing running in the cluster.

> Serverless does not mean there are no servers. It means you stop thinking about how many copies of your app should be running right now.

---

## 2. Why Knative Exists

To expose one stateless HTTP app on plain OpenShift, you write several objects and you still do not get scale to zero.

| Need | Plain OpenShift objects | With Knative |
|---|---|---|
| Run the container | Deployment | One Knative Service (ksvc) |
| Stable internal address | Service | Created for you |
| External URL | Route | Created for you |
| Autoscaling | HorizontalPodAutoscaler on CPU | Built in, based on requests in flight |
| Scale to zero when idle | Not possible with a normal HPA | On by default |
| Keep old versions for rollback | ReplicaSet history only | Immutable revisions you can route traffic to |
| Split traffic 90/10 | Needs a service mesh or two Routes | One traffic block in the ksvc |

A normal HorizontalPodAutoscaler cannot go below one replica, because it needs a running pod to measure. Knative solves that by measuring requests at the edge, so it can count traffic even when no pod exists. That single idea is what made Aarav's 31 quiet services interesting.

---

## 3. The Three Building Blocks

Knative is split into separate components. You can install one without the others.

![Knative building blocks on OpenShift from top to bottom. At the top, in black, the OpenShift Serverless Operator, which installs and upgrades Knative. It points to Knative Serving, which runs, routes and autoscales apps, and to Knative Eventing, which provides brokers, triggers and sources, both in yellow. Knative Functions, in white, builds the image with kn func and deploys it as a Knative Service. Eventing delivers CloudEvents to Serving. Serving runs pods on OpenShift that contain your container plus the queue-proxy sidecar.](../images/openshift-knative/1796031586774-823260210.png)

*Serving runs your apps, Eventing feeds them events, Functions is a developer shortcut on top of Serving.*

- **Knative Serving:** runs stateless containers that answer HTTP or gRPC. It gives you the Service, Configuration, Revision and Route resources, request based autoscaling and scale to zero.
- **Knative Eventing:** moves events between producers and consumers using the CloudEvents format. Brokers, Triggers, Sources and Channels live here, so a service can react to a Kafka message or a cron schedule instead of an HTTP call.
- **Knative Functions:** a developer workflow behind `kn func`. You write a function in Go, Node.js, Python, Quarkus or another supported runtime, and the tool builds a container image and deploys it as a Knative Service.
- **kn CLI:** the command line client for all of the above. On OpenShift you can download it from the web console under the help menu, *Command Line Tools*.

> **Note**
> 
> An old Knative Build component existed in the early days. It was retired in 2019 and its ideas became Tekton, which is what OpenShift Pipelines is built on.

---

## 4. Knative on OpenShift

After the OpenShift Serverless Operator is installed from OperatorHub, Knative itself is switched on by creating custom resources. Each component lives in its own namespace.

```yaml
apiVersion: operator.knative.dev/v1beta1
kind: KnativeServing
metadata:
  name: knative-serving
  namespace: knative-serving
spec:
  high-availability:
    replicas: 2
```

*Creating this resource in the `knative-serving` namespace tells the Operator to install Serving with two replicas of each control plane component.*

```bash
oc apply -f knative-serving.yaml
oc get knativeserving.operator.knative.dev/knative-serving -n knative-serving
oc get pods -n knative-serving
```

*Apply the resource, check that it reports Ready, then look at the Serving control plane pods.*

On an OpenShift 4.x cluster with OpenShift Serverless installed the output looks like this; pod names, ages and versions will differ on your cluster.

```plaintext
NAME              VERSION   READY   REASON
knative-serving   1.17.0    True

NAME                                     READY   STATUS    RESTARTS   AGE
activator-67ddf8c5c5-6xqzr               2/2     Running   0          3m
activator-67ddf8c5c5-wnk8d               2/2     Running   0          3m
autoscaler-5d87bc6dbf-6nqc4              2/2     Running   0          3m
autoscaler-5d87bc6dbf-v2w7j              2/2     Running   0          3m
autoscaler-hpa-7fc9b7d6c6-hl6z5          2/2     Running   0          3m
controller-6b8d9c7f5d-2rzkd              2/2     Running   0          3m
webhook-5c7d8f9b8d-mtk4x                 2/2     Running   0          3m
```

- **activator:** buffers requests for revisions that have no pods yet, and reports traffic to the autoscaler.
- **autoscaler:** decides how many pods each revision needs, from zero upwards.
- **autoscaler-hpa:** used only when you choose CPU based scaling instead of request based scaling.
- **controller:** turns your Knative Service into Deployments, Services and Routes.
- **webhook:** validates Knative resources and fills in defaults when you create them.

Traffic from outside enters through an ingress layer. OpenShift Serverless uses Kourier by default, running in the `knative-serving-ingress` namespace, and it creates a normal OpenShift Route for every public Knative Service so the default router can reach it. Eventing is switched on the same way with a `KnativeEventing` resource in the `knative-eventing` namespace.

---

## 5. Your First Knative Service

Aarav started with the photo resizer's test copy, using the public Knative sample image. One command creates everything.

```bash
oc new-project photo-lab
kn service create hello \
  --image ghcr.io/knative/helloworld-go:latest \
  --port 8080 \
  --env TARGET=Pune
```

*`--port` is the port the container listens on. `--env` sets an environment variable in the revision.*

```plaintext
Creating service 'hello' in namespace 'photo-lab':

  0.047s The Route is still working to reflect the latest desired specification.
  0.112s Configuration "hello" is waiting for a Revision to become ready.
  6.381s ...
  6.522s Ingress has not yet been reconciled.
  6.735s Waiting for load balancer to be ready
  6.911s Ready to serve.

Service 'hello' created to latest revision 'hello-00001' is available at URL:
http://hello-photo-lab.apps.ocp.example.com
```

The same thing as YAML, which is what you would keep in Git for GitOps:

```yaml
apiVersion: serving.knative.dev/v1
kind: Service
metadata:
  name: hello
  namespace: photo-lab
spec:
  template:
    spec:
      containers:
        - image: ghcr.io/knative/helloworld-go:latest
          ports:
            - containerPort: 8080
          env:
            - name: TARGET
              value: Pune
```

*Note the API group `serving.knative.dev/v1`. This is not the core Kubernetes Service, even though the kind is also called Service.*

#### Watching scale to zero happen

```bash
curl http://hello-photo-lab.apps.ocp.example.com
oc get pods -n photo-lab -w
```

```plaintext
Hello Pune!

NAME                                      READY   STATUS        RESTARTS   AGE
hello-00001-deployment-6d9f7b8c5d-k2x7p   2/2     Running       0          41s
hello-00001-deployment-6d9f7b8c5d-k2x7p   2/2     Terminating   0          94s
hello-00001-deployment-6d9f7b8c5d-k2x7p   0/2     Terminating   0          2m
```

Each pod shows **2/2** because Knative injects a sidecar called `queue-proxy` next to your container. It counts requests in flight and enforces concurrency limits. About a minute after the last request, with default settings, the autoscaler scales the revision to zero and the pod goes away. The next request wakes it up again.

![Flow of a request to a service that is scaled to zero, in two rows. First row: a request arrives while no pods are running. The ingress gateway, Kourier behind the OpenShift Route, receives it. The activator, in yellow, holds the request. Second row: the autoscaler, in yellow, scales the revision from 0 to 1. A new pod becomes ready with queue-proxy plus the app. The response is sent, in black, after a short cold start.](../images/openshift-knative/1796031587853-723934080.png)

*A cold request waits in the activator while the autoscaler brings up the first pod.*

---

## 6. Knative Compared With Other Ways to Run Code

|  | Plain Deployment | Knative on OpenShift | AWS Lambda |
|---|---|---|---|
| Unit you ship | Container image | Container image | Function code or image |
| Scale to zero | No | Yes, by default | Yes |
| Runs where | Any Kubernetes cluster | Any cluster with Knative | AWS only |
| Request time limit | None | Configurable, 300 seconds by default | 15 minutes maximum |
| Autoscaling signal | CPU or memory via HPA | Concurrency or requests per second | Managed by AWS |
| Cold start | None while replicas stay up | Seconds, depends on image and app | Usually under a second to a few seconds |
| Best for | Always busy services | Spiky HTTP and event driven apps | Small AWS native event handlers |

Knative keeps you on containers, so a Spring Boot or Node.js app that already runs on OpenShift can move with no code change, as long as it is stateless and listens on one port.

---

## 7. Aarav's Cluster, Fixed Properly

Aarav did not convert everything at once. The rollout took three weeks.

1. **Pick candidates:** stateless HTTP services with fewer than 1,000 requests a day and startup under 5 seconds. 24 of the 31 quiet services qualified.
2. **Turn on Serving:** create the `KnativeServing` resource and confirm the pods in `knative-serving` are Running.
3. **Convert one service:** replace Deployment, Service and Route with a single Knative Service in Git and let Argo CD sync it.
4. **Protect latency where it matters:** the payment webhook receiver kept a minimum of one pod with the `autoscaling.knative.dev/min-scale` annotation, so the gateway never hit a cold start.
5. **Measure:** after two weeks, the converted services averaged 3 running pods across all of them during the day and 0 at night.
6. **Shrink the cluster:** two worker nodes were drained and removed, cutting about ₹62,000 from the monthly bill.

> 💡 **What changed**
> 
> The apps did not change at all. The same images that ran as always on Deployments now run as Knative Services. What changed was who decides the replica count: a person guessing once a year, or an autoscaler that watches real requests every few seconds.

---

## 8. Common Myths

**✅ Pros**

- Reality: Knative runs ordinary container images, so most stateless web apps move without code changes.
- Reality: scale to zero is a choice per service; min-scale keeps pods warm for latency sensitive apps.
- Reality: Knative runs inside your cluster and works on any conformant Kubernetes, not only one cloud.
- Reality: Serving and Eventing are separate, so you can use one without the other.

**❌ Cons**

- Myth: you have to rewrite your app as small functions to use Knative.
- Myth: every Knative app suffers a cold start on every request.
- Myth: Knative is a hosted cloud service like Lambda.
- Myth: you must adopt events and brokers before you can use Knative at all.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Moving stateful apps to Knative | Pods vanish at zero and local data or sessions are lost | Keep databases and session stores outside; use Knative for stateless work |
| Using a slow starting image | A 40 second JVM start makes every cold request time out | Trim startup, use a native build, or set min-scale to 1 |
| Confusing ksvc with Service | oc get svc shows Kubernetes Services, not your app | Use oc get ksvc or kn service list |
| Expecting background work after the response | CPU work after the reply may be cut when the pod scales down | Finish work inside the request or hand it to a queue |
| Listening on the wrong port | Revision never becomes ready and stays in a failed state | Set --port or containerPort to the port the app really uses |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Knative? | Serverless layer on Kubernetes; Serving, Eventing, Functions; CNCF project; OpenShift Serverless is the Red Hat build |
| How can Knative scale to zero when an HPA cannot? | Activator buffers requests and reports traffic, so scaling does not need a running pod |
| What is queue-proxy? | Sidecar in every Knative pod that counts requests in flight and enforces concurrency |
| When would you not use Knative? | Stateful apps, long running jobs, apps with slow startup and strict latency |
| How is Knative installed on OpenShift? | OpenShift Serverless Operator, then KnativeServing and KnativeEventing resources |

#### A weak answer and a strong one

> Knative is serverless for Kubernetes. It scales pods automatically.

> Knative adds serverless features to Kubernetes through custom resources. Serving gives one Service object that creates revisions, routes and request based autoscaling down to zero, using the activator and a queue-proxy sidecar. Eventing delivers CloudEvents through brokers and triggers. On OpenShift we install it with the Serverless Operator. I moved 24 quiet services to it and removed two worker nodes, while keeping min-scale 1 on the payment webhook.

The strong answer names the moving parts, explains *how* scale to zero works, and admits a trade off with a real fix. Interviewers often follow up on exactly that trade off.

---

## 11. Try This Today

You can run Knative on your laptop for free in about 15 minutes.

- **Install the tools:** Docker or Podman, `kind`, `kubectl`, the `kn` CLI and the `kn quickstart` plugin.
- **Create a cluster:** run `kn quickstart kind`. It creates a kind cluster with Knative Serving, Eventing and the Kourier ingress already set up.
- **Deploy:** run `kn service create hello --image ghcr.io/knative/helloworld-go:latest --port 8080 --env TARGET=World` and open the URL it prints.
- **Watch it:** run `kubectl get pods -w`, stop sending requests and time how long it takes to reach zero. Then send one request and time the cold start.

---

## 12. Key Takeaways

- Knative adds serverless features to Kubernetes through controllers and custom resources installed in your own cluster.
- Serving runs and autoscales stateless apps, Eventing delivers CloudEvents, and Functions is a developer shortcut on top of Serving.
- OpenShift Serverless is Red Hat's supported Knative, installed by an Operator and switched on with KnativeServing and KnativeEventing resources.
- Scale to zero works because the activator holds requests while the autoscaler starts the first pod.
- Use min-scale for latency sensitive services and keep stateful work out of Knative.
- Next up is **Knative Serving**, which opens up Services, Configurations, Revisions and Routes and shows how the autoscaler decides how many pods to run.
