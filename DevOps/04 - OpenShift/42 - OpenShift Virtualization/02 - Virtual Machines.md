# Virtual Machines

*OpenShift › OpenShift Virtualization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-virtual-machines

Esha was the platform engineer at a logistics company in Pune that ran 60 virtual machines on an old hypervisor cluster and about 140 microservices on OpenShift. The hypervisor licence renewal quote had just come in at ₹38 lakh for the year, and the CTO asked a simple question: why are we paying for two platforms? Most of the VMs were easy to retire. One was not. The billing database ran PostgreSQL on a RHEL 9 VM with a vendor agent that the finance team refused to containerise.

So Esha created that VM on OpenShift Virtualization. Two things went wrong in the first week. During a planned maintenance window Esha ran `sudo shutdown -h now` inside the guest, and 20 seconds later the VM was booting again, right in the middle of a disk check. Then during a cluster upgrade, one worker node refused to drain for 45 minutes because the VM could not move anywhere. Both problems came from not understanding how a VM object really behaves on OpenShift. This lesson fixes that.

![Map of this topic. At the top is Virtual Machines. Below it are six parts: the VM object, desired state in YAML. runStrategy, who restarts the VM. How it runs, the virt-launcher pod and QEMU. Daily operations, virtctl start, console and ssh. Your first VM, instance type and preference. And interview questions, what they really ask.](../images/openshift-virtual-machines/1796028129380-631712898.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Virtual Machine Is on OpenShift

> 💡 **In one line**
> 
> On OpenShift Virtualization, a virtual machine is a Kubernetes custom resource of kind `VirtualMachine` that describes a full guest operating system, and the cluster runs it as a QEMU/KVM process inside a normal pod on a worker node.

OpenShift Virtualization is built on the open source **KubeVirt** project. It adds new API types to the cluster, so a VM is managed with the same `oc` commands, RBAC, namespaces, labels and GitOps tools as a Deployment. You do not log in to a separate hypervisor console. The VM lives in a project, next to the containers that talk to it.

Two objects matter most and beginners mix them up all the time.

- **VirtualMachine (VM):** the long lived definition. It holds the CPU and memory sizing, disks, networks and the `runStrategy`. It exists even when the VM is switched off, just like a Deployment exists with zero replicas.
- **VirtualMachineInstance (VMI):** the running copy. It is created when the VM starts and deleted when it stops. If there is no VMI, nothing is running.

> The VM is the promise. The VMI is the running process that keeps it.

---

## 2. How a VM Actually Runs

When you apply a VirtualMachine, several KubeVirt components work together. They all run in the `openshift-cnv` namespace once the OpenShift Virtualization Operator is installed.

![Flow from top to bottom: the VirtualMachine object is applied with oc apply as desired state. virt-controller, highlighted in yellow, creates the VMI and a pod. The virt-launcher pod is scheduled on a worker node. virt-handler, the node agent highlighted in yellow, starts the domain. libvirt and QEMU with KVM run inside the launcher pod. At the bottom the guest OS, RHEL 9, boots from its disk.](../images/openshift-virtual-machines/1796028130274-410774466.png)

*A VM is a pod with a hypervisor process inside. The scheduler, quotas and node selectors all still apply.*

| Component | Runs as | Its job |
|---|---|---|
| virt-api | Deployment in openshift-cnv | Validates VM objects and serves console and VNC connections |
| virt-controller | Deployment in openshift-cnv | Watches VMs, creates VMIs and their virt-launcher pods |
| virt-handler | DaemonSet, one per node | Talks to libvirt on its node to start, stop and migrate guests |
| virt-launcher | One pod per running VM | Holds the libvirt and QEMU process for exactly one guest |

Because the guest is inside a pod, it gets the pod network by default, its disks are PersistentVolumeClaims, and its CPU and memory count against the namespace ResourceQuota. Worker nodes need hardware virtualization (Intel VT-x or AMD-V), so bare metal workers are the usual choice. On public clouds, Red Hat supports bare metal instance types for this.

---

## 3. Writing Your First VM

Here is the billing database VM Esha finally settled on. It uses an **instance type** for sizing and a **preference** for guest specific defaults, which is the approach the OpenShift web console now offers first.

```yaml
apiVersion: kubevirt.io/v1
kind: VirtualMachine
metadata:
  name: billing-db
  namespace: billing
  labels:
    app: billing-db
spec:
  runStrategy: Always
  instancetype:
    kind: VirtualMachineClusterInstancetype
    name: u1.large
  preference:
    kind: VirtualMachineClusterPreference
    name: rhel.9
  dataVolumeTemplates:
    - metadata:
        name: billing-db-rootdisk
      spec:
        sourceRef:
          kind: DataSource
          name: rhel9
          namespace: openshift-virtualization-os-images
        storage:
          resources:
            requests:
              storage: 40Gi
  template:
    metadata:
      labels:
        app: billing-db
    spec:
      evictionStrategy: LiveMigrate
      domain:
        devices:
          interfaces:
            - name: default
              masquerade: {}
      networks:
        - name: default
          pod: {}
      volumes:
        - name: rootdisk
          dataVolume:
            name: billing-db-rootdisk
        - name: cloudinitdisk
          cloudInitNoCloud:
            userData: |
              #cloud-config
              user: cloud-user
              ssh_authorized_keys:
                - ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIExample esha@laptop
              timezone: Asia/Kolkata
```

*billing-db-vm.yaml: a RHEL 9 VM with 2 vCPUs and 8 GiB of memory from the u1.large instance type, and a 40 GiB root disk cloned from the RHEL 9 boot source.*

- **runStrategy: Always:** keep a VMI running at all times. This is why Esha's VM came straight back after `shutdown`.
- **instancetype u1.large:** a cluster wide sizing profile. The u1 series ships with the operator, and u1.large gives 2 vCPUs and 8 GiB.
- **preference rhel.9:** guest defaults such as virtio disk and network models that suit RHEL 9.
- **dataVolumeTemplates:** creates a fresh PVC for this VM by cloning the `rhel9` DataSource that the cluster keeps updated in `openshift-virtualization-os-images`.
- **evictionStrategy: LiveMigrate:** when a node drains, move the running guest to another node instead of shutting it down. This needs a disk with ReadWriteMany access.
- **masquerade and pod network:** the guest sits behind NAT on the pod network, so Services and Routes work as they do for containers.
- **cloudInitNoCloud:** first boot setup: the login user, an SSH key and the timezone.

You can also skip instance types and write `domain.cpu.cores` and `domain.memory.guest` directly. That is fine for one off VMs, but instance types keep a fleet consistent and are easier to review.

---

## 4. Creating and Checking the VM

Apply the file and look at both objects and the pod. The outputs below are from an OpenShift 4.x cluster with OpenShift Virtualization installed; names, ages and IPs will differ on yours.

```bash
oc apply -f billing-db-vm.yaml
oc get vm,vmi -n billing
oc get pods -n billing -l app=billing-db
```

```plaintext
virtualmachine.kubevirt.io/billing-db created

NAME                                    AGE   STATUS    READY
virtualmachine.kubevirt.io/billing-db   3m    Running   True

NAME                                            AGE   PHASE     IP            NODENAME                  READY
virtualmachineinstance.kubevirt.io/billing-db   2m    Running   10.131.0.42   worker-2.ocp.example.in   True

NAME                             READY   STATUS    RESTARTS   AGE
virt-launcher-billing-db-x7k2p   1/1     Running   0          2m
```

The VM status moves through values such as *Provisioning* (the disk is being cloned), *Starting*, *Running*, *Stopping* and *Stopped*. Error states like *ErrorUnschedulable* or *DataVolumeError* tell you where to look. When a VM is stuck, `oc describe vm billing-db -n billing` and the events on the virt-launcher pod usually explain why.

> **Note**
> 
> Labels on `spec.template.metadata` end up on the virt-launcher pod. That is how a Service selector, a NetworkPolicy or `oc get pods -l` finds the VM.

---

## 5. runStrategy: Who Restarts the VM

This one field decides what happens when the guest stops. Esha's surprise reboot was not a bug. It was `Always` doing its job.

![Decision flow. Top row: the guest shuts down or the pod dies, then OpenShift checks the runStrategy on the VM object, highlighted in yellow. With Always, shown in black, a new VMI starts again. Bottom row: with RerunOnFailure it restarts only after a crash, and with Manual or Halted, shown in grey, the VM stays stopped.](../images/openshift-virtual-machines/1796028131004-810631278.png)

*The VM object, not the guest, decides whether a stopped VM comes back.*

| runStrategy | What it does | Good for |
|---|---|---|
| Always | A VMI must always run; any stop inside the guest starts a new one | Production servers like databases |
| RerunOnFailure | Restarts after a crash, stays off after a clean guest shutdown | Batch jobs and test VMs |
| Manual | Never restarts on its own; you start and stop it | Lab VMs controlled by people |
| Halted | Stopped; no VMI exists | Parked VMs you want to keep |
| Once | Runs one time and does not come back after any stop | One shot tasks |

The older boolean field `spec.running` is deprecated in favour of `runStrategy`, and the two cannot be set together. With `Always`, the command `virtctl stop` switches the field to `Halted` and `virtctl start` switches it back, so the stop sticks. A shutdown from inside the guest does not change the field.

---

## 6. Daily Operations With virtctl

`virtctl` is the KubeVirt client. Download it from the web console under the help menu (Command Line Tools) so its version matches the cluster.

```bash
virtctl stop billing-db -n billing
oc get vm billing-db -n billing -o jsonpath='{.spec.runStrategy}{"\n"}'
virtctl start billing-db -n billing
oc wait vm/billing-db -n billing --for=condition=Ready --timeout=5m
```

*Stop the VM properly, confirm the strategy flipped, start it again and wait until it is ready.*

```plaintext
VM billing-db was scheduled to stop
Halted
VM billing-db was scheduled to start
virtualmachine.kubevirt.io/billing-db condition met
```

| Command | What it does |
|---|---|
| virtctl restart billing-db | Deletes the VMI and starts a new one |
| virtctl console billing-db | Serial console; press Ctrl and ] to leave |
| virtctl vnc billing-db | Graphical console through a local VNC viewer |
| virtctl ssh cloud-user@vm/billing-db | SSH into the guest through the API server |
| virtctl migrate billing-db | Live migrates the running guest to another node |
| virtctl pause vm billing-db | Freezes the guest without stopping it |

