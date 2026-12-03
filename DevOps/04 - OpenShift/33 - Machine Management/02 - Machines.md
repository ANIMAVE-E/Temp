# Machines

*OpenShift › Machine Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-machines

Samar was one of three platform engineers at a logistics company in Hyderabad. Their route planning service ran on OpenShift 4.16 on AWS in the Mumbai region, with three control plane nodes and six m6i.2xlarge workers spread over three zones. One Tuesday a worker started throwing disk errors. Samar did what the team had always done with a sick server: opened the AWS console, found the EC2 instance and clicked *Terminate*. The node vanished from `oc get nodes` a few minutes later, and Samar waited for OpenShift to bring up a fresh worker.

Nothing came. Two days later a planner complained that the 6 AM route optimisation report was late. Nine pods were stuck in *Pending* because five workers could not hold the load of six. When Samar finally looked in the right place, the answer was sitting there: a **Machine** object in the *Failed* phase, still counted as a member of its MachineSet. As far as OpenShift was concerned, the worker still existed. It had simply stopped working. The fix took one command and seven minutes, and this lesson is about understanding why.

![Map of this topic. At the top is Machines. Below it are six parts in two columns: Machine, node and instance, three different things. Deleting a Machine, drain, terminate and replace. Reading the YAML, providerSpec and status. Samar's failed worker, fixed the right way. Lifecycle phases, from Provisioning to Running. And interview questions, what they really ask.](../images/openshift-machines/1796029802698-48497861.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Machine Is

> 💡 **In one line**
> 
> A Machine is an OpenShift object in the openshift-machine-api namespace that describes one host, such as an EC2 instance or a vSphere VM, and the Machine API controllers create, track and delete that real host so it matches the object.

In the previous topic you met the Machine API, the part of OpenShift that manages infrastructure through Kubernetes style objects. A **Machine** is its smallest unit. One Machine equals one host. The object holds the recipe for that host (instance type, image, zone, disk, network) in a field called `providerSpec`, and the status tells you what actually exists: the cloud instance ID and the node it became.

Machines exist on installer provisioned clusters on platforms like AWS, Azure, Google Cloud, vSphere, OpenStack, IBM Cloud and bare metal through Metal3. On a user provisioned install, or on platform `none`, you usually have no worker Machines at all, because nobody told OpenShift how to create hosts. You add those nodes by hand.

> Pods run on nodes. Nodes run on Machines. If you only ever look at nodes, you are reading half the story.

---

## 2. Machine, Node and Instance Are Three Different Things

The most common confusion with Machines is treating them as another name for nodes. They are linked, but each lives in a different place and has a different owner.

|  | Machine | Node | Cloud instance |
|---|---|---|---|
| Where it lives | Object in openshift-machine-api | Cluster scoped object | In AWS, Azure, GCP or vSphere |
| Who creates it | You, a MachineSet or a ControlPlaneMachineSet | The kubelet registers it on boot | The machine controller via the cloud API |
| Example name | fleetx-4m9qd-worker-ap-south-1a-6lq8v | ip-10-0-52-117.ap-south-1.compute.internal | i-0f3c9a7d21b84e615 |
| What it answers | What host should exist and in what state | Can pods be scheduled here | Is there real CPU, RAM and disk |
| Command | oc get machines -n openshift-machine-api | oc get nodes | Cloud console or CLI |

Two fields stitch them together. The Machine's `status.providerID` holds the instance, and `status.nodeRef` names the node. The node carries an annotation, `machine.openshift.io/machine`, pointing back at its Machine. A small controller called the **nodelink controller** keeps these links in place.

That is exactly what broke for Samar. Terminating the instance outside OpenShift removed the real host, and the cloud controller removed the node object. The Machine object stayed behind, marked Failed, still owned by its MachineSet.

---

## 3. Reading a Machine Object

Every field in a Machine has a job. Here is one of Samar's workers, as returned by `oc get machine fleetx-4m9qd-worker-ap-south-1a-6lq8v -n openshift-machine-api -o yaml`, trimmed to the parts that matter.

```yaml
apiVersion: machine.openshift.io/v1beta1
kind: Machine
metadata:
  name: fleetx-4m9qd-worker-ap-south-1a-6lq8v
  namespace: openshift-machine-api
  labels:
    machine.openshift.io/cluster-api-cluster: fleetx-4m9qd
    machine.openshift.io/cluster-api-machine-role: worker
    machine.openshift.io/cluster-api-machine-type: worker
    machine.openshift.io/cluster-api-machineset: fleetx-4m9qd-worker-ap-south-1a
spec:
  providerSpec:
    value:
      apiVersion: machine.openshift.io/v1beta1
      kind: AWSMachineProviderConfig
      instanceType: m6i.2xlarge
      ami:
        id: ami-0a1b2c3d4e5f67890
      placement:
        region: ap-south-1
        availabilityZone: ap-south-1a
      subnet:
        filters:
          - name: tag:Name
            values:
              - fleetx-4m9qd-subnet-private-ap-south-1a
      iamInstanceProfile:
        id: fleetx-4m9qd-worker-profile
      blockDevices:
        - ebs:
            volumeSize: 120
            volumeType: gp3
            encrypted: true
      userDataSecret:
        name: worker-user-data
      credentialsSecret:
        name: aws-cloud-credentials
status:
  phase: Running
  providerID: aws:///ap-south-1a/i-0f3c9a7d21b84e615
  nodeRef:
    kind: Node
    name: ip-10-0-52-117.ap-south-1.compute.internal

```

*A worker Machine on AWS. Metadata such as ownerReferences, annotations and timestamps is trimmed.*

- **labels:** the `cluster-api-cluster` label holds the infrastructure ID, and `cluster-api-machineset` says which MachineSet owns it. Selectors in MachineSets and MachineHealthChecks match on these labels.
- **providerSpec.value:** the platform specific recipe. On AWS the kind is `AWSMachineProviderConfig`; on Azure and vSphere the kind and fields differ.
- **instanceType and ami:** the EC2 size and the Red Hat Enterprise Linux CoreOS image the host boots from.
- **userDataSecret:** the Ignition stub that tells the new host to fetch its full config from the Machine Config Server, which is how it becomes a worker.
- **credentialsSecret:** cloud credentials the controller uses to call the AWS API, managed by the Cloud Credential Operator.
- **status:** the phase, the cloud `providerID` and the linked `nodeRef`.

> **Note**
> 
> Editing the providerSpec of an existing Machine does not change the running instance. The controller only uses it when creating the host. To change instance type or disk, change the MachineSet and replace Machines one at a time.

---

## 4. The Machine Lifecycle Phases

A Machine moves through a small set of phases, shown in the PHASE column of `oc get machines`. Knowing them turns a confusing status into a clear diagnosis.

![Machine lifecycle from top to bottom. A Machine is created and its phase is still empty. It moves to Provisioning, highlighted in yellow, when the cloud API is asked for an instance. From Provisioning it goes to Provisioned, where the instance exists but there is no node yet. If the providerSpec is bad, Provisioning goes to Failed, shown in grey, which stays until you delete it. Provisioned leads to Running, the final good state, where nodeRef points to a node. From Running, if the instance is lost, the Machine also goes to Failed. Running can also move to Deleting, which means drain, then terminate.](../images/openshift-machines/1796029803962-59127979.png)

*Failed is a dead end. Nothing moves a Failed Machine forward except deleting it.*

| Phase | What it means | What to check if it stays there |
|---|---|---|
| Provisioning | The controller is creating the instance | Controller logs for quota or permission errors |
| Provisioned | The instance exists but no node has joined | Pending CSRs, Ignition errors, network to the API |
| Running | Instance and node are linked | Nothing; this is healthy |
| Deleting | Drain and instance termination in progress | Pods blocked by a PodDisruptionBudget |
| Failed | Unrecoverable error, or the instance is gone | status.errorReason and errorMessage, then delete it |

---

## 5. Commands You Use Every Week

These outputs come from Samar's cluster on the day of the incident; your names and ages will differ.

#### List Machines and spot trouble

```bash
oc get machines -n openshift-machine-api
```

*The short name `machine` also works. Add `-o wide` to see the node and instance state.*

```plaintext
NAME                                    PHASE     TYPE          REGION       ZONE          AGE
fleetx-4m9qd-master-0                   Running   m6i.xlarge    ap-south-1   ap-south-1a   212d
fleetx-4m9qd-master-1                   Running   m6i.xlarge    ap-south-1   ap-south-1b   212d
fleetx-4m9qd-master-2                   Running   m6i.xlarge    ap-south-1   ap-south-1c   212d
fleetx-4m9qd-worker-ap-south-1a-6lq8v   Running   m6i.2xlarge   ap-south-1   ap-south-1a   48d
fleetx-4m9qd-worker-ap-south-1a-r7tzn   Running   m6i.2xlarge   ap-south-1   ap-south-1a   48d
fleetx-4m9qd-worker-ap-south-1b-9dwcs   Running   m6i.2xlarge   ap-south-1   ap-south-1b   31d
fleetx-4m9qd-worker-ap-south-1b-x2kpw   Failed    m6i.2xlarge   ap-south-1   ap-south-1b   31d
fleetx-4m9qd-worker-ap-south-1c-hb5mq   Running   m6i.2xlarge   ap-south-1   ap-south-1c   48d
fleetx-4m9qd-worker-ap-south-1c-p4n2j   Running   m6i.2xlarge   ap-south-1   ap-south-1c   48d
```

#### Ask a Failed Machine why

```bash
oc get machine fleetx-4m9qd-worker-ap-south-1b-x2kpw -n openshift-machine-api \
  -o jsonpath='{.status.errorMessage}{"\n"}'
```

```plaintext
Can't find created instance.
```

#### Read the controller logs

```bash
oc logs -n openshift-machine-api deployment/machine-api-controllers -c machine-controller --since=1h | tail -20
```

*The `machine-api-controllers` pod runs several containers. `machine-controller` talks to the cloud; `nodelink-controller` joins Machines to nodes.*

#### Find the Machine behind a node

```bash
oc get node ip-10-0-52-117.ap-south-1.compute.internal \
  -o jsonpath='{.metadata.annotations.machine\.openshift\.io/machine}{"\n"}'
```

```plaintext
openshift-machine-api/fleetx-4m9qd-worker-ap-south-1a-6lq8v
```

---

## 6. What Happens When You Delete a Machine

Deleting a Machine is the supported way to retire or replace a host. The command looks small, but a lot happens behind it, in a safe order.

![Delete flow in two rows. First row: you run oc delete machine and a deletionTimestamp is set. A finalizer holds the object while the controller takes over, highlighted in yellow. The controller drains the node, cordoning it and evicting pods. Second row: the instance is terminated with a cloud API call. The node object is removed and the Machine object is gone. Finally, shown as the outcome, the MachineSet replaces it by creating a new Machine.](../images/openshift-machines/1796029805532-963924283.png)

*Deleting the Machine, not the instance, keeps OpenShift in charge from start to finish.*

- **Drain first:** the machine controller cordons the node and evicts pods while honouring PodDisruptionBudgets, so workloads move before the host goes away.
- **Then terminate:** only after the drain does the controller call the cloud API to terminate the instance.
- **Then replace:** if a MachineSet owns the Machine, it notices it is one replica short and creates a new Machine. A standalone Machine with no owner is simply gone.
- **Control plane:** on clusters with an active ControlPlaneMachineSet, control plane Machines are replaced by that controller instead. Never delete control plane Machines casually.

> 💡 **The rule Samar now repeats to new joiners**
> 
> Change Machines, not instances. If you terminate an instance in the cloud console, OpenShift loses control of the story. If you delete the Machine, OpenShift drains, terminates and replaces in the right order.

---

## 7. Samar's Failed Worker, Fixed Properly

Here is the same incident handled the right way. From first command to a Ready replacement took about seven minutes.

1. **Look at Machines, not just nodes:** `oc get machines -n openshift-machine-api` showed one worker in the Failed phase.
2. **Read the reason:** the errorMessage said the instance could not be found, which matched the console termination.
3. **Confirm nothing still runs there:** `oc get machine ... -o wide` showed no node linked, so there was nothing left to drain.
4. **Delete the Machine:** `oc delete machine fleetx-4m9qd-worker-ap-south-1b-x2kpw -n openshift-machine-api`.
5. **Watch the replacement:** `oc get machines -n openshift-machine-api -w` showed a new Machine go from Provisioning to Provisioned to Running.
6. **Check the workload:** `oc get nodes` showed six Ready workers and the nine Pending pods were scheduled.

```plaintext
NAME                                    PHASE          TYPE          REGION       ZONE          AGE
fleetx-4m9qd-worker-ap-south-1b-k8vfd                                                           0s
fleetx-4m9qd-worker-ap-south-1b-k8vfd   Provisioning   m6i.2xlarge   ap-south-1   ap-south-1b   2s
fleetx-4m9qd-worker-ap-south-1b-k8vfd   Provisioned    m6i.2xlarge   ap-south-1   ap-south-1b   41s
fleetx-4m9qd-worker-ap-south-1b-k8vfd   Running        m6i.2xlarge   ap-south-1   ap-south-1b   6m12s
```

The team also wrote a one line runbook: any disk or hardware problem on a worker means `oc delete machine`, never a console click. In the next topics you will see how MachineSets and MachineHealthChecks turn even that one command into something OpenShift does on its own.

---

## 8. Common Myths

**✅ Pros**

- Reality: a Machine and a node are separate objects, linked by nodeRef and an annotation.
- Reality: deleting a Machine drains the node first, so it is the safer way to remove a host.
- Reality: a Failed Machine stays Failed and still counts as a MachineSet replica until someone deletes it.
- Reality: user provisioned and platform none clusters often have no worker Machines at all.

**❌ Cons**

- Myth: Machine is just another word for node.
- Myth: terminating the instance in the cloud console is the quickest clean removal.
- Myth: OpenShift will notice a dead instance and replace it automatically by default.
- Myth: every OpenShift cluster has Machines for every node.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Terminating instances in the cloud console | Machine goes Failed and is not replaced | Delete the Machine with oc |
| Running oc delete node to remove a worker | The instance keeps running and billing | Delete the Machine; the node goes with it |
| Editing providerSpec on a live Machine | Nothing changes on the running host | Change the MachineSet, then replace Machines |
| Looking in the default namespace | oc get machines returns nothing | Always add -n openshift-machine-api |
| Deleting several Machines at once | Too many pods evicted together | Replace one at a time and watch PDBs |

---

## 10. Interview Questions on This Topic

Machine questions are common for OpenShift admin roles, often framed as a troubleshooting story.

| Question | What a strong answer includes |
|---|---|
| What is a Machine in OpenShift? | One host described as an object in openshift-machine-api, with providerSpec and status |
| How is a Machine linked to a node? | status.nodeRef, providerID, the machine annotation on the node, nodelink controller |
| What are the Machine phases? | Provisioning, Provisioned, Running, Deleting, Failed, and what each means |
| What happens on oc delete machine? | Drain respecting PDBs, terminate instance, node removed, MachineSet replaces it |
| A worker instance was terminated in AWS. Now what? | Machine shows Failed, read errorMessage, delete the Machine, watch the replacement |

#### A weak answer and a strong one

> A Machine is the same as a node. If a node dies, we delete it and OpenShift creates a new one.

> A Machine is the Machine API object for one host. Its providerSpec is the recipe and its status links to the cloud instance and the node. When a worker instance was terminated from the AWS console, the Machine went Failed and the MachineSet kept counting it. I deleted the Machine, the controller cleaned up and the MachineSet created a new one that was Running in about six minutes.

The strong answer separates the three objects, names the fields that link them and shows the candidate has actually debugged a Failed Machine.

---

## 11. Try This Today

You can explore the Machine API for free, even without a cloud account.

- **Get a cluster:** install Red Hat OpenShift Local with a free Red Hat developer account. Run `crc setup` and `crc start` on a laptop with at least 4 CPU cores and about 11 GB of free memory.
- **Look for Machines:** run `oc get machines -A`. On OpenShift Local you will most likely see no Machines, because it is a single node with no cloud provider. Explain in one sentence why that is expected.
- **Read the schema:** if the Machine API resources are present, run `oc explain machine.spec` and `oc explain machine.status` and find providerSpec, providerID and nodeRef.
- **Write one:** copy the Machine YAML from this lesson, change it to your own region and instance type, and lint it with `yamllint`. Mark which fields the controller reads and which it writes.

---

## 12. Key Takeaways

- A Machine is one host described as an object in openshift-machine-api; providerSpec is the recipe and status shows what really exists.
- Machine, node and cloud instance are three separate things, linked by providerID, nodeRef and an annotation on the node.
- Phases run Provisioning, Provisioned, Running and Deleting; Failed is a dead end until you delete the Machine.
- Deleting the Machine drains the node, terminates the instance and lets the owning MachineSet create a replacement.
- Never terminate instances from the cloud console or delete node objects to remove a worker.
- Next up is **MachineSets**, which keep a set number of identical Machines running in each zone and are the thing you actually scale.
