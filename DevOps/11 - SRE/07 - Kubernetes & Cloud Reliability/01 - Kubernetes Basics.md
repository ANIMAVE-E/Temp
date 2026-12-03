# Kubernetes Basics

*SRE › Kubernetes & Cloud Reliability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-kubernetes-basics

Trisha was the only SRE at a cloud kitchen company in Hyderabad that handled about 40,000 orders a day. The order service ran on six EC2 instances behind a load balancer. Each instance was set up by hand, the app was started by a systemd unit, and every deploy was a 30 line shell script that logged into the machines one by one. It worked, most days.

On the Saturday before Diwali, at 8:40 PM, one instance failed a hardware check and AWS stopped it. The load balancer took it out, but the remaining five could not carry the festival peak. CPU sat at 95%, requests timed out, and customers began posting screenshots of failed payments. Trisha launched a new instance, installed Java, copied the jar and fixed the config file by hand. It took 14 minutes. About 2,300 orders failed, roughly ₹4.6 lakh in lost sales on the busiest night of the quarter.

The postmortem had one blunt action item: stop being the restart button. The team moved the service to Amazon EKS. This lesson covers what Trisha had to learn first, the basics of Kubernetes seen through an SRE's eyes. Not every feature, just the parts that keep a service alive when machines and processes fail.

