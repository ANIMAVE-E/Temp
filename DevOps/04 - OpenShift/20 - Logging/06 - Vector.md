# Vector

*OpenShift › Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-vector

Om was a platform engineer at a quick commerce company in Pune that promised groceries in 10 minutes. Every order, rider ping and payment ran on an OpenShift cluster with 40 worker nodes, and every pod's logs were shipped to the company's Splunk by the OpenShift Logging collector. For months nobody thought about the collector at all. It simply worked.

Then came the Diwali sale. Orders went up six times in an hour, and the checkout service began writing about 22 GB of logs per hour, most of it debug lines someone had forgotten to switch off. On three busy nodes the collector pods hit their 512 MiB memory limit and were OOMKilled again and again. When the payments team later went looking for the logs of 340 failed orders between 8:14 PM and 8:25 PM, there was nothing in Splunk. Eleven minutes of checkout logs from those nodes were simply gone.

Om's manager asked one question in the review meeting: what is this collector, and why did it drop our logs? The collector is **Vector**, and this lesson is what Om learned that week.

![Map of this topic. A black header node reads Vector and points to six parts. What Vector is: a fast log pipeline. Sources, transforms and sinks: the three building blocks. Vector on OpenShift: one collector pod per node. Tuning the collector: resources, filters and delivery. Watching its health: metrics, alerts and logs. Interview questions: what they really ask.](../images/openshift-vector/1796023120474-324436920.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Vector Is

> 💡 **In one line**
> 
> Vector is an open source, high performance data pipeline written in Rust that collects logs and metrics, transforms them, and sends them to one or more destinations, and it is the only log collector in Red Hat OpenShift Logging 6.

Vector was started by Timber.io and is now maintained by Datadog. It is released under the Mozilla Public License 2.0, so anyone can use it, including Red Hat, which ships its own supported build inside OpenShift Logging. You will also find Vector outside OpenShift, on plain Kubernetes clusters and on ordinary Linux servers, often as a replacement for Fluentd, Fluent Bit or Logstash.

On OpenShift you almost never install or configure Vector directly. You describe what you want in a `ClusterLogForwarder` resource, and the Red Hat OpenShift Logging Operator turns that into a Vector configuration and runs Vector on every node. But when things go wrong, as they did for Om, you need to know what Vector is actually doing underneath.

---

## 2. Why OpenShift Logging Uses Vector

Older OpenShift Logging releases (the 5.x line) used Fluentd as the collector, with Elasticsearch and Kibana for storage and search. Vector arrived as an option in 5.x, and Logging 6.0 removed Fluentd, Elasticsearch and Kibana completely. Today Vector collects, and LokiStack or an external system stores.

|  | Fluentd (old collector) | Vector (current collector) |
|---|---|---|
| Written in | Ruby with C extensions | Rust |
| Memory use under load | Higher, garbage collection pauses | Lower and more predictable |
| Config language | Fluentd directives and plugins | TOML or YAML, plus VRL for transforms |
| Status in OpenShift Logging 6 | Removed | The only supported collector |
| How you configure it on OpenShift | ClusterLogging plus ClusterLogForwarder (old API) | ClusterLogForwarder in observability.openshift.io/v1 |

> **Note**
> 
> If you read an old blog post that shows a `ClusterLogging` resource or a `logging.openshift.io/v1` API, it is written for Logging 5.x. Logging 6 uses `observability.openshift.io/v1` and the ClusterLogForwarder alone.

---

## 3. Sources, Transforms and Sinks

Every Vector pipeline, inside or outside OpenShift, is built from three kinds of components.

![Vector pipeline from top to bottom. Sources: pod log files, journald and audit logs. Transforms, highlighted in yellow: parse, enrich, drop and reshape events. Buffer: memory or disk. Sinks, in black: destinations such as Loki, Splunk, Kafka and HTTP endpoints.](../images/openshift-vector/1796023121489-300375833.png)

*Events flow from sources through transforms and a buffer into sinks.*

- **Sources:** where events come from. `kubernetes_logs` tails the files under `/var/log/pods` and adds pod metadata, `journald` reads the node journal, and `file` tails any file.
- **Transforms:** change events on the way. `remap` runs a small program in VRL (Vector Remap Language), `filter` drops events that fail a condition, and `route` splits a stream.
- **Sinks:** where events go: `loki`, `splunk_hec_logs`, `aws_cloudwatch_logs`, `kafka`, `http` and many more.
- **Buffers:** every sink has a buffer, in memory by default or on disk, that holds events while the destination is slow or down.

To see the model clearly, here is a standalone `vector.yaml` of the kind you would run on plain Kubernetes. On OpenShift the operator writes the equivalent for you, so treat this as a way to understand it, not something to apply to your cluster.

```yaml
sources:
  pod_logs:
    type: kubernetes_logs

transforms:
  parse_json:
    type: remap
    inputs:
      - pod_logs
    source: |
      structured, err = parse_json(.message)
      if err == null && is_object(structured) {
        . = merge(., object!(structured))
      }
  drop_debug:
    type: filter
    inputs:
      - parse_json
    condition: '.level != "debug"'

sinks:
  loki_out:
    type: loki
    inputs:
      - drop_debug
    endpoint: http://loki.example.internal:3100
    encoding:
      codec: json
    labels:
      namespace: "{{ kubernetes.pod_namespace }}"
    buffer:
      type: disk
      max_size: 1073741824
      when_full: block
```

*Read pod logs, parse JSON messages with VRL, drop debug lines, and send the rest to Loki with a 1 GiB disk buffer.*

Notice the `inputs` lists. They wire components into a graph: `drop_debug` reads from `parse_json`, which reads from `pod_logs`. The `when_full: block` setting means that if the buffer fills, Vector slows down reading instead of throwing events away. Outside OpenShift you would check a file like this with `vector validate /etc/vector/vector.yaml` before starting it.

---

## 4. How the Collector Runs on OpenShift

Inside OpenShift, the chain from your YAML to a running Vector process looks like this.

![How Vector runs on OpenShift, in two rows. Top row: the ClusterLogForwarder, highlighted in yellow, is the YAML you write. The Logging Operator renders it into a Vector configuration. The collector DaemonSet runs one pod per node. Bottom row: node log files under /var/log/pods and journald are read by the Vector process, highlighted in yellow, which reads, filters and buffers events, and sends them to your outputs, such as LokiStack or Splunk, shown in black.](../images/openshift-vector/1796023122554-754647597.png)

*You edit one resource. The operator handles the Vector config and the DaemonSet.*

The DaemonSet takes the name of the ClusterLogForwarder, so a forwarder called `collector` gives you a DaemonSet called `collector` in the `openshift-logging` namespace. The output below is from Om's 40 worker cluster plus its control plane and infra nodes; your numbers will differ.

```bash
oc get clusterlogforwarder -n openshift-logging
oc get daemonset collector -n openshift-logging
```

*List the forwarders, then check that a collector pod is ready on every node.*

```plaintext
NAME        AGE
collector   61d

NAME        DESIRED   CURRENT   READY   UP-TO-DATE   AVAILABLE   NODE SELECTOR            AGE
collector   46        46        43      46           43          kubernetes.io/os=linux   61d
```

*DESIRED* 46 but *READY* 43 is the first clue: three nodes had no healthy collector. Each pod reads only the logs of its own node, so a broken collector pod means a blind spot for every pod on that node. This small script lists collector pods whose last restart was an out of memory kill.

```bash
#!/usr/bin/env bash
set -euo pipefail
ns=openshift-logging
for pod in $(oc get pods -n "$ns" -o name | grep collector); do
  reason=$(oc get "$pod" -n "$ns" -o jsonpath='{.status.containerStatuses[0].lastState.terminated.reason}')
  restarts=$(oc get "$pod" -n "$ns" -o jsonpath='{.status.containerStatuses[0].restartCount}')
  if [ "$reason" = "OOMKilled" ]; then
    echo "$pod restarts=$restarts last=$reason"
  fi
done
```

*find-oom.sh: print each collector pod whose last termination reason was OOMKilled.*

```plaintext
pod/collector-7kq2d restarts=14 last=OOMKilled
pod/collector-b9xwm restarts=11 last=OOMKilled
pod/collector-r4tzc restarts=17 last=OOMKilled
```

Why were logs lost and not just delayed? Vector remembers how far it has read in each file, so after a restart it carries on from that point. But the kubelet rotates container log files at 10 MiB by default and keeps only a few of them. At 22 GB an hour, a busy node rotated files every few seconds, so by the time the crash looping collector came back, the older files had already been deleted. Events still sitting in the in memory buffer at the moment of each kill were lost too.

---

## 5. Tuning the Collector with ClusterLogForwarder

All Vector tuning on OpenShift goes through the ClusterLogForwarder. This is the version Om applied after the sale. It assumes the `logging-collector` service account already has the `collect-application-logs` cluster role and that the Splunk token sits in a Secret.

```yaml
apiVersion: observability.openshift.io/v1
kind: ClusterLogForwarder
metadata:
  name: collector
  namespace: openshift-logging
spec:
  managementState: Managed
  serviceAccount:
    name: logging-collector
  collector:
    resources:
      requests:
        cpu: 500m
        memory: 1Gi
      limits:
        memory: 2Gi
    tolerations:
      - key: dedicated
        operator: Equal
        value: batch
        effect: NoSchedule
  filters:
    - name: drop-debug
      type: drop
      drop:
        - test:
            - field: .level
              matches: "debug|trace"
  outputs:
    - name: splunk-hec
      type: splunk
      splunk:
        url: https://splunk-hec.internal.example.com:8088
        index: openshift
        authentication:
          token:
            secretName: splunk-hec-token
            key: hecToken
        tuning:
          deliveryMode: AtLeastOnce
  pipelines:
    - name: app-to-splunk
      inputRefs:
        - application
      filterRefs:
        - drop-debug
      outputRefs:
        - splunk-hec
```

*Collector resources and tolerations, a drop filter for debug lines, and at least once delivery to Splunk.*

- **spec.collector.resources:** sets requests and limits on every Vector pod. A memory limit copied from a blog is the most common cause of OOMKilled collectors.
- **spec.collector.tolerations:** lets collector pods land on nodes with custom taints. Without a matching toleration, a tainted node gets no collector and no logs.
- **filters with type drop:** throws events away on the node, before they use memory, network or licence quota downstream. Here any event whose `.level` matches debug or trace is dropped.
- **tuning.deliveryMode:** `AtLeastOnce` makes Vector keep a disk buffer on the node and resend after a crash. The default, `AtMostOnce`, keeps the buffer in memory and is faster but can lose events on a restart.

| Setting | AtMostOnce (default) | AtLeastOnce |
|---|---|---|
| Buffer location | Memory inside the pod | Disk on the node |
| After a collector crash | Buffered events are lost | Buffered events are sent after restart |
| Duplicates | Not possible | Possible, the destination may see a line twice |
| Cost | Lowest latency and CPU | Some disk use and I/O on every node |
| Good fit | High volume debug and info logs | Payments, orders, anything audited |

---

## 6. Watching Vector's Health

A collector is only useful if you notice when it is struggling. Start with resource use, then read the collector's own logs.

```bash
oc adm top pods -n openshift-logging | grep collector | sort -k3 -h | tail -3
oc logs collector-7kq2d -n openshift-logging --tail=20 | grep -E 'WARN|ERROR'
```

*Find the hungriest collector pods, then look for warnings in one of them.*

```plaintext
collector-b9xwm   688m         1312Mi
collector-r4tzc   741m         1398Mi
collector-7kq2d   912m         1543Mi
2026-11-27T14:02:11.512345Z  WARN sink{component_kind="sink" component_id=output_splunk_hec component_type=splunk_hec_logs}:request{request_id=4821}: vector::sinks::util::retries: Retrying after error. error=Server responded with an error: 503 Service Unavailable
```

That warning means Vector is healthy but Splunk is pushing back, so events pile up in the buffer. Vector also exports its own Prometheus metrics, which OpenShift monitoring scrapes. The ones worth knowing are `vector_component_received_events_total`, `vector_component_sent_events_total`, `vector_component_errors_total` and `vector_buffer_events`. The logging operator also ships alerts such as `CollectorNodeDown` and `CollectorHighErrorRate`, which appear under Observe, Alerting in the console.

> 💡 **The habit that saves you**
> 
> Compare received with sent. If a collector keeps receiving far more events than it sends, the destination is slow and the buffer is growing. Catch that early and you fix a pipeline. Catch it late and you explain missing logs in a review meeting.

---

## 7. Om's Sale Day, Replayed Properly

Three weeks later the company ran its year end sale with the same traffic. This time Om had a plan written down.

1. **Measure first:** checked `oc adm top pods` on the busiest nodes during a load test and saw collectors peak near 1.4 GiB.
2. **Right size:** set requests of 500m CPU and 1 GiB memory with a 2 GiB limit in `spec.collector.resources`.
3. **Cut the noise at the source:** added the `drop-debug` filter, which removed about 68% of checkout volume before it left the node.
4. **Protect what matters:** switched the Splunk output to `deliveryMode: AtLeastOnce` so a restart could not lose buffered events.
5. **Cover every node:** added a toleration for the `dedicated=batch` taint on the batch nodes that had never had a collector.
6. **Watch it live:** pinned a dashboard of received versus sent events per collector and checked that the DaemonSet showed READY equal to DESIRED.

Log volume dropped from 22 GB to about 7 GB per hour, no collector restarted during the whole sale, and when support asked about three failed orders the next morning, every log line was in Splunk. Splunk licence usage for the month also came down, which made the finance team unusually friendly to the platform team.

---

## 8. Common Myths

**✅ Pros**

- Reality: on OpenShift you configure Vector only through the ClusterLogForwarder; the operator owns the generated config.
- Reality: a crash looping collector can lose logs because the kubelet rotates and deletes log files.
- Reality: dropping noisy logs on the node is cheaper than storing and then deleting them.
- Reality: AtLeastOnce delivery can create duplicates, so it is a trade off, not a free upgrade.

**❌ Cons**

- Myth: you should edit the Vector config inside the collector pod to tune it.
- Myth: logs are safe on disk, so a collector restart only delays them.
- Myth: it is better to ship everything and filter later in Splunk or Loki.
- Myth: AtLeastOnce is always better, so turn it on for every output.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying a small memory limit from a blog | Collectors are OOMKilled at peak and logs are lost | Measure peak use and set limits with headroom |
| Editing generated Vector config by hand | The operator overwrites it on the next reconcile | Change the ClusterLogForwarder instead |
| Tainting nodes without a collector toleration | Those nodes silently send no logs | Add matching tolerations and compare READY with DESIRED |
| Shipping debug logs from production | Collector memory, network and licence costs explode | Use a drop filter on .level |
| Following Logging 5.x guides on Logging 6 | Resources fail to apply or do nothing | Use observability.openshift.io/v1 examples |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Vector and why did OpenShift adopt it? | Rust data pipeline, lower memory, Fluentd removed in Logging 6 |
| How does Vector run on an OpenShift cluster? | ClusterLogForwarder, operator renders config, DaemonSet with one pod per node |
| What are sources, transforms and sinks? | Inputs, processing with VRL or filters, destinations, plus a buffer per sink |
| How can a collector lose logs? | OOMKills, memory buffers, kubelet log rotation, missing tolerations |
| AtMostOnce versus AtLeastOnce? | Memory versus disk buffer, loss versus duplicates, when to pick each |

#### A weak answer and a strong one

> Vector is the logging agent in OpenShift. It sends logs to Elasticsearch.

> Vector is a Rust based pipeline of sources, transforms and sinks, and since Logging 6 it is the only OpenShift collector. I configure it through a ClusterLogForwarder; the operator runs it as a DaemonSet. During a sale our collectors were OOMKilled and log rotation deleted files before they restarted, so we sized resources from real peaks, dropped debug lines on the node and used AtLeastOnce delivery for order logs.

The weak answer is also out of date, because Elasticsearch is no longer part of OpenShift Logging. The strong one shows the model, the OpenShift wiring and a real failure with a real fix.

---

## 11. Try This Today

You can practise the Vector model for free on your laptop in about 20 minutes, without any cluster.

- **Install:** use the official install script from vector.dev or `brew install vector` on a Mac.
- **Write a tiny pipeline:** a `stdin` source, a `remap` transform that adds `.env = "lab"`, a `filter` that drops lines containing debug, and a `console` sink with JSON encoding.
- **Validate and run:** `vector validate lab.yaml`, then `echo 'hello' | vector --config lab.yaml` and watch the event appear as JSON.
- **On OpenShift:** if you have the free Developer Sandbox or OpenShift Local, read `oc explain clusterlogforwarder.spec.collector` on a cluster with the Logging Operator installed and note each field.

---

## 12. Key Takeaways

- Vector is a Rust based pipeline of sources, transforms and sinks, and it is the only collector in OpenShift Logging 6.
- On OpenShift you configure it through the ClusterLogForwarder; the operator runs it as a DaemonSet with one pod per node.
- A collector that is OOMKilled or missing from a node creates a blind spot, and log rotation can turn a delay into permanent loss.
- Drop filters, right sized resources and AtLeastOnce delivery for critical outputs keep the pipeline healthy.
- Watch received versus sent events and keep DaemonSet READY equal to DESIRED.
- Next up is **Loki**, which explains where OpenShift stores the logs Vector collects and how you search them with LogQL.
