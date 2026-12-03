# Controller Manager

*Kubernetes › Kubernetes Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-controller-manager

Samar was an SRE at a payments startup in Gurugram. The company ran a kubeadm cluster in a colocation data centre: three control plane nodes and 16 workers handling UPI payments for small merchants. On a Friday evening a hardening change went out through Ansible. Among other things it added one flag to the controller manager manifest on all three control plane nodes: `--node-monitor-grace-period=40`. Nobody noticed that the unit was missing.

On Saturday, during the IPL final, worker-07 lost power at 8:15 PM. Its 14 payment pods vanished, yet `kubectl get nodes` still showed the server as Ready and the Service kept sending traffic to the dead pod IPs. About 6% of payments failed. Samar pushed a hotfix image, and `kubectl apply` said *configured*, but no new pods appeared. For 52 minutes and about 11,000 failed transactions, the cluster accepted every command and changed nothing.

The API server, etcd and scheduler were all healthy. The piece that was missing was the one that turns what you ask for into what actually runs.

![Map of this topic. At the top is a black header node, Controller Manager. Below it, a dashed box holds six parts in two rows. The control loop, desired versus actual. Controllers inside, such as Deployment, Node and EndpointSlice. A rollout step by step, from Deployment to Pods. Where it runs, static pod, flags and leases. Samar's IPL night, when nothing changed for 52 minutes. Interview questions, what they really ask.](../images/kubernetes-controller-manager/1796028537002-115240391.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Controller Manager Actually Is

> 💡 **In one line**
> 
> The kube-controller-manager is a single control plane process that runs dozens of built in controllers, each one a loop that watches the cluster through the API server and keeps changing it until the actual state matches the desired state.

When you create a Deployment with 12 replicas, nothing in etcd magically becomes 12 pods. The Deployment controller notices the Deployment and creates a ReplicaSet. The ReplicaSet controller notices it needs 12 pods and creates them. The scheduler places them and kubelets start them. Two of those four steps happen inside the controller manager.

Kubernetes ships these controllers as one binary, `kube-controller-manager`, so you run one process instead of thirty. Each controller still works on its own, with its own watches and queues.

---

## 2. The Control Loop

Every controller follows the same pattern, often called **reconciliation**.

![The control loop in two rows. First row: an informer watches objects through the API, changed object keys go into a work queue, and the reconcile step compares desired versus actual state, highlighted in yellow. Second row: the controller acts by creating, updating or deleting objects, the API server saves the change to etcd, and the new state is watched again so the loop repeats, shown in black.](../images/kubernetes-controller-manager/1796028537722-314903089.png)

*Controllers never talk to etcd or to each other. They only read and write through the API server.*

- **Informer:** keeps a local cache of the objects a controller cares about, fed by a watch, so it does not hammer the API server.
- **Work queue:** holds the keys of objects that changed, like `shop/orders`. Failed items are retried with backoff.
- **Reconcile:** reads the desired state from `spec`, looks at the real state and decides what to do. It must be safe to run again and again.
- **Status:** most controllers write what they observed back into `status`, which is what `kubectl get` shows you.

Controllers are *level based*, not event based. If a controller misses an event or restarts, it simply compares the current state again and fixes whatever differs. That is why a cluster heals itself once its controllers come back.

---

## 3. The Controllers Inside

These are the controllers you will meet most often. All of them run inside the one process.

| Controller | Watches | What it does |
|---|---|---|
| Deployment | Deployments | Creates and scales ReplicaSets for rollouts and rollbacks |
| ReplicaSet | ReplicaSets, Pods | Creates or deletes pods to match the replica count |
| StatefulSet, DaemonSet, Job, CronJob | Their own objects | Run ordered, per node, run once or scheduled pods |
| Node lifecycle | Node heartbeats (Leases) | Marks silent nodes NotReady, taints them, triggers eviction |
| EndpointSlice | Services, Pods | Keeps the list of ready pod IPs behind each Service |
| Horizontal Pod Autoscaler | HPAs, metrics | Changes replicas based on CPU or custom metrics |
| Garbage collector | ownerReferences | Deletes children when their owner is deleted |
| Namespace, ServiceAccount, PV binder | Their objects | Cleans up namespaces, creates default accounts, binds volumes |

Cloud specific controllers, such as the ones that create load balancers or delete nodes when a VM is gone, live in a separate process, the cloud controller manager, which is the next topic.

---

## 4. A Rollout, Step by Step

Here is what happens when you change the image of a Deployment.

![A Deployment rollout in two rows. First row: kubectl apply sends a new image tag, the Deployment controller creates a new ReplicaSet, highlighted in yellow, and the ReplicaSet controller creates the missing Pods, highlighted in yellow. Second row: the scheduler assigns a node, the kubelet starts the containers, and the rollout is done when the old ReplicaSet is scaled to 0, shown in black.](../images/kubernetes-controller-manager/1796028538372-971799100.png)

*Two controllers do the work before the scheduler and kubelet ever see a pod.*

```bash
kubectl -n payments set image deployment/payments-api api=registry.example.in/payments-api:3.8.2
kubectl -n payments rollout status deployment/payments-api
kubectl -n payments get rs -l app=payments-api
```

*Change the image, follow the rollout and list the ReplicaSets the Deployment controller manages.*

On a healthy cluster the output looks like this; hashes and ages will differ.

```plaintext
deployment.apps/payments-api image updated
Waiting for deployment "payments-api" rollout to finish: 4 out of 12 new replicas have been updated...
Waiting for deployment "payments-api" rollout to finish: 9 out of 12 new replicas have been updated...
deployment "payments-api" successfully rolled out
NAME                      DESIRED   CURRENT   READY   AGE
payments-api-5f8d7c6b9    0         0         0       9d
payments-api-7b9c6d5f4    12        12        12      2m
```

On Samar's broken night, the same `rollout status` printed a very different line, and kept printing it.

```plaintext
Waiting for deployment spec update to be observed...
```

That message means the Deployment's `metadata.generation` has moved ahead of `status.observedGeneration`. In plain words: you changed the spec and no controller has looked at it yet. It is one of the clearest signs that the controller manager is not running.

---

## 5. Where It Runs and How It Is Configured

On a kubeadm cluster the controller manager is a static pod defined in `/etc/kubernetes/manifests/kube-controller-manager.yaml` on every control plane node. This is a trimmed version of Samar's file after the fix.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: kube-controller-manager
  namespace: kube-system
  labels:
    component: kube-controller-manager
    tier: control-plane
spec:
  hostNetwork: true
  priorityClassName: system-node-critical
  containers:
    - name: kube-controller-manager
      image: registry.k8s.io/kube-controller-manager:v1.33.5
      command:
        - kube-controller-manager
        - --kubeconfig=/etc/kubernetes/controller-manager.conf
        - --authentication-kubeconfig=/etc/kubernetes/controller-manager.conf
        - --authorization-kubeconfig=/etc/kubernetes/controller-manager.conf
        - --bind-address=127.0.0.1
        - --leader-elect=true
        - --controllers=*,bootstrapsigner,tokencleaner
        - --use-service-account-credentials=true
        - --allocate-node-cidrs=true
        - --cluster-cidr=10.244.0.0/16
        - --service-cluster-ip-range=10.96.0.0/12
        - --cluster-signing-cert-file=/etc/kubernetes/pki/ca.crt
        - --cluster-signing-key-file=/etc/kubernetes/pki/ca.key
        - --root-ca-file=/etc/kubernetes/pki/ca.crt
        - --service-account-private-key-file=/etc/kubernetes/pki/sa.key
        - --node-monitor-grace-period=40s
      livenessProbe:
        httpGet:
          host: 127.0.0.1
          path: /healthz
          port: 10257
          scheme: HTTPS
        initialDelaySeconds: 10
        periodSeconds: 10
      volumeMounts:
        - name: k8s-certs
          mountPath: /etc/kubernetes/pki
          readOnly: true
        - name: kubeconfig
          mountPath: /etc/kubernetes/controller-manager.conf
          readOnly: true
  volumes:
    - name: k8s-certs
      hostPath:
        path: /etc/kubernetes/pki
        type: DirectoryOrCreate
    - name: kubeconfig
      hostPath:
        path: /etc/kubernetes/controller-manager.conf
        type: FileOrCreate
```

*`--controllers=*` turns on every default controller plus the two token controllers kubeadm needs. `--use-service-account-credentials` gives each controller its own identity for RBAC. Health and metrics are served on port 10257.*

| Flag | What it controls |
|---|---|
| --leader-elect | Only one of the three copies is active at a time |
| --concurrent-deployment-syncs | How many Deployments are reconciled in parallel |
| --node-monitor-grace-period | How long a silent node stays Ready before it is marked Unknown |
| --terminated-pod-gc-threshold | How many finished pods are kept before cleanup |
| --cluster-signing-cert-file | CA used to sign approved certificate requests |

Like the scheduler, the three copies elect a leader through a Lease. Check who holds it with this command.

```bash
kubectl -n kube-system get lease kube-controller-manager
```

```plaintext
NAME                      HOLDER                                      AGE
kube-controller-manager   cp2_1d7e4a90-3c5b-4f82-a6e1-9b0c7d2f5e48    1y
```

> **Note**
> 
> On EKS, AKS and GKE you cannot see or edit this pod. The provider runs it for you, but the controllers inside behave exactly the same, so rollouts and Pending pods are debugged the same way.

---

## 6. Samar's IPL Night, Replayed Properly

Here is how the same night goes once Samar knows where to look. The fix takes about 6 minutes.

1. **Spot the sign:** `rollout status` says the spec update is not observed, and a powered off node still shows Ready.
2. **Check the control plane pods:** `kubectl -n kube-system get pods -l component=kube-controller-manager` shows all three in `CrashLoopBackOff`.
3. **Read the real error:** on a control plane node, read the container log with crictl, shown below.
4. **Fix the manifest:** change the value to `40s` on one node first. The kubelet sees the file change and recreates the static pod.
5. **Watch it recover:** the Lease gets a holder, worker-07 turns NotReady, its pods are marked not ready and EndpointSlices drop their IPs.
6. **Roll out carefully:** apply the same fix to the other two nodes, one at a time.

```bash
sudo crictl logs "$(sudo crictl ps -a --name kube-controller-manager -q | head -1)" 2>&1 | grep -m1 Error
```

```plaintext
Error: invalid argument "40" for "--node-monitor-grace-period" flag: time: missing unit in duration "40"
```

Within a minute of the fix, traffic stopped going to dead IPs and failed payments fell to zero. About five minutes later the default 300 second toleration for unreachable nodes ran out, the pods on worker-07 were evicted, and the ReplicaSet controller created 14 replacements on healthy nodes. The pending hotfix rolled out on its own, because the Deployment controller simply reconciled the spec it had been ignoring.

The team then added two guard rails: an alert when the `kube-controller-manager` Lease has not been renewed for 2 minutes, and an Ansible play that changes one control plane node, waits for `/healthz` on port 10257 to return ok, and only then moves on.

> 💡 **What changed**
> 
> Nothing was wrong with etcd, the API server or the nodes. Samar learned that the API server only stores intent, and controllers are what act on it. When commands succeed but nothing happens, the controller manager is the first place to look.

---

## 7. Common Myths

**✅ Pros**

- Reality: kubectl apply only saves the desired state; controllers make it real.
- Reality: it is one process running many independent controllers.
- Reality: running pods keep serving if it stops, but nothing heals, scales or rolls out.
- Reality: controllers reconcile from current state, so they catch up after a restart.

**❌ Cons**

- Myth: kubectl apply creates the pods directly.
- Myth: the controller manager is one big controller doing one job.
- Myth: if the controller manager stops, every app goes down.
- Myth: changes made while it was down are lost forever.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Changing all control plane manifests at once | One typo stops every copy together | Change one node, check /healthz, then the next |
| Duration flags without units | The process refuses to start | Always write units like 40s or 5m |
| Trusting kubectl apply output as success | Spec is saved but never acted on | Follow up with kubectl rollout status |
| Ignoring a Ready node that is clearly down | Traffic keeps going to dead pods | Check the controller manager and node Leases |
| Deleting owner objects with orphan policy by accident | Child ReplicaSets and pods are left behind | Use the default background deletion |

---

## 9. Interview Questions on This Topic

Controller questions test whether you understand how Kubernetes really works, not just the kubectl commands.

| Question | What a strong answer includes |
|---|---|
| What does the controller manager do? | Runs built in control loops that reconcile desired and actual state through the API server |
| Name a few controllers | Deployment, ReplicaSet, Node lifecycle, EndpointSlice, Job, garbage collector |
| What happens if it stops? | Running pods continue, but no rollouts, scaling, healing or node failure handling |
| How does a Deployment become pods? | Deployment controller creates a ReplicaSet, ReplicaSet controller creates pods |
| How is high availability handled? | One copy per control plane node, a single leader chosen through a Lease |

#### A weak answer and a strong one

> The controller manager manages the controllers in Kubernetes and makes sure pods are running.

> The kube-controller-manager is one process running many control loops, like the Deployment, ReplicaSet, Node lifecycle and EndpointSlice controllers. Each watches objects through the API server and reconciles actual state toward the spec. Only one copy is active at a time through a Lease. I once saw rollout status stuck on spec update not observed while a dead node still showed Ready; a bad duration flag had crashed every controller manager, and fixing one node at a time brought everything back.

The second answer explains reconciliation, names real controllers and connects the symptoms to the cause from experience.

---

## 10. Try This Today

Break and heal a free kind cluster in about 15 minutes to see controllers at work.

- **Set up:** `kind create cluster`, then `kubectl create deployment web --image=nginx --replicas=2`.
- **Stop the controllers:** `docker exec kind-control-plane mv /etc/kubernetes/manifests/kube-controller-manager.yaml /root/`, then wait about 30 seconds.
- **See nothing happen:** `kubectl scale deployment web --replicas=5`, then `kubectl get pods` still shows 2, and `kubectl rollout status deployment/web` waits.
- **Heal it:** move the file back with `docker exec kind-control-plane mv /root/kube-controller-manager.yaml /etc/kubernetes/manifests/` and watch 5 pods appear within seconds.

---

## 11. Key Takeaways

- The kube-controller-manager runs many independent control loops in one process.
- Each controller watches through the API server and reconciles actual state toward the spec.
- A Deployment becomes pods through two controllers before the scheduler sees anything.
- If it stops, apps keep running but nothing rolls out, scales or heals; spec update not observed is the giveaway.
- Change control plane flags one node at a time and always include units on durations.
- Next up is **Cloud Controller Manager**, which runs the controllers that talk to AWS, Azure or GCP for load balancers, routes and node lifecycle.
