# DNS

*Kubernetes › Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-dns

Yuvan worked on the platform team of an edtech company in Noida that ran online entrance exams. On results day, about 1.8 lakh students logged in within 30 minutes, and the notifier service sent each one an SMS with their score through an external SMS gateway. The notifier pods looked fine on CPU and memory. Yet the SMS queue kept growing, and by 10:20 AM more than 11,000 messages were over 20 minutes late.

The traces showed something odd. Calls to the SMS gateway took 40 milliseconds once connected, but some calls spent up to 5 seconds before connecting at all. The two CoreDNS pods in the EKS cluster were at 100% CPU, answering about 46,000 queries per second. Most of the answers were `NXDOMAIN`, which means "this name does not exist". The cluster was busy answering questions nobody meant to ask.

Fixing it needed one change to a pod spec, but finding that change needed an understanding of how DNS works inside Kubernetes. That is this topic.

![Map of this topic. A black header node reads DNS and points to six parts in a dashed box. CoreDNS, the cluster's DNS server, in yellow. The naming scheme, service, namespace, svc. resolv.conf and ndots, how short names expand. Corefile and policies, plugins, dnsPolicy and dnsConfig, in yellow. Yuvan's results day, 10 queries per lookup. And interview questions, what they really ask, in grey.](../images/kubernetes-dns/1796028859987-276795704.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Kubernetes DNS Is

> 💡 **In one line**
> 
> Kubernetes DNS is a DNS server running inside the cluster, CoreDNS on almost every modern cluster, that gives every Service a predictable name and answers lookups from pods using live data from the API server.

CoreDNS runs as a Deployment named `coredns` in the `kube-system` namespace. In front of it sits a Service that is still called `kube-dns`, a name kept from the older kube-dns add on so that nothing else had to change. The kubelet writes that Service's IP into every pod's `/etc/resolv.conf`.

```bash
kubectl -n kube-system get svc kube-dns
kubectl -n kube-system get pods -l k8s-app=kube-dns
```

*Find the DNS Service and the CoreDNS pods behind it. Both share the label `k8s-app=kube-dns`.*

```plaintext
NAME       TYPE        CLUSTER-IP    EXTERNAL-IP   PORT(S)                  AGE
kube-dns   ClusterIP   172.20.0.10   <none>        53/UDP,53/TCP,9153/TCP   412d
NAME                       READY   STATUS    RESTARTS   AGE
coredns-5b8cc885bc-7tq2d   1/1     Running   0          38d
coredns-5b8cc885bc-xk9vn   1/1     Running   0          38d
```

This is from Yuvan's EKS cluster in ap-south-1; your IPs and names will differ. Port 53 serves DNS over UDP and TCP. Port 9153 serves Prometheus metrics, which is where Yuvan saw the 46,000 queries per second.

---

## 2. The Naming Scheme

Every name follows a fixed pattern, so you can work out any address without looking it up. The default cluster domain is `cluster.local`.

| What you look up | Example name | What comes back |
|---|---|---|
| Normal Service | results.exams.svc.cluster.local | A record with the ClusterIP |
| Headless Service | mongo.exams.svc.cluster.local | A records for each ready pod IP |
| Named port of a Service | _http._tcp.results.exams.svc.cluster.local | SRV record with port number and target |
| StatefulSet pod via headless Service | mongo-0.mongo.exams.svc.cluster.local | A record for that one pod |
| ExternalName Service | smsgw.exams.svc.cluster.local | CNAME to the outside host name |
| Reverse lookup of a ClusterIP | PTR for 172.20.41.9 | results.exams.svc.cluster.local |

Read the Service name from left to right: **service**, then **namespace**, then `svc` to mark it as a Service, then the cluster domain. If the cluster has IPv6 enabled, Services also get AAAA records.

---

## 3. Inside a Pod: resolv.conf, search and ndots

Short names work because of the search list in each pod. Here is the file from a notifier pod in the `exams` namespace.

```bash
kubectl -n exams exec deploy/notifier -- cat /etc/resolv.conf
```

```plaintext
search exams.svc.cluster.local svc.cluster.local cluster.local ap-south-1.compute.internal
nameserver 172.20.0.10
options ndots:5
```

- **nameserver:** the ClusterIP of the kube-dns Service.
- **search:** suffixes the resolver adds to a name. The first three come from Kubernetes. The last one is inherited from the EKS node.
- **ndots:5:** if a name has fewer than 5 dots, try it with every search suffix first, and only then as typed.

That rule is great for short internal names: `results` becomes `results.exams.svc.cluster.local` on the first try. It is bad for external names. `api.smsgateway.example.com` has only 3 dots, so a glibc based resolver tries four wrong names before the right one, and it asks for both A and AAAA records each time.

![How one external lookup expands, in two rows. First row, left to right: the app looks up the SMS host, api.smsgateway.example.com. It has only 3 dots, fewer than ndots 5, so the search list goes first, shown in yellow. Four suffixes are tried and each is NXDOMAIN. Second row: the name is tried as typed and the real answer comes back. In black: 10 queries in total, A and AAAA for each attempt.](../images/kubernetes-dns/1796028860967-642090047.png)

*With ndots:5, one external lookup can turn into 10 DNS queries.*

Multiply that by thousands of SMS calls a second and you get Yuvan's 46,000 queries per second, about 80% of them NXDOMAIN.

---

## 4. Record Types in Practice

Use the dnsutils test image to see real answers. Note that `dig` ignores the search list unless you pass `+search`, while `nslookup` uses it.

```bash
kubectl -n exams run dnsutils --image=registry.k8s.io/e2e-test-images/jessie-dnsutils:1.3 --restart=Never --command -- sleep 3600
kubectl -n exams exec dnsutils -- dig +short results.exams.svc.cluster.local
kubectl -n exams exec dnsutils -- dig +short SRV _http._tcp.results.exams.svc.cluster.local
kubectl -n exams exec dnsutils -- dig +short +search mongo
```

*An A lookup for a normal Service, an SRV lookup for its port named http, and a search list lookup for a headless Service.*

```plaintext
172.20.41.9
0 100 8080 results.exams.svc.cluster.local.
10.0.18.77
10.0.27.140
10.0.33.12
```

- **A record:** one ClusterIP for the normal `results` Service.
- **SRV record:** priority 0, weight 100, port 8080, and the target name. Clients that read SRV records learn the port without hardcoding it.
- **Headless answer:** three pod IPs for `mongo`, one per ready replica.

---

## 5. CoreDNS and the Corefile

CoreDNS is built from plugins, and its configuration file, the Corefile, lives in a ConfigMap. Every query flows through the plugins listed for the zone.

```bash
kubectl -n kube-system get configmap coredns -o jsonpath='{.data.Corefile}'
```

```plaintext
.:53 {
    errors
    health {
        lameduck 5s
    }
    ready
    kubernetes cluster.local in-addr.arpa ip6.arpa {
        pods insecure
        fallthrough in-addr.arpa ip6.arpa
    }
    prometheus :9153
    forward . /etc/resolv.conf
    cache 30
    loop
    reload
    loadbalance
}
```

This is close to what EKS and kubeadm clusters ship; yours may differ slightly by provider and version.

- **kubernetes:** answers names under `cluster.local` and reverse lookups, using Services and EndpointSlices it watches through the API server.
- **forward:** sends every other name to the resolvers in the node's `/etc/resolv.conf`, which on EKS is the VPC DNS resolver.
- **cache 30:** keeps answers for up to 30 seconds, which takes load off the upstream resolver.
- **prometheus:** exposes metrics such as `coredns_dns_requests_total` on port 9153.
- **loop, reload, loadbalance:** detect forwarding loops, reload the Corefile when the ConfigMap changes, and shuffle the order of A records.

![CoreDNS architecture from top to bottom. A pod has nameserver 172.20.0.10 and sends its query to the kube-dns Service on port 53 over UDP and TCP. The Service forwards to the CoreDNS pods, in yellow, which run plugins from the Corefile. The kubernetes plugin, in yellow, answers cluster.local names using the kube-apiserver, shown in black, which holds Services and EndpointSlices. The forward plugin sends other names to an upstream resolver, shown in black, such as VPC DNS or company DNS.](../images/kubernetes-dns/1796028861963-966769586.png)

*Cluster names are answered from the API server's data. Everything else is forwarded upstream.*

> **Note**
> 
> On managed clusters, edit the CoreDNS ConfigMap the way your provider documents. AKS, for example, reads custom settings from a separate coredns-custom ConfigMap, and an EKS add on update can overwrite manual edits unless you set its conflict handling.

---

## 6. DNS Policies and dnsConfig

Each pod chooses how it gets DNS settings through `dnsPolicy`. The names are confusing, so learn this table.

| dnsPolicy | What the pod gets | When to use it |
|---|---|---|
| ClusterFirst | Cluster DNS with the search list. This is the real default | Almost every pod |
| Default | The node's own resolv.conf, no cluster names | Pods that never call Services |
| ClusterFirstWithHostNet | Cluster DNS for a pod using hostNetwork | Agents with hostNetwork: true |
| None | Only what you write in dnsConfig | Fully custom DNS |

`dnsConfig` adds to whatever the policy produces. This is how Yuvan lowered ndots for the notifier without touching any other workload.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: notifier
  namespace: exams
spec:
  replicas: 6
  selector:
    matchLabels:
      app: notifier
  template:
    metadata:
      labels:
        app: notifier
    spec:
      dnsPolicy: ClusterFirst
      dnsConfig:
        options:
          - name: ndots
            value: "2"
      containers:
        - name: notifier
          image: registry.example.com/exams/notifier:3.8.1
          env:
            - name: SMS_API_HOST
              value: "api.smsgateway.example.com"
```

*With `ndots` set to 2, any name with two or more dots is tried as typed first. Short names like `results` still use the search list.*

---

## 7. Yuvan's Fix, Step by Step

1. **Measure:** the CoreDNS dashboard showed `coredns_dns_responses_total` with `rcode="NXDOMAIN"` at about 80% of all answers.
2. **Find the source:** enabling the `log` plugin for ten minutes in staging showed names like `api.smsgateway.example.com.exams.svc.cluster.local`.
3. **Change the pod spec:** set `ndots` to 2 for the notifier, as shown above, and roll it out.
4. **Give CoreDNS room:** scale CoreDNS from 2 to 4 replicas so one busy pod cannot slow every lookup.
5. **Add a node cache:** plan NodeLocal DNSCache, a DaemonSet that answers from a cache on each node and cuts cross node DNS traffic.

```bash
kubectl -n exams rollout status deploy/notifier
kubectl -n kube-system scale deploy/coredns --replicas=4
kubectl -n exams exec deploy/notifier -- cat /etc/resolv.conf
```

*Wait for the rollout, add CoreDNS replicas, then confirm the new option inside a pod. On EKS with the managed CoreDNS add on, set the replica count through the add on configuration so an update does not reset it.*

```plaintext
deployment "notifier" successfully rolled out
deployment.apps/coredns scaled
search exams.svc.cluster.local svc.cluster.local cluster.local ap-south-1.compute.internal
nameserver 172.20.0.10
options ndots:2
```

Each SMS gateway lookup dropped from 10 queries to 2. Total DNS traffic fell from about 46,000 to about 9,000 queries per second, CoreDNS CPU went under 30%, and the 5 second connect delays disappeared. On the next results day the SMS queue never went above a few hundred messages.

> 💡 **Why this worked**
> 
> The SMS gateway and the network were never slow. Every connection was waiting on four DNS questions that were guaranteed to fail. Lowering ndots for the one service that talks to the outside world removed those questions, without changing how any internal name resolved.

---

## 8. Common Myths

**✅ Pros**

- Reality: ClusterFirst is the default dnsPolicy; the policy named Default uses the node's DNS.
- Reality: with ndots:5, most external names are tried with every search suffix first.
- Reality: CoreDNS answers from live API data, and a short cache plus client caching decide how fresh an answer is.
- Reality: a trailing dot makes a name absolute and skips the search list.

**❌ Cons**

- Myth: dnsPolicy Default is what pods get when you set nothing.
- Myth: external lookups from pods go straight to the internet's DNS.
- Myth: DNS answers in Kubernetes are instant and never stale.
- Myth: you must always type the full svc.cluster.local name.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Testing with dig and a short name | dig ignores search, so the name looks missing | Use dig +search or nslookup |
| Setting dnsPolicy: Default by accident | The pod cannot resolve any Service name | Leave it as ClusterFirst |
| Using hostNetwork without ClusterFirstWithHostNet | Pod gets the node's DNS and misses cluster names | Set ClusterFirstWithHostNet |
| Running CoreDNS with too few replicas | Lookups slow down for every app at peak | Scale it and watch its metrics |
| Lowering ndots to 1 everywhere | payments.shop is sent upstream first, and .shop is a real public domain | Lower ndots only where external calls dominate |

---

## 10. Interview Questions on This Topic

DNS questions sort beginners from people who have debugged a real cluster.

| Question | What a strong answer includes |
|---|---|
| What is the DNS name of a Service? | service.namespace.svc.cluster.local and what each part means |
| What does ndots:5 do? | Names with fewer dots go through the search list first, extra NXDOMAIN queries |
| Which DNS server runs in the cluster? | CoreDNS behind the kube-dns Service, plugins in the Corefile |
| What is the default dnsPolicy? | ClusterFirst, and why Default means the node's DNS |
| How does a headless Service answer DNS? | A records for each ready pod, plus per pod names for StatefulSets |

#### A weak answer and a strong one

> Kubernetes has a DNS so pods can use names. CoreDNS does it.

> CoreDNS runs in kube-system behind the kube-dns Service, and the kubelet puts that IP in each pod's resolv.conf with a search list and ndots:5. Services resolve as service.namespace.svc.cluster.local, headless Services return pod IPs, and named ports get SRV records. Names outside the cluster are forwarded upstream. On one cluster ndots:5 made each external call cost 10 queries, so we set ndots to 2 for that service and scaled CoreDNS.

The strong answer connects the pieces, from resolv.conf to CoreDNS to the API server, and shows the candidate understands the cost of the defaults.

---

## 11. Try This Today

Free on a kind or minikube cluster, in about 20 minutes.

- **Look around:** run the dnsutils pod from section 4 in the default namespace, then `kubectl exec dnsutils -- cat /etc/resolv.conf`.
- **Resolve names:** create a Service with `kubectl create deployment web --image=nginx:1.27` and `kubectl expose deployment web --port=80`, then compare `dig +short web` with `dig +short +search web`.
- **Read the Corefile:** `kubectl -n kube-system get configmap coredns -o yaml` and match each plugin to section 5.
- **Count the queries:** add the `log` plugin to the Corefile on your test cluster, run `nslookup example.com` from dnsutils, then read `kubectl -n kube-system logs -l k8s-app=kube-dns` to see every search suffix tried.

---

## 12. Key Takeaways

- CoreDNS answers DNS in the cluster, behind a Service still called kube-dns in kube-system.
- Services resolve as service.namespace.svc.cluster.local; headless Services return pod IPs and named ports get SRV records.
- The pod's resolv.conf has a search list and ndots:5, which can turn one external lookup into many queries.
- dnsPolicy defaults to ClusterFirst, and dnsConfig lets you tune options like ndots per workload.
- Watch CoreDNS metrics, scale its replicas and consider NodeLocal DNSCache for busy clusters.
- Next up is **Endpoint**, which shows the object that holds the actual pod IPs behind a Service and how it stays in sync.
