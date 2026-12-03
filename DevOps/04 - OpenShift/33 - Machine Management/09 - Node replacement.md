# Node replacement

*OpenShift › Machine Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-node-replacement

Aadhya was the only SRE on the platform team of a logistics startup in Hyderabad. Their route planning service ran on a self managed OpenShift 4.15 cluster on Azure in the Central India region, with nine Standard_D4s_v3 workers spread across three zones. One Tuesday a worker started throwing disk errors and its pods kept crashing. Aadhya did what felt natural: drained it, opened the Azure portal and deleted the virtual machine.

The node vanished from `oc get nodes` and the alerts went quiet. What nobody noticed was that the Machine object in OpenShift moved to a *Failed* phase, and its MachineSet still counted it as one of its three replicas. No replacement was ever built. For three days the cluster ran on eight workers, and on Friday evening, when 4,000 delivery routes were planned at once, 11 pods sat Pending for 35 minutes. A two word command would have done the whole job properly on Tuesday.

![Map of this topic. At the top is Node replacement. Below it are six parts in two rows of three. First row: delete the Machine, the normal way. What happens inside, drain, cloud and new node. Rolling a new size, one machine at a time. Second row: clusters without the Machine API, drain, delete and CSRs. Aadhya's lost worker, a quiet capacity leak. And interview questions, what they really ask.](../images/openshift-node-replacement/1796029906848-693484440.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Node Replacement Means

> 💡 **In one line**
> 
> Node replacement in OpenShift is removing a broken or outdated node and bringing up a fresh one in its place, and on clusters with the Machine API the safe way to do it is to delete the Machine object, so OpenShift drains the node, removes the cloud instance and lets the MachineSet build a new one.

Nodes in OpenShift are cattle, not pets. Red Hat Enterprise Linux CoreOS is configured by the Machine Config Operator, so a new worker comes up with the same configuration as the old one. That means you rarely repair a sick worker by hand. You replace it.

You replace nodes for many reasons: hardware or disk faults, a kernel that keeps hanging, a move to a bigger instance size, a zone change, or a node that drifted after someone changed files on it directly. The method depends on one question: is the node backed by a Machine object or not?

> Do not delete the server under OpenShift. Ask OpenShift to delete it for you.

---

## 2. The Ways to Replace a Node

| Method | When to use it | What OpenShift does for you |
|---|---|---|
| oc delete machine | Any worker built by a MachineSet | Drain, delete instance, delete node, build a replacement |
| Scale down with delete-machine annotation | Shrinking a pool and choosing which node goes | Removes the annotated Machine first |
| MachineHealthCheck | Automatic replacement of unhealthy workers | Deletes Machines that fail health conditions |
| Manual drain and delete node | User provisioned or bare metal workers with no Machine | Nothing; you add the new host and approve CSRs |
| ControlPlaneMachineSet | Control plane nodes on supported platforms | Replaces control plane machines one at a time, keeping etcd healthy |

This lesson focuses on workers. Control plane replacement involves etcd membership and has its own careful procedure, so treat it as a separate task.

![Decision for replacing a node, from top to bottom. It starts with a node that must go because it is broken or outdated. The first check, in yellow, is whether it is a control plane node with an etcd member inside. If yes, use the ControlPlaneMachineSet, which has its own careful procedure, shown in grey. If no, the next check, in yellow, is whether it is backed by a Machine, found with oc get machines. If yes, delete the Machine and the replacement is automatic, shown as the outcome. If no, take the manual path: drain, delete, add a new host and approve its certificates.](../images/openshift-node-replacement/1796029913998-83257440.png)

*Two questions decide which replacement method you use.*

---

## 3. Finding the Machine Behind a Node

Every Machine API node carries an annotation that names its Machine. The fastest way to see the pairing is the wide output of `oc get machines`. The output below is from Aadhya's 4.15 cluster on Azure; your names carry your own infrastructure ID.

```bash
oc get machines -n openshift-machine-api -o custom-columns=NAME:.metadata.name,PHASE:.status.phase,TYPE:.spec.providerSpec.value.vmSize,NODE:.status.nodeRef.name
```

*Custom columns keep the view narrow. The default wide output also shows the node, plus the cloud provider ID.*

```plaintext
NAME                                    PHASE     TYPE              NODE
prod-4kq9z-master-0                     Running   Standard_D8s_v3   prod-4kq9z-master-0
prod-4kq9z-worker-centralindia1-9dx2v   Running   Standard_D4s_v3   prod-4kq9z-worker-centralindia1-9dx2v
prod-4kq9z-worker-centralindia2-6wp8l   Failed    Standard_D4s_v3   <none>
prod-4kq9z-worker-centralindia2-tq5mr   Running   Standard_D4s_v3   prod-4kq9z-worker-centralindia2-tq5mr
```

*Trimmed to four rows. The Failed Machine with no node is Aadhya's lost worker.*

```bash
oc get node prod-4kq9z-worker-centralindia2-tq5mr -o jsonpath='{.metadata.annotations.machine\.openshift\.io/machine}{"\n"}'
```

```plaintext
openshift-machine-api/prod-4kq9z-worker-centralindia2-tq5mr
```

> **Note**
> 
> A Machine in the Failed phase still counts toward its MachineSet's replicas. Deleting the cloud VM behind OpenShift's back is exactly how you create one.

---

## 4. Replacing a Worker by Deleting Its Machine

This is the standard method, and it is shorter than people expect.

```bash
oc delete machine prod-4kq9z-worker-centralindia2-6wp8l -n openshift-machine-api --wait=false
oc get machines -n openshift-machine-api -w
```

```plaintext
machine.machine.openshift.io "prod-4kq9z-worker-centralindia2-6wp8l" deleted
prod-4kq9z-worker-centralindia2-6wp8l   Deleting       Standard_D4s_v3   centralindia   2      301d
prod-4kq9z-worker-centralindia2-tq5mr   Running        Standard_D4s_v3   centralindia   2      301d
prod-4kq9z-worker-centralindia2-zr8hd   Provisioning                                            4s
prod-4kq9z-worker-centralindia2-zr8hd   Provisioned    Standard_D4s_v3   centralindia   2      52s
prod-4kq9z-worker-centralindia2-zr8hd   Running        Standard_D4s_v3   centralindia   2      5m41s
```

![Machine deletion flow in two rows. First row: oc delete machine starts the deletion, in yellow. The node is cordoned and drained, with PodDisruptionBudgets respected. The cloud instance is removed and the VM is deleted. Second row: the Node object is gone and the Machine is finalised. The MachineSet, in yellow, sees it is short and creates a new Machine. The new node becomes Ready and pods can land, shown as the final outcome.](../images/openshift-node-replacement/1796029912767-639193656.png)

*One delete starts the whole chain, and the MachineSet closes the gap on its own.*

- **Drain first:** for a healthy node the machine controller cordons it and evicts pods through the eviction API, so PodDisruptionBudgets are honoured. A PDB with no room will hold the deletion until it allows an eviction.
- **Cloud cleanup:** the provider deletes the VM, its OS disk and its network interface, so nothing is left billing.
- **Node removal:** the Node object goes away with the Machine, so `oc get nodes` stays honest.
- **Replacement:** the MachineSet sees fewer Machines than `replicas` and creates a new one from its template, in the same zone.

If the node is already dead, the drain cannot reach the kubelet. The machine controller still proceeds after the node has been unreachable long enough, and the pods are recreated elsewhere by their controllers.

---

## 5. Choosing Which Node Leaves When You Scale Down

Sometimes you want one less worker, not a replacement. Scaling a MachineSet down removes a Machine chosen by its `deletePolicy`, which is `Random` by default and can be `Oldest` or `Newest`. To pick the exact node yourself, annotate its Machine first.

```bash
oc annotate machine prod-4kq9z-worker-centralindia3-p2k7c -n openshift-machine-api machine.openshift.io/delete-machine=true
oc scale machineset prod-4kq9z-worker-centralindia3 -n openshift-machine-api --replicas=2
```

```plaintext
machine.machine.openshift.io/prod-4kq9z-worker-centralindia3-p2k7c annotated
machineset.machine.openshift.io/prod-4kq9z-worker-centralindia3 scaled
```

---

## 6. Rolling Workers to a New Size

Aadhya's second job was moving all nine workers from Standard_D4s_v3 to Standard_D8s_v5. Editing a MachineSet template changes only Machines created after the edit. Existing workers keep their old size until you replace them, so the rollout is yours to drive.

```bash
oc patch machineset prod-4kq9z-worker-centralindia1 -n openshift-machine-api --type=merge -p '{"spec":{"template":{"spec":{"providerSpec":{"value":{"vmSize":"Standard_D8s_v5"}}}}}}'
oc get machineset prod-4kq9z-worker-centralindia1 -n openshift-machine-api -o jsonpath='{.spec.template.spec.providerSpec.value.vmSize}{"\n"}'
```

*On Azure the size lives in providerSpec.value.vmSize. On AWS the same idea uses instanceType, and on GCP machineType.*

```plaintext
machineset.machine.openshift.io/prod-4kq9z-worker-centralindia1 patched
Standard_D8s_v5
```

1. **Patch** the MachineSet for one zone with the new size.
2. **Surge first:** scale that MachineSet up by one so capacity never drops during the change.
3. **Wait** for the new node to be Ready with `oc get nodes -l node-role.kubernetes.io/worker`.
4. **Delete one old Machine** and wait for its pods to settle on other nodes.
5. **Repeat** until every Machine in that zone runs the new size, then scale back to the original count.
6. **Move to the next zone** only when the first one is clean.

> 💡 **What changed**
> 
> Aadhya stopped touching VMs in the Azure portal. The Failed Machine was deleted with one command, the MachineSet built a fresh worker in seven minutes, and the resize was done zone by zone over one afternoon with zero Pending pods. Machine count and node count matched again, so the capacity dashboard could finally be trusted.

---

## 7. Clusters Without the Machine API

On user provisioned installs, bare metal without Machine API integration, or any worker you added by hand, there is no Machine to delete. You do the steps yourself.

```bash
oc adm cordon worker-07.ocp.example.in
oc adm drain worker-07.ocp.example.in --ignore-daemonsets --delete-emptydir-data --timeout=10m
oc delete node worker-07.ocp.example.in
```

*Cordon stops new pods, drain evicts the current ones, and delete removes the Node object once the host is shut down.*

Here is what a drain looks like on a healthy worker of an OpenShift 4.15 cluster; your pod names will differ. DaemonSet pods stay, because the DaemonSet would recreate them anyway.

```plaintext
node/worker-07.ocp.example.in cordoned
Warning: ignoring DaemonSet-managed Pods: openshift-cluster-node-tuning-operator/tuned-x8k2p, openshift-dns/dns-default-lq7hb, openshift-image-registry/node-ca-2vd9c, openshift-machine-config-operator/machine-config-daemon-n5r4t, openshift-monitoring/node-exporter-7cz6w, openshift-multus/multus-4jx9s, openshift-ovn-kubernetes/ovnkube-node-bm2tq
evicting pod route-planner/route-api-6c9d7b8f4-2mzqp
evicting pod route-planner/route-worker-58f7d9c6b-k8w4n
pod/route-worker-58f7d9c6b-k8w4n evicted
pod/route-api-6c9d7b8f4-2mzqp evicted
node/worker-07.ocp.example.in drained
```

Then boot the new host with RHCOS and the worker ignition config. It joins by sending certificate signing requests, first for its client certificate and then for its serving certificate. On these clusters you approve them.

```bash
oc get csr
oc get csr -o go-template='{{range .items}}{{if not .status}}{{.metadata.name}}{{"\n"}}{{end}}{{end}}' | xargs oc adm certificate approve
```

*The second command approves every pending CSR. Check the requestor in the first command before approving on a shared cluster.*

```plaintext
NAME        AGE   SIGNERNAME                                    REQUESTOR                                                                   REQUESTEDDURATION   CONDITION
csr-8vnps   48s   kubernetes.io/kube-apiserver-client-kubelet   system:serviceaccount:openshift-machine-config-operator:node-bootstrapper   <none>              Pending
```

---

## 8. Common Myths

**✅ Pros**

- Reality: deleting the Machine drains the node, removes the VM and builds a replacement in one step.
- Reality: a Failed Machine still counts toward replicas, so the MachineSet will not replace it on its own.
- Reality: changing the MachineSet template affects only new Machines; old ones must be replaced.
- Reality: control plane nodes need the ControlPlaneMachineSet or a documented etcd aware procedure.

**❌ Cons**

- Myth: you have to drain, delete the node and delete the VM as three manual steps.
- Myth: if the VM is gone, OpenShift will notice and fix capacity by itself.
- Myth: editing the instance type in a MachineSet resizes running workers.
- Myth: a control plane node is replaced the same way as a worker.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deleting the VM in the cloud console | Machine goes Failed and capacity is quietly lost | Delete the Machine object with oc |
| Running oc delete node on a Machine API worker | The VM keeps billing and the kubelet may register again | Delete the Machine so everything is cleaned up |
| Replacing all workers in one go | Pods have nowhere to go and the app goes down | Surge by one, then replace one Machine at a time |
| Using --disable-eviction or --force by habit | PodDisruptionBudgets are skipped and replicas drop together | Fix the PDB or scale the app, then drain normally |
| Approving every CSR without looking | An unknown host could join the cluster | Check the requestor and node name first |
| Forgetting to uncordon after a test | The node takes no new pods and looks idle | Run oc adm uncordon when the work is done |

---

## 10. Interview Questions on This Topic

Node replacement is a favourite scenario question for OpenShift administrators, because it shows whether you understand the Machine API or just Kubernetes.

| Question | What a strong answer includes |
|---|---|
| How do you replace a faulty worker? | Find its Machine, oc delete machine, the MachineSet builds a new one |
| What happens when you delete a Machine? | Cordon, drain with PDBs, delete instance and node, MachineSet replaces it |
| How do you resize workers? | Patch the MachineSet template, then replace Machines one by one with a surge |
| How is UPI different? | Manual cordon, drain, delete node, new RHCOS host, approve two CSRs |
| How do you pick which node goes on scale down? | delete-machine annotation or deletePolicy Oldest, Newest, Random |

#### A weak answer and a strong one

> I drain the node, delete it with oc delete node and then create a new VM in the cloud.

> First I check whether the node has a Machine with oc get machines -o wide. If it does, I delete the Machine; the controller drains it while respecting PDBs, removes the VM and the Node, and the MachineSet builds a replacement in the same zone. If it is a UPI node, I cordon and drain, delete the Node, boot a new RHCOS host with the worker ignition and approve its client and serving CSRs. I learned this after a teammate deleted a VM in the portal and the Failed Machine hid a missing worker for three days.

The strong answer splits the two cluster types, explains what the controller does for you, and ends with a real failure the candidate understands.

---

## 11. Try This Today

You can practise the drain side for free on OpenShift Local in about 20 minutes.

- **Start a cluster:** install OpenShift Local with a free Red Hat developer account, then run `crc setup` and `crc start`.
- **Find the node:** run `oc get nodes` and note the single node name.
- **Dry run a drain:** run `oc adm drain NODE --ignore-daemonsets --delete-emptydir-data --dry-run=client` and read which pods would be evicted. Do not run it for real on a one node cluster.
- **Cordon and back:** run `oc adm cordon NODE`, check `oc get nodes` shows SchedulingDisabled, then `oc adm uncordon NODE`.
- **Read the CSRs:** run `oc get csr` and look at the signer and requestor columns of any requests listed.

---

## 12. Key Takeaways

- On Machine API clusters, replace a worker by deleting its Machine, never its VM.
- Machine deletion drains the node, honours PDBs, removes the instance and Node, and the MachineSet builds a new one.
- A Failed Machine still counts as a replica, so out of band VM deletes cause silent capacity loss.
- Template changes affect only new Machines, so roll a new size one Machine at a time with a surge.
- Without the Machine API, cordon, drain, delete the Node, add a new RHCOS host and approve its CSRs.
- Next up is **Node lifecycle**, which follows a node from its first boot through Ready, maintenance and updates to its removal.
