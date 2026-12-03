# Worker HA

*OpenShift › High Availability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-worker-ha

Esha was the platform engineer at an online grocery delivery company in Hyderabad. The whole app ran on an OpenShift 4 cluster on AWS in the Mumbai region: three control plane nodes and four worker nodes. To save a little on cross zone data transfer, the cluster had been installed with all four workers in a single zone, `ap-south-1a`. The workers usually ran at about 80% of their memory, and everyone was happy that the AWS bill looked lean.

On a Sunday evening, right in the dinner rush, the EC2 instance under one worker failed its status checks and stopped answering. Eighteen pods were on that node, including two of the three checkout pods. After five minutes the cluster tried to move those pods, but the three surviving workers had no free memory, so the new pods sat in `Pending`. Nothing replaced the dead machine either. Esha had to find it, delete it by hand and wait for a new one. Checkout was broken for 22 minutes and about 3,400 orders were lost. The cluster had a highly available control plane, yet the place where the apps actually ran had no high availability at all.

![Map of this topic. A black header node reads Worker HA and points to six parts. What worker HA means, lose a node and keep serving. Spread across zones, one MachineSet per zone. When a worker dies, NotReady, taints and eviction. Self repair with a MachineHealthCheck. Capacity headroom, room for evicted pods. Interview questions, what they really ask.](../images/openshift-worker-ha/1796029168240-51499543.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Worker HA Actually Means

> 💡 **In one line**
> 
> Worker high availability means the cluster can lose one worker node, or even a whole availability zone of workers, and the applications keep serving because their pods are spread out, there is spare capacity to restart them, and the failed machine is replaced automatically.

In OpenShift the control plane runs the API server, etcd and the controllers. Worker nodes run your application pods and usually the default router pods too. High availability for the control plane is mostly decided at install time. Worker HA is something the platform team has to design and keep checking, because it depends on four things.

- **Spread:** workers sit in more than one failure domain, which on a cloud means more than one availability zone.
- **Headroom:** the surviving workers have enough free CPU and memory to run the pods from a lost node.
- **Self repair:** a broken worker is detected and replaced without a human logging in.
- **App spread:** each app runs more than one replica, and the replicas are not all on the same node or zone.

Esha's cluster failed on all four counts at once. That is very common, because none of these problems shows up while every node is healthy.

---

## 2. What Happens When a Worker Dies

It helps to know the exact timeline, because it explains why pods do not move the instant a node dies.

![Timeline of a worker failure in two rows. First row: the worker stops and the kubelet goes silent. After about 40 seconds the node is NotReady. A taint is added and pods are evicted after 300 seconds, highlighted in yellow. Second row: the health check, a MachineHealthCheck, deletes the Machine, highlighted in yellow. The MachineSet makes a new one. The new worker joins and capacity is back, shown in black.](../images/openshift-worker-ha/1796029168993-787890736.png)

*Pods move after about five minutes, and the machine is replaced only if a MachineHealthCheck is watching it.*

1. **The kubelet stops reporting.** Every node sends heartbeats to the API server. When they stop for the node monitor grace period, about 40 seconds by default, the node condition `Ready` becomes `Unknown` and the node shows as `NotReady`.
2. **Taints are added.** The node lifecycle controller adds the `node.kubernetes.io/unreachable` taint with effect `NoExecute`.
3. **Pods are evicted after a delay.** Pods get a default toleration of 300 seconds for this taint, so they are deleted from the dead node about five minutes later. Deployments then create replacements on other workers.
4. **StatefulSet pods wait longer.** A StatefulSet will not start a second copy of the same pod while the old one might still be running, so those pods stay stuck until the node object or the Machine is removed.
5. **The machine stays dead unless something replaces it.** Without a MachineHealthCheck, the broken Machine and Node objects just sit there.

> **Note**
> 
> Five minutes of reduced capacity is expected. Five minutes of complete outage only happens when every replica of an app was on the failed node or the survivors have no room. That is a design problem, not a Kubernetes problem.

---

## 3. Spreading Workers Across Zones

On installer provisioned clusters on AWS, Azure and GCP, worker machines are managed by the Machine API in the `openshift-machine-api` namespace. The installer normally creates one **MachineSet** per availability zone. A MachineSet is like a ReplicaSet for virtual machines: it keeps a set number of Machines, and each Machine becomes one Node.

![Worker layout for high availability. At the top, a black node reads load balancer, with routers in every zone. Below it, a dashed box holds three zones side by side: zone 1a, zone 1b and zone 1c of ap-south-1, each with 2 workers from its own MachineSet. At the bottom, a yellow node reads repair and grow, with the health check and the autoscaler.](../images/openshift-worker-ha/1796029169662-182908286.png)

*Three zones, one MachineSet each, with repair and scaling on top.*

These commands show how workers are really spread. The outputs are from a six worker cluster on AWS in `ap-south-1`; your names and versions will differ.

```bash
oc get machinesets -n openshift-machine-api
oc get nodes -l node-role.kubernetes.io/worker -L topology.kubernetes.io/zone
```

*List the MachineSets, then the worker nodes with their zone label as an extra column.*

```plaintext
NAME                             DESIRED   CURRENT   READY   AVAILABLE   AGE
prod-x7k2p-worker-ap-south-1a    2         2         2       2           214d
prod-x7k2p-worker-ap-south-1b    2         2         2       2           3d
prod-x7k2p-worker-ap-south-1c    2         2         2       2           3d

NAME                                         STATUS   ROLES    AGE    VERSION    ZONE
ip-10-0-14-87.ap-south-1.compute.internal    Ready    worker   214d   v1.33.5    ap-south-1a
ip-10-0-22-140.ap-south-1.compute.internal   Ready    worker   41d    v1.33.5    ap-south-1a
ip-10-0-71-12.ap-south-1.compute.internal    Ready    worker   3d     v1.33.5    ap-south-1b
ip-10-0-79-203.ap-south-1.compute.internal   Ready    worker   3d     v1.33.5    ap-south-1b
ip-10-0-130-55.ap-south-1.compute.internal   Ready    worker   3d     v1.33.5    ap-south-1c
ip-10-0-141-9.ap-south-1.compute.internal    Ready    worker   3d     v1.33.5    ap-south-1c
```

If a zone has no MachineSet, the usual fix is to export an existing one, change its name, zone and subnet, and apply it. Then scale it like any other resource:

```bash
oc scale machineset prod-x7k2p-worker-ap-south-1b --replicas=2 -n openshift-machine-api
oc get machines -n openshift-machine-api -w
```

*Ask for two Machines in zone 1b, then watch them move from Provisioning to Provisioned to Running.*

Spreading workers is only half of the job. Your Deployments must also spread their pods. A `topologySpreadConstraints` rule on the zone label stops the scheduler from putting all replicas in one place.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout-api
  namespace: grocery
spec:
  replicas: 3
  selector:
    matchLabels:
      app: checkout-api
  template:
    metadata:
      labels:
        app: checkout-api
    spec:
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: topology.kubernetes.io/zone
          whenUnsatisfiable: DoNotSchedule
          labelSelector:
            matchLabels:
              app: checkout-api
      containers:
        - name: checkout-api
          image: quay.io/grocery/checkout-api:2.8.1
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
```

*`maxSkew: 1` on the zone key means the zones can differ by at most one checkout pod, so three replicas land one per zone.*

---

## 4. Self Repair With a MachineHealthCheck

A **MachineHealthCheck** watches Machines that a MachineSet owns. When the matching Node stays unhealthy past a timeout, it deletes the Machine, and the MachineSet creates a fresh one. That is exactly the step Esha did by hand at 9 PM on a Sunday.

```yaml
apiVersion: machine.openshift.io/v1beta1
kind: MachineHealthCheck
metadata:
  name: worker-mhc
  namespace: openshift-machine-api
spec:
  selector:
    matchLabels:
      machine.openshift.io/cluster-api-machine-role: worker
      machine.openshift.io/cluster-api-machine-type: worker
  unhealthyConditions:
    - type: Ready
      status: "False"
      timeout: 300s
    - type: Ready
      status: "Unknown"
      timeout: 300s
  maxUnhealthy: 40%
  nodeStartupTimeout: 10m
```

*A health check for all worker Machines.*

- **selector:** picks Machines by label. Here it matches every worker Machine.
- **unhealthyConditions:** a Node whose `Ready` condition is False or Unknown for 300 seconds counts as unhealthy.
- **maxUnhealthy:** a safety brake. If more than 40% of matched Machines are unhealthy at once, remediation stops. A network split should not make the cluster delete half its workers.
- **nodeStartupTimeout:** how long a new Machine gets to join as a Node before it is treated as failed too.

```bash
oc apply -f worker-mhc.yaml
oc get machinehealthcheck -n openshift-machine-api
```

```plaintext
NAME                              MAXUNHEALTHY   EXPECTEDMACHINES   CURRENTHEALTHY
machine-api-termination-handler   100%           0                  0
worker-mhc                        40%            6                  6
```

The first row is one OpenShift creates on some cloud clusters for spot instance termination. The second is yours, and `6 of 6` healthy is what you want to see.

> **Note**
> 
> MachineHealthChecks only work where the Machine API manages the nodes, such as installer provisioned clusters on clouds and on bare metal. On user provisioned clusters with no MachineSets, a dead worker still needs a human or your own automation.

---

## 5. Capacity Headroom: Room for Evicted Pods

Spreading and repair are useless if the survivors are full. The simple rule is **N+1**: plan so the cluster still fits all pod requests with one node gone. With zones the rule becomes **zone N+1**: with three equal zones, keep requested resources under about two thirds of total so one whole zone can fail.

```bash
oc adm top nodes -l node-role.kubernetes.io/worker
oc describe node ip-10-0-71-12.ap-south-1.compute.internal | grep -A 8 'Allocated resources'
```

*`oc adm top` shows live usage. `Allocated resources` shows requests, which is what the scheduler actually uses.*

```plaintext
NAME                                         CPU(cores)   CPU%   MEMORY(bytes)   MEMORY%
ip-10-0-14-87.ap-south-1.compute.internal    1210m        34%    7012Mi          48%
ip-10-0-22-140.ap-south-1.compute.internal   1388m        39%    7790Mi          53%
ip-10-0-71-12.ap-south-1.compute.internal    1045m        29%    6604Mi          45%

Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests      Limits
  --------           --------      ------
  cpu                2130m (60%)   6 (171%)
  memory             8550Mi (58%)  14Gi (97%)
  ephemeral-storage  0 (0%)        0 (0%)
```

Requests at 58 to 60% on every worker is comfortable for a three zone design. Esha's old cluster sat above 80%, so there was simply nowhere for evicted pods to go.

The cluster autoscaler can add room automatically. You create one `ClusterAutoscaler` named `default`, then a `MachineAutoscaler` per MachineSet. When pods stay Pending for lack of resources, the autoscaler raises that MachineSet's replicas within the limits you set.

```yaml
apiVersion: autoscaling.openshift.io/v1beta1
kind: MachineAutoscaler
metadata:
  name: worker-ap-south-1a
  namespace: openshift-machine-api
spec:
  minReplicas: 2
  maxReplicas: 4
  scaleTargetRef:
    apiVersion: machine.openshift.io/v1beta1
    kind: MachineSet
    name: prod-x7k2p-worker-ap-south-1a
```

*Zone 1a can grow from 2 to 4 workers. Repeat for 1b and 1c.*

> 💡 **Autoscaling is not headroom**
> 
> A new cloud VM takes several minutes to boot and join as a Node. The autoscaler protects you from the next hour of growth, not from the first five minutes after a failure. Keep real spare capacity on the running workers and let the autoscaler handle the rest.

---

## 6. Failure Scopes at a Glance

| What fails | What protects you | What you check |
|---|---|---|
| One pod | More than one replica, readiness probes | oc get deploy shows READY 3/3 |
| One worker node | Replicas on different nodes, N+1 headroom, MachineHealthCheck | oc get machinehealthcheck, oc adm top nodes |
| One availability zone | MachineSets in three zones, zone spread rules, zone N+1 headroom | oc get nodes -L topology.kubernetes.io/zone |
| Router pods | Default IngressController runs 2 replicas on different nodes | oc get pods -n openshift-ingress -o wide |
| The whole region | A second cluster and DNS failover, outside worker HA | Your disaster recovery plan |

---

## 7. Common Myths

**✅ Pros**

- Reality: a three node control plane keeps the API alive, but apps live on workers and need their own design.
- Reality: without a MachineHealthCheck, a dead worker stays dead until someone acts.
- Reality: the autoscaler needs minutes to add a node, so running headroom is still required.
- Reality: workers in three zones help only if each app's replicas are spread across them too.

**❌ Cons**

- Myth: OpenShift is highly available out of the box, so workers are covered.
- Myth: Kubernetes replaces failed machines by itself.
- Myth: with the cluster autoscaler on, you can run workers at 90%.
- Myth: once workers are spread across zones, every app is zone safe.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| All workers in one zone to save cost | One zone issue takes every app down | Keep a MachineSet in each of three zones |
| Running workers above 80% requests | Evicted pods stay Pending after a failure | Plan for N+1 or zone N+1 headroom |
| No MachineHealthCheck | Dead Machines need a human at night | Add one for workers with a sensible maxUnhealthy |
| maxUnhealthy set to 100% | A network split can delete many healthy workers | Use about 40% so mass failures pause remediation |
| Single replica apps | Any node drain or failure is an outage | Run at least 2 replicas spread across nodes |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What happens when a worker node dies? | NotReady after about 40s, NoExecute taint, eviction after 300s, StatefulSet pods stuck |
| How does OpenShift replace a failed worker? | MachineHealthCheck deletes the Machine, the MachineSet creates a new one |
| Why does maxUnhealthy exist? | Stops mass remediation during network splits or wider outages |
| How do you make workers zone resilient? | One MachineSet per zone, zone spread rules, zone N+1 headroom |
| Is the cluster autoscaler enough for HA? | No, nodes take minutes to boot, so keep spare capacity |

#### A weak answer and a strong one

> OpenShift has three masters so it is highly available, and if a node goes down Kubernetes moves the pods automatically.

> Control plane HA and worker HA are separate. For workers I keep one MachineSet per zone, spread app replicas with topology spread constraints and keep requests under about two thirds so a whole zone can fail. A MachineHealthCheck with maxUnhealthy at 40% replaces dead Machines. When we lost a worker last month, pods moved in about five minutes and a new node joined on its own.

The strong answer separates the two kinds of HA, names the exact objects and ends with a real failure the candidate handled.

---

## 10. Esha's Cluster, Rebuilt Properly

1. Created MachineSets for `ap-south-1b` and `ap-south-1c` and moved to two workers per zone.
2. Added zone topology spread rules to checkout, cart and payments, all at three replicas.
3. Applied `worker-mhc` with a five minute timeout and `maxUnhealthy: 40%`.
4. Brought requests down to about 60% per worker by fixing oversized requests and adding headroom.
5. Set up MachineAutoscalers from 2 to 4 per zone for festival sales.
6. Tested it: stopped one worker EC2 instance on a weekday afternoon and watched.

In the test, checkout never dropped below two healthy pods. The evicted pods were Running elsewhere within six minutes, and the MachineHealthCheck had a new worker Ready about four minutes after that. The cross zone transfer cost Esha had worried about came to a few thousand rupees a month, far less than one bad Sunday.

---

## 11. Try This Today

You can practise most of this for free with OpenShift Local (formerly CodeReady Containers), or with a Developer Sandbox for the app side.

- **Read the objects:** on any OpenShift cluster you can access, run `oc get machinesets,machines,machinehealthchecks -n openshift-machine-api` and note which zones exist.
- **Check spread:** run `oc get pods -o wide` for an app with several replicas and see whether they share a node.
- **Write the YAML:** save the MachineHealthCheck and Deployment above to files and check them with `oc apply --dry-run=client -f file.yaml`.
- **Do the maths:** add up worker requests from `oc describe nodes` and work out whether the cluster survives losing its biggest node.

---

## 12. Key Takeaways

- Worker HA is separate from control plane HA and must be designed by the platform team.
- A dead worker goes NotReady in about 40 seconds and its pods are evicted after about 300 seconds.
- One MachineSet per zone plus zone spread rules on apps survives a zone failure.
- A MachineHealthCheck replaces dead Machines automatically; maxUnhealthy prevents mass deletions.
- Keep N+1 or zone N+1 headroom, because the autoscaler takes minutes to add nodes.
- Next up is **etcd HA**, which explains how the three etcd members keep quorum and what happens when one or two of them fail.
