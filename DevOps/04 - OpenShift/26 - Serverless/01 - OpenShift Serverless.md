# OpenShift Serverless

*OpenShift › Serverless*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-openshift-serverless

Charvi was a platform engineer at a mutual fund investment app in Chennai. The company ran 18 small services on OpenShift: SIP payment webhooks, NAV update jobs, statement generators and email triggers. Each one had a fixed Deployment with 2 to 4 replicas, running 24 hours a day. Together they kept four worker nodes busy, about ₹1.6 lakh a month, even though most of them did nothing between midnight and 8 AM.

The 5th of every month was the opposite problem. That is when lakhs of SIP instalments are debited, and the SIP webhook service received around 40 times its normal traffic between 9 and 11 AM. Its 4 fixed replicas could not keep up, requests queued, and confirmation emails reached investors up to 6 minutes late. Support got 900 tickets in one morning asking whether money had been taken twice.

Charvi needed services that grow quickly when traffic arrives and shrink, even to nothing, when it stops. On OpenShift that product is called OpenShift Serverless, and this lesson shows what it is, how to install it and when it is the right tool.

![Map of this topic. A black header node reads OpenShift Serverless and points to six parts. What it is, Red Hat's Knative. Your first service, one Knative Service. What is inside, Serving and Eventing. When to use it, and when not to. Installing it, an Operator plus two custom resources. Interview questions, what they really ask.](../images/openshift-openshift-serverless/1796032194291-808187821.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OpenShift Serverless Actually Is

> 💡 **In one line**
> 
> OpenShift Serverless is Red Hat's supported build of the open source Knative project, installed by an Operator, that lets you run containers which scale up with requests or events and scale down to zero when idle, on your own OpenShift cluster.

Serverless does not mean there are no servers. It means you stop managing replica counts for each app. You hand OpenShift a container image and a few limits, and the platform decides how many pods should run right now, including none.

This is different from public cloud functions like AWS Lambda. Your code still runs as a normal container on your own cluster, in your own data centre or cloud account. You keep the same images, registries, network policies and monitoring. OpenShift Serverless is included with an OpenShift subscription, so there is no extra licence to buy for it.

---

## 2. What Is Inside the Product

OpenShift Serverless is a bundle. You can switch on only the parts you need.

| Part | What it does | Upstream project |
|---|---|---|
| Serving | Runs request driven containers, routes traffic, scales on demand including to zero | Knative Serving |
| Eventing | Delivers events from sources through brokers and triggers to services | Knative Eventing |
| Functions | Builds and deploys code as a Knative service with kn func | Knative Functions |
| kn CLI | Command line for services, revisions, sources and functions | Knative client |
| Developer console | Create and watch serverless services from the OpenShift web console | OpenShift console |
| Serverless Logic | Workflows that orchestrate services, installed by its own Operator | SonataFlow |

![What the Operator installs. A Subscription for serverless-operator on the stable channel installs the OpenShift Serverless Operator in the openshift-serverless namespace, shown in black. The Operator manages the KnativeServing custom resource in the knative-serving namespace and the KnativeEventing custom resource in the knative-eventing namespace, both in yellow. KnativeServing leads to the Kourier ingress plus OpenShift Routes, and to Serverless Functions, which kn func deploys onto Serving.](../images/openshift-openshift-serverless/1796032194977-519833230.png)

*One Operator, two custom resources, and everything else follows from them.*

You will study Knative, Serving and Eventing in depth in the next few topics. Here the focus is the product: getting it installed, verified and used properly.

---

## 3. Installing the Operator

You can click through OperatorHub in the console, but a YAML install is repeatable and fits GitOps. These three objects create the namespace, an OperatorGroup and a Subscription. A cluster admin applies them.

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: openshift-serverless
---
apiVersion: operators.coreos.com/v1
kind: OperatorGroup
metadata:
  name: serverless-operators
  namespace: openshift-serverless
spec: {}
---
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: serverless-operator
  namespace: openshift-serverless
spec:
  channel: stable
  name: serverless-operator
  source: redhat-operators
  sourceNamespace: openshift-marketplace
  installPlanApproval: Manual
```

*serverless-subscription.yaml. Manual approval means upgrades wait for a human.*

- **OperatorGroup with an empty spec:** lets the Operator watch all namespaces, which Serverless needs.
- **channel: stable:** follows the latest supported release.
- **installPlanApproval: Manual:** stops surprise upgrades in production. Use Automatic in a lab.

```bash
oc apply -f serverless-subscription.yaml
oc get installplan -n openshift-serverless
oc patch installplan install-7kx2p -n openshift-serverless --type merge -p '{"spec":{"approved":true}}'
oc get csv -n openshift-serverless
```

*Approve the pending InstallPlan, then check the ClusterServiceVersion. Use the InstallPlan name your cluster shows.*

```plaintext
NAME                          DISPLAY                        VERSION   REPLACES   PHASE
serverless-operator.v1.37.0   Red Hat OpenShift Serverless   1.37.0               Succeeded
```

This output is from a lab cluster; your version will differ. `Succeeded` means the Operator is running, but nothing serverless exists yet. That comes next.

---

## 4. Turning On Serving and Eventing

The Operator waits for you to ask for each component by creating a custom resource in a fixed namespace.

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: knative-serving
---
apiVersion: operator.knative.dev/v1beta1
kind: KnativeServing
metadata:
  name: knative-serving
  namespace: knative-serving
spec:
  high-availability:
    replicas: 2
---
apiVersion: v1
kind: Namespace
metadata:
  name: knative-eventing
---
apiVersion: operator.knative.dev/v1beta1
kind: KnativeEventing
metadata:
  name: knative-eventing
  namespace: knative-eventing
```

*Enables Serving with two replicas of each control plane component, and Eventing with defaults.*

```bash
oc get knativeserving.operator.knative.dev/knative-serving -n knative-serving --template='{{range .status.conditions}}{{printf "%s=%s\n" .type .status}}{{end}}'
```

*Prints each status condition on its own line.*

```plaintext
DependenciesInstalled=True
DeploymentsAvailable=True
InstallSucceeded=True
Ready=True
VersionMigrationEligible=True
```

```bash
oc get pods -n knative-serving-ingress
```

```plaintext
NAME                                      READY   STATUS    RESTARTS   AGE
3scale-kourier-gateway-6688b49568-987qz   1/1     Running   0          75s
3scale-kourier-gateway-6688b49568-b5tnp   1/1     Running   0          75s
net-kourier-controller-7d4b6c5d95-62mkf   1/1     Running   0          76s
net-kourier-controller-7d4b6c5d95-qmgm2   1/1     Running   0          76s
```

Kourier is the default ingress layer for Serving on OpenShift. You never talk to it directly; it sits behind normal OpenShift Routes that the Operator creates for each public service. The `knative-serving` namespace holds the activator, autoscaler, controller and webhook pods.

---

## 5. Your First Serverless Service

A Knative Service replaces the Deployment, Service, Route and autoscaler you would otherwise write. Here is Charvi's SIP webhook as YAML, ready to live in Git.

```yaml
apiVersion: serving.knative.dev/v1
kind: Service
metadata:
  name: sip-webhook
  namespace: payments
spec:
  template:
    metadata:
      annotations:
        autoscaling.knative.dev/min-scale: "0"
        autoscaling.knative.dev/max-scale: "30"
        autoscaling.knative.dev/target: "20"
    spec:
      containers:
        - image: quay.io/example-org/sip-webhook:4.2.0
          ports:
            - containerPort: 8080
          env:
            - name: QUEUE_URL
              value: amqp://broker.payments.svc:5672
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
            limits:
              memory: 512Mi
```

*min-scale 0 allows scale to zero, max-scale caps cost, and target aims for about 20 requests in flight per pod.*

```bash
oc apply -f sip-webhook.yaml
kn service list -n payments
```

```plaintext
NAME          URL                                                LATEST              AGE   CONDITIONS   READY   REASON
sip-webhook   http://sip-webhook-payments.apps.ocp.example.in    sip-webhook-00001   41s   3 OK / 3     True
```

Notice what you did not write: no Route, no HorizontalPodAutoscaler, no replica count. Every change to the template creates a new immutable **revision**, here `sip-webhook-00001`, which makes rollbacks and traffic splits easy. When the service has had no traffic for roughly a minute, its pods go away:

```bash
oc get pods -n payments -l serving.knative.dev/service=sip-webhook
```

```plaintext
No resources found in payments namespace.
```

> **Note**
> 
> Each running pod shows READY 2/2. The second container is queue-proxy, which Knative adds to count requests. Account for its small CPU and memory when sizing.

---

## 6. When to Use It and When Not To

![Decision flow. First question in yellow: is the app stateless HTTP or event driven, with one port and no local data? If no, use a normal Deployment, StatefulSet or job instead. If yes, the second question in yellow: can it wait for a cold start of a few seconds on the first call? If no, keep one pod warm with min-scale 1, never zero. If yes, scale to zero and pay only while it works, shown in black.](../images/openshift-openshift-serverless/1796032195787-541555494.png)

*Two questions decide most cases.*

|  | Plain Deployment | OpenShift Serverless | Cloud functions like AWS Lambda |
|---|---|---|---|
| Runs where | Your OpenShift cluster | Your OpenShift cluster | The cloud provider's platform |
| Unit you ship | Container image | Container image | Function code or image |
| Scale to zero | No | Yes | Yes |
| Scales on | CPU or memory with an HPA | Requests in flight or events | Requests or events |
| Good for | Databases, steady APIs, long workers | Bursty APIs, webhooks, event handlers | Small glue code in that cloud |
| Lock in | Low | Low, Knative is open source | Higher, provider specific |

---

## 7. Charvi's Services, Done Properly

Charvi did not move all 18 services at once. The rollout took a month.

1. **Install the Operator** with manual InstallPlan approval, then create KnativeServing and KnativeEventing through the team's GitOps repo.
2. **Sort the services** using the two questions: 13 were stateless and bursty, 5 kept local state or long running jobs and stayed as Deployments.
3. **Convert the SIP webhook first** with min-scale 1 during market hours, because a payment callback should never wait for a cold start.
4. **Let the rest scale to zero:** statement generators and email triggers kept min-scale 0.
5. **Cap the bill** with max-scale on every service and resource requests on every container.
6. **Load test the 5th:** replay the 40 times spike in staging and watch pods grow from 1 to 26 in under a minute.

> 💡 **What changed**
> 
> The code did not change. The same images ran on the same cluster. What changed was who decides the replica count. On the next 5th of the month the SIP webhook grew to 24 pods by 9:10 AM, confirmations went out within seconds, and at night 11 services sat at zero pods. Two of the four worker nodes were removed, saving about ₹80,000 a month.

---

## 8. Common Myths

**✅ Pros**

- Reality: OpenShift Serverless runs on your own OpenShift cluster, on premises or in any cloud.
- Reality: you keep shipping container images; any language that serves HTTP works.
- Reality: min-scale 1 keeps a warm pod for latency sensitive services.
- Reality: it is included with an OpenShift subscription and managed by an Operator.

**❌ Cons**

- Myth: serverless means you must move to a public cloud functions service.
- Myth: you must rewrite apps as small functions to use it.
- Myth: every request suffers a cold start.
- Myth: it is a separate paid product you install by hand.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Scale to zero on payment callbacks | First request after idle waits seconds and may time out | Use min-scale 1 for latency sensitive paths |
| No max-scale | A traffic spike or bug creates hundreds of pods | Set max-scale on every service |
| Moving stateful apps | Local files vanish when pods scale to zero | Keep state in a database or object storage |
| Automatic Operator upgrades in prod | Knative changes arrive without testing | Use Manual InstallPlan approval and test in staging |
| Ignoring queue-proxy | Pods are bigger than sized and nodes fill up | Include the sidecar in capacity planning |

---

## 10. Interview Questions on This Topic

OpenShift and platform roles ask about serverless to see whether you understand trade offs, not just the word.

| Question | What a strong answer includes |
|---|---|
| What is OpenShift Serverless? | Red Hat supported Knative, installed by an Operator, runs containers on your cluster |
| How do you install it? | Subscription to serverless-operator, then KnativeServing and KnativeEventing CRs |
| How does it differ from AWS Lambda? | Runs on your cluster, ships containers, low lock in, same tooling |
| What is a cold start and how do you avoid it? | First request after zero waits for a pod; use min-scale 1 |
| Which apps should not be serverless? | Stateful apps, long running jobs, apps that need many ports |

#### A weak answer and a strong one

> OpenShift Serverless is like Lambda for OpenShift. It scales apps automatically.

> It is Red Hat's supported Knative. An Operator installs it, and you enable Serving and Eventing with two custom resources. A Knative Service replaces the Deployment, Route and HPA, scales on requests in flight, and can go to zero. Unlike Lambda it runs plain containers on our own cluster. We used min-scale 1 for a payment webhook to avoid cold starts and let 11 batch style services scale to zero, which freed two worker nodes.

The strong answer explains the install, the mechanism, a key trade off and a real outcome with numbers.

---

## 11. Try This Today

You can try serverless on OpenShift or Kubernetes for free in about 30 minutes.

- **On OpenShift:** use the free Developer Sandbox for Red Hat OpenShift. If serverless options appear under +Add in the Developer view, Serverless is already installed for you.
- **On a laptop:** install the `kn` CLI and its quickstart plugin, then run `kn quickstart kind` to get Knative on a local kind cluster.
- **Deploy:** run `kn service create hello --image ghcr.io/knative/helloworld-go:latest --env TARGET=Charvi` and open the URL it prints.
- **Watch scale to zero:** run `oc get pods -w` or `kubectl get pods -w` and wait about a minute after your last request.
- **Add a floor:** run `kn service update hello --scale-min 1` and confirm one pod stays up.

---

## 12. Key Takeaways

- OpenShift Serverless is Red Hat's supported Knative, installed and upgraded by an Operator.
- Install the Operator with a Subscription, then enable Serving and Eventing with their custom resources.
- A Knative Service replaces the Deployment, Route and autoscaler, and every change creates a revision.
- Use scale to zero for bursty or idle services and min-scale 1 where cold starts hurt.
- Keep stateful apps and long running jobs on normal Deployments, StatefulSets or jobs.
- Next up is **Knative**, which explains the open source project underneath, its building blocks and how scale to zero really works.
