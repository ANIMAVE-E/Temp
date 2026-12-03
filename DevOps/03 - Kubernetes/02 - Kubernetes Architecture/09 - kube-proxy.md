# kube-proxy

*Kubernetes › Kubernetes Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-kube-proxy

Charvi ran the platform team at a payments startup in Chennai. Their Kubernetes cluster had 60 nodes and close to 2,800 Services, because every merchant integration had grown its own little microservice. Most days it was fine. But every time the payments API was deployed, the error dashboard showed a spike of 502s for 10 to 15 seconds, about 1,800 failed requests per deploy, and the team deployed six times a day.

The pods were healthy. The readiness probes passed. The load balancer looked fine. After two weeks of guessing, Charvi logged into a node and timed how long it took for a deleted pod's IP to disappear from the node's network rules. It took 11 seconds. During those seconds, traffic kept going to pods that were already shutting down. The component responsible for those rules was kube-proxy, and this lesson explains how it works and how Charvi fixed it.

![Map of this topic. A black header node reads kube-proxy and points to six parts in a dashed box. What it is, Service rules on every node. The watch loop, Services and EndpointSlices. A packet's path, ClusterIP to pod IP. Proxy modes, iptables, IPVS and nftables. Charvi's deploy errors, slow rule syncs. Interview questions, what they really ask.](../images/kubernetes-kube-proxy/1796028494493-709143963.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What kube-proxy Is

> 💡 **In one line**
> 
> kube-proxy is the network agent on every node that watches Services and their EndpointSlices and programs the node's kernel packet rules, so that traffic sent to a Service's virtual IP is forwarded to one of the ready pods behind it.

A Service's ClusterIP, such as `10.96.141.22`, does not belong to any machine or network card. Nothing listens on it. It only works because every node has rules that say "if a packet is going to 10.96.141.22 port 80, rewrite it to one of these pod IPs". kube-proxy writes and updates those rules.

Despite the name, in its normal modes kube-proxy is **not in the data path**. Packets do not pass through the kube-proxy process. The Linux kernel does the forwarding, using rules kube-proxy wrote earlier. The old userspace mode, where kube-proxy really did proxy every connection, has been removed from Kubernetes.

---

## 2. The Watch Loop

![The kube-proxy control loop from top to bottom. The kube-apiserver in black holds Services and EndpointSlices. kube-proxy on each node, in yellow, watches for changes. It writes kernel rules on the node, using iptables or nftables. As a result, traffic reaches ready pods on any node in the cluster, shown in black.](../images/kubernetes-kube-proxy/1796028495588-707218482.png)

*kube-proxy turns API objects into kernel rules, separately on every node.*

- **Services:** give kube-proxy the virtual IP, ports and options such as session affinity and traffic policy.
- **EndpointSlices:** list the pod IPs and ports behind each Service and whether each one is ready. The EndpointSlice controller updates them as pods come and go.
- **Sync:** when either changes, kube-proxy recomputes the rules for its node and writes them to the kernel.

On a kubeadm cluster kube-proxy runs as a DaemonSet with one pod per node, and its settings live in a ConfigMap. The output below is from a 60 node cluster; your numbers will differ.

```bash
kubectl -n kube-system get ds kube-proxy
kubectl -n kube-system get cm kube-proxy -o jsonpath='{.data.config\.conf}' | grep -E '^mode'
```

*Check that one kube-proxy pod runs per node, and read the configured mode.*

```plaintext
NAME         DESIRED   CURRENT   READY   UP-TO-DATE   AVAILABLE   NODE SELECTOR            AGE
kube-proxy   60        60        60      60           60          kubernetes.io/os=linux   214d
mode: ""
```

An empty mode means the default, which is iptables on Linux. You can confirm what a node is really using from the node itself; kube-proxy serves metrics on port 10249 and a health check on port 10256.

```bash
curl -s http://localhost:10249/proxyMode; echo
```

```plaintext
iptables
```

---

## 3. A Packet's Path in iptables Mode

Follow one request from a client pod to the payments API Service.

![Packet path in iptables mode, in two rows. First row, left to right: a client pod calls 10.96.141.22 port 80. The KUBE-SERVICES chain matches the ClusterIP. The KUBE-SVC chain, in yellow, picks one endpoint. Second row: the KUBE-SEP chain, in yellow, does DNAT to 10.244.3.17 port 8080. Then conntrack remembers the connection so replies go back the same way, shown in black.](../images/kubernetes-kube-proxy/1796028496685-786314104.png)

*The kernel does the load balancing. kube-proxy only wrote the rules.*

You can read these rules on any node. This is from a worker in Charvi's cluster, filtered to one Service with three ready pods.

```bash
sudo iptables-save -t nat | grep 'prod/payments-api:http'
```

*The output below is trimmed to the main lines. The full output also has KUBE-MARK-MASQ lines and one DNAT line per endpoint.*

```plaintext
-A KUBE-SERVICES -d 10.96.141.22/32 -p tcp -m comment --comment "prod/payments-api:http cluster IP" -m tcp --dport 80 -j KUBE-SVC-7KXQ3RMVZ2TNQ4HE
-A KUBE-SVC-7KXQ3RMVZ2TNQ4HE -m comment --comment "prod/payments-api:http -> 10.244.3.17:8080" -m statistic --mode random --probability 0.33333333349 -j KUBE-SEP-QZ5DWJ3H7B2LXK4N
-A KUBE-SVC-7KXQ3RMVZ2TNQ4HE -m comment --comment "prod/payments-api:http -> 10.244.7.42:8080" -m statistic --mode random --probability 0.50000000000 -j KUBE-SEP-M3TR8VYC6PDLJ2WF
-A KUBE-SVC-7KXQ3RMVZ2TNQ4HE -m comment --comment "prod/payments-api:http -> 10.244.12.9:8080" -j KUBE-SEP-H8NWB4KE5ZJQ7TXA
-A KUBE-SEP-QZ5DWJ3H7B2LXK4N -p tcp -m comment --comment "prod/payments-api:http" -m tcp -j DNAT --to-destination 10.244.3.17:8080
```

- **KUBE-SERVICES:** the entry chain. Each Service port gets one line that matches its ClusterIP and port.
- **KUBE-SVC-...:** one chain per Service port. The `statistic --mode random` lines spread new connections: one third to the first pod, then half of the rest to the second, and whatever remains to the third. That gives an even split.
- **KUBE-SEP-...:** one chain per endpoint, which does the actual DNAT to the pod IP and port.
- **conntrack:** the kernel's connection tracking table. Once a connection is assigned a pod, every packet of that connection keeps going to the same pod, and replies are translated back.

> **Note**
> 
> Because choices are made per new connection, a client that keeps one long lived connection open, such as a gRPC channel, sticks to one pod. That is a common reason for uneven load across replicas.

---

## 4. Proxy Modes Compared

| Mode | How it works | Good for | Watch out for |
|---|---|---|---|
| iptables | Netfilter chains like the ones above; default on Linux | Most small and medium clusters | Large rule sets get slower to rewrite as Services grow |
| ipvs | Kernel IPVS virtual servers with real load balancing algorithms | Older large clusters | The project now steers new users towards nftables instead |
| nftables | One nftables table updated incrementally; generally available since Kubernetes 1.33 | Large clusters with many Services and frequent changes | Needs a recent kernel (5.13 or later) and nft based tooling to inspect |
| kernelspace | Windows Host Networking Service rules | Windows nodes | Different debugging tools from Linux |
| No kube-proxy | A CNI such as Cilium handles Services with eBPF | Teams already standardising on that CNI | Debugging moves to the CNI's own tools |

Managed services make their own choices. EKS installs kube-proxy as a managed add on, while GKE clusters using Dataplane V2 handle Services with eBPF and do not run kube-proxy.

---

## 5. What kube-proxy Does Not Do

Many debugging sessions go wrong because people blame kube-proxy for something it never touches.

| Problem | Usually owned by | Why not kube-proxy |
|---|---|---|
| Service name does not resolve | CoreDNS | kube-proxy handles IPs, not names |
| Pod to pod traffic across nodes fails | The CNI plugin | Pod IP routing is the CNI's job |
| LoadBalancer has no external IP | Cloud controller manager or a load balancer controller | kube-proxy only handles traffic once it reaches a node |
| Ingress path routing is wrong | The Ingress or Gateway controller | kube-proxy works at layer 4, not HTTP paths |

Two Service options do change kube-proxy's rules. `sessionAffinity: ClientIP` sends a client's connections to the same pod. `externalTrafficPolicy: Local` on a NodePort or LoadBalancer Service sends outside traffic only to pods on the node that received it, which keeps the real client IP but can spread load unevenly.

---

## 6. Charvi's Deploy Errors, Fixed Properly

Measuring showed the real problem. With 2,800 Services, each node's NAT table had about 46,000 lines, and every endpoint change meant a long iptables rewrite. A sync took around 11 seconds, so traffic kept reaching pods that had already begun shutting down.

```bash
sudo iptables-save -t nat | wc -l
curl -s http://localhost:10249/metrics | grep -E 'kubeproxy_sync_proxy_rules_duration_seconds_(sum|count)'
```

*Count NAT rules on one node, then read how many syncs kube-proxy has done and how many seconds they took in total.*

```plaintext
46218
kubeproxy_sync_proxy_rules_duration_seconds_sum 50523.6
kubeproxy_sync_proxy_rules_duration_seconds_count 4812
```

Dividing the sum by the count gives an average sync time of about 10.5 seconds on that node.

1. **Check the kernel:** all node images ran Ubuntu 24.04 with a 6.8 kernel, well above what nftables mode needs.
2. **Test first:** Charvi created a staging cluster on Kubernetes 1.33 with `mode: "nftables"` and replayed a day of deploys.
3. **Switch the config:** edited the kube-proxy ConfigMap with the configuration below.
4. **Roll it out:** `kubectl -n kube-system rollout restart ds kube-proxy`, one node at a time, watching error rates.
5. **Fix the app side too:** added a readiness probe and a short preStop sleep so pods stop getting new traffic before they exit.
6. **Verify:** `curl -s localhost:10249/proxyMode` printed `nftables` on every node, and the next six deploys showed zero 502s.

```yaml
apiVersion: kubeproxy.config.k8s.io/v1alpha1
kind: KubeProxyConfiguration
mode: "nftables"
clusterCIDR: "10.244.0.0/16"
metricsBindAddress: "0.0.0.0:10249"
conntrack:
  maxPerCore: 65536
```

*The config.conf key inside the kube-proxy ConfigMap. Exposing metrics on all addresses lets Prometheus scrape them; restrict it with network policy.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payments-api
  namespace: prod
spec:
  replicas: 3
  selector:
    matchLabels:
      app: payments-api
  template:
    metadata:
      labels:
        app: payments-api
    spec:
      terminationGracePeriodSeconds: 40
      containers:
        - name: api
          image: registry.example.com/payments-api:2.14.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
            periodSeconds: 5
          lifecycle:
            preStop:
              exec:
                command: ["sh", "-c", "sleep 15"]
```

*The preStop sleep keeps the old pod serving while every node's kube-proxy removes it from the rules.*

> 💡 **What changed**
> 
> The cluster did not need more nodes. kube-proxy's job, turning EndpointSlice changes into kernel rules on 60 nodes, had simply become slow in iptables mode at that scale. A mode built for incremental updates, plus a graceful shutdown in the app, closed the gap between a pod leaving and the rules catching up.

---

## 7. Myths and Mistakes

**✅ Pros**

- Reality: in iptables, IPVS and nftables modes the kernel forwards packets; kube-proxy only writes rules.
- Reality: Service names are resolved by CoreDNS; kube-proxy only knows IPs.
- Reality: kube-proxy balances per new connection, so long lived connections can stick to one pod.
- Reality: some clusters run without kube-proxy because the CNI handles Services with eBPF.

**❌ Cons**

- Myth: every Service packet passes through the kube-proxy process.
- Myth: kube-proxy is what makes my-svc.default.svc.cluster.local resolve.
- Myth: kube-proxy balances every single request evenly across pods.
- Myth: a Kubernetes cluster cannot route Services without kube-proxy.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pinging a ClusterIP to test a Service | ICMP usually fails even when the Service works | Test the real port with curl or nc |
| Blaming kube-proxy for DNS errors | Hours spent on the wrong component | Check CoreDNS first with nslookup from a pod |
| No readiness probe or preStop delay | Errors during every rollout | Add both so pods drain before exiting |
| Flushing iptables on a node by hand | Service traffic on that node breaks | Restart the kube-proxy pod and let it rebuild rules |
| Switching modes on all nodes at once | A bad setting hits the whole cluster | Roll out node by node and watch errors |

---

## 8. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does kube-proxy do? | Watches Services and EndpointSlices and programs node kernel rules for virtual IPs |
| Is kube-proxy in the data path? | No in iptables, IPVS and nftables modes; the kernel forwards packets |
| How does iptables mode balance load? | KUBE-SVC chains with random probability per new connection, then DNAT in KUBE-SEP |
| Why might one pod get most traffic? | Long lived connections, conntrack, or externalTrafficPolicy Local |
| iptables vs nftables mode? | nftables updates incrementally and scales better with many Services |

#### A weak answer and a strong one

> kube-proxy is a proxy that forwards traffic to pods.

> kube-proxy runs on every node, usually as a DaemonSet. It watches Services and EndpointSlices and writes kernel rules, iptables by default, so a ClusterIP is DNATed to a ready pod IP. It is not in the data path; conntrack keeps a connection on one pod. In a cluster with about 2,800 Services, slow iptables syncs caused 502s during deploys, and moving to nftables mode with a preStop delay fixed it.

The strong answer explains the mechanism, corrects the "proxy" misunderstanding, and closes with a measured, real fix.

---

## 9. Try This Today

Use a free kind cluster to see the rules kube-proxy writes.

- **Create a cluster:** `kind create cluster --name proxy-lab`.
- **Create a Service:** `kubectl create deployment web --image=nginx --replicas=3` then `kubectl expose deployment web --port=80`.
- **Read the rules:** `docker exec proxy-lab-control-plane iptables-save -t nat | grep 'default/web'` and find the three KUBE-SEP lines and their probabilities.
- **Watch them change:** scale to 5 replicas with `kubectl scale deployment web --replicas=5` and run the same command again. Note how the probabilities changed.

---

## 10. Key Takeaways

- kube-proxy runs on every node and turns Services and EndpointSlices into kernel rules.
- A ClusterIP is a virtual IP; the kernel DNATs it to a ready pod IP.
- iptables is the default mode, nftables scales better for large clusters, and some CNIs replace kube-proxy entirely.
- kube-proxy does not do DNS, pod routing or HTTP routing.
- Slow rule updates plus no graceful shutdown cause errors during deploys; fix both sides.
- Next up is **Container Runtime**, which explains containerd and CRI-O, the software the kubelet asks to actually run your containers.
