# Cluster DNS

*Kubernetes › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-cluster-dns

Esha was the platform engineer at a quick commerce startup in Hyderabad. The team had just moved the checkout service from a group of EC2 machines to an Amazon EKS cluster, 40 Pods behind one Service. The move went smoothly on paper. Then the dashboards came in. Checkout p99 latency had jumped from 180 ms to 420 ms, and about 1 in 300 requests simply hung for 5 seconds before finishing.

The application code had not changed. CPU was fine, memory was fine, the database was fine. What had changed was something nobody had looked at: how names get resolved inside a Pod. When Esha finally checked the CoreDNS metrics, the cluster DNS Pods were answering about 9,000 queries a second, and most of the answers were *NXDOMAIN*, meaning the name does not exist. Every single call to the payment gateway was creating 10 DNS queries. This lesson explains why, and how Esha brought it down to 2.

![Map of this topic. At the top is Cluster DNS. Below it are six parts: the DNS Service, kube-dns and kubelet settings. Record types, A, SRV, headless and CNAME. Search list and ndots, the hidden query cost. Testing from a Pod with nslookup and dig. dnsPolicy and dnsConfig, changing the defaults. And interview questions, what they really ask.](../images/kubernetes-cluster-dns/1796028883013-637845689.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cluster DNS Is

> 💡 **In one line**
> 
> Cluster DNS is the DNS server that runs inside every Kubernetes cluster, gives each Service a predictable name like `orders.shop.svc.cluster.local`, and is set as the resolver for every Pod so that apps can find each other by name instead of by IP.

Pod IPs change every time a Pod restarts, and even Service ClusterIPs differ between clusters. Hardcoding either one breaks the moment you redeploy or move to a new cluster. Cluster DNS solves this by turning stable names into current IPs on demand.

Kubernetes itself only defines the rules: which names must exist and what they must return. The actual server is an add on. Today that server is almost always **CoreDNS**, which kubeadm, EKS and AKS install by default. GKE is the main exception: it runs its own kube-dns deployment or Cloud DNS instead. You will go inside CoreDNS in the next topic; here you learn the contract every Pod relies on.

---

## 2. How a Pod Gets Its DNS Settings

Nothing inside your container image decides where DNS queries go. The **kubelet** writes `/etc/resolv.conf` into every container when the Pod starts. It uses two settings from its own configuration.

```yaml
apiVersion: kubelet.config.k8s.io/v1beta1
kind: KubeletConfiguration
clusterDNS:
  - 10.96.0.10
clusterDomain: cluster.local
```

*On a kubeadm built node this lives in `/var/lib/kubelet/config.yaml`. Managed services like EKS set the same two fields for you.*

- **clusterDNS:** the IP written as `nameserver`. It is the ClusterIP of the DNS Service. kubeadm uses `10.96.0.10`; on EKS it is `10.100.0.10` or `172.20.0.10` depending on the VPC range.
- **clusterDomain:** the suffix for all cluster names, almost always `cluster.local`.

The DNS Service is still called `kube-dns` for backward compatibility, even when CoreDNS runs behind it. On Esha's EKS cluster:

```bash
kubectl get svc kube-dns -n kube-system
kubectl exec -n checkout deploy/checkout -- cat /etc/resolv.conf
```

```plaintext
NAME       TYPE        CLUSTER-IP    EXTERNAL-IP   PORT(S)                  AGE
kube-dns   ClusterIP   172.20.0.10   <none>        53/UDP,53/TCP,9153/TCP   212d

search checkout.svc.cluster.local svc.cluster.local cluster.local ap-south-1.compute.internal
nameserver 172.20.0.10
options ndots:5
```

Three lines decide everything. `nameserver` points at the kube-dns Service. `search` lists suffixes to try for short names, starting with the Pod's own namespace (`checkout`) and ending with the node's own search domain. `options ndots:5` decides when those suffixes are tried. Remember that last line; it is the root of Esha's problem.

![How a lookup travels. The app in a Pod asks for inventory.stock. The resolver reads /etc/resolv.conf, which says nameserver 172.20.0.10. The query goes to the kube-dns Service, a ClusterIP on port 53. kube-proxy sends it to one of the CoreDNS Pods, highlighted in yellow, which watch Services and EndpointSlices. From there it splits two ways: a cluster name is answered from API data, shown as the final outcome, and any other name is forwarded to the upstream DNS server.](../images/kubernetes-cluster-dns/1796028884583-641631406.png)

*Cluster DNS is ordinary Pods behind an ordinary Service. It answers cluster names itself and forwards the rest.*

---

## 3. The Records Cluster DNS Creates

The Kubernetes DNS specification defines which records must exist. These are the ones you will use every week.

| Object | DNS name | What it returns |
|---|---|---|
| Normal Service | orders.shop.svc.cluster.local | A record with the Service ClusterIP |
| Headless Service (clusterIP: None) | ledger-db.payments.svc.cluster.local | A records with every ready Pod IP |
| Named Service port | _grpc._tcp.inventory.stock.svc.cluster.local | SRV record with port number and target name |
| StatefulSet Pod behind a headless Service | ledger-db-0.ledger-db.payments.svc.cluster.local | A record with that one Pod's IP |
| ExternalName Service | paygate.checkout.svc.cluster.local | CNAME to the external host you set |
| Any Pod (if enabled) | 10-0-12-37.payments.pod.cluster.local | A record with that Pod IP |

The pattern is always `<service>.<namespace>.svc.<cluster domain>`. Inside the same namespace, the short name `orders` is enough because of the search list. From another namespace, use at least `orders.shop`, and preferably the full name.

An SRV record is useful when a client needs the port as well as the address. Its name is built from the port name and protocol, so the port in the Service spec must have a `name`.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: inventory
  namespace: stock
spec:
  selector:
    app: inventory
  ports:
    - name: grpc
      port: 50051
      targetPort: 50051
      protocol: TCP
```

*Because the port is named `grpc`, the SRV record `_grpc._tcp.inventory.stock.svc.cluster.local` exists.*

---

## 4. Search Domains and ndots: The Hidden Cost

The resolver in your container (glibc or musl) follows one rule. If the name has **fewer dots than ndots**, it tries every search suffix first and the name as written last. If it has at least that many dots, it tries the name as written first.

With `ndots:5`, almost every real world hostname counts as short. `api.paygate.in` has only 2 dots. So for one lookup the resolver sends these names, each as an A and an AAAA query:

```plaintext
api.paygate.in.checkout.svc.cluster.local    NXDOMAIN
api.paygate.in.svc.cluster.local             NXDOMAIN
api.paygate.in.cluster.local                 NXDOMAIN
api.paygate.in.ap-south-1.compute.internal   NXDOMAIN
api.paygate.in                               answer
```

*The order the resolver tries names in Esha's Pods. Five names, two record types each, 10 queries.*

![The ndots decision for an external name. Top row: the app asks for api.paygate.in. The resolver checks if the name has fewer dots than ndots, and 2 is less than 5, highlighted in yellow. So it tries the search list first, four suffixes. Bottom row: four NXDOMAIN answers, 8 wasted queries, shown in grey. Then the absolute name is tried last and the answer comes after 10 queries.](../images/kubernetes-cluster-dns/1796028886221-901114926.png)

*With ndots set to 5, every external hostname pays for the search list before it gets a real answer.*

Why is the default 5? So that names like `orders.shop.svc` still work through the search list. It favours convenience inside the cluster over efficiency for outside names. Each extra query is fast, but 40 Pods making thousands of calls a minute add up, and any lost UDP reply makes the glibc resolver wait its default 5 second timeout before retrying. That was Esha's 5 second hang.

---

## 5. Testing DNS From Inside a Pod

Always test from inside the cluster. Your laptop does not use cluster DNS. The Kubernetes docs use a small test image with `nslookup` and `dig` installed.

```bash
kubectl run dnsutils -n checkout --image=registry.k8s.io/e2e-test-images/jessie-dnsutils:1.3 --restart=Never --command -- sleep 3600
kubectl exec -n checkout dnsutils -- nslookup inventory.stock
```

*Start a throwaway Pod in the same namespace as the app, then resolve a name exactly as the app would.*

```plaintext
Server:		172.20.0.10
Address:	172.20.0.10#53

Name:	inventory.stock.svc.cluster.local
Address: 172.20.88.41
```

The `Server` line proves the query went to cluster DNS. The address should match the Service's ClusterIP in `kubectl get svc -n stock`. Now check the SRV record and a headless Service:

```bash
kubectl exec -n checkout dnsutils -- dig +short SRV _grpc._tcp.inventory.stock.svc.cluster.local
kubectl exec -n checkout dnsutils -- dig +short ledger-db.payments.svc.cluster.local
```

```plaintext
0 100 50051 inventory.stock.svc.cluster.local.
10.0.12.37
10.0.14.112
```

The SRV answer reads priority 0, weight 100, port 50051, target name. The headless Service returns two Pod IPs directly, because there is no ClusterIP. When a lookup fails, check in this order: does the Service exist in that namespace, are the CoreDNS Pods running (`kubectl get pods -n kube-system -l k8s-app=kube-dns`), and is a NetworkPolicy blocking egress on port 53 UDP and TCP.

---

## 6. dnsPolicy and dnsConfig

Every Pod spec has a `dnsPolicy` field. Most people never set it, which is fine, but you must know what each value does.

| dnsPolicy | Where queries go | When to use it |
|---|---|---|
| ClusterFirst (the default) | Cluster DNS; it forwards non cluster names upstream | Almost every workload |
| Default | The node's own resolv.conf, no cluster names | Pods that must not depend on cluster DNS |
| ClusterFirstWithHostNet | Cluster DNS, even with hostNetwork: true | Host network Pods that still need Service names |
| None | Only what you write in dnsConfig | Fully custom resolvers |

> **Note**
> 
> The value named `Default` is not the default. A Pod with no dnsPolicy gets `ClusterFirst`. Also, a Pod with `hostNetwork: true` and ClusterFirst quietly falls back to the node's resolver, which is why ClusterFirstWithHostNet exists.

`dnsConfig` adds to whatever the policy produces. You can add nameservers, search domains and resolver options. Here is the change Esha shipped:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
  namespace: checkout
spec:
  replicas: 40
  selector:
    matchLabels:
      app: checkout
  template:
    metadata:
      labels:
        app: checkout
    spec:
      dnsPolicy: ClusterFirst
      dnsConfig:
        options:
          - name: ndots
            value: "2"
      containers:
        - name: checkout
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/checkout:2.14.0
          ports:
            - containerPort: 8080
```

*The `value` must be a string, so quote the number.*

```plaintext
search checkout.svc.cluster.local svc.cluster.local cluster.local ap-south-1.compute.internal
nameserver 172.20.0.10
options ndots:2
```

*The new /etc/resolv.conf inside a checkout Pod after the rollout.*

---

## 7. Esha's Latency, Fixed Properly

Esha did not guess. The fix followed a short, repeatable process that took one afternoon.

1. **Measure:** read `coredns_dns_requests_total` and `coredns_dns_responses_total` by rcode from the CoreDNS metrics on port 9153. About 80% of answers were NXDOMAIN.
2. **Reproduce:** from the dnsutils Pod, resolve `api.paygate.in` and watch the search list walk, as in section 4.
3. **Fix internal names:** change `inventory.stock` in the app config to the full name `inventory.stock.svc.cluster.local`.
4. **Lower ndots:** roll out `ndots: "2"` through dnsConfig, as in section 6.
5. **Verify:** check `/etc/resolv.conf` in a new Pod and run the lookups again.
6. **Watch for a week:** compare CoreDNS query rate and checkout p99 before and after.

With ndots at 2, `api.paygate.in` is tried as written first, so one lookup is 2 queries instead of 10. The full internal name has 4 dots and resolves on the first try. CoreDNS traffic fell from about 9,000 to about 2,100 queries a second, checkout p99 came back to 195 ms, and the 5 second hangs dropped from 1 in 300 requests to a handful a day.

> 💡 **What changed**
> 
> Not the cluster and not the code paths. Esha changed how names were written and how the resolver treated them. Most Kubernetes DNS problems are not broken DNS. They are working DNS doing far more work than anyone expected.

---

## 8. Common Myths

**✅ Pros**

- Reality: cluster DNS is normal Pods behind a normal Service, debugged with kubectl like any app.
- Reality: short names only work inside the same namespace; other namespaces need at least name.namespace.
- Reality: ndots:5 makes most external lookups walk the whole search list first.
- Reality: a NetworkPolicy that blocks port 53 breaks every name lookup in that Pod.

**❌ Cons**

- Myth: Service names resolve by some special Kubernetes magic outside the cluster's Pods.
- Myth: a bare Service name works from any namespace.
- Myth: external hostnames go straight to the internet resolver.
- Myth: network policies only affect application traffic, never DNS.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Testing DNS from the laptop | The laptop uses office or ISP DNS, not cluster DNS | Test from a Pod in the same namespace |
| Using a bare Service name across namespaces | NXDOMAIN, because the search list starts with your own namespace | Use service.namespace.svc.cluster.local |
| Setting dnsPolicy: Default expecting normal behaviour | Service names stop resolving | Leave it unset or use ClusterFirst |
| Default deny egress policy without a DNS rule | Every lookup times out | Allow UDP and TCP 53 to kube-dns Pods |
| Unnamed Service ports | No SRV records for clients that need them | Give every port a name |
| Ignoring ndots for chatty apps | Many wasted queries and slow tail latency | Use full names, lower ndots, or add NodeLocal DNSCache |

---

## 10. Interview Questions on This Topic

Cluster DNS questions test whether you understand that name resolution is a real system with real costs.

| Question | What a strong answer includes |
|---|---|
| How does a Pod know which DNS server to use? | kubelet writes resolv.conf from clusterDNS and clusterDomain |
| What is the FQDN of a Service? | service.namespace.svc.cluster.local |
| Headless versus normal Service in DNS? | Pod IPs instead of one ClusterIP; per Pod names for StatefulSets |
| What does ndots:5 do? | Names with fewer than 5 dots try the search list first, causing extra queries |
| DNS fails in one namespace only. Where do you look? | NetworkPolicy egress on port 53, dnsPolicy, the Service name and namespace |

#### A weak answer and a strong one

> Kubernetes has a DNS so Pods can talk to Services by name. It uses CoreDNS.

> The kubelet writes each Pod's resolv.conf with the kube-dns Service IP, the search list starting with the Pod's namespace, and ndots:5. CoreDNS watches Services and EndpointSlices and answers names like orders.shop.svc.cluster.local, and forwards everything else upstream. On one project, ndots:5 turned every payment gateway call into 10 queries, so we used full names and set ndots to 2 through dnsConfig, and CoreDNS load dropped by about three quarters.

The strong answer explains the mechanism, names the exact files and fields, and ends with a real trade off the candidate has handled.

---

## 11. Try This Today

Use kind or minikube on your laptop, both free, and spend about 20 minutes.

- **Create a Service:** `kubectl create deployment web --image=nginx:1.27` then `kubectl expose deployment web --port=80`.
- **Start dnsutils:** run the dnsutils Pod from section 5 in the `default` namespace.
- **Read resolv.conf:** `kubectl exec dnsutils -- cat /etc/resolv.conf` and note the nameserver and ndots.
- **Resolve three ways:** `web`, `web.default` and `web.default.svc.cluster.local`, and confirm all three match the ClusterIP.
- **Break it on purpose:** create a namespace `other`, run dnsutils there and resolve `web`. It fails. Then resolve `web.default` and it works.
- **Clean up:** `kubectl delete pod dnsutils` in both namespaces.

---

## 12. Key Takeaways

- Cluster DNS gives every Service a stable name of the form service.namespace.svc.cluster.local.
- The kubelet writes each Pod's resolv.conf from its clusterDNS and clusterDomain settings.
- The DNS Service is still called kube-dns even though CoreDNS answers behind it.
- Headless Services return Pod IPs, named ports create SRV records, ExternalName creates a CNAME.
- ndots:5 sends most external names through the whole search list first; full names and a lower ndots fix it.
- dnsPolicy defaults to ClusterFirst, and the policy named Default is not the default.
- Next up is **CoreDNS**, which opens the DNS server itself: the Corefile, its plugins, caching, forwarding and how to scale and debug it.
