# Log forwarding

*OpenShift › Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-log-forwarding

Ved was a DevOps engineer at a stock broking firm in Mumbai with about 1.2 million active traders. Its order routing platform ran on two OpenShift clusters, and all logs went into the in cluster LokiStack with 7 days of retention. Developers loved it. Nobody had asked for anything older than a week.

Then the annual audit arrived. The auditor asked a simple question: who changed the `order-router` ConfigMap on 14 July, four months earlier, just before a 9 minute order outage? The LokiStack had nothing older than 7 days, and the API audit files on the control plane nodes had long since rotated away. Ved could not answer, and the audit report got a finding. In the same week the fraud team complained that their copy of the orders logs, pulled by a cron job running `oc logs` every 10 minutes, kept missing lines whenever a pod restarted.

Both problems had the same fix: send the right logs to the right place outside the cluster, continuously, with nothing in between that could forget. That is **log forwarding**.

![Map of this topic. A black header node reads Log forwarding and points to six parts. What forwarding is: logs leave the cluster. Inputs, outputs and pipelines: the building blocks. Permissions first: service account and roles. Building the forwarder: Splunk, Kafka and LokiStack. Checking it works: status, logs and a search. Interview questions: what they really ask.](../images/openshift-log-forwarding/1796023483638-132995091.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Log Forwarding Is

> 💡 **In one line**
> 
> Log forwarding is OpenShift Logging's way of sending selected application, infrastructure and audit logs from the node collectors to one or more destinations, inside or outside the cluster, all declared in a single ClusterLogForwarder resource.

In Logging 6, the `ClusterLogForwarder` in the `observability.openshift.io/v1` API is the only thing you configure. The Red Hat OpenShift Logging Operator reads it and runs Vector collectors on every node that send each log to the outputs you named. There is no default destination: if a log type is not in any pipeline, it is not collected at all.

Teams forward logs for a handful of reasons: a security team that owns a SIEM such as Splunk, a retention requirement far longer than the cluster store keeps, a central log platform shared by many clusters, or another team that wants a live stream of certain logs through Kafka.

---

## 2. Inputs, Outputs, Pipelines and Filters

![Log forwarding building blocks from top to bottom. Inputs: application, infrastructure and audit logs. Filters: drop, prune and add labels. Pipelines, highlighted in yellow, join inputs to outputs. Outputs, in black: LokiStack, Splunk and Kafka.](../images/openshift-log-forwarding/1796023484346-792081911.png)

*Inputs pick logs, filters change them, pipelines connect them to outputs.*

- **Inputs:** the three built in names are `application` (pods in user namespaces), `infrastructure` (pods in openshift and kube namespaces plus node journal logs) and `audit` (API server audit logs and node auditd logs). You can also define custom inputs, for example only one namespace.
- **Outputs:** destinations with their URL, credentials and TLS settings.
- **Filters:** optional steps such as `drop`, `prune` and `openshiftLabels` that run on the node before sending.
- **Pipelines:** each one lists `inputRefs`, optional `filterRefs` and `outputRefs`. One input can feed several pipelines, and one pipeline can feed several outputs.

| Output type | Typical destination | Notes |
|---|---|---|
| lokiStack | The LokiStack inside the cluster | Uses the service account token and service CA |
| splunk | Splunk HTTP Event Collector, port 8088 by default | Token kept in a Secret |
| kafka | A Kafka topic for other teams to consume | TLS or SASL authentication |
| cloudwatch | Amazon CloudWatch Logs | Access keys or an IAM role |
| syslog | A syslog server or SIEM collector | RFC3164 or RFC5424 over TCP, UDP or TLS |
| http, elasticsearch, loki, azureMonitor, googleCloudLogging, otlp | Other platforms and generic endpoints | Check the support level of otlp for your Logging version |

---

## 3. Permissions First

A forwarder runs with a service account you name in `spec.serviceAccount`. That account needs a cluster role for every log type it collects, and the write role if it sends to LokiStack. Ved set this up once per cluster.

```bash
oc create serviceaccount logging-collector -n openshift-logging
oc adm policy add-cluster-role-to-user collect-application-logs -z logging-collector -n openshift-logging
oc adm policy add-cluster-role-to-user collect-infrastructure-logs -z logging-collector -n openshift-logging
oc adm policy add-cluster-role-to-user collect-audit-logs -z logging-collector -n openshift-logging
oc adm policy add-cluster-role-to-user logging-collector-logs-writer -z logging-collector -n openshift-logging
```

*One service account, three collect roles and the LokiStack write role.*

Then the credentials for the outside systems go into Secrets in the same namespace. The certificate files here are the ones the Splunk and Kafka teams gave Ved.

```bash
#!/usr/bin/env bash
set -euo pipefail
ns=openshift-logging
oc create secret generic splunk-hec-token -n "$ns" --from-literal=hecToken="$SPLUNK_HEC_TOKEN"
oc create secret generic splunk-ca -n "$ns" --from-file=ca-bundle.crt=./splunk-ca.pem
oc create secret generic kafka-mtls -n "$ns" \
  --from-file=ca.crt=./kafka-ca.pem \
  --from-file=tls.crt=./ocp-logs-client.pem \
  --from-file=tls.key=./ocp-logs-client-key.pem
```

*secrets.sh: the Splunk HEC token and CA, and a client certificate for Kafka mutual TLS.*

> **Note**
> 
> Never paste a HEC token straight into the ClusterLogForwarder YAML. Outputs only point at Secrets, so the YAML can live safely in Git and be applied by Argo CD.

---

## 4. Building Ved's Forwarder

Ved needed three routes: audit logs to the security team's Splunk for two years, the `orders` namespace to a Kafka topic for the fraud team, and application plus infrastructure logs to the LokiStack as before. One ClusterLogForwarder does all of it.

```yaml
apiVersion: observability.openshift.io/v1
kind: ClusterLogForwarder
metadata:
  name: collector
  namespace: openshift-logging
spec:
  serviceAccount:
    name: logging-collector
  inputs:
    - name: orders-app
      type: application
      application:
        includes:
          - namespace: orders
  filters:
    - name: add-cluster-name
      type: openshiftLabels
      openshiftLabels:
        cluster: prod-mumbai-1
  outputs:
    - name: default-lokistack
      type: lokiStack
      lokiStack:
        target:
          name: logging-loki
          namespace: openshift-logging
        authentication:
          token:
            from: serviceAccount
      tls:
        ca:
          key: service-ca.crt
          configMapName: openshift-service-ca.crt
    - name: splunk-audit
      type: splunk
      splunk:
        url: https://splunk-hec.sec.example.com:8088
        index: ocp_audit
        authentication:
          token:
            secretName: splunk-hec-token
            key: hecToken
        tuning:
          deliveryMode: AtLeastOnce
      tls:
        ca:
          secretName: splunk-ca
          key: ca-bundle.crt
    - name: kafka-orders
      type: kafka
      kafka:
        url: tls://kafka-bootstrap.data.example.com:9093
        topic: orders-logs
      tls:
        ca:
          secretName: kafka-mtls
          key: ca.crt
        certificate:
          secretName: kafka-mtls
          key: tls.crt
        key:
          secretName: kafka-mtls
          key: tls.key
  pipelines:
    - name: everything-to-loki
      inputRefs:
        - application
        - infrastructure
      outputRefs:
        - default-lokistack
    - name: audit-to-splunk
      inputRefs:
        - audit
      filterRefs:
        - add-cluster-name
      outputRefs:
        - splunk-audit
    - name: orders-to-kafka
      inputRefs:
        - orders-app
      filterRefs:
        - add-cluster-name
      outputRefs:
        - kafka-orders
```

*clf.yaml: one custom input, one filter, three outputs and three pipelines.*

- **orders-app input:** a custom application input that includes only the `orders` namespace. The built in `application` input still sends every namespace to LokiStack.
- **add-cluster-name filter:** adds `cluster: prod-mumbai-1` under `openshift.labels` on each record, so Splunk and Kafka users can tell the two clusters apart.
- **splunk-audit output:** the HEC URL, the index, a token from a Secret, the Splunk CA, and `AtLeastOnce` delivery so audit events survive a collector restart.
- **kafka-orders output:** a TLS bootstrap address, the topic name and a client certificate for mutual TLS.

---

## 5. How the Routing Works

![Routing in Ved's forwarder, three rows. Row one: the audit input, API and node audit logs, goes through the audit-to-splunk pipeline, highlighted in yellow, which adds a cluster label, to Splunk HEC, kept for two years. Row two: the orders-app input, orders namespace only, goes through the orders-to-kafka pipeline, which adds a cluster label, to a Kafka topic the fraud team reads. Row three: application and infrastructure logs from every namespace and node go through the everything-to-loki pipeline with no filters to the LokiStack, kept for 7 days.](../images/openshift-log-forwarding/1796023485085-401620335.png)

*Each pipeline is an independent route. The same log can travel more than one route.*

A few rules decide what happens to each log line.

- An orders pod's log matches both the built in `application` input and the custom `orders-app` input, so it goes to LokiStack *and* Kafka.
- Audit logs go only to Splunk here. They are not in the LokiStack pipeline, so developers cannot search them in the console.
- Filters in a pipeline apply only to that pipeline. LokiStack records do not get the extra cluster label.
- Each output has its own buffer. If Kafka is slow, Splunk and LokiStack keep flowing.

---

## 6. Checking That It Works

First ask the operator whether it accepted the forwarder. On Ved's cluster, after applying it, the conditions looked like this; the exact list can vary by Logging version.

```bash
oc apply -f clf.yaml
oc get clusterlogforwarder collector -n openshift-logging -o jsonpath='{range .status.conditions[*]}{.type}{"\t"}{.status}{"\n"}{end}'
```

*Apply the forwarder, then print each status condition and whether it is true.*

```plaintext
observability.openshift.io/Authorized	True
observability.openshift.io/Valid	True
Ready	True
```

If *Authorized* is False, the service account is missing a collect role for one of the inputs. If *Valid* is False, an output, input or pipeline has a problem, and the status lists which one under its own conditions. Next, make sure the collectors restarted with the new config and are not complaining.

```bash
oc rollout status daemonset/collector -n openshift-logging
oc logs daemonset/collector -n openshift-logging --tail=200 | grep -E 'ERROR|WARN' | tail -3
```

*Wait for the rollout, then look for errors in one collector pod.*

```plaintext
daemon set "collector" successfully rolled out
```

No warnings is the answer you want. Finally, check from the destination side. In Splunk, a search such as `index=ocp_audit objectRef.resource=configmaps verb=update` should return fresh events within a minute or two, and the fraud team should see messages arriving on the `orders-logs` topic.

> 💡 **Test the failure, not just the happy path**
> 
> Block the Splunk endpoint for five minutes with a temporary network policy or a firewall rule on a test cluster, then open it again. With AtLeastOnce delivery the backlog should arrive afterwards. Knowing that before an auditor asks is worth far more than a green Ready condition.

---

## 7. Ved's Audit, Replayed Properly

1. **List the consumers:** security needs audit logs for two years, the fraud team needs orders logs live, and developers need a week of everything.
2. **Grant permissions:** one service account with the three collect roles and the LokiStack writer role.
3. **Store credentials:** HEC token, Splunk CA and Kafka client certificate in Secrets, never in the YAML.
4. **Write one forwarder:** a custom orders input, a cluster label filter, three outputs and three pipelines, kept in Git.
5. **Verify:** Ready conditions, a clean collector rollout, and a test search in Splunk and a test consumer on Kafka.
6. **Retire the hacks:** deleted the `oc logs` cron job once the fraud team confirmed the Kafka stream had no gaps.

At the next audit, the auditor picked a random date from six weeks earlier and asked who had scaled the order router. Ved ran one Splunk search and had the username, the time and the source IP in four minutes. The finding was closed, and the fraud team stopped losing lines on pod restarts because the collectors read log files on the node directly instead of calling `oc logs`.

---

## 8. Common Myths

**✅ Pros**

- Reality: in Logging 6 there is no default output; a log type not named in a pipeline is not collected.
- Reality: one forwarder can send the same log to several outputs through separate pipelines.
- Reality: audit logs often contain sensitive data, so send them only to systems with strict access.
- Reality: forwarding needs the right collect roles on the service account, or nothing is sent.

**❌ Cons**

- Myth: OpenShift forwards all logs somewhere by default.
- Myth: each destination needs its own forwarder and its own set of collectors.
- Myth: audit logs are harmless and can go to any shared log platform.
- Myth: if the YAML applies without an error, logs must be flowing.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting collect-audit-logs | Authorized is False and nothing is forwarded | Grant a collect role for every input type |
| Putting tokens in the YAML | Secrets end up in Git and in reviews | Reference Secrets from each output |
| Using insecureSkipVerify to get it working | Logs can be intercepted in transit | Add the destination's CA to a Secret |
| Relying on oc logs cron jobs | Lines are lost when pods restart or rotate | Forward from the node collectors |
| Keeping audit logs only in the cluster | No history when an auditor asks months later | Forward audit logs to long term storage |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you forward logs in OpenShift Logging 6? | ClusterLogForwarder, service account, inputs, outputs, pipelines |
| How do you send only one namespace somewhere? | A custom application input with includes on the namespace |
| How do you keep credentials safe? | Secrets referenced by outputs, TLS with a proper CA |
| How do you know forwarding works? | Status conditions, collector logs, a search at the destination |
| How do you avoid losing logs during an outage? | AtLeastOnce delivery, per output buffers, testing an outage |

#### A weak answer and a strong one

> We use Fluentd to send logs to Elasticsearch. You configure it in a ConfigMap.

> In Logging 6 I write one ClusterLogForwarder with a service account that has the collect roles. We send audit logs to Splunk HEC for two years with AtLeastOnce delivery, the orders namespace to Kafka through a custom input, and everything else to LokiStack. I check the Authorized, Valid and Ready conditions and confirm with a search in Splunk. It closed an audit finding for us.

The weak answer describes a stack that Logging 6 no longer ships. The strong one names the current API, shows routing and security choices, and proves it was verified.

---

## 11. Try This Today

You can practise forwarding for free in about 45 minutes.

- **Get a cluster:** use OpenShift Local on a laptop with enough memory, or a Developer Sandbox account to read the APIs.
- **Install:** the Red Hat OpenShift Logging Operator from OperatorHub, then create the service account and collect roles from section 3.
- **Run a receiver:** deploy a small syslog or HTTP receiver pod in a lab namespace and forward the `application` input of one test namespace to it.
- **Verify:** check the forwarder conditions, then read the receiver's own logs to see your app's lines arrive. Break the URL on purpose and watch the Valid condition and collector logs change.

---

## 12. Key Takeaways

- Log forwarding sends chosen logs from node collectors to destinations, all declared in one ClusterLogForwarder.
- Inputs pick logs, filters change them, pipelines connect them to outputs, and one log can follow several routes.
- The service account needs a collect role per log type, and credentials belong in Secrets.
- Audit logs need long term storage outside the cluster with strict access.
- Check status conditions, collector logs and the destination itself before calling it done.
- Next up is **Log collection**, which looks closely at how the collectors find and read logs on each node.