```bash
virtctl ssh -n billing -i ~/.ssh/id_ed25519 cloud-user@vm/billing-db
```

*SSH through the cluster API, so the guest needs no public IP or Route.*

---

## 7. Esha's Week, Replayed Properly

With the model clear, both problems had simple fixes.

1. **Planned maintenance:** stop the VM with `virtctl stop billing-db -n billing` instead of shutting down inside the guest. runStrategy becomes `Halted` and the VM stays off until someone starts it.
2. **Disk checks:** boot back with `virtctl start` and watch the boot on `virtctl console`.
3. **The stuck drain:** the old root disk used a ReadWriteOnce storage class, so live migration was impossible and the eviction blocked. Esha moved the disk to a ReadWriteMany block storage class.
4. **Prove it:** run `virtctl migrate billing-db -n billing` during business hours and confirm the database connections survive.
5. **Commit it:** keep `billing-db-vm.yaml` in Git and let Argo CD apply it, like every other workload.

The next cluster upgrade drained all six workers in 38 minutes. The billing VM moved twice and the finance team never noticed. The hypervisor contract was not renewed, which saved the full ₹38 lakh.

> 💡 **What changed**
> 
> Esha stopped treating the VM like a pet server behind a separate console and started treating it like any other OpenShift object: declared in YAML, controlled through the API, and designed for nodes that come and go.

