# expose

*Kubernetes › kubectl*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-expose

Harsh had joined a food delivery startup in Pune as its second DevOps engineer. The team had just moved the menu service onto a Kubernetes cluster with three pods. The mobile app backend needed to call it, so Harsh did what felt natural: ran `kubectl get pods -o wide`, copied the IP of one pod, `10.244.1.12`, and put it in the backend's config. It worked for two days.

On a Saturday evening, right at dinner rush, a node was recycled during a routine upgrade. The pod came back on another node with a new IP, `10.244.2.31`. The backend kept calling the old address and every menu request timed out. For 25 minutes about 4,000 users saw an empty menu screen, and the support team counted 300 cancelled orders. The fix was one command Harsh had skipped while learning: `kubectl expose`.

![Map of this topic. A black header node, kubectl expose, points to six parts. What expose does, a Service from a selector. Service types, ClusterIP, NodePort and LoadBalancer. Why pod IPs fail, pods come and go. expose to YAML, a dry run into Git. How it builds a Service, from selector, ports and endpoints. And interview questions, what they really ask.](../images/kubernetes-expose/1796029223780-378281727.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What kubectl expose Actually Does

> 💡 **In one line**
> 
> `kubectl expose` looks up an existing pod, Deployment, ReplicaSet, ReplicationController or Service, copies its label selector and ports, and creates a new Service object that gives those pods one stable IP address and DNS name.

A **Service** is a Kubernetes object that sits in front of a group of pods. Pods are temporary. They get rescheduled, replaced during rollouts and killed when nodes go away, and each new pod gets a new IP. A Service stays put. Clients talk to the Service, and Kubernetes keeps track of which pods are behind it right now.

You can always write a Service in YAML by hand. `kubectl expose` is the imperative shortcut: one command that reads the selector from the resource you name, so you do not have to type the labels yourself. It is great for quick testing, labs, the CKA and CKAD exams, and for generating a starting YAML file.

> Never point an app at a pod IP. Point it at a Service name.

---

## 2. Why Pod IPs Are Not Enough

Harsh's outage was not bad luck. It is how Kubernetes is designed. Look at what changes a pod's IP.

| Event | What happens to pods | Effect on a hard coded pod IP |
|---|---|---|
| Rolling update of the Deployment | Old pods are deleted, new ones created | Old IP stops answering |
| Node drain or upgrade | Pods are evicted and rescheduled | Pod comes back with a new IP |
| Container crash with liveness failure | Container restarts inside the same pod | IP usually stays, but the pod is not ready for a while |
| Scaling from 3 to 6 replicas | Three new pods appear | New pods never get traffic |
| Pod evicted for memory pressure | Replacement pod is created | New IP, old one is gone |

A Service solves all five. Its ClusterIP never changes for the life of the Service, and it always sends traffic only to pods that match its selector and are ready.

---

## 3. How expose Builds a Service

When you run `kubectl expose deployment menu-api --port=80 --target-port=8080`, kubectl does a small amount of work for you before anything reaches the cluster.

![Flow from top to bottom. A black node, kubectl expose deployment menu-api, starts it. It reads the Deployment, taking the selector app=menu-api and its ports. It creates a Service, highlighted in yellow, which gets a stable ClusterIP and DNS name. The EndpointSlice controller lists the IPs of ready pods. kube-proxy on every node routes Service port 80 to pod port 8080.](../images/kubernetes-expose/1796029224873-168441684.png)

*kubectl only creates the Service. Controllers and kube-proxy do the routing afterwards.*

- **Selector:** copied from the resource. For a Deployment it comes from `spec.selector.matchLabels`. If the selector uses `matchExpressions`, expose refuses, because a Service selector only supports plain key and value pairs.
- **Ports:** taken from `--port`. If you skip `--port`, kubectl reuses the container ports it finds. If there are none, it fails because it cannot work out a port.
- **Target port:** taken from `--target-port`. If you skip it, the target port is set to the same value as `--port`.
- **Labels and name:** the Service copies the resource's labels unless you pass `--labels`, and it takes the resource's name unless you pass `--name`.

After that, the EndpointSlice controller watches pods matching the selector and keeps a list of ready pod IPs. kube-proxy on each node turns that list into iptables, IPVS or nftables rules, and cluster DNS (CoreDNS) answers lookups for `menu-api.default.svc.cluster.local`.

---

## 4. Your First expose Commands

The outputs below are from a kind cluster running Kubernetes 1.34 with a `menu-api` Deployment of three replicas whose container listens on port 8080; your IPs and names will differ.

#### Expose a Deployment inside the cluster

```bash
kubectl expose deployment menu-api --port=80 --target-port=8080
kubectl get service menu-api -o wide
```

*Creates a ClusterIP Service. Clients use port 80 and traffic lands on container port 8080.*

```plaintext
service/menu-api exposed
NAME       TYPE        CLUSTER-IP     EXTERNAL-IP   PORT(S)   AGE   SELECTOR
menu-api   ClusterIP   10.96.142.17   <none>        80/TCP    8s    app=menu-api
```

#### Check that the Service found the pods

```bash
kubectl get endpointslices -l kubernetes.io/service-name=menu-api
```

*Every EndpointSlice carries a label naming its Service. An empty ENDPOINTS column means the selector matched nothing ready.*

```plaintext
NAME             ADDRESSTYPE   PORTS   ENDPOINTS                            AGE
menu-api-7xk2p   IPv4          8080    10.244.1.12,10.244.2.31,10.244.1.13   10s
```

#### Test it from your laptop

```bash
kubectl port-forward service/menu-api 8080:80
```

*Forwards local port 8080 to the Service's port 80, which kubectl resolves to the pod's target port 8080.*

```plaintext
Forwarding from 127.0.0.1:8080 -> 8080
Forwarding from [::1]:8080 -> 8080
```

#### Expose to the outside world

```bash
kubectl expose deployment menu-api --name=menu-api-public --type=LoadBalancer --port=80 --target-port=8080
kubectl get service menu-api-public
```

*A second Service on the same pods, this time asking the cloud for a load balancer.*

```plaintext
service/menu-api-public exposed
NAME              TYPE           CLUSTER-IP     EXTERNAL-IP   PORT(S)        AGE
menu-api-public   LoadBalancer   10.96.201.44   <pending>     80:31847/TCP   6s
```

On kind or minikube the EXTERNAL-IP stays `<pending>` because there is no cloud to create a load balancer. On Amazon EKS, AKS or GKE, a load balancer is created and its DNS name or IP appears there after a minute or two. Notice `80:31847/TCP`: every LoadBalancer Service also gets a NodePort from the 30000 to 32767 range.

---

## 5. Choosing a Service Type

The `--type` flag decides who can reach the Service. The layers stack on top of each other.

![Traffic path in two rows. Top row from left to right: a user or app outside the cluster, then a cloud load balancer created for type LoadBalancer, then a NodePort on a node, port 31847. Bottom row: the ClusterIP 10.96.142.17 on port 80, highlighted in yellow, then a black node for a ready pod on containerPort 8080. The NodePort connects down to the ClusterIP.](../images/kubernetes-expose/1796029225997-79894944.png)

*A LoadBalancer Service includes a NodePort, and a NodePort Service includes a ClusterIP.*

| Type | Reachable from | Typical use | expose example |
|---|---|---|---|
| ClusterIP (default) | Only inside the cluster | Service to service calls, databases | `--port=80` |
| NodePort | Any node IP on a port from 30000 to 32767 | Labs, bare metal, quick demos | `--type=NodePort` |
| LoadBalancer | The internet or a VPC, through a cloud load balancer | Public APIs on EKS, AKS, GKE | `--type=LoadBalancer` |
| Headless | DNS returns pod IPs directly, no virtual IP | StatefulSets, client side load balancing | `--cluster-ip=None` |

> **Note**
> 
> `kubectl expose` never creates an Ingress or a Gateway. For HTTP routing by host name or path, you still need an Ingress or Gateway API resource that points at a ClusterIP Service.

---

## 6. From expose to YAML in Git

In real teams, Services live in Git and get applied by a pipeline or Argo CD. You can still let expose do the typing with a client side dry run.

```bash
kubectl expose deployment menu-api --port=80 --target-port=8080 --dry-run=client -o yaml > menu-api-svc.yaml
```

*Nothing is created. kubectl reads the Deployment from the cluster and prints the Service it would create.*

```yaml
apiVersion: v1
kind: Service
metadata:
  labels:
    app: menu-api
  name: menu-api
spec:
  ports:
  - port: 80
    protocol: TCP
    targetPort: 8080
  selector:
    app: menu-api
status:
  loadBalancer: {}
```

*The generated file. Delete the status block, add a namespace and a named port, then commit it.*

Useful flags while generating:

| Flag | What it sets |
|---|---|
| `--name` | Service name, otherwise the resource name |
| `--port` and `--target-port` | Service port and container port, by number or name |
| `--type` | ClusterIP, NodePort, LoadBalancer or ExternalName |
| `--selector` | Overrides the selector copied from the resource |
| `--protocol` | TCP (default), UDP or SCTP |
| `--session-affinity` | ClientIP to keep one client on one pod |
| `--cluster-ip=None` | Makes a headless Service |

---

## 7. Harsh's Incident, Replayed Properly

Here is how Harsh fixed the menu outage, and how the team runs it now.

1. **Check the labels:** `kubectl get deployment menu-api -o jsonpath='{.spec.selector.matchLabels}'` shows `{"app":"menu-api"}`.
2. **Check the real container port:** `kubectl get deployment menu-api -o jsonpath='{.spec.template.spec.containers[0].ports}'` shows 8080.
3. **Expose it:** `kubectl expose deployment menu-api --port=80 --target-port=8080`.
4. **Verify endpoints:** the EndpointSlice lists all three pod IPs.
5. **Point the backend at the name:** the config changes from `http://10.244.1.12:8080` to `http://menu-api.default.svc.cluster.local`.
6. **Make it permanent:** generate YAML with `--dry-run=client -o yaml`, commit it next to the Deployment, and let the pipeline apply it.

The first attempt actually failed. Harsh typed `--port=80` without `--target-port`, so the target port became 80 while the app listened on 8080. The Service had endpoints, yet every call was refused. Adding `--target-port=8080` fixed it in seconds.

> 💡 **What changed**
> 
> The pods are just as temporary as before. A month later, when nodes were recycled again during dinner rush, pods moved and got new IPs, and the menu kept loading because the backend now talked to a name that Kubernetes kept pointing at ready pods.

---

## 8. Common Myths

**✅ Pros**

- Reality: expose only creates a Service object. Routing is done by kube-proxy and DNS.
- Reality: the default type is ClusterIP, which is reachable only inside the cluster.
- Reality: expose is fine for learning and for generating YAML; production Services should live in Git.
- Reality: a Service sends traffic only to pods that match the selector and pass readiness.

**❌ Cons**

- Myth: kubectl expose opens your app to the internet.
- Myth: expose creates an Ingress with a public URL.
- Myth: imperative commands like expose are banned in real work.
- Myth: a Service sends traffic to every pod in the namespace.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Skipping `--target-port` when ports differ | Target port equals `--port`, calls get refused | Always set both when the app port differs |
| Exposing a pod with no labels | kubectl cannot build a selector and fails | Expose the Deployment, or label the pod first |
| Using LoadBalancer for internal services | Each one creates a paid cloud load balancer | Use ClusterIP inside the cluster |
| Not checking EndpointSlices | Service exists but routes to nothing | Run `kubectl get endpointslices` after exposing |
| Expecting a public URL on kind or minikube | EXTERNAL-IP stays pending forever | Use port-forward, or `minikube tunnel` |

---

## 10. Interview Questions on This Topic

Service questions are almost guaranteed in a Kubernetes round, and expose is often the hands on part.

| Question | What a strong answer includes |
|---|---|
| What does kubectl expose do? | Creates a Service using the selector and ports of an existing resource |
| Which resources can you expose? | Pod, Service, Deployment, ReplicaSet, ReplicationController |
| port vs targetPort vs nodePort? | Service port, container port, and the 30000 to 32767 port on every node |
| Service has no endpoints. Why? | Selector mismatch, pods not ready, or wrong namespace |
| ClusterIP vs NodePort vs LoadBalancer? | Each layer adds reach; LoadBalancer includes a NodePort and ClusterIP |

#### A weak answer and a strong one

> kubectl expose is used to expose a deployment so people can access it.

> kubectl expose creates a Service for an existing resource by copying its selector and ports. The default is ClusterIP, so it is internal only unless I pass --type NodePort or LoadBalancer. I always set --target-port when the container port differs, then check the EndpointSlice. Once we had a Service with zero endpoints because the selector had app=menu while pods had app=menu-api.

The strong answer explains the mechanism, names the default type, and shows the debugging habit that comes from real use.

---

## 11. Try This Today

About 20 minutes on a free local cluster with kind or minikube.

- **Create:** `kubectl create deployment web --image=nginx:1.27 --replicas=3`.
- **Expose:** `kubectl expose deployment web --port=80`, then `kubectl get svc,endpointslices`.
- **Break it:** delete the Service and expose again with `--port=80 --target-port=8080`. Port forward and watch the connection fail, because nginx listens on 80.
- **Generate YAML:** run the expose command with `--dry-run=client -o yaml` and compare it with the live object from `kubectl get svc web -o yaml`.
- **Watch it heal:** delete one pod and run the EndpointSlice command again to see the new IP appear.

---

## 12. Key Takeaways

- kubectl expose creates a Service from an existing resource's selector and ports.
- Services give pods a stable IP and DNS name, so never hard code pod IPs.
- Set --target-port whenever the container listens on a different port.
- ClusterIP is the default; NodePort and LoadBalancer add outside access, and expose never creates an Ingress.
- Use --dry-run=client -o yaml to turn a quick expose into YAML for Git.
- Next up is **rollout**, which shows how to watch, pause, restart and undo Deployment updates without downtime.
