# Custom metrics

*OpenShift › Autoscaling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-custom-metrics-2

Saanvi was the SRE for a logistics software company in Gurugram whose shipment tracking API served about 60 e-commerce sellers. The service was written in Go and spent most of each request waiting on courier partner APIs, so its CPU rarely went above 25%. It ran on OpenShift with three pods and a CPU-based HPA at 70%, and each pod could comfortably handle about 200 requests per second.

At 6 PM on the first evening of a festive sale, traffic tripled to about 1,800 requests per second. The pods were full of open connections waiting on slow courier calls, p99 latency climbed from 400 milliseconds to 9 seconds, and 14% of tracking calls timed out for nearly an hour. CPU never crossed 30%, so the autoscaler never added a single pod. The signal that mattered was requests per second, and the HPA could not see it.

![Map of this topic. A black header node, Custom metrics, points to six parts in a dashed box. Beyond CPU, scale on real load. ScaledObject, trigger and threshold. HPA metric types, Pods, Object and External. Fallback and zero, when metrics fail. The operator, KEDA on OpenShift. Interview questions, what they really ask.](../images/openshift-custom-metrics-2/1796032877882-209424704.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Scaling on Custom Metrics Means

> 💡 **In one line**
> 
> Scaling on custom metrics means the autoscaler sets replicas from a number that describes your real load, such as requests per second, queue depth or consumer lag, instead of from CPU or memory, which only describe how busy the container looks.

CPU and memory work when they rise and fall with traffic. Many services break that rule: IO bound APIs, queue consumers, services that wait on databases or third party APIs. For them, the honest signal comes from the application or from the system feeding it work.

You already met custom metrics as monitoring data: your app exposes them in Prometheus format and the user workload monitoring stack stores them. This topic is about the next step, turning one of those numbers into a replica count.

---

## 2. The HPA Metric Types

The `autoscaling/v2` HPA understands five metric types. They differ in where the number comes from.

| Type | Read from API | Example | Typical use |
|---|---|---|---|
| Resource | metrics.k8s.io | CPU at 60% of request | General web services |
| ContainerResource | metrics.k8s.io | CPU of one named container | Pods with sidecars |
| Pods | custom.metrics.k8s.io | Requests per second per pod | App metrics averaged per pod |
| Object | custom.metrics.k8s.io | Requests on one Ingress object | One number that describes a Kubernetes object |
| External | external.metrics.k8s.io | Queue depth or a PromQL result | Anything outside the pods |

The HPA does not read Prometheus itself. Something must serve your number through one of those APIs. On OpenShift, Red Hat's supported way to scale on your own Prometheus metrics is the **Custom Metrics Autoscaler Operator**, which is based on the open source KEDA project and serves values through `external.metrics.k8s.io`.

---

## 3. Installing the Custom Metrics Autoscaler

A cluster admin installs the operator once, usually from OperatorHub in the web console. The same thing as YAML, kept in a GitOps repository:

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: openshift-keda
---
apiVersion: operators.coreos.com/v1
kind: OperatorGroup
metadata:
  name: openshift-keda
  namespace: openshift-keda
spec: {}
---
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: openshift-custom-metrics-autoscaler-operator
  namespace: openshift-keda
spec:
  channel: stable
  name: openshift-custom-metrics-autoscaler-operator
  source: redhat-operators
  sourceNamespace: openshift-marketplace
---
apiVersion: keda.sh/v1alpha1
kind: KedaController
metadata:
  name: keda
  namespace: openshift-keda
spec:
  watchNamespace: ""
  operator:
    logLevel: info
  metricsServer:
    logLevel: "0"
```

*The operator lives in openshift-keda. The KedaController must be named keda in that namespace, and an empty watchNamespace means it watches all namespaces.*

```bash
oc apply -f custom-metrics-autoscaler.yaml
oc get csv -n openshift-keda
oc get pods -n openshift-keda
```

*Apply, check that the operator's ClusterServiceVersion reaches Succeeded, then list the pods. The pod list is shown below.*

```plaintext
NAME                                                 READY   STATUS    RESTARTS   AGE
custom-metrics-autoscaler-operator-7c9f6d8b5-m2kxl   1/1     Running   0          6m
keda-admission-6b7f8d9c4-q8wzt                       1/1     Running   0          4m
keda-metrics-apiserver-5d8c7b6f9-xv2lp               1/1     Running   0          4m
keda-operator-84f6c9d7b5-r4tnh                       1/1     Running   0          4m
```

Those pod names are from an OpenShift 4.18 lab cluster; the hashes on yours will differ. The `keda-metrics-apiserver` pod is the one that serves the external metrics API, and `keda-operator` watches your ScaledObjects.

---

## 4. Feeding the Metric In

User workload monitoring must already be on, which is `enableUserWorkload: true` in the `cluster-monitoring-config` ConfigMap. Then a ServiceMonitor tells Prometheus to scrape the tracking API:

```yaml
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: tracking-api
  namespace: tracking
spec:
  selector:
    matchLabels:
      app: tracking-api
  endpoints:
    - port: http
      path: /metrics
      interval: 30s
```

*Scrape the Service labelled app: tracking-api on its port named http every 30 seconds.*

KEDA reads the metric from the Thanos Querier, which needs a bearer token. The pattern is a service account with a token Secret, a Role allowing metric reads, and a TriggerAuthentication that hands the token and CA to KEDA:

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: thanos-reader
  namespace: tracking
---
apiVersion: v1
kind: Secret
metadata:
  name: thanos-reader-token
  namespace: tracking
  annotations:
    kubernetes.io/service-account.name: thanos-reader
type: kubernetes.io/service-account-token
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: thanos-metrics-reader
  namespace: tracking
rules:
  - apiGroups: [""]
    resources: ["pods"]
    verbs: ["get"]
  - apiGroups: ["metrics.k8s.io"]
    resources: ["pods", "nodes"]
    verbs: ["get", "list", "watch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: thanos-metrics-reader
  namespace: tracking
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: thanos-metrics-reader
subjects:
  - kind: ServiceAccount
    name: thanos-reader
    namespace: tracking
---
apiVersion: keda.sh/v1alpha1
kind: TriggerAuthentication
metadata:
  name: thanos-auth
  namespace: tracking
spec:
  secretTargetRef:
    - parameter: bearerToken
      name: thanos-reader-token
      key: token
    - parameter: ca
      name: thanos-reader-token
      key: ca.crt
```

*The TriggerAuthentication maps the Secret's token and ca.crt keys to the bearerToken and ca parameters KEDA expects.*

![How a custom metric reaches the autoscaler, in two rows. Top row: tracking-api exposes /metrics. User workload Prometheus scrapes it. Thanos Querier on port 9092 answers queries, in yellow. Bottom row: KEDA runs the query, in yellow. The external metrics API serves the value. The HPA named keda-hpa sets replicas, shown in black.](../images/openshift-custom-metrics-2/1796032878789-118737870.png)

*KEDA does not replace the HPA. It feeds it a number and lets the HPA do the scaling.*

---

## 5. The ScaledObject

Instead of writing an HPA yourself, you write a **ScaledObject**. KEDA reads it and creates and owns an HPA named `keda-hpa-<name>`. Here is the one Saanvi wrote:

```yaml
apiVersion: keda.sh/v1alpha1
kind: ScaledObject
metadata:
  name: tracking-api
  namespace: tracking
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: tracking-api
  minReplicaCount: 3
  maxReplicaCount: 24
  pollingInterval: 15
  fallback:
    failureThreshold: 3
    replicas: 8
  triggers:
    - type: prometheus
      metricType: AverageValue
      metadata:
        serverAddress: https://thanos-querier.openshift-monitoring.svc.cluster.local:9092
        namespace: tracking
        query: sum(rate(http_requests_total{namespace="tracking",job="tracking-api"}[2m]))
        threshold: "200"
        authModes: bearer
      authenticationRef:
        name: thanos-auth
```

*Aim for 200 requests per second per pod, between 3 and 24 pods, and fall back to 8 pods if the metric cannot be read.*

- **query:** the PromQL that returns one number: total requests per second over the last 2 minutes for this service.
- **namespace:** required on port 9092, which only returns metrics from that namespace.
- **threshold and metricType: AverageValue:** the target per pod. KEDA hands the total to the HPA, which divides by the target, so desired replicas is ceil(1,758 / 200) = 9.
- **pollingInterval:** how often KEDA checks the trigger, in seconds.
- **fallback:** after 3 failed reads in a row, hold 8 replicas instead of freezing at whatever count was last set.

> **Note**
> 
> Do not create your own HPA for a Deployment that a ScaledObject already targets. Two HPAs on one Deployment fight, and replicas jump back and forth.

![Saanvi's festive sale with custom metrics, in two rows. Top row: the 6 PM sale starts and traffic triples. The query returns 1,758 requests per second, in yellow. Desired replicas are ceil of 1,758 divided by 200, which is 9, in yellow. Bottom row: the HPA scales up from 3 to 7, then to 9. Each pod handles about 195 requests per second, near the target. p99 latency is back to 400 milliseconds with no timeouts, shown in black.](../images/openshift-custom-metrics-2/1796032879494-248250017.png)

*The replica count now follows the load itself, not a side effect of it.*

---

## 6. Checking It Works

These outputs come from Saanvi's cluster during the next sale; your names and numbers will differ, and the columns vary slightly between operator versions.

```bash
oc get scaledobject tracking-api -n tracking
oc describe hpa keda-hpa-tracking-api -n tracking
```

```plaintext
NAME           SCALETARGETKIND      SCALETARGETNAME   MIN   MAX   TRIGGERS     AUTHENTICATION   READY   ACTIVE   FALLBACK   AGE
tracking-api   apps/v1.Deployment   tracking-api      3     24    prometheus   thanos-auth      True    True     False      2d
```

```plaintext
Name:                                      keda-hpa-tracking-api
Namespace:                                 tracking
Reference:                                 Deployment/tracking-api
Metrics:                                   ( current / target )
  "s0-prometheus" (target average value):  195333m / 200
Min replicas:                              3
Max replicas:                              24
Deployment pods:                           9 current / 9 desired
Conditions:
  Type            Status  Reason              Message
  ----            ------  ------              -------
  AbleToScale     True    ReadyForNewScale    recommended size matches current size
  ScalingActive   True    ValidMetricFound    the HPA was able to successfully calculate a replica count from external metric s0-prometheus(&LabelSelector{MatchLabels:map[string]string{scaledobject.keda.sh/name: tracking-api,},MatchExpressions:[]LabelSelectorRequirement{},})
  ScalingLimited  False   DesiredWithinRange  the desired count is within the acceptable range
```

Three things to read here. `READY True` means KEDA can query the metric. `FALLBACK False` means the metric is healthy. The odd looking `195333m` is a Kubernetes quantity in thousandths, so it means 195.3 requests per second per pod against a target of 200.

If `READY` is False, run `oc describe scaledobject tracking-api` and check the events. The usual causes are a wrong namespace parameter, a token without the Role, or a PromQL query that returns no data.

---

## 7. Fallback, Activation and Scaling to Zero

A custom metric adds a new way to fail: the metric pipeline itself. If Thanos is unreachable, a plain HPA would freeze at its current size. The `fallback` block gives a known safe count instead. It works only with `AverageValue` metrics, which is why Saanvi set `metricType` explicitly.

KEDA can also scale a workload to zero, which a plain HPA cannot. Set `minReplicaCount: 0`, and KEDA itself removes the last pod when the trigger has been inactive for `cooldownPeriod` seconds, 300 by default. An optional `activationThreshold` in the trigger decides when to wake from zero. The HPA only handles the range from 1 upward.

> 💡 **Where zero fits**
> 
> Scale to zero suits queue workers and batch consumers, where a few seconds of cold start cost nothing. It does not suit a user facing API like tracking, where the first request after a quiet spell would wait for a pod to start.

---

## 8. Common Myths

**✅ Pros**

- Reality: KEDA creates and drives a normal HPA; the HPA still does the scaling.
- Reality: any PromQL that returns one number can be a trigger, including your own app metrics.
- Reality: a metric pipeline can fail, so fallback and alerts on it are part of the design.
- Reality: CPU stays useful; you can list CPU and Prometheus triggers in one ScaledObject.

**❌ Cons**

- Myth: KEDA replaces the HPA with its own scaling engine.
- Myth: custom metrics only work for queues like Kafka or RabbitMQ.
- Myth: once a metric scales the app, it will always be there.
- Myth: moving to custom metrics means dropping CPU completely.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Query returns several series | KEDA errors or scales on the wrong value | Wrap the query in sum() so it returns one number |
| Missing namespace parameter | Thanos on port 9092 refuses the query | Set namespace to the app's namespace |
| Manual HPA plus a ScaledObject | Two controllers fight over replicas | Let KEDA own the only HPA |
| Threshold set from a guess | Pods overload before scaling or waste money | Load test one pod and set the threshold below its limit |
| rate() window too short | Replicas jump with every small burst | Use a window of 1 to 2 minutes or more |

---

## 10. Interview Questions on This Topic

Senior DevOps and SRE interviews often move from CPU scaling straight to this question: what if CPU is not the bottleneck?

| Question | What a strong answer includes |
|---|---|
| When is CPU the wrong scaling signal? | IO bound services, queue consumers, apps waiting on other systems |
| Pods vs Object vs External metrics? | Per pod average, one Kubernetes object, something outside the cluster |
| How do you scale on Prometheus data on OpenShift? | Custom Metrics Autoscaler, ScaledObject, Thanos on 9092 with a bearer token |
| What happens if the metric source is down? | HPA freezes; KEDA fallback holds a safe replica count |
| Can you scale to zero? | Yes with KEDA and minReplicaCount 0; suits workers, not latency sensitive APIs |

#### A weak answer and a strong one

> I would use KEDA because it supports custom metrics and can scale better than the HPA.

> Our tracking API was IO bound, so CPU stayed near 25% while latency hit 9 seconds. I installed the Custom Metrics Autoscaler, scraped http_requests_total with a ServiceMonitor, and wrote a ScaledObject with a Prometheus trigger against Thanos on port 9092, threshold 200 requests per second per pod from a load test. KEDA creates the HPA, so desired replicas are ceil of total over 200. I added a fallback of 8 replicas for when the metric is missing. Next sale it went from 3 to 9 pods and p99 stayed at 400 ms.

The strong answer explains why CPU failed, how the number flows, how the threshold was chosen and what happens when the metric breaks.

---

## 11. Try This Today

On OpenShift Local, or any cluster where you have cluster admin rights, you can do this in about 45 minutes. The Developer Sandbox does not let you install operators.

- **Install:** the Custom Metrics Autoscaler from OperatorHub and create the KedaController named keda in openshift-keda.
- **Expose a metric:** deploy a small app with a Prometheus client library that counts requests, and add a ServiceMonitor.
- **Scale on it:** create the service account, Secret, Role, RoleBinding, TriggerAuthentication and a ScaledObject with a threshold of 5 requests per second.
- **Load and watch:** send traffic with a curl loop and watch `oc get hpa -w`. Then break the namespace parameter and see READY turn False and the fallback replica count take over.

---

## 12. Key Takeaways

- Custom metrics let the autoscaler follow real load when CPU and memory do not.
- The HPA reads Resource, Pods, Object and External metrics, each from a different metrics API.
- On OpenShift, the Custom Metrics Autoscaler Operator, based on KEDA, is the supported way to scale on Prometheus data.
- A ScaledObject with a Prometheus trigger queries Thanos on port 9092 and creates an HPA named keda-hpa-<name>.
- Fallback protects you when the metric pipeline fails, and scaling to zero suits workers, not user facing APIs.
- Next up is **Scaling policies**, which shows how to control how fast the HPA adds and removes pods.
