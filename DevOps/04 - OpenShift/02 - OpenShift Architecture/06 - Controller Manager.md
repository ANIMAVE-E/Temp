# Controller Manager

*OpenShift › OpenShift Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-controller-manager

Advik was a platform engineer at an online grocery company in Pune. The checkout service ran on an OpenShift 4.18 cluster on AWS in the Mumbai region: three control plane nodes, nine workers and eight `checkout` pods. On the Sunday of a big sale, at 7:42 PM, one worker node lost its network after a kernel bug. Three of the eight checkout pods were on it.

Advik expected OpenShift to move those pods within seconds. Instead they sat on the dead node, marked not ready, for more than five minutes. The five surviving pods took all the traffic, latency jumped from 180 ms to 4 seconds, and about 1,100 carts timed out. Finance later put the lost orders at roughly ₹3.4 lakh. In the incident call, someone blamed the scheduler and someone else blamed AWS. Neither was right. The five minute wait was a deliberate default in the controller manager, and nobody on the team had ever looked at it.

![Map of this topic. A black header node reads Controller Manager and points to six parts. The control loop, watch, compare, act. Two managers, Kubernetes and OpenShift. On a real cluster, pods, leases and events. Node lifecycle, taints and eviction. Operator and revisions, static pods and log level. Interview questions, what they really ask.](../images/openshift-controller-manager/1796032822188-622626493.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Controller Manager Actually Is

> 💡 **In one line**
> 
> The controller manager is a control plane process that runs dozens of small control loops, each one watching a kind of object through the API server and changing the cluster until what actually exists matches what you asked for.

When you write `replicas: 8` in a Deployment, nothing in that YAML starts a container. The API server only stores your wish in etcd. Something has to notice the wish and act on it. That something is a **controller**, and the **kube-controller-manager** is one binary that bundles most of the built in controllers into a single process.

Each controller has one narrow job. The Deployment controller manages ReplicaSets, the ReplicaSet controller keeps the right number of pods, the node lifecycle controller watches node health and the garbage collector removes objects whose owner is gone. Together they are why the cluster heals itself.

> The API server remembers what you want. The controllers make it true.

---

## 2. The Control Loop: Watch, Compare, Act

Every controller follows the same pattern. It watches objects through the API server, compares the desired state in `spec` with the actual state, and takes the smallest action that closes the gap. Then it waits for the next change and does it again. Controllers never talk to each other directly. They only read and write objects through the API server.

![Flow of a scale up in two rows. First row: oc scale, 5 to 8 replicas. The API server stores the wish. The Deployment controller, in yellow, updates the ReplicaSet. Second row: the ReplicaSet controller, in yellow, creates 3 pods. The scheduler and kubelet place and start them. Final black node: desired met, 8 pods running.](../images/openshift-controller-manager/1796032822944-425432049.png)

*Two controllers in the controller manager turn one scale command into three new pod objects.*

Notice that the ReplicaSet controller only creates pod *objects*. It does not pick nodes and does not start containers. The scheduler binds each pod to a node, and the kubelet on that node starts it. This split is why a controller manager problem looks different from a scheduler problem: if the controller manager is down, new pod objects never appear at all.

Delete one pod of a Deployment and a replacement appears within a second or two.

```bash
oc delete pod -n shop checkout-7c9f8d6b5-k2xvq
oc get pods -n shop -l app=checkout
```

*The ReplicaSet controller sees 7 pods where 8 are wanted and creates one more.*

```plaintext
pod "checkout-7c9f8d6b5-k2xvq" deleted
NAME                       READY   STATUS              RESTARTS   AGE
checkout-7c9f8d6b5-4hmzp   1/1     Running             0          3d
checkout-7c9f8d6b5-8wq2c   0/1     ContainerCreating   0          2s
checkout-7c9f8d6b5-9tlxd   1/1     Running             0          3d
checkout-7c9f8d6b5-bv7nr   1/1     Running             0          3d
checkout-7c9f8d6b5-d5xkp   1/1     Running             0          3d
checkout-7c9f8d6b5-jr6qs   1/1     Running             0          3d
checkout-7c9f8d6b5-p8ft4   1/1     Running             0          3d
checkout-7c9f8d6b5-zx2lm   1/1     Running             0          3d
```

---

## 3. Two Controller Managers in OpenShift

Plain Kubernetes has one controller manager. OpenShift adds extra controllers for objects that only exist in OpenShift. Knowing which process owns which job tells you where to look.

| Process | Namespace | Example controllers | Runs as |
|---|---|---|---|
| kube-controller-manager | openshift-kube-controller-manager | Deployment, ReplicaSet, StatefulSet, Job, CronJob, node lifecycle, HPA, namespace, garbage collector, EndpointSlice | Static pod on each control plane node |
| cluster-policy-controller | Same pod, its own container | Namespace UID and SELinux ranges for SCC, ClusterResourceQuota | Container beside kube-controller-manager |
| openshift-controller-manager | openshift-controller-manager | BuildConfig builds, DeploymentConfig, image stream imports, service account pull secrets | Deployment with one pod per control plane node |
| route-controller-manager | openshift-route-controller-manager | Creates Routes from Ingress objects | Deployment on control plane nodes |

Each of these is owned by a cluster operator. The **Kubernetes Controller Manager Operator** manages the first two, and the **OpenShift Controller Manager Operator** manages the last two. You change their behaviour through operator resources, never by editing pods.

---

## 4. Looking at It on a Real Cluster

These commands need cluster admin rights. On an OpenShift 4.18 cluster on AWS the output looks like this; your node names, versions and ages will differ.

#### Is it healthy?

```bash
oc get clusteroperator kube-controller-manager openshift-controller-manager
```

```plaintext
NAME                           VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
kube-controller-manager        4.18.12   True        False         False      41d
openshift-controller-manager   4.18.12   True        False         False      41d
```

#### Where are the pods?

```bash
oc get pods -n openshift-kube-controller-manager | grep -E '^NAME|^kube-controller-manager'
```

```plaintext
NAME                                                                READY   STATUS    RESTARTS   AGE
kube-controller-manager-ip-10-0-23-41.ap-south-1.compute.internal  4/4     Running   0          12d
kube-controller-manager-ip-10-0-54-17.ap-south-1.compute.internal  4/4     Running   1          12d
kube-controller-manager-ip-10-0-78-90.ap-south-1.compute.internal  4/4     Running   0          12d
```

Each pod shows `4/4` because four containers run in it: the main `kube-controller-manager`, the `cluster-policy-controller`, a cert syncer and a recovery controller. You can list them yourself.

```bash
oc get pod -n openshift-kube-controller-manager kube-controller-manager-ip-10-0-23-41.ap-south-1.compute.internal -o jsonpath='{.spec.containers[*].name}{"\n"}'
```

```plaintext
kube-controller-manager cluster-policy-controller kube-controller-manager-cert-syncer kube-controller-manager-recovery-controller
```

#### Which copy is in charge?

Three copies run for high availability, but two controllers fighting over the same ReplicaSet would be chaos. So only one copy is active. It holds a **Lease** object and renews it every few seconds. If its node dies, another copy takes the lease.

```bash
oc get lease kube-controller-manager -n kube-system -o jsonpath='{.spec.holderIdentity}{"\n"}'
```

```plaintext
ip-10-0-54-17.ap-south-1.compute.internal_3f8e2c61-9a4d-4b7e-8c1f-52d0a7b9e413
```

The part before the underscore is the leader's node. Read logs from that pod, because the other two copies are mostly idle.

```bash
oc logs -n openshift-kube-controller-manager kube-controller-manager-ip-10-0-54-17.ap-south-1.compute.internal -c kube-controller-manager --since=30m | grep -i error | tail -5
```

*Always pass `-c kube-controller-manager`, otherwise oc asks which of the four containers you mean.*

---

## 5. When a Node Dies: Node Lifecycle and Eviction

This is the part of the controller manager that hurt Advik. The kubelet on every node renews a heartbeat Lease in the `kube-node-lease` namespace. The **node lifecycle controller** watches those heartbeats. If they stop for longer than the node monitor grace period, which is under a minute by default, it marks the node `NotReady` or `Unknown`, marks every pod on it as not ready so Services stop sending traffic, and adds a `NoExecute` taint.

![Node failure flow in two rows. First row: the node goes silent, no heartbeat. The grace period ends and the node is NotReady. A NoExecute taint is added to the node, in yellow. Second row: pods wait, a 300s toleration, in yellow. Eviction, pods deleted. Final black node: the ReplicaSet refills, pods elsewhere.](../images/openshift-controller-manager/1796032823898-375712463.png)

*Pods are not deleted the moment a node fails. They wait out their toleration first.*

Here is the catch. Unless you say otherwise, every pod gets two tolerations added automatically at creation time, each for 300 seconds. You can see them on any pod.

```bash
oc describe pod -n shop checkout-7c9f8d6b5-4hmzp | grep -A2 Tolerations
```

```plaintext
Tolerations:                 node.kubernetes.io/memory-pressure:NoSchedule op=Exists
                             node.kubernetes.io/not-ready:NoExecute op=Exists for 300s
                             node.kubernetes.io/unreachable:NoExecute op=Exists for 300s
```

So the pods on a dead node stay bound to it for five minutes after the taint lands. Only then does the eviction logic delete them, and only then does the ReplicaSet controller create replacements. The events tell the whole story.

```bash
oc get events -n shop --sort-by=.lastTimestamp | grep -E 'NodeNotReady|TaintManagerEviction'
```

```plaintext
5m50s       Warning   NodeNotReady           pod/checkout-7c9f8d6b5-k2xvq   Node is not ready
52s         Normal    TaintManagerEviction   pod/checkout-7c9f8d6b5-k2xvq   Marking for deletion Pod shop/checkout-7c9f8d6b5-k2xvq
```

The gap between those two events is almost exactly 300 seconds. That default is sensible for most workloads, because a short network blip should not trigger a storm of restarts. For a latency critical service with few replicas, it is too long.

> **Note**
> 
> A pod that is not ready is removed from Service endpoints quickly, so traffic stops going to the dead node early. The five minute gap is about lost capacity, not about requests hitting a dead pod.

---

## 6. The Operator, Revisions and Log Level

The kube-controller-manager pods are static pods. Their manifest sits at `/etc/kubernetes/manifests/kube-controller-manager-pod.yaml` on each control plane node, and the files it uses live under `/etc/kubernetes/static-pod-resources/`. You never edit these. The operator writes a new numbered **revision** whenever configuration or certificates change, then rolls it out node by node with short lived `installer` pods.

```bash
oc get kubecontrollermanager cluster -o jsonpath='{range .status.nodeStatuses[*]}{.nodeName}{" rev "}{.currentRevision}{"\n"}{end}'
```

```plaintext
ip-10-0-23-41.ap-south-1.compute.internal rev 14
ip-10-0-54-17.ap-south-1.compute.internal rev 14
ip-10-0-78-90.ap-south-1.compute.internal rev 14
```

All nodes on the same revision means the rollout finished. If one node is stuck on an older revision, the `kube-controller-manager` cluster operator usually shows `Progressing` or `Degraded` with a message that points at the failing installer pod.

The one setting you will change most often is the log level, when you need more detail during an investigation. The supported values are `Normal`, `Debug`, `Trace` and `TraceAll`.

```bash
oc patch kubecontrollermanager cluster --type=merge -p '{"spec":{"logLevel":"Debug"}}'
oc get clusteroperator kube-controller-manager -w
```

*This creates a new revision and restarts the pods one node at a time. Set it back to Normal when you finish.*

---

## 7. Advik's Sale Day, Replayed Properly

After the sale, Advik read the events, found the 300 second gap and fixed the checkout service without touching the control plane at all.

1. **Confirm the cause:** the `NodeNotReady` and `TaintManagerEviction` events showed a five minute wait, and the leader's logs showed no errors.
2. **Shorten the wait for this service only:** set the not-ready and unreachable tolerations to 30 seconds in the Deployment.
3. **Spread the pods:** add a topology spread constraint so no single node or zone holds too many checkout pods.
4. **Protect planned work:** add a PodDisruptionBudget so node drains during upgrades never take more than one pod at a time.
5. **Raise headroom for sales:** run 10 replicas on sale days instead of 8.
6. **Test it:** stop the kubelet on a test worker in staging and time how long replacements take.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
  namespace: shop
spec:
  replicas: 10
  selector:
    matchLabels:
      app: checkout
  template:
    metadata:
      labels:
        app: checkout
    spec:
      tolerations:
        - key: node.kubernetes.io/not-ready
          operator: Exists
          effect: NoExecute
          tolerationSeconds: 30
        - key: node.kubernetes.io/unreachable
          operator: Exists
          effect: NoExecute
          tolerationSeconds: 30
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: topology.kubernetes.io/zone
          whenUnsatisfiable: ScheduleAnyway
          labelSelector:
            matchLabels:
              app: checkout
      containers:
        - name: checkout
          image: image-registry.openshift-image-registry.svc:5000/shop/checkout:2.14.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz/ready
              port: 8080
            periodSeconds: 5
          resources:
            requests:
              cpu: 500m
              memory: 512Mi
---
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: checkout
  namespace: shop
spec:
  maxUnavailable: 1
  selector:
    matchLabels:
      app: checkout
```

*Because you set these tolerations yourself, OpenShift does not add the 300 second defaults for these two keys.*

In the staging test, the replacements were running about 1 minute 20 seconds after the kubelet stopped: the grace period, then 30 seconds of toleration, then pod start time. On the next sale, a worker failed again at 9:05 PM. This time the checkout dashboard showed a short latency bump and zero timed out carts.

> 💡 **What changed**
> 
> The controller manager behaved exactly the same both nights. What changed was that Advik understood its rules, the heartbeat grace period, the NoExecute taint and the toleration timer, and tuned the one service that needed faster recovery instead of trying to change the whole cluster.

---

## 8. Common Myths

**✅ Pros**

- Reality: the controller manager creates and deletes objects, while the scheduler only picks nodes for pods.
- Reality: pods on a failed node wait for their NoExecute toleration, 300 seconds by default, before eviction.
- Reality: three copies run, but leader election lets only one act at any moment.
- Reality: on OpenShift the operator owns the configuration and reverts manual changes to static pod files.

**❌ Cons**

- Myth: the scheduler is what recreates pods when a node dies.
- Myth: OpenShift moves pods off a dead node within seconds.
- Myth: three controller manager pods means three times the reconciling work.
- Myth: you can tune it by editing the manifest in /etc/kubernetes/manifests.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reading logs from a non leader pod | The logs are quiet and you think nothing is wrong | Check the Lease holder, then read that pod's logs |
| Editing the static pod manifest on a control plane node | The operator overwrites it and support may be affected | Use the KubeControllerManager resource and supported fields |
| Setting tolerationSeconds to 0 on everything | A two second network blip evicts and restarts pods | Lower it only for services that need fast failover, for example 30 to 60 seconds |
| Forgetting -c on oc logs | oc errors out or shows the wrong container | Pass -c kube-controller-manager or -c cluster-policy-controller |
| Leaving logLevel on Debug or Trace | Large log volume and noisy log storage | Return it to Normal once the investigation ends |

---

## 10. Interview Questions on This Topic

Controller manager questions test whether you understand how Kubernetes heals itself, not whether you memorised flags.

| Question | What a strong answer includes |
|---|---|
| What does the controller manager do? | Runs control loops that watch, compare desired and actual state, and act through the API server |
| Name some controllers inside it | Deployment, ReplicaSet, node lifecycle, Job, namespace, garbage collector, HPA, EndpointSlice |
| What extra controllers does OpenShift add? | openshift-controller-manager for builds, DeploymentConfig and image streams; cluster-policy-controller for SCC ranges |
| How does it stay highly available? | Copies on each control plane node, one leader through a Lease, failover when renewals stop |
| Why do pods take minutes to move off a dead node? | Node lifecycle taints the node, pods tolerate NoExecute for 300 seconds by default, then eviction |

#### A weak answer and a strong one

> The controller manager manages the controllers in the cluster and makes sure everything is running.

> It is a control plane process that bundles the built in control loops, like the Deployment, ReplicaSet and node lifecycle controllers. Each one watches objects through the API server and acts until actual state matches spec. On OpenShift it runs as a static pod managed by an operator, with one leader holding a Lease in kube-system. When a node dies, the node lifecycle controller adds a NoExecute taint and pods are evicted after their 300 second toleration, which is why I set 30 seconds on our checkout service after a sale day outage.

The strong answer explains the loop, names real controllers, covers high availability and ends with a real decision the candidate can defend.

---

## 11. Try This Today

You can do this for free with Red Hat OpenShift Local, which runs a single node cluster on your laptop with a free Red Hat account. It needs about 9 GB of RAM for the VM. Any kind or minikube cluster works for steps 2 and 3.

- **Start and log in:** run `crc start`, then log in as kubeadmin with the command `crc console --credentials` prints.
- **Watch the loop:** create a Deployment with 3 replicas, delete one pod and see the replacement appear within seconds.
- **See the defaults:** run `oc get pod NAME -o yaml` and find the two 300 second NoExecute tolerations.
- **Find the leader:** run the Lease command from section 4 and read the holder identity.
- **Read revisions:** check `oc get kubecontrollermanager cluster -o yaml` and note `latestAvailableRevision`.

---

## 12. Key Takeaways

- The controller manager runs control loops that turn the desired state stored by the API server into reality.
- OpenShift runs kube-controller-manager as operator managed static pods, plus openshift-controller-manager and route-controller-manager for OpenShift objects.
- Only the copy holding the Lease acts, so read logs from the leader.
- Pods on a failed node are evicted only after their NoExecute toleration, 300 seconds by default, which you can shorten per workload.
- Change configuration through the KubeControllerManager resource, never by editing static pod files.
- Next up is **Kubelet**, which covers the agent on every node that sends those heartbeats and actually starts the pods the controllers create.
