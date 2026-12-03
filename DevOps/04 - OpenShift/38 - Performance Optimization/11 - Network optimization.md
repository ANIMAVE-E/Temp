# Network optimization

*OpenShift › Performance Optimization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-network-optimization

Advik was an SRE at an online grocery company in Pune. The company ran its shop on an OpenShift cluster in its own data centre: 14 worker nodes on VMware vSphere, three infra nodes for the ingress routers, and 25 Gbps links between the hosts. On normal days checkout answered in about 300 ms.

Then came the Diwali sale. Orders climbed to 1,200 a minute, and checkout p99 latency went to 2.4 seconds. The app pods had spare CPU. The database was calm. But the two router pods were close to 100% CPU, and a nightly catalogue sync that copied 40 GB of product images between services took four hours instead of the usual ninety minutes. Every slow second at checkout meant abandoned carts, and the business team estimated ₹6 lakh in lost orders that evening.

Nothing was broken. The network was simply running with defaults chosen for a small cluster on a 1500 byte network. Advik spent the next two weeks fixing that, one layer at a time.

![Map of this topic. At the top is Network optimization in a black box. Below it six parts in a dashed box: where time goes, measure before tuning. Internal calls, use Services, not Routes. Ingress routers, replicas and threads. Cluster MTU and overlay overhead. Node settings, backlogs through Tuned. And interview questions, what they really ask.](../images/openshift-network-optimization/1796029029607-331123005.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Network Optimization Means on OpenShift

> 💡 **In one line**
> 
> Network optimization on OpenShift means finding which hop adds latency or limits throughput, then fixing that hop: sending internal traffic the short way, sizing the ingress routers, matching the cluster MTU to the real network and tuning node level network settings.

A request to an OpenShift app crosses several layers, and each one has its own limits. The **ingress routers** are HAProxy pods managed by the Ingress Operator. Traffic between pods on different nodes travels through the **OVN-Kubernetes** overlay, which wraps every packet in a Geneve header. Underneath sit the node's kernel, the NIC and the physical switches.

Most clusters never need tuning, because the defaults are sensible. You tune when measurements point at a specific layer. Changing settings at random usually moves the bottleneck somewhere harder to see.

---

## 2. Where the Time Goes and How to Measure It

![Request path from top to bottom. A customer browser sends HTTPS to shop.example.in. It reaches the external load balancer, a VIP in the data centre. Then the yellow router pod, HAProxy on an infra node. Then the yellow OVN-Kubernetes overlay, Geneve between nodes. Finally the checkout pod on a worker node, shown in black.](../images/openshift-network-optimization/1796029030241-875766503.png)

*Every external request passes through the load balancer, a router pod and the overlay.*

Advik measured each hop separately. First the routers, because they looked busiest.

```bash
oc adm top pods -n openshift-ingress
```

*Needs cluster monitoring, which every OpenShift cluster has.*

```plaintext
NAME                              CPU(cores)   MEMORY(bytes)
router-default-7d9c6b8f5d-4kq2x   3961m        612Mi
router-default-7d9c6b8f5d-v8m7t   3988m        598Mi
```

Close to 4 cores each. The default router runs HAProxy with 4 threads, so each pod was using every thread it had. Next, raw pod to pod throughput, using two test pods on different worker nodes.

```bash
oc new-project nettest
oc run iperf-server --image=docker.io/nicolaka/netshoot --command -- iperf3 -s
oc get pod iperf-server -o wide
oc run iperf-client --rm -it --restart=Never --image=docker.io/nicolaka/netshoot --command -- iperf3 -c 10.130.4.27 -t 30 -P 4
```

*Use the pod IP from the -o wide output, and confirm the two pods are on different nodes.*

```plaintext
[SUM]   0.00-30.00  sec  32.1 GBytes  9.19 Gbits/sec  2114             sender
[SUM]   0.00-30.04  sec  32.1 GBytes  9.18 Gbits/sec                  receiver
```

About 9 Gbps on 25 Gbps links. Finally, the time one internal API call took, from inside a checkout pod.

```bash
oc exec -n checkout deploy/checkout -- curl -s -o /dev/null -w 'connect %{time_connect}s tls %{time_appconnect}s total %{time_total}s\n' https://inventory.apps.prod.example.in/api/stock/4411
```

```plaintext
connect 0.006s tls 0.019s total 0.031s
```

A call from one pod to another took 31 ms, and 19 ms of that was a TLS handshake. That URL was the problem.

---

## 3. Keep Internal Calls Inside the Cluster

The checkout service called inventory through its public **Route** hostname. That request left the cluster, hit the external load balancer, came back through a router pod, and set up TLS again on every call. It also meant the routers handled all internal traffic on top of customer traffic.

![Two paths from a black checkout pod that needs stock for an item, each in a dashed box. Left box, a grey header Through the Route: DNS gives the VIP so traffic leaves the cluster, then the load balancer and the router with TLS again, then the grey inventory pod answers in about 38 ms at p99. Right box, a yellow header Through the Service: cluster DNS resolves inventory.inventory.svc, then OVN load balancing goes straight to a pod, then the yellow inventory pod answers in about 4 ms at p99.](../images/openshift-network-optimization/1796029031039-377067903.png)

*Same destination pod, very different path. Internal calls should use the Service name.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
  namespace: checkout
spec:
  replicas: 6
  selector:
    matchLabels:
      app: checkout
  template:
    metadata:
      labels:
        app: checkout
    spec:
      containers:
        - name: checkout
          image: registry.example.in/shop/checkout:7.3.0
          env:
            - name: INVENTORY_URL
              value: http://inventory.inventory.svc.cluster.local:8080
          ports:
            - containerPort: 8080
```

*The Service DNS name follows the pattern SERVICE.NAMESPACE.svc.cluster.local. If traffic inside the cluster must be encrypted, use a service mesh or service serving certificates instead of going out through the Route.*

This one change moved about 60% of the router traffic off the routers and cut the inventory call p99 from 38 ms to 4 ms. Also make sure clients reuse connections with HTTP keep alive, because a new TCP and TLS handshake per request costs more than the request itself.

---

## 4. Sizing and Tuning the Ingress Routers

Customer traffic still needed more router capacity. The **IngressController** resource controls the router pods, and the Ingress Operator rolls out any change you make to it.

```yaml
apiVersion: operator.openshift.io/v1
kind: IngressController
metadata:
  name: default
  namespace: openshift-ingress-operator
spec:
  replicas: 4
  nodePlacement:
    nodeSelector:
      matchLabels:
        node-role.kubernetes.io/infra: ""
    tolerations:
      - key: node-role.kubernetes.io/infra
        operator: Exists
        effect: NoSchedule
  tuningOptions:
    threadCount: 8
    maxConnections: 100000
```

*Shown as the full spec for clarity. On a live cluster, patch only the fields you change.*

```bash
oc patch ingresscontroller/default -n openshift-ingress-operator --type=merge -p '{"spec":{"replicas":4,"tuningOptions":{"threadCount":8,"maxConnections":100000}}}'
oc -n openshift-ingress set env deploy/router-default --list | grep -E 'ROUTER_THREADS|ROUTER_MAX_CONNECTIONS'
```

```plaintext
ROUTER_MAX_CONNECTIONS=100000
ROUTER_THREADS=8
```

| Setting | Default | What it changes | When to raise it |
|---|---|---|---|
| replicas | 2 on most clusters | Number of router pods | Routers near full CPU, more infra nodes available |
| tuningOptions.threadCount | 4 | HAProxy threads per router pod | Pods hit about 4 cores and the node has more |
| tuningOptions.maxConnections | 50000 | Concurrent connections per HAProxy process | Long lived connections such as WebSockets |
| nodePlacement | Worker nodes | Where router pods run | Keep routers on dedicated infra nodes |
| tuningOptions timeouts | Short HTTP defaults | Client, server and tunnel timeouts | Long requests or streaming, not for speed |

> **Note**
> 
> Do not set replicas higher than the number of infra nodes when routers use host networking, which is the default for on premises installs. Each replica needs ports 80 and 443 on its own node, so extra replicas stay Pending.

---

## 5. Getting the Cluster MTU Right

The 9 Gbps result had a simple cause. The cluster was installed when the network used 1500 byte frames, so OVN-Kubernetes picked a cluster network MTU of 1400. OVN-Kubernetes reserves 100 bytes for the Geneve header, and 46 more if IPsec is enabled. The data centre team had since moved the switches and the vSphere distributed switch to 9000 byte jumbo frames, but the cluster was still cutting every packet into small pieces.

```bash
oc get network.config cluster -o jsonpath='{.status.clusterNetworkMTU}{"\n"}'
```

```plaintext
1400
```

OpenShift supports changing the MTU on a running cluster through a migration. Every node reboots twice, so it belongs in a maintenance window.

1. **Confirm the underlay:** switches, vSphere port groups and any firewalls on the path must pass 9000 byte frames end to end.
2. **Start the migration:** tell the operator the old and new cluster MTU and the new machine MTU.
3. **Set the host NIC MTU:** apply a MachineConfig or NMState policy that sets 9000 on the node interfaces, then wait for the pools to finish.
4. **Finalize:** clear the migration and set the new MTU in the OVN-Kubernetes config, then wait for the pools again.

```bash
oc patch Network.operator.openshift.io cluster --type=merge --patch '{"spec":{"migration":{"mtu":{"network":{"from":1400,"to":8900},"machine":{"to":9000}}}}}'
oc get mcp
oc patch Network.operator.openshift.io cluster --type=merge --patch '{"spec":{"migration":null,"defaultNetwork":{"ovnKubernetesConfig":{"mtu":8900}}}}'
```

*Run the second patch only after the host interfaces carry the new MTU and every pool shows UPDATED True.*

After the change, the same iperf3 test between two pods on different nodes showed this on Advik's cluster; your numbers depend on NICs and CPU.

```plaintext
[SUM]   0.00-30.00  sec  70.4 GBytes  20.2 Gbits/sec   87             sender
[SUM]   0.00-30.03  sec  70.4 GBytes  20.1 Gbits/sec                  receiver
```

---

## 6. Node Level Network Settings

On sale days the routers also saw bursts of new connections. Because the routers used host networking, the queue sizes of the infra nodes' kernels applied to them directly. Advik raised those backlogs with a Tuned profile, which the Node Tuning Operator applies without a reboot.

```yaml
apiVersion: tuned.openshift.io/v1
kind: Tuned
metadata:
  name: router-net
  namespace: openshift-cluster-node-tuning-operator
spec:
  profile:
    - name: router-net
      data: |
        [main]
        summary=Network backlog tuning for router nodes
        include=openshift-node
        [sysctl]
        net.core.somaxconn=8192
        net.core.netdev_max_backlog=16384
        net.ipv4.tcp_max_syn_backlog=8192
  recommend:
    - match:
        - label: node-role.kubernetes.io/infra
      priority: 20
      profile: router-net
```

*include=openshift-node keeps the OpenShift defaults and adds these values on top.*

```bash
oc debug node/infra-0 -- chroot /host sysctl net.core.somaxconn net.core.netdev_max_backlog
```

```plaintext
net.core.somaxconn = 8192
net.core.netdev_max_backlog = 16384
```

- **net.core.somaxconn:** the longest queue of accepted connections waiting for the app. Too small and bursts get dropped.
- **net.core.netdev_max_backlog:** packets queued when the NIC delivers faster than the kernel processes them.
- **net.ipv4.tcp_max_syn_backlog:** half open connections waiting for the handshake to finish.

Change these only for nodes that show drops. `nstat -az TcpExtListenOverflows` on the node tells you whether the accept queue is actually overflowing.

---

## 7. Advik's Sale, Fixed Properly

1. **Measured each hop:** router CPU, pod to pod throughput and per call timing.
2. **Moved internal calls to Services:** twelve services switched from Route URLs to `svc.cluster.local` names.
3. **Scaled the routers:** three infra nodes became four, with four router replicas at eight threads each.
4. **Fixed the MTU:** migrated the cluster network from 1400 to 8900 in a Sunday window.
5. **Raised backlogs:** a Tuned profile for the infra nodes only.
6. **Load tested before the next sale:** 2,000 orders a minute for an hour with the same dashboards.

At the next sale, with 1,500 orders a minute, checkout p99 stayed at 340 ms and router CPU peaked at 55%. The catalogue sync finished in 70 minutes.

> 💡 **What changed**
> 
> Apart from one more infra node, no new hardware was needed. Advik stopped treating the network as one black box, measured each hop, and fixed the three that were slow: an unnecessary trip through the routers, too few router threads and an MTU left over from an older network.

---

## 8. Common Myths

**✅ Pros**

- Reality: an internal call through a Route leaves and re enters the cluster, so a Service name is faster.
- Reality: router replicas with host networking are limited by the number of nodes that can run them.
- Reality: a larger MTU helps only when every device on the path supports it.
- Reality: sysctl tuning helps when measurements show drops; otherwise it changes nothing.

**❌ Cons**

- Myth: calling another service by its Route URL is the same as calling its Service.
- Myth: you can add router replicas without limit.
- Myth: jumbo frames are always safe to turn on.
- Myth: kernel network tuning always makes things faster.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Internal calls through public Routes | Extra hops, extra TLS, routers overloaded | Use SERVICE.NAMESPACE.svc.cluster.local |
| Setting cluster MTU equal to NIC MTU | Packets with the Geneve header exceed the NIC MTU and get dropped | Cluster MTU = NIC MTU minus 100, minus 46 more with IPsec |
| Enabling jumbo frames on nodes only | Large packets dropped at a switch, strange timeouts | Confirm 9000 end to end before migrating |
| Editing the router deployment directly | The Ingress Operator reverts the change | Change the IngressController resource |
| Tuning sysctls on every node | Hides the real bottleneck, harder support | Target only nodes where drops are measured |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does external traffic reach a pod? | Load balancer, HAProxy router pod, OVN-Kubernetes overlay, pod |
| How do you scale the ingress layer? | IngressController replicas, threadCount, maxConnections, infra node placement |
| How is the cluster MTU chosen? | NIC MTU minus 100 for Geneve, minus 46 more with IPsec, migration to change it |
| Why avoid Routes for internal calls? | Hairpin through the load balancer and routers, extra TLS, router load |
| How do you measure pod network throughput? | iperf3 between pods on different nodes, compare with link speed |

#### A weak answer and a strong one

> To optimize networking on OpenShift I would add more router pods and increase the bandwidth.

> I would measure each hop first: router CPU with oc adm top, pod to pod throughput with iperf3 and per call timing with curl. In one cluster internal calls went through public Routes, so we moved them to Service names and cut p99 from 38 ms to 4 ms. Then we raised router threads to 8 with four replicas on infra nodes and migrated the cluster MTU from 1400 to 8900 after confirming jumbo frames end to end. Pod throughput went from 9 to 20 Gbps.

The strong answer starts with measurement, names the real objects and finishes with numbers.

---

## 11. Try This Today

You can practise most of this for free in under an hour.

- **Get a cluster:** use the free Red Hat Developer Sandbox, or OpenShift Local on a laptop with about 11 GB of free memory and 4 CPU cores.
- **Compare two paths:** deploy any small HTTP app with a Service and a Route, then time both URLs from another pod with the curl command from section 2.
- **Check the MTU:** on OpenShift Local run `oc get network.config cluster -o jsonpath='{.status.clusterNetworkMTU}'` and work out the NIC MTU it implies.
- **Measure throughput:** run the iperf3 pair from this lesson and note the result, even on a single node.

---

## 12. Key Takeaways

- Measure each hop before tuning: routers, overlay throughput and per call timing.
- Call other services by their Service DNS name, never by their public Route.
- Scale ingress through the IngressController: replicas, threadCount, maxConnections and infra node placement.
- The cluster MTU is the NIC MTU minus 100 bytes for Geneve, minus 46 more with IPsec, and it can be migrated on a live cluster.
- Tune node network sysctls with a Tuned profile, and only on nodes where drops are measured.
- Next up is **Storage optimization**, which looks at storage classes, IOPS and volume settings so stateful apps are not held back by their disks.
