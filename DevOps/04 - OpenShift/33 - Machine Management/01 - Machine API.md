# Machine API

*OpenShift › Machine Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-machine-api-2

Harsh was a platform engineer at an online fashion retailer in Noida. The storefront ran on OpenShift 4.16 on AWS in the Mumbai region, ap-south-1, with 6 worker nodes. Every year the festive sale brought about four times the normal traffic, and every year adding nodes was the same painful ritual: a ticket to the cloud team, someone launching EC2 instances by hand, copying user data, approving certificate requests and labelling nodes.

Last year it took 3 hours and 10 minutes to add 4 workers. One of them came up without the worker label, so no pods ever landed on it, and nobody noticed for two days while it cost roughly ₹35 an hour. This year the sale started at midnight on a Friday, and Harsh's manager asked a simple question: "Can we add nodes in minutes, not hours, and remove them on Monday without leaving anything behind?" The answer was already inside the cluster. It is called the Machine API.

![Map of this topic. A black header node called Machine API points to a dashed box with six parts. Machines as objects, VMs you manage with oc, in yellow. Scaling a MachineSet, one command for a new node, in yellow. The building blocks: MachineSet, Machine and MachineHealthCheck. When it fails, quotas and error messages. What runs it, the operator and controllers. And interview questions, what they really ask, in grey.](../images/openshift-machine-api-2/1796030380548-323821327.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Machine API Is

> 💡 **In one line**
> 
> The Machine API is the part of OpenShift that treats the virtual machines under your nodes as Kubernetes objects, so you create, scale, replace and delete servers with oc and YAML instead of the cloud console.

A Kubernetes **Node** only describes a kubelet that has joined the cluster. It says nothing about the EC2 instance, its subnet or its disk. The Machine API adds the missing layer: a **Machine** object describes the VM, and controllers make the real cloud match it.

It is available on installer provisioned clusters on platforms such as AWS, Azure, Google Cloud, vSphere, OpenStack, Nutanix and IBM Cloud, and on bare metal through the Bare Metal Operator. On clusters installed with `platform: none`, there is no cloud to call, so you add and remove nodes yourself. All of it lives in one namespace, `openshift-machine-api`.

Why should a cluster admin care beyond festive sales? Because the same objects power several things you will meet in this module. MachineHealthChecks replace broken nodes at 3 AM without paging anyone. The cluster autoscaler adds and removes workers based on pending pods. Infrastructure nodes for the router and monitoring are just another MachineSet with different labels. And when a node is beyond repair, replacing it is one delete command instead of a half day runbook.

---

## 2. The Building Blocks

![Object hierarchy from top to bottom. A MachineAutoscaler, which changes replicas on load, points with a dashed line to the MachineSet. The MachineSet, in yellow, keeps N machines per zone and creates Machine objects, one desired VM each. A MachineHealthCheck, which replaces unhealthy machines, points with a dashed line to the Machine. The Machine leads to a cloud instance such as an EC2 instance, an Azure VM or a vSphere VM. The instance leads to the Node, the black final box, where the kubelet joins the cluster.](../images/openshift-machine-api-2/1796030381834-27564296.png)

*The same pattern as Deployments and pods, one level lower: MachineSets own Machines, Machines become Nodes.*

| Object | API group | What it does |
|---|---|---|
| Machine | machine.openshift.io/v1beta1 | One VM: instance type, image, subnet, disk |
| MachineSet | machine.openshift.io/v1beta1 | Keeps a set number of identical Machines, usually one per zone |
| MachineHealthCheck | machine.openshift.io/v1beta1 | Deletes and replaces Machines whose nodes stay unhealthy |
| MachineAutoscaler | autoscaling.openshift.io/v1beta1 | Lets the cluster autoscaler change a MachineSet's replicas |
| ControlPlaneMachineSet | machine.openshift.io/v1 | Manages the three control plane machines as one group |

If you know Deployments, this will feel familiar. A Deployment keeps N pods running. A MachineSet keeps N machines running. Delete a pod and the Deployment makes a new one; delete a Machine and the MachineSet makes a new VM.

---

## 3. What Runs It

The `machine-api` cluster operator deploys a set of controllers. Harsh checked them first. The output below is from an OpenShift 4.16 cluster on AWS; pod name suffixes will differ.

```bash
oc get clusteroperator machine-api
oc get pods -n openshift-machine-api
```

```plaintext
NAME          VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
machine-api   4.16.19   True        False         False      214d

NAME                                                  READY   STATUS    RESTARTS   AGE
cluster-autoscaler-operator-6d4c9b7f8-x2lqm           2/2     Running   0          41d
cluster-baremetal-operator-5f7c8d9b6-kq4zs            2/2     Running   0          41d
control-plane-machine-set-operator-7b9f6c5d4-p8wnm    1/1     Running   0          41d
machine-api-controllers-6b8d7f9c5-lt7rx               7/7     Running   0          41d
machine-api-operator-5c8f9d7b6-m4hzn                  2/2     Running   0          41d
```

- **machineset-controller:** inside machine-api-controllers; creates and deletes Machine objects to match replicas.
- **machine-controller:** the cloud specific part; calls the provider API to create and terminate instances.
- **nodelink-controller:** links each Machine to its Node by matching addresses and the provider ID.
- **machine-healthcheck-controller:** watches nodes and acts on MachineHealthCheck rules.
- **cluster-machine-approver:** runs in its own namespace and approves kubelet CSRs for machines it recognises.

---

## 4. Reading Machines and MachineSets

```bash
oc get machinesets -n openshift-machine-api
oc get machines -n openshift-machine-api -o wide
```

On Harsh's cluster, before the sale, the output looked like this:

```plaintext
NAME                                 DESIRED   CURRENT   READY   AVAILABLE   AGE
shop-prod-7k2pq-worker-ap-south-1a   2         2         2       2           214d
shop-prod-7k2pq-worker-ap-south-1b   2         2         2       2           214d
shop-prod-7k2pq-worker-ap-south-1c   2         2         2       2           214d

NAME                                       PHASE     TYPE          REGION       ZONE          AGE    NODE                                         PROVIDERID                              STATE
shop-prod-7k2pq-master-0                   Running   m6i.xlarge    ap-south-1   ap-south-1a   214d   ip-10-0-12-41.ap-south-1.compute.internal    aws:///ap-south-1a/i-0f3a9c21d7b84e510   running
shop-prod-7k2pq-worker-ap-south-1a-4xk9t   Running   m6i.2xlarge   ap-south-1   ap-south-1a   96d    ip-10-0-141-22.ap-south-1.compute.internal   aws:///ap-south-1a/i-0a1b2c3d4e5f67890   running
```

The prefix `shop-prod-7k2pq` is the cluster's **infrastructure ID**, generated at install time. Every machine name, AWS tag and security group uses it. The list above is trimmed; a real one shows every machine, including all three control plane ones.

#### Inside a MachineSet

```yaml
apiVersion: machine.openshift.io/v1beta1
kind: MachineSet
metadata:
  name: shop-prod-7k2pq-worker-ap-south-1a
  namespace: openshift-machine-api
  labels:
    machine.openshift.io/cluster-api-cluster: shop-prod-7k2pq
spec:
  replicas: 2
  selector:
    matchLabels:
      machine.openshift.io/cluster-api-cluster: shop-prod-7k2pq
      machine.openshift.io/cluster-api-machineset: shop-prod-7k2pq-worker-ap-south-1a
  template:
    metadata:
      labels:
        machine.openshift.io/cluster-api-cluster: shop-prod-7k2pq
        machine.openshift.io/cluster-api-machine-role: worker
        machine.openshift.io/cluster-api-machine-type: worker
        machine.openshift.io/cluster-api-machineset: shop-prod-7k2pq-worker-ap-south-1a
    spec:
      metadata:
        labels:
          node-role.kubernetes.io/worker: ""
      providerSpec:
        value:
          apiVersion: machine.openshift.io/v1beta1
          kind: AWSMachineProviderConfig
          ami:
            id: ami-0c1b2a3d4e5f60789
          instanceType: m6i.2xlarge
          placement:
            availabilityZone: ap-south-1a
            region: ap-south-1
          subnet:
            filters:
              - name: tag:Name
                values:
                  - shop-prod-7k2pq-subnet-private-ap-south-1a
          securityGroups:
            - filters:
                - name: tag:Name
                  values:
                    - shop-prod-7k2pq-node
          iamInstanceProfile:
            id: shop-prod-7k2pq-worker-profile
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
            - name: kubernetes.io/cluster/shop-prod-7k2pq
              value: owned
```

*Trimmed from a real AWS MachineSet. Get yours with `oc get machineset NAME -n openshift-machine-api -o yaml`.*

- **selector and template labels:** tie Machines to their MachineSet, exactly like pod labels and a Deployment.
- **spec.metadata.labels:** labels put on the Node, which is why every new worker gets the worker role automatically.
- **providerSpec:** the cloud details: image, instance type, zone, subnet, security group, IAM profile and disk.
- **userDataSecret:** points to `worker-user-data`, the Ignition stub that tells the new VM where to fetch its full configuration.

---

## 5. Scaling Up: What Happens Behind One Command

```bash
oc scale machineset shop-prod-7k2pq-worker-ap-south-1a --replicas=4 -n openshift-machine-api
oc get machines -n openshift-machine-api -w
```

```plaintext
machineset.machine.openshift.io/shop-prod-7k2pq-worker-ap-south-1a scaled
NAME                                       PHASE          TYPE          REGION       ZONE          AGE
shop-prod-7k2pq-worker-ap-south-1a-8hmv2   Provisioning   m6i.2xlarge   ap-south-1   ap-south-1a   6s
shop-prod-7k2pq-worker-ap-south-1a-r2dfc   Provisioning   m6i.2xlarge   ap-south-1   ap-south-1a   6s
shop-prod-7k2pq-worker-ap-south-1a-8hmv2   Provisioned    m6i.2xlarge   ap-south-1   ap-south-1a   41s
shop-prod-7k2pq-worker-ap-south-1a-r2dfc   Provisioned    m6i.2xlarge   ap-south-1   ap-south-1a   44s
shop-prod-7k2pq-worker-ap-south-1a-8hmv2   Running        m6i.2xlarge   ap-south-1   ap-south-1a   6m12s
shop-prod-7k2pq-worker-ap-south-1a-r2dfc   Running        m6i.2xlarge   ap-south-1   ap-south-1a   6m30s
```

![Scale up flow in two rows. Top row from left to right: oc scale changes replicas from 2 to 4. The MachineSet controller creates 2 Machines. The Machine controller calls the cloud API, in yellow. Then down to the second row: the VM boots and fetches Ignition from the Machine Config Server. The machine approver signs the kubelet CSRs, in yellow. Node Ready, the black final step, where nodelink joins the Machine and the Node.](../images/openshift-machine-api-2/1796030395117-653287881.png)

*From one command to a Ready node, with no human in the loop.*

The phases tell you where a machine is. **Provisioning** means the cloud call is in progress. **Provisioned** means the instance exists but the node has not joined yet. **Running** means the node joined and is linked. **Deleting** and **Failed** mean what they say.

> 💡 **Why this beats launching VMs by hand**
> 
> Every new machine is built from the same template, joins through the same Ignition path and gets the same labels. The node that Harsh's team forgot to label last year simply cannot happen, because nobody types the label any more.

---

## 6. Scaling Down and Failed Machines

To remove a specific machine on Monday, mark it, then reduce replicas. Without the annotation, the MachineSet's `deletePolicy` chooses, and the default is Random. The other choices are Newest and Oldest.

```bash
oc annotate machine shop-prod-7k2pq-worker-ap-south-1a-4xk9t machine.openshift.io/delete-machine="true" -n openshift-machine-api
oc scale machineset shop-prod-7k2pq-worker-ap-south-1a --replicas=3 -n openshift-machine-api
```

*The machine controller drains the node first, then terminates the instance. Nothing is left behind in AWS.*

#### When a machine stays in Failed

During testing one machine in ap-south-1b went to Failed. The error message on the Machine object explained why:

```bash
oc get machine shop-prod-7k2pq-worker-ap-south-1b-zq7lp -n openshift-machine-api -o jsonpath='{.status.errorMessage}{"\n"}'
oc logs deployment/machine-api-controllers -c machine-controller -n openshift-machine-api --since=15m
```

```plaintext
error launching instance: VcpuLimitExceeded: You have requested more vCPU capacity than your current vCPU limit of 64 allows for the instance bucket that the specified instance type belongs to.
```

The account had a vCPU quota of 64 for standard instances. Harsh raised a quota increase in Service Quotas, deleted the failed Machine, and the MachineSet created a fresh one.

---

## 7. Machine API Compared With the Alternatives

|  | Machine API | Manual nodes (platform none) | Cluster API in OpenShift |
|---|---|---|---|
| Who creates the VM | machine-controller via cloud API | You, with any tool | CAPI provider controllers |
| Scaling | oc scale machineset | Create VM, boot, approve CSRs | Scale a CAPI MachineSet |
| Auto replacement | MachineHealthCheck | None built in | CAPI MachineHealthCheck |
| Autoscaling | MachineAutoscaler | Not available | Depends on release |
| Status today | Default and supported for production | Supported, all manual | Being introduced gradually; check your release notes |

> **Note**
> 
> OpenShift is moving toward the upstream Cluster API over several releases. Until your release documents it as the default for your platform, production clusters use the Machine API described here.

---

## 8. Common Myths

**✅ Pros**

- Reality: the Machine API creates and deletes real cloud instances for you.
- Reality: changing a MachineSet template affects only Machines created after the change.
- Reality: deleting the Machine, not the Node, removes the server cleanly.
- Reality: clusters with platform none have no Machine API automation.

**❌ Cons**

- Myth: OpenShift nodes are always added by hand in the cloud console.
- Myth: editing the instance type in a MachineSet resizes running nodes.
- Myth: oc delete node removes the VM and stops the cloud bill.
- Myth: every OpenShift cluster can scale with MachineSets.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deleting the Node object | The VM keeps running and billing; the kubelet may re-register | Delete or scale away the Machine |
| Editing providerSpec and waiting | Existing nodes never change | Scale up new machines, then remove old ones |
| Ignoring cloud quotas before a sale | Machines stick in Failed at the worst time | Check quotas and test a scale up early |
| Approving random CSRs during scale up | Unknown machines could join | Let the machine approver handle Machine API nodes |
| Scaling down without choosing | The Random policy removes a node you needed | Annotate with delete-machine first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the Machine API? | Machines as objects in openshift-machine-api, controllers call the cloud API |
| Machine vs Node? | Machine is the VM, Node is the joined kubelet; nodelink connects them |
| How do you add workers? | oc scale machineset, watch phases, verify nodes Ready |
| A Machine is stuck in Failed? | status.errorMessage, machine-controller logs, cloud quotas and IAM |
| Does it work on every cluster? | No; installer provisioned platforms yes, platform none no |

#### A weak answer and a strong one

> The Machine API is used for adding machines to the cluster when we need more capacity.

> The Machine API models VMs as Machine objects in openshift-machine-api. A MachineSet keeps a number of identical machines per zone, the machine controller calls the cloud API, the VM boots with Ignition, the machine approver signs its CSRs and nodelink ties the Machine to its Node. Before our festive sale I scaled three MachineSets from 2 to 4 and the nodes were Ready in about seven minutes. When one machine failed, the error message showed an AWS vCPU quota, so I raised it and deleted the failed Machine.

The strong answer explains the mechanism end to end and ends with real troubleshooting, which is what interviewers dig into next.

---

## 11. Try This Today

Full Machine API needs a cloud cluster, but you can learn the objects for free.

1. Install Red Hat OpenShift Local and run `oc get pods -n openshift-machine-api` to see which controllers are present, and notice that a single node lab has no worker MachineSets.
2. Read the API with `oc explain machineset.spec.template.spec.providerSpec` and `oc explain machine.status`.
3. Save the MachineSet YAML above to a file and validate it with `kubeconform -ignore-missing-schemas`.
4. If your company has a test cluster on a cloud, ask for read access and run `oc get machines -o wide` to match machines to nodes and instance IDs.

At 11:30 PM before the sale, Harsh scaled all three MachineSets from 2 to 4. Six new workers were Ready in about 7 minutes, every one with the right labels. On Monday morning three commands scaled them back, the instances were terminated and the cloud bill for the weekend matched the plan to the rupee.

---

## 12. Key Takeaways

- The Machine API manages the VMs under your nodes as Kubernetes objects in openshift-machine-api.
- MachineSets keep N Machines; Machines become cloud instances; instances become Nodes.
- machine-controller calls the cloud, the machine approver signs CSRs and nodelink links Machine to Node.
- Scale with oc scale machineset; scale down safely with the delete-machine annotation.
- A Failed Machine explains itself in status.errorMessage; check cloud quotas first.
- Next up is **Machines**, which looks closely at a single Machine object, its phases and its lifecycle.
