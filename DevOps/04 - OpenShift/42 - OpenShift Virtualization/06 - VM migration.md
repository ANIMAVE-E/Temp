# VM migration

*OpenShift › OpenShift Virtualization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-vm-migration

Kartik was the infrastructure lead at a logistics company in Gurugram. The company ran 140 virtual machines on a VMware vSphere cluster in a rented datacentre, and the lease ended in March. Management had already chosen OpenShift Virtualization on new bare metal servers, and Kartik had four months to move everything: billing, the warehouse system, a dozen Windows servers and a pile of old Linux boxes nobody wanted to touch.

The first attempt was manual. Kartik exported a 300 GB Windows Server 2019 VM as an OVA, converted the disk to qcow2 and uploaded it with `virtctl image-upload`. The copy took 9 hours over the weekend. Then the VM booted straight into a blue screen with `INACCESSIBLE_BOOT_DEVICE`, because Windows had no driver for the VirtIO disk it was now sitting on. At one VM per weekend, with a blue screen at the end, 140 VMs would take almost three years. There had to be a better way.

![Map of this topic. A black header node, VM migration, points to six parts in a dashed box. MTV building blocks, Provider, maps and Plan. Cold versus warm, the downtime trade off. Ways to bring VMs, MTV, import and upload. Running a wave, Migration CR and cutover. Kartik's 140 VMs, a datacentre deadline. And interview questions, what they really ask, in grey.](../images/openshift-vm-migration/1796028415712-591660003.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What VM Migration Means Here

> 💡 **In one line**
> 
> VM migration is moving an existing virtual machine, with its disks, network settings and operating system, from another platform such as VMware vSphere into OpenShift Virtualization, so that it runs as a VirtualMachine object on the cluster.

Do not confuse this with **live migration**, which moves a running VM from one OpenShift node to another inside the same cluster. That is the next topic. Here the VM changes hypervisor: from ESXi to KVM, from VMware tools to the QEMU guest agent, from VMware paravirtual disks and NICs to VirtIO devices.

Three things must happen for every VM: the disk data is copied, the guest operating system is converted so it boots on KVM, and the VM definition (CPU, memory, NICs, disks) is recreated as a Kubernetes object. Red Hat's tool that does all three at scale is the **Migration Toolkit for Virtualization** (MTV), built on the upstream Forklift project.

---

## 2. Ways to Bring a VM Into OpenShift

| Method | How it works | Converts the guest? | Good for |
|---|---|---|---|
| Migration Toolkit for Virtualization | Operator reads the source inventory, copies disks, runs virt-v2v | Yes, installs VirtIO drivers and the guest agent | Tens or hundreds of VMs from vSphere, RHV, OpenStack, OVA or another OpenShift cluster |
| CDI import with a DataVolume | Pulls a disk image from a URL or registry into a PVC | No | Linux images that already have VirtIO drivers |
| virtctl image-upload | Uploads a local disk file into a PVC | No | One off lab VMs and golden images |
| Rebuild the VM fresh | New VM from a template, app redeployed with Ansible | Not needed | Small stateless servers you can recreate in minutes |

For a single Linux image, a DataVolume is often enough. On a cluster with OpenShift Virtualization installed, this pulls a qcow2 file into a 60 GiB PVC:

```yaml
apiVersion: cdi.kubevirt.io/v1beta1
kind: DataVolume
metadata:
  name: legacy-report-root
  namespace: reports
spec:
  source:
    http:
      url: https://files.internal.example.com/images/legacy-report.qcow2
  storage:
    resources:
      requests:
        storage: 60Gi
```

*The Containerized Data Importer (CDI) runs an importer pod that downloads and converts the image into the PVC.*

Kartik's Windows blue screen is exactly what this path cannot fix. Nothing touched the guest, so the drivers were missing. MTV exists for that reason.

---

## 3. How MTV Works

You install the **Migration Toolkit for Virtualization Operator** from OperatorHub into the `openshift-mtv` namespace and create a ForkliftController. It adds a Migration view to the web console and a set of custom resources. Each one answers a single question:

- **Provider:** where are the VMs? A vCenter, a RHV manager, an OpenStack cloud, an OVA share or another OpenShift cluster. MTV also creates a provider named `host` for the local cluster, which is always the destination.
- **NetworkMap:** which source network becomes which OpenShift network, the pod network or a NAD.
- **StorageMap:** which source datastore becomes which StorageClass.
- **Plan:** which VMs move, into which namespace, cold or warm.
- **Migration:** run that plan now, and when to cut over.

![MTV flow in two rows, then a final node. Top row: Provider, the vCenter inventory. Maps for networks and storage. Plan, VMs and namespace, in yellow. Bottom row: Migration CR, which starts the run, in yellow. Disk copy, VDDK into PVCs. Conversion, where virt-v2v adds VirtIO drivers. Final node in black: VM running on OpenShift in the billing namespace.](../images/openshift-vm-migration/1796028416662-617365951.png)

*Providers and maps describe the world, the Plan picks the VMs, and a Migration does the copy and conversion.*

The conversion step is `virt-v2v`, a long standing Red Hat tool. It inspects the guest disk, installs VirtIO storage and network drivers on Windows, removes VMware tools, sets up the QEMU guest agent and fixes the boot configuration. Many vSphere migrations are slow without a **VDDK image**, VMware's Virtual Disk Development Kit packed into a container. Red Hat cannot ship VDDK, so you download it from VMware and build the image yourself:

```dockerfile
FROM registry.access.redhat.com/ubi9/ubi-minimal:9.6
USER 1001
COPY vmware-vix-disklib-distrib /vmware-vix-disklib-distrib
RUN mkdir -p /opt
ENTRYPOINT ["cp", "-r", "/vmware-vix-disklib-distrib", "/opt"]
```

*The image only copies the VDDK libraries into a shared folder for the MTV pods. Build it with podman and push it to a registry the cluster can pull from.*

---

## 4. Cold Versus Warm Migration

This choice decides how long each application is down, so make it per VM, not per project.

|  | Cold migration | Warm migration |
|---|---|---|
| Source VM during the copy | Powered off | Keeps running |
| Downtime | The whole copy plus conversion, hours for big disks | Only the final delta copy plus conversion, often minutes |
| Needs | Nothing special | Changed Block Tracking (CBT) on the vSphere VM |
| Sources | All supported providers | vSphere and RHV |
| Best for | Small or non critical VMs, weekend windows | Databases and anything with a tight window |

Warm migration copies the whole disk once from a snapshot while the VM runs, then copies only the changed blocks at regular intervals (60 minutes by default, set in the ForkliftController). At the cutover time you choose, MTV shuts the source VM down, copies the last small delta, converts the guest and starts the VM on OpenShift.

![Warm migration timeline in two rows. Top row: the source VM runs with CBT turned on. A full first copy from a snapshot. Incremental copies about every 60 minutes. Bottom row: cutover time, the source VM is shut down, in yellow. The last small delta is copied, then conversion. The VM starts on OpenShift, in black.](../images/openshift-vm-migration/1796028417554-449145970.png)

*Warm migration moves most of the data while users keep working, so downtime shrinks to the final step.*

CBT is turned on in vSphere per VM and per disk. With the `govc` CLI it looks like this; the setting takes effect after the next power cycle or snapshot:

```bash
govc vm.change -vm billing-db-01 -e ctkEnabled=TRUE -e scsi0:0.ctkEnabled=TRUE
```

---

## 5. Setting Up the Provider and Maps

The Provider points at vCenter and references a Secret in `openshift-mtv` that holds the vCenter user, password and CA certificate. Use a dedicated read only service account with the privileges MTV documents, not an administrator login.

```yaml
apiVersion: forklift.konveyor.io/v1beta1
kind: Provider
metadata:
  name: vsphere-ggn
  namespace: openshift-mtv
spec:
  type: vsphere
  url: https://vcenter.ggn.example.com/sdk
  secret:
    name: vsphere-ggn-creds
    namespace: openshift-mtv
  settings:
    sdkEndpoint: vcenter
    vddkInitImage: image-registry.openshift-image-registry.svc:5000/openshift-mtv/vddk:8.0.3
```

```bash
oc get providers -n openshift-mtv
```

```plaintext
NAME          TYPE        STATUS   READY   CONNECTED   INVENTORY   URL                                   AGE
host          openshift   Ready    True    True        True                                              12d
vsphere-ggn   vsphere     Ready    True    True        True        https://vcenter.ggn.example.com/sdk   4m
```

Then the maps. Kartik's web servers sat on port group `Prod-Web-VLAN210` and could move to the pod network. The database needed its old VLAN, so it maps to the NAD `db-vlan220` built the way the VM networking topic showed. Every datastore goes to the Ceph RBD class that OpenShift Data Foundation creates for virtualization.

```yaml
apiVersion: forklift.konveyor.io/v1beta1
kind: NetworkMap
metadata:
  name: ggn-netmap
  namespace: openshift-mtv
spec:
  provider:
    source:
      name: vsphere-ggn
      namespace: openshift-mtv
    destination:
      name: host
      namespace: openshift-mtv
  map:
    - source:
        name: Prod-Web-VLAN210
      destination:
        type: pod
    - source:
        name: Prod-DB-VLAN220
      destination:
        type: multus
        name: db-vlan220
        namespace: billing
---
apiVersion: forklift.konveyor.io/v1beta1
kind: StorageMap
metadata:
  name: ggn-storagemap
  namespace: openshift-mtv
spec:
  provider:
    source:
      name: vsphere-ggn
      namespace: openshift-mtv
    destination:
      name: host
      namespace: openshift-mtv
  map:
    - source:
        name: DS-SAN-Gold-01
      destination:
        storageClass: ocs-storagecluster-ceph-rbd-virtualization
        accessMode: ReadWriteMany
        volumeMode: Block
```

*ReadWriteMany block volumes matter later: they are what lets the migrated VMs live migrate between nodes.*

---

## 6. The Plan and the Migration

The Plan ties it together. Kartik grouped VMs into waves by application, so billing moved as one unit with its database. Recent MTV releases use `type` to pick cold or warm; older ones use `warm: true`.

```yaml
apiVersion: forklift.konveyor.io/v1beta1
kind: Plan
metadata:
  name: wave1-billing
  namespace: openshift-mtv
spec:
  type: warm
  targetNamespace: billing
  provider:
    source:
      name: vsphere-ggn
      namespace: openshift-mtv
    destination:
      name: host
      namespace: openshift-mtv
  map:
    network:
      name: ggn-netmap
      namespace: openshift-mtv
    storage:
      name: ggn-storagemap
      namespace: openshift-mtv
  transferNetwork:
    name: mtv-transfer
    namespace: openshift-mtv
  vms:
    - name: billing-db-01
    - name: billing-app-01
    - name: billing-app-02
```

*`transferNetwork` sends disk copies over a dedicated NAD so 2 TB of data does not compete with user traffic on the pod network.*

Before running anything, MTV validates the Plan against the inventory and raises warnings, such as CBT not enabled, an unmapped network or a disk type it cannot move. Fix every warning first. Then a Migration starts the run, and `cutover` sets when the source VMs are shut down (a UTC time here, which is 11:30 PM IST):

```yaml
apiVersion: forklift.konveyor.io/v1beta1
kind: Migration
metadata:
  name: wave1-billing-run1
  namespace: openshift-mtv
spec:
  plan:
    name: wave1-billing
    namespace: openshift-mtv
  cutover: "2026-12-05T18:00:00Z"
```

```bash
oc get plan,migration -n openshift-mtv
oc get vm -n billing
```

*Run the first command during the run and the second after cutover. The outputs below are from Kartik's first wave; your names and ages will differ.*

```plaintext
NAME                                      READY   EXECUTING   SUCCEEDED   FAILED   AGE
plan.forklift.konveyor.io/wave1-billing   True    True                                 3h

NAME                                                READY   RUNNING   SUCCEEDED   FAILED   AGE
migration.forklift.konveyor.io/wave1-billing-run1   True    True                               3h

NAME             AGE   STATUS    READY
billing-app-01   19m   Running   True
billing-app-02   17m   Running   True
billing-db-01    23m   Running   True
```

---

## 7. Kartik's First Wave, Done Properly

1. **Inventory first:** list all 140 VMs with OS, disk size, network and owner, and group them into 11 waves by application.
2. **Prepare the target:** NADs for the VLANs that must stay, the ODF virtualization StorageClass and a transfer network.
3. **Prepare the source:** turn on CBT for every VM in a warm wave and install pending OS updates.
4. **Pilot:** migrate two low risk VMs, including one Windows server, and check that it boots with VirtIO drivers.
5. **Run the wave:** start the Migration on Friday afternoon, with cutover at 11:30 PM when the billing team is offline.
6. **Verify:** application owners test login, reports and backups, and the source VMs stay powered off in vSphere for two weeks as a fallback.

> 💡 **What changed**
> 
> The weekend of manual copying became an afternoon of setup and a cutover of about 18 minutes per VM. The Windows servers booted first time because virt-v2v installed the VirtIO drivers. Kartik stopped moving disks and started managing waves, and all 140 VMs were moved in five weeks before the lease ended.

---

## 8. Common Myths

**✅ Pros**

- Reality: MTV converts the guest with virt-v2v, so Windows gets VirtIO drivers before first boot.
- Reality: warm migration keeps the VM running for most of the copy, so downtime is usually minutes.
- Reality: network and storage maps decide where every NIC and disk lands, so they need real planning.
- Reality: keeping the source VM powered off for a while gives a clean way back.

**❌ Cons**

- Myth: copying the disk file is all a migration needs.
- Myth: moving a 500 GB VM always means hours of downtime.
- Myth: MTV figures out networks and storage on its own.
- Myth: you should delete the source VM the moment the new one boots.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Uploading Windows disks without conversion | Blue screen with INACCESSIBLE_BOOT_DEVICE | Use MTV so virt-v2v installs VirtIO drivers |
| Choosing warm without enabling CBT | MTV flags the VMs and the warm migration fails | Enable CBT per VM and disk before the wave |
| Mapping every network to the pod network | Apps that need a fixed VLAN IP lose partners and licences | Map those port groups to NADs on the right VLAN |
| Using a ReadWriteOnce StorageClass | Migrated VMs cannot live migrate later | Use a RWX block class such as the ODF virtualization class |
| Moving a whole app tier by tier across days | Database on OpenShift, app still on vSphere, latency jumps | Move each application as one wave |

---

## 10. Interview Questions on This Topic

Many companies leaving VMware are hiring for exactly this work, so expect practical questions.

| Question | What a strong answer includes |
|---|---|
| How do you move VMs from vSphere to OpenShift? | MTV operator, Provider, NetworkMap, StorageMap, Plan, Migration |
| Cold versus warm migration? | Powered off copy versus CBT based incremental copies with a short cutover |
| Why do Windows VMs blue screen after a raw copy? | No VirtIO drivers; virt-v2v installs them during conversion |
| What is VDDK and why build your own image? | VMware's disk library, speeds up vSphere transfers, cannot be redistributed by Red Hat |
| How do you plan 100 or more VMs? | Inventory, waves by application, pilot, cutover windows, fallback |

#### A weak answer and a strong one

> I would export the VMs from VMware and import the disks into OpenShift.

> I would use the Migration Toolkit for Virtualization. I create a vSphere Provider with a VDDK image, map port groups to the pod network or NADs and datastores to a RWX StorageClass, and group VMs into Plans by application. Databases go warm with CBT so cutover is minutes; small VMs go cold. virt-v2v converts each guest so Windows gets VirtIO drivers. I always pilot two VMs first and keep the source VMs powered off for a fallback window.

The strong answer names the objects, explains the downtime choice and shows a real migration process, not just a tool name.

---

## 11. Try This Today

MTV needs a vCenter and an OpenShift cluster, but you can practise the import half for free on a laptop with upstream KubeVirt and CDI.

- **Start a cluster:** run `kind create cluster` or `minikube start --memory 8g`.
- **Install KubeVirt and CDI:** follow the quickstarts on kubevirt.io, which apply each operator and its custom resource.
- **Import an image:** write a DataVolume like the one in section 2 with the public CirrOS or Fedora Cloud qcow2 URL, apply it and watch `kubectl get dv -w` reach Succeeded.
- **Boot it:** create a VM whose disk uses that PVC and log in with `virtctl console`. Then read the MTV documentation on Red Hat's site and write a Plan for two imaginary VMs.

---

## 12. Key Takeaways

- VM migration moves a VM from another platform into OpenShift Virtualization; it copies disks, converts the guest and recreates the VM object.
- MTV uses Provider, NetworkMap, StorageMap, Plan and Migration resources in the openshift-mtv namespace.
- virt-v2v installs VirtIO drivers, which is why Windows boots after MTV and not after a raw copy.
- Warm migration with CBT keeps downtime to the final cutover; cold migration is simpler but longer.
- Plan waves by application, pilot first and keep the source VM as a fallback.
- Next up is **Live migration**, which moves a running VM between OpenShift nodes with no downtime at all.
