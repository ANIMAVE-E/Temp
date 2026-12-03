# Machine API

*OpenShift › OpenShift Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-machine-api

Vanya was a platform engineer at an online exam company in Hyderabad. The exam portal ran on OpenShift 4.18 on AWS in the Mumbai region, ap-south-1, with 3 control plane nodes and 6 workers spread across three zones. Most days the cluster was half idle. Then came result day for a state board, with about 1.8 lakh students expected to log in between 10 AM and noon.

The year before, the team had added workers the old way. Someone launched four EC2 instances from the AWS console, copied user data from an old instance, picked a subnet from memory and waited. Two instances landed in the wrong subnet, one never joined because its certificate requests sat unapproved, and the whole job took 2 hours and 20 minutes. The portal was slow for 35 minutes while students refreshed in panic. This year Vanya's manager wanted a plan by 6 PM the day before, and Vanya wanted one that took minutes, not hours.

![Map of this topic. A black header node called Machine API points to a dashed box with six parts in two rows of three. What it is, servers as cluster objects, in yellow. Scaling workers, oc scale machineset, in yellow. Who does the work, the controller pods. Removing nodes safely, drain first then delete. Inside a MachineSet, the providerSpec. And interview questions, what they really ask, in grey.](../images/openshift-machine-api/1796032806729-87675618.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Machine API Is

> 💡 **In one line**
> 
> The Machine API is the OpenShift component that describes the servers under your nodes as Kubernetes objects called Machines and MachineSets, so you add, replace and remove worker VMs with oc and YAML while controllers make the real cloud match.

A Kubernetes **Node** object only appears after a kubelet has joined. It cannot create a server, and it does not know which subnet or instance type the server should use. The Machine API fills that gap. A **Machine** is the desired server, a **MachineSet** keeps a number of identical Machines, and controllers call the cloud provider to create or delete the real instances.

It works on installer provisioned clusters on AWS, Azure, Google Cloud, vSphere, OpenStack, Nutanix and IBM Cloud, and on bare metal through the Bare Metal Operator. On a cluster installed with `platform: none` there is no API to call, so MachineSets do not exist and nodes are added by hand. In recent releases the Machine API is also an optional cluster capability called `MachineAPI`, so a cluster installed without it has none of these resources.

| Object | API version | What it represents |
|---|---|---|
| Machine | machine.openshift.io/v1beta1 | One server: instance type, image, zone, subnet, disk |
| MachineSet | machine.openshift.io/v1beta1 | N identical Machines, usually one MachineSet per zone |
| MachineHealthCheck | machine.openshift.io/v1beta1 | Rules for replacing a Machine whose node stays unhealthy |
| MachineAutoscaler | autoscaling.openshift.io/v1beta1 | Lets the cluster autoscaler change a MachineSet's replicas |
| ControlPlaneMachineSet | machine.openshift.io/v1 | The three control plane Machines, managed as one group |

Upstream Kubernetes has a similar project called Cluster API. OpenShift's Machine API grew out of an early version of it, which is why the labels still start with `machine.openshift.io/cluster-api-`.

---

## 2. Who Does the Work

Everything lives in the `openshift-machine-api` namespace. The **machine-api-operator** deploys the controllers and reports health through the `machine-api` ClusterOperator. The real work happens in the **machine-api-controllers** pod, which runs several controllers side by side.

![Components of the Machine API from top to bottom. The machine-api-operator, which reports the ClusterOperator machine-api, deploys the machine-api-controllers pod, highlighted in yellow, which holds several controllers. Inside a dashed box are four controllers in two rows: the machineset-controller keeps the replica count, the machine-controller calls the cloud API in yellow, the nodelink-controller links a Machine to its Node, and the machine-healthcheck controller replaces broken machines. At the bottom, in black, is the cloud provider API such as EC2, Azure, GCE or vSphere.](../images/openshift-machine-api/1796032807533-882347009.png)

*Only the machine controller talks to the cloud. The rest work purely with Kubernetes objects.*

- **machineset-controller:** compares a MachineSet's `replicas` with the Machines it owns and creates or deletes Machines, exactly like a ReplicaSet does for pods.
- **machine-controller:** the platform specific part. On AWS it calls EC2 to launch and terminate instances; on vSphere it clones a template VM.
- **nodelink-controller:** matches a new Node to its Machine using the provider ID and IP addresses, then writes `status.nodeRef` on the Machine.
- **machine-healthcheck controller:** watches MachineHealthCheck rules and deletes Machines whose nodes stay NotReady too long, so the MachineSet replaces them.

These are the pods on Vanya's cluster. The output is from an OpenShift 4.18 cluster on AWS; names and ages on yours will differ.

```bash
oc get pods -n openshift-machine-api
oc get clusteroperator machine-api
```

```plaintext
NAME                                           READY   STATUS    RESTARTS   AGE
cluster-autoscaler-operator-6c9f7d8b5-qk2lm    2/2     Running   0          12d
cluster-baremetal-operator-7b8d4c9f6-x8wzt     2/2     Running   0          12d
control-plane-machine-set-operator-5d7f-rr4n   1/1     Running   0          12d
machine-api-controllers-84f6b9c7d4-hm9vp       7/7     Running   0          12d
machine-api-operator-6f5c8d7b49-2zjxc          2/2     Running   0          12d

NAME          VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
machine-api   4.18.14   True        False         False      12d
```

---

## 3. Reading Machines and MachineSets

Three commands tell you almost everything. Run them before you touch anything. The outputs below come from the same cluster.

#### How many workers does each zone want?

```bash
oc get machinesets -n openshift-machine-api
```

```plaintext
NAME                                  DESIRED   CURRENT   READY   AVAILABLE   AGE
exams-4r9tq-worker-ap-south-1a        2         2         2       2           214d
exams-4r9tq-worker-ap-south-1b        2         2         2       2           214d
exams-4r9tq-worker-ap-south-1c        2         2         2       2           214d
```

The prefix `exams-4r9tq` is the **infrastructure ID**, the cluster name plus a random suffix the installer added. It appears in every Machine name and in the AWS tags. You can print it with `oc get infrastructure cluster -o jsonpath='{.status.infrastructureName}'`.

#### Which servers exist and what state are they in?

```bash
oc get machines -n openshift-machine-api
```

```plaintext
NAME                                     PHASE     TYPE          REGION       ZONE          AGE
exams-4r9tq-master-0                     Running   m6i.2xlarge   ap-south-1   ap-south-1a   214d
exams-4r9tq-master-1                     Running   m6i.2xlarge   ap-south-1   ap-south-1b   214d
exams-4r9tq-master-2                     Running   m6i.2xlarge   ap-south-1   ap-south-1c   214d
exams-4r9tq-worker-ap-south-1a-8xk2d     Running   m6i.xlarge    ap-south-1   ap-south-1a   214d
exams-4r9tq-worker-ap-south-1a-q7mzt     Running   m6i.xlarge    ap-south-1   ap-south-1a   96d
```

A Machine moves through phases: **Provisioning** while the cloud call is made, **Provisioned** once the instance exists, **Running** once its node has joined, **Deleting** while it is drained and terminated, and **Failed** when something is wrong that a retry will not fix, such as a bad instance type.

#### Which node belongs to which Machine?

```bash
oc get machine exams-4r9tq-worker-ap-south-1a-8xk2d -n openshift-machine-api \
  -o jsonpath='{.status.nodeRef.name}{"\n"}{.spec.providerID}{"\n"}'
```

*The nodeRef is the Kubernetes Node. The providerID is the real EC2 instance.*

```plaintext
ip-10-0-34-121.ap-south-1.compute.internal
aws:///ap-south-1a/i-0a7c3e9d41b26f58e
```

> **Note**
> 
> When a Machine is stuck in Provisioning or Failed, run `oc describe machine NAME -n openshift-machine-api` and read `status.errorMessage` and the events. Cloud quota limits, a missing subnet or a wrong AMI show up there in plain words.

---

## 4. Inside a MachineSet

A MachineSet is a template for servers. The part that matters most is `providerSpec`, which holds the cloud details. This is a trimmed version of one of Vanya's MachineSets on AWS.

```yaml
apiVersion: machine.openshift.io/v1beta1
kind: MachineSet
metadata:
  name: exams-4r9tq-worker-ap-south-1a
  namespace: openshift-machine-api
  labels:
    machine.openshift.io/cluster-api-cluster: exams-4r9tq
spec:
  replicas: 2
  deletePolicy: Oldest
  selector:
    matchLabels:
      machine.openshift.io/cluster-api-cluster: exams-4r9tq
      machine.openshift.io/cluster-api-machineset: exams-4r9tq-worker-ap-south-1a
  template:
    metadata:
      labels:
        machine.openshift.io/cluster-api-cluster: exams-4r9tq
        machine.openshift.io/cluster-api-machine-role: worker
        machine.openshift.io/cluster-api-machine-type: worker
        machine.openshift.io/cluster-api-machineset: exams-4r9tq-worker-ap-south-1a
    spec:
      metadata:
        labels:
          node-role.kubernetes.io/worker: ""
      providerSpec:
        value:
          apiVersion: machine.openshift.io/v1beta1
          kind: AWSMachineProviderConfig
          instanceType: m6i.xlarge
          ami:
            id: ami-0c6f8e2d4b91a37e5
          placement:
            region: ap-south-1
            availabilityZone: ap-south-1a
          subnet:
            filters:
              - name: tag:Name
                values:
                  - exams-4r9tq-subnet-private-ap-south-1a
          securityGroups:
            - filters:
                - name: tag:Name
                  values:
                    - exams-4r9tq-node
          iamInstanceProfile:
            id: exams-4r9tq-worker-profile
          blockDevices:
            - ebs:
                volumeSize: 120
                volumeType: gp3
                encrypted: true
          userDataSecret:
            name: worker-user-data
          credentialsSecret:
            name: aws-cloud-credentials
          tags:
            - name: kubernetes.io/cluster/exams-4r9tq
              value: owned
```

*A trimmed AWS MachineSet. Real ones carry a few more fields that the installer fills in.*

- **selector and template labels:** must match, or the MachineSet will not own the Machines it creates. The `cluster-api-machineset` label ties each Machine to its parent.
- **spec.template.spec.metadata.labels:** labels copied onto the Node. This is how infra nodes or GPU nodes get their own role label.
- **instanceType, ami, placement, subnet:** where and what to launch. One MachineSet per zone keeps the spread even.
- **userDataSecret:** points to a secret holding a small Ignition stub. The new server uses it to fetch its full configuration from the Machine Config Server on port 22623.
- **deletePolicy:** which Machine goes first on scale down: `Random` (the default), `Newest` or `Oldest`.

Changing the template, for example the instance type, only affects Machines created afterwards. Existing servers keep their old size until they are replaced.

---

## 5. How a New Worker Joins

When `replicas` goes up, a chain of small steps runs without anyone logging in to the cloud console.

1. The machineset-controller sees fewer Machines than `replicas` and creates a new Machine from the template.
2. The machine-controller calls the cloud API, for example EC2 RunInstances, with the image, subnet and user data. The Machine goes to Provisioning, then Provisioned.
3. The server boots Red Hat Enterprise Linux CoreOS, reads the Ignition stub and fetches its full config from the Machine Config Server.
4. The kubelet starts and sends certificate signing requests. The **cluster-machine-approver** checks that a matching Machine exists and approves them.
5. The Node becomes Ready, the nodelink-controller writes the nodeRef, and the Machine shows Running.

The CSR check is the step that broke Vanya's manual approach last year. A hand launched server has no Machine object, so the approver will not sign its requests and someone has to approve them manually. You can see the automatic approvals right after a scale up.

```bash
oc get csr --sort-by=.metadata.creationTimestamp | tail -2
```

```plaintext
csr-8h2kq   4m10s   kubernetes.io/kube-apiserver-client-kubelet   system:serviceaccount:openshift-machine-config-operator:node-bootstrapper   <none>   Approved,Issued
csr-p9t4x   3m52s   kubernetes.io/kubelet-serving                 system:node:ip-10-0-41-87.ap-south-1.compute.internal                      <none>   Approved,Issued
```

---

## 6. Removing Nodes Safely

Scaling down is where people lose data or money. The Machine API handles it in a fixed order, so pods are moved before the server disappears.

![Scale down flow in two rows. First row from left to right: oc scale changes replicas from 3 down to 2. The MachineSet picks a Machine by annotation or policy, in yellow. The node is cordoned and drained so pods move away. Second row: the instance is terminated with a cloud API call. The node is removed and the Machine deleted, in yellow. The final outcome in black is a smaller cluster with no orphan VMs.](../images/openshift-machine-api/1796032808188-107959261.png)

*The node is drained before the server is terminated, so running pods get a chance to move.*

To choose exactly which server goes, annotate its Machine first and then scale down. Without the annotation, the `deletePolicy` decides.

```bash
oc annotate machine exams-4r9tq-worker-ap-south-1a-v6dkp \
  machine.openshift.io/delete-machine=true -n openshift-machine-api
oc scale machineset exams-4r9tq-worker-ap-south-1a --replicas=2 -n openshift-machine-api
```

*The annotated Machine is deleted first, whatever the delete policy says.*

```plaintext
machine.machine.openshift.io/exams-4r9tq-worker-ap-south-1a-v6dkp annotated
machineset.machine.openshift.io/exams-4r9tq-worker-ap-south-1a scaled
```

| You want to | Do this | Avoid this |
|---|---|---|
| Add workers in a zone | oc scale machineset with more replicas | Launching instances from the cloud console |
| Remove one specific worker | Annotate the Machine, then scale down | oc delete node on its own |
| Replace a broken worker | oc delete machine; the MachineSet makes a new one | Terminating the instance in the console |
| Change instance size | Edit the template, then replace Machines one by one | Editing the providerSpec of a running Machine |
| Add a new kind of node | Copy a MachineSet, change labels and providerSpec | Reusing a MachineSet name or its selector |

A drain respects PodDisruptionBudgets. If a PDB allows zero disruptions, the Machine stays in Deleting until that changes, which is the correct and safe behaviour.

---

## 7. Vanya's Result Day, Done Properly

The plan Vanya sent at 5:30 PM fitted on one screen.

1. **Check health:** `oc get co machine-api` shows Available True and Degraded False.
2. **Check quota:** confirm in the AWS Service Quotas page that the vCPU limit for on demand instances has room for four more m6i.xlarge servers.
3. **Scale at 8 AM:** raise zones 1a and 1b from 2 to 4 replicas each with `oc scale machineset`.
4. **Watch:** `oc get machines -n openshift-machine-api -w` until all four show Running, then `oc get nodes -l node-role.kubernetes.io/worker`.
5. **Scale back at 4 PM:** return both MachineSets to 2 replicas and let the drains move pods back.

```bash
for z in a b; do
  oc scale machineset "exams-4r9tq-worker-ap-south-1${z}" --replicas=4 -n openshift-machine-api
done
oc get machinesets -n openshift-machine-api
```

*The same command for two zones, in a small loop.*

```plaintext
machineset.machine.openshift.io/exams-4r9tq-worker-ap-south-1a scaled
machineset.machine.openshift.io/exams-4r9tq-worker-ap-south-1b scaled
NAME                                  DESIRED   CURRENT   READY   AVAILABLE   AGE
exams-4r9tq-worker-ap-south-1a        4         4         2       2           214d
exams-4r9tq-worker-ap-south-1b        4         4         2       2           214d
exams-4r9tq-worker-ap-south-1c        2         2         2       2           214d
```

Nine minutes later READY showed 4 in both zones. The portal handled the morning rush without a single slow page, and at 4 PM the four extra servers were drained and terminated. They had cost a few hundred rupees for the day instead of running idle for weeks.

> 💡 **What changed**
> 
> Vanya used the same AWS account and the same instance types as last year. The difference was asking the cluster for servers instead of asking the cloud console. The Machine API knew the subnet, the image, the labels and the certificates, so nothing was typed from memory.

---

## 8. Common Myths

**✅ Pros**

- Reality: the Machine API works with your cloud account, it just calls the same APIs you would call by hand.
- Reality: on platform none or many user provisioned clusters there are no MachineSets, and nodes are added manually.
- Reality: template changes reach only new Machines; existing servers must be replaced to pick them up.
- Reality: scaling down drains the node first and respects PodDisruptionBudgets.

**❌ Cons**

- Myth: the Machine API is a separate paid add on that replaces your cloud console.
- Myth: every OpenShift cluster can scale workers with oc scale machineset.
- Myth: editing a MachineSet resizes the servers that are already running.
- Myth: scaling a MachineSet down kills pods instantly with no warning.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running oc delete node to remove a worker | The instance keeps running and billing; the kubelet may even register again | Delete the Machine or scale the MachineSet down |
| Terminating an instance in the cloud console | The Machine goes Failed and nothing replaces it without a health check | oc delete machine and let the MachineSet recreate it |
| Copying a MachineSet but keeping the old selector | Two MachineSets fight over the same Machines | Change the name, the machineset label and the selector together |
| Scaling up without checking cloud quotas | Machines sit in Provisioning or Failed with a quota error | Check vCPU quotas before big events |
| Expecting the template change to resize servers | Old Machines keep the old instance type | Replace Machines one at a time after the edit |

---

## 10. Interview Questions on This Topic

OpenShift admin interviews almost always ask how nodes are added and removed, and the Machine API is the expected answer.

| Question | What a strong answer includes |
|---|---|
| What is the Machine API? | Machines and MachineSets as objects, controllers calling the cloud, openshift-machine-api namespace |
| Machine versus Node? | Machine is the server, Node is the joined kubelet, nodelink connects them |
| How do you add a worker? | oc scale machineset, watch phases, CSRs auto approved by the machine approver |
| How do you remove a specific node? | delete-machine annotation then scale down, drain and PDBs |
| When is there no Machine API? | platform none and user provisioned installs, or the MachineAPI capability disabled |

#### A weak answer and a strong one

> The Machine API is used to create machines in OpenShift. We use it to scale the cluster.

> The Machine API models servers as Machine objects, grouped into MachineSets, usually one per zone. The machine controller calls the cloud API, the server boots with an Ignition stub, the machine approver signs its CSRs and nodelink ties the Node back to the Machine. On result day I scaled two MachineSets from 2 to 4, all four nodes were Ready in nine minutes, and I annotated Machines before scaling back so the right ones were drained.

The strong answer separates Machine from Node, walks through the join flow and ends with a real scale up and scale down, which shows the candidate has done it under pressure.

---

## 11. Try This Today

A full Machine API lab needs a cloud cluster, but you can learn the objects for free in about 30 minutes.

- **Get a cluster:** install OpenShift Local with a free Red Hat developer account, or use any test cluster at work with read access.
- **Explore the API:** run `oc api-resources | grep machine.openshift.io` and `oc explain machineset.spec.template.spec` to read every field.
- **Look for MachineSets:** run `oc get machinesets -n openshift-machine-api`. On a single node local cluster you will most likely see none, and now you know why: there is no cloud API to call.
- **Write one:** save the MachineSet YAML from section 4 to a file, change the zone to `ap-south-1c` and fix the name, selector and labels to match. Check it with `yamllint`.

---

## 12. Key Takeaways

- The Machine API turns servers into Machine and MachineSet objects in the openshift-machine-api namespace.
- Only the machine controller talks to the cloud; the MachineSet, nodelink and health check controllers work with Kubernetes objects.
- A new server boots with an Ignition stub, and the machine approver signs its CSRs because a Machine exists for it.
- Scale down drains the node first; use the delete-machine annotation or deletePolicy to choose which server goes.
- Platform none and many user provisioned clusters have no MachineSets, so nodes are managed by hand there.
- Next up is **Cluster Operators**, which explains the operators like machine-api that run every part of the platform and how to read their health.
