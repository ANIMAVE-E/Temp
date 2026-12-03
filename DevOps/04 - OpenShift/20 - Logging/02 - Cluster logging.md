# Cluster logging

*OpenShift › Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cluster-logging

Rehan ran the OpenShift platform for an insurance company in Chennai. Nine worker nodes, 140 services for claims and policy processing, and about 70 GB of logs a day. Logs went to the old Logging 5 stack: Elasticsearch on three dedicated nodes with 64 GB of RAM each, costing around ₹2.4 lakh a month, and Kibana that took 40 seconds to load a single search.

At 2 AM one Sunday the Elasticsearch disks crossed their flood stage watermark. The indices went read only and five hours of claims logs were never stored. On Monday the compliance team asked for exactly those logs. Rehan had no answer, and the old stack was heading out of support anyway. The plan was clear: rebuild cluster logging on Logging 6, properly, and make sure it could not quietly lose data again.

![Map of this topic. A black header node, Cluster logging, points to six parts in a dashed box. Install the operators, Loki and Logging. Storage and LokiStack: the S3 Secret, size and retention. Collector and forwarder: roles, pipelines and filters. Console and access: the UIPlugin and reader roles. When logs go missing, a checking order. And interview questions, what they really ask.](../images/openshift-cluster-logging/1796023526936-959846711.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cluster Logging Means in Practice

> 💡 **In one line**
> 
> Cluster logging is the job of installing and running the logging stack for a whole OpenShift cluster: the operators, a sized LokiStack on object storage, a collector with the right permissions, a ClusterLogForwarder that routes every log type, and access rules for who can read what.

The previous lesson explained the pieces. This one builds them, in the order that works, with the YAML a platform engineer actually applies. Everything here uses Logging 6 APIs. You need cluster admin rights, an S3 compatible bucket, and a default storage class for the Loki pods' persistent volumes.

---

## 2. The Build Order

![Six setup steps in two rows. First row: step 1, operators: Loki, Logging and COO, the Cluster Observability Operator. Step 2, storage: a bucket and a Secret. Step 3, the LokiStack with its size and retention, highlighted in yellow. Second row: step 4, the collector service account with its roles bound. Step 5, the forwarder with pipelines and outputs, highlighted in yellow. Step 6, in black, the UIPlugin that adds Observe, Logs.](../images/openshift-cluster-logging/1796023527848-969182153.png)

*Storage first, then the collector. A forwarder pointing at a store that does not exist yet just fails.*

1. Install the Loki Operator and the Red Hat OpenShift Logging Operator, plus the Cluster Observability Operator for the console view.
2. Create the object storage bucket and a Secret that holds its details.
3. Create the LokiStack with a size that matches your daily log volume and a retention period.
4. Create the collector service account and bind its cluster roles.
5. Create the ClusterLogForwarder with pipelines for each log type.
6. Create the logging UIPlugin, give people reader roles, and test with a known log line.

---

## 3. Installing the Operators with YAML

You can click through OperatorHub, but YAML is repeatable and goes into Git. First check which channels your catalog offers:

```bash
oc get packagemanifest cluster-logging -n openshift-marketplace \
  -o jsonpath='{.status.channels[*].name}{"\n"}'
```

```plaintext
stable-6.1 stable-6.2
```

That output is from Rehan's cluster; yours lists the channels your OpenShift version supports. Use the same channel for both operators.

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: openshift-operators-redhat
  labels:
    openshift.io/cluster-monitoring: "true"
---
apiVersion: operators.coreos.com/v1
kind: OperatorGroup
metadata:
  name: openshift-operators-redhat
  namespace: openshift-operators-redhat
spec: {}
---
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: loki-operator
  namespace: openshift-operators-redhat
spec:
  channel: stable-6.2
  name: loki-operator
  source: redhat-operators
  sourceNamespace: openshift-marketplace
---
apiVersion: v1
kind: Namespace
metadata:
  name: openshift-logging
  labels:
    openshift.io/cluster-monitoring: "true"
---
apiVersion: operators.coreos.com/v1
kind: OperatorGroup
metadata:
  name: cluster-logging
  namespace: openshift-logging
spec:
  upgradeStrategy: Default
---
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: cluster-logging
  namespace: openshift-logging
spec:
  channel: stable-6.2
  name: cluster-logging
  source: redhat-operators
  sourceNamespace: openshift-marketplace
```

*The cluster-monitoring label lets the platform Prometheus scrape the operators' metrics. The empty OperatorGroup spec makes the Loki Operator watch all namespaces.*

Install the Cluster Observability Operator the same way from the `redhat-operators` catalog, then wait until `oc get csv -n openshift-logging` shows the phase *Succeeded*.

---

## 4. Object Storage and the LokiStack

Loki keeps log chunks and indexes in object storage. On AWS, create a private bucket in the same region as the cluster, then store its details in a Secret with the key names the Loki Operator expects:

```bash
oc create secret generic logging-loki-s3 -n openshift-logging \
  --from-literal=bucketnames=insurex-ocp-logs \
  --from-literal=endpoint=https://s3.ap-south-1.amazonaws.com \
  --from-literal=region=ap-south-1 \
  --from-literal=access_key_id="${AWS_ACCESS_KEY_ID}" \
  --from-literal=access_key_secret="${AWS_SECRET_ACCESS_KEY}"
```

*The keys must be spelled exactly like this. The values come from environment variables, never typed into shell history.*

Next, pick a size. Red Hat publishes fixed LokiStack sizes; these are the ingestion limits in its sizing table at the time of writing, so check the table for your version.

| Size | Roughly handles | Use it for |
|---|---|---|
| 1x.demo | Not for production, no replication | Labs and learning only |
| 1x.pico | Up to about 50 GB a day | Small clusters and edge sites |
| 1x.extra-small | Up to about 100 GB a day | A typical single team or mid sized cluster |
| 1x.small | Up to about 500 GB a day | Busy shared production clusters |
| 1x.medium | Up to about 2 TB a day | Very large clusters |

Rehan's 70 GB a day fits `1x.extra-small` with room to grow.

```yaml
apiVersion: loki.grafana.com/v1
kind: LokiStack
metadata:
  name: logging-loki
  namespace: openshift-logging
spec:
  size: 1x.extra-small
  storage:
    schemas:
      - version: v13
        effectiveDate: "2026-11-01"
    secret:
      name: logging-loki-s3
      type: s3
  storageClassName: gp3-csi
  tenants:
    mode: openshift-logging
  limits:
    global:
      retention:
        days: 30
```

*tenants.mode openshift-logging splits data into application, infrastructure and audit tenants and enforces OpenShift permissions on reads.*

- **schemas:** the storage schema version and the date it starts. Use v13 for a new stack and never edit an existing entry; you only ever add newer ones.
- **storageClassName:** used for the persistent volumes of ingesters, the compactor and the index gateway. `gp3-csi` is the usual class on AWS.
- **retention:** logs older than 30 days are deleted by the compactor. You can also set different retention per tenant under `limits.tenants`.

---

## 5. The Collector and the ClusterLogForwarder

In Logging 6 the collector has no permissions by default. You create its service account and grant exactly the log types it should collect, plus the right to write to LokiStack.

```bash
oc create serviceaccount collector -n openshift-logging
for role in collect-application-logs collect-infrastructure-logs collect-audit-logs logging-collector-logs-writer; do
  oc adm policy add-cluster-role-to-user "$role" -z collector -n openshift-logging
done
oc create secret generic splunk-hec -n openshift-logging --from-literal=hecToken="${SPLUNK_HEC_TOKEN}"
```

*Three collect roles, one for each log type, and the writer role for LokiStack. The last line stores the Splunk token used for audit logs.*

Rehan's forwarder sends application and infrastructure logs to LokiStack, joins Java stack traces into single entries, and sends audit logs only to the security team's Splunk:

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
    - name: security-splunk
      type: splunk
      splunk:
        url: https://splunk-hec.corp.internal:8088
        index: ocp-audit
        authentication:
          token:
            key: hecToken
            secretName: splunk-hec
  filters:
    - name: java-stacktraces
      type: detectMultilineException
  pipelines:
    - name: app-and-infra
      inputRefs:
        - application
        - infrastructure
      filterRefs:
        - java-stacktraces
      outputRefs:
        - default-lokistack
    - name: audit-to-splunk
      inputRefs:
        - audit
      outputRefs:
        - security-splunk
```

*Two outputs, one filter and two pipelines. The operator creates a collector DaemonSet named after this resource.*

- **detectMultilineException:** a Java exception is 40 lines of text. Without this filter each line becomes a separate log entry, and searching for the cause becomes painful.
- **Separate audit pipeline:** audit data never lands in the shared LokiStack, so developers with application read access can never see it.

---

## 6. Console View, Reader Access and a First Test

Turn on the console view with one small resource from the Cluster Observability Operator:

```yaml
apiVersion: observability.openshift.io/v1alpha1
kind: UIPlugin
metadata:
  name: logging
spec:
  type: Logging
  logging:
    lokiStack:
      name: logging-loki
```

*After a browser refresh, Observe, Logs appears in the console.*

Reading logs follows OpenShift permissions. Give each team application log access in its own namespace, and give the platform team infrastructure access across the cluster:

```bash
oc adm policy add-role-to-group cluster-logging-application-view claims-devs -n claims
oc adm policy add-cluster-role-to-group cluster-logging-infrastructure-view platform-sre
```

Now prove the whole path works with a log line you control:

```bash
oc new-project log-test
oc run hello --image=registry.access.redhat.com/ubi9/ubi-minimal --restart=Never -- \
  /bin/sh -c 'for i in 1 2 3; do echo "hello from log-test $i"; sleep 1; done'
oc get pods -n openshift-logging
```

*Within about a minute, search {kubernetes_namespace_name="log-test"} in Observe, Logs and the three lines should appear.*

On Rehan's cluster the pod list looked like this, trimmed to one pod per component; your names will differ:

```plaintext
NAME                                          READY   STATUS    RESTARTS   AGE
cluster-logging-operator-7f9c6d8b5d-2xk9p     1/1     Running   0          3h
collector-4kq7n                               1/1     Running   0          41m
logging-loki-compactor-0                      1/1     Running   0          52m
logging-loki-distributor-6b8d9f7c4-hk2lp      1/1     Running   0          52m
logging-loki-gateway-5c7d8b6f9-q4m8r          2/2     Running   0          52m
logging-loki-index-gateway-0                  1/1     Running   0          52m
logging-loki-ingester-0                       1/1     Running   0          52m
logging-loki-querier-7d9f8c5b6-t7x2v          1/1     Running   0          52m
logging-loki-query-frontend-6f8b7d9c5-w3n6k   1/1     Running   0          52m
```

---

## 7. When Logs Do Not Show Up

Missing logs are the most common logging ticket. Check in the same order every time, from the node to the reader.

![Troubleshooting order, top to bottom. First: are collector pods ready on every node? Second, highlighted in yellow: are the forwarder conditions Authorized and Valid true? Third: is the LokiStack Ready and is its storage Secret correct? Fourth: does the reader have a role for that log type? At the bottom, in black: logs visible in Observe, Logs.](../images/openshift-cluster-logging/1796023528519-556535424.png)

*Node to reader. Most problems are in the second box.*

```bash
oc get clusterlogforwarder collector -n openshift-logging \
  -o jsonpath='{range .status.conditions[*]}{.type}={.status}: {.message}{"\n"}{end}'
oc get lokistack logging-loki -n openshift-logging \
  -o jsonpath='{range .status.conditions[*]}{.type}={.status}{"\n"}{end}'
oc logs ds/collector -n openshift-logging --tail=200 | grep -iE 'error|warn' | tail -5
```

*Forwarder conditions first, then LokiStack health, then recent collector errors.*

Here is what Rehan saw during a test where the audit role had not been bound yet; the exact message wording can vary by version:

```plaintext
observability.openshift.io/Authorized=False: insufficient permissions on service account, not authorized to collect ["audit"] logs
Ready=True
```

The forwarder refuses to roll out until the service account has every role its pipelines need. Binding `collect-audit-logs` fixed it within a minute.

---

## 8. Rehan's Migration, Done Properly

1. **Measure first:** about 70 GB of logs a day, so `1x.extra-small` with 30 days of retention.
2. **Run both stacks:** for two weeks, the old stack and the new LokiStack received the same logs while teams learned LogQL.
3. **Lock down audit:** audit logs went only to Splunk, with 1 year retention as the compliance team required.
4. **Watch the pipeline:** alerts on collector errors and LokiStack readiness, so a broken pipeline pages someone before data is lost.
5. **Retire the old stack:** the three Elasticsearch nodes were removed, saving most of the ₹2.4 lakh a month.

> 💡 **What changed**
> 
> Storage moved from disks that could fill up at 2 AM to an S3 bucket that does not run out, and retention became a setting instead of a cleanup script. Searches that took 40 seconds in Kibana now came back in a few seconds, and the compliance team got their audit trail from Splunk on the same day they asked.

---

## 9. Myths and Mistakes

#### Common myths

**✅ Pros**

- Reality: Logging 6 needs explicit roles; nothing is collected without them.
- Reality: retention is a LokiStack setting, enforced by the compactor.
- Reality: Loki stores its data in object storage, so local disks hold only working data.
- Reality: pick the LokiStack size from daily log volume, not from node count.

**❌ Cons**

- Myth: installing the operator is enough to start collecting logs.
- Myth: you need a cron job to delete old logs.
- Myth: Loki needs huge local disks like Elasticsearch did.
- Myth: bigger clusters always need 1x.medium.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Wrong key names in the S3 Secret | LokiStack stays not ready | Use bucketnames, endpoint, region, access_key_id, access_key_secret |
| Using 1x.demo in production | No replication, data loss when a pod dies | Start at 1x.pico or larger |
| Editing an existing schema entry | Old logs become unreadable | Add a new schema entry with a future date |
| Missing collect roles | Forwarder not authorized, nothing shipped | Bind one collect role per log type you use |
| Mixing audit into the shared store | Sensitive data visible to many | Give audit its own restricted output |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Walk me through setting up logging on OpenShift. | Operators, storage Secret, LokiStack, service account roles, ClusterLogForwarder, UIPlugin, test |
| How do you size a LokiStack? | Daily ingestion volume against the published sizes, plus growth |
| How is retention handled? | limits.global.retention.days or per tenant, applied by the compactor |
| Logs stopped arriving. What do you check? | Collector pods, forwarder conditions, LokiStack status, reader roles |
| How do you keep audit logs separate? | Separate pipeline and output, collect-audit-logs role, restricted access |

#### A weak answer and a strong one

> I install the logging operator from OperatorHub and it starts collecting logs.

> I install the Loki and Logging operators on the same channel, create an S3 Secret and a LokiStack sized from our daily volume, 1x.extra-small for about 70 GB a day, with 30 days retention. Then a collector service account with only the collect roles we need plus the writer role, and a ClusterLogForwarder that sends application and infrastructure logs to LokiStack and audit logs to Splunk. I verify with a test pod, and alert on the forwarder and LokiStack conditions.

---

## 11. Try This Today

- **Lab cluster:** OpenShift Local on a laptop with 32 GB of RAM can run a `1x.demo` LokiStack. For object storage, run MinIO in the cluster as a free S3 compatible bucket.
- **Practise the YAML:** even without a cluster, write the LokiStack and ClusterLogForwarder from this lesson for your own app and check them with `yamllint`.
- **Read the schema:** on any cluster with the operators installed, run `oc explain lokistack.spec.limits` and `oc explain clusterlogforwarder.spec.filters` to see every option.

---

## 12. Key Takeaways

- Build in order: operators, object storage, LokiStack, collector roles, ClusterLogForwarder, UIPlugin.
- Size the LokiStack from daily log volume and set retention in its limits.
- The collector needs a service account with one collect role per log type plus the writer role.
- Keep audit logs in their own pipeline and restricted output.
- When logs go missing, check collector pods, forwarder conditions, LokiStack status and reader roles, in that order.
- Next up is **Application logs**, which shows how to make your own services write logs that are easy to search, filter and alert on in this stack.
