# ClusterIP

*Kubernetes › Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-clusterip

Kartik worked on the platform team of an edtech company in Hyderabad. The company had just split its old monolith into small services, each in its own Kubernetes namespace. On the first of the month, the billing service in the `billing` namespace had to call the ledger service in the `finance` namespace to generate fee invoices for about 4,000 students.

At 9:05 AM the invoice job started and immediately failed. The logs showed `Error: getaddrinfo ENOTFOUND ledger`. A teammate changed the URL to the Service IP to save time, and the error turned into `connect ECONNREFUSED 10.96.88.14:80`. Parents began calling the support line asking why the fee link was missing. It took 35 minutes, three engineers and a lot of guessing to get invoices flowing.

There were two separate bugs, and both came from not really understanding the default Service type, **ClusterIP**. By the end of this topic you will spot both in under a minute.

![Map of this topic. A black header node reads ClusterIP. It points to a dashed box with six parts in two rows: a virtual IP from the service range. port and targetPort, two ends of one hop. How packets travel, rules and DNAT. Cross namespace names such as ledger.finance. Useful options, affinity and headless. Interview questions, what they really ask.](../images/kubernetes-clusterip/1796028764089-134433253.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What ClusterIP Is

> 💡 **In one line**
> 
> ClusterIP is the default Kubernetes Service type: it gives a group of pods one virtual IP address and DNS name that work only from inside the cluster, and it forwards each connection to one ready pod.

The IP comes from the **service CIDR**, a range set on the API server with the `--service-cluster-ip-range` flag. On kubeadm and kind clusters this is usually inside 10.96.0.0/12. EKS uses 10.100.0.0/16 or 172.20.0.0/16 by default. The range is separate from the pod network, so a Service IP never clashes with a pod IP.

The address is *virtual*. No network interface anywhere owns it, and no process listens on it. It exists only as forwarding rules on every node. That is why it can stay the same for years while the pods behind it are replaced every day.

> A ClusterIP is not a machine. It is a promise that every node knows how to keep.

---

## 2. port and targetPort: The Two Ends of One Hop

Half of all ClusterIP bugs are port bugs. Here is the ledger Service as it should have been written.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: ledger
  namespace: finance
spec:
  type: ClusterIP
  selector:
    app: ledger
  ports:
    - name: http
      protocol: TCP
      port: 80
      targetPort: http
    - name: metrics
      protocol: TCP
      port: 9090
      targetPort: metrics
```

*ledger-svc.yaml. Two named ports on one Service.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ledger
  namespace: finance
spec:
  replicas: 2
  selector:
    matchLabels:
      app: ledger
  template:
    metadata:
      labels:
        app: ledger
    spec:
      containers:
        - name: ledger
          image: registry.example.com/ledger:2.4.1
          ports:
            - name: http
              containerPort: 8080
            - name: metrics
              containerPort: 9100
```

*ledger-deploy.yaml. The container names its ports, and the Service refers to those names.*

| Field | Where it lives | What it means |
|---|---|---|
| port | Service | The port clients dial on the ClusterIP, here 80 and 9090 |
| targetPort | Service | The port on the pod, by number or by container port name |
| containerPort | Pod spec | The port the app really listens on, here 8080 and 9100 |
| name | Both | Required when a Service has more than one port; also used in DNS SRV records |
| protocol | Both | TCP by default; UDP and SCTP are also supported |

If `targetPort` is left out, it defaults to the same number as `port`. That is exactly what bit Kartik's team: the Service said port 80, targetPort was missing, and the app listened on 8080.

---

## 3. How a Packet Actually Reaches a Pod

In the default iptables mode, kube-proxy writes three kinds of chains in the NAT table of every node. A connection to the ClusterIP is matched, one endpoint is chosen at random, and the destination is rewritten to that pod's IP and port. This rewrite is called DNAT.

![Path of one connection, top to bottom. The billing pod connects to 10.96.88.14 port 80. The KUBE-SERVICES chain, in yellow, matches ClusterIP and port. The KUBE-SVC chain, in yellow, picks a random endpoint. The KUBE-SEP chain does DNAT to 10.244.1.31 port 8080. The ledger pod, in black, has the app listening on 8080.](../images/kubernetes-clusterip/1796028765683-544729845.png)

*The ClusterIP is rewritten to a real pod address on the node where the connection starts.*

You can see these rules on a kind node, which is just a Docker container. The output below is trimmed to the ledger rules; chain suffixes are hashes and will differ on your cluster.

```bash
docker exec kind-worker iptables-save -t nat | grep 'finance/ledger:http'
```

```plaintext
-A KUBE-SERVICES -d 10.96.88.14/32 -p tcp -m comment --comment "finance/ledger:http cluster IP" -m tcp --dport 80 -j KUBE-SVC-6QZ2WJPLXV5ZJ6RM
-A KUBE-SVC-6QZ2WJPLXV5ZJ6RM -m comment --comment "finance/ledger:http -> 10.244.1.31:8080" -m statistic --mode random --probability 0.50000000000 -j KUBE-SEP-QFKX3LMB2W7Y4NDA
-A KUBE-SVC-6QZ2WJPLXV5ZJ6RM -m comment --comment "finance/ledger:http -> 10.244.2.19:8080" -j KUBE-SEP-ZT5RH7CVAJ2PEXKO
-A KUBE-SEP-QFKX3LMB2W7Y4NDA -p tcp -m comment --comment "finance/ledger:http" -m tcp -j DNAT --to-destination 10.244.1.31:8080
```

- **KUBE-SERVICES:** the entry chain. One rule per Service port matches the ClusterIP and port.
- **KUBE-SVC:** one chain per Service port. With two endpoints, the first rule wins half the time and the second catches the rest.
- **KUBE-SEP:** one chain per endpoint. It does the DNAT to the pod IP and target port.

> **Note**
> 
> Clusters using kube-proxy in nftables or IPVS mode, or a network plugin like Cilium that replaces kube-proxy with eBPF, do the same job with different tools. The idea is identical: match the ClusterIP, pick a ready endpoint, rewrite the destination.

---

## 4. DNS Names Inside and Across Namespaces

CoreDNS gives every Service an A record. What name you can use depends on where the caller runs, because each pod's `/etc/resolv.conf` has a search list based on its own namespace. The output below is from a pod in the billing namespace on a kind cluster.

```bash
kubectl exec -n billing deploy/billing -- cat /etc/resolv.conf
```

```plaintext
search billing.svc.cluster.local svc.cluster.local cluster.local
nameserver 10.96.0.10
options ndots:5
```

When the billing app asks for `ledger`, the resolver tries `ledger.billing.svc.cluster.local` first. There is no ledger Service in billing, and `ledger.svc.cluster.local` and `ledger.cluster.local` do not exist either, so the lookup fails. That was Kartik's first bug. The fix is to include the namespace.

![Decision on which name to use. A black node asks where is the caller. Same namespace: use ledger. Other namespace, in yellow: use ledger.finance. Outside the cluster, in grey: ClusterIP cannot help, which leads to use NodePort, LoadBalancer or Ingress instead.](../images/kubernetes-clusterip/1796028766412-588338881.png)

*Short names only work inside the same namespace.*

| Name the billing pod uses | Resolves? | Why |
|---|---|---|
| ledger | No | Search list expands it to ledger.billing.svc.cluster.local first |
| ledger.finance | Yes | Expands to ledger.finance.svc.cluster.local |
| ledger.finance.svc | Yes | Expands through the cluster.local search domain |
| ledger.finance.svc.cluster.local | Yes | Fully qualified; the safest form in config |

---

## 5. Useful Options: Affinity, Traffic Policy and Headless

A plain ClusterIP covers most needs. Three options are worth knowing.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: ledger
  namespace: finance
spec:
  selector:
    app: ledger
  sessionAffinity: ClientIP
  sessionAffinityConfig:
    clientIP:
      timeoutSeconds: 3600
  internalTrafficPolicy: Cluster
  ports:
    - name: http
      port: 80
      targetPort: http
```

*Session affinity keeps one client pod on the same ledger pod for an hour.*

| Option | What it does | When to use it |
|---|---|---|
| sessionAffinity: ClientIP | Sends the same client IP to the same pod until the timeout, 10800 seconds by default | Legacy apps that keep session data in memory |
| internalTrafficPolicy: Local | Only uses pods on the caller's own node; drops traffic if none exist there | Node agents such as a log collector DaemonSet |
| clusterIP: None (headless) | No virtual IP; DNS returns the pod IPs directly | StatefulSets and clients that pick their own pod |
| spec.clusterIP set by hand | Requests a specific IP from the service range | Rare; the field cannot be changed after creation |

---

## 6. Debugging a ClusterIP Service in Two Minutes

`kubectl describe` shows the selector, ports and endpoints in one place. This is what Kartik's broken Service looked like.

```bash
kubectl describe svc ledger -n finance
```

```plaintext
Name:                     ledger
Namespace:                finance
Labels:                   <none>
Annotations:              <none>
Selector:                 app=ledger
Type:                     ClusterIP
IP Family Policy:         SingleStack
IP Families:              IPv4
IP:                       10.96.88.14
IPs:                      10.96.88.14
Port:                     http  80/TCP
TargetPort:               80/TCP
Endpoints:                10.244.1.31:80,10.244.2.19:80
Session Affinity:         None
Internal Traffic Policy:  Cluster
Events:                   <none>
```

Endpoints exist, so the selector is fine. But every endpoint is on port 80, while the container listens on 8080. Traffic reaches the right pod and the kernel refuses it. That was bug number two.

> 💡 **The two minute checklist**
> 
> Is the name right for the caller's namespace? Does the EndpointSlice have ready addresses? Does targetPort match the port the app really listens on? Can a debug pod reach the Service with curl? These four checks answer most ClusterIP problems.

---

## 7. Kartik's Fix, Done Properly

1. **Fix the name:** the billing config changed from `http://ledger` to `http://ledger.finance.svc.cluster.local`.
2. **Name the ports:** the ledger container got `name: http` on 8080, and the Service used `targetPort: http`.
3. **Check endpoints:** `kubectl get endpointslices -n finance -l kubernetes.io/service-name=ledger` showed both pods on 8080.
4. **Test from the caller:** `kubectl exec -n billing deploy/billing -- wget -qO- http://ledger.finance/healthz` returned `ok`.
5. **Rerun the job:** 4,000 invoices were generated in about six minutes.
6. **Prevent repeats:** a CI check now fails any Service whose targetPort is a bare number that does not match a container port.

The next month the invoice job ran at 9:05 AM and nobody noticed, which is exactly how it should be.

---

## 8. Common Myths

**✅ Pros**

- Reality: the ClusterIP lives only in node rules; no interface or process owns it.
- Reality: any namespace can reach it with the name service.namespace unless a NetworkPolicy blocks it.
- Reality: kube-proxy picks endpoints at random per connection, so long lived connections can stick to one pod.
- Reality: it is reachable only from inside the cluster, from pods and usually from nodes.

**❌ Cons**

- Myth: a ClusterIP is a small load balancer VM or pod.
- Myth: a ClusterIP Service is private to its own namespace.
- Myth: ClusterIP balances every request evenly, like round robin.
- Myth: a ClusterIP can be opened from a laptop on the office network.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving out targetPort | It defaults to port, so traffic hits the wrong container port | Always set targetPort, ideally by name |
| Short name across namespaces | DNS lookup fails with NXDOMAIN or ENOTFOUND | Use service.namespace or the full name |
| Pasting the ClusterIP into config | Breaks if the Service is deleted and recreated | Use the DNS name |
| Unnamed ports on a multi port Service | The API rejects the Service | Give every port a name |
| Expecting gRPC to spread across pods | One long lived connection sticks to one pod | Balance on the client side or use a mesh or headless Service |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a ClusterIP? | Default type, virtual IP from the service CIDR, internal only, stable DNS name |
| port vs targetPort vs containerPort? | Client side port, pod side port, what the app listens on; targetPort defaults to port |
| How does traffic reach the pod? | kube-proxy rules on each node, random endpoint pick, DNAT to pod IP |
| How do you call a Service in another namespace? | service.namespace or the full svc.cluster.local name, because of the resolv.conf search list |
| What is a headless Service? | clusterIP: None, DNS returns pod IPs, used with StatefulSets |

#### A weak answer and a strong one

> ClusterIP is used for internal communication between microservices.

> ClusterIP is the default Service type. It gets a virtual IP from the service CIDR, which no interface owns. kube-proxy writes rules on every node that match that IP and DNAT each connection to a ready pod. I once fixed an ECONNREFUSED on a ClusterIP by spotting in kubectl describe that targetPort was 80 while the container listened on 8080.

---

## 11. Try This Today

Free on a laptop with Docker, about 20 minutes.

- **Create a cluster:** `kind create cluster`, then `kubectl create namespace finance` and `kubectl create namespace billing`.
- **Deploy a backend:** `kubectl create deployment ledger -n finance --image=nginxinc/nginx-unprivileged:1.27 --replicas=2`, which listens on 8080.
- **Expose it wrongly:** `kubectl expose deployment ledger -n finance --port=80`, then `kubectl describe svc ledger -n finance` and notice TargetPort 80.
- **Call it:** `kubectl run t -n billing --rm -it --restart=Never --image=busybox:1.36 -- wget -qO- -T 3 http://ledger.finance` and watch it fail, then try plain `ledger`.
- **Fix it:** delete the Service, run `kubectl expose deployment ledger -n finance --port=80 --target-port=8080` and call it again.
- **Peek at rules:** `docker exec kind-control-plane iptables-save -t nat | grep finance/ledger`.

---

## 12. Key Takeaways

- ClusterIP is the default Service type and is reachable only from inside the cluster.
- Its IP is virtual, comes from the service CIDR and exists only as rules on each node.
- port is what clients dial, targetPort is the pod side, and targetPort defaults to port if left out.
- Short names work only in the same namespace; use service.namespace elsewhere.
- kube-proxy picks a ready endpoint per connection and rewrites the destination with DNAT.
- Next up is **NodePort**, which opens the same Service on a fixed port of every node so traffic from outside the cluster can get in.
