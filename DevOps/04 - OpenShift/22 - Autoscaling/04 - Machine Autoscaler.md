# Machine Autoscaler

*OpenShift › Autoscaling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-machine-autoscaler

Kartik is a platform engineer at a logistics company in Chennai. Every night at 1 AM, a route optimisation job plans the next day's routes for about 400 delivery vans. The job is heavy. It needs six memory optimised r6i.4xlarge workers on their OpenShift 4.18 cluster in the AWS Mumbai region, and it finishes around 3:20 AM. For the other 21 hours of the day, those six nodes sat almost idle at under 3% CPU. The finance team flagged the line on the AWS bill: about ₹3.8 lakh a month for a pool that worked less than three hours a night.

Kartik read about autoscaling, created a MachineAutoscaler with a minimum of 0 and a maximum of 6 for the batch MachineSet, scaled it to zero at 6 PM and went home pleased. At 1 AM the six solver pods went *Pending* and stayed there. Nothing scaled. The night support engineer spotted it at 3:40 AM and added nodes by hand, the routes were ready at 6:50 AM, and the 7 AM dispatch left late. The missing piece was one small object. This lesson covers how a Machine Autoscaler really works and how Kartik got the pool to wake up and sleep on its own.

![Map of this topic. A black header node named Machine Autoscaler points to six parts. What it is, min and max per MachineSet. The partner object, ClusterAutoscaler default. YAML and oc, autoscaling.openshift.io. Scale from zero, capacity annotations. Kartik's night pool, 6 nodes to 0. And interview questions, what they really ask.](../images/openshift-machine-autoscaler/1796032550688-429107897.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Machine Autoscaler Is

> 💡 **In one line**
> 
> A MachineAutoscaler is an OpenShift object that points at one MachineSet and gives it a minimum and maximum number of machines, so the cluster autoscaler is allowed to add or remove nodes in that MachineSet as pod demand changes.

In OpenShift, worker nodes on cloud platforms come from **MachineSets** in the `openshift-machine-api` namespace. A MachineSet is like a Deployment for virtual machines: you set `replicas`, and the Machine API creates or deletes cloud instances to match. On its own, that number only changes when someone edits it.

A MachineAutoscaler hands that number over to automation, inside limits you choose. It does not do the scaling itself. It marks the MachineSet as a node group with a floor and a ceiling. The **cluster autoscaler** then decides when to move the count up or down.

> The ClusterAutoscaler decides when. The MachineAutoscaler decides where and how far.

---

## 2. The Partner Object: ClusterAutoscaler

This is exactly what Kartik missed. Machine autoscaling in OpenShift always needs two kinds of objects, and both are handled by the Cluster Autoscaler Operator that ships with the cluster.

| Object | How many | Scope | What it controls |
|---|---|---|---|
| ClusterAutoscaler | Exactly one, named default | Whole cluster | Turns the autoscaler on, total limits, scale down timing |
| MachineAutoscaler | One per MachineSet you want scaled | One MachineSet | minReplicas, maxReplicas, which MachineSet |

Without a ClusterAutoscaler named `default`, no autoscaler pod runs, so MachineAutoscalers are just labels nobody reads. Without any MachineAutoscaler, the autoscaler runs but has no node groups it may touch. You need both.

```yaml
apiVersion: autoscaling.openshift.io/v1
kind: ClusterAutoscaler
metadata:
  name: default
spec:
  resourceLimits:
    maxNodesTotal: 30
  scaleDown:
    enabled: true
    delayAfterAdd: 10m
    unneededTime: 10m
```

*cluster-autoscaler.yaml: the smallest useful version. The next topic covers every field in depth.*

---

## 3. How a Scale Up Flows

![Flow from top to bottom. A MachineAutoscaler with min 0 and max 6, in yellow. The Cluster Autoscaler Operator writes min and max annotations. The MachineSet is now a node group. The cluster autoscaler, in yellow, sees Pending pods and raises replicas. The Machine API creates Machines, which are EC2 instances. Finally new nodes become Ready and the Pending pods get scheduled, shown in black.](../images/openshift-machine-autoscaler/1796032551408-473525388.png)

*The MachineAutoscaler only sets limits. The cluster autoscaler and the Machine API do the actual work.*

- **Trigger:** a pod is *Pending* with a *FailedScheduling* event such as *Insufficient memory*. Busy CPU on existing nodes is not a trigger.
- **Simulation:** the autoscaler checks which node group could fit the pod, using the MachineSet's instance size, labels and taints.
- **Action:** it raises `replicas` on that MachineSet, never above `maxReplicas`.
- **Provisioning:** the Machine API launches instances. On AWS a new worker usually reaches *Ready* in roughly 4 to 7 minutes.

---

## 4. Writing a MachineAutoscaler

First, find the exact MachineSet name. MachineSets are usually one per availability zone, prefixed with the cluster's infrastructure ID.

```bash
oc get machinesets -n openshift-machine-api
```

On Kartik's cluster the output looked like this; your names and counts will differ.

```plaintext
NAME                            DESIRED   CURRENT   READY   AVAILABLE   AGE
prod-7x2kq-batch-ap-south-1a    6         6         6       6           61d
prod-7x2kq-worker-ap-south-1a   2         2         2       2           214d
prod-7x2kq-worker-ap-south-1b   2         2         2       2           214d
prod-7x2kq-worker-ap-south-1c   2         2         2       2           214d
```

```yaml
apiVersion: autoscaling.openshift.io/v1beta1
kind: MachineAutoscaler
metadata:
  name: batch-1a
  namespace: openshift-machine-api
spec:
  minReplicas: 0
  maxReplicas: 6
  scaleTargetRef:
    apiVersion: machine.openshift.io/v1beta1
    kind: MachineSet
    name: prod-7x2kq-batch-ap-south-1a
```

*machineautoscaler-batch.yaml*

- **namespace:** must be `openshift-machine-api`, the same namespace as the MachineSet.
- **minReplicas:** the floor for scale down. Zero is allowed on AWS, Azure and GCP, among other platforms.
- **maxReplicas:** the ceiling. This is your cost guard for that pool.
- **scaleTargetRef:** the MachineSet's API version, kind and exact name. A typo fails quietly.

```bash
oc apply -f machineautoscaler-batch.yaml
oc get machineautoscaler -n openshift-machine-api
```

```plaintext
NAME       REF KIND     REF NAME                       MIN   MAX   AGE
batch-1a   MachineSet   prod-7x2kq-batch-ap-south-1a   0     6     9s
```

---

## 5. Behind the Scenes and Scaling From Zero

When you create a MachineAutoscaler, the operator writes annotations onto the target MachineSet. That is how the cluster autoscaler learns about the node group.

```bash
oc get machineset prod-7x2kq-batch-ap-south-1a -n openshift-machine-api -o jsonpath='{.metadata.annotations}' | jq .
```

Trimmed to the autoscaling lines, the output on Kartik's AWS cluster looked like this.

```plaintext
{
  "autoscaling.openshift.io/machineautoscaler": "openshift-machine-api/batch-1a",
  "machine.openshift.io/GPU": "0",
  "machine.openshift.io/cluster-api-autoscaler-node-group-max-size": "6",
  "machine.openshift.io/cluster-api-autoscaler-node-group-min-size": "0",
  "machine.openshift.io/memoryMb": "131072",
  "machine.openshift.io/vCPU": "16"
}
```

The min and max size lines come from the MachineAutoscaler. The `vCPU`, `memoryMb` and `GPU` lines are capacity annotations that the Machine API adds on supported clouds. They matter for **scaling from zero**: when a pool has no nodes at all, the autoscaler cannot look at a real node to see if a pod fits, so it reads these numbers plus the labels and taints in the MachineSet template.

```yaml
apiVersion: machine.openshift.io/v1beta1
kind: MachineSet
metadata:
  name: prod-7x2kq-batch-ap-south-1a
  namespace: openshift-machine-api
spec:
  replicas: 0
  template:
    spec:
      metadata:
        labels:
          node-role.kubernetes.io/batch: ""
          pool: batch
      taints:
        - key: pool
          value: batch
          effect: NoSchedule
      providerSpec:
        value:
          instanceType: r6i.4xlarge
```

*The parts of the batch MachineSet that matter for autoscaling. The real object has many more providerSpec fields.*

> **Note**
> 
> If you delete a MachineAutoscaler, the operator removes its annotations and the MachineSet simply stays at its current replica count. It does not shrink to the minimum or grow to the maximum.

---

## 6. Kartik's Night Pool, Replayed Properly

The batch MachineSet carries a taint, so only pods that tolerate it land there. The CronJob asks for that pool explicitly and requests enough memory that each pod needs its own node.

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: route-opt
  namespace: routing
spec:
  schedule: "0 1 * * *"
  timeZone: Asia/Kolkata
  concurrencyPolicy: Forbid
  jobTemplate:
    spec:
      parallelism: 6
      completions: 6
      backoffLimit: 2
      template:
        spec:
          restartPolicy: Never
          nodeSelector:
            pool: batch
          tolerations:
            - key: pool
              operator: Equal
              value: batch
              effect: NoSchedule
          containers:
            - name: solver
              image: quay.io/fastroute/route-solver:3.4.1
              resources:
                requests:
                  cpu: "14"
                  memory: 110Gi
                limits:
                  memory: 110Gi
```

*route-opt-cronjob.yaml*

1. **Create the ClusterAutoscaler:** apply `cluster-autoscaler.yaml` and check that `deployment/cluster-autoscaler-default` is running in `openshift-machine-api`.
2. **Keep the MachineAutoscaler:** min 0, max 6 on the batch MachineSet.
3. **Isolate the pool:** label and taint the MachineSet template so daytime pods never land there and keep it awake.
4. **Point the job at it:** nodeSelector and toleration in the CronJob, with real requests.
5. **Test at 4 PM:** run `oc create job route-opt-test --from=cronjob/route-opt -n routing` and watch the pool grow.
6. **Watch it shrink:** about 10 minutes after the pods finish, the nodes are removed.

```bash
oc get events -n routing --field-selector reason=TriggeredScaleUp
oc get machines -n openshift-machine-api -l machine.openshift.io/cluster-api-machineset=prod-7x2kq-batch-ap-south-1a
```

```plaintext
LAST SEEN   TYPE     REASON             OBJECT                         MESSAGE
52s         Normal   TriggeredScaleUp   pod/route-opt-test-8m2qd       pod triggered scale-up: [{MachineSet/openshift-machine-api/prod-7x2kq-batch-ap-south-1a 0->6 (max: 6)}]

NAME                                 PHASE         TYPE          REGION       ZONE          AGE
prod-7x2kq-batch-ap-south-1a-4kd9z   Provisioned   r6i.4xlarge   ap-south-1   ap-south-1a   49s
prod-7x2kq-batch-ap-south-1a-9tqvl   Provisioned   r6i.4xlarge   ap-south-1   ap-south-1a   49s
prod-7x2kq-batch-ap-south-1a-c7wxm   Provisioned   r6i.4xlarge   ap-south-1   ap-south-1a   49s
prod-7x2kq-batch-ap-south-1a-hj5rb   Provisioned   r6i.4xlarge   ap-south-1   ap-south-1a   49s
prod-7x2kq-batch-ap-south-1a-p2xnf   Provisioned   r6i.4xlarge   ap-south-1   ap-south-1a   49s
prod-7x2kq-batch-ap-south-1a-w8lzd   Provisioned   r6i.4xlarge   ap-south-1   ap-south-1a   49s
```

![Two rows. Top row from left to right: the 1 AM CronJob creates 6 solver pods that are Pending, shown in black. Scale up takes the batch pool from 0 to 6 nodes, in yellow. Nodes are Ready about 5 minutes later. An arrow leads to the bottom row: jobs finish around 3:20 AM. Nodes are unneeded for 10 minutes and marked for removal, in yellow. Finally the pool is back to 0 nodes with no idle bill all day, shown in black.](../images/openshift-machine-autoscaler/1796032552190-139016296.png)

*One night in the life of an autoscaled batch pool.*

The next night the pods were Pending for under a minute, six nodes joined by 1:06 AM, routes were ready at 3:22 AM, and the pool was back to zero by 3:35 AM. The batch pool's monthly cost fell from about ₹3.8 lakh to roughly ₹60,000.

> 💡 **What changed**
> 
> Kartik's MachineAutoscaler was correct from day one. It just had no ClusterAutoscaler to act on it. In OpenShift, machine autoscaling is always a pair, and the pool only sleeps if daytime pods are kept off it.

---

## 7. Choosing Min and Max

| Pool type | Sensible min | Sensible max | Why |
|---|---|---|---|
| General workers, 3 zones | 1 or 2 per zone | Peak need plus 30% | Keeps capacity in every zone for spread and failover |
| Night batch pool | 0 | Pods per run | Nothing should run there during the day |
| Infra nodes (router, registry) | Fixed, or tight range | Small | Router and monitoring pods move slowly and dislike churn |
| Costly instance types | 0 | Budget cap | maxReplicas is the hard cost ceiling for that pool |

Since MachineSets are per zone, a three zone worker pool needs three MachineAutoscalers. Setting `balanceSimilarNodeGroups: true` in the ClusterAutoscaler helps keep similar zones evenly sized. Control plane machines are managed by a ControlPlaneMachineSet, not a MachineSet, so they are never autoscaled.

---

## 8. Common Myths

**✅ Pros**

- Reality: it needs a ClusterAutoscaler named default to do anything.
- Reality: scale up is triggered by Pending pods, not by busy CPU on nodes.
- Reality: zero is a valid minimum on major clouds, using capacity annotations.
- Reality: one MachineAutoscaler targets exactly one MachineSet.

**❌ Cons**

- Myth: a MachineAutoscaler alone turns on node autoscaling.
- Myth: nodes are added when existing ones hit 80% CPU.
- Myth: a pool can never go below one node.
- Myth: one MachineAutoscaler covers every zone of a pool.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No ClusterAutoscaler default | Pods stay Pending, nothing scales | Create both objects and check the autoscaler pod |
| Wrong MachineSet name | The pool never scales and no error stands out | Copy the name from oc get machinesets |
| Untainted scale to zero pool | Daytime pods land there and keep it awake | Taint the pool and add tolerations only to its jobs |
| Pods without requests | The autoscaler sees nothing that needs room | Set CPU and memory requests on every pod |
| Editing replicas by hand | Extra nodes get removed once unneeded | Change min and max on the MachineAutoscaler instead |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| MachineAutoscaler vs ClusterAutoscaler? | One per MachineSet with min and max; one cluster wide default that runs the autoscaler |
| What triggers a new node? | Unschedulable Pending pods, simulated against the MachineSet's size, labels and taints |
| How does scale from zero work? | Capacity annotations like vCPU and memoryMb on the MachineSet |
| Why do pods stay Pending with autoscaling on? | No default ClusterAutoscaler, max reached, wrong ref, taints, or no requests |
| Can you autoscale control plane nodes? | No, they use a ControlPlaneMachineSet, not a MachineSet |

#### A weak answer and a strong one

> A MachineAutoscaler adds nodes when the cluster is busy and removes them when it is not.

> A MachineAutoscaler sets min and max on one MachineSet in openshift-machine-api. It only works with the ClusterAutoscaler named default, which watches for Pending pods and changes MachineSet replicas. I used min 0 and max 6 on a tainted batch pool, so it scaled from zero every night using the MachineSet's capacity annotations, and that cut the pool's cost by about 85%.

The strong answer names both objects, the real trigger and a result with a number. That is what tells an interviewer the candidate has run this, not just read about it.

---

## 11. Try This Today

You need a lab OpenShift cluster on a cloud with the Machine API, such as a trial cluster from the Red Hat Hybrid Cloud Console or a lab cluster at work. Single node and local clusters have no MachineSets to scale.

- **Look:** run `oc get machinesets -n openshift-machine-api` and `oc get clusterautoscaler` to see what exists.
- **Create:** apply a ClusterAutoscaler named default, then a MachineAutoscaler with min 1 and max 2 on one worker MachineSet.
- **Inspect:** read the MachineSet annotations with the jsonpath command from section 5.
- **Trigger:** create a Deployment with 4 replicas requesting more CPU than one spare node has, and watch `oc get machines -n openshift-machine-api -w`.
- **Clean up:** delete the Deployment, wait for scale down, then delete both autoscaler objects.

---

## 12. Key Takeaways

- A MachineAutoscaler gives one MachineSet a min and max; it does not scale anything by itself.
- The ClusterAutoscaler named default must exist, or no autoscaler pod runs at all.
- New nodes are triggered by Pending pods with real resource requests, not by busy CPU.
- Capacity annotations on the MachineSet make scaling from zero possible on supported clouds.
- Taint scale to zero pools so only the right workloads can wake them up.
- Next up is **CPU-based scaling**, which looks at how CPU requests, limits and targets drive pod autoscaling decisions.