---

## 8. Common Myths

**✅ Pros**

- Reality: the VM runs as a full guest kernel on KVM, so it is a real VM, not a container pretending to be one.
- Reality: VMs use the same oc, RBAC, quotas and GitOps flow as containers.
- Reality: live migration works well when the disk is ReadWriteMany and evictionStrategy is set.
- Reality: Windows and RHEL guests are both supported and need no changes for most apps.

**❌ Cons**

- Myth: a VM on OpenShift is just a big container.
- Myth: VMs need a separate team and a separate tool to manage.
- Myth: VMs on Kubernetes cannot survive node maintenance.
- Myth: only Linux guests can run on OpenShift Virtualization.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Shutting down inside the guest with runStrategy Always | The VM boots again within seconds | Use virtctl stop, which sets Halted |
| Deleting the virt-launcher pod to restart | Unclear state, and Always just recreates it | Use virtctl restart |
| Using ReadWriteOnce disks for production VMs | Live migration fails and node drains block | Use a ReadWriteMany storage class |
| Setting both running and runStrategy | The API rejects the object | Use runStrategy only |
| Downloading a random virtctl version | Commands fail or behave oddly | Get virtctl from the cluster web console |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| VM versus VMI? | VM is the persistent definition; VMI is the running instance, created on start and deleted on stop |
| Where does the guest actually run? | QEMU/KVM inside a virt-launcher pod scheduled on a worker |
| What does runStrategy Always do? | Keeps a VMI running; guest shutdown leads to a restart; virtctl stop flips it to Halted |
| Why might a node drain hang? | A VM with LiveMigrate eviction on a ReadWriteOnce disk cannot move |
| How do you reach a VM without a public IP? | virtctl console, virtctl ssh, or a Service in front of the launcher pod |

