# Log collection

*OpenShift › Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-log-collection

Nitya was the platform engineer for a logistics company in Pune that ran its booking system on a 17 node OpenShift cluster: 3 control plane nodes and 14 workers. On the first night of the Diwali sale, at 11:40 PM, the shipment API started failing. In 45 minutes about 6,200 bookings failed, and the support team in Nagpur was taking angry calls from sellers who could not print labels.

Nitya opened *Observe* and then *Logs* in the console and searched for errors. The results were strangely thin. Logs from three of the worker nodes were missing completely, and the legacy invoice service, which everyone suspected, had no logs at all. The team ended up running `oc logs` pod by pod, and by the time the cause was found, the crashed pods had been replaced and their old logs were gone. The next morning Nitya wrote one line in the incident report: "We were not collecting what we thought we were collecting."

![Map of this topic. A black header node, Log collection, points to six parts. Where logs live: node files and the journal. Choosing inputs: the three built in types. The collector: one Vector pod per node. Every node covered: tolerations and resources. First forwarder: the ClusterLogForwarder YAML. Interview questions: what they really ask.](../images/openshift-log-collection/1796023166953-751167889.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Log Collection Means on OpenShift

> 💡 **In one line**
> 
> Log collection is the job of reading every log line produced on every node, from containers, from the node operating system and from the audit system, adding useful metadata, and handing the lines to a pipeline that ships them somewhere safe before the node throws them away.

In OpenShift Logging 6, collection is done by a **collector** based on **Vector**, a fast log agent written in Rust. The Red Hat OpenShift Logging Operator runs it as a DaemonSet, so there is one collector pod on every node it is allowed to run on. You never write Vector config by hand. You describe what you want in a `ClusterLogForwarder` resource, and the operator generates the config and rolls out the pods.

The collector does not store logs. It reads, enriches and sends. Where they end up is decided by outputs and pipelines.

---

## 2. Where Logs Live on a Node

Before you can collect logs, you need to know where they physically sit. OpenShift nodes run Red Hat Enterprise Linux CoreOS (RHCOS), and logs come from three places.

| Log type | Where it is on the node | What writes it |
|---|---|---|
| Container logs | /var/log/pods/namespace_pod_uid/container/0.log | CRI-O and conmon capture the container's stdout and stderr |
| Node logs | The systemd journal under /var/log/journal | kubelet, CRI-O, NetworkManager and other services |
| Kubernetes API audit | /var/log/kube-apiserver/audit.log on control plane nodes | kube-apiserver |
| OpenShift API audit | /var/log/openshift-apiserver/ and /var/log/oauth-apiserver/ | OpenShift and OAuth API servers |
| Linux audit | /var/log/audit/audit.log | auditd on every node |
| OVN network audit | /var/log/ovn/acl-audit-log.log | OVN-Kubernetes when ACL logging is enabled |

You can look at the container log files yourself with a debug pod on the node. The output below is from an OpenShift 4.18 worker; your names will differ.

```bash
oc debug node/worker-3.ocp.example.in -- chroot /host ls /var/log/pods | head -3
oc debug node/worker-3.ocp.example.in -- chroot /host tail -2 /var/log/pods/shipping_shipment-api-7d9c6b5f4-x2kqp_5b1e0c2a-3f6d-4c1e-9a8b-2d7e4f1a6c90/shipment-api/0.log
```

*`oc debug node` starts a privileged pod on the node, and `chroot /host` lets you read the node's own files.*

```plaintext
openshift-dns_dns-default-8xk2p_0c4f7a1e-2b3d-4e5f-8a9b-1c2d3e4f5a6b
openshift-monitoring_node-exporter-9qwzt_7e8f9a0b-1c2d-4e3f-a5b6-c7d8e9f0a1b2
shipping_shipment-api-7d9c6b5f4-x2kqp_5b1e0c2a-3f6d-4c1e-9a8b-2d7e4f1a6c90
2026-11-28T18:10:42.481203113+00:00 stdout F {"level":"info","msg":"booking created","id":"BK88213"}
2026-11-28T18:10:43.002918774+00:00 stderr F {"level":"error","msg":"label printer timeout","ms":5000}
```

Each line has a timestamp, the stream (`stdout` or `stderr`), a flag (`F` for a full line, `P` for a partial one that continues on the next line) and then the message itself. The collector understands this format and joins partial lines back together.

> **Note**
> 
> These files do not live forever. On OpenShift the kubelet rotates each container's log at 50 MiB and keeps 5 files by default, and the directory is removed once the pod is deleted. A chatty pod can fill 250 MiB in minutes, so the collector must keep up, and anything an app writes to a file inside its own container never reaches /var/log/pods at all.

---

## 3. How the Collector Works

![Collection architecture from top to bottom. A row of three log sources: container logs in /var/log/pods files, node logs in journald on RHCOS, and audit logs from the API server and auditd. All three feed one yellow node, the collector pod, Vector, one per node. The collector sends to a row of three outputs: LokiStack inside the cluster, Splunk or Kafka outside the cluster, and CloudWatch or another cloud store.](../images/openshift-log-collection/1796023167642-272915697.png)

*One collector pod per node reads every local source and sends to whichever outputs the pipelines name.*

Each collector pod mounts the node's log directories read only and does four things:

- **Tails files:** it follows every file under /var/log/pods and the audit files, and reads the journal for node logs.
- **Tracks position:** it remembers how far it has read in each file, so a collector restart does not resend everything or skip ahead.
- **Enriches:** it asks the API server about each pod and adds fields such as `kubernetes.namespace_name`, `kubernetes.pod_name`, `kubernetes.container_name` and pod labels, plus `log_type` (application, infrastructure or audit).
- **Buffers and sends:** it batches lines to each output and retries when an output is slow or down, within the limits of its buffer.

![The journey of one log line in two rows. First row: the app prints a line to stdout or stderr, CRI-O and conmon append it to the 0.log file, and Vector tails the file and remembers its position, highlighted yellow. Second row: Vector adds pod metadata such as namespace, pod and labels, highlighted yellow, then sends it to the outputs and retries if they are down, shown in black.](../images/openshift-log-collection/1796023168414-324023108.png)

*A log line goes from the app to a node file, then through the collector to the outputs.*

There are other ways teams collect logs on Kubernetes. Here is how they compare.

| Approach | How it works | When it fits |
|---|---|---|
| Node agent (OpenShift Logging) | One collector per node reads all container files | The default for almost every cluster |
| Sidecar collector | An extra container in each pod reads a shared log file | Legacy apps that can only write to files |
| App sends directly | The app ships logs over HTTP or OTLP itself | Small numbers of apps; risky if the backend is down |
| Logs left inside the container | Nothing collects them | Never; they die with the pod |

---

## 4. Your First ClusterLogForwarder

With the Red Hat OpenShift Logging Operator installed in `openshift-logging`, collection needs two things: a service account that is allowed to read logs, and a `ClusterLogForwarder` that uses it.

```bash
oc create serviceaccount collector -n openshift-logging
oc adm policy add-cluster-role-to-user collect-application-logs -z collector -n openshift-logging
oc adm policy add-cluster-role-to-user collect-infrastructure-logs -z collector -n openshift-logging
oc adm policy add-cluster-role-to-user logging-collector-logs-writer -z collector -n openshift-logging
```

*Each `collect-*` cluster role allows one type of log. The writer role lets the collector push into a LokiStack. Audit needs `collect-audit-logs` on top.*

Now the forwarder itself. This one collects application and infrastructure logs and sends them to a LokiStack called `logging-loki` in the same namespace.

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

*clf-collector.yaml*

- **apiVersion:** Logging 6 uses `observability.openshift.io/v1`. The older `logging.openshift.io/v1` API and the `ClusterLogging` resource belong to Logging 5.
- **serviceAccount:** the collector runs as this account, so the cluster roles above decide what it may read.
- **inputRefs:** `application`, `infrastructure` and `audit` are built in. Nothing is collected unless a pipeline names it.
- **outputRefs:** where the lines go. One pipeline can send to several outputs.

```bash
oc apply -f clf-collector.yaml
oc get daemonset collector -n openshift-logging
oc get nodes --no-headers | wc -l
```

*The operator creates a DaemonSet with the same name as the forwarder. Compare its pod count with the node count.*

```plaintext
clusterlogforwarder.observability.openshift.io/collector created
NAME        DESIRED   CURRENT   READY   UP-TO-DATE   AVAILABLE   NODE SELECTOR            AGE
collector   14        14        14      14           14          kubernetes.io/os=linux   2m
17
```

This was Nitya's cluster. Fourteen collector pods for seventeen nodes. Every pod was healthy, so no alert fired, yet three nodes were silent.

---

## 5. Choosing What to Collect: Inputs

The three built in inputs cover a lot. When you need something narrower, you define your own input in `spec.inputs` and reference it by name in a pipeline.

| Input type | Sources inside it | Typical use |
|---|---|---|
| application | Containers in user namespaces | Your apps; excludes openshift-*, kube-* and default |
| infrastructure | `container` (platform pods) and `node` (journal) | Router, DNS, etcd and kubelet troubleshooting |
| audit | `kubeAPI`, `openshiftAPI`, `auditd`, `ovn` | Security and compliance; never stored by default |
| receiver | HTTP or syslog listener | Devices or VMs that push logs into the cluster |

```yaml
spec:
  inputs:
    - name: shipping-apps
      type: application
      application:
        includes:
          - namespace: shipping-*
    - name: node-journal
      type: infrastructure
      infrastructure:
        sources:
          - node
    - name: api-audit
      type: audit
      audit:
        sources:
          - kubeAPI
          - openshiftAPI
```

*Custom inputs: only shipping namespaces, only the node journal, and only API server audit events.*

Audit logs deserve a warning. They contain who did what to the cluster, so they are sensitive and large. They are never collected unless you add an audit input to a pipeline, and the service account needs the `collect-audit-logs` role. Send them only to a store with access controls you trust.

---

## 6. Making Sure Every Node Is Covered

A DaemonSet only places pods on nodes whose taints it tolerates. By default the collector tolerates the control plane taint and a few node condition taints. If your team adds its own taint, say `dedicated=batch:NoSchedule` for batch nodes, the collector will skip those nodes quietly. That is exactly what happened to Nitya's three batch nodes.

```yaml
spec:
  collector:
    tolerations:
      - key: dedicated
        operator: Equal
        value: batch
        effect: NoSchedule
      - key: node-role.kubernetes.io/master
        operator: Exists
        effect: NoSchedule
    resources:
      requests:
        cpu: 200m
        memory: 512Mi
      limits:
        memory: 2Gi
```

*Setting tolerations replaces the defaults, so list the control plane toleration again along with your own.*

The `resources` block matters on busy nodes. If the collector is starved of CPU, it falls behind, the kubelet rotates files underneath it, and lines are lost before they are read. Size the requests from collector CPU on your busiest nodes at peak traffic.

#### A quick coverage check

```bash
oc get pods -n openshift-logging --no-headers -o custom-columns=NAME:.metadata.name,NODE:.spec.nodeName | awk '/^collector-/ {print $2}' | sort > /tmp/with-collector.txt
oc get nodes --no-headers | awk '{print $1}' | sort > /tmp/all-nodes.txt
comm -13 /tmp/with-collector.txt /tmp/all-nodes.txt
```

*Prints nodes that have no collector pod. An empty result is what you want.*

```plaintext
worker-12.ocp.example.in
worker-13.ocp.example.in
worker-14.ocp.example.in
```

---

## 7. Nitya's Incident, Replayed Properly

A week after the sale, Nitya fixed collection in one afternoon.

1. **Find silent nodes:** the coverage check showed worker-12, 13 and 14, the three batch nodes with the `dedicated=batch` taint.
2. **Add tolerations:** the `spec.collector.tolerations` block above, applied with `oc apply`. The DaemonSet went to 17 of 17.
3. **Find silent apps:** `oc logs deploy/invoice -n billing` printed only the startup banner. The app wrote everything else to `/opt/app/logs/app.log` inside the container.
4. **Send app logs to stdout:** the quick fix was a symlink in the image so the file path points at the container's stdout. The proper fix, a console appender in the logging config, followed in the next sprint.
5. **Size the collector:** requests were raised after collector pods on the busiest node showed steady high CPU during a load test.
6. **Prove it:** a test pod on every node printed a unique ID, and Nitya searched for each ID in the log store. All 17 came back.

```dockerfile
FROM registry.access.redhat.com/ubi9/openjdk-21-runtime:1.21
USER 0
RUN mkdir -p /opt/app/logs && ln -sf /dev/stdout /opt/app/logs/app.log
USER 185
COPY --chown=185:0 target/invoice.jar /deployments/invoice.jar
```

*Anything the app writes to app.log now goes to stdout, where CRI-O and the collector can see it.*

> 💡 **What changed**
> 
> The log store, the dashboards and the queries stayed the same. Nitya changed only collection: every node got a collector pod and every app wrote to stdout. During the next sale, a timeout in the invoice service showed up in search within seconds, and the on call engineer fixed it in 9 minutes.

---

## 8. Common Myths

**✅ Pros**

- Reality: oc logs reads the node files of running pods only; a central collector is the only copy that survives the pod.
- Reality: healthy collector pods prove nothing about coverage; compare pods with nodes.
- Reality: audit logs are collected only when a pipeline asks for them.
- Reality: logs written to files inside a container are invisible to the collector.

**❌ Cons**

- Myth: oc logs is enough, so a collector is optional.
- Myth: if the collector DaemonSet is green, every node is covered.
- Myth: OpenShift Logging stores audit logs automatically.
- Myth: the collector reads any file an app writes to.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing logs to a file in the container | The collector never sees them and they vanish with the pod | Log to stdout and stderr |
| Custom taints without collector tolerations | Whole nodes go silent with no alert | Add tolerations and compare pod count with node count |
| Forgetting the cluster roles | The forwarder reports it is not authorised and nothing is collected | Bind collect-* roles to the service account |
| Using Logging 5 YAML on Logging 6 | Old API fields are rejected | Use observability.openshift.io/v1 and spec.serviceAccount |
| Tiny collector resources on busy nodes | Files rotate before they are read and lines are lost | Size requests from peak load |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How are container logs collected in OpenShift? | CRI-O writes stdout to /var/log/pods, a Vector DaemonSet tails the files and adds metadata |
| What are the built in inputs? | application, infrastructure, audit; plus custom inputs and receivers |
| Why might logs from some nodes be missing? | Taints without tolerations, collector lag, rotation, files inside containers |
| What does the collector need to run? | A service account with collect-* cluster roles and a ClusterLogForwarder |
| Are audit logs collected by default? | No; an audit input in a pipeline and the collect-audit-logs role are needed |

#### A weak answer and a strong one

> OpenShift has a logging operator that collects all the logs automatically and shows them in the console.

> In Logging 6, a ClusterLogForwarder tells the operator to run a Vector collector as a DaemonSet. Each pod tails /var/log/pods, reads the journal and, if asked, the audit files, adds Kubernetes metadata and sends lines to outputs like LokiStack or Splunk. Nothing is collected unless a pipeline names the input. I once found three tainted nodes with no collector pod by comparing the DaemonSet count with the node count.

The strong answer names the moving parts, says collection is opt in per input, and ends with a real problem the candidate solved.

---

## 11. Try This Today

You can see the raw material of log collection for free in about 30 minutes.

- **Get a cluster:** use the free Red Hat Developer Sandbox, or install OpenShift Local on your laptop with a free Red Hat developer account.
- **Two kinds of logger:** run `oc run talker --image=registry.access.redhat.com/ubi9/ubi-minimal -- sh -c 'while true; do echo hello-$RANDOM; sleep 5; done'`, then a second pod that writes the same thing to `/tmp/app.log` instead.
- **Compare:** run `oc logs` on both pods. Only the first shows anything. That is what the collector would see too.
- **On OpenShift Local:** run `oc debug node/crc -- chroot /host ls /var/log/pods` and `tail` the talker's 0.log to see the CRI format with stdout and F.

---

## 12. Key Takeaways

- Collection reads logs on every node and ships them out before rotation or pod deletion destroys them.
- Container logs sit in /var/log/pods, node logs in the journal, and audit logs in their own files.
- In Logging 6, a ClusterLogForwarder with a service account drives a Vector DaemonSet.
- Nothing is collected unless a pipeline names the input, and audit is never on by default.
- Compare collector pods with nodes, add tolerations for custom taints, and keep apps logging to stdout.
- Next up is **Log storage**, which covers where collected logs are kept, how LokiStack stores them in object storage and how to set retention.