![Map of this topic. At the top is Kubernetes Basics. Below it are six parts: desired state, declare it and Kubernetes keeps it. The cluster, control plane and nodes. Core objects, Pod, Deployment and Service. kubectl hands on, apply, get and describe. Node failure replayed, Trisha's Diwali night. And interview questions, what they really ask.](../images/sre-kubernetes-basics/1796026816694-861632047.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Kubernetes Is

> 💡 **In one line**
> 
> Kubernetes is an open source container orchestrator that keeps your applications in the state you declare, by constantly comparing what you asked for with what is actually running and fixing the difference.

Google open sourced Kubernetes in 2014, and it is now maintained under the Cloud Native Computing Foundation (CNCF). People often shorten it to **K8s**, because there are eight letters between the K and the s. Most companies run a managed version: **Amazon EKS**, **Azure Kubernetes Service (AKS)**, **Google Kubernetes Engine (GKE)** or **Red Hat OpenShift**.

For an SRE, the interesting part is not containers. It is that Kubernetes turns runbook steps into automation. Restart the crashed process. Replace the pods a dead machine was running. Keep traffic away from instances that are not ready. Roll out a new version a few pods at a time. Each used to be a 2 AM page; now a controller does it in a loop.

> Kubernetes does not make your app reliable on its own. It makes the boring recovery steps automatic, so your attention goes to the hard ones.

---

## 2. Desired State and the Reconciliation Loop

With Trisha's old setup, every change was *imperative*: run this command, then that one, in this order. Kubernetes is *declarative*. You write down what you want, for example three copies of the order service, and Kubernetes works out the steps.

![The reconciliation flow from top to bottom. You apply YAML that says replicas 3. The API server saves the desired state in etcd, highlighted in yellow. Controllers compare desired with actual, also yellow. The scheduler picks a node for each new pod. The kubelet on that node starts containers and reports status. At the bottom, in black, actual matches desired with 3 pods Running.](../images/sre-kubernetes-basics/1796026817618-227780334.png)

*Every Kubernetes feature follows this pattern: store the wish, compare, act, report.*

- **Desired state:** what you declared, stored as an object in the API server.
- **Actual state:** what is really running, reported by the kubelet on each node.
- **Controller:** a loop that watches both and takes action whenever they differ. The ReplicaSet controller, for example, creates a new pod the moment one goes missing.

This loop never stops. It does not matter whether a pod vanished because of a crash, a deleted node or a person running the wrong command. The controller only sees that 2 is not 3, and it fixes it.

---

## 3. What a Cluster Is Made Of

A cluster has two halves. The **control plane** makes decisions, and the **worker nodes** run your containers.

![Cluster layout in two rows. Top row, left to right: scheduler and controllers, which place pods and fix drift, shown in yellow, point to the kube-apiserver in black, the front door, which points to etcd, which holds all cluster state. Bottom row: node 1, node 2 and node 3, each running the kubelet and pods. The kube-apiserver points down to all three worker nodes.](../images/sre-kubernetes-basics/1796026818692-423729603.png)

*Everything talks through the API server. Nothing talks to etcd directly except the API server.*

| Component | Runs on | What it does | If it fails |
|---|---|---|---|
| kube-apiserver | Control plane | Validates and stores every object, serves kubectl | No changes possible, but running pods keep serving |
| etcd | Control plane | Key value store holding all cluster state | Without a backup, the cluster forgets everything |
| kube-scheduler | Control plane | Chooses a node for each new pod | New pods stay Pending |
| kube-controller-manager | Control plane | Runs the Deployment, ReplicaSet and Node controllers | No self healing and no replacements |
| kubelet | Every node | Starts containers, runs probes, reports status | That node stops being managed |
| kube-proxy | Every node | Programs Service routing rules with iptables, IPVS or nftables | Service traffic on that node can break |

On EKS, AKS and GKE the cloud provider runs and patches the control plane for you. You look after the nodes, or hand them over too with options like EKS Auto Mode and GKE Autopilot. Either way, knowing which component does what tells you where to look during an incident.

---

## 4. The Core Objects an SRE Touches Daily

- **Pod:** the smallest unit Kubernetes runs. One or more containers that share an IP address and storage. Pods are disposable; never get attached to one.
- **ReplicaSet:** keeps a fixed number of identical pods running. You rarely create one yourself.
- **Deployment:** manages ReplicaSets for you and handles version changes. This is what you write for a stateless service.
- **Service:** a stable name and virtual IP in front of a changing set of pods. Pods come and go; the Service address does not.
- **Namespace:** a folder for objects, used to separate teams or environments and to apply quotas.

Here is the manifest Trisha wrote for the order service. Save it as `order-service.yaml`.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-service
  namespace: orders
  labels:
    app: order-service
spec:
  replicas: 3
  selector:
    matchLabels:
      app: order-service
  template:
    metadata:
      labels:
        app: order-service
    spec:
      containers:
        - name: app
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/order-service:2.8.1
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
            limits:
              memory: 768Mi
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: topology.kubernetes.io/zone
          whenUnsatisfiable: ScheduleAnyway
          labelSelector:
            matchLabels:
              app: order-service
---
apiVersion: v1
kind: Service
metadata:
  name: order-service
  namespace: orders
spec:
  selector:
    app: order-service
  ports:
    - port: 80
      targetPort: 8080
```

*A Deployment with three replicas spread across zones, and a Service in front of it.*

- **replicas: 3:** the desired state. Lose one pod and a new one is created.
- **selector and labels:** how the Deployment and the Service find their pods. They must match exactly.
- **resources.requests:** what the scheduler reserves on a node. Without requests, nodes get overpacked and pods fight for CPU during peaks.
- **limits.memory:** a hard cap. A container that crosses it is killed with reason OOMKilled.
- **topologySpreadConstraints:** spreads the replicas across availability zones, so one zone outage cannot take all three.

---

## 5. kubectl Hands On

`kubectl` is the command line client that talks to the API server. These are the commands Trisha now uses every day.

```bash
kubectl create namespace orders
kubectl apply -f order-service.yaml
kubectl get pods -n orders -o wide
```

*`apply` sends the desired state. `-o wide` adds the pod IP and the node.*

On a small EKS cluster in the Mumbai region (ap-south-1) the output looks like this; your names will differ.

```plaintext
namespace/orders created
deployment.apps/order-service created
service/order-service created
NAME                             READY   STATUS    RESTARTS   AGE   IP           NODE                                         NOMINATED NODE   READINESS GATES
order-service-6d8f7c9b54-2xkqp   1/1     Running   0          41s   10.0.1.37    ip-10-0-1-118.ap-south-1.compute.internal    <none>           <none>
order-service-6d8f7c9b54-7tnwz   1/1     Running   0          41s   10.0.2.84    ip-10-0-2-205.ap-south-1.compute.internal    <none>           <none>
order-service-6d8f7c9b54-qm4vd   1/1     Running   0          41s   10.0.3.19    ip-10-0-3-47.ap-south-1.compute.internal     <none>           <none>
```

Three pods on three different nodes, one per zone. Now test self healing by deleting a pod on purpose and watching.

```bash
kubectl delete pod order-service-6d8f7c9b54-2xkqp -n orders
kubectl get pods -n orders -w
```

```plaintext
NAME                             READY   STATUS              RESTARTS   AGE
order-service-6d8f7c9b54-7tnwz   1/1     Running             0          6m12s
order-service-6d8f7c9b54-qm4vd   1/1     Running             0          6m12s
order-service-6d8f7c9b54-h8zrl   0/1     ContainerCreating   0          1s
order-service-6d8f7c9b54-h8zrl   1/1     Running             0          4s
```

A new pod with a new name appeared within a second. No ticket, no SSH. When something does go wrong, these three commands answer most questions.

```bash
kubectl describe pod order-service-6d8f7c9b54-h8zrl -n orders
kubectl logs deploy/order-service -n orders --tail=50
kubectl get events -n orders --sort-by=.lastTimestamp
```

*`describe` shows status and recent events, `logs` shows app output, and `get events` shows what the cluster did and why.*

> **Note**
> 
> Always pass `-n` with the namespace, or set it once with `kubectl config set-context --current --namespace=orders`. Many confused minutes in incidents come from looking at the wrong namespace.

---

## 6. What Kubernetes Fixes For You, and What It Does Not

| Failure | What Kubernetes does by default | What you still have to set up |
|---|---|---|
| Container process crashes | kubelet restarts it with growing back off (CrashLoopBackOff) | Fix the bug and alert on restart counts |
| App hangs but the process lives | Nothing, the pod looks Running | A liveness probe (next topic) |
| Pod deleted or evicted | ReplicaSet creates a replacement | Enough replicas to absorb the gap |
| Node dies | Pods are replaced after the node is NotReady and a default 300 second toleration ends | Spread replicas across nodes and zones |
| Traffic spike | Nothing | HorizontalPodAutoscaler and node autoscaling |
| Bad release | A rolling update stalls if new pods never become ready | Readiness probes and a rollback habit |

The node row matters most for Trisha's story. When a node stops reporting, the node controller marks it NotReady and its pods stop receiving Service traffic. The pods themselves are only replaced after the default toleration of 300 seconds. That is why three spread replicas matter: the two healthy pods carry the load during those minutes.

---

## 7. Trisha's Diwali Night, Replayed on Kubernetes

Two months after the migration, a worker node failed during the evening peak. This time the story was short.

1. **Node stops reporting:** the node controller marks `ip-10-0-2-205` NotReady within about a minute.
2. **Traffic shifts:** the pod on that node is marked not ready, so the Service sends requests only to the two healthy pods.
3. **Replacement starts:** after the toleration window, the ReplicaSet creates a new pod and the scheduler places it on a healthy node.
4. **Capacity returns:** the autoscaling group launches a fresh node in the background.
5. **Trisha checks:** `kubectl get nodes` and `kubectl get pods -n orders -o wide` confirm three Running pods.

```plaintext
NAME                                         STATUS     ROLES    AGE   VERSION
ip-10-0-1-118.ap-south-1.compute.internal    Ready      <none>   41d   v1.34.2-eks-113cf36
ip-10-0-2-205.ap-south-1.compute.internal    NotReady   <none>   41d   v1.34.2-eks-113cf36
ip-10-0-3-47.ap-south-1.compute.internal     Ready      <none>   41d   v1.34.2-eks-113cf36
```

*What `kubectl get nodes` showed during the failure; your versions will differ.*

Orders kept flowing at a slightly higher latency for a few minutes. Zero orders were lost, and Trisha read about it in the morning instead of fighting it at night.

> 💡 **What changed**
> 
> Machines still fail, exactly as before. The difference is that recovery is no longer a person following a runbook. It is a controller that never sleeps, working from a desired state Trisha wrote down once.

---

## 8. Common Myths

**✅ Pros**

- Reality: Kubernetes restarts and replaces things, but your app still needs probes, enough replicas and sane resource settings.
- Reality: a managed service like EKS or GKE hides most control plane work, so small teams run it well.
- Reality: running pods keep serving even if the control plane is briefly down.
- Reality: pods are cattle; a pod that is deleted and recreated is normal, healthy behaviour.

**❌ Cons**

- Myth: moving to Kubernetes makes any app highly available.
- Myth: you need a big platform team before you can use Kubernetes.
- Myth: if the API server goes down, every app in the cluster goes down.
- Myth: a pod that keeps getting new names means something is broken.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running a single replica | Any pod or node loss is a full outage | Run at least 2, ideally 3 across zones |
| No resource requests | The scheduler overpacks nodes and pods starve at peak | Set CPU and memory requests from real usage |
| Creating bare pods | Nothing recreates them when they die | Always use a Deployment or similar controller |
| Fixing things with kubectl edit in production | The YAML in Git and the cluster drift apart | Change the manifest and apply it, ideally through GitOps |
| Labels that do not match the selector | The Service has no endpoints and returns errors | Check with kubectl get endpointslices |

---

## 10. Interview Questions on This Topic

SRE interviews treat Kubernetes as a reliability tool, so expect questions about failure, not just syntax.

| Question | What a strong answer includes |
|---|---|
| What is desired state? | Declarative config stored in the API server, controllers reconcile actual towards it |
| What happens when a node dies? | NotReady, pods removed from Service endpoints, replaced after the 300 second toleration |
| Deployment vs ReplicaSet vs Pod? | Deployment manages ReplicaSets for versions, ReplicaSet keeps the count, Pod runs containers |
| What is stored in etcd? | All cluster objects and state, which is why it needs backups |
| Why set resource requests? | Scheduling decisions, node packing and predictable behaviour under load |

#### A weak answer and a strong one

> Kubernetes is a tool that runs Docker containers and scales them automatically.

> Kubernetes stores a desired state, like three replicas, and controllers keep reconciling the cluster towards it. If a pod crashes the kubelet restarts it, and if a node dies the pods are recreated elsewhere after the default toleration. It does not fix a hung app or a traffic spike by itself, so I add probes, spread replicas across zones and set an autoscaler. After we moved our order service to EKS, a node failure during peak lost zero orders.

The strong answer explains the mechanism, names the limits and ends with a real result. That shows the candidate thinks like an SRE, not just a kubectl user.

---

## 11. Try This Today

Build a free three worker cluster on your laptop with **kind** (Kubernetes in Docker) and watch self healing for yourself. Save this as `kind-lab.yaml`.

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
  - role: worker
  - role: worker
  - role: worker
```

- **Create the cluster:** `kind create cluster --name lab --config kind-lab.yaml`, then `kubectl get nodes`.
- **Deploy:** apply the order service manifest from section 4 with the image changed to `nginx:1.27` and `containerPort` 80.
- **Break a pod:** delete one with `kubectl delete pod` and watch a replacement appear with `-w`.
- **Break a node:** run `kubectl drain lab-worker --ignore-daemonsets` and see the pods move to the other workers.
- **Clean up:** `kind delete cluster --name lab`.

---

## 12. Key Takeaways

- Kubernetes keeps a declared desired state and controllers reconcile reality towards it, all day, every day.
- The control plane decides and the nodes run pods; everything goes through the API server and state lives in etcd.
- Deployments, ReplicaSets, Pods and Services are the core objects behind any stateless service.
- Crashed containers and lost pods are fixed automatically; hung apps, spikes and bad releases need probes, autoscaling and rollout settings.
- Spread at least three replicas across zones so a node failure is a non event.
- Next up is **Health Checks**, which shows how liveness, readiness and startup probes tell Kubernetes when a pod is truly healthy.
