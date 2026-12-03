# Log troubleshooting

*OpenShift › Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-log-troubleshooting

Harsh was a platform engineer at a health insurance company in Pune. The company ran its claims system on an OpenShift 4.18 cluster with 24 worker nodes, and logs went through Red Hat OpenShift Logging into a LokiStack on S3. One Tuesday at 3 PM the claims team raised a P1. A payout of ₹4.2 lakh had failed for a hospital in Nashik, an internal auditor wanted the exact log lines, and the Logs page in the console showed nothing from the `claims-api` namespace after 11:40 AM.

Harsh did what most people do under pressure. Restart the collector pods. Wait. Refresh the console. Restart the Loki pods. Wait again. Ninety minutes went by, three senior people were on the call, and nobody could say where the log lines had gone. The answer, when it came, was sitting in plain text in the collector logs: Loki was rejecting writes with HTTP 429 because a marketing campaign had tripled claim traffic since late morning.

The real lesson was not about Loki. It was that a log line travels through five or six hops, and each hop can be checked in under a minute if you walk them in order. This topic teaches that walk.

![Map of this topic. A black header node, Log troubleshooting, points to a dashed box with six parts. The log path: pod to console, hop by hop. Loki side: limits, 429s and retention. Source checks: oc logs and node files. Reading side: console plugin and roles. Collector and forwarder: Vector pods and status. Interview questions: what they really ask.](../images/openshift-log-troubleshooting/1796023158936-150781398.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Log Troubleshooting Means on OpenShift

> 💡 **In one line**
> 
> Log troubleshooting on OpenShift is finding the exact hop where a log line stops on its way from a container's stdout to the Logs page in the console, using oc commands, resource status and component logs, and then fixing that hop.

People use the phrase for two problems: using logs to debug an app, and debugging the logging system itself when logs are missing, late or unreadable. This topic is about the second, because until it is solved the first cannot start.

In OpenShift Logging 6, the moving parts are the **Vector** collector that runs as a DaemonSet, the **ClusterLogForwarder** resource that configures it, the **LokiStack** that stores logs, and the **logging UI plugin** from the Cluster Observability Operator that adds the Logs page to the console. Each one has a status you can read.

---

## 2. The Path a Log Line Travels

Before running any command, picture the path. Every missing log question becomes one question: where does the line stop?

![Path of one log line, in two rows. First row from left to right: the container writes to stdout. The node file under /var/log/pods. Vector, set up by the forwarder, highlighted in yellow. Second row: the LokiStack gateway checks the tenant and token. The distributor applies limits, then ingesters write to storage, highlighted in yellow. The console Logs page, shown in black. The collector feeds the gateway.](../images/openshift-log-troubleshooting/1796023159727-460887528.png)

*A log line crosses six hops. Troubleshooting means checking them in this order.*

- **Container:** the app must write to stdout or stderr. Lines written to a file inside the container never reach the node log.
- **Node file:** CRI-O writes each container's output to `/var/log/pods/<namespace>_<pod>_<uid>/<container>/0.log` on the worker.
- **Collector:** a Vector pod on every node tails those files, adds Kubernetes metadata and sends batches to the outputs named in the ClusterLogForwarder.
- **Gateway:** the LokiStack gateway checks the service account token and routes the write to the right tenant: application, infrastructure or audit.
- **Distributor and ingesters:** the distributor enforces rate limits, and ingesters hold recent data before flushing chunks to object storage.
- **Console:** the logging UI plugin queries Loki as the logged in user, so roles decide what each person can see.

---

## 3. Start at the Source

Always prove the app is producing logs before blaming the platform. The outputs here are from an OpenShift 4.18 cluster; names and numbers on yours will differ.

```bash
oc logs deploy/claims-api -n claims-api --since=5m --timestamps | tail -3
oc get pods -n claims-api -o wide
```

*`oc logs` reads the same node file the collector reads. `-o wide` tells you which node each pod is on.*

```plaintext
2026-11-24T10:12:41.208Z {"level":"info","msg":"payout submitted","claimId":"CLM-88231"}
2026-11-24T10:12:41.733Z {"level":"error","msg":"bank gateway timeout","claimId":"CLM-88231"}
2026-11-24T10:12:42.015Z {"level":"debug","msg":"retry scheduled","attempt":1}
NAME                          READY   STATUS    RESTARTS   AGE   IP            NODE
claims-api-7c9d8b6f5d-4xkq2   1/1     Running   0          3d    10.129.4.17   worker-07
claims-api-7c9d8b6f5d-9tmw8   1/1     Running   0          3d    10.131.2.44   worker-12
```

If `oc logs` is empty, the problem is the app: it logs to a file, it crashed, or it is not running. For a container that restarted, add `--previous` to read the last run. If you need to see the raw file on the node, use a debug pod.

```bash
oc debug node/worker-07 -- chroot /host sh -c 'ls /var/log/pods | grep claims-api'
```

*Opens a temporary debug pod on the node and lists the pod log folders on the host.*

```plaintext
Starting pod/worker-07-debug-x8r2k ...
claims-api_claims-api-7c9d8b6f5d-4xkq2_5f3a9e2c-1b7d-4c1e-9a62-0d8e7b3f4c21
Removing debug pod ...
```

---

## 4. Check the Collector and the ClusterLogForwarder

If the source is fine, move to the collector. In Logging 6 the DaemonSet takes the name of the ClusterLogForwarder, which is often `collector`.

```bash
oc get pods -n openshift-logging -l app.kubernetes.io/component=collector
oc get clusterlogforwarder collector -n openshift-logging -o jsonpath='{range .status.conditions[*]}{.type}={.status} {.reason}{"\n"}{end}'
```

*Are collector pods running on every node, and does the forwarder report itself as valid and ready?*

```plaintext
NAME              READY   STATUS    RESTARTS   AGE
collector-2fjx8   1/1     Running   0          6d
collector-5lq9n   1/1     Running   0          6d
collector-8wd4t   1/1     Running   2          6d
observability.openshift.io/Authorized=True ClusterRolesExist
observability.openshift.io/Valid=True ValidationSuccess
Ready=True ReconciliationComplete
```

A count of collector pods lower than your node count usually means a taint the DaemonSet does not tolerate. An `Authorized=False` condition means the service account named in the forwarder is missing a role such as `collect-application-logs`. When that happens the operator does not deploy the collector at all, so no pods appear.

```bash
oc adm policy add-cluster-role-to-user collect-application-logs -z collector -n openshift-logging
oc adm policy add-cluster-role-to-user collect-infrastructure-logs -z collector -n openshift-logging
oc adm policy add-cluster-role-to-user logging-collector-logs-writer -z collector -n openshift-logging
```

*The roles the collector service account needs to read application and infrastructure logs and write to LokiStack.*

Next, read the collector's own logs. Vector is honest about failures. This is the command that would have saved Harsh 90 minutes.

```bash
oc logs ds/collector -n openshift-logging --since=30m | grep -E 'ERROR|WARN' | tail -3
```

```plaintext
WARN sink{component_kind="sink" component_id=output_default_lokistack_application component_type=loki}:request{request_id=48121}: vector::sinks::util::retries: Retrying after response. reason=too many requests
WARN sink{component_kind="sink" component_id=output_default_lokistack_application component_type=loki}:request{request_id=48122}: vector::sinks::util::retries: Retrying after response. reason=too many requests
WARN sink{component_kind="sink" component_id=output_default_lokistack_application component_type=loki}:request{request_id=48123}: vector::sinks::util::retries: Retrying after response. reason=too many requests
```

> **Note**
> 
> Common collector messages and what they point to: `too many requests` means Loki limits, `certificate verify failed` means a TLS or CA problem on the output, `401` or `403` means the token or writer role, and `connection refused` means the gateway is down or the output URL is wrong.

---

## 5. Check the Loki Side

Now confirm the LokiStack is healthy and find out why it is refusing writes.

```bash
oc get lokistack logging-loki -n openshift-logging -o jsonpath='{range .status.conditions[*]}{.type}={.status}{"\n"}{end}'
oc get pods -n openshift-logging -l app.kubernetes.io/instance=logging-loki
oc logs deploy/logging-loki-distributor -n openshift-logging --since=30m | grep -m1 'rate limit'
```

```plaintext
Ready=True
NAME                                           READY   STATUS    RESTARTS   AGE
logging-loki-compactor-0                       1/1     Running   0          12d
logging-loki-distributor-6d9f7c8b4-hq2lm       1/1     Running   0          12d
logging-loki-gateway-5b7c9d6f8-7kxrt           2/2     Running   0          12d
logging-loki-index-gateway-0                   1/1     Running   0          12d
logging-loki-ingester-0                        1/1     Running   0          12d
logging-loki-querier-7f8c6d5b9-zt4wn           1/1     Running   0          12d
logging-loki-query-frontend-84c9b7d6f-m2vxp    1/1     Running   0          12d
level=warn caller=manager.go:47 msg="write operation failed" details="ingestion rate limit exceeded for user application (limit: 4194304 bytes/sec) while attempting to ingest '2981' lines totaling '1048431' bytes, reduce log volume or contact your Loki administrator to see if the limit can be increased"
```

The tenant name in that message, `application`, tells you which log type is being throttled. The fix is one of two things, and usually both: raise the tenant limit in the LokiStack, and cut noise at the forwarder so you do not pay to store debug lines.

```yaml
apiVersion: loki.grafana.com/v1
kind: LokiStack
metadata:
  name: logging-loki
  namespace: openshift-logging
spec:
  size: 1x.small
  storage:
    schemas:
      - version: v13
        effectiveDate: "2024-10-25"
    secret:
      name: logging-loki-s3
      type: s3
  storageClassName: gp3-csi
  tenants:
    mode: openshift-logging
  limits:
    global:
      retention:
        days: 7
    tenants:
      application:
        ingestion:
          ingestionRate: 12
          ingestionBurstSize: 24
          perStreamRateLimit: 6
          perStreamRateLimitBurst: 12
```

*`ingestionRate` and burst sizes are in MB per second for the whole tenant; the per stream values apply to each label set. Raise them in steps and watch ingester memory.*

```yaml
apiVersion: observability.openshift.io/v1
kind: ClusterLogForwarder
metadata:
  name: collector
  namespace: openshift-logging
spec:
  serviceAccount:
    name: collector
  filters:
    - name: drop-debug
      type: drop
      drop:
        - test:
            - field: .level
              matches: "debug|trace"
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
      filterRefs:
        - drop-debug
```

*A drop filter removes debug and trace lines before they leave the node. Check with the app team first that nobody needs them.*

---

## 6. Check the Reading Side

Sometimes logs are stored perfectly and a person still sees an empty page. Three things cause this.

| What to check | Command or place | What a problem looks like |
|---|---|---|
| Logging UI plugin exists | `oc get uiplugin logging` | No Logs page under the Observe menu at all |
| Plugin points at the right LokiStack | `spec.logging.lokiStack.name` in the UIPlugin | Page loads but every query errors |
| User can read the tenant | `oc auth can-i get pods -n claims-api --as=dev1` plus the logging view role | Admin sees logs, the developer sees none |
| Time range and query | Time picker and LogQL in the console | Logs exist but the window is the last 5 minutes |
| Retention | `spec.limits.global.retention.days` | Logs older than the retention window are gone for good |

```bash
oc adm policy add-role-to-user cluster-logging-application-view dev1 -n claims-api
```

*Lets the user dev1 read application logs for the claims-api namespace through Loki.*

Once the page works, a quick LogQL query in the console proves the whole path end to end.

```plaintext
{log_type="application", kubernetes_namespace_name="claims-api"} | json | level="error"
```

*Paste into the Logs page in the console. It returns only error lines from one namespace.*

---

## 7. A Decision Flow and Harsh's Incident, Replayed

Put the hops together and you get a flow you can follow at 3 PM with an auditor waiting.

![Decision flow from top to bottom. Start, in black: logs missing in console. First question, in yellow: does oc logs show lines? If no, fix the app or pod, for example a crash or a wrong log path. If yes, next question: are collector pods healthy and is the forwarder Ready? If no, fix the forwarder status and service account roles. If yes, next question: any 429 or errors to Loki? If yes, raise LokiStack limits or drop noise with filters. If no, the final step in black: check the reading side, meaning the UIPlugin, read roles and the query.](../images/openshift-log-troubleshooting/1796023160439-861189312.png)

*Walk the questions in order. Each answer removes half of the possible causes.*

| Symptom | Most likely hop | First command |
|---|---|---|
| Nothing from one namespace | Source or a filter | `oc logs deploy/NAME -n NS` |
| Nothing from one node | Collector pod missing or tainted node | `oc get pods -n openshift-logging -o wide` |
| Nothing from anywhere | Forwarder not ready or Loki down | Forwarder and LokiStack conditions |
| Logs arrive 20 minutes late | Rate limits and retries | Collector logs, grep for too many requests |
| Admin sees logs, developer does not | Read permissions | `oc auth can-i` and the view role |

This is how the same incident goes once Harsh knows the walk. The whole thing takes about 12 minutes.

1. **Source:** `oc logs deploy/claims-api` shows fresh lines, so the app is fine.
2. **Collector:** one collector pod on each of the 27 nodes, and the forwarder is `Ready=True`.
3. **Collector logs:** hundreds of `too many requests` warnings since 11:38 AM.
4. **Loki:** the distributor confirms the application tenant hit its 4 MB per second ingestion limit.
5. **Fix:** raise the application tenant to 12 MB per second and add the debug drop filter, which removes about 40% of the volume.
6. **Verify:** the warnings stop, and the LogQL query for `CLM-88231` returns the bank gateway timeout lines. Vector had held back and kept its place in the node files, so most of the 11:40 to 3:00 gap fills in. Lines in files that had already rotated away are lost, which is why speed matters.

> 💡 **What changed**
> 
> Harsh did not learn a new tool. Harsh stopped restarting things and started asking one question at each hop: did the line get this far? Restarts destroy evidence, while status conditions and component logs point straight at the broken hop.

---

## 8. Common Myths

**✅ Pros**

- Reality: restarting the collector rarely fixes anything and can lose lines still in memory.
- Reality: an empty Logs page is often a permissions or time range issue, not lost data.
- Reality: the collector retries and buffers, so short Loki outages often fill in later.
- Reality: oc logs reads the node file directly, so it works even when the logging stack is broken.

**❌ Cons**

- Myth: when logs go missing, restart every logging pod first.
- Myth: if the console shows nothing, the logs were never collected.
- Myth: any 429 from Loki means those log lines are lost for good.
- Myth: if Loki is down, there is no way to read a pod's logs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Restarting pods before reading their logs | The error messages that explain the problem disappear | Read collector and distributor logs first, then act |
| Raising Loki limits with no ceiling | Ingesters run out of memory and crash | Raise in steps and drop noisy debug lines too |
| Logging to a file inside the container | Nothing reaches the node log, so nothing is collected | Write to stdout and stderr |
| Skipping the forwarder status | Missing roles mean no collector pods at all | Read the Authorized, Valid and Ready conditions |
| Testing only as cluster admin | Developers still see an empty page | Use `--as` and grant the logging view role |

---

## 10. Interview Questions on This Topic

This topic shows whether you debug in order or by guessing.

| Question | What a strong answer includes |
|---|---|
| Logs from one namespace are missing. How do you debug? | Walk the hops: oc logs, collector pods, forwarder conditions, collector logs, Loki, reading side |
| What does a 429 from Loki mean? | Tenant or stream rate limit hit; fix with LokiStack limits and filters; collector retries |
| Why might there be no collector pods? | Forwarder not authorized: service account missing collect roles; or invalid spec |
| Where are container logs on a node? | /var/log/pods/namespace_pod_uid/container/0.log written by CRI-O |
| A developer cannot see logs that an admin can. Why? | Loki tenancy follows OpenShift RBAC; grant cluster-logging-application-view in the namespace |

#### A weak answer and a strong one

> I would restart the logging pods and check whether Loki is running. If it still does not work I would reinstall the operator.

> I check hop by hop. First oc logs, to prove the app is writing to stdout. Then collector pods per node and the ClusterLogForwarder conditions. Then the collector's own logs, where 429s, TLS or 403 errors show up. If Loki is throttling, the distributor log names the tenant and limit, and I raise the LokiStack tenant limit and drop debug lines. Last, I check the UI plugin and the user's read role. I avoid restarts until I have read the logs.

The strong answer has an order, names real resources and errors, and explains why restarts come last.

---

## 11. Try This Today

You can practise on a free Developer Sandbox for Red Hat OpenShift for the source side, and on OpenShift Local for the full stack if your laptop has about 32 GB of RAM.

- **Source side, Sandbox:** deploy any sample app, then run `oc logs` with `--since`, `--timestamps` and `--previous` after deleting a pod.
- **Break it on purpose:** change the app to log to a file and confirm `oc logs` goes quiet.
- **Full stack, OpenShift Local:** install the Loki Operator and Red Hat OpenShift Logging, create a small LokiStack backed by MinIO, and a ClusterLogForwarder.
- **Then break it:** remove the `collect-application-logs` role from the collector service account and read the forwarder conditions. Put it back and watch the pods return.

---

## 12. Key Takeaways

- A log line crosses container, node file, collector, gateway, Loki and console. Find the hop where it stops.
- oc logs reads the node file directly, so start there to prove the app is writing.
- ClusterLogForwarder conditions and collector logs explain most failures in plain text.
- A 429 means Loki limits; raise LokiStack tenant limits in steps and drop noisy lines with filters.
- An empty Logs page can be a missing UIPlugin, a read role or just the time range.
- Next up is **Metrics**, which starts the observability module with how OpenShift collects numbers like CPU, latency and error rates, and how you query them.
