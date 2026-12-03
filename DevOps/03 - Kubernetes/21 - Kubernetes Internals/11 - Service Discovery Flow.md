# Service Discovery Flow

*Kubernetes › Kubernetes Internals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-service-discovery-flow

Aarav was a site reliability engineer at a UPI payments startup in Pune. The `payments` service called the `ledger` service about 40,000 times a minute, and the ledger team deployed six times a day. Every deploy left a small scar: for around 15 seconds, roughly 600 requests failed with `connection refused`. Merchants saw failed payment confirmations, and the support team had started a spreadsheet just for "deploy time errors".

The ledger team blamed DNS. The payments team blamed Kubernetes networking. Someone proposed hardcoding pod IPs in a config file, which would have broken on the very next rollout. Aarav decided to trace one request from start to finish: how does `http://ledger:8080` become a packet that lands on a real pod, and what changes in that path while a deploy is running? The answer was in the service discovery flow.

![Map of this topic. A black header node reads Service Discovery Flow and points to a dashed box with six parts. Services and EndpointSlices, a stable name and a live pod list. CoreDNS, which turns names into ClusterIPs. resolv.conf and ndots, how a pod asks DNS. kube-proxy rules, which send a ClusterIP to a pod IP. Rollouts without errors, about Aarav's deploy failures. And interview questions, what they really ask.](../images/kubernetes-service-discovery-flow/1796029462483-886133772.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Service Discovery Means in Kubernetes

> 💡 **In one line**
> 
> Service discovery in Kubernetes is the chain that turns a stable Service name into the IP address of a healthy pod, using a ClusterIP, EndpointSlices that track Ready pods, CoreDNS for names and kube-proxy rules on every node for routing.

Pods come and go. Each new pod gets a new IP, so nobody should ever call a pod IP directly. A **Service** gives a group of pods one stable name and one stable virtual IP, the **ClusterIP**. Behind that IP, Kubernetes keeps a live list of the pods that are Ready right now.

Two things make this work. DNS answers "what is the IP of `ledger`?" with the ClusterIP. Then rules on the node answer "which real pod should this packet go to?". The ClusterIP itself is not bound to any network card; it exists only as rules.

---

## 2. Step One: Service and EndpointSlices

Here is the ledger Service and the parts of its Deployment that matter for discovery.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: ledger
  namespace: payments
spec:
  selector:
    app: ledger
  ports:
    - name: http
      port: 8080
      targetPort: 8080
```

*The selector decides which pods belong to the Service. The API server gives it a ClusterIP from the service CIDR.*

![First row: the Service ledger with selector app=ledger, and the ledger pods with the Ready condition True, both point to the EndpointSlice controller, shown in yellow, which matches Ready pods. Second row: the EndpointSlice, shown in black, holds 3 ready pod IPs. Arrows go from the EndpointSlice to CoreDNS, which answers name queries, and to kube-proxy, which runs on every node.](../images/kubernetes-service-discovery-flow/1796029463414-911486862.png)

*One controller builds the pod list. CoreDNS and kube-proxy both watch it.*

The **EndpointSlice controller** in kube-controller-manager watches Services and pods. For every pod that matches the selector, it writes the pod IP into an EndpointSlice with conditions: `ready`, `serving` and `terminating`. A pod that fails its readiness probe stays in the slice but with `ready: false`, so traffic skips it.

```bash
kubectl get svc ledger -n payments
kubectl get endpointslices -n payments -l kubernetes.io/service-name=ledger
```

*EndpointSlices are linked to their Service through the `kubernetes.io/service-name` label.*

On Aarav's EKS cluster in Mumbai the output looked like this; your IPs will differ.

```plaintext
NAME     TYPE        CLUSTER-IP      EXTERNAL-IP   PORT(S)    AGE
ledger   ClusterIP   172.20.148.37   <none>        8080/TCP   41d

NAME           ADDRESSTYPE   PORTS   ENDPOINTS                       AGE
ledger-7xk2p   IPv4          8080    10.0.3.17,10.0.4.92,10.0.5.33   41d
```

> **Note**
> 
> The older Endpoints object still exists for compatibility, but EndpointSlices are what kube-proxy and CoreDNS read. Each slice holds up to 100 endpoints by default, so big Services are split into several slices.

---

## 3. Step Two: CoreDNS Answers the Name

CoreDNS runs as a Deployment in `kube-system`, behind a Service usually called `kube-dns`. Its `kubernetes` plugin watches Services and EndpointSlices and answers queries from memory.

| Name pattern | What CoreDNS returns |
|---|---|
| ledger.payments.svc.cluster.local | The ClusterIP of the Service |
| Headless Service (clusterIP: None) | The IPs of the Ready pods directly |
| db-0.db.payments.svc.cluster.local | One StatefulSet pod behind a headless Service |
| _http._tcp.ledger.payments.svc.cluster.local | An SRV record with the port number |
| api.razorpay.com | Forwarded to the upstream resolver of the node |

A full name is `service.namespace.svc.cluster.local`. Inside the same namespace the short name `ledger` works; from another namespace use `ledger.payments`.

---

## 4. Step Three: How a Pod Asks, resolv.conf and ndots

The kubelet writes `/etc/resolv.conf` into every pod. Look at it from inside a payments pod.

```bash
kubectl exec -n payments deploy/payments -- cat /etc/resolv.conf
```

```plaintext
search payments.svc.cluster.local svc.cluster.local cluster.local ap-south-1.compute.internal
nameserver 172.20.0.10
options ndots:5
```

- **nameserver:** the ClusterIP of the kube-dns Service. On EKS it is usually 172.20.0.10 or 10.100.0.10; on kubeadm clusters 10.96.0.10.
- **search:** suffixes tried in order, which is why the short name `ledger` resolves.
- **ndots:5:** any name with fewer than 5 dots is tried with every search suffix first, before being tried as is.

The ndots rule has a cost. A call to `api.razorpay.com` has only 2 dots, so the resolver first tries `api.razorpay.com.payments.svc.cluster.local` and the other suffixes, all failing, before the real lookup. A trailing dot, `api.razorpay.com.`, or a lower `ndots` in the pod's `dnsConfig` skips that extra work.

#### Test DNS from a throwaway pod

```bash
kubectl run dnstest -n payments --rm -it --restart=Never \
  --image=registry.k8s.io/e2e-test-images/jessie-dnsutils:1.3 -- nslookup ledger
```

```plaintext
Server:		172.20.0.10
Address:	172.20.0.10#53

Name:	ledger.payments.svc.cluster.local
Address: 172.20.148.37
```

---

## 5. Step Four: kube-proxy Turns the ClusterIP Into a Pod

![Request path in two rows. First row, left to right: the payments pod calls ledger:8080, resolv.conf applies the search list and ndots, and the CoreDNS reply, shown in yellow, gives ClusterIP 172.20.148.37. Second row: node rules, shown in yellow, DNAT the packet to one pod IP, and the packet reaches the ledger pod at 10.0.4.92:8080, shown in black.](../images/kubernetes-service-discovery-flow/1796029464220-314289851.png)

*DNS gives the ClusterIP. Rules on the caller's own node pick the real pod.*

kube-proxy runs on every node and watches Services and EndpointSlices. In the common iptables mode, it writes NAT rules so that any packet to `172.20.148.37:8080` is rewritten (DNAT) to one Ready pod IP, picked at random. These rules live on the *calling* pod's node; no central load balancer is involved. On a node of Aarav's cluster:

```bash
sudo iptables -t nat -L KUBE-SERVICES -n | grep ledger
sudo iptables -t nat -L KUBE-SVC-6QWJ3LZBXHMDP4YB -n
```

```plaintext
KUBE-SVC-6QWJ3LZBXHMDP4YB  tcp  --  0.0.0.0/0  172.20.148.37  /* payments/ledger:http cluster IP */ tcp dpt:8080
Chain KUBE-SVC-6QWJ3LZBXHMDP4YB (1 references)
target                     prot opt source     destination
KUBE-SEP-ZP3FB6NMPNCO4VBJ  all  --  0.0.0.0/0  0.0.0.0/0  /* payments/ledger:http -> 10.0.3.17:8080 */ statistic mode random probability 0.33333333349
KUBE-SEP-OWQ2KXS7BQNRCV5M  all  --  0.0.0.0/0  0.0.0.0/0  /* payments/ledger:http -> 10.0.4.92:8080 */ statistic mode random probability 0.50000000000
KUBE-SEP-3L4MYQG4Z5SDTZ2A  all  --  0.0.0.0/0  0.0.0.0/0  /* payments/ledger:http -> 10.0.5.33:8080 */
```

The probabilities 1/3, then 1/2 of the rest, then all of the rest give each pod an equal share.

| Data path | How it routes | Where you see it |
|---|---|---|
| kube-proxy iptables mode | NAT chains, random pick per connection | Still the most common default |
| kube-proxy nftables mode | nftables maps, faster updates on big clusters | Newer Kubernetes releases |
| kube-proxy IPVS mode | Kernel load balancer with several algorithms | Older large clusters |
| Cilium kube-proxy replacement | eBPF programs, no iptables chains | Clusters that run Cilium as CNI |

---

## 6. Why Aarav's Deploys Failed

With the full path in mind, Aarav replayed a rollout. When a ledger pod is deleted, two things start *at the same time*:

- **Path A:** the kubelet sends SIGTERM to the container, and the ledger app stopped listening within a second.
- **Path B:** the EndpointSlice controller marks the endpoint as terminating and not ready, then kube-proxy on every node updates its rules. Across 60 nodes this took a few seconds.

For those seconds, some nodes still sent new connections to a pod that had already closed its port. That was the `connection refused` burst. DNS was never involved, because the ClusterIP never changed.

> 💡 **What changed**
> 
> The problem was not DNS or networking. It was a race between the app shutting down and the rest of the cluster learning about it. The fix is to let the app keep serving for a few seconds after it is marked as leaving.

---

## 7. The Fix, Done Properly

1. **Add a preStop hook:** a short sleep runs before SIGTERM, so the pod keeps serving while endpoints are removed everywhere.
2. **Raise the grace period:** `terminationGracePeriodSeconds` must cover the sleep plus the app's own shutdown.
3. **Handle SIGTERM in the app:** stop taking new connections, finish in flight requests, then exit.
4. **Use a real readiness probe:** new pods only enter the EndpointSlice once they can actually serve.
5. **Watch a rollout:** `kubectl get endpointslices -n payments -l kubernetes.io/service-name=ledger -w` while the deploy runs.

```yaml
spec:
  terminationGracePeriodSeconds: 45
  containers:
    - name: ledger
      image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/ledger:5.2.0
      ports:
        - name: http
          containerPort: 8080
      readinessProbe:
        httpGet:
          path: /ready
          port: http
        periodSeconds: 5
      lifecycle:
        preStop:
          exec:
            command: ["sleep", "10"]
```

*The pod template part of the ledger Deployment. The image needs a sleep binary for this exec hook.*

After the change, Aarav ran ten test deploys during a load test of 40,000 requests a minute. Failed requests during rollouts went from about 600 per deploy to zero. As a bonus, the payments team added a trailing dot to the external bank API hostname, and CoreDNS query volume dropped by nearly half.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: the ClusterIP is virtual; only rules on each node know about it.
- Reality: DNS returns the stable ClusterIP, so rollouts do not change DNS answers.
- Reality: a pod that fails readiness stays in the slice with ready false and gets no new traffic.
- Reality: routing happens on the caller's node, not on a central proxy.

**❌ Cons**

- Myth: you can ping a ClusterIP like a normal server.
- Myth: deploy time errors are usually DNS caching problems.
- Myth: a failing pod is deleted from the Service immediately.
- Myth: all Service traffic passes through one kube-proxy pod.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Selector does not match pod labels | Service has no endpoints, calls time out | Check the EndpointSlice is not empty |
| Calling pod IPs directly | Breaks on the next rollout | Always call the Service name |
| No preStop or SIGTERM handling | Errors on every deploy | Sleep in preStop and drain in the app |
| Short names across namespaces | NXDOMAIN from another namespace | Use ledger.payments or the full name |
| Ignoring ndots for external hosts | Many extra DNS queries, slow lookups | Use a trailing dot or lower ndots |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does a pod reach a Service by name? | resolv.conf, CoreDNS, ClusterIP, kube-proxy DNAT to a Ready pod |
| What is an EndpointSlice? | List of pod IPs with ready, serving, terminating conditions |
| What is a headless Service? | clusterIP None, DNS returns pod IPs, used with StatefulSets |
| Why can you not ping a ClusterIP? | It is virtual; rules only match the Service ports |
| Errors during rollouts, why? | Race between SIGTERM and endpoint removal, fix with preStop |

#### A weak answer and a strong one

> The Service load balances traffic to the pods using DNS.

> The EndpointSlice controller keeps a list of Ready pod IPs for each Service. CoreDNS resolves ledger.payments.svc.cluster.local to the ClusterIP, using the search list and ndots in the pod's resolv.conf. kube-proxy on the caller's node has rules that DNAT that ClusterIP to one Ready pod. In my last role, rollouts caused connection refused errors because pods shut down before every node updated its rules, and a preStop sleep with proper SIGTERM handling fixed it.

The strong answer separates DNS from routing, names the real objects and shows a production problem the candidate solved.

---

## 10. Try This Today

Trace the whole flow on a free local cluster in about 30 minutes.

- **Create a cluster:** `kind create cluster --name sd`.
- **Deploy and expose:** `kubectl create deployment web --image=nginx:1.27 --replicas=3` then `kubectl expose deployment web --port=80`.
- **See the list:** `kubectl get endpointslices -l kubernetes.io/service-name=web`.
- **Resolve the name:** run the jessie-dnsutils pod from Section 4 with `nslookup web`.
- **See the rules:** `docker exec sd-control-plane iptables -t nat -L KUBE-SERVICES -n | grep web`.
- **Watch a rollout:** keep `kubectl get endpointslices -w` open while running `kubectl rollout restart deployment web`.

---

## 11. Key Takeaways

- A Service gives pods a stable name and a virtual ClusterIP that exists only as rules.
- The EndpointSlice controller tracks Ready pod IPs, and both CoreDNS and kube-proxy watch those slices.
- Pods resolve names through resolv.conf with search domains and ndots:5, so external names benefit from a trailing dot.
- kube-proxy on the caller's node rewrites the ClusterIP to one pod IP; there is no central proxy.
- Rollout errors usually come from shutdown racing endpoint removal, fixed with preStop and SIGTERM handling.
- Next up is **Pending Pods**, which shows how to read FailedScheduling events and fix pods that never get a node.
