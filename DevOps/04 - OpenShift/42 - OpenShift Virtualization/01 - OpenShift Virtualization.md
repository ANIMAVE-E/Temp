# OpenShift Virtualization

*OpenShift › OpenShift Virtualization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-openshift-virtualization

Yuvan looked after infrastructure at a mid size insurance company in Chennai. The new claims apps already ran as containers on OpenShift, but 140 virtual machines still sat on VMware vSphere: an old policy admin system, a few Windows Server boxes for reporting, and dozens of RHEL VMs nobody wanted to rewrite. Two platforms meant two teams, two sets of monitoring and two on call rotations.

Then the vSphere renewal quote arrived. Under the new subscription bundles it had jumped from about ₹45 lakh a year to over ₹1.8 crore. The CFO gave the team six months to find another way. Rewriting 140 VMs into containers in six months was impossible. Yuvan started looking at whether the OpenShift cluster they already paid for could simply run the VMs as they were.

![Map of this topic. At the top is OpenShift Virtualization. Below it are six parts: VMs next to pods, built on KubeVirt. How it works, virt-launcher, QEMU and KVM. Install the operator, one HyperConverged object. First VM, YAML, virtctl and console. Yuvan's 140 VMs, off vSphere in waves. And interview questions, what they really ask.](../images/openshift-openshift-virtualization/1796028495568-976576507.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OpenShift Virtualization Is

> 💡 **In one line**
> 
> OpenShift Virtualization is a Red Hat operator, built on the open source KubeVirt project, that runs full virtual machines on an OpenShift cluster as Kubernetes objects, side by side with containers, using the same nodes, networking, storage and tools.

A VM on OpenShift is described in YAML like any other resource. You can see it with `oc get vm`, give it RBAC, put it behind a Service or a Route, back it up and watch it in the same monitoring stack as your pods. Inside, it is a normal VM running its own kernel, whether that is RHEL, Windows Server or another supported guest.

KubeVirt is a CNCF project. Red Hat packages, tests and supports it as OpenShift Virtualization, and also sells an edition called Red Hat OpenShift Virtualization Engine for clusters that run only VMs.

---

## 2. Why Teams Run VMs on OpenShift

Not every app can become a container. Some need a full operating system, a licensed agent, or a vendor who only supports a VM. The question is where those VMs live.

|  | Separate hypervisor | OpenShift Virtualization | Containers only |
|---|---|---|---|
| Runs legacy VMs as they are | Yes | Yes | No, apps must be rebuilt |
| One platform for VMs and pods | No, two stacks | Yes | Yes, but no VMs |
| Managed with | Hypervisor console | oc, YAML, web console, GitOps | oc, YAML, GitOps |
| Networking | Hypervisor networks | Pod network plus extra networks via Multus | Pod network |
| Good fit | Large VM estates with no container plans | Mixed estates moving step by step | New cloud native apps |

The real win is gradual change. A VM can move to OpenShift unchanged today and be broken into containers later, one service at a time, while both talk over the same cluster network.

---

## 3. How It Works Under the Hood

OpenShift Virtualization adds a few components to the cluster. None of them replace Kubernetes; they extend it.

- **virt-api and virt-controller:** accept VirtualMachine objects and create a pod for each running VM.
- **virt-launcher:** the pod that holds one VM. Inside it, libvirt and QEMU run the guest.
- **virt-handler:** a DaemonSet agent on every node that prepares the node and starts the VM inside its launcher pod.
- **Containerized Data Importer (CDI):** imports disk images into PersistentVolumeClaims, so VM disks are ordinary PVCs.
- **KVM:** the virtualization module in the node's Linux kernel that makes the VM fast.

![Flow in two rows. First row, left to right: the VirtualMachine object you apply, then virt-controller, which creates a pod, then the virt-launcher pod, one per running VM, highlighted. Second row: virt-handler, the agent on each node, then libvirt and QEMU running inside the pod, highlighted, and finally KVM in the Linux kernel on the node.](../images/openshift-openshift-virtualization/1796028496779-140005295.png)

*A VM is a process inside a pod. That is why scheduling, networking and storage work the same as for containers.*

> **Note**
> 
> Because the VM needs KVM, worker nodes must expose hardware virtualization. On premises that means bare metal nodes. On AWS, Red Hat supports OpenShift Virtualization on bare metal instance types, the ones whose names end in metal, so plan those nodes before you start.

---

## 4. Installing the Operator

You can install from OperatorHub in the web console, or apply three objects. The namespace is always `openshift-cnv`.

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: openshift-cnv
---
apiVersion: operators.coreos.com/v1
kind: OperatorGroup
metadata:
  name: kubevirt-hyperconverged-group
  namespace: openshift-cnv
spec:
  targetNamespaces:
    - openshift-cnv
---
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: hco-operatorhub
  namespace: openshift-cnv
spec:
  source: redhat-operators
  sourceNamespace: openshift-marketplace
  name: kubevirt-hyperconverged
  channel: stable
```

*operator.yaml. The package name is kubevirt-hyperconverged from the Red Hat operators catalog.*

Once the operator is installed, you create one `HyperConverged` object. It deploys all the virtualization components with sensible defaults.

```yaml
apiVersion: hco.kubevirt.io/v1beta1
kind: HyperConverged
metadata:
  name: kubevirt-hyperconverged
  namespace: openshift-cnv
spec: {}
```

*hco.yaml. An empty spec is enough to start.*

```bash
oc apply -f operator.yaml
oc get csv -n openshift-cnv
oc apply -f hco.yaml
oc wait hyperconverged kubevirt-hyperconverged -n openshift-cnv --for=condition=Available --timeout=15m
oc get nodes -l kubevirt.io/schedulable=true
```

On an OpenShift 4.18 cluster with three bare metal workers the output looks like this; your version and node names will differ.

```plaintext
NAME                                       DISPLAY                    VERSION   REPLACES                                   PHASE
kubevirt-hyperconverged-operator.v4.18.3   OpenShift Virtualization   4.18.3    kubevirt-hyperconverged-operator.v4.18.2   Succeeded
hyperconverged.hco.kubevirt.io/kubevirt-hyperconverged condition met
NAME             STATUS   ROLES    AGE   VERSION
worker-metal-1   Ready    worker   34d   v1.31.6
worker-metal-2   Ready    worker   34d   v1.31.6
worker-metal-3   Ready    worker   34d   v1.31.6
```

---

## 5. Your First Virtual Machine

OpenShift Virtualization ships ready boot sources for common guests, such as RHEL 9, in the `openshift-virtualization-os-images` namespace. It also ships **instance types** for sizing and **preferences** for guest settings, so a VM definition stays short.

```yaml
apiVersion: kubevirt.io/v1
kind: VirtualMachine
metadata:
  name: policy-admin
  namespace: legacy-apps
spec:
  runStrategy: Always
  instancetype:
    kind: VirtualMachineClusterInstancetype
    name: u1.medium
  preference:
    kind: VirtualMachineClusterPreference
    name: rhel.9
  dataVolumeTemplates:
    - metadata:
        name: policy-admin-rootdisk
      spec:
        sourceRef:
          kind: DataSource
          name: rhel9
          namespace: openshift-virtualization-os-images
        storage:
          resources:
            requests:
              storage: 30Gi
  template:
    spec:
      domain:
        devices: {}
      volumes:
        - name: rootdisk
          dataVolume:
            name: policy-admin-rootdisk
        - name: cloudinitdisk
          cloudInitNoCloud:
            userData: |
              #cloud-config
              user: cloud-user
              ssh_authorized_keys:
                - ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIExampleKeyOnly yuvan@laptop
```

*vm.yaml. u1.medium gives 1 vCPU and 4 GiB of memory. The dataVolumeTemplate clones the RHEL 9 boot source into a new 30 GiB PVC. cloud-init adds an SSH key on first boot.*

```bash
oc apply -f vm.yaml
oc get vm,vmi -n legacy-apps
virtctl console policy-admin -n legacy-apps
virtctl ssh -i ~/.ssh/id_ed25519 cloud-user@vm/policy-admin -n legacy-apps
```

*`vm` is the definition. `vmi` is the running instance. virtctl is the VM command line tool, downloadable from the web console.*

```plaintext
NAME                                      AGE     STATUS    READY
virtualmachine.kubevirt.io/policy-admin   4m12s   Running   True

NAME                                              AGE     PHASE     IP            NODENAME         READY
virtualmachineinstance.kubevirt.io/policy-admin   3m50s   Running   10.131.2.47   worker-metal-2   True
```

- **runStrategy: Always:** keep the VM running and restart it if it stops. Halted keeps it off.
- **The IP:** the VM sits on the pod network like a pod, so a normal Service can point at it.
- **The pod:** `oc get pods -n legacy-apps` shows a pod named `virt-launcher-policy-admin` with a random suffix. Deleting that pod stops the VM.

---

## 6. Day Two: Live Migration and Moving From VMware

#### Live migration

When a node needs patching, VMs can move to another node while running. Live migration needs the VM disk on storage with the ReadWriteMany access mode, such as OpenShift Data Foundation, so both nodes can reach it.

```bash
virtctl migrate policy-admin -n legacy-apps
oc get vmim -n legacy-apps
oc get vmi policy-admin -n legacy-apps -o jsonpath='{.status.nodeName}{"\n"}'
```

```plaintext
VM policy-admin was scheduled to migrate
NAME                        PHASE       VMI
kubevirt-migrate-vm-x7k2p   Succeeded   policy-admin
worker-metal-3
```

Node drains during cluster upgrades trigger the same migration automatically for VMs whose eviction strategy allows it.

#### Bringing VMs from vSphere

The **Migration Toolkit for Virtualization** (MTV), another Red Hat operator, moves VMs from VMware vSphere, Red Hat Virtualization, OpenStack, OVA files or another OpenShift cluster. You add the source as a provider, map its networks and datastores to OpenShift networks and storage classes, and run a migration plan.

![Flow in two rows. First row, left to right: the vSphere provider with source VMs listed, then the migration plan with network and storage maps, highlighted, then disk copy, cold or warm. Second row: a new VM object with disks on PVCs, then cutover, where the source VM is powered off, highlighted, and finally the VM running on OpenShift with the same OS and the same app.](../images/openshift-openshift-virtualization/1796028497739-125872370.png)

*Cold migration copies disks with the VM off. Warm migration copies while it runs and keeps downtime to the final cutover.*

---

## 7. Yuvan's Migration, Step by Step

Yuvan did not move all 140 VMs at once. The team spent the first month on a pilot and then moved in waves.

1. **Platform:** added three bare metal workers to the existing cluster and OpenShift Data Foundation for RWX storage.
2. **Install:** applied the operator, created the HyperConverged object and confirmed nodes were schedulable for VMs.
3. **Pilot:** migrated 5 low risk RHEL VMs with MTV using cold migration over a weekend.
4. **Test day two:** live migrated each pilot VM between nodes and ran a full cluster upgrade with VMs running.
5. **Waves:** moved the remaining VMs in batches of about 20 using warm migration, with downtime of 10 to 15 minutes each.
6. **Switch off:** kept vSphere read only for one month as a fallback, then let the licence lapse.

Five months later all 140 VMs ran on OpenShift. One on call rotation, one monitoring stack, and the claims team began splitting the policy admin VM into containers at its own pace. The yearly platform bill came in well below the vSphere quote.

> 💡 **What changed**
> 
> The VMs did not change at all; the same operating systems and apps kept running. What changed is that a VM became just another object in the cluster, so the team could manage it with the same YAML, RBAC, GitOps and upgrades they already used for containers.

---

## 8. Common Myths

**✅ Pros**

- Reality: VMs run as full guests with their own kernel under KVM, not as containers pretending to be VMs.
- Reality: Windows Server guests are supported, with VirtIO drivers for good performance.
- Reality: live migration works when VM disks are on ReadWriteMany storage.
- Reality: VMs can stay VMs forever; containerising them later is optional.

**❌ Cons**

- Myth: OpenShift Virtualization squeezes VMs into containers and loses features.
- Myth: only Linux guests can run on OpenShift Virtualization.
- Myth: VMs on Kubernetes cannot move between nodes without downtime.
- Myth: you must rewrite every VM into containers within a year.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using normal cloud instances as VM nodes | VMs fail to schedule because KVM is not available | Use bare metal nodes or bare metal instance types |
| ReadWriteOnce disks for VMs that must move | Live migration is refused, upgrades stall on drains | Use RWX storage such as OpenShift Data Foundation |
| Deleting the virt-launcher pod to restart | The VM is hard stopped like pulling the power cable | Use virtctl restart or set the runStrategy |
| Migrating every VM in one weekend | One bad mapping breaks many apps at once | Pilot a few, then move in waves |
| Ignoring node capacity for VM memory | VMs stay Pending or crowd out pods | Plan memory per node and use instance types |

---

## 10. Interview Questions on This Topic

With many companies rethinking their hypervisor spend, this topic now comes up often in platform interviews.

| Question | What a strong answer includes |
|---|---|
| What is OpenShift Virtualization? | Operator built on KubeVirt that runs VMs as Kubernetes objects next to pods |
| How does a VM actually run? | virt-launcher pod per VM, libvirt and QEMU inside, KVM on the node |
| What is the difference between vm and vmi? | vm is the definition and desired state; vmi is the running instance |
| What does live migration need? | RWX storage for disks, enough capacity on the target node, a migratable VM |
| How would you move VMs off vSphere? | MTV providers, network and storage maps, cold or warm plans, pilot then waves |

#### A weak answer and a strong one

> OpenShift Virtualization lets you run VMs in containers so you do not need VMware.

> It is a Red Hat operator built on KubeVirt. Each running VM lives in a virt-launcher pod where QEMU runs the guest with KVM on a bare metal node, and the disk is a PVC created by CDI. I install it with the kubevirt-hyperconverged Subscription and a HyperConverged object, use RWX storage so VMs can live migrate during upgrades, and use MTV with a pilot and warm migration waves to move VMs from vSphere.

The strong answer explains the mechanism, names the real objects and shows a sensible migration plan. That tells the interviewer the candidate understands both the platform and the risk.

---

## 11. Try This Today

You can try KubeVirt for free on your own laptop, as long as it supports hardware virtualization.

- **Local cluster:** on a Linux machine, create a kind or minikube cluster and install upstream KubeVirt from its quickstart guide.
- **Run a VM:** apply a small VM using a public container disk such as the Cirros or Fedora image from the KubeVirt docs.
- **Use virtctl:** install virtctl, then run `virtctl console` and `virtctl stop` and watch `kubectl get vm,vmi` change.
- **Find the pod:** run `kubectl get pods` and spot the virt-launcher pod for your VM, then explain to yourself what runs inside it.

---

## 12. Key Takeaways

- OpenShift Virtualization runs full VMs on OpenShift as Kubernetes objects, built on the KubeVirt project.
- Each running VM lives in a virt-launcher pod where libvirt and QEMU use KVM on the node.
- Install it with the kubevirt-hyperconverged Subscription in openshift-cnv and one HyperConverged object.
- Instance types, preferences and boot sources keep VM YAML short; virtctl handles console, SSH and migration.
- Live migration needs RWX storage, and MTV moves VMs from vSphere and other platforms in planned waves.
- Next up is **Virtual Machines**, which goes deeper into creating, sizing, starting and managing VMs day to day.
