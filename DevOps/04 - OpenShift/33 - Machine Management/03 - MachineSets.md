# MachineSets

*OpenShift › Machine Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-machinesets

Vanya was the DevOps lead at an edtech company in Noida that ran online mock tests for engineering entrance exams. Their platform ran on OpenShift 4.16 on AWS in Mumbai, with six m6i.2xlarge workers, two in each zone. The biggest day of the year was results day, when around 4 lakh students logged in within an hour to see their ranks. The rank search service needed three OpenSearch pods, each asking for 40 GiB of memory. An m6i.2xlarge has 32 GiB. They could not fit anywhere.

On Monday, Vanya edited one MachineSet and changed `instanceType` to r6i.2xlarge, which has 64 GiB. The change saved without a complaint. On Thursday at 10 AM results went live, and all three search pods sat in *Pending* with *Insufficient memory*. Every worker was still an m6i. For 35 minutes students saw a spinning wheel, and the support team logged more than 2,000 tickets. A MachineSet had done exactly what it is designed to do. Vanya just had not known what that was.

![Map of this topic. At the top is MachineSets. Below it are six parts in two columns: the replica loop, desired versus actual. Template changes, which affect only new Machines. Reading the YAML, selector, template and taints. Vanya's search pool, results day done right. Scaling safely, oc scale and deletePolicy. And interview questions, what they really ask.](../images/openshift-machinesets/1796029991924-975907460.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a MachineSet Is

> 💡 **In one line**
> 
> A MachineSet keeps a chosen number of identical Machines running from one template, creating Machines when there are too few and deleting them when there are too many, much like a ReplicaSet does for pods.

In the last topic you saw that one Machine equals one host. Nobody wants to write Machine objects by hand for every worker, so OpenShift gives you the **MachineSet**. It holds a `replicas` count and a Machine `template`. The MachineSet controller makes sure that many Machines exist, each one a copy of the template.

An installer provisioned cluster on AWS, Azure or Google Cloud usually starts with one compute MachineSet per availability zone, named after the infrastructure ID and the zone. This is why workers are spread evenly across zones and why you scale per zone. Control plane Machines are not managed by these; on current releases a separate ControlPlaneMachineSet handles them.

> A ReplicaSet keeps pods alive. A MachineSet keeps servers alive. Same idea, one layer down.

---

## 2. The Replica Loop

The controller runs a simple loop for every MachineSet. It never looks at CPU or memory. It only compares a number with a count.

![The MachineSet replica loop from top to bottom. It starts with the MachineSet spec saying replicas 3, shown as a header. The controller counts Machines matching the selector, highlighted in yellow. It then compares the counts, also in yellow. If there are fewer Machines, it creates Machines from the template. If the counts are equal, it does nothing and checks again later. If there are more Machines, it deletes Machines, annotated ones first, then by delete policy.](../images/openshift-machinesets/1796029993259-892076728.png)

*The controller only fixes the count. Deciding what the count should be is your job, or the autoscaler's.*

- **Selector:** Machines are counted by label, not by name. Any Machine in the namespace whose labels match the selector belongs to this MachineSet.
- **Failed Machines still count:** a Machine in the Failed phase is still a member. That is why a dead worker is not replaced until someone deletes its Machine, or a MachineHealthCheck does it for you.
- **Create:** new Machines get a name made of the MachineSet name plus a random five character suffix, such as `examly-8h2rk-worker-ap-south-1a-7qxzp`.

---

## 3. Reading and Scaling MachineSets

The outputs below are from Vanya's cluster; your names and ages will differ.

```bash
oc get machinesets -n openshift-machine-api
```

```plaintext
NAME                              DESIRED   CURRENT   READY   AVAILABLE   AGE
examly-8h2rk-worker-ap-south-1a   2         2         2       2           310d
examly-8h2rk-worker-ap-south-1b   2         2         2       2           310d
examly-8h2rk-worker-ap-south-1c   2         2         2       2           310d
```

| Column | Meaning |
|---|---|
| DESIRED | The replicas value in the spec |
| CURRENT | Machines that currently match the selector |
| READY | Machines whose node is Ready |
| AVAILABLE | Machines whose node is available to run pods |

To scale, change the replicas. Both commands below do the same thing.

```bash
oc scale machineset examly-8h2rk-worker-ap-south-1b --replicas=3 -n openshift-machine-api
oc patch machineset examly-8h2rk-worker-ap-south-1b -n openshift-machine-api --type merge -p '{"spec":{"replicas":3}}'
```

```plaintext
machineset.machine.openshift.io/examly-8h2rk-worker-ap-south-1b scaled
```

Scaling to zero is allowed and useful. A GPU or batch pool can sit at `replicas: 0` and cost nothing until someone needs it. Scaling down removes Machines, which drains their nodes first, so pods move before the hosts go away. Pods without a PodDisruptionBudget can all move at once, so add PDBs to anything that must stay up.

> **Note**
> 
> If a MachineAutoscaler targets this MachineSet, the cluster autoscaler owns the replicas value. A manual change will be pulled back inside its min and max. Change the MachineAutoscaler instead.

---

## 4. Template Changes Only Touch New Machines

This is the lesson Vanya learned the hard way. Editing the template of a compute MachineSet changes the recipe, not the running servers. Existing Machines keep their old instance type, disk and labels until they are replaced. There is no rolling update for compute MachineSets.

So after a template edit you replace Machines yourself, one at a time. The safe pattern is to mark the old Machine you want gone, add one, then remove one.

```bash
oc annotate machine examly-8h2rk-worker-ap-south-1a-6lq8v -n openshift-machine-api machine.openshift.io/delete-machine=true
oc scale machineset examly-8h2rk-worker-ap-south-1a --replicas=3 -n openshift-machine-api
oc get machines -n openshift-machine-api -w
oc scale machineset examly-8h2rk-worker-ap-south-1a --replicas=2 -n openshift-machine-api
```

*Wait until the new Machine is Running and its node is Ready before you scale back down.*

- **delete-machine annotation:** a Machine carrying `machine.openshift.io/delete-machine` is picked first whenever the MachineSet scales down.
- **deletePolicy:** decides which unannotated Machines go first: `Random` (the default), `Newest` or `Oldest`. Setting `Oldest` makes template rollouts simpler.

---

## 5. Writing a New MachineSet

The right fix for Vanya was not to change the general workers at all. Search needs big memory hosts; everything else is fine on m6i. So Vanya created a separate pool. The usual way is to export an existing MachineSet, then change the name, labels, instance type and node settings, and remove status, uid, resourceVersion and creationTimestamp.

```bash
oc get machineset examly-8h2rk-worker-ap-south-1a -n openshift-machine-api -o yaml > search-ap-south-1a.yaml
```

```yaml
apiVersion: machine.openshift.io/v1beta1
kind: MachineSet
metadata:
  name: examly-8h2rk-search-ap-south-1a
  namespace: openshift-machine-api
  labels:
    machine.openshift.io/cluster-api-cluster: examly-8h2rk
spec:
  replicas: 1
  deletePolicy: Oldest
  selector:
    matchLabels:
      machine.openshift.io/cluster-api-cluster: examly-8h2rk
      machine.openshift.io/cluster-api-machineset: examly-8h2rk-search-ap-south-1a
  template:
    metadata:
      labels:
        machine.openshift.io/cluster-api-cluster: examly-8h2rk
        machine.openshift.io/cluster-api-machine-role: worker
        machine.openshift.io/cluster-api-machine-type: worker
        machine.openshift.io/cluster-api-machineset: examly-8h2rk-search-ap-south-1a
    spec:
      metadata:
        labels:
          node-role.kubernetes.io/search: ""
          workload: search
      taints:
        - key: workload
          value: search
          effect: NoSchedule
      providerSpec:
        value:
          apiVersion: machine.openshift.io/v1beta1
          kind: AWSMachineProviderConfig
          instanceType: r6i.2xlarge
          ami:
            id: ami-0a1b2c3d4e5f67890
          placement:
            region: ap-south-1
            availabilityZone: ap-south-1a
          subnet:
            filters:
              - name: tag:Name
                values:
                  - examly-8h2rk-subnet-private-ap-south-1a
          iamInstanceProfile:
            id: examly-8h2rk-worker-profile
          blockDevices:
            - ebs:
                volumeSize: 200
                volumeType: gp3
                encrypted: true
          userDataSecret:
            name: worker-user-data
          credentialsSecret:
            name: aws-cloud-credentials

```

*search-ap-south-1a.yaml after editing. One file like this per zone.*

- **selector and template labels:** the `cluster-api-machineset` label must be the new MachineSet's name in both places. If you leave the old name, the new MachineSet would count the general workers as its own.
- **spec.template.spec.metadata.labels:** labels put on the *node*, not the Machine. Here `workload: search` and a search role, so `oc get nodes` shows `search,worker`.
- **spec.template.spec.taints:** a NoSchedule taint so only pods that tolerate it can land here.
- **providerSpec:** same AMI, subnet and secrets as the general workers, only the instance type and disk size change.

The search Deployment then needs a matching node selector and toleration:

```yaml
spec:
  template:
    spec:
      nodeSelector:
        workload: search
      tolerations:
        - key: workload
          operator: Equal
          value: search
          effect: NoSchedule

```

*The relevant part of the OpenSearch Deployment or StatefulSet.*

![How the search pool works, in two rows. First row: the search MachineSet, using r6i.2xlarge, shown as a header. It creates a Machine from the template. The Machine becomes an EC2 instance in ap-south-1a. Second row: the node joins and gets the label and taint applied, highlighted in yellow. Search pods land there because they have the node selector and the toleration. Others stay off because the taint repels them, shown in grey.](../images/openshift-machinesets/1796029994960-383992016.png)

*Labels pull the right pods in. The taint keeps everything else out.*

---

## 6. Vanya's Search Pool, Done Right

Two weeks before the next results day, Vanya rebuilt the setup properly.

1. **Revert the mistake:** set the general MachineSet back to m6i.2xlarge, so future replacements match the rest.
2. **Create three search MachineSets:** one per zone from the YAML above, each with replicas 1.
3. **Apply and watch:** `oc apply -f search-ap-south-1a.yaml` and the same for 1b and 1c, then `oc get machines -n openshift-machine-api -w`.
4. **Check the nodes:** `oc get nodes -l workload=search` showed three Ready nodes with the search role.
5. **Move the workload:** add the nodeSelector and toleration to OpenSearch and roll it out.
6. **Rehearse:** run a load test at five times normal traffic a day before results.

```plaintext
NAME                                         STATUS   ROLES           AGE   VERSION
ip-10-0-61-24.ap-south-1.compute.internal    Ready    search,worker   6m    v1.29.8+f10c92d
ip-10-0-77-190.ap-south-1.compute.internal   Ready    search,worker   6m    v1.29.8+f10c92d
ip-10-0-93-12.ap-south-1.compute.internal    Ready    search,worker   5m    v1.29.8+f10c92d
```

> 💡 **Why one pool per need works**
> 
> Vanya stopped trying to make one kind of server fit every workload. Three r6i.2xlarge nodes cost far less than upgrading all six workers, and the general workers were never touched. Results day passed with every search pod Running and zero memory tickets.

---

## 7. Common Myths

**✅ Pros**

- Reality: template edits only apply to Machines created after the change.
- Reality: the MachineSet controller looks only at counts, never at CPU or memory use.
- Reality: a Failed Machine still counts toward replicas until it is deleted.
- Reality: you can and often should run several MachineSets per zone for different workloads.

**❌ Cons**

- Myth: changing the instance type in a MachineSet upgrades every worker.
- Myth: a MachineSet adds nodes on its own when the cluster is busy.
- Myth: a MachineSet always replaces any broken worker straight away.
- Myth: a cluster should only ever have one MachineSet per zone.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying a MachineSet but keeping the old selector | The new set counts the old Machines as its own | Rename the machineset label in selector and template |
| Expecting a template edit to roll out | Old workers keep the old instance type | Annotate, scale up, then scale down one at a time |
| Putting node labels in template.metadata.labels | They land on the Machine, not the node | Use spec.template.spec.metadata.labels |
| Scaling by hand under a MachineAutoscaler | The autoscaler resets replicas | Change minReplicas and maxReplicas |
| Leaving status and uid in a copied file | Apply fails or behaves oddly | Delete status, uid, resourceVersion, creationTimestamp |

---

## 9. Interview Questions on This Topic

MachineSet questions test whether you understand desired state for infrastructure, not just for pods.

| Question | What a strong answer includes |
|---|---|
| What is a MachineSet? | Replicas plus a Machine template, counted by selector, like a ReplicaSet for hosts |
| You changed instanceType. Why did nothing change? | Template only affects new Machines; replace old ones one by one |
| How do you pick which Machine is removed on scale down? | delete-machine annotation first, then deletePolicy Random, Newest or Oldest |
| How do you build a dedicated node pool? | New MachineSet per zone, node labels and taints in template.spec, pods with selector and toleration |
| How does a MachineSet relate to autoscaling? | MachineAutoscaler sets min and max; the cluster autoscaler changes replicas |

#### A weak answer and a strong one

> A MachineSet is a group of nodes. If you change it, the nodes update.

> A MachineSet keeps a set number of Machines alive from one template, counted by its label selector. Template changes only apply to new Machines, so after changing an instance type I annotate the old Machine with delete-machine, scale up by one, wait for Ready, then scale down. For memory heavy search we added a separate MachineSet per zone with a taint and node label.

The strong answer shows the candidate knows the trap and has a safe rollout routine.

---

## 10. Try This Today

You can practise most of this without paying for a cluster.

- **Read the API:** on any OpenShift cluster where the Machine API is enabled, run `oc explain machineset.spec.template.spec` and find metadata, taints and providerSpec.
- **Write and lint:** copy the search MachineSet from this lesson, change it for a GPU pool in ap-south-1b with a `workload: gpu` label and taint, and check it with `yamllint` and `kubeconform -ignore-missing-schemas`.
- **Practise the pattern on pods:** in the free Red Hat Developer Sandbox, create a Deployment with 3 replicas, change its image and compare that rolling update with how a MachineSet behaves. Write two sentences on the difference.
- **Plan a rollout:** write the four commands you would run to replace one worker after a template change, in order.

---

## 11. Key Takeaways

- A MachineSet keeps a chosen number of Machines alive from one template, counted by its label selector.
- Installer provisioned clusters usually start with one compute MachineSet per zone.
- Template changes only affect new Machines; roll them out by annotating, scaling up and scaling down.
- Node labels and taints go in spec.template.spec, which makes dedicated pools for special workloads easy.
- If a MachineAutoscaler targets a MachineSet, change its limits instead of the replicas.
- Next up is **MachineHealthChecks**, which watch nodes and delete unhealthy Machines automatically so their MachineSet can replace them.
