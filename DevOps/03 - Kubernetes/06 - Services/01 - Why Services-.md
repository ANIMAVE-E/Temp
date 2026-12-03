# Why Services?

*Kubernetes › Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-why-services

Vanya was a backend engineer at a food delivery startup in Pune. The team had just moved the orders service from two EC2 machines to a Kubernetes cluster with three pods. To get the checkout service talking to it quickly, Vanya copied one pod IP, 10.244.1.17, into the checkout config. It worked in testing. It worked on Monday. Everyone moved on.

On Friday at 7:40 PM, right in the dinner rush, someone shipped a small fix to the orders service. Kubernetes did a rolling update, the old pods were replaced, and the new pods came up with new IP addresses. The checkout service kept calling 10.244.1.17, which no longer belonged to anything. For 18 minutes every checkout failed with a connection timeout. Around 2,300 orders were lost and the support team spent the evening issuing coupons.

The orders service itself was perfectly healthy the whole time. The problem was the address. This topic explains why pods cannot be called by IP, and how a Kubernetes **Service** fixes it.

![Map of this topic. A black header node reads Why Services. It points to a dashed box with six parts in two rows: pod IPs do not last, every restart gives a new IP. Calling by name with cluster DNS. What a Service is, one stable address. Service types from ClusterIP to LoadBalancer. Selectors and endpoints, how pods are found. Interview questions, what they really ask.](../images/kubernetes-why-services/1796028626781-556263133.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Service Actually Is

> 💡 **In one line**
> 
> A Kubernetes Service is a stable network address and DNS name that sits in front of a changing group of pods, picks them by label, and spreads traffic across the ones that are ready.

Pods are meant to be temporary. A Deployment replaces them during a rollout, the scheduler moves them when a node fails, and the autoscaler adds or removes them as load changes. Each new pod gets a fresh IP from the pod network. Anything that remembers a pod IP is holding a phone number that will soon belong to nobody.

A Service gives the group one address that does not change for the life of the Service. Clients call the Service. The Service keeps track of which pods are behind it right now. This is the same idea as a company reception desk: callers dial one number, and the desk connects them to whoever is on duty today.

> Pods come and go. The Service is the part that stays.

---

## 2. Seeing the Problem With Your Own Eyes

You can watch pod IPs change in under a minute. The outputs below are from a kind cluster running Kubernetes 1.34 on a laptop; your pod names and IPs will differ.

```bash
kubectl get pods -l app=orders -o wide
```

*`-o wide` adds the pod IP and the node it runs on.*

```plaintext
NAME                      READY   STATUS    RESTARTS   AGE   IP            NODE           NOMINATED NODE   READINESS GATES
orders-6d8f7c9b5d-4xk2p   1/1     Running   0          3d    10.244.1.17   kind-worker    <none>           <none>
orders-6d8f7c9b5d-9mqzr   1/1     Running   0          3d    10.244.2.11   kind-worker2   <none>           <none>
orders-6d8f7c9b5d-tw8lh   1/1     Running   0          3d    10.244.1.18   kind-worker    <none>           <none>
```

Now trigger a rollout, exactly as Vanya's teammate did, and look again.

```bash
kubectl rollout restart deployment/orders
kubectl rollout status deployment/orders
kubectl get pods -l app=orders -o wide
```

```plaintext
deployment.apps/orders restarted
Waiting for deployment "orders" rollout to finish: 1 out of 3 new replicas have been updated...
Waiting for deployment "orders" rollout to finish: 2 out of 3 new replicas have been updated...
Waiting for deployment "orders" rollout to finish: 1 old replicas are pending termination...
deployment "orders" successfully rolled out
NAME                      READY   STATUS    RESTARTS   AGE   IP            NODE           NOMINATED NODE   READINESS GATES
orders-7b9c5f6d84-2hvnc   1/1     Running   0          21s   10.244.1.23   kind-worker    <none>           <none>
orders-7b9c5f6d84-8kfpw   1/1     Running   0          14s   10.244.2.15   kind-worker2   <none>           <none>
orders-7b9c5f6d84-q6zjd   1/1     Running   0          8s    10.244.1.24   kind-worker    <none>           <none>
```

All three IPs are new, and 10.244.1.17 is gone. Nothing was broken. This is Kubernetes doing its normal job.

---

## 3. How a Service Finds Its Pods

A Service never lists pods by name or IP. It uses a **label selector**, such as `app: orders`. Any pod with that label, in the same namespace, becomes a candidate.

![How a Service finds pods, top to bottom. A black node, Service orders with selector app equals orders, points to the EndpointSlice controller, in yellow, which watches matching pods. The controller writes an EndpointSlice, the list of ready pod IPs. kube-proxy on each node, in yellow, reads it and writes forwarding rules. The rules point to two ready pods, 10.244.1.23 and 10.244.2.15.](../images/kubernetes-why-services/1796028627637-853916216.png)

*The selector picks pods, EndpointSlices record them, and every node learns where to send traffic.*

- **Selector:** the labels a pod must carry to be part of the Service.
- **EndpointSlice:** an object the control plane keeps up to date with the IPs and ports of matching pods, and whether each one is ready. The older Endpoints API is deprecated since Kubernetes 1.33, so read EndpointSlices instead.
- **kube-proxy:** a component on every node that turns the Service and its EndpointSlices into packet forwarding rules, using iptables, nftables or IPVS. Some network plugins, such as Cilium, can do this job themselves.
- **Readiness:** a pod that fails its readiness probe is marked not ready in the EndpointSlice and stops receiving new traffic, even though it keeps running.

When a rollout replaces a pod, the controller updates the EndpointSlice within seconds, and kube-proxy updates the rules. The Service address never moves.

---

## 4. Your First Service

Here is the Deployment and the Service Vanya should have written on day one. Note how the pod template labels match the Service selector.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders
spec:
  replicas: 3
  selector:
    matchLabels:
      app: orders
  template:
    metadata:
      labels:
        app: orders
    spec:
      containers:
        - name: orders
          image: nginxinc/nginx-unprivileged:1.27
          ports:
            - name: http
              containerPort: 8080
          readinessProbe:
            httpGet:
              path: /
              port: http
            periodSeconds: 5
---
apiVersion: v1
kind: Service
metadata:
  name: orders
spec:
  selector:
    app: orders
  ports:
    - name: http
      port: 80
      targetPort: http
```

*orders.yaml. The nginx-unprivileged image listens on 8080, so it stands in for a real app on that port.*

- **selector:** must match the pod labels exactly. One typo and the Service has no pods behind it.
- **port:** the port clients use on the Service, here 80.
- **targetPort:** the port on the pod. Using the named port `http` means a future port change in the pod spec does not break the Service.
- **type:** left out here, so it defaults to ClusterIP, reachable only inside the cluster.

```bash
kubectl apply -f orders.yaml
kubectl get svc orders
kubectl get endpointslices -l kubernetes.io/service-name=orders
```

```plaintext
deployment.apps/orders created
service/orders created
NAME     TYPE        CLUSTER-IP     EXTERNAL-IP   PORT(S)   AGE
orders   ClusterIP   10.96.142.31   <none>        80/TCP    4s
NAME           ADDRESSTYPE   PORTS   ENDPOINTS                             AGE
orders-7mfbx   IPv4          8080    10.244.1.23,10.244.2.15,10.244.1.24   4s
```

The Service got 10.96.142.31 from a separate service IP range, not from the pod network. That address stays the same until someone deletes the Service.

---

## 5. Calling a Service by Name

Even the Service IP should not be pasted into config. Every Service gets a DNS name from the cluster DNS server, usually CoreDNS. The full form is `<service>.<namespace>.svc.cluster.local`. Pods in the same namespace can simply use `orders`.

![Path of one request. Top row, left to right: the checkout pod calls http://orders. CoreDNS, in yellow, answers that orders is 10.96.142.31. The request goes to the Service IP 10.96.142.31 port 80, in yellow. Bottom row: the node rules pick one ready pod, and the orders pod, in black, answers on port 8080.](../images/kubernetes-why-services/1796028628335-504642705.png)

*The client only ever knows a name. DNS and node rules handle the rest.*

```bash
kubectl run dnstest --rm -it --restart=Never --image=busybox:1.36 -- nslookup orders.default.svc.cluster.local
```

*A throwaway pod that asks cluster DNS for the Service and deletes itself afterwards.*

```plaintext
Server:		10.96.0.10
Address:	10.96.0.10:53

Name:	orders.default.svc.cluster.local
Address: 10.96.142.31

pod "dnstest" deleted
```

10.96.0.10 is the Service IP of CoreDNS itself, which is a nice reminder that cluster DNS is also reached through a Service.

---

## 6. The Service Types at a Glance

Every Service has a type that decides who can reach it. Each type builds on the one before it, and the next topics in this module cover them one by one.

| Type | Who can reach it | Typical use |
|---|---|---|
| ClusterIP (default) | Only pods and nodes inside the cluster | Service to service calls, databases, internal APIs |
| NodePort | Anyone who can reach a node IP on a port from 30000 to 32767 | Labs, on premises clusters behind an external load balancer |
| LoadBalancer | The internet or a private network through a cloud load balancer | Public APIs on EKS, AKS or GKE |
| ExternalName | Pods inside the cluster, as a DNS alias | Giving an outside database a cluster friendly name |
| Headless (clusterIP: None) | Pods inside the cluster, straight to pod IPs | StatefulSets such as Kafka or MongoDB replica sets |

> **Note**
> 
> A Service works at layer 4, on TCP, UDP and SCTP ports. HTTP routing by host name or path is the job of Ingress or the Gateway API, which sit in front of Services and are covered in a later module.

---

## 7. Vanya's Fix, Step by Step

On Monday Vanya made the change properly. It took about twenty minutes, most of it testing.

1. **Check labels:** `kubectl get pods --show-labels` confirmed every orders pod carried `app=orders`.
2. **Create the Service:** applied the Service from section 4 with port 80 and targetPort `http`.
3. **Confirm endpoints:** `kubectl get endpointslices -l kubernetes.io/service-name=orders` showed three ready IPs.
4. **Change the client:** the checkout config moved from `http://10.244.1.17:8080` to `http://orders`.
5. **Add a readiness probe:** so a pod that is still warming up never receives checkout traffic.
6. **Prove it:** ran `kubectl rollout restart deployment/orders` while a load test sent 50 requests per second to checkout. Zero failures.

> 💡 **Why this works**
> 
> The checkout service no longer knows or cares how many orders pods exist or where they run. It asks for a name. The Service keeps the list of healthy pods current, so a rollout at 7:40 PM on a Friday becomes a non event.

---

## 8. Common Myths

**✅ Pros**

- Reality: a Service is a set of rules and a DNS record; no extra proxy pod sits in the path.
- Reality: ClusterIP is internal only. Exposing to the outside needs NodePort, LoadBalancer or an Ingress.
- Reality: a Service sends traffic only to ready pods, so readiness probes matter as much as the Service.
- Reality: pods in other namespaces can call it with the name service.namespace.

**❌ Cons**

- Myth: a Service is a load balancer pod that all traffic flows through.
- Myth: creating a Service makes the app reachable from the internet.
- Myth: a Service checks pod health on its own.
- Myth: a Service can only be used inside its own namespace.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hard coding a pod IP | Calls fail after the next rollout or node failure | Call the Service DNS name |
| Selector does not match pod labels | EndpointSlice is empty and every call times out | Compare kubectl get pods --show-labels with the selector |
| targetPort points at the wrong port | Connection refused on every request | Use a named container port as targetPort |
| No readiness probe | Traffic reaches pods that are still starting | Add a readinessProbe on a real health path |
| Testing with ping | The Service IP usually does not answer ICMP, so it looks dead | Test with curl or wget on the actual port |

---

## 10. Interview Questions on This Topic

Services come up in nearly every Kubernetes interview, often as the first networking question.

| Question | What a strong answer includes |
|---|---|
| Why not call pods by IP? | Pods are replaced on rollouts, failures and scaling, and each new pod gets a new IP |
| How does a Service know its pods? | Label selector, EndpointSlices kept current by the control plane |
| What happens to traffic during a rollout? | Only ready pods are in the EndpointSlice; kube-proxy rules update within seconds |
| What is the DNS name of a Service? | service.namespace.svc.cluster.local, served by CoreDNS |
| Name the Service types | ClusterIP, NodePort, LoadBalancer, ExternalName, plus headless |

#### A weak answer and a strong one

> A Service is used to expose pods. It does load balancing.

> Pods are temporary and their IPs change on every rollout, so clients need something stable. A Service gives a fixed virtual IP and a DNS name, picks pods by label, and the control plane keeps an EndpointSlice of the ready ones. kube-proxy on each node turns that into forwarding rules. Once I traced a timeout to a selector typo by spotting an empty EndpointSlice.

The strong answer starts from the problem, names the moving parts in order and ends with a real debugging story.

---

## 11. Try This Today

This takes about 15 minutes on a laptop and costs nothing.

- **Create a cluster:** install kind and run `kind create cluster`, or use minikube.
- **Deploy:** save the YAML from section 4 as `orders.yaml` and run `kubectl apply -f orders.yaml`.
- **Watch IPs change:** run `kubectl get pods -o wide`, then `kubectl rollout restart deployment/orders`, and compare.
- **Call by name:** run `kubectl run curl --rm -it --restart=Never --image=busybox:1.36 -- wget -qO- http://orders` before and after the restart.
- **Break it on purpose:** change the Service selector to `app: order`, apply, and look at the empty EndpointSlice.

---

## 12. Key Takeaways

- Pod IPs change on every rollout, reschedule and scale event, so never hard code them.
- A Service gives a stable virtual IP and a DNS name in front of a changing set of pods.
- Selectors pick pods by label, and EndpointSlices hold the current ready pod IPs.
- kube-proxy, or the network plugin, turns that list into forwarding rules on every node.
- Only ready pods receive traffic, so pair every Service with a readiness probe.
- Next up is **ClusterIP**, which digs into the default Service type, its ports, its DNS names across namespaces and how traffic really reaches a pod.
