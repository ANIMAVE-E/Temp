# Application logs

*OpenShift › Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-application-logs

Zara was a platform engineer at a food delivery company in Hyderabad. The company ran its ordering system on an OpenShift cluster with 12 worker nodes, and the checkout service alone had 8 pods in the `orders-prod` namespace. One Saturday at 8:20 PM, right in the dinner rush, checkout started returning errors. For 18 minutes about 2,300 orders failed before an autoscaler event replaced the bad pods and things recovered on their own.

On Monday the checkout developers asked Zara for the logs from Saturday night. Zara ran `oc logs` and got nothing useful. The pods that failed no longer existed, the new pods had only clean logs, and two of the nodes had been drained for patching on Sunday. The only clue was a screenshot a developer had taken on a phone, showing half of a Java stack trace. The team spent two days guessing at a fix.

Zara promised that the next incident would go differently. This lesson follows the same path: where an application log actually goes, how to read it while the pod is alive, and how to keep it after the pod is gone.

![Map of this topic. A black header node reads Application logs and points to a dashed box with six parts. Where logs come from: stdout and stderr. Reading with oc logs: the flags that matter. Node log files under /var/log/pods. Collecting them with ClusterLogForwarder. Searching in Loki through Observe, then Logs. Interview questions: what they really ask.](../images/openshift-application-logs/1796023149509-155859214.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Application Logs Are on OpenShift

> 💡 **In one line**
> 
> Application logs are whatever the containers in your own projects print to stdout and stderr, which OpenShift stores as files on the node and the logging stack can collect, label and keep long after the pod is gone.

Red Hat OpenShift Logging sorts every log line into one of three types. Knowing which type you are looking at tells you who owns it and where to search.

| Log type | What it covers | Who usually reads it |
|---|---|---|
| Application | Containers in every namespace except default, kube-* and openshift-* | Developers and app support teams |
| Infrastructure | Containers in default, kube-* and openshift-* plus node journal logs | Platform and SRE teams |
| Audit | API server audit logs, node auditd logs and OVN network audit logs | Security and compliance teams |

So if a developer creates a project called `orders-prod` and deploys checkout into it, every line checkout prints is an **application log**. If the same app were deployed into a namespace starting with `openshift-`, the logging stack would treat it as infrastructure, which is one reason you should never put your own apps there.

---

## 2. Where an Application Log Actually Goes

OpenShift does not ask your app to log anywhere special. The app writes to stdout and stderr like any process, and the platform takes it from there.

![Path of an application log line from top to bottom. Your container prints to stdout and stderr. CRI-O, the container runtime, writes a file per container. The file sits under /var/log/pods on the node, highlighted in yellow, and the kubelet rotates these files. A collector pod on the same node, Vector, tails the file, also in yellow. At the bottom, in black, the line lands in LokiStack in the application tenant.](../images/openshift-application-logs/1796023150330-90544067.png)

*The node file is the only copy until a collector ships it somewhere safer.*

You can see those files yourself. `oc debug node` starts a privileged pod on the node, and `chroot /host` lets you look at the node's own file system.

```bash
oc debug node/worker-3.ocp.example.in -- chroot /host ls /var/log/pods | grep orders-prod
oc debug node/worker-3.ocp.example.in -- chroot /host sh -c 'tail -2 /var/log/pods/orders-prod_checkout-*/checkout/0.log'
```

*Run this only on a test cluster or with permission. Each folder is named namespace_pod_uid.*

```plaintext
orders-prod_checkout-7d9f6c8b5-x2lqp_4b1e7a52-9c0d-4f1e-8a3b-2d6c5e7f9a10
2026-11-30T14:50:11.482913204+00:00 stdout F {"@timestamp":"2026-11-30T14:50:11.482Z","log.level":"INFO","message":"Order 88213 placed","service.name":"checkout"}
2026-11-30T14:50:12.097105338+00:00 stderr F {"@timestamp":"2026-11-30T14:50:12.096Z","log.level":"ERROR","message":"Payment gateway timeout after 3000 ms","service.name":"checkout"}
```

Every line starts with a timestamp, the stream (stdout or stderr) and a tag. `F` means a full line, and `P` means a partial line that continues in the next record. The rest is exactly what your app printed, trimmed here to the useful JSON fields. The `debug` pod also prints a short "Starting pod" and "Removing debug pod" message on stderr, left out here.

> **Note**
> 
> These files live and die with the pod and the node. When a pod is deleted its folder goes too, and the kubelet rotates big files, so old lines disappear even from running pods. This is why Zara found nothing on Monday.

---

## 3. Reading Logs With oc logs

While a pod is alive, `oc logs` is the fastest tool you have. It reads those same node files through the API, so you need no SSH and no node access. The outputs below are from an OpenShift 4 cluster; your pod names and lines will differ.

```bash
oc logs deploy/checkout -n orders-prod --since=10m --tail=2
```

*Picks one pod of the deployment and shows its last 2 lines from the past 10 minutes.*

```plaintext
Found 8 pods, using pod/checkout-7d9f6c8b5-x2lqp
{"@timestamp":"2026-11-30T14:50:11.482Z","log.level":"INFO","message":"Order 88213 placed","service.name":"checkout"}
{"@timestamp":"2026-11-30T14:50:12.096Z","log.level":"ERROR","message":"Payment gateway timeout after 3000 ms","service.name":"checkout"}
```

Notice the first line. With a deployment, `oc logs` reads only one pod. The other 7 pods could be failing and you would never see it. To read all of them, use a label selector.

```bash
oc logs -l app=checkout -n orders-prod --prefix --tail=1 --max-log-requests=10
```

*--prefix adds the pod and container name to each line, so you can tell the pods apart.*

```plaintext
[pod/checkout-7d9f6c8b5-x2lqp/checkout] {"log.level":"INFO","message":"Order 88241 placed"}
[pod/checkout-7d9f6c8b5-m8tzk/checkout] {"log.level":"ERROR","message":"Payment gateway timeout after 3000 ms"}
[pod/checkout-7d9f6c8b5-q4wnv/checkout] {"log.level":"INFO","message":"Order 88240 placed"}
```

When a container crashes and restarts, the current log starts fresh. The crash reason is in the previous container's log.

```bash
oc logs checkout-7d9f6c8b5-m8tzk -c checkout -n orders-prod --previous --tail=3
```

```plaintext
java.lang.OutOfMemoryError: Java heap space
	at com.example.checkout.CartCache.load(CartCache.java:88)
	at com.example.checkout.CheckoutService.place(CheckoutService.java:142)
```

| Flag | What it does | When you use it |
|---|---|---|
| -f | Follows new lines live | Watching a deploy roll out |
| --since=15m | Only lines from the last 15 minutes | An incident that started recently |
| --tail=100 | Only the last 100 lines | Big logs you do not want to scroll |
| -c name | Picks one container in the pod | Pods with sidecars |
| --all-containers | Reads every container in the pod | Init container or sidecar trouble |
| -p or --previous | Reads the last crashed container | CrashLoopBackOff and OOM kills |
| -l and --prefix | Many pods at once, labelled | Finding the one bad replica |
| --timestamps | Adds the runtime timestamp | Apps that do not print their own time |

---

## 4. Writing Logs the Platform Can Use

Good collection cannot fix bad logs. A few habits make application logs far easier to search once they leave the pod.

- **Write to stdout and stderr:** never to a file inside the container. A file inside the container is invisible to `oc logs` and to the collector, and it disappears with the pod.
- **Log one event per line:** ideally as JSON, so fields like level, order ID and latency can be searched instead of grepped.
- **Include a level and an ID:** a request or order ID lets you follow one customer across many pods.
- **Never log secrets or card numbers:** anyone with log access to the namespace can read them.

Spring Boot 3.4 and later can print structured JSON with a single property, no extra library needed.

```plaintext
logging.structured.format.console=ecs
logging.level.root=INFO
logging.level.com.example.checkout=INFO
```

*application.properties for the checkout service. ecs prints Elastic Common Schema JSON, one object per line.*

---

## 5. Collecting Application Logs With ClusterLogForwarder

To keep logs after pods die, you install the **Red Hat OpenShift Logging** operator and, for storage inside the cluster, the **Loki Operator** with a LokiStack. In Logging 6 nothing is collected by default. You create a `ClusterLogForwarder` that says which inputs go to which outputs, and it deploys a Vector collector pod on every node.

The collector runs as a service account, and that account needs permission to read application logs and write to LokiStack.

```bash
oc create sa logcollector -n openshift-logging
oc adm policy add-cluster-role-to-user collect-application-logs -z logcollector -n openshift-logging
oc adm policy add-cluster-role-to-user logging-collector-logs-writer -z logcollector -n openshift-logging
```

*collect-application-logs lets it read application logs. logging-collector-logs-writer lets it push into LokiStack.*

Here is the forwarder Zara wrote for the two busiest namespaces.

```yaml
apiVersion: observability.openshift.io/v1
kind: ClusterLogForwarder
metadata:
  name: collector
  namespace: openshift-logging
spec:
  serviceAccount:
    name: logcollector
  inputs:
    - name: orders-apps
      type: application
      application:
        includes:
          - namespace: orders-prod
          - namespace: payments-prod
        excludes:
          - container: istio-proxy
  filters:
    - name: java-traces
      type: detectMultilineException
    - name: parse-json
      type: parse
    - name: drop-debug
      type: drop
      drop:
        - test:
            - field: .level
              matches: "^debug$"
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
  pipelines:
    - name: apps-to-loki
      inputRefs:
        - orders-apps
      filterRefs:
        - java-traces
        - parse-json
        - drop-debug
      outputRefs:
        - default-lokistack
```

*A custom input picks namespaces, filters clean the lines, and the pipeline sends them to LokiStack.*

- **inputs:** the reserved name `application` means every application namespace. A custom input like `orders-apps` narrows it with `includes` and `excludes`, which accept namespace and container names with glob patterns.
- **detectMultilineException:** joins a Java, Python or Go stack trace into one record instead of 40 separate lines.
- **parse:** parses JSON lines into a `structured` field, so each key can be filtered.
- **drop:** throws away records that match a test. Here, debug lines never leave the node.
- **outputs and pipelines:** the output says where logs go, and the pipeline joins inputs, filters and outputs together.

```bash
oc apply -f clf-orders.yaml
oc get pods -n openshift-logging -l app.kubernetes.io/component=collector
```

*Apply the forwarder, then check that a collector pod is running on each node. This cluster has 3 nodes in the lab; Zara's had 12.*

```plaintext
NAME              READY   STATUS    RESTARTS   AGE
collector-2hw9k   1/1     Running   0          41s
collector-5qzrm   1/1     Running   0          41s
collector-8xkdt   1/1     Running   0          41s
```

If the pods do not appear, `oc get clusterlogforwarder collector -n openshift-logging -o yaml` shows the status conditions, and they usually name the missing role or the misspelled output.

![Pipeline in two rows. Top row from left: the input, two app namespaces, orders and payments. Then the filters, multiline, parse and drop, in yellow. Then the output, the LokiStack named logging-loki. Bottom row from left: the application tenant in LokiStack, kept for 7 days. An RBAC check in yellow, so each user sees their own namespaces only. Finally, in black, Observe then Logs gives an answer in seconds.](../images/openshift-application-logs/1796023151113-283107575.png)

*Logs flow from chosen namespaces through filters into LokiStack, and RBAC decides who can read them.*

---

## 6. Searching Application Logs in the Console

With the logging console plugin enabled, logs appear under **Observe** and then **Logs**. In Logging 6 that plugin comes from a `UIPlugin` resource of type `Logging`, provided by the Cluster Observability Operator. Queries use LogQL, the Loki query language. The stream labels you will use most are `kubernetes_namespace_name`, `kubernetes_pod_name`, `kubernetes_container_name` and `log_type`.

```plaintext
{kubernetes_namespace_name="orders-prod", kubernetes_container_name="checkout"} |= "Payment gateway timeout"
```

*Every timeout line from checkout, across all pods, including pods that no longer exist.*

```plaintext
sum by (kubernetes_pod_name) (count_over_time({kubernetes_namespace_name="orders-prod"} |= "ERROR" [5m]))
```

*Errors per pod in 5 minute windows. One pod with ten times the errors is your bad replica.*

Developers do not need cluster admin to search. Bind the `cluster-logging-application-view` cluster role with a RoleBinding inside their namespace, and they can read logs for that namespace only.

```bash
oc create rolebinding checkout-logs-view --clusterrole=cluster-logging-application-view --group=checkout-devs -n orders-prod
```

---

## 7. Zara's Incident, Replayed Properly

Three weeks later checkout failed again during a Friday lunch rush. This time the forwarder was in place.

1. **Open Observe, Logs:** filter on `orders-prod` and the 12:40 to 12:55 window.
2. **Find the bad replica:** the errors per pod query showed one pod with 1,140 errors and the rest under 20.
3. **Read the full trace:** because of the multiline filter, the `OutOfMemoryError` appeared as one complete record.
4. **Confirm the cause:** that pod had cached a huge cart for a corporate order and ran out of heap.
5. **Fix it:** cap the cart cache and raise the memory limit from 768Mi to 1Gi.
6. **Prove it:** the same query showed errors back near zero within 10 minutes of the rollout.

> 💡 **What changed**
> 
> The pod that failed was deleted within minutes, exactly like the first time. The difference was that every line it printed had already left the node. Zara answered the developers in 7 minutes instead of two days of guessing.

---

## 8. Common Myths

**✅ Pros**

- Reality: oc logs only reads what is still on the node, so it cannot replace central logging.
- Reality: Logging 6 collects nothing until you create a ClusterLogForwarder with a pipeline.
- Reality: stdout logging is the standard, and files inside containers are lost with the pod.
- Reality: with the right RoleBinding, developers read only their own namespaces' logs.

**❌ Cons**

- Myth: oc logs can show yesterday's logs for any pod.
- Myth: installing the logging operator starts collecting every log automatically.
- Myth: serious apps must write their own log files to a volume.
- Myth: giving developers log access means giving them cluster admin.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using oc logs deploy/name in an incident | It reads only one of many pods | Use -l with --prefix, or query Loki |
| Forgetting --previous after a crash | You read the fresh container and see nothing | Read the previous container first |
| Logging to a file inside the container | Collector never sees it, pod delete loses it | Write to stdout and stderr |
| Collecting debug logs from every namespace | Storage fills up and queries slow down | Drop debug lines with a drop filter |
| Deploying apps into openshift- namespaces | Logs get tagged as infrastructure | Keep apps in normal project namespaces |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Where do container logs go on OpenShift? | stdout and stderr, CRI-O files under /var/log/pods, kubelet rotation |
| How do you see why a pod crashed? | oc logs --previous, plus oc describe pod for the exit reason |
| How do you keep logs after pods are gone? | Logging operator, ClusterLogForwarder, LokiStack or an external store |
| How do you handle stack traces split over lines? | detectMultilineException filter in the pipeline |
| How do developers get access safely? | cluster-logging-application-view bound per namespace |

#### A weak answer and a strong one

> I use oc logs to see application logs, and if I need older logs I check the node.

> Apps log to stdout, CRI-O writes that to /var/log/pods, and oc logs reads it while the pod lives. Those files vanish with the pod, so I collect application logs with a ClusterLogForwarder into LokiStack, with a multiline filter for Java traces and a drop filter for debug noise. Developers get cluster-logging-application-view in their own namespace. That setup cut one of our checkout investigations from two days to seven minutes.

The strong answer follows a log line from the app to storage and ends with a measurable result.

---

## 11. Try This Today

Practise the oc logs part for free in the Red Hat Developer Sandbox, which gives you a free OpenShift project for 30 days.

- **Deploy a noisy app:** `oc create deployment hello --image=registry.access.redhat.com/ubi9/ubi-minimal -- sh -c 'while true; do echo "{\"level\":\"info\",\"msg\":\"tick\"}"; sleep 2; done'`
- **Read it:** try `oc logs deploy/hello -f`, then `--since=1m` and `--tail=5`.
- **Scale and compare:** `oc scale deploy/hello --replicas=3`, then `oc logs -l app=hello --prefix --tail=2`.
- **Crash it:** `oc delete pod` one replica and notice its logs are gone for good.
- **Go further:** on OpenShift Local, install the Logging and Loki operators and point a ClusterLogForwarder at your namespace.

---

## 12. Key Takeaways

- Application logs are what containers in your own namespaces print to stdout and stderr.
- CRI-O writes them to /var/log/pods, and they vanish when the pod is deleted or the files rotate.
- oc logs is perfect for live pods; use -l with --prefix for many replicas and --previous after a crash.
- In Logging 6, a ClusterLogForwarder with inputs, filters, outputs and pipelines keeps logs in LokiStack.
- Grant developers cluster-logging-application-view per namespace instead of wide admin rights.
- Next up is **Infrastructure logs**, which covers the logs from OpenShift's own components and nodes, and how platform teams use them.
