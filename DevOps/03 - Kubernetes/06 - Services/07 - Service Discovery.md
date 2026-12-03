# Service Discovery

*Kubernetes › Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-service-discovery

Aadhya was the only SRE at a grocery delivery startup in Hyderabad. The company had moved from Docker Compose to Amazon EKS three months earlier, and most things had gone well. One thing had been left behind: the checkout service still read a ConfigMap with the three pod IPs of the payments service. Someone had added it as a quick fix during the migration, with a TODO that nobody picked up.

On a Saturday evening sale, the cluster autoscaler added nodes at 7 PM and removed an underused one at 7:42 PM. Two payments pods were evicted and came back on other nodes with new IPs. The checkout service kept sending requests to the old addresses, so two out of every three payment calls timed out. For 21 minutes customers saw "Something went wrong" at the last step, and about 3,400 orders worth roughly ₹14 lakh were abandoned. The payments pods themselves were perfectly healthy the whole time.

The post mortem had one line in the root cause box: *checkout did not discover payments, it remembered it.* This topic is about the mechanism Kubernetes gives you so that nobody ever has to remember a pod IP.

![Map of this topic. A black header node reads Service Discovery and points to six parts in a dashed box. The core idea, find services by name, in yellow. Environment variables, set once at pod start. Cluster DNS, live lookups through CoreDNS. After the lookup, ClusterIP to ready pods, in yellow. Aadhya's sale night, hardcoded pod IPs. And interview questions, what they really ask, in grey.](../images/kubernetes-service-discovery/1796028682276-416353500.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Service Discovery Means

> 💡 **In one line**
> 
> Service discovery is how a workload in Kubernetes finds the current network address of another workload by a stable name, instead of a hardcoded pod IP, using the Service object together with environment variables or cluster DNS.

In Kubernetes the thing you discover is almost always a **Service**. A Service gives a group of pods one stable name, and for a normal Service one stable virtual IP called the ClusterIP. Pods behind it come and go. The Service stays.

Kubernetes gives every pod two built in ways to find Services:

- **Environment variables:** the kubelet injects the ClusterIP and port of Services into each container when the pod starts.
- **Cluster DNS:** a DNS server inside the cluster, usually CoreDNS, answers questions like "what is the address of payments?" at the moment you ask.

Both read from the same source of truth, the Services and their endpoints stored in the API server. CoreDNS comes as a standard add on in EKS, AKS, GKE and kubeadm clusters.

---

## 2. Why Pod IPs Cannot Be Your Address Book

A pod IP lives only as long as the pod. Rollouts, evictions, node drains, crashes and autoscaling all replace pods, and every replacement gets a new IP. Here is what Aadhya saw when comparing the payments pods before and after the node was removed. The output is from the team's EKS cluster in ap-south-1; your names and IPs will differ.

```bash
kubectl -n shop get pods -l app=payments -o wide
```

*List the payments pods with their IPs and nodes. The label selector `-l app=payments` matches the pods behind the Service.*

```plaintext
NAME                        READY   STATUS    RESTARTS   AGE   IP            NODE                                          NOMINATED NODE   READINESS GATES
payments-6d8f7c9b54-2xkqp   1/1     Running   0          6h    10.0.14.233   ip-10-0-12-41.ap-south-1.compute.internal     <none>           <none>
payments-6d8f7c9b54-h7wzt   1/1     Running   0          9m    10.0.22.61    ip-10-0-21-118.ap-south-1.compute.internal    <none>           <none>
payments-6d8f7c9b54-q4mfd   1/1     Running   0          9m    10.0.31.108   ip-10-0-30-7.ap-south-1.compute.internal      <none>           <none>
```

Two pods are 9 minutes old with fresh IPs. The ConfigMap still listed the old ones. Any design that copies pod IPs into config breaks the same way, usually at the busiest hour.

---

## 3. Mechanism One: Environment Variables

When a pod starts, the kubelet adds variables for every Service that already exists **in the pod's own namespace**, plus the `kubernetes` API Service. The name is the Service name in upper case with dashes turned into underscores.

```bash
kubectl -n shop exec deploy/checkout -- env | grep '^PAYMENTS_' | sort
```

*Print the payments variables inside a running checkout container. `deploy/checkout` picks one pod of the Deployment.*

```plaintext
PAYMENTS_PORT=tcp://172.20.88.14:8080
PAYMENTS_PORT_8080_TCP=tcp://172.20.88.14:8080
PAYMENTS_PORT_8080_TCP_ADDR=172.20.88.14
PAYMENTS_PORT_8080_TCP_PORT=8080
PAYMENTS_PORT_8080_TCP_PROTO=tcp
PAYMENTS_SERVICE_HOST=172.20.88.14
PAYMENTS_SERVICE_PORT=8080
PAYMENTS_SERVICE_PORT_HTTP=8080
```

- **PAYMENTS_SERVICE_HOST and PAYMENTS_SERVICE_PORT:** the ClusterIP and port. These are the ones an app would read.
- **PAYMENTS_SERVICE_PORT_HTTP:** appears because the Service port is named `http`.
- **PAYMENTS_PORT_*:** the older Docker links style variables, kept for compatibility.

This needs no DNS at all, which is why it existed first. It has two real limits. First, the values are set **once**, at pod start. A Service created after the pod started never shows up in that pod. Second, only Services in the same namespace are included, so `fraud-check` in the `risk` namespace is invisible this way.

> **Note**
> 
> A namespace with hundreds of Services means hundreds of extra variables in every container, and some apps misread variables that happen to match their own settings. Setting `enableServiceLinks: false` in the pod spec stops the kubelet from injecting them for your Services. Only the variables for the kubernetes API Service remain.

---

## 4. Mechanism Two: Cluster DNS

Every pod's `/etc/resolv.conf` points at the cluster DNS Service, which is named `kube-dns` in the `kube-system` namespace even though the pods behind it run CoreDNS. CoreDNS watches Services through the API server, so when a pod asks for a name, the answer reflects the cluster as it is right now.

![Request path with DNS based discovery, in two rows. First row, left to right: a checkout pod asks for payments. CoreDNS, in yellow, answers 172.20.88.14. The pod connects to the ClusterIP 172.20.88.14 on port 8080. Second row: node packet rules written by kube-proxy, in yellow, forward the connection to one ready payments pod at 10.0.22.61 port 8080, shown in black.](../images/kubernetes-service-discovery/1796028683043-385595304.png)

*DNS turns the name into the ClusterIP. The node's kernel rules then pick a ready pod.*

You can test a lookup from a small debugging pod. The official dnsutils test image from the Kubernetes project includes `nslookup` and `dig`.

```bash
kubectl -n shop run dnsutils --image=registry.k8s.io/e2e-test-images/jessie-dnsutils:1.3 --restart=Never --command -- sleep 3600
kubectl -n shop exec dnsutils -- nslookup payments
```

*Start a throwaway pod that sleeps for an hour, then resolve the short name `payments` from inside it.*

```plaintext
Server:		172.20.0.10
Address:	172.20.0.10#53

Name:	payments.shop.svc.cluster.local
Address: 172.20.88.14
```

The short name `payments` was expanded to the full name `payments.shop.svc.cluster.local` because the pod lives in `shop`. The answer is the ClusterIP, the same value the environment variable held. The difference is timing: DNS answers when you ask.

| Name you use | Works from | Resolves to |
|---|---|---|
| `payments` | Pods in the shop namespace | payments.shop.svc.cluster.local |
| `fraud-check.risk` | Any namespace | fraud-check.risk.svc.cluster.local |
| `fraud-check.risk.svc.cluster.local` | Any namespace, always explicit | The same ClusterIP, no guessing |

The exact rules for search domains, record types and DNS policies are the subject of the next topic. For discovery, remember this: **name plus namespace** is all a caller needs.

---

## 5. What Happens After the Name Resolves

A ClusterIP is virtual. No pod owns it. When checkout opens a connection to `172.20.88.14:8080`, rules that kube-proxy wrote on the node rewrite the destination to one of the pods behind the Service. Which pods count is decided by the Service's endpoints, which are kept up to date as pods start, stop and pass or fail readiness.

```bash
kubectl -n shop get endpointslices -l kubernetes.io/service-name=payments
```

*EndpointSlices are labelled with the name of the Service they belong to.*

```plaintext
NAME             ADDRESSTYPE   PORTS   ENDPOINTS                            AGE
payments-7xk2p   IPv4          8080    10.0.14.233,10.0.22.61,10.0.31.108   41d
```

This list is the real answer to "where is payments right now". It changes within seconds of a pod moving. A pod that fails its readiness probe is marked not ready and stops getting new connections, even though it still exists.

---

## 6. Server Side and Client Side Discovery

Not every caller wants a single virtual IP. A database driver that must reach a specific replica, or a gRPC client that keeps long lived connections and wants to spread them itself, needs the list of pod IPs. Kubernetes covers these cases with different Service shapes.

![Decision tree for choosing a discovery style. The black question at the top asks what the caller needs. If it needs one stable address, use a normal ClusterIP Service, and kernel rules balance the traffic, which is server side discovery. If it needs every pod IP, use a headless Service, in yellow, and the client picks a pod, which is client side discovery, also in yellow. If it needs something outside the cluster, use an ExternalName Service, and DNS returns a CNAME with no proxying at all.](../images/kubernetes-service-discovery/1796028683775-96519477.png)

*Same DNS, three Service shapes, three discovery styles.*

```yaml
apiVersion: v1
kind: Service
metadata:
  name: payments-headless
  namespace: shop
spec:
  clusterIP: None
  selector:
    app: payments
  ports:
    - name: grpc
      port: 9090
      targetPort: 9090
```

*`clusterIP: None` makes the Service headless. DNS then returns the IPs of the ready pods instead of one virtual IP.*

```bash
kubectl -n shop exec dnsutils -- nslookup payments-headless
```

```plaintext
Server:		172.20.0.10
Address:	172.20.0.10#53

Name:	payments-headless.shop.svc.cluster.local
Address: 10.0.14.233
Name:	payments-headless.shop.svc.cluster.local
Address: 10.0.22.61
Name:	payments-headless.shop.svc.cluster.local
Address: 10.0.31.108
```

| Approach | When the address is read | What the caller gets | Good for |
|---|---|---|---|
| Environment variables | Once, at pod start | ClusterIP and port | Old apps that cannot use DNS |
| DNS, ClusterIP Service | Every lookup | One stable virtual IP | Almost all HTTP and API calls |
| DNS, headless Service | Every lookup | All ready pod IPs | Databases, StatefulSets, client side gRPC balancing |
| DNS, ExternalName Service | Every lookup | A CNAME to an outside host | Managed databases and partner APIs |

---

## 7. Aadhya's Fix, Step by Step

The goal was simple: no file in the repo would ever contain a pod IP again.

1. **Name the port:** give the payments Service port the name `http` so it reads well in DNS records and dashboards.
2. **Switch config to names:** replace the IP list in the checkout config with `http://payments:8080`, and use `fraud-check.risk` for the call into the other namespace.
3. **Turn off service links:** set `enableServiceLinks: false` so nobody starts relying on variables that go stale.
4. **Delete the old ConfigMap** with the IP list, so it cannot be copied back.
5. **Prove it:** drain one node in the staging cluster during a load test and watch the error rate.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: payments
  namespace: shop
spec:
  selector:
    app: payments
  ports:
    - name: http
      port: 8080
      targetPort: 8080
```

*The payments Service. Its selector picks the pods; its name becomes the DNS name.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
  namespace: shop
spec:
  replicas: 4
  selector:
    matchLabels:
      app: checkout
  template:
    metadata:
      labels:
        app: checkout
    spec:
      enableServiceLinks: false
      containers:
        - name: checkout
          image: registry.example.com/shop/checkout:2.14.0
          env:
            - name: PAYMENTS_URL
              value: "http://payments:8080"
            - name: FRAUD_CHECK_URL
              value: "http://fraud-check.risk:9000"
          ports:
            - containerPort: 8080
```

*Checkout now gets names, not IPs. The app reads `PAYMENTS_URL` like any other setting.*

```bash
kubectl drain ip-10-0-21-118.ap-south-1.compute.internal --ignore-daemonsets --delete-emptydir-data
```

*In staging, drain a node that runs a payments pod while a load test is running. Do not try this on production during a sale.*

In staging the payments pod moved to another node, got a new IP and became ready in about 14 seconds. The checkout error rate stayed flat, because every new connection asked for `payments` and got the ClusterIP, and the node rules already pointed at the new pod.

> 💡 **What changed**
> 
> The pods still moved and the IPs still changed, exactly like on sale night. What changed was that checkout stopped storing where payments lived and started asking each time. The next sale ran with two autoscaling events and zero failed payment calls.

---

## 8. Common Myths

**✅ Pros**

- Reality: Kubernetes has discovery built in through Services and cluster DNS; you do not need Consul or Eureka to start.
- Reality: a Service name is stable, but the ClusterIP can change if the Service is deleted and created again, so use the name.
- Reality: environment variables never update after the pod starts, so they are the weaker of the two mechanisms.
- Reality: a pod that exists but fails readiness gets no new connections through its Service.

**❌ Cons**

- Myth: you must install a separate service registry to do discovery in Kubernetes.
- Myth: copying the ClusterIP into config is safe because it never changes.
- Myth: environment variables and DNS are equally fresh.
- Myth: if a pod is Running, its Service will always send traffic to it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hardcoding pod IPs in config | Calls fail after any reschedule or rollout | Call the Service by name |
| Reading PAYMENTS_SERVICE_HOST in code | Missing when the Service was created after the pod | Resolve the name through DNS |
| Using a short name across namespaces | payments from the risk namespace finds nothing | Use payments.shop or the full name |
| Selector that does not match pod labels | Name resolves but the Service has no endpoints | Check EndpointSlices for the Service |
| Caching DNS answers forever in the app | Old IPs stay in use, especially with headless Services | Respect TTLs and reconnect on errors |

---

## 10. Interview Questions on This Topic

Service discovery questions often come right after "what is a Service" and quickly turn into debugging scenarios.

| Question | What a strong answer includes |
|---|---|
| How do pods find each other in Kubernetes? | Services plus environment variables or cluster DNS, never pod IPs |
| Why is DNS preferred over environment variables? | Live answers, works across namespaces, no ordering problem at pod start |
| How do you reach a Service in another namespace? | service.namespace or service.namespace.svc.cluster.local |
| Server side vs client side discovery? | ClusterIP with kube-proxy rules vs headless Service returning pod IPs |
| A name resolves but calls fail. What do you check? | EndpointSlices, readiness, selector and labels, target port |

#### A weak answer and a strong one

> Pods talk to each other using the Service. Kubernetes handles it automatically.

> Each pod gets cluster DNS through CoreDNS, so a caller uses a Service name like payments, or payments.shop from another namespace, and gets the ClusterIP. kube-proxy rules on the node then send the connection to a ready pod from the EndpointSlices. Environment variables also exist but are only set at pod start. For client side balancing I would use a headless Service. We once lost 21 minutes of payments because a team stored pod IPs in a ConfigMap, and moving to Service names fixed it.

The second answer names both mechanisms, explains what happens after the lookup, covers cross namespace calls and ends with a real failure the candidate understood.

---

## 11. Try This Today

You can do all of this for free on your laptop with kind or minikube in about 25 minutes.

- **Create a cluster:** `kind create cluster`, then `kubectl create deployment web --image=nginx:1.27 --replicas=3`.
- **Start a dnsutils pod first:** run the dnsutils pod from section 4 in the default namespace before any Service exists.
- **Expose the app:** `kubectl expose deployment web --port=80`, then `kubectl exec dnsutils -- nslookup web`. DNS finds it.
- **Check the variables:** `kubectl exec dnsutils -- env | grep WEB_` prints nothing, because the Service was created after the pod. Delete and recreate the dnsutils pod and run it again.
- **Watch endpoints move:** delete one web pod and run `kubectl get endpointslices -l kubernetes.io/service-name=web` to see the new IP appear.

---

## 12. Key Takeaways

- Service discovery means finding other workloads by a stable Service name, never by pod IP.
- Kubernetes offers environment variables, set once at pod start, and cluster DNS, answered live by CoreDNS.
- DNS is the default choice: it is always current and works across namespaces with service.namespace.
- After the lookup, node rules from kube-proxy send traffic only to ready pods listed in the EndpointSlices.
- Headless Services give clients every pod IP for client side discovery; ExternalName points at something outside.
- Next up is **DNS**, which opens up CoreDNS, the naming scheme, search domains, ndots and DNS policies in detail.
