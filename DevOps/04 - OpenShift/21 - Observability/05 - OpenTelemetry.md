# OpenTelemetry

*OpenShift › Observability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-opentelemetry

Aanya led the platform team at an edtech company in Noida. Their learning app ran 22 services on OpenShift, written in Java Spring Boot, Node.js and Python. Observability had grown one team at a time. Six Java services used a commercial APM agent that cost about ₹14 lakh a year. Four Node.js services used old Jaeger client libraries that had been archived years ago. The rest had nothing at all, except a Prometheus client here and there.

In March the APM vendor sent a renewal quote 40% higher, and the CTO asked a simple question: "If we drop it, how long until every service has traces again?" The first estimate from the teams was six sprints, because each language and each library would need different code. Worse, if the company ever changed backends again, the work would repeat.

Aanya wanted one way to instrument every service, in every language, that could send data to any backend without touching application code twice. That is exactly what OpenTelemetry is for, and this lesson shows how Aanya rolled it out on OpenShift.

![Map of this topic. A black header node, OpenTelemetry, points to a dashed box with six parts in two rows. What it is, one open standard. Building blocks, API, SDK and OTLP. The operator, install on OpenShift. Cluster collector, pipelines in YAML. Auto instrumentation, one annotation. Interview questions, what they really ask.](../images/openshift-opentelemetry/1796023459915-519866505.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OpenTelemetry Is

> 💡 **In one line**
> 
> OpenTelemetry, or OTel, is a vendor neutral open source standard and toolkit from the CNCF for creating, collecting and exporting traces, metrics and logs, so you instrument your code once and send the data to any backend you choose.

OpenTelemetry was formed in 2019 by merging two earlier projects, OpenTracing and OpenCensus. It is now one of the most active CNCF projects, and every major observability vendor and cloud provider accepts its data.

The most important thing to understand is what OpenTelemetry is *not*. It is not a backend. It does not store traces or draw dashboards. It produces and moves telemetry. Storage and search come from tools like Tempo, Prometheus and Loki, or a commercial vendor. That split is why Aanya could drop the vendor later without touching the apps again.

---

## 2. The Building Blocks

| Piece | What it does | Where it runs |
|---|---|---|
| API | Functions your code calls to create spans and metrics. Safe to call even when no SDK is set up | Inside your app |
| SDK | The real implementation: sampling, batching, resources, exporters | Inside your app |
| Instrumentation libraries | Create spans and metrics for frameworks like Spring, Express, Flask, JDBC and HTTP clients | Inside your app |
| Auto instrumentation agents | Load those libraries without code changes, for example the Java agent | Inside your app, attached at startup |
| OTLP | The OpenTelemetry Protocol. gRPC on port 4317, HTTP on port 4318 | On the wire |
| Collector | Receives, processes and exports telemetry to one or many backends | Separate pods in the cluster |
| Semantic conventions | Standard names for attributes, such as http.request.method | Everywhere |

![How OpenTelemetry data flows. A top row of three nodes: your code calls the OTel API; the SDK handles sampling and batching; the OTLP exporter sends on port 4317 or 4318. The exporter sends to the OpenTelemetry collector, highlighted in yellow, which receives, processes and exports. The collector sends to three black backends: TempoStack for traces, Prometheus for metrics and LokiStack for logs.](../images/openshift-opentelemetry/1796023460761-682810611.png)

*Apps speak OTLP to a collector, and only the collector knows where each signal is stored.*

#### Semantic conventions

A Java service and a Python service should call the same thing by the same name, or no dashboard can compare them. Semantic conventions fix the names.

| Attribute | Example value | Set by |
|---|---|---|
| service.name | course-api | OTEL_SERVICE_NAME or the operator |
| k8s.namespace.name, k8s.pod.name | learn, course-api-7c9d5b8f6-x2kqp | The collector's k8sattributes processor |
| http.request.method | GET | HTTP instrumentation |
| http.route | /courses/{id} | Server framework instrumentation |
| http.response.status_code | 503 | HTTP instrumentation |
| error.type | java.net.SocketTimeoutException | Instrumentation, when a call fails |

---

## 3. The Collector: Receivers, Processors, Exporters

The collector is a single binary with a pipeline for each signal. **Receivers** take data in, **processors** change or filter it, and **exporters** send it out. A `service.pipelines` section wires them together. The Red Hat build ships a tested set of these components; check its documentation for which ones are fully supported and which are Technology Preview.

![A traces pipeline in the collector, in two rows. First row: the otlp receiver accepts gRPC and HTTP; memory_limiter protects the pod; k8sattributes adds pod and namespace, highlighted in yellow. Second row: batch makes fewer, bigger sends; the otlp exporter sends to the Tempo distributor; and the final black node, TempoStack, where traces are stored and searchable.](../images/openshift-opentelemetry/1796023461441-138564829.png)

*Order matters: limit memory first, enrich next, batch last before exporting.*

| Mode | What the operator creates | Good for |
|---|---|---|
| deployment | A Deployment with a Service | A central gateway collector, the usual starting point |
| daemonset | One collector pod per node | Node level data such as host metrics or per node log files |
| statefulset | Pods with stable names | Target allocator setups for Prometheus scraping |
| sidecar | A collector container injected into each app pod | Strict per pod isolation, at the cost of more containers |

---

## 4. Installing the Operator on OpenShift

On OpenShift you install the **Red Hat build of OpenTelemetry** Operator from the console, where newer versions call OperatorHub the software catalog, or with three objects applied by a cluster admin.

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: openshift-opentelemetry-operator
  labels:
    openshift.io/cluster-monitoring: "true"
---
apiVersion: operators.coreos.com/v1
kind: OperatorGroup
metadata:
  name: openshift-opentelemetry-operator
  namespace: openshift-opentelemetry-operator
spec:
  upgradeStrategy: Default
---
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: opentelemetry-product
  namespace: openshift-opentelemetry-operator
spec:
  channel: stable
  installPlanApproval: Automatic
  name: opentelemetry-product
  source: redhat-operators
  sourceNamespace: openshift-marketplace
```

*The package name is opentelemetry-product from the redhat-operators catalog. The monitoring label lets cluster monitoring scrape the operator.*

```bash
oc apply -f otel-operator.yaml
oc get csv -n openshift-opentelemetry-operator
```

```plaintext
NAME                                DISPLAY                                   VERSION     REPLACES                            PHASE
opentelemetry-operator.v0.135.0-1   Red Hat build of OpenTelemetry Operator   0.135.0-1   opentelemetry-operator.v0.127.0-2   Succeeded
```

That is the output on an OpenShift 4.20 lab cluster; your version will differ. Wait for `Succeeded` before creating collectors.

---

## 5. A Collector for the Whole Cluster

Aanya created one gateway collector in an `observability` namespace. Every app in the cluster sends to it, and it adds Kubernetes details before sending traces to Tempo and exposing metrics for Prometheus.

```yaml
apiVersion: opentelemetry.io/v1beta1
kind: OpenTelemetryCollector
metadata:
  name: otel
  namespace: observability
spec:
  mode: deployment
  replicas: 2
  config:
    receivers:
      otlp:
        protocols:
          grpc:
            endpoint: 0.0.0.0:4317
          http:
            endpoint: 0.0.0.0:4318
    processors:
      memory_limiter:
        check_interval: 1s
        limit_percentage: 75
        spike_limit_percentage: 15
      k8sattributes: {}
      batch: {}
    exporters:
      otlp:
        endpoint: tempo-prod-distributor.observability.svc:4317
        tls:
          insecure: true
      prometheus:
        endpoint: 0.0.0.0:8889
    service:
      pipelines:
        traces:
          receivers: [otlp]
          processors: [memory_limiter, k8sattributes, batch]
          exporters: [otlp]
        metrics:
          receivers: [otlp]
          processors: [memory_limiter, k8sattributes, batch]
          exporters: [prometheus]
```

*Two pipelines share one receiver. Traces go to TempoStack over OTLP, metrics are exposed on port 8889 for Prometheus to scrape.*

The `k8sattributes` processor looks up which pod sent each span, so it needs permission to read pods, namespaces and ReplicaSets. The operator runs the collector as the service account `otel-collector`.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: otel-k8sattributes
rules:
  - apiGroups: [""]
    resources: ["pods", "namespaces"]
    verbs: ["get", "watch", "list"]
  - apiGroups: ["apps"]
    resources: ["replicasets"]
    verbs: ["get", "watch", "list"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: otel-k8sattributes
subjects:
  - kind: ServiceAccount
    name: otel-collector
    namespace: observability
roleRef:
  kind: ClusterRole
  name: otel-k8sattributes
  apiGroup: rbac.authorization.k8s.io
```

*Read only access, just enough for k8sattributes to match spans to pods.*

> **Note**
> 
> Without this role the collector still runs, but its logs fill with permission errors and spans arrive without pod and namespace names. If `k8s.pod.name` is missing in Tempo, check RBAC first.

---

## 6. Auto Instrumentation with One Annotation

The operator can inject language agents into pods for you. You describe the settings once in an `Instrumentation` resource, then opt each Deployment in with an annotation. Agents exist for Java, Node.js, Python, .NET and Go, and their support level in the Red Hat build varies by language.

```yaml
apiVersion: opentelemetry.io/v1alpha1
kind: Instrumentation
metadata:
  name: default
  namespace: learn
spec:
  exporter:
    endpoint: http://otel-collector.observability.svc:4318
  propagators:
    - tracecontext
    - baggage
  sampler:
    type: parentbased_traceidratio
    argument: "0.25"
```

*One Instrumentation per namespace. The injected agents commonly send OTLP over HTTP, so this points at port 4318; if an agent uses gRPC, point that language at 4317.*

```bash
oc patch deployment course-api -n learn --type merge \
  -p '{"spec":{"template":{"metadata":{"annotations":{"instrumentation.opentelemetry.io/inject-java":"true"}}}}}'
oc rollout status deployment/course-api -n learn
oc get pod -n learn -l app=course-api -o jsonpath='{.items[0].spec.initContainers[*].name}{"\n"}'
```

*Add the Java annotation to the pod template, wait for the rollout, then check which init container was injected.*

```plaintext
deployment.apps/course-api patched
Waiting for deployment "course-api" rollout to finish: 1 of 3 updated replicas are available...
Waiting for deployment "course-api" rollout to finish: 2 of 3 updated replicas are available...
deployment "course-api" successfully rolled out
opentelemetry-auto-instrumentation-java
```

- **inject-java:** copies the Java agent in with an init container and adds it through `JAVA_TOOL_OPTIONS`.
- **inject-nodejs and inject-python:** do the same for Node.js and Python apps.
- **Service name:** if you do not set one, the operator derives `service.name` from the Deployment name, here `course-api`.

---

## 7. Aanya's Rollout, Start to Finish

1. **Install the operator** and confirm the CSV shows `Succeeded`.
2. **Create the gateway collector** and its RBAC in `observability`, sending traces to TempoStack.
3. **Add one Instrumentation** per app namespace with the collector endpoint and a 25% sampler.
4. **Annotate the Java services first**, one by one during office hours, and compare traces with the old APM for two days.
5. **Annotate Node.js and Python services** and remove the archived Jaeger client libraries.
6. **Hand write a few spans** only where business steps matter, such as `grade-submission`, using the OpenTelemetry API.

> 💡 **What changed**
> 
> Eighteen of the 22 services had traces in two days with no code change, and the other four needed under a day of manual spans. The APM licence was not renewed, saving about ₹14 lakh a year. If the backend ever changes again, only the collector's exporter section changes.

---

## 8. Common Myths

**✅ Pros**

- Reality: OpenTelemetry produces and moves data; Tempo, Prometheus, Loki or a vendor stores it.
- Reality: it covers traces, metrics and logs, with stable tracing and metrics SDKs in major languages.
- Reality: auto instrumentation covers common frameworks without code changes.
- Reality: OTLP is accepted by most commercial and open source backends.

**❌ Cons**

- Myth: OpenTelemetry is a monitoring tool with its own dashboards.
- Myth: OpenTelemetry is only for tracing.
- Myth: adopting it means rewriting every service by hand.
- Myth: choosing OpenTelemetry locks you into one vendor's backend.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No memory_limiter processor | A traffic spike gets the collector OOMKilled and data is lost | Put memory_limiter first in every pipeline |
| Apps export straight to the backend | Changing backends means redeploying every app | Send to a collector and change only its exporters |
| Wrong port for the protocol | gRPC sent to 4318 or HTTP to 4317 silently fails | Match 4317 to gRPC and 4318 to HTTP |
| Forgetting k8sattributes RBAC | Spans lack pod and namespace names | Grant read on pods, namespaces and ReplicaSets |
| Annotating every Deployment at once | Many restarts and surprises at the same time | Roll out one service at a time and compare |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is OpenTelemetry? | CNCF standard for traces, metrics and logs; API, SDK, OTLP, collector; not a backend |
| API versus SDK? | API is what code calls and is safe with no SDK; SDK implements sampling, processing and export |
| What does the collector do? | Receivers, processors, exporters wired into pipelines per signal |
| Collector deployment modes? | Deployment, DaemonSet, StatefulSet, sidecar, and when each fits |
| How do you instrument apps on OpenShift without code changes? | Instrumentation resource plus inject annotations, handled by the Red Hat build of OpenTelemetry Operator |

#### A weak answer and a strong one

> OpenTelemetry is a tool like Jaeger that shows traces of our services.

> OpenTelemetry is the CNCF standard for producing telemetry. Apps use the API and SDK, often through auto instrumentation, and send OTLP to a collector. The collector runs pipelines of receivers, processors like memory_limiter and k8sattributes, and exporters, so the backend can change without touching apps. On OpenShift I used the Red Hat build of OpenTelemetry Operator, one Instrumentation per namespace and inject annotations, and got 18 services traced into TempoStack in two days.

The weak answer confuses OpenTelemetry with a backend. The strong answer separates the parts, explains why the collector matters and ends with a real rollout.

---

## 11. Try This Today

Run a collector on your laptop in about 20 minutes, free, with Podman or Docker.

- **Write a config:** create `config.yaml` with an `otlp` receiver on `0.0.0.0:4318`, a `batch` processor and a `debug` exporter with `verbosity: detailed`, wired into a traces pipeline.
- **Start the collector:** `podman run --rm -p 4318:4318 -v ./config.yaml:/etc/otelcol-contrib/config.yaml docker.io/otel/opentelemetry-collector-contrib:latest`
- **Send spans:** install `opentelemetry-distro` and `opentelemetry-exporter-otlp`, then run any small Flask app with `opentelemetry-instrument` and `OTEL_SERVICE_NAME=demo`.
- **Watch:** call the app and read the spans, with their semantic convention attributes, in the collector's terminal.

---

## 12. Key Takeaways

- OpenTelemetry is a vendor neutral standard for producing and moving telemetry, not a backend.
- The API, SDK, instrumentation libraries, OTLP and the collector each have one clear job.
- Collector pipelines are receivers, processors and exporters; put memory_limiter first and batch last.
- On OpenShift, the Red Hat build of OpenTelemetry Operator manages collectors and auto instrumentation.
- One Instrumentation resource and one annotation per Deployment can trace a service without code changes.
- Next up is **Tempo**, which shows how TempoStack stores these traces in object storage and how to query them with TraceQL.
