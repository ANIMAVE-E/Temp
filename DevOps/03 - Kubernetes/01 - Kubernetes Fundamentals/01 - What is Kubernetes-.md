# What is Kubernetes?

*Kubernetes › Kubernetes Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-what-is-kubernetes

Yuvan was a backend engineer at a cloud kitchen startup in Hyderabad. The company ran 42 Docker containers on 7 EC2 virtual machines, and the only map of what ran where was a shared spreadsheet plus a bash script full of `docker run` lines. It worked, mostly.

Then one Saturday at 8:15 PM, right in the dinner rush, one of the VMs failed its AWS status check and went dark. Four containers of the order service lived on it. The two order containers left elsewhere could not take the full load and started timing out. Nobody noticed for 22 minutes. By the time Yuvan had started replacement containers by hand on other machines, about 1,100 orders had failed, roughly ₹3.5 lakh of food that never got cooked.

On Monday the CTO asked: "What actually is Kubernetes, and would it have saved us on Saturday?" This lesson is Yuvan's answer.

![Map of this topic. A black header node reads What is Kubernetes and points to six parts. The one line idea, run containers across many servers. Your first cluster, kind, a Deployment and a Service. Desired state, the loop that never stops. Yuvan's Saturday, a dead server replayed. Parts of a cluster, control plane and nodes. And interview questions, what they really ask.](../images/kubernetes-what-is-kubernetes/1796028176814-273441811.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Kubernetes Actually Is

> 💡 **In one line**
> 
> Kubernetes is an open source platform that runs your containers across a group of servers, keeps the number of copies you asked for always running, and replaces them on its own when they crash or when a server dies.

You tell Kubernetes what you want, for example "three copies of the orders container, each with 128 MiB of memory, reachable on port 80". Kubernetes decides which servers should run them, starts them, watches them, and fixes things when reality drifts from what you asked for. That group of servers is called a **cluster**, and the work of placing and supervising containers across it is called **container orchestration**.

The name comes from the Greek word for helmsman, the person who steers a ship, which is why the logo is a ship's wheel. People shorten it to **K8s**. Google open sourced it in 2014, building on more than a decade of running its own internal cluster manager called Borg. Version 1.0 came out in July 2015, and Google donated the project to the newly formed Cloud Native Computing Foundation (CNCF), where it became the first project to graduate.

Today you rarely build Kubernetes from scratch at work. Most companies use a managed service: **Amazon EKS** on AWS, **Azure Kubernetes Service (AKS)**, **Google Kubernetes Engine (GKE)**, or **Red Hat OpenShift** in many banks and large enterprises.

---

## 2. The Problem It Was Built For

Docker solved packaging. One image runs the same way on a laptop and on a server. But Docker alone thinks about one machine at a time, and dozens of containers over many machines raise questions `docker run` cannot answer.

| Question | With docker run and scripts | With Kubernetes |
|---|---|---|
| Which server has room for this container? | Someone checks and decides by hand | The scheduler picks a node using CPU and memory requests |
| A container crashed. Who restarts it? | A restart flag on that one machine, if set | The kubelet restarts it, and controllers replace lost pods |
| A whole server died. Now what? | An engineer starts containers elsewhere | Pods are recreated on healthy nodes automatically |
| How do other services find this one? | Hardcoded IPs or a manual load balancer entry | A Service gives a stable name and IP |
| How do we release version 2? | SSH into each machine, one by one | A rolling update replaces pods a few at a time |
| Where is the record of what should run? | A spreadsheet and people's memory | YAML files kept in Git and stored in the cluster |

Every row in that middle column was a real part of Yuvan's week. Kubernetes takes that babysitting off human hands.

---

## 3. Desired State: The Idea Behind Everything

The single most important idea in Kubernetes is **desired state**. You do not give it a list of steps like "start container A on server 3". You describe the end result you want, and Kubernetes keeps working until the cluster matches it. This style is called **declarative**, as opposed to the **imperative** style of running commands one after another.

Small programs called **controllers** run this check in a loop, again and again, for as long as the cluster exists. If a Deployment says three replicas and only two pods exist, the controller creates one more. If someone starts a fourth by mistake, it removes one.

![The reconciliation loop in two rows. Top row from left to right: desired state, replicas 3, highlighted in yellow. Observe, only 2 pods running. Compare, 1 pod is missing. Bottom row: act, create 1 new pod, highlighted in yellow, then actual state, 3 pods running again, in black, then repeat, check again, forever.](../images/kubernetes-what-is-kubernetes/1796028178382-228417678.png)

*Controllers observe, compare and act in a loop that never stops.*

This loop is why people call Kubernetes **self healing**. It is not one special feature, just the same compare and fix loop applied to pods, nodes, endpoints and more.

---

## 4. The Parts of a Cluster

A cluster has two kinds of machines. The **control plane** is the brain that makes decisions. The **worker nodes** are the muscle that actually run your containers. Each part gets its own topic later.

![Flow from top to bottom. You run kubectl apply -f orders.yaml, shown in black. It goes to the API server, the only front door, in yellow. Below that a dashed box holds three control plane parts side by side: etcd stores the desired state, the scheduler picks a node per pod, and the controller manager fixes any drift. This box points to a second dashed box with worker node 1 and worker node 2, where the kubelet starts containers. At the bottom, in black, pods running, 3 copies of orders.](../images/kubernetes-what-is-kubernetes/1796028177610-128518246.png)

*Every request goes through the API server. The control plane decides, the nodes do the work.*

- **kube-apiserver:** the only entry point, served over HTTPS, usually on port 6443.
- **etcd:** a key value store holding the whole cluster state. Back it up.
- **kube-scheduler:** picks a node with enough CPU and memory for each new pod.
- **kube-controller-manager:** runs the controllers that reconcile Deployments, nodes and more.
- **kubelet:** the agent on every node that starts containers and reports their health.
- **Container runtime:** usually containerd or CRI-O, which pulls images and runs containers.
- **kube-proxy:** sets network rules so traffic to a Service reaches the right pods.

---

## 5. The First Objects You Will Meet

Everything in Kubernetes is an **object** that you describe in YAML and send to the API server. You only need five to read most beginner manifests.

| Object | What it is | Everyday example |
|---|---|---|
| Pod | The smallest unit Kubernetes runs: one or more containers that share network and storage | One running copy of the orders service |
| Deployment | Keeps a set number of identical pods running and handles rolling updates | "Always run 3 copies of orders:v2" |
| Service | A stable name and virtual IP that load balances across matching pods | Other apps call http://orders instead of a pod IP |
| Namespace | A folder that groups objects inside one cluster | Separate payments and dev namespaces |
| ConfigMap and Secret | Configuration and sensitive values kept outside the image | Database URL and password |

> **Note**
> 
> You almost never create bare pods in real work. Pods are disposable. A Deployment creates and replaces them for you, which is exactly what gives you self healing.

---

## 6. Your First Cluster, Hands On

You can run a real multi node cluster on a laptop with **kind** (Kubernetes in Docker), which runs each node as a Docker container. This config asks for one control plane node and two workers.

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
  - role: worker
  - role: worker
```

*kind-config.yaml: one control plane node and two worker nodes.*

```bash
kind create cluster --name lab --config kind-config.yaml
kubectl get nodes
```

*Create the cluster, then list its nodes. kind sets your kubectl context to kind-lab automatically.*

On a MacBook with Docker Desktop and a recent kind release the output looks like this; your version and ages will differ.

```plaintext
NAME                STATUS   ROLES           AGE   VERSION
lab-control-plane   Ready    control-plane   58s   v1.34.0
lab-worker          Ready    <none>          38s   v1.34.0
lab-worker2         Ready    <none>          38s   v1.34.0
```

#### Describe what you want

Now the manifest. The Deployment asks for three copies of a container, and the Service gives them one stable address. We use the public nginx image as a stand in for Yuvan's orders service.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders
  labels:
    app: orders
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
          image: nginx:1.27
          ports:
            - containerPort: 80
          resources:
            requests:
              cpu: 100m
              memory: 128Mi
            limits:
              memory: 256Mi
---
apiVersion: v1
kind: Service
metadata:
  name: orders
spec:
  selector:
    app: orders
  ports:
    - port: 80
      targetPort: 80
```

*orders.yaml: a Deployment with 3 replicas and a Service that selects pods by the label app: orders.*

- **replicas: 3:** the desired state. Kubernetes keeps three pods alive.
- **selector and labels:** both objects find their pods through the label `app: orders`.
- **resources.requests:** what the scheduler reserves per pod: a tenth of a CPU and 128 MiB.
- **limits.memory:** the ceiling. Past 256 MiB the container is killed and restarted.

#### Apply it and watch

```bash
kubectl apply -f orders.yaml
kubectl get pods -o wide
```

*Send the desired state to the API server, then list the pods with the node each one landed on.*

```plaintext
deployment.apps/orders created
service/orders created
NAME                      READY   STATUS    RESTARTS   AGE   IP           NODE          NOMINATED NODE   READINESS GATES
orders-6d4cf56db6-7xq2k   1/1     Running   0          24s   10.244.1.2   lab-worker    <none>           <none>
orders-6d4cf56db6-m9fzt   1/1     Running   0          24s   10.244.2.2   lab-worker2   <none>           <none>
orders-6d4cf56db6-tr8wp   1/1     Running   0          24s   10.244.2.3   lab-worker2   <none>           <none>
```

You never picked a node. The scheduler spread the pods across both workers. Now break something.

```bash
kubectl delete pod orders-6d4cf56db6-7xq2k
kubectl get pods
```

*Delete one pod by hand, then list the pods again a few seconds later.*

```plaintext
NAME                      READY   STATUS    RESTARTS   AGE
orders-6d4cf56db6-m9fzt   1/1     Running   0          2m10s
orders-6d4cf56db6-tr8wp   1/1     Running   0          2m10s
orders-6d4cf56db6-zq4hn   1/1     Running   0          4s
```

A new pod, `zq4hn`, is 4 seconds old. The Deployment's controller saw two pods where three were wanted and created one. That is the reconciliation loop from section 3, live on your laptop.

---

## 7. Yuvan's Saturday, Replayed on Kubernetes

Three months later the company moved the order service to a small EKS cluster with three worker nodes. Here is how the same kind of failure played out on a busy Friday night.

1. **The failure:** an EC2 worker node stopped responding at 8:40 PM. Two of the six order pods were running on it.
2. **Traffic moves first:** the node stopped sending heartbeats, Kubernetes marked it `NotReady` within about a minute, and those pods were taken out of the Service, so new requests went only to the four healthy pods.
3. **Pods are replaced:** after the default grace period of about five minutes, the two lost pods were evicted and the Deployment created replacements on the remaining nodes.
4. **Capacity returns:** the EKS managed node group replaced the broken EC2 instance, and the new node joined the cluster.
5. **Humans check later:** Yuvan ran `kubectl get pods -o wide` and confirmed six running pods.

> 💡 **What changed**
> 
> The servers still failed. Kubernetes does not stop hardware from breaking. What changed is that nobody had to notice, decide and type commands at 8:40 PM. A few requests were slow for about a minute, but there was no 22 minute outage and no ₹3.5 lakh of lost orders.

---

## 8. Common Myths

**✅ Pros**

- Reality: Kubernetes orchestrates containers; Docker or another tool still builds the images.
- Reality: a small team can run it well on a managed service like EKS, AKS or GKE.
- Reality: it restarts and replaces pods, but a buggy release still needs a rollback.
- Reality: you can learn it for free on a laptop with kind or minikube.

**❌ Cons**

- Myth: Kubernetes replaces Docker completely.
- Myth: Kubernetes is only for companies the size of Google.
- Myth: once you are on Kubernetes, nothing can go down.
- Myth: you need a cloud account and a big budget to start.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Creating bare pods instead of Deployments | A deleted or crashed pod is gone for good | Always run apps through a Deployment |
| Running only one replica | One node failure takes the app down | Run at least 2 or 3 replicas for anything users touch |
| Skipping resource requests | The scheduler packs pods badly and nodes run out of memory | Set CPU and memory requests on every container |
| Using kubectl edit for every change | The cluster drifts from what is in Git | Change the YAML file, commit it, then apply |
| Using the latest image tag | You cannot tell which version is running or roll back cleanly | Pin exact tags like orders:2.4.1 |

---

## 10. Interview Questions on This Topic

This question opens most container interviews. It tests the idea, not a memorised definition.

| Question | What a strong answer includes |
|---|---|
| What is Kubernetes? | Open source container orchestration, desired state, self healing, scheduling, CNCF, managed options |
| Declarative vs imperative? | You describe the end state in YAML; controllers reconcile instead of you running steps |
| What is a Pod? | Smallest deployable unit, one or more containers sharing network and storage, disposable |
| What happens when a node dies? | Node marked NotReady, pods removed from Services, evicted and recreated by controllers |
| Name the control plane components | kube-apiserver, etcd, kube-scheduler, kube-controller-manager, plus cloud-controller-manager on clouds |

#### A weak answer and a strong one

> Kubernetes is a tool by Google to manage Docker containers. It is used for scaling.

> Kubernetes is an open source container orchestrator, now run by the CNCF. You declare the desired state in YAML, like three replicas of a service, and controllers keep reconciling the cluster to match it, which gives you self healing, scheduling across nodes, Services for discovery and rolling updates. In my lab I deleted a pod from a three replica Deployment and watched a new one start in about four seconds.

The strong answer names the core idea, desired state, links it to the features and ends with something the candidate actually ran.

---

## 11. Try This Today

This takes about 20 minutes and costs nothing. You need Docker Desktop or any Docker engine.

- **Install the tools:** `brew install kind kubectl` on a Mac, or download the kind and kubectl binaries from their official sites on Linux or Windows.
- **Create the cluster:** save the kind config from section 6 and run `kind create cluster --name lab --config kind-config.yaml`.
- **Deploy:** save `orders.yaml` and run `kubectl apply -f orders.yaml`, then `kubectl get pods -o wide`.
- **Break it:** delete one pod and run `kubectl get pods` twice. Then change `replicas` to 5, apply again and watch two more appear.
- **Clean up:** `kind delete cluster --name lab` removes everything.

---

## 12. Key Takeaways

- Kubernetes is an open source container orchestrator that runs containers across a cluster of servers.
- You declare the desired state in YAML, and controllers keep reconciling the real cluster to match it.
- The control plane (API server, etcd, scheduler, controller manager) decides; worker nodes with the kubelet and a container runtime do the work.
- Pods are disposable. Deployments keep the right number running, and Services give them a stable address.
- Most companies use a managed service such as EKS, AKS, GKE or OpenShift rather than building clusters by hand.
- Next up is **Why Kubernetes?**, which looks at the concrete reasons teams adopt it and when it is not worth the effort.
