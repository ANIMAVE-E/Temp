# kube-proxy Internals

*Kubernetes › Kubernetes Internals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-kube-proxy-internals

Vanya ran the platform team at a payments company in Gurugram. Their Kubernetes cluster had 120 nodes, about 2,400 Services and a checkout service that handled 6,000 requests per second during the evening peak. Every time checkout was deployed, the dashboards showed the same ugly spike: around 1.8% of calls failed with `connection refused` for 15 to 20 seconds. On a busy evening that was close to 2,000 failed payment attempts per deploy.

The developers blamed the load balancer. The network team blamed the application. Vanya had a hunch the answer lived somewhere between the Service and the pod, in a component everyone installed and nobody read about: `kube-proxy`. This lesson follows what Vanya found inside it, and how the spike went to zero.

![Map of this topic. A black header node says kube-proxy Internals and points to six parts. What kube-proxy is, a rule writer on every node. The control loop, watch, compute and sync. Proxy modes, iptables, IPVS and nftables. NodePort and conntrack, masquerade and sticky flows. kube-proxy at work, Vanya's deploy time errors. And interview questions, what they really ask.](../images/kubernetes-kube-proxy-internals/1796029477166-195704737.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What kube-proxy Actually Does

> 💡 **In one line**
> 
> kube-proxy is the per node agent that watches Services and EndpointSlices in the API server and turns them into packet rules in the Linux kernel, so traffic sent to a Service IP lands on one of the ready pods behind it.

The name is misleading. In the modes used today, kube-proxy does not sit in the traffic path and does not forward bytes itself. It is a **rule writer**. The Linux kernel does the actual work of rewriting the destination address of each packet. If kube-proxy crashes, existing rules keep working; only changes stop being applied.

On kubeadm clusters it runs as a DaemonSet in `kube-system`. Some CNI plugins, such as Cilium, can replace it fully with eBPF programs, in which case you will not see it at all.

```bash
kubectl -n kube-system get ds kube-proxy
curl -s http://localhost:10249/proxyMode; echo
```

*The second command runs on a node. Port 10249 serves kube-proxy metrics and also reports its mode.*

```plaintext
NAME         DESIRED   CURRENT   READY   UP-TO-DATE   AVAILABLE   NODE SELECTOR            AGE
kube-proxy   120       120       120     120          120         kubernetes.io/os=linux   214d
iptables
```

---

## 2. The Control Loop: Watch, Compute, Sync

kube-proxy runs a simple loop on every node.

1. **Watch:** it keeps watches open on Services and EndpointSlices. An EndpointSlice lists the pod IPs, ports and readiness of a Service's backends.
2. **Compute:** when anything changes, it works out the full set of rules this node should have.
3. **Sync:** it writes the rules to the kernel in one batch. In iptables mode that is an `iptables-restore` call; in nftables mode it is one `nft` transaction.
4. **Rate limit:** `minSyncPeriod` (1 second by default) groups changes that arrive close together, and `syncPeriod` forces a periodic full resync.

![kube-proxy control loop and data path. The API server, which holds Services and EndpointSlices, is watched by kube-proxy, one per node, highlighted in yellow. kube-proxy syncs rules into the kernel, shown in yellow as iptables, nftables or IPVS rules. A client pod calls 10.96.45.12 on port 80, the packet hits those kernel rules, and they DNAT it to the backend pod at 10.244.2.17 on port 8080, shown in black.](../images/kubernetes-kube-proxy-internals/1796029477966-649824038.png)

*kube-proxy only writes the rules. The kernel rewrites every packet.*

The important consequence is **delay**. Between a pod becoming not ready and every node removing it from the rules, there is a window: the EndpointSlice must update, every kube-proxy must receive the change, and every node must finish its sync. In a small cluster this is well under a second. In Vanya's cluster it was not.

---

## 3. Proxy Modes Compared

| Mode | How it works | Where it fits |
|---|---|---|
| iptables | Chains of NAT rules, random choice per backend | Default on Linux, fine for most clusters |
| nftables | nftables maps and sets, updates in one transaction | GA since Kubernetes 1.33, needs kernel 5.13 or newer |
| ipvs | Kernel IPVS virtual servers with schedulers like rr | Older choice for very large clusters, now getting little new work |
| kernelspace | Windows Host Networking Service rules | Windows nodes only |

With iptables, packet matching for Services walks lists of rules, and syncs in big clusters still have to load very large tables. That is why big clusters move away from it. nftables mode uses maps and sets, so lookups stay fast and updates are smaller. The Kubernetes project points new Linux clusters with modern kernels toward nftables, while iptables stays the default for compatibility.

---

## 4. Inside iptables Mode: The Chains

Every Service creates a small tree of chains in the `nat` table. This is real output from a kubeadm worker for a Service with three backends:

```bash
sudo iptables-save -t nat | grep 'prod/checkout'
```

```plaintext
-A KUBE-SERVICES -d 10.96.45.12/32 -p tcp -m comment --comment "prod/checkout:http cluster IP" -m tcp --dport 80 -j KUBE-SVC-7KQGZ3XUJF5OQ2KD
-A KUBE-SVC-7KQGZ3XUJF5OQ2KD ! -s 10.244.0.0/16 -d 10.96.45.12/32 -p tcp -m comment --comment "prod/checkout:http cluster IP" -m tcp --dport 80 -j KUBE-MARK-MASQ
-A KUBE-SVC-7KQGZ3XUJF5OQ2KD -m comment --comment "prod/checkout:http -> 10.244.1.23:8080" -m statistic --mode random --probability 0.33333333349 -j KUBE-SEP-ZX4M2B7YHQPL5RNA
-A KUBE-SVC-7KQGZ3XUJF5OQ2KD -m comment --comment "prod/checkout:http -> 10.244.2.17:8080" -m statistic --mode random --probability 0.50000000000 -j KUBE-SEP-Q8D3VJ6KX2WE1TCU
-A KUBE-SVC-7KQGZ3XUJF5OQ2KD -m comment --comment "prod/checkout:http -> 10.244.3.9:8080" -j KUBE-SEP-H5N7PA4RC9FYB0LG
-A KUBE-SEP-Q8D3VJ6KX2WE1TCU -s 10.244.2.17/32 -m comment --comment "prod/checkout:http" -j KUBE-MARK-MASQ
-A KUBE-SEP-Q8D3VJ6KX2WE1TCU -p tcp -m comment --comment "prod/checkout:http" -m tcp -j DNAT --to-destination 10.244.2.17:8080
```

- **KUBE-SERVICES:** the entry chain, jumped to from PREROUTING and OUTPUT. It matches the ClusterIP and port.
- **KUBE-SVC-xxx:** one chain per Service port. The probabilities 1/3, then 1/2, then the rest give each of three backends an equal share.
- **KUBE-SEP-xxx:** one chain per endpoint. Its DNAT rule rewrites the destination to the pod IP and port.
- **KUBE-MARK-MASQ:** marks packets that need source NAT on the way out, such as traffic from outside the pod CIDR.

![Path of one packet in iptables mode, in two rows. First row: a packet to 10.96.45.12 port 80. KUBE-SERVICES matches the ClusterIP. The KUBE-SVC chain, highlighted in yellow, makes a random pick of a backend. Second row: the KUBE-SEP chain, also yellow, does DNAT to the pod IP. conntrack remembers the choice. The packet reaches the pod at 10.244.2.17 port 8080, shown in black.](../images/kubernetes-kube-proxy-internals/1796029478802-642786287.png)

*Only the first packet of a connection walks these chains. conntrack handles the rest.*

---

## 5. NodePort, Source IPs and Masquerade

For a NodePort Service, kube-proxy adds rules in `KUBE-NODEPORTS` that match the node port, such as 31080, and send traffic into the same KUBE-SVC chain. The backend may be on another node, so the packet is masqueraded: its source becomes the node IP, and the reply comes back the same way.

- **externalTrafficPolicy: Cluster:** the default. Any node accepts traffic and may forward it to a pod elsewhere. Load spreads evenly, but the pod sees a node IP, not the real client IP.
- **externalTrafficPolicy: Local:** only nodes with a ready local pod accept traffic. The client IP is kept, and kube-proxy serves a health check node port so cloud load balancers skip empty nodes.
- **internalTrafficPolicy: Local:** the same idea for traffic from inside the cluster.

> **Note**
> 
> In nftables mode, NodePort Services listen only on the node's primary IP addresses by default, and connecting to a NodePort through 127.0.0.1 does not work. Teams that relied on either behaviour in iptables mode should test before switching.

---

## 6. conntrack: Why Existing Connections Stick

The kernel's connection tracking table remembers the DNAT decision for each flow. Later packets of the same TCP connection skip the chains entirely and go to the same pod.

```bash
sudo conntrack -L -d 10.96.45.12 -p tcp
```

```plaintext
tcp      6 86391 ESTABLISHED src=10.244.1.40 dst=10.96.45.12 sport=51234 dport=80 src=10.244.2.17 dst=10.244.1.40 sport=8080 dport=51234 [ASSURED] mark=0 use=1
conntrack v1.4.8 (conntrack-tools): 1 flow entries have been shown.
```

The reply tuple shows the real backend, 10.244.2.17:8080. This is why removing a pod from the rules does not cut open keep alive connections, and why long lived connections such as gRPC can stay unbalanced after a scale up. For UDP, kube-proxy deletes stale entries itself when an endpoint goes away, which matters for DNS.

---

## 7. Vanya's Deploy Time Errors, Fixed Properly

Vanya started with kube-proxy's own metrics on a few nodes. The output below is from one worker; the sum and count are cumulative since kube-proxy started.

```bash
curl -s http://localhost:10249/metrics | grep -E 'kubeproxy_sync_proxy_rules_duration_seconds_(sum|count)'
```

```plaintext
kubeproxy_sync_proxy_rules_duration_seconds_sum 41873.52
kubeproxy_sync_proxy_rules_duration_seconds_count 6214
```

That is an average of about 6.7 seconds per sync, with more than 30,000 NAT rules per node. Meanwhile checkout pods exited the moment they received SIGTERM. For several seconds, some nodes still sent new connections to pods that no longer existed. Vanya fixed both sides:

1. **Stay alive while rules catch up:** add a preStop sleep of 10 seconds, so the pod keeps serving while it is removed from every node's rules.
2. **Shut down gracefully:** the app finishes in flight requests after SIGTERM, within a 45 second grace period.
3. **Report readiness honestly:** a readiness probe on `/ready` so new pods get traffic only when warm.
4. **Make syncs fast:** move node pools to nftables mode one pool at a time, after checking kernels were 5.13 or newer.
5. **Watch it:** alert when the sync duration p99 crosses 2 seconds.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
  namespace: prod
spec:
  replicas: 3
  selector:
    matchLabels:
      app: checkout
  template:
    metadata:
      labels:
        app: checkout
    spec:
      terminationGracePeriodSeconds: 45
      containers:
        - name: checkout
          image: registry.example.in/checkout:7.1.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /ready
              port: 8080
            periodSeconds: 5
          lifecycle:
            preStop:
              sleep:
                seconds: 10
```

*The sleep action in preStop needs Kubernetes 1.30 or newer. On older clusters use an exec hook that runs sleep.*

```yaml
apiVersion: kubeproxy.config.k8s.io/v1alpha1
kind: KubeProxyConfiguration
mode: "nftables"
clusterCIDR: "10.244.0.0/16"
metricsBindAddress: "0.0.0.0:10249"
nftables:
  minSyncPeriod: 1s
  syncPeriod: 30s
```

*On kubeadm clusters this lives in the `kube-proxy` ConfigMap in `kube-system`. Apply it, then run `kubectl -n kube-system rollout restart ds kube-proxy`.*

After the change, average sync time dropped below a second, and the next twenty checkout deploys finished without a single connection refused error.

> 💡 **What changed**
> 
> Vanya stopped thinking of a Service as a magic load balancer. It is a set of rules copied to 120 nodes, and copies take time to update. Giving pods a few seconds of grace and making syncs fast closed the window from both sides.

---

## 8. Common Myths

**✅ Pros**

- Reality: kube-proxy writes kernel rules; the kernel forwards the packets.
- Reality: existing rules keep working if kube-proxy stops; only updates pause.
- Reality: a ClusterIP is not bound to any interface; it exists only in NAT rules.
- Reality: conntrack pins a connection to one pod, so balancing is per connection.

**❌ Cons**

- Myth: every Service request passes through the kube-proxy process.
- Myth: if kube-proxy crashes, all Service traffic on that node dies at once.
- Myth: you can ping a ClusterIP to test if a Service is up.
- Myth: kube-proxy balances every request across pods.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pods exit instantly on SIGTERM | Errors during every rollout | preStop sleep plus graceful shutdown |
| Expecting client IPs with the default policy | Logs show node IPs only | Use externalTrafficPolicy: Local where needed |
| Flushing iptables on a node to debug | All Service rules vanish until the next sync | Read rules with iptables-save, never flush |
| Switching modes on all nodes at once | Surprises like NodePort changes hit everyone | Move one node pool at a time and test |
| Ignoring sync duration metrics | Slow syncs hide until a deploy fails | Alert on kubeproxy_sync_proxy_rules_duration_seconds |

---

## 10. Interview Questions on This Topic

Networking rounds for Kubernetes roles nearly always ask how a Service IP actually works.

| Question | What a strong answer includes |
|---|---|
| How does a ClusterIP reach a pod? | kube-proxy rules, KUBE-SVC and KUBE-SEP chains, DNAT, conntrack |
| iptables vs IPVS vs nftables? | Rule lists vs hash tables vs maps, sync cost at scale, kernel needs |
| Why are there errors during rollouts? | Endpoint removal delay across nodes, preStop and graceful shutdown |
| How do you keep the client IP? | externalTrafficPolicy Local and the health check node port |
| Can a cluster run without kube-proxy? | Yes, with an eBPF replacement such as Cilium |

#### A weak answer and a strong one

> kube-proxy is a proxy on each node that forwards traffic to pods using round robin.

> kube-proxy watches Services and EndpointSlices and programs kernel rules. In iptables mode, KUBE-SERVICES matches the ClusterIP, a KUBE-SVC chain picks a backend at random and a KUBE-SEP chain DNATs to the pod, after which conntrack keeps the flow on that pod. I once traced rollout errors to 6 second rule syncs, fixed them with a preStop sleep and moved node pools to nftables mode.

The strong answer explains the real mechanism and ties it to a production problem the candidate measured and solved.

---

## 11. Try This Today

Use a free kind cluster to see the rules for yourself in about 30 minutes.

- **Create a cluster:** run `kind create cluster`, then `kubectl create deployment web --image=nginx:1.27 --replicas=3` and `kubectl expose deployment web --port=80`.
- **Open a node:** run `docker exec -it kind-control-plane bash`.
- **Read the rules:** run `iptables-save -t nat | grep default/web` and find the KUBE-SVC and KUBE-SEP chains and their probabilities.
- **Scale and compare:** scale to 5 replicas and look again. Note how the probabilities change.
- **Check the mode:** run `curl -s localhost:10249/proxyMode` inside the node.

---

## 12. Key Takeaways

- kube-proxy watches Services and EndpointSlices and writes kernel rules; it does not forward packets itself.
- iptables is still the Linux default, nftables is GA and scales better, and IPVS is fading.
- KUBE-SERVICES, KUBE-SVC and KUBE-SEP chains pick a backend and DNAT to the pod IP.
- conntrack pins each connection to one pod, so balancing happens per connection.
- Rule updates take time across nodes, so pods need a preStop delay and graceful shutdown.
- Next up is **CNI Workflow**, which shows how each pod gets the IP address that these rules point to.
