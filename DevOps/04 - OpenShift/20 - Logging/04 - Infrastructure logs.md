# Infrastructure logs

*OpenShift › Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-infrastructure-logs

Neel was an SRE at a stock broking company in Mumbai. Its trading app ran on an on premises OpenShift cluster with 3 control plane nodes, 2 infra nodes for the ingress routers and 9 workers. One Monday at 9:15 AM, the moment the market opened, about a third of requests to the public routes started failing with 503 errors. It lasted 6 minutes. Around 41,000 users saw the error screen, and the support team got 900 calls before lunch.

The application teams checked their logs and found nothing wrong. Every app pod was healthy. Neel then spent three hours logging in to nodes one at a time with `oc debug`, scrolling through system journals and router pod logs, trying to line up timestamps by hand. The answer was finally on infra node `infra-1`: the kubelet had evicted one of the two router pods under memory pressure at 9:14 AM, and the replacement had nowhere to run.

The cause lived entirely in logs that no developer ever looks at. That is what this lesson is about.

![Map of this topic. A black header node reads Infrastructure logs and points to a dashed box with six parts. Two kinds of sources: platform pods and nodes. Node journal: kubelet, crio and kernel. Searching in Loki: the infrastructure tenant. Cluster operators: oc get co comes first. Collecting them with the infrastructure input. Interview questions: what they really ask.](../images/openshift-infrastructure-logs/1796023372688-996488370.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Infrastructure Logs Are

> 💡 **In one line**
> 
> Infrastructure logs are the logs OpenShift writes about itself: the containers of its own components in the default, kube-* and openshift-* namespaces, plus the systemd journal of every node, where services like the kubelet and CRI-O write.

OpenShift is built from dozens of operators and components that run as pods, on top of nodes running Red Hat Enterprise Linux CoreOS. When the platform misbehaves, the clues are in two places.

| Source | Examples | Where you read it |
|---|---|---|
| Platform containers | Ingress routers, CoreDNS, OVN-Kubernetes, the image registry, every cluster operator | oc logs in the openshift-* namespace |
| Node journal | kubelet, crio, NetworkManager, the kernel, systemd itself | oc adm node-logs or journalctl on the node |

Red Hat OpenShift Logging calls both of these **infrastructure**, as opposed to **application** logs from your own projects and **audit** logs from the API servers and auditd. The split matters because infrastructure logs are usually large, read by fewer people and often kept for a different length of time.

---

## 2. Where Infrastructure Logs Live

![Two sources feeding one collector, from top to bottom. On one side, platform pods in openshift-* and kube-* namespaces write container log files under /var/log/pods. On the other side, node services such as the kubelet, crio and the kernel write to the systemd journal under /var/log/journal. Both feed the collector on each node, Vector, shown in yellow, which reads both. At the bottom, in black, logs land in LokiStack in the infrastructure tenant.](../images/openshift-infrastructure-logs/1796023373487-231835730.png)

*Platform pods log like any container, and node services log to the journal.*

Platform pods are ordinary containers, so their logs sit under `/var/log/pods` exactly like application logs. Node services are not containers. They run as systemd units, so they write to the journal. On RHCOS the journal is persistent, which means it survives a reboot, but it is still capped in size and it is still stuck on one node.

> **Note**
> 
> On OpenShift the kubelet runs through a small wrapper, so its journal lines are tagged `kubenswrapper`, not `kubelet`. You still select it with the unit name `kubelet`.

---

## 3. Start With the Cluster Operators

Before reading any log, ask the platform which part of itself is unhappy. Every major component is managed by a cluster operator that reports its own health. The output below is from an OpenShift 4.20 cluster, trimmed to a few rows; your versions and messages will differ.

```bash
oc get clusteroperators
```

```plaintext
NAME              VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
dns               4.20.8    True        False         False      41d
ingress           4.20.8    True        True          True       3m      The "default" ingress controller reports Degraded=True: DeploymentReplicasAllAvailable=False
monitoring        4.20.8    True        False         False      41d
network           4.20.8    True        False         False      41d
```

The ingress operator is degraded because not all router replicas are available. That points straight at the `openshift-ingress` namespace. The table below maps the usual suspects to where their logs live.

| Symptom | Namespace | Command to start with |
|---|---|---|
| Routes return 503 or time out | openshift-ingress | oc logs -n openshift-ingress deploy/router-default |
| Pods cannot resolve names | openshift-dns | oc logs -n openshift-dns ds/dns-default -c dns |
| Pods cannot reach each other | openshift-ovn-kubernetes | oc logs -n openshift-ovn-kubernetes ds/ovnkube-node -c ovnkube-controller |
| Image pushes or pulls fail | openshift-image-registry | oc logs -n openshift-image-registry deploy/image-registry |
| An operator is degraded | The operator's own namespace | oc logs on the operator deployment there |

```bash
oc get pods -n openshift-ingress -o wide
oc describe pod router-default-6f8b7c9d4-tq2vx -n openshift-ingress | tail -4
```

*Find which router pod is missing and why the scheduler cannot place it.*

```plaintext
NAME                             READY   STATUS    RESTARTS   AGE   IP            NODE      NOMINATED NODE   READINESS GATES
router-default-6f8b7c9d4-tq2vx   0/1     Pending   0          3m    <none>        <none>    <none>           <none>
router-default-6f8b7c9d4-w7hcl   1/1     Running   0          41d   10.20.4.12    infra-2   <none>           <none>
Events:
  Type     Reason            Age   From               Message
  ----     ------            ----  ----               -------
  Warning  FailedScheduling  3m    default-scheduler  0/14 nodes are available: 1 node(s) had untolerated taint {node.kubernetes.io/memory-pressure: }, 1 node(s) didn't match pod anti-affinity rules, 12 node(s) didn't match Pod's node affinity/selector.
```

Now the story is clear on screen. One router is pending, the other infra node already has a router, and the first infra node has a memory pressure taint. The next question is why `infra-1` ran out of memory, and that answer is in the node journal.

---

## 4. Reading Node Logs With oc adm node-logs

`oc adm node-logs` reads a node's journal or files under `/var/log` through the API, so you need cluster admin rights but no SSH keys.

```bash
oc adm node-logs infra-1 -u kubelet --since=-30m --grep=eviction
```

*-u picks the systemd unit, --since takes a journalctl style time, and --grep filters lines.*

```plaintext
Nov 30 03:44:02.118430 infra-1 kubenswrapper[2381]: I1130 03:44:02.118391    2381 eviction_manager.go:366] "Eviction manager: attempting to reclaim" resourceName="memory"
Nov 30 03:44:02.121907 infra-1 kubenswrapper[2381]: I1130 03:44:02.121860    2381 eviction_manager.go:377] "Eviction manager: must evict pod(s) to reclaim" resourceName="memory"
Nov 30 03:44:02.123554 infra-1 kubenswrapper[2381]: I1130 03:44:02.123502    2381 eviction_manager.go:395] "Eviction manager: pods ranked for eviction" pods=["openshift-ingress/router-default-6f8b7c9d4-k9p2m","reports/pdf-batch-28761530-zx4qd"]
```

Node clocks run in UTC, so 03:44 UTC is 9:14 AM IST. The kubelet ranked the router first because its memory use at market open was well above its small memory request. The `pdf-batch` pod from a reporting team, which should never have been on an infra node, had eaten most of the RAM.

| Command | What it shows |
|---|---|
| oc adm node-logs NODE -u crio | Container runtime errors, image pull and sandbox problems |
| oc adm node-logs --role=master -u kubelet | kubelet logs from every control plane node at once |
| oc debug node/NODE then chroot /host journalctl -b -1 -p err | Errors from the previous boot, after a crash |
| oc adm node-logs NODE --path=openshift-apiserver/ | Lists log files in that folder under /var/log |
| oc adm node-logs NODE -u NetworkManager | Node network changes, such as a bond or link going down |

When you open a Red Hat support case, they will ask for `oc adm must-gather`, which bundles operator logs, resource state and node data into one archive. It is a snapshot for support, not a replacement for collecting logs all the time.

---

## 5. Collecting Infrastructure Logs

Neel's real problem was not the eviction. It was that the evidence was scattered across 14 nodes and dozens of namespaces. In Logging 6 you collect infrastructure logs with the reserved `infrastructure` input, or a custom input that picks its sources.

```bash
oc create sa infra-collector -n openshift-logging
oc adm policy add-cluster-role-to-user collect-infrastructure-logs -z infra-collector -n openshift-logging
oc adm policy add-cluster-role-to-user logging-collector-logs-writer -z infra-collector -n openshift-logging
```

```yaml
apiVersion: observability.openshift.io/v1
kind: ClusterLogForwarder
metadata:
  name: infra
  namespace: openshift-logging
spec:
  serviceAccount:
    name: infra-collector
  inputs:
    - name: platform-and-nodes
      type: infrastructure
      infrastructure:
        sources:
          - container
          - node
  filters:
    - name: drop-debug
      type: drop
      drop:
        - test:
            - field: .level
              matches: "^(debug|trace)$"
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
    - name: infra-to-loki
      inputRefs:
        - platform-and-nodes
      filterRefs:
        - drop-debug
      outputRefs:
        - default-lokistack
```

*sources: container covers the platform namespaces, and node covers the journal of every node.*

Infrastructure logs are often the biggest stream in the cluster, so give them their own retention in the LokiStack instead of keeping them as long as everything else.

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
        effectiveDate: "2025-01-01"
    secret:
      name: logging-loki-s3
      type: s3
  storageClassName: thin-csi
  tenants:
    mode: openshift-logging
  limits:
    global:
      retention:
        days: 14
    tenants:
      infrastructure:
        retention:
          days: 7
```

*Every tenant keeps 14 days, except infrastructure, which keeps 7. thin-csi is the vSphere storage class; use your own.*

Infrastructure logs show the inner workings of the platform, so only the platform team should read them. Grant the `cluster-logging-infrastructure-view` cluster role with a ClusterRoleBinding to that group alone.

```bash
oc create clusterrolebinding sre-infra-logs --clusterrole=cluster-logging-infrastructure-view --group=sre-team
```

---

## 6. Searching Infrastructure Logs in Loki

In **Observe**, then **Logs**, switch the tenant to infrastructure. Journal records and platform container records share labels like `kubernetes_host`, so one query can line up both by time.

```plaintext
{log_type="infrastructure", kubernetes_host="infra-1"} |= "Eviction manager"
```

*Every eviction decision on infra-1, kept even if the node is later rebuilt.*

```plaintext
{log_type="infrastructure", kubernetes_namespace_name="openshift-ingress"} |~ "(?i)error|fail"
```

*Router errors across all router pods, past and present.*

![Triage path in two rows. Top row from left: the symptom, 503s on public routes. Then oc get co, in yellow, shows ingress is degraded. Then component logs in openshift-ingress. Bottom row from left: the node journal, in yellow, kubelet logs on infra-1. Then the root cause, memory eviction. Finally, in black, the fix: taint the infra nodes.](../images/openshift-infrastructure-logs/1796023374152-369088006.png)

*Go from symptom to operator to component to node, and the root cause usually appears by the fourth step.*

---

## 7. Neel's Incident, Replayed Properly

Neel set up the forwarder that same week. Two months later a smaller version of the same problem started at 9:16 AM on an expiry day.

1. **Check operators:** `oc get co` showed ingress progressing and degraded.
2. **Open the infrastructure tenant:** one query for `Eviction manager` across all hosts, last 15 minutes.
3. **Read the ranked pods:** a reporting job had again landed on `infra-2`, because nothing kept it off.
4. **Confirm with the journal:** the kubelet lines matched the router restart to the second.
5. **Fix the cause:** remove the stray pod and add the taint `node-role.kubernetes.io/infra=reserved:NoSchedule` to both infra nodes so only pods that tolerate it land there.
6. **Prevent it:** add a third infra node so a lost router always has somewhere to go.

> 💡 **What changed**
> 
> The same kind of failure took 9 minutes to explain instead of three hours. Neel did not log in to a single node, and the evidence stayed in LokiStack even after infra-2 was reprovisioned that weekend.

---

## 8. Common Myths

**✅ Pros**

- Reality: many app outages start in the platform, so infrastructure logs answer what app logs cannot.
- Reality: the journal is capped and lives on one node, so it is not long term storage.
- Reality: Logging 6 collects nothing by default; infrastructure needs its own input and role.
- Reality: oc adm node-logs reads node journals through the API without SSH.

**❌ Cons**

- Myth: if every app pod is healthy, the problem cannot be in OpenShift.
- Myth: RHCOS keeps the journal forever, so collection is optional.
- Myth: application logging automatically brings infrastructure logs along.
- Myth: you need SSH keys to the nodes to read the kubelet log.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reading app logs only | Platform causes like evictions stay hidden | Run oc get co, then read platform and node logs |
| Searching for unit kubenswrapper | No results, since the unit is kubelet | Use -u kubelet with oc adm node-logs |
| Forgetting nodes log in UTC | You search the wrong time window | Convert IST to UTC before searching |
| Keeping infra logs as long as audit logs | Storage costs grow fast | Set a shorter retention for the infrastructure tenant |
| Giving developers infrastructure view | Platform internals are exposed widely | Bind cluster-logging-infrastructure-view to SREs only |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What counts as an infrastructure log? | default, kube-* and openshift-* containers plus node journal logs |
| How do you read the kubelet log without SSH? | oc adm node-logs NODE -u kubelet, with --since and --grep |
| Where do you start when routes return 503? | oc get co, then router logs in openshift-ingress, then node journal |
| How do you collect node logs centrally? | ClusterLogForwarder infrastructure input with sources container and node |
| What is must-gather for? | A support snapshot of operator logs and state, not ongoing collection |

#### A weak answer and a strong one

> Infrastructure logs are the logs of the servers. I would SSH into the node and look at them.

> Infrastructure logs are the platform's own logs: containers in default, kube-* and openshift-* namespaces, and the node journal where the kubelet and CRI-O write. I start with oc get co, read the failing component with oc logs, and read the journal with oc adm node-logs. For history I forward the infrastructure input to LokiStack with shorter retention. That is how we traced a market open outage to a kubelet memory eviction of a router pod.

The strong answer names both sources, gives a clear order of investigation and ends with a real outcome.

---

## 11. Try This Today

OpenShift Local runs a single node OpenShift cluster on your laptop for free with a Red Hat developer account. It needs about 10.5 GB of free RAM for the default settings.

- **Start it:** `crc setup`, then `crc start`, then log in with the kubeadmin details it prints.
- **Check operators:** `oc get co` and note any that are not Available.
- **Read platform logs:** `oc logs -n openshift-dns ds/dns-default -c dns --tail=20`.
- **Read the node journal:** `oc get nodes`, then `oc adm node-logs NODE -u kubelet --since=-10m` and `-u crio`.
- **Compare:** write down one line from each source and say which component wrote it.

---

## 12. Key Takeaways

- Infrastructure logs come from platform containers in default, kube-* and openshift-* and from each node's journal.
- Start with oc get co to find the unhappy component, then read its namespace's logs.
- oc adm node-logs reads the kubelet and CRI-O journals through the API, and node times are in UTC.
- In Logging 6, collect them with an infrastructure input and give that tenant its own retention.
- Only the platform team should hold cluster-logging-infrastructure-view.
- Next up is **Audit logs**, which records who did what to the cluster through its APIs, and how to collect and search it.
