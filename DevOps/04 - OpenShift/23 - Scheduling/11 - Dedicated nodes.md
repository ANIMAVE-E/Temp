# Dedicated nodes

*OpenShift › Scheduling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-dedicated-nodes

Yuvan was a DevOps engineer at a payments company in Hyderabad that processed UPI and card transactions for about 4,000 online merchants. Everything ran on one OpenShift 4.17 cluster on AWS with 12 shared worker nodes. The payment gateway pods sat next to whatever else the scheduler chose: reporting APIs, a fraud model and, every night at 1 AM, a reconciliation batch job from the data team that used every CPU it could get.

Most nights nobody noticed. Then the batch job grew from 40 GB of input to 160 GB. At 1:15 AM the p99 latency of the payment gateway jumped from 80 ms to 900 ms, upstream banks started timing out, and about 2,300 transactions failed in 35 minutes. Two weeks later a PCI DSS assessor asked a sharper question: why do pods that handle card data share nodes with every other team's code? Yuvan needed nodes that belonged to the payments team and nobody else.

![Map of this topic. A black header node, Dedicated nodes, points to a dashed box with six parts in two rows. Top row: label plus taint, the two way lock, in yellow. Marking the nodes with oc label and oc adm taint. MachineSet pools, where new nodes come ready. Bottom row: infra nodes for the router, registry and monitoring, in yellow. Yuvan's payments pool, replayed properly. Interview questions, what they really ask, in grey.](../images/openshift-dedicated-nodes/1796032362820-452884137.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Dedicated Nodes Are

> 💡 **In one line**
> 
> Dedicated nodes are a group of nodes reserved for one workload or team, built by labelling and tainting them so that only pods that both select the label and tolerate the taint can run there, and nothing else can.

A dedicated node is not a special type of machine. It is a normal OpenShift worker with two extra marks: a **label** that lets the chosen pods find it, and a **taint** that keeps every other pod away. The previous topic showed how scheduling constraints combine. Dedicated nodes are the most common real use of that combination.

Teams dedicate nodes for a few clear reasons: noisy neighbours that steal CPU or disk bandwidth, compliance rules such as PCI DSS that want card data workloads isolated, special hardware like GPUs or large memory, licensing that is charged per node, and OpenShift's own infrastructure components.

---

## 2. Label Plus Taint: The Two Way Lock

Beginners usually do only half of the job. Each half solves a different problem, and you need both.

![Diagram of the two way lock as two columns. Left column: a yellow payments pod with a selector plus a toleration. Its selector matches, so only dedicated nodes qualify. It lands on a black dedicated node, where the taint is tolerated and the pod runs. Right column: a white batch job pod with no selector and no toleration. The taint check fails, shown in grey, so the dedicated nodes are removed. It lands on a white shared worker, where the batch pod runs.](../images/openshift-dedicated-nodes/1796032363541-433429834.png)

*The label pulls the right pods in. The taint pushes every other pod out.*

| Setup | Your pods | Other teams' pods | Result |
|---|---|---|---|
| Label only | Land on the dedicated nodes | Can also land there | Not dedicated, neighbours still noisy |
| Taint only | May land on shared nodes too | Kept off the tainted nodes | Your pods are not guaranteed the pool |
| Label and taint | Only on the dedicated nodes | Kept off the dedicated nodes | Truly dedicated in both directions |
| Label, taint and project selector | Forced there by admission | Kept off by the taint | Developers cannot forget the selector |

> A toleration is permission, not direction. It lets a pod onto a tainted node but never sends it there.

---

## 3. Marking the Nodes

Yuvan picked three workers, one in each availability zone of ap-south-1, and marked them. A custom `node-role.kubernetes.io/payments` label is optional, but it makes the role show up in `oc get nodes`, which helps everyone on call.

```bash
for n in ip-10-0-51-12 ip-10-0-67-40 ip-10-0-88-19; do
  node="${n}.ap-south-1.compute.internal"
  oc label node "$node" dedicated=payments node-role.kubernetes.io/payments=
  oc adm taint nodes "$node" dedicated=payments:NoSchedule
done
```

*Label and taint three nodes. The key and value of the taint match the label so the pair is easy to read.*

```bash
oc get nodes -l dedicated=payments
oc describe node ip-10-0-51-12.ap-south-1.compute.internal | grep -A1 Taints
```

On an OpenShift 4.17 cluster the output looks like this; your node names will differ.

```plaintext
NAME                                        STATUS   ROLES             AGE    VERSION
ip-10-0-51-12.ap-south-1.compute.internal   Ready    payments,worker   188d   v1.30.7
ip-10-0-67-40.ap-south-1.compute.internal   Ready    payments,worker   188d   v1.30.7
ip-10-0-88-19.ap-south-1.compute.internal   Ready    payments,worker   188d   v1.30.7
Taints:             dedicated=payments:NoSchedule
Unschedulable:      false
```

A `NoSchedule` taint only affects new placements. The batch and reporting pods already running on those nodes stay there. To clear them out, drain each node once. Most OpenShift system DaemonSets, such as DNS, networking and the machine config daemon, tolerate every taint, so they keep running on dedicated nodes as they should.

```bash
oc adm drain ip-10-0-51-12.ap-south-1.compute.internal --ignore-daemonsets --delete-emptydir-data --timeout=10m
oc adm uncordon ip-10-0-51-12.ap-south-1.compute.internal
```

*Drain evicts the old pods, respecting PodDisruptionBudgets. Uncordon lets new pods in again; only tolerating pods will come.*

---

## 4. Pointing the Workload at the Pool

The payments Deployment now needs both halves of the lock: a selector to go there and a toleration to be allowed in.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payment-gateway
  namespace: payments
spec:
  replicas: 6
  selector:
    matchLabels:
      app: payment-gateway
  template:
    metadata:
      labels:
        app: payment-gateway
    spec:
      nodeSelector:
        dedicated: payments
      tolerations:
        - key: dedicated
          operator: Equal
          value: payments
          effect: NoSchedule
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: topology.kubernetes.io/zone
          whenUnsatisfiable: DoNotSchedule
          labelSelector:
            matchLabels:
              app: payment-gateway
      containers:
        - name: gateway
          image: quay.io/acme-payments/payment-gateway:3.8.2
          resources:
            requests:
              cpu: "1"
              memory: 1Gi
            limits:
              memory: 1Gi
```

*Selector, toleration and a zone spread so the six replicas sit two per zone.*

To stop a developer from forgetting the selector, Yuvan also pinned the whole project. The project node selector is merged into every pod in `payments`. Tolerations are not added this way, so the Deployment still carries its own.

```bash
oc annotate namespace payments openshift.io/node-selector='dedicated=payments' --overwrite
```

> **Note**
> 
> Use `operator: Equal` with a value for dedicated pools. A toleration with `operator: Exists` and no key tolerates every taint in the cluster, which quietly lets a pod onto any dedicated node, including other teams' pools.

---

## 5. MachineSet Pools: New Nodes Come Ready

Labelling nodes by hand works until the cluster autoscaler adds a node or a node is replaced. A fresh node has no label and no taint, so payments pods cannot use it and batch pods happily fill it. On installer provisioned clusters on AWS, Azure, GCP and similar platforms, the fix is a dedicated **MachineSet** whose template already carries the label and taint.

```yaml
apiVersion: machine.openshift.io/v1beta1
kind: MachineSet
metadata:
  name: prod-x7k2p-payments-ap-south-1a
  namespace: openshift-machine-api
  labels:
    machine.openshift.io/cluster-api-cluster: prod-x7k2p
spec:
  replicas: 1
  selector:
    matchLabels:
      machine.openshift.io/cluster-api-cluster: prod-x7k2p
      machine.openshift.io/cluster-api-machineset: prod-x7k2p-payments-ap-south-1a
  template:
    metadata:
      labels:
        machine.openshift.io/cluster-api-cluster: prod-x7k2p
        machine.openshift.io/cluster-api-machine-role: worker
        machine.openshift.io/cluster-api-machine-type: worker
        machine.openshift.io/cluster-api-machineset: prod-x7k2p-payments-ap-south-1a
    spec:
      metadata:
        labels:
          dedicated: payments
          node-role.kubernetes.io/payments: ""
      taints:
        - key: dedicated
          value: payments
          effect: NoSchedule
      providerSpec:
        value:
          apiVersion: machine.openshift.io/v1beta1
          kind: AWSMachineProviderConfig
          instanceType: m6i.2xlarge
          placement:
            availabilityZone: ap-south-1a
            region: ap-south-1
```

*Copy an existing worker MachineSet with `oc get machineset -o yaml`, keep its AMI, subnet, security group and IAM profile fields, and change the name, labels, taints and instance type. Create one per zone.*

![Flow from top to bottom. A black node, MachineSet template, with labels and taints set. Then the Machine API creates the EC2 instance. Then, in yellow, the node joins the cluster already labelled and tainted. Then the scheduler checks and only tolerating pods fit. The final black node is payments pods land, with no manual step.](../images/openshift-dedicated-nodes/1796032364266-610640109.png)

*Labels and taints in the MachineSet template mean every new or replaced node joins the pool correctly.*

```bash
oc get machineset -n openshift-machine-api
```

```plaintext
NAME                              DESIRED   CURRENT   READY   AVAILABLE   AGE
prod-x7k2p-payments-ap-south-1a   1         1         1       1           22m
prod-x7k2p-payments-ap-south-1b   1         1         1       1           22m
prod-x7k2p-payments-ap-south-1c   1         1         1       1           22m
prod-x7k2p-worker-ap-south-1a     3         3         3       3           188d
```

On managed clusters the idea is the same with different tooling. On Red Hat OpenShift Service on AWS you create a machine pool with labels and taints, for example `rosa create machinepool --cluster=prod --name=payments --replicas=3 --instance-type=m6i.2xlarge --labels=dedicated=payments --taints=dedicated=payments:NoSchedule`.

---

## 6. Infra Nodes: OpenShift's Own Dedicated Nodes

OpenShift ships with a well known dedicated pool pattern: **infra nodes**. These run cluster infrastructure such as the default router, the internal image registry, monitoring and logging, so that heavy Prometheus or router pods do not compete with applications. Red Hat does not count infra nodes toward OpenShift subscriptions as long as they run only the supported infrastructure components; check your own subscription terms before relying on it.

```bash
oc label node ip-10-0-30-5.ap-south-1.compute.internal node-role.kubernetes.io/infra=
oc adm taint nodes ip-10-0-30-5.ap-south-1.compute.internal node-role.kubernetes.io/infra=reserved:NoSchedule
oc patch ingresscontroller/default -n openshift-ingress-operator --type=merge -p '{"spec":{"nodePlacement":{"nodeSelector":{"matchLabels":{"node-role.kubernetes.io/infra":""}},"tolerations":[{"key":"node-role.kubernetes.io/infra","value":"reserved","effect":"NoSchedule"}]}}}'
```

*Mark an infra node, then move the default router onto infra nodes. The registry is moved the same way through `configs.imageregistry.operator.openshift.io/cluster`.*

Monitoring components are moved with the `cluster-monitoring-config` ConfigMap. Each component gets its own selector and toleration.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: cluster-monitoring-config
  namespace: openshift-monitoring
data:
  config.yaml: |
    prometheusK8s:
      nodeSelector:
        node-role.kubernetes.io/infra: ""
      tolerations:
        - key: node-role.kubernetes.io/infra
          value: reserved
          effect: NoSchedule
    alertmanagerMain:
      nodeSelector:
        node-role.kubernetes.io/infra: ""
      tolerations:
        - key: node-role.kubernetes.io/infra
          value: reserved
          effect: NoSchedule
```

| Pool type | Typical label and taint | Why it is dedicated |
|---|---|---|
| Infra | node-role.kubernetes.io/infra, reserved:NoSchedule | Router, registry, monitoring off app nodes |
| Team or compliance | dedicated=payments:NoSchedule | Noisy neighbours, PCI DSS isolation |
| Batch | dedicated=batch:NoSchedule | Bursty jobs cannot hurt live traffic |
| GPU | nvidia.com/gpu:NoSchedule | Expensive hardware only for jobs that need it |

---

## 7. Yuvan's Payments Pool, Replayed Properly

Here is the order Yuvan followed. It took one evening and caused zero failed transactions, because each step was safe on its own.

1. **Create the pool:** three payments MachineSets, one per zone, with label and taint in the template.
2. **Wait for Ready:** `oc get nodes -l dedicated=payments` shows three Ready nodes.
3. **Update the Deployment:** add the nodeSelector and toleration, then `oc rollout status deployment/payment-gateway -n payments`.
4. **Pin the project:** add the `openshift.io/node-selector` annotation to the payments namespace.
5. **Verify placement:** `oc get pods -n payments -o custom-columns=NAME:.metadata.name,STATUS:.status.phase,NODE:.spec.nodeName` shows every pod on a payments node.
6. **Prove isolation:** start a test pod without the toleration in another project with that nodeSelector and confirm it stays Pending.

```plaintext
NAME                               STATUS    NODE
payment-gateway-6c8f7d9b4d-2kd9x   Running   ip-10-0-51-12.ap-south-1.compute.internal
payment-gateway-6c8f7d9b4d-7mzqp   Running   ip-10-0-67-40.ap-south-1.compute.internal
payment-gateway-6c8f7d9b4d-v4l8n   Running   ip-10-0-88-19.ap-south-1.compute.internal
...
```

That night the reconciliation job ran on the shared workers at full speed, and the gateway's p99 latency stayed at 85 ms. The PCI DSS assessor got a short note listing the MachineSets, the taint and the project annotation, which was exactly the evidence they wanted.

> 💡 **Why it held**
> 
> The label decided where payments pods go. The taint decided who else may enter. The MachineSet made sure every future node got both marks. Remove any one of the three and the isolation leaks sooner or later.

---

## 8. Common Myths

**✅ Pros**

- Reality: a toleration only allows a pod onto a tainted node; the selector is what sends it there.
- Reality: NoSchedule leaves running pods alone, so you drain once after tainting.
- Reality: a dedicated pool is only as good as its MachineSet, or new nodes join unmarked.
- Reality: dedicated nodes cost idle capacity, so size the pool from real requests.

**❌ Cons**

- Myth: adding a toleration makes pods run on the tainted nodes.
- Myth: tainting a node immediately moves other teams' pods off it.
- Myth: labelling the current nodes by hand is enough for production.
- Myth: dedicating nodes is free isolation with no trade off.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Label without taint | Other pods still fill the dedicated nodes | Always pair the label with a NoSchedule taint |
| Taint without selector on your pods | Your pods spread onto shared nodes too | Add a nodeSelector or required node affinity |
| Tolerating with operator Exists and no key | Pod can enter every tainted pool | Tolerate the exact key, value and effect |
| Labelling nodes by hand only | Autoscaled or replaced nodes join unmarked | Put labels and taints in the MachineSet template |
| Pool of one node in one zone | One node failure takes the whole workload down | At least one node per zone, sized for a node loss |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you dedicate nodes to one team? | Label plus NoSchedule taint, selector plus toleration on pods, MachineSet for new nodes |
| Why are both a taint and a label needed? | Taint keeps others out, label pulls your pods in; toleration is permission only |
| What are infra nodes in OpenShift? | node-role.kubernetes.io/infra, router, registry, monitoring, subscription treatment |
| You tainted a node but old pods are still there. Why? | NoSchedule affects new placements only; drain or use NoExecute |
| How do new autoscaled nodes join the pool? | Labels and taints in the MachineSet or machine pool template |

#### A weak answer and a strong one

> I would add a toleration to the pods so they run on the dedicated nodes.

> I label the nodes and add a matching NoSchedule taint, then give the pods both a nodeSelector and an exact toleration, because the toleration only grants permission. I put the label and taint in a MachineSet per zone so autoscaled nodes join correctly, and pin the project with openshift.io/node-selector. That is how we isolated our payments gateway from a nightly batch job and passed a PCI DSS review.

The strong answer fixes the classic toleration misunderstanding, covers the lifecycle of new nodes and ends with a real outcome.

---

## 11. Try This Today

Use OpenShift Local, which is free and runs a single node cluster on your laptop. It takes about 15 minutes once the cluster is running.

- **Mark the node:** `oc label node crc dedicated=lab` and `oc adm taint nodes crc dedicated=lab:NoSchedule`. Check the name first with `oc get nodes`.
- **See the lock:** in a new project, create a Deployment with `nodeSelector: {dedicated: lab}` but no toleration and watch it stay Pending.
- **Open it:** add the matching toleration and watch the pod start.
- **Clean up:** remove the taint with `oc adm taint nodes crc dedicated=lab:NoSchedule-` so the rest of the cluster behaves normally.

---

## 12. Key Takeaways

- Dedicated nodes need a label to pull the right pods in and a taint to keep every other pod out.
- Pods need both a selector and an exact toleration; a toleration alone never sends a pod anywhere.
- NoSchedule taints leave existing pods in place, so drain once after tainting.
- Put labels and taints in the MachineSet or machine pool template so new nodes join the pool correctly.
- Infra nodes are OpenShift's built in dedicated pool for the router, registry and monitoring.
- Next up is **GPU scheduling**, which uses the same label and taint pattern for GPU nodes and adds the NVIDIA GPU Operator and the nvidia.com/gpu resource.
