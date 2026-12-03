# DNS Issues

*Kubernetes › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-dns-issues

Vanya was a platform engineer at a grocery delivery company in Hyderabad. The whole backend ran on a 40 node Kubernetes cluster with about 600 pods. On a Friday at 8:40 PM, right in the dinner rush, the checkout dashboard turned red. Around 6% of orders were failing, and the logs were full of one line: `dial tcp: lookup payments-api.orders.svc.cluster.local: i/o timeout`.

The payments service was healthy. Its pods were Running and its Service had endpoints. Vanya restarted checkout twice, which helped for four minutes each time. In 35 minutes about 2,100 orders failed, roughly ₹9 lakh of baskets that customers simply abandoned. The real culprit was not checkout or payments at all. It was the small, boring piece every pod quietly depends on: cluster DNS.

This lesson walks through how DNS works inside a cluster, how to test it in two minutes, and the handful of failure patterns behind almost every DNS incident. By the end you will see exactly what Vanya found and how it was fixed for good.

![Map of this topic. A black header node, DNS Issues, points to a dashed box with six parts. How pods resolve, resolv.conf and CoreDNS. The ndots trap, one name turning into ten queries. First checks, a debug pod and nslookup. Capacity problems, OOMKilled CoreDNS and the node local cache. Corefile and logs, what CoreDNS really does. And interview questions, what they really ask.](../images/kubernetes-dns-issues/1796029322270-387613176.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a DNS Issue Looks Like

> 💡 **In one line**
> 
> A Kubernetes DNS issue is any failure or slowdown in turning a name like payments-api into an IP address, caused by the pod's resolver settings, the CoreDNS pods, the path between them, or the upstream DNS server that CoreDNS forwards to.

DNS problems rarely announce themselves. The app reports a connection error, a timeout or an "unknown host", and everyone starts by blaming the target service. Typical messages look like `no such host`, `Name or service not known`, `Temporary failure in name resolution` or `i/o timeout` on a lookup.

Two clues point at DNS. First, connecting to the target by its IP address works while the name fails. Second, many unrelated services fail at the same time, because they all share the same CoreDNS pods.

---

## 2. How a Pod Resolves a Name

Every pod with the default `dnsPolicy: ClusterFirst` gets an `/etc/resolv.conf` written by the kubelet. It points at the `kube-dns` Service, and behind that Service sit the CoreDNS pods.

![Flow of one DNS lookup from top to bottom. An app in a pod looks up payments-api. The pod's /etc/resolv.conf says nameserver 10.96.0.10 with ndots 5. The query goes to the kube-dns Service on 10.96.0.10 port 53. The Service sends it to the CoreDNS pods, 2 replicas in kube-system, highlighted in yellow. CoreDNS splits the work: cluster.local names are answered from the Kubernetes API, and everything else is forwarded to upstream DNS. Both paths end at a black node, answer returned, which is an IP or NXDOMAIN.](../images/kubernetes-dns-issues/1796029322934-462211022.png)

*Every lookup in the cluster passes through the same few CoreDNS pods.*

Look at the file inside a pod. The output below is from a kubeadm cluster on AWS EC2 in ap-south-1; on EKS or GKE the nameserver IP will differ.

```bash
kubectl exec -n orders deploy/checkout -- cat /etc/resolv.conf
```

```plaintext
search orders.svc.cluster.local svc.cluster.local cluster.local ap-south-1.compute.internal
nameserver 10.96.0.10
options ndots:5
```

- **nameserver:** the ClusterIP of the kube-dns Service, not a CoreDNS pod IP.
- **search:** suffixes the resolver tries one by one. That is why plain `payments-api` works from the orders namespace.
- **ndots:5:** a name with fewer than five dots is tried with every search suffix before being tried as it is.

CoreDNS answers `cluster.local` names itself using the `kubernetes` plugin, which watches Services and EndpointSlices through the API server. Anything else, like `api.pay.example.com`, goes to the upstream resolver listed in the node's own resolv.conf.

---

## 3. The First Checks, in Two Minutes

Start a throwaway pod that has `nslookup` and `dig`. Many app images are distroless and have neither.

```bash
kubectl run dnsutils -n orders --image=registry.k8s.io/e2e-test-images/jessie-dnsutils:1.3 --restart=Never -- sleep 3600
kubectl exec -n orders dnsutils -- nslookup kubernetes.default
kubectl exec -n orders dnsutils -- nslookup payments-api
kubectl exec -n orders dnsutils -- nslookup api.pay.example.com
```

*Test three names: the API server Service, an app Service in the same namespace, and an external name.*

A healthy cluster answers the first one like this:

```plaintext
Server:		10.96.0.10
Address:	10.96.0.10#53

Name:	kubernetes.default.svc.cluster.local
Address: 10.96.0.1
```

A broken one prints this after a few seconds:

```plaintext
;; connection timed out; no servers could be reached
```

If lookups fail, check CoreDNS itself and whether the Service has endpoints behind it.

```bash
kubectl get pods -n kube-system -l k8s-app=kube-dns -o wide
kubectl get endpointslices -n kube-system -l kubernetes.io/service-name=kube-dns
```

```plaintext
NAME                       READY   STATUS             RESTARTS       AGE   IP            NODE
coredns-7c65d6cfc9-4xq2m   0/1     CrashLoopBackOff   6 (41s ago)    23d   10.244.3.7    ip-10-0-2-41
coredns-7c65d6cfc9-hn8tz   1/1     Running            5 (3m12s ago)  23d   10.244.5.12   ip-10-0-3-18

NAME             ADDRESSTYPE   PORTS        ENDPOINTS     AGE
kube-dns-b7k2p   IPv4          53,53,9153   10.244.5.12   23d
```

This is what Vanya saw. One CoreDNS pod was crash looping, the other kept restarting, and only one endpoint was left to serve 600 pods.

#### A quick symptom guide

| Symptom | Likely cause | Check with |
|---|---|---|
| Every lookup in every namespace times out | CoreDNS pods down or no endpoints | kubectl get pods and endpointslices in kube-system |
| Lookups fail only in one namespace | A NetworkPolicy blocks egress to port 53 | kubectl get networkpolicy -n that namespace |
| Internal names work, external names fail | Upstream forwarder or node resolver broken | CoreDNS logs and the forward line in the Corefile |
| CoreDNS in CrashLoopBackOff saying Loop detected | Node resolv.conf points at 127.0.0.53 | Point kubelet resolvConf at /run/systemd/resolve/resolv.conf |
| Random 5 second delays under load | Overloaded CoreDNS or conntrack races on UDP | kubectl top pods and CoreDNS metrics |
| One app gets NXDOMAIN, others are fine | Wrong name or namespace in app config | nslookup the exact name from that pod |

---

## 4. Reading the Corefile and CoreDNS Logs

CoreDNS reads its configuration from the `coredns` ConfigMap in `kube-system`. Below is the default kubeadm Corefile with one addition, the `log` plugin, which prints every query. Turn it on while debugging and remove it afterwards, because it is noisy on busy clusters.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: coredns
  namespace: kube-system
data:
  Corefile: |
    .:53 {
        errors
        log
        health {
           lameduck 5s
        }
        ready
        kubernetes cluster.local in-addr.arpa ip6.arpa {
           pods insecure
           fallthrough in-addr.arpa ip6.arpa
           ttl 30
        }
        prometheus :9153
        forward . /etc/resolv.conf {
           max_concurrent 1000
        }
        cache 30
        loop
        reload
        loadbalance
    }

```

*Edit with `kubectl -n kube-system edit configmap coredns`. The `reload` plugin picks up the change within about two minutes, no restart needed.*

- **kubernetes:** answers names under cluster.local from the API. `ttl 30` is how long clients may cache the answer.
- **forward:** sends all other names to the upstream servers in the node's resolv.conf.
- **cache 30:** caches answers for up to 30 seconds, which hides many upstream blips.
- **loop:** detects a forwarding loop and stops CoreDNS on purpose rather than spinning forever.
- **health and ready:** serve the liveness check on port 8080 and the readiness check on port 8181.

```bash
kubectl logs -n kube-system -l k8s-app=kube-dns --tail=5 --prefix
```

```plaintext
[pod/coredns-7c65d6cfc9-hn8tz/coredns] [INFO] 10.244.1.15:48213 - 2731 "AAAA IN api.pay.example.com.orders.svc.cluster.local. udp 61 false 512" NXDOMAIN qr,aa,rd 154 0.000132s
[pod/coredns-7c65d6cfc9-hn8tz/coredns] [INFO] 10.244.1.15:48213 - 1904 "A IN api.pay.example.com.orders.svc.cluster.local. udp 61 false 512" NXDOMAIN qr,aa,rd 154 0.000118s
[pod/coredns-7c65d6cfc9-hn8tz/coredns] [INFO] 10.244.1.15:51870 - 6620 "A IN api.pay.example.com.svc.cluster.local. udp 54 false 512" NXDOMAIN qr,aa,rd 147 0.000097s
[pod/coredns-7c65d6cfc9-hn8tz/coredns] [INFO] 10.244.1.15:51870 - 3315 "A IN api.pay.example.com.cluster.local. udp 50 false 512" NXDOMAIN qr,aa,rd 143 0.000091s
[pod/coredns-7c65d6cfc9-hn8tz/coredns] [ERROR] plugin/errors: 2 api.pay.example.com.ap-south-1.compute.internal. A: read udp 10.244.5.12:40122->10.0.0.2:53: i/o timeout
```

Each line shows the client pod IP, the record type, the exact name asked, the answer code and the time taken. Those NXDOMAIN lines for an external payment gateway name with cluster suffixes stuck on the end were the clue Vanya needed.

---

## 5. The ndots Trap: One Name, Ten Queries

`api.pay.example.com` has three dots, fewer than five. So the resolver tries it with all four search suffixes first, and only then as an absolute name. Most resolvers also ask for an A record and an AAAA record each time.

| Attempt | Name actually sent | Result |
|---|---|---|
| 1 | api.pay.example.com.orders.svc.cluster.local | NXDOMAIN |
| 2 | api.pay.example.com.svc.cluster.local | NXDOMAIN |
| 3 | api.pay.example.com.cluster.local | NXDOMAIN |
| 4 | api.pay.example.com.ap-south-1.compute.internal | Forwarded upstream, NXDOMAIN or timeout |
| 5 | api.pay.example.com | The real answer |

That is up to ten queries for one lookup. A new fraud check service had gone live that week, calling the external gateway on every order without connection reuse. At dinner peak it alone pushed CoreDNS traffic up about six times.

There are three fixes, from narrowest to widest. Write external names with a trailing dot, like `api.pay.example.com.`, so the resolver treats them as absolute. Lower ndots for pods that mostly call external hosts. Or keep connections alive so the app looks names up far less often.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: fraud-check
  namespace: orders
spec:
  replicas: 6
  selector:
    matchLabels:
      app: fraud-check
  template:
    metadata:
      labels:
        app: fraud-check
    spec:
      dnsPolicy: ClusterFirst
      dnsConfig:
        options:
          - name: ndots
            value: "2"
      containers:
        - name: app
          image: registry.example.com/fraud-check:2.4.1
          ports:
            - containerPort: 8080

```

*With ndots 2, any name with two or more dots is tried as is first. Short Service names like payments-api still use the search list.*

---

## 6. Capacity: When CoreDNS Simply Cannot Keep Up

CoreDNS is just a Deployment, so it fails like any other workload. The kubeadm default asks for 100m CPU and 70Mi memory with a 170Mi memory limit, and runs 2 replicas no matter how big the cluster grows.

```bash
kubectl top pods -n kube-system -l k8s-app=kube-dns
kubectl describe pod -n kube-system coredns-7c65d6cfc9-4xq2m | grep -A4 'Last State'
```

```plaintext
NAME                       CPU(cores)   MEMORY(bytes)
coredns-7c65d6cfc9-4xq2m   912m         166Mi
coredns-7c65d6cfc9-hn8tz   988m         161Mi

    Last State:     Terminated
      Reason:       OOMKilled
      Exit Code:    137
      Started:      Fri, 27 Nov 2026 20:31:02 +0530
      Finished:     Fri, 27 Nov 2026 20:38:47 +0530
```

Both pods were near their memory limit and the kernel was killing them. The immediate fix is more replicas and more headroom.

```bash
kubectl -n kube-system scale deployment coredns --replicas=4
kubectl -n kube-system set resources deployment coredns -c coredns --limits=memory=512Mi --requests=cpu=250m,memory=128Mi
```

For a lasting fix, many teams run **NodeLocal DNSCache**. It is a DaemonSet that puts a small caching DNS server on every node, listening on `169.254.20.10`. Pods hit the local cache first, so most queries never cross the network, and the iptables DNAT and conntrack path is skipped. That removes a well known cause of random 5 second DNS delays, which come from UDP conntrack races. When kube-proxy runs in iptables mode, the cache also listens on the kube-dns Service IP, so pods need no change.

> 💡 **The real lesson**
> 
> DNS is shared infrastructure. One noisy service can starve every other service of name lookups, so CoreDNS needs capacity planning, monitoring and alerts just like your databases.

> **Note**
> 
> CoreDNS exposes Prometheus metrics on port 9153. Watch `coredns_dns_requests_total`, `coredns_dns_responses_total` by rcode, and `coredns_forward_requests_total`. A sudden jump in NXDOMAIN or SERVFAIL counts is often the first warning.

---

## 7. Vanya's Incident, Replayed Properly

Here is how the same Friday night goes once Vanya knows the pattern. The diagnosis takes about six minutes.

![Decision flow for DNS issues from top to bottom. Step 1, in yellow, run nslookup kubernetes.default. If it fails, look at the CoreDNS side: pods, endpoints and NetworkPolicy. If it works, Step 2 in yellow: nslookup an external name. If that fails, look at the upstream side: the forward plugin and node resolver. If it works, Step 3 in yellow: is it slow or only under load? If slow, look at the capacity side: ndots, replicas and conntrack. If only one app fails, a black node says look at the app side: wrong name or namespace.](../images/kubernetes-dns-issues/1796029323661-188176172.png)

*Three lookups split almost every DNS problem into the right layer.*

1. **Confirm it is DNS:** from a dnsutils pod, `nslookup payments-api` times out, but `curl` to the payments pod IP works.
2. **Check CoreDNS:** one pod in CrashLoopBackOff, the other restarting, `Last State` says OOMKilled.
3. **Stop the bleeding:** scale CoreDNS to 4 replicas and raise the memory limit to 512Mi. Errors drop to zero in three minutes.
4. **Find the source:** turn on the `log` plugin and see the flood of suffixed lookups for the payment gateway, all from fraud-check pod IPs.
5. **Fix the cause:** set ndots 2 on fraud-check, add a trailing dot to the gateway URL, and enable HTTP keep alive in its client.
6. **Prevent a repeat:** roll out NodeLocal DNSCache, add the cluster proportional autoscaler for CoreDNS, and alert on CoreDNS restarts and SERVFAIL rates.

A week later the dinner peak sent about 80% fewer queries to CoreDNS, and the checkout error rate stayed under 0.1%.

---

## 8. Common Myths

**✅ Pros**

- Reality: a lookup timeout usually points at CoreDNS or the path to it, not the target service.
- Reality: CoreDNS needs scaling as the cluster and query volume grow.
- Reality: short Service names depend on the search list, so the namespace of the caller matters.
- Reality: restarting the app only hides the problem until the next peak.

**❌ Cons**

- Myth: if a lookup fails, the target Service must be broken.
- Myth: two CoreDNS replicas are enough for any cluster.
- Myth: payments-api resolves the same from every namespace.
- Myth: restarting the failing pods fixes DNS problems.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Testing DNS from the app image | Distroless images have no nslookup, so you give up | Use a dnsutils pod or kubectl debug |
| Calling a Service in another namespace by short name | NXDOMAIN, because the search list starts with your own namespace | Use payments-api.payments or the full svc.cluster.local name |
| A default deny NetworkPolicy with no DNS rule | Every lookup in that namespace times out | Allow egress to kube-system pods labelled k8s-app=kube-dns on UDP and TCP 53 |
| hostNetwork pods with dnsPolicy ClusterFirst | They fall back to the node resolver and cannot see Services | Set dnsPolicy: ClusterFirstWithHostNet |
| Leaving the log plugin on | Huge log volume and extra CPU on CoreDNS | Enable it while debugging, then remove it |

---

## 10. Interview Questions on This Topic

DNS debugging is a favourite in SRE and platform interviews because it tests how well you understand the path a request takes.

| Question | What a strong answer includes |
|---|---|
| How does a pod resolve a Service name? | resolv.conf, kube-dns ClusterIP, CoreDNS kubernetes plugin, search suffixes |
| Why are external lookups slow in a cluster? | ndots 5 and the search list, A plus AAAA queries, trailing dot or lower ndots |
| Internal names work but external fail. Why? | Upstream forwarder, node resolver or egress to the upstream DNS server |
| What is NodeLocal DNSCache? | Per node cache on 169.254.20.10, skips conntrack, cuts latency and CoreDNS load |
| CoreDNS logs say Loop detected. What now? | Node resolv.conf points at a local stub like 127.0.0.53; point kubelet at the real resolver file |

#### A weak answer and a strong one

> If DNS fails I restart CoreDNS and check if the Service exists.

> I start a dnsutils pod and look up kubernetes.default, then an app Service, then an external name. That tells me if CoreDNS is down, the upstream is broken, or the app uses a wrong name. Then I check CoreDNS pods, endpoints and logs. Once I found CoreDNS being OOMKilled because a new service made ten queries per lookup due to ndots 5. We scaled CoreDNS, set ndots 2 on that service and added NodeLocal DNSCache.

The strong answer has a clear order of checks, names the real mechanisms and ends with a concrete incident the candidate can talk about for ten more minutes.

---

## 11. Try This Today

Break and fix DNS on a free local cluster in about 30 minutes.

- **Create a cluster:** install kind and run `kind create cluster --name dnslab`.
- **Start a debug pod:** run the dnsutils pod from section 3 in the default namespace and look up `kubernetes.default`.
- **Read the resolver:** `cat /etc/resolv.conf` inside the pod and count the search suffixes.
- **Watch the ndots trap:** add `log` to the Corefile, look up `example.com`, and count the suffixed queries in the CoreDNS logs.
- **Break it:** run `kubectl -n kube-system scale deployment coredns --replicas=0` and watch nslookup time out.
- **Fix it:** scale back to 2 replicas and confirm lookups work again.

---

## 12. Key Takeaways

- Pods resolve names through resolv.conf, the kube-dns Service and the CoreDNS pods behind it.
- Three lookups, an internal name, an app Service and an external name, place most DNS failures in the right layer.
- ndots 5 can turn one external lookup into ten queries; use a trailing dot or lower ndots for heavy external callers.
- CoreDNS is a normal Deployment that needs replicas, resources, metrics and alerts.
- NodeLocal DNSCache cuts latency and removes conntrack related timeouts.
- Next up is **PVC Pending**, which explains why a PersistentVolumeClaim never binds and how to read the events that tell you why.