#### A weak answer and a strong one

> OpenShift Virtualization lets you run VMs inside containers, and you manage them from the console.

> It is KubeVirt. A VirtualMachine is a custom resource, and when it starts, virt-controller creates a VMI and a virt-launcher pod where libvirt and QEMU run the guest on KVM. runStrategy decides restarts, so for maintenance I use virtctl stop rather than shutting down inside the guest. For node drains I keep VM disks on ReadWriteMany storage with evictionStrategy LiveMigrate, which is how we upgraded six workers with no database downtime.

The strong answer names the real objects and components, explains one behaviour that trips people up and ends with a result from real work.

---

## 11. Try This Today

You can practise without any paid cluster.

- **Get a cluster:** use the Red Hat Developer Sandbox if your account offers OpenShift Virtualization there, or run upstream KubeVirt on a kind or minikube cluster on a Linux laptop with KVM.
- **Create a small VM:** copy the YAML above, change the instance type to `u1.small`, and use a Fedora or CirrOS image if RHEL is not available.
- **Test runStrategy:** shut down inside the guest and watch a new VMI appear with `oc get vmi -w`. Then use `virtctl stop` and confirm it stays off.
- **Find the pod:** run `oc get pods` and `oc describe pod` on the virt-launcher pod and spot the compute container.

---

## 12. Key Takeaways

- A VirtualMachine is a custom resource; the VMI is the running instance inside a virt-launcher pod.
- virt-controller creates the pod and virt-handler on each node starts the guest through libvirt and QEMU.
- Instance types size the VM and preferences set guest defaults, keeping a fleet consistent.
- runStrategy decides restarts; use virtctl stop and start rather than shutting down inside the guest.
- Live migration during node drains needs ReadWriteMany disks and evictionStrategy LiveMigrate.
- Next up is **VM templates**, which shows how to stamp out many identical VMs from one reviewed definition instead of writing each by hand.
