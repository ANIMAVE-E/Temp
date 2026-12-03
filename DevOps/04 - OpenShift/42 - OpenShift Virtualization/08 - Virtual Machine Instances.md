# Virtual Machine Instances

*OpenShift › OpenShift Virtualization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-virtual-machine-instances

Aarav was a platform engineer at an edtech company in Noida that ran online exams for coaching institutes. The proctoring service, which watched webcams and locked browsers during tests, ran in a RHEL VM on OpenShift Virtualization. A contractor had created that VM eight months earlier by copying YAML from an old blog post, and it had run without trouble ever since.

On a Sunday at 8:40 AM, a colleague finished a maintenance script inside the guest and typed `sudo poweroff` instead of `sudo reboot`. Aarav expected OpenShift to bring the VM back like it brings back a crashed pod. Nothing happened. At 9:00 AM, 2,000 students tried to start a mock exam and saw an error page. It took Aarav 35 minutes to find out why: the YAML had created a bare `VirtualMachineInstance`, not a `VirtualMachine`, and a bare instance that stops is simply finished.

That morning taught the team the difference between a VM and a VMI, which is what this lesson is about.

![Map of this topic. At the top is Virtual Machine Instances. Below it are six parts: VM versus VMI, the definition versus the running copy. Run strategies, who restarts the VMI. What runs underneath, the launcher pod and QEMU. Aarav's exam morning, a VMI that never returned. Reading a VMI, its phase, node, IP and guest agent. And interview questions, what they really ask.](../images/openshift-virtual-machine-instances/1796028556044-157819253.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Virtual Machine Instance Is

> 💡 **In one line**
> 
> A VirtualMachineInstance, or VMI, is the KubeVirt object that represents one running copy of a virtual machine: it exists only while the VM is running, is tied to one virt-launcher pod on one node, and disappears or ends when the VM stops.

In OpenShift Virtualization you usually create a **VirtualMachine** (VM). The VM is the long lived definition: disks, CPU, memory, networks and whether it should be running. When the VM starts, the platform creates a **VirtualMachineInstance** from the VM's template. When the VM stops, the VMI is deleted. Start it again and you get a fresh VMI with a new UID, often on a different node.

Both objects have the same name. If your VM is called `proctor-vm`, its running instance is also `proctor-vm`, which is why beginners mix them up.

> The VM is what you want. The VMI is what is running right now.

---

## 2. VM and VMI: The Deployment and Pod Idea

If you know Kubernetes, the relationship feels familiar. A VM manages a VMI roughly the way a Deployment manages pods, except there is only ever one VMI per VM.

|  | VirtualMachine (VM) | VirtualMachineInstance (VMI) |
|---|---|---|
| Kubernetes cousin | Deployment or StatefulSet with one replica | Pod |
| Exists when stopped | Yes | No, it is deleted |
| Holds disks and settings | Yes, the source of truth | A copy taken at start time |
| Restarts after a stop | Yes, depending on runStrategy | Never, a new VMI replaces it |
| Shows runtime facts | printableStatus such as Running or Stopped | Node, IP, phase, guest OS, migration state |
| Short name in oc | vm | vmi |

Because the VMI is a copy of the template taken at start time, some changes you make to the VM only reach the running guest after a restart. The VM then shows a `RestartRequired` condition, which is the platform telling you the VMI is out of date.

---

## 3. What Runs Under a VMI

A VMI is a real process tree on a worker node. Following the chain helps when you debug a VM that will not start.

![Chain from top to bottom: a VirtualMachine with runStrategy Always. virt-controller creates the VMI. The VirtualMachineInstance, the running VM, highlighted in yellow. A virt-launcher pod is scheduled on worker-2. virt-handler on the node tells libvirt to start it. At the bottom, a QEMU process on KVM where the RHEL 9 guest boots.](../images/openshift-virtual-machine-instances/1796028556654-762714591.png)

*Every running VM is a QEMU process inside an ordinary pod, managed by KubeVirt components.*

- **virt-controller:** a cluster wide controller that turns VMs into VMIs and VMIs into launcher pods.
- **virt-launcher pod:** one per VMI. Its `compute` container runs libvirt and the QEMU process for the guest. It gets scheduled like any pod, so node selectors, taints and resource requests all apply.
- **virt-handler:** a DaemonSet pod on every node that watches VMIs placed on its node and drives libvirt to start, stop and migrate them.

---

## 4. Reading a VMI

These are the commands Aarav now runs first whenever a VM misbehaves. The outputs are from an OpenShift cluster with OpenShift Virtualization; your names and addresses will differ.

#### VM and VMI side by side

```bash
oc get vm,vmi -n exams
oc get pods -n exams -l kubevirt.io=virt-launcher
```

```plaintext
NAME                                    AGE   STATUS    READY
virtualmachine.kubevirt.io/proctor-vm   12d   Running   True

NAME                                            AGE   PHASE     IP            NODENAME   READY
virtualmachineinstance.kubevirt.io/proctor-vm   3h    Running   10.131.0.58   worker-2   True

NAME                             READY   STATUS    RESTARTS   AGE
virt-launcher-proctor-vm-8mz4q   1/1     Running   0          3h
```

The VM is 12 days old but the VMI is only 3 hours old. That tells you the VM was restarted or migrated 3 hours ago, a quick clue during an incident.

#### Conditions and guest details

```bash
oc get vmi proctor-vm -n exams -o jsonpath='{range .status.conditions[*]}{.type}={.status}{"\n"}{end}'
virtctl guestosinfo proctor-vm -n exams
```

*Conditions show health. guestosinfo asks the QEMU guest agent inside the VM about the operating system.*

```plaintext
Ready=True
LiveMigratable=True
AgentConnected=True
{
  "guestAgentVersion": "9.1.0",
  "hostname": "proctor-vm",
  "os": {
    "name": "Red Hat Enterprise Linux",
    "prettyName": "Red Hat Enterprise Linux 9.6 (Plow)",
    "versionId": "9.6",
    "kernelRelease": "5.14.0-570.12.1.el9_6.x86_64",
    "machine": "x86_64",
    "id": "rhel"
  },
  "timezone": "Asia/Kolkata, 19800"
}
```

Your cluster may list more conditions. `AgentConnected` missing or `False` means the guest agent is not running, so IP reporting, guest info and file system freezes will not work.

#### Inside the launcher pod

```bash
oc exec -n exams virt-launcher-proctor-vm-8mz4q -c compute -- virsh list
```

```plaintext
 Id   Name               State
-----------------------------------
 1    exams_proctor-vm   running
```

The libvirt domain is named `namespace_vmname`. You rarely need this, but it proves the guest is really running when the console is not responding.

---

## 5. Run Strategies and the VMI Lifecycle

A VMI moves through a fixed set of phases. What happens after it ends depends on the VM's `runStrategy`, and on nothing at all if there is no VM.

![VMI lifecycle in two rows. First row from left to right: Pending, the VMI is accepted. Scheduling, the pod is being placed. Scheduled, the pod is on a node. Second row: Running, the guest has booted, highlighted in yellow. Succeeded or Failed, the VMI has ended. Finally runStrategy decides whether a new VMI is created or the VM stays off.](../images/openshift-virtual-machine-instances/1796028557262-831586509.png)

*A VMI never comes back to life. A new VMI is created only if a VM with the right runStrategy asks for one.*

| runStrategy | What the platform does | Good for |
|---|---|---|
| Always | Keeps a VMI running; creates a new one after a crash or a guest poweroff | Production servers |
| RerunOnFailure | Restarts after a crash, but a clean guest shutdown leaves it stopped | VMs that are shut down from inside on purpose |
| Manual | Starts and stops only when you run virtctl start or stop | Labs and VMs with a human in charge |
| Halted | No VMI at all; the VM stays stopped | Golden images and parked VMs |
| Once | Runs one VMI and does not restart it after it ends, in newer releases | One time jobs in a VM |

Here is the kind of VM Aarav should have had from day one. The older `running: true` field still appears in old blog posts, but `runStrategy` is the field to use now.

```yaml
apiVersion: kubevirt.io/v1
kind: VirtualMachine
metadata:
  name: proctor-vm
  namespace: exams
spec:
  runStrategy: Always
  dataVolumeTemplates:
    - metadata:
        name: proctor-vm-root
      spec:
        sourceRef:
          kind: DataSource
          name: rhel9
          namespace: openshift-virtualization-os-images
        storage:
          resources:
            requests:
              storage: 60Gi
  template:
    metadata:
      labels:
        app: proctor
    spec:
      evictionStrategy: LiveMigrate
      domain:
        cpu:
          cores: 4
        memory:
          guest: 8Gi
        devices:
          disks:
            - name: rootdisk
              disk:
                bus: virtio
          interfaces:
            - name: default
              masquerade: {}
      networks:
        - name: default
          pod: {}
      volumes:
        - name: rootdisk
          dataVolume:
            name: proctor-vm-root
```

*runStrategy Always brings the VMI back after a poweroff. evictionStrategy LiveMigrate moves it off a node during drains instead of stopping it.*

```bash
virtctl stop proctor-vm -n exams
virtctl start proctor-vm -n exams
virtctl restart proctor-vm -n exams
```

*With runStrategy Always, virtctl stop switches the VM to Halted and start switches it back.*

---

## 6. Standalone VMIs and When They Make Sense

You can create a VMI directly, with no VM above it. That is exactly what the contractor's YAML did.

```yaml
apiVersion: kubevirt.io/v1
kind: VirtualMachineInstance
metadata:
  name: scratch-fedora
  namespace: lab
spec:
  domain:
    cpu:
      cores: 1
    memory:
      guest: 2Gi
    devices:
      disks:
        - name: containerdisk
          disk:
            bus: virtio
  volumes:
    - name: containerdisk
      containerDisk:
        image: quay.io/containerdisks/fedora:42
```

*A standalone VMI booting from a container disk. Nothing recreates it once it stops, and the container disk forgets every change.*

Standalone VMIs are fine for quick experiments and for KubeVirt's own `VirtualMachineInstanceReplicaSet`, which keeps several identical, throwaway VMIs running like a ReplicaSet does for pods. For anything a team depends on, wrap it in a VirtualMachine.

> **Note**
> 
> Deleting a VMI that belongs to a VM with runStrategy Always works like a restart: the VM creates a new VMI. Deleting a standalone VMI deletes the only definition you had, unless the YAML is in Git.

---

## 7. Aarav's Exam Morning, Fixed Properly

Aarav rebuilt the proctoring VM the same week, during a quiet Tuesday evening.

1. **Confirm the problem:** `oc get vm -n exams` returned nothing and `oc get vmi -n exams` showed `proctor-vm` in phase `Succeeded`.
2. **Save what exists:** `oc get vmi proctor-vm -n exams -o yaml` into Git, so the disk and network settings are not lost.
3. **Write a VirtualMachine:** move the spec into a VM template with `runStrategy: Always` and `evictionStrategy: LiveMigrate`, pointing at the existing disk PVC.
4. **Swap over:** delete the old VMI, apply the VM and wait for `oc get vmi` to show Running.
5. **Test the failure:** run `sudo poweroff` inside the guest and watch a new VMI appear within a minute.
6. **Alert on it:** add an alert on the VM's Ready condition so a stopped VM pages the on call engineer.

A month later the same mistake happened during another maintenance window. The new VMI was Running 48 seconds after the poweroff, and no student noticed.

> 💡 **What changed**
> 
> The guest, the disk and the app were the same. What changed was having a VirtualMachine that states the desired state and a runStrategy that acts on it, instead of a single VMI that nobody was watching over.

---

## 8. Common Myths

**✅ Pros**

- Reality: a VMI is one running copy; the VM is the definition that survives stops.
- Reality: a standalone VMI that stops stays stopped forever.
- Reality: a fresh VMI gets a new UID and may land on another node.
- Reality: runStrategy Always restarts even after a clean guest poweroff.

**❌ Cons**

- Myth: VM and VMI are two names for the same object.
- Myth: OpenShift restarts every VMI the way it restarts pods.
- Myth: a restarted VM keeps the same VMI.
- Myth: shutting down from inside the guest always keeps the VM off.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Creating bare VMIs for real services | A poweroff or node failure ends the service for good | Always create a VirtualMachine |
| Editing the VMI to change CPU or memory | Changes are lost at the next start | Edit the VM and restart when RestartRequired shows |
| Using the old running field | Confusing behaviour with newer strategies | Set runStrategy explicitly |
| Ignoring AgentConnected | No guest IP, no guest info, no consistent snapshots | Install and enable qemu-guest-agent |
| Deleting a VMI to restart a VM | Works by accident, and loses everything for a standalone VMI | Use virtctl restart |

---

## 10. Interview Questions on This Topic

Interviewers use VM versus VMI to check whether you really understand KubeVirt or only clicked through the console.

| Question | What a strong answer includes |
|---|---|
| VM vs VMI? | VM is the persistent definition; VMI is the running instance, like Deployment and pod |
| What runs on the node for a VMI? | A virt-launcher pod with libvirt and QEMU, managed by virt-handler |
| What does runStrategy Always do? | Keeps a VMI running and replaces it after crashes or guest poweroff |
| Why might a VM show RestartRequired? | The VM spec changed but the running VMI still uses the old copy |
| When is a standalone VMI fine? | Short tests or VirtualMachineInstanceReplicaSets of throwaway VMs |

#### A weak answer and a strong one

> A VMI is a virtual machine instance. It is basically the VM running in OpenShift.

> A VirtualMachine is the long lived definition and a VirtualMachineInstance is the single running copy, created from the VM template when it starts and deleted when it stops, a bit like a Deployment and its pod. Each VMI runs as QEMU inside a virt-launcher pod. runStrategy decides whether a new VMI is created, so Always brings it back even after a guest poweroff. We once lost a service for 35 minutes because someone had created a bare VMI, and now every VM we run is a VirtualMachine in Git.

---

## 11. Try This Today

You can see the VM and VMI difference for free on a laptop with about 16 GB of RAM in under an hour.

- **Start a cluster:** `minikube start --memory 8g --cpus 4`, then `minikube addons enable kubevirt`. If your laptop has no nested virtualization, turn on `useEmulation` in the KubeVirt developer configuration.
- **Install virtctl:** with `kubectl krew install virt`, then use it as `kubectl virt`.
- **Bare VMI:** apply the standalone Fedora VMI from section 6, log in with `kubectl virt console scratch-fedora`, run `sudo poweroff` and watch the phase become Succeeded.
- **Real VM:** create a VirtualMachine with the same template and `runStrategy: Always`, power it off from inside and watch `kubectl get vmi -w` show a new VMI with a fresh AGE.

---

## 12. Key Takeaways

- A VirtualMachineInstance is one running copy of a VM; it exists only while the VM runs.
- The VirtualMachine is the long lived definition, and VM and VMI share the same name.
- Every VMI runs as QEMU inside a virt-launcher pod, driven by virt-handler on its node.
- runStrategy decides whether a new VMI is created; Always survives crashes and guest poweroffs.
- Use standalone VMIs only for throwaway tests, and keep real VMs as VirtualMachine objects in Git.
- Next up is **VM snapshots**, which shows how to save a VM's disks at one moment and roll back in minutes.
