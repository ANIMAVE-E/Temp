# OpenShift Logging

*OpenShift › Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-openshift-logging

Siya was the only SRE at an edtech company in Hyderabad. On results day, 18,000 students hit the results service on OpenShift within ten minutes of the 10 AM release. Two pods ran out of memory, restarted four times, and then the Horizontal Pod Autoscaler scaled the deployment down again after the rush. When the support tickets came in at 11 AM, Siya ran `oc logs` on the failing pods. They no longer existed.

With the pods gone, so were their logs. Siya spent three hours guessing from metrics and old Slack messages, and the root cause, a database connection pool that ran dry, was only confirmed the next week when it happened again. The cluster had been producing every log line Siya needed. Nothing was keeping them. This lesson explains how OpenShift Logging fixes exactly that.

![Map of this topic. A black header node, OpenShift Logging, points to six parts in a dashed box. Three log types: application, infrastructure and audit. The architecture: Vector, Loki and the console. The operators, who installs what. Logging 6 changes, what was removed. Reading logs with Observe, Logs and LogQL. And interview questions, what they really ask.](../images/openshift-openshift-logging/1796023325707-469683398.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OpenShift Logging Is

> 💡 **In one line**
> 
> OpenShift Logging is the optional, operator based subsystem that collects logs from every node and pod, ships them through a ClusterLogForwarder, and stores them in Loki or sends them to an external system, so logs survive after pods and nodes are gone.

Out of the box, OpenShift keeps container logs only as files on each node, and only while the pod exists. `oc logs` reads those files through the kubelet. Delete the pod, lose the node or let the files rotate, and the logs are gone.

OpenShift Logging is not installed by default. You add it from OperatorHub when you need central logs, which in practice means every production cluster. Red Hat releases it separately from OpenShift itself, so it has its own version numbers, currently the 6.x line.

---

## 2. The Three Log Types

Every log line on a cluster falls into one of three types. You choose which types to collect and where each one goes.

| Log type | What it contains | Where it comes from |
|---|---|---|
| application | Logs from containers in your own namespaces | Pods in every namespace except openshift-*, kube-* and default |
| infrastructure | Logs from the platform itself | Pods in openshift-*, kube-* and default, plus node journald logs |
| audit | Who did what, and when | Kubernetes and OpenShift API server audit logs, OAuth, OVN and node auditd |

> **Note**
> 
> Audit logs are never stored in the default log store unless you add them to a pipeline yourself. They are large and sensitive, so many companies send them to a separate, locked down system such as a SIEM.

---

## 3. The Architecture: Collect, Store, View

![Log flow, top to bottom. A container writes to stdout and stderr. The node writes those lines to log files under /var/log/pods, and system services write to journald. The Vector collector, highlighted in yellow, runs one pod per node and reads those files. It sends logs to LokiStack, also yellow, which indexes labels and keeps log chunks in object storage such as S3. At the bottom, in black, is the Observe, Logs page in the console where you search with LogQL.](../images/openshift-openshift-logging/1796023326521-905913646.png)

*Logs leave the node within seconds, so a deleted pod no longer means deleted logs.*

- **Collector:** **Vector** runs as a DaemonSet, one pod on every node. It tails `/var/log/pods` and journald, adds Kubernetes metadata like namespace, pod and container names, and forwards each line.
- **Log store:** **LokiStack**, managed by the Loki Operator. Loki indexes only labels, not the full text, and keeps the log data in object storage like Amazon S3, Azure Blob, Google Cloud Storage or OpenShift Data Foundation. That makes it much cheaper to run than a full text index.
- **Visualisation:** the **Observe, Logs** page in the web console, added by the logging UI plugin of the Cluster Observability Operator.
- **Routing:** the **ClusterLogForwarder** custom resource decides which log types go to which outputs.

---

## 4. The Operators and Who Installs What

| Operator | Usual namespace | What it gives you |
|---|---|---|
| Red Hat OpenShift Logging | openshift-logging | The ClusterLogForwarder API and the Vector collector pods |
| Loki Operator | openshift-operators-redhat | The LokiStack API and all Loki components |
| Cluster Observability Operator | openshift-cluster-observability-operator | The UIPlugin API that adds Observe, Logs to the console |

After installation you can confirm all three with one command. On a cluster with logging set up, the output looks like this; your versions will differ:

```bash
oc get csv -A | grep -E 'cluster-logging|loki-operator|cluster-observability'
```

*ClusterServiceVersions show each installed operator and its phase.*

```plaintext
openshift-cluster-observability-operator   cluster-observability-operator.v1.2.2   Cluster Observability Operator   1.2.2   cluster-observability-operator.v1.2.1   Succeeded
openshift-logging                          cluster-logging.v6.2.4                  Red Hat OpenShift Logging        6.2.4   cluster-logging.v6.2.3                  Succeeded
openshift-operators-redhat                 loki-operator.v6.2.4                    Loki Operator                    6.2.4   loki-operator.v6.2.3                    Succeeded
```

Then check that a collector runs on every node:

```bash
oc get daemonset -n openshift-logging
```

```plaintext
NAME        DESIRED   CURRENT   READY   UP-TO-DATE   AVAILABLE   NODE SELECTOR            AGE
collector   6         6         6       6            6           kubernetes.io/os=linux   41d
```

Six nodes, six collector pods. If READY is lower than DESIRED, some node is not shipping logs, and that is the first thing to fix.

---

## 5. Logging 5 Versus Logging 6

Many blog posts and old runbooks still describe the older stack. If you see Kibana or a `ClusterLogging` resource, you are reading about Logging 5.

| Area | Logging 5 and earlier | Logging 6 |
|---|---|---|
| Collector | Fluentd, later Vector as an option | Vector only |
| Default store | Elasticsearch | LokiStack |
| UI | Kibana | Observe, Logs in the console |
| Main API | ClusterLogging plus ClusterLogForwarder (logging.openshift.io) | ClusterLogForwarder only (observability.openshift.io/v1) |
| Permissions | Mostly implicit | An explicit service account with collect roles |

The move to Logging 6 is not an in place upgrade for the old Elasticsearch store. Teams plan a migration: stand up LokiStack, forward to both for a while, then retire Elasticsearch.

---

## 6. A First Look at the ClusterLogForwarder

The ClusterLogForwarder is the heart of Logging 6. It has three ideas: **inputs** (which log types), **outputs** (where to send them) and **pipelines** that join the two.

![ClusterLogForwarder routing. The top row has three inputs: application from your namespaces, infrastructure from openshift namespaces and nodes, and audit from API and node audit logs, shown in grey. All inputs feed a yellow pipeline node that maps inputRefs to outputRefs. The bottom row has two outputs: the lokiStack output, the in cluster store shown in black, and an external output such as Splunk, Kafka or CloudWatch.](../images/openshift-openshift-logging/1796023327210-659179951.png)

*Pipelines pick inputs and send them to one or more outputs.*

```yaml
apiVersion: observability.openshift.io/v1
kind: ClusterLogForwarder
metadata:
  name: collector
  namespace: openshift-logging
spec:
  serviceAccount:
    name: collector
  outputs:
    - name: default-lokistack
      type: lokiStack
      lokiStack:
        authentication:
          token:
            from: serviceAccount
        target:
          name: logging-loki
          namespace: openshift-logging
      tls:
        ca:
          key: service-ca.crt
          configMapName: openshift-service-ca.crt
  pipelines:
    - name: default-logstore
      inputRefs:
        - application
        - infrastructure
      outputRefs:
        - default-lokistack
```

*Application and infrastructure logs go to the LokiStack named logging-loki. Audit logs are not collected here.*

- **serviceAccount:** the collector runs as this account. It needs cluster roles such as `collect-application-logs` and `collect-infrastructure-logs`, plus `logging-collector-logs-writer` to write into LokiStack. The next lesson sets these up.
- **outputs:** besides `lokiStack`, Logging 6 supports types such as `splunk`, `kafka`, `cloudwatch`, `elasticsearch`, `syslog`, `http` and `otlp`.
- **tls.ca:** trusts the cluster service CA, so the collector talks to the Loki gateway over verified TLS.

---

## 7. Reading Logs: Observe, Logs and LogQL

In the console go to **Observe, Logs**, pick a log type, and filter by namespace, pod or container. Behind the filters is **LogQL**, Loki's query language. A query starts with a label selector in braces and then filters the lines.

```plaintext
{kubernetes_namespace_name="exams", kubernetes_container_name="results-api"} |= "OutOfMemoryError"
```

*Only lines from the results-api container in the exams namespace that contain OutOfMemoryError.*

```plaintext
{kubernetes_namespace_name="exams"} | json | level="error"
```

*Parse JSON log lines and keep the ones whose level field is error.*

```plaintext
sum by (kubernetes_pod_name) (count_over_time({kubernetes_namespace_name="exams"} |= "pool exhausted" [5m]))
```

*Count matching lines per pod in 5 minute windows. LogQL can turn logs into numbers.*

Developers see only the namespaces they are allowed into. Reading logs needs a role such as `cluster-logging-application-view` bound in the project, so access to logs follows the same project boundaries as everything else.

For quick checks on a live pod, `oc logs` is still the fastest tool, and `--previous` shows the last crashed container while the pod exists:

```bash
oc logs deploy/results-api -n exams --tail=20
oc logs results-api-5d8c7b9f4-q7xkz -n exams --previous
```

---

## 8. Siya's Results Day, Replayed Properly

Before the next results day, Siya set up central logging. Here is how the same morning goes.

1. **Collect:** a ClusterLogForwarder sends application and infrastructure logs to LokiStack; audit logs go to the security team's Splunk.
2. **Store:** a small LokiStack keeps 14 days of logs in an S3 bucket, costing a few thousand rupees a month.
3. **Alert:** the 10:04 AM OOMKilled alert links to Observe, Logs filtered to the exams namespace.
4. **Search:** the pool exhausted count query shows the error on all pods starting at 10:02 AM.
5. **Fix:** the team raises the connection pool size and memory limit, and the next spike passes cleanly.

> 💡 **What changed**
> 
> The pods still crashed and were still replaced. The difference was that their last words were already in Loki. Siya found the root cause in 12 minutes instead of a week, from pods that no longer existed.

---

## 9. Myths and Mistakes

#### Common myths

**✅ Pros**

- Reality: OpenShift only keeps logs on nodes until you install the logging operators.
- Reality: Logging 6 uses Loki and the console; Kibana belongs to the old stack.
- Reality: Loki indexes labels only, so it needs far less storage and memory than a full text index.
- Reality: audit logs need an explicit pipeline and careful access control.

**❌ Cons**

- Myth: OpenShift keeps all logs centrally by default.
- Myth: OpenShift Logging means Elasticsearch and Kibana.
- Myth: storing logs always costs more than the cluster itself.
- Myth: audit logs are stored automatically with everything else.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Relying only on oc logs | Logs vanish with the pod | Ship logs to LokiStack or an external store |
| Following Logging 5 guides | ClusterLogging and Kibana objects do not exist in 6.x | Check the docs for your logging version |
| Forgetting the collector roles | Collector pods start but ship nothing | Bind collect and writer roles to the service account |
| Sending audit logs to the shared store | Sensitive data visible to too many people | Send audit logs to a restricted output |
| Logging plain text with no level | Hard to filter errors | Log JSON with a level field |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are the log types in OpenShift Logging? | Application, infrastructure, audit, and where each comes from |
| What changed in Logging 6? | Vector only, LokiStack, console UI, ClusterLogging removed, explicit service account |
| What does the ClusterLogForwarder do? | Inputs, outputs, pipelines; routes log types to Loki or external systems |
| Why Loki instead of Elasticsearch? | Label index only, object storage, lower cost and simpler operations |
| How do developers see only their logs? | Their token plus roles like cluster-logging-application-view per namespace |

#### A weak answer and a strong one

> OpenShift Logging uses Elasticsearch and Kibana to store and show logs.

> In Logging 6, Vector runs on every node and collects application, infrastructure and audit logs. A ClusterLogForwarder with its own service account routes them through pipelines, usually application and infrastructure to a LokiStack backed by S3, and audit logs to a restricted output like Splunk. People search in Observe, Logs with LogQL, limited to their own namespaces. Elasticsearch and Kibana belong to Logging 5.

The strong answer is current, names each component and shows judgement about audit logs.

---

## 11. Try This Today

- **Free option:** use the Developer Sandbox for Red Hat OpenShift. Deploy a sample app, then run `oc logs` on it. Delete the pod and try again to see the logs disappear.
- **Read the APIs:** run `oc explain clusterlogforwarder.spec.pipelines` on any cluster with the logging operator installed, or read the ClusterLogForwarder reference in the Logging 6 docs.
- **Practise LogQL:** run Grafana Loki locally with its Docker Compose quick start and try the three queries from section 7 against the sample logs.

---

## 12. Key Takeaways

- Without OpenShift Logging, logs live only on nodes and disappear with pods.
- There are three log types: application, infrastructure and audit; audit needs an explicit pipeline.
- Logging 6 means Vector collectors, LokiStack storage and Observe, Logs in the console.
- The ClusterLogForwarder joins inputs to outputs through pipelines, using its own service account.
- LogQL filters by labels first, then by text, and can count matching lines over time.
- Next up is **Cluster logging**, which walks through installing the operators, creating the LokiStack and wiring up the collector step by step.
