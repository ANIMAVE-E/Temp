# What is a Pod?

*Kubernetes › Pods*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-what-is-a-pod

Aadhya was a backend engineer at a grocery delivery startup in Pune. The order API had lived for two years on two EC2 machines, and the company had just moved everything to Amazon EKS. Aadhya copied a short YAML file from a blog, ran `kubectl apply`, and the order API came up in about a minute. For nine days it worked perfectly. Kubernetes heals itself, everyone said, so nobody worried.

On a Saturday night the platform team upgraded the worker nodes. Their script drained each old node with `--force`, and the order API pod was evicted along with everything else. Every other service came back on the new nodes within a minute. The order API did not come back at all. For 26 minutes the app showed a spinner at checkout, about 1,400 orders failed, and the business lost close to ₹6 lakh in sales. When Aadhya finally looked, `kubectl get pods` simply said *No resources found*. The pod had not crashed. It was gone, and nothing in the cluster was trying to bring it back.

The YAML had created a bare **Pod**. To understand why that mattered, Aadhya had to understand what a pod really is, and that is exactly where this module starts.

![Map of this topic. At the top is What is a Pod. Below it are six parts: the smallest unit, what Kubernetes runs. Why not containers, shared network and storage. Inside a pod, sandbox, IP and volumes. Your first manifest, apply, get and describe. Pods at work, Aadhya's lost pod. And interview questions, what they really ask.](../images/kubernetes-what-is-a-pod/1796028111396-53037311.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Pod Actually Is

> 💡 **In one line**
> 
> A Pod is the smallest thing Kubernetes can create and schedule: a wrapper around one or more containers that always run together on the same node and share one network identity (one IP address) and any volumes you give them.

Kubernetes never runs a container on its own. You ask for a pod, and the pod holds your container. Most pods hold exactly one container, your app. Some hold a main app plus a small helper, such as a log shipper or a proxy. Either way, the containers inside a pod are scheduled together, start on the same machine and die together.

A pod is also **ephemeral**. It is created, it runs, and one day it ends: the node dies, someone deletes it, or it gets evicted. A pod is never moved or revived. If something new is needed, Kubernetes creates a brand new pod with a new name and usually a new IP. Keep this idea in mind, because it is the whole reason Aadhya's order API vanished.

> Think of a pod as a small logical host for your app: one IP, a shared set of disks, and the processes that belong together.

---

## 2. Why Kubernetes Wraps Containers in Pods

Docker alone runs containers. So why add another layer? Because real apps often need two processes that behave as if they were on the same machine. A web app and its log shipper need to read the same files. An app and its local proxy need to talk over `localhost`. Putting each in a separate container is good packaging; putting them in one pod gives them the closeness they need.

| What containers in one pod share | What that means in practice |
|---|---|
| Network namespace | One IP for the whole pod; containers reach each other on localhost and cannot both use the same port |
| Volumes | Any volume declared in the pod, such as an emptyDir, can be mounted by every container |
| IPC namespace | They can use shared memory and System V IPC with each other |
| Lifecycle and node | They are scheduled to the same node and start and stop as one unit |
| Process namespace (optional) | Only if you set shareProcessNamespace: true can they see each other's processes |

Each container still has its own filesystem from its own image, its own CPU and memory limits, and its own restart count. Sharing is deliberate and limited.

---

## 3. Inside a Pod: The Sandbox

When the kubelet starts a pod, the container runtime first creates a **pod sandbox**. On Linux this is a tiny *pause* container whose only job is to hold the network namespace open. Your real containers then join that namespace. If your app container crashes and restarts, the sandbox stays, so the pod keeps the same IP.

![Inside a pod. At the top is the worker node ip-10-0-41-27, in black. It runs the pod sandbox, a pause container that owns the pod's one IP, in yellow. The sandbox holds two containers: an app container that listens on port 8080 and a helper container that calls localhost:8080. Both containers point down to a shared volume, an emptyDir mounted by both, in yellow.](../images/kubernetes-what-is-a-pod/1796028112336-226349103.png)

*The sandbox owns the IP. Containers share it and any volumes the pod declares.*

You rarely see the sandbox, but you can. On an EKS node with containerd, `crictl` lists sandboxes as pods. The output below is from such a node; your IDs will differ.

```bash
sudo crictl pods --name order-api
```

```plaintext
POD ID              CREATED             STATE               NAME                NAMESPACE           ATTEMPT             RUNTIME
a3f9c1d27e8b4       3 minutes ago       Ready               order-api           default             0                   (default)
```

---

## 4. Your First Pod Manifest

Here is the kind of file Aadhya applied. Every Kubernetes object has the same four top level keys: `apiVersion`, `kind`, `metadata` and `spec`.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: order-api
  labels:
    app: order-api
    team: checkout
spec:
  containers:
    - name: order-api
      image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/order-api:2.4.1
      ports:
        - containerPort: 8080
      env:
        - name: DB_HOST
          value: orders-db.internal
      resources:
        requests:
          cpu: 250m
          memory: 256Mi
        limits:
          memory: 512Mi
```

*pod.yaml: one container, one port, one environment variable and resource settings.*

- **apiVersion: v1 and kind: Pod:** pods belong to the core API group, so the version is just v1.
- **metadata.labels:** key value tags. Services and Deployments find pods by these labels, so name them with care.
- **containers:** a list, because a pod can hold more than one. Each entry needs a name and an image.
- **containerPort:** documents the port the app listens on. It does not open or publish anything by itself.
- **resources.requests:** what the scheduler reserves on a node. 250m means a quarter of one CPU core.
- **resources.limits:** the ceiling. Going above the memory limit gets the container killed with OOMKilled.

---

## 5. Creating and Inspecting a Pod

```bash
kubectl apply -f pod.yaml
kubectl get pods -o wide
```

*`-o wide` adds the pod IP and the node it landed on.*

On an EKS cluster in ap-south-1 the output looks like this; your names and IPs will differ.

```plaintext
pod/order-api created
NAME        READY   STATUS    RESTARTS   AGE   IP            NODE                                        NOMINATED NODE   READINESS GATES
order-api   1/1     Running   0          42s   10.0.42.118   ip-10-0-41-27.ap-south-1.compute.internal   <none>           <none>
```

`READY 1/1` means one of one containers is ready. When something looks wrong, `describe` is the first stop, and the *Events* section at the bottom tells the story of the pod's start.

```bash
kubectl describe pod order-api
```

```plaintext
Name:             order-api
Namespace:        default
Node:             ip-10-0-41-27.ap-south-1.compute.internal/10.0.41.27
Labels:           app=order-api
                  team=checkout
Status:           Running
IP:               10.0.42.118
...
Events:
  Type    Reason     Age   From               Message
  ----    ------     ----  ----               -------
  Normal  Scheduled  48s   default-scheduler  Successfully assigned default/order-api to ip-10-0-41-27.ap-south-1.compute.internal
  Normal  Pulling    47s   kubelet            Pulling image "123456789012.dkr.ecr.ap-south-1.amazonaws.com/order-api:2.4.1"
  Normal  Pulled     42s   kubelet            Successfully pulled image in 4.8s
  Normal  Created    42s   kubelet            Created container: order-api
  Normal  Started    42s   kubelet            Started container order-api
```

#### Four more commands you will use daily

```bash
kubectl logs order-api --tail=20
kubectl exec -it order-api -- sh
kubectl port-forward pod/order-api 8080:8080
kubectl delete pod order-api
```

*Read logs, open a shell inside the container, reach the pod from your laptop, and delete it.*

---

## 6. How a Pod Goes From YAML to Running

Applying a pod does not start a container straight away. Several components each do one small job.

![Path of a new pod in two rows. First row: kubectl apply sends the Pod YAML. The API server validates it and saves it to etcd. The scheduler, in yellow, picks a node. Second row: the kubelet on that node, in yellow, sees a pod assigned to it. containerd pulls the image and starts the containers. Finally the pod is Running, with an IP assigned, shown in black.](../images/kubernetes-what-is-a-pod/1796028113119-905640581.png)

*The API server stores the wish; the scheduler and kubelet make it real.*

1. The API server checks the YAML against the Pod schema and stores the object in etcd. The pod now exists, in the *Pending* phase.
2. The scheduler sees a pod with no node, filters nodes that have enough requested CPU and memory, scores them and writes the chosen node into `spec.nodeName`.
3. The kubelet on that node notices, asks containerd to create the sandbox, the CNI plugin gives the pod an IP, and the images are pulled.
4. The containers start and the pod moves to *Running*.

> **Note**
> 
> Nothing in that list watches the pod afterwards to recreate it somewhere else. The kubelet restarts crashed containers on the same node, but if the node or the pod itself is gone, a bare pod stays gone.

---

## 7. Who Should Own Your Pods: Aadhya's Fix

In real clusters you almost never write `kind: Pod` yourself. You write a controller, and the controller creates pods from a template and replaces them when they disappear.

| Object | What it does with pods | Typical use |
|---|---|---|
| Bare Pod | Creates one pod; nothing replaces it | Quick tests and debugging only |
| Deployment | Keeps N identical pods running and rolls out new versions | Stateless APIs and web apps |
| StatefulSet | Stable names like db-0, db-1 and per pod storage | Databases, Kafka, ZooKeeper |
| DaemonSet | One pod on every matching node | Log agents, node exporters, CNI |
| Job and CronJob | Pods that run to completion, once or on a schedule | Migrations, reports, backups |

So the fix for Aadhya was not a better pod. It was letting a Deployment own the pods. Aadhya wrapped the same container spec in a pod template:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-api
spec:
  replicas: 3
  selector:
    matchLabels:
      app: order-api
  template:
    metadata:
      labels:
        app: order-api
        team: checkout
    spec:
      containers:
        - name: order-api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/order-api:2.4.1
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
            limits:
              memory: 512Mi
```

*deployment.yaml: the template block is exactly a pod spec.*

At the next node upgrade the team drained one node on purpose and watched. Within seconds the Deployment's ReplicaSet created a replacement on another node. The output below is from that test; your hashes and ages will differ.

```bash
kubectl drain ip-10-0-41-27.ap-south-1.compute.internal --ignore-daemonsets --delete-emptydir-data
kubectl get pods -l app=order-api
```

```plaintext
NAME                         READY   STATUS    RESTARTS   AGE
order-api-6d9c8b7f5d-4kq2x   1/1     Running   0          12s
order-api-6d9c8b7f5d-p8wzn   1/1     Running   0          3d2h
order-api-6d9c8b7f5d-zt7rm   1/1     Running   0          3d2h
```

Notice the new pod has a new name. It is a fresh pod, not the old one moved. Checkout stayed up for the whole upgrade, and the incident report closed with one action item: no bare pods in production.

> 💡 **What changed**
> 
> Kubernetes does heal itself, but only through controllers. A pod is a single, disposable instance. The Deployment is the thing that remembers you wanted three of them.

---

## 8. Common Myths

**✅ Pros**

- Reality: a pod can hold several containers, though most hold one.
- Reality: a deleted or evicted bare pod is never recreated; controllers do that.
- Reality: pods are replaced, not moved; the new one gets a new name and usually a new IP.
- Reality: containerPort is documentation; a Service is what exposes a pod.

**❌ Cons**

- Myth: a pod is just another word for a container.
- Myth: Kubernetes always brings any pod back on its own.
- Myth: when a node dies, Kubernetes moves the pod to another node.
- Myth: listing containerPort makes the app reachable from outside.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running bare pods in production | Pod disappears on node drain or failure and stays gone | Use a Deployment, StatefulSet or Job |
| Hardcoding a pod IP in config | IP changes every time the pod is replaced | Put a Service in front and use its DNS name |
| Packing unrelated apps into one pod | They scale together and one crash affects both | One app per pod; only tightly coupled helpers share |
| Two containers on the same port | Second container fails with address already in use | Give each container its own port |
| Skipping resource requests | Scheduler overpacks nodes and pods get evicted | Set CPU and memory requests on every container |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a pod? | Smallest deployable unit, one or more containers, shared network namespace and volumes, same node |
| Why not schedule containers directly? | Tightly coupled processes need localhost and shared files; the pod is the unit of scheduling |
| What is the pause container? | Holds the pod's network namespace so the IP survives app container restarts |
| What happens when a node dies? | Bare pods are lost; controllers create new pods elsewhere with new names |
| Pod vs Deployment? | Pod is one instance; Deployment keeps a count and manages rollouts through ReplicaSets |

#### A weak answer and a strong one

> A pod is a container in Kubernetes. Kubernetes restarts it if it fails.

> A pod is the smallest unit Kubernetes schedules. It wraps one or more containers that share an IP and volumes and always run on the same node. Pods are disposable, so in production I let a Deployment create them. We once lost a bare pod during a node drain and nothing brought it back, which is why our cluster policy now rejects kind: Pod in production namespaces.

The strong answer explains sharing, says pods are disposable and backs it with a real lesson learned.

---

## 11. Try This Today

Use **kind** on your laptop (free, needs Docker) or the free Kubernetes playground on Killercoda in your browser. It takes about 15 minutes.

1. Create a cluster with `kind create cluster --name lab`.
2. Run `kubectl run web --image=nginx:1.27 --port=80`, then `kubectl get pods -o wide` and note the IP.
3. Run `kubectl describe pod web` and read every line of the Events section.
4. Delete it with `kubectl delete pod web` and confirm nothing comes back.
5. Now run `kubectl create deployment web --image=nginx:1.27 --replicas=2`, delete one of its pods, and watch a new one appear with `kubectl get pods -w`.

---

## 12. Key Takeaways

- A pod is the smallest unit Kubernetes schedules, holding one or more containers on one node.
- Containers in a pod share one IP, localhost and any declared volumes, but keep their own filesystems and limits.
- A sandbox, the pause container, owns the pod's network namespace.
- Pods are disposable. They are replaced, never moved or revived.
- In production, let a Deployment, StatefulSet, DaemonSet or Job create pods for you.
- Next up is **Pod Lifecycle**, which follows a pod through Pending, Running, Succeeded and Failed and explains what CrashLoopBackOff really means.
