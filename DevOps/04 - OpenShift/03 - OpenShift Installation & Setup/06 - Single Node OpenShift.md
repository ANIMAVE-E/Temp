# Single Node OpenShift

*OpenShift › OpenShift Installation & Setup*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-single-node-openshift

Esha was a platform engineer at a supermarket chain with 180 stores across West Bengal, Odisha and Assam, run from a head office in Kolkata. Every store had a small server in the back room running billing sync, stock counts and a price label service. When the internet line dropped, which happened a few times a week in smaller towns, stores could not update prices, and in one bad month the chain lost an estimated ₹22 lakh in sales from wrong prices and failed offers.

The plan was to run the store apps on OpenShift, the same platform the head office already used, so the store apps kept working offline. The pilot store got a standard three node compact cluster. It worked, but three servers per store meant about ₹9 lakh of hardware per store, and multiplied by 180 the finance team simply laughed. Esha then tried to squeeze OpenShift onto one old 12 GB server and the install never finished. The answer turned out to be Single Node OpenShift, on the right server, set up the right way.

![Map of this topic. A black header node named Single Node OpenShift points to six parts. What SNO is, a whole cluster on one server. How it is built, every role on one node. Trade offs, no HA and careful sizing. Installing it, bootstrap in place. Storage and day two, LVM Storage and upgrades. Interview questions, what they really ask.](../images/openshift-single-node-openshift/1796033133137-55636454.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Single Node OpenShift Is

> 💡 **In one line**
> 
> Single Node OpenShift (SNO) is a full OpenShift cluster where one machine runs the control plane and the worker roles together, giving you the complete OpenShift API, operators and console on a single server, with no high availability.

SNO is not a cut down product or a developer toy. It is the same OpenShift release as a large cluster, with the same `oc` commands, operators, Routes, RBAC and console. The difference is the topology: one node with the roles `control-plane`, `master` and `worker` all at once.

It was built for the **edge**: retail stores, factory floors, telecom cell sites, ships and branch offices, where there is room and budget for one server but you still want the same platform as your data centre.

---

## 2. How a Single Node Cluster Is Built

![Single Node OpenShift layout. DNS with the api, api-int and wildcard apps records points to one server with one IP, highlighted yellow, with no VIPs and no load balancer. That leads into the server, shown as a dashed box, which holds three roles in a row: the control plane with the API, etcd and operators, highlighted yellow; the worker with the router and your apps; and local storage with LVM Storage on NVMe. The server leads to the final black node, the full OpenShift API with the same oc and the same console.](../images/openshift-single-node-openshift/1796033133915-968044391.png)

*Every role lives on one machine, so every DNS name points at one IP.*

- **Control plane:** the API server, a single member etcd, the scheduler and all cluster operators.
- **Worker:** the default router pod and your applications, on the same node.
- **Networking:** no keepalived VIPs and no load balancer. `api`, `api-int` and `*.apps` all resolve to the node's own IP.
- **Storage:** no shared storage in a store back room, so local disks are used through the LVM Storage operator.

Because there is only one etcd member and one API server, a reboot of the node takes the whole cluster and every app down until it comes back. That is the central trade off of SNO.

---

## 3. Sizing and Trade Offs

|  | Single Node OpenShift | Compact three node | Standard HA |
|---|---|---|---|
| Machines | 1 | 3 | 3 control plane plus 2 or more workers |
| Minimum per node | 8 vCPU, 16 GB RAM, 120 GB disk | 4 vCPU, 16 GB RAM, 120 GB disk | Control plane 4 vCPU, 16 GB; workers 2 vCPU, 8 GB |
| Survives a node failure | No | Yes, one node | Yes |
| Upgrade causes app downtime | Yes, during the node reboot | No, nodes reboot one by one | No |
| Load balancer or VIPs | None | VIPs or external load balancer | VIPs or external load balancer |
| Typical home | Edge sites, labs | Small data centres | Production data centres and cloud |

The minimum is a floor for the platform alone. The cluster operators, monitoring and the router already use a good part of 8 cores and 16 GB, so for real apps plan for more. Esha's 12 GB server could not even meet the floor, which is why that install never finished.

> **Note**
> 
> SNO can add worker nodes later, but its control plane stays a single node. If a site needs to survive a server failure, plan a compact or HA cluster from the start.

---

## 4. Ways to Install SNO

| Method | Needs internet during install | Best for |
|---|---|---|
| Assisted Installer | Yes, console.redhat.com | One off installs with a web console |
| Agent-based installer | No, works with a mirror | Many disconnected edge sites from Git |
| Bootstrap in place with openshift-install | Yes, or a mirror | Scripted installs from a single ISO |
| Red Hat ACM with GitOps (ZTP) | Hub cluster must reach the site | Hundreds of sites managed centrally |

Every method ends the same way. A single machine boots, runs the bootstrap process in memory, writes RHCOS to its own disk and reboots into a cluster. There is no separate bootstrap machine.

![Bootstrap in place flow. First row: the live ISO boots with the embedded Ignition, then the bootstrap runs in memory as a temporary control plane, highlighted yellow. Second row: it writes RHCOS to the disk set as installationDisk in the config, then reboots once from the installed disk. The final black node is the single node cluster with control plane and worker together.](../images/openshift-single-node-openshift/1796033134934-279985993.png)

*The node bootstraps itself, so SNO never needs a second machine, even during install.*

---

## 5. Installing With Bootstrap in Place

Esha scripted the install so a store technician only had to plug in a USB stick. The key part of `install-config.yaml` is `bootstrapInPlace`.

```yaml
apiVersion: v1
baseDomain: stores.retail.internal
metadata:
  name: store-0147
compute:
  - name: worker
    replicas: 0
controlPlane:
  name: master
  replicas: 1
networking:
  networkType: OVNKubernetes
  clusterNetwork:
    - cidr: 10.128.0.0/14
      hostPrefix: 23
  serviceNetwork:
    - 172.30.0.0/16
  machineNetwork:
    - cidr: 192.168.47.0/24
platform:
  none: {}
bootstrapInPlace:
  installationDisk: /dev/disk/by-id/nvme-SAMSUNG_MZQL2960HCJR-00A07_S64FNE0T401234
pullSecret: '{"auths": {"cloud.openshift.com": {"auth": "b3Blbn..."}}}'
sshKey: 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAI... esha@jumpbox'
```

*One control plane replica, zero workers, platform none, and the disk to install on. Use a stable /dev/disk/by-id path, not /dev/nvme0n1, which can change between boots.*

```bash
#!/usr/bin/env bash
set -euo pipefail

coreos_installer() {
  podman run --privileged --pull always --rm -v /dev:/dev -v /run/udev:/run/udev \
    -v "$PWD":/data -w /data quay.io/coreos/coreos-installer:release "$@"
}

mkdir -p ocp
cp install-config.yaml ocp/
openshift-install --dir=ocp create single-node-ignition-config

ISO_URL=$(openshift-install coreos print-stream-json | grep location | grep x86_64 | grep iso | cut -d'"' -f4)
curl -L "$ISO_URL" -o rhcos-live.iso

coreos_installer iso ignition embed -fi ocp/bootstrap-in-place-for-live-iso.ign rhcos-live.iso
ls -lh ocp rhcos-live.iso
```

*Generate the single node Ignition file, download the matching RHCOS live ISO and embed the Ignition into it. The coreos-installer function runs the official container with Podman.*

On Esha's RHEL 9 jump box the listing at the end looked like this; sizes will differ by release.

```plaintext
-rw-r--r--. 1 esha esha 1.2G Nov 26 15:04 rhcos-live.iso

ocp:
total 300K
drwxr-x---. 2 esha esha   50 Nov 26 15:02 auth
-rw-r-----. 1 esha esha 291K Nov 26 15:02 bootstrap-in-place-for-live-iso.ign
-rw-r-----. 1 esha esha 1.2K Nov 26 15:02 metadata.json
```

Write the ISO to a USB stick, boot the store server from it and watch from the jump box.

```bash
openshift-install --dir=ocp wait-for install-complete
export KUBECONFIG=ocp/auth/kubeconfig
oc get nodes
```

```plaintext
INFO Install complete!
INFO Access the OpenShift web-console here: https://console-openshift-console.apps.store-0147.stores.retail.internal
INFO Time elapsed: 48m17s
NAME         STATUS   ROLES                         AGE   VERSION
store-0147   Ready    control-plane,master,worker   46m   v1.33.5
```

One line, three roles. That single row is the quickest way to recognise an SNO cluster.

---

## 6. Storage and Day Two Work

Store apps need persistent volumes for the local inventory database. Esha installed the **LVM Storage** operator from OperatorHub into `openshift-storage`, then created an `LVMCluster` on the server's second NVMe disk.

```yaml
apiVersion: lvm.topolvm.io/v1alpha1
kind: LVMCluster
metadata:
  name: lvmcluster
  namespace: openshift-storage
spec:
  storage:
    deviceClasses:
      - name: vg1
        default: true
        deviceSelector:
          paths:
            - /dev/disk/by-id/nvme-SAMSUNG_MZQL2960HCJR-00A07_S64FNE0T405678
        thinPoolConfig:
          name: thin-pool-1
          sizePercent: 90
          overprovisionRatio: 10
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: inventory-db
  namespace: store-apps
spec:
  accessModes:
    - ReadWriteOnce
  storageClassName: lvms-vg1
  resources:
    requests:
      storage: 50Gi
```

*LVM Storage builds a thin pool on the second disk and creates the lvms-vg1 storage class. The PVC then gets a local volume on that disk.*

```bash
oc get storageclass
oc get pvc -n store-apps
```

```plaintext
NAME                 PROVISIONER   RECLAIMPOLICY   VOLUMEBINDINGMODE      ALLOWVOLUMEEXPANSION   AGE
lvms-vg1 (default)   topolvm.io    Delete          WaitForFirstConsumer   true                   6m
NAME           STATUS    VOLUME   CAPACITY   ACCESS MODES   STORAGECLASS   AGE
inventory-db   Pending                                      lvms-vg1       20s
```

*Pending* is expected here. The storage class uses `WaitForFirstConsumer`, so the volume is created only when a pod that uses the claim is scheduled.

#### Upgrades

An upgrade on SNO reboots the only node, so every app is down for that time, usually several minutes. Esha moved store upgrades to 3 AM, upgraded stores in planned waves of twenty, and checked `oc get clusterversion` and `oc get mcp` the next morning.

---

## 7. Esha's Rollout, Done Properly

1. **Pick the right server:** 16 cores, 64 GB RAM and two NVMe disks, one for RHCOS and one for app data, at about ₹2.8 lakh per store.
2. **Prepare DNS** so api, api-int and *.apps for each store point at the server's IP.
3. **Build one ISO per store** from a Git folder with the store's name, IP and disk ID.
4. **Install** by booting from USB and wait for `install-complete`.
5. **Add LVM Storage** and deploy the store apps with the same manifests as head office.
6. **Schedule upgrades** for 3 AM and monitor every store from the head office.

> 💡 **What changed**
> 
> Esha stopped treating SNO as a small version of a normal cluster. It is a full cluster with one point of failure, so the plan covered the things that matter on one node: enough CPU and RAM, local storage, and upgrades at a time when a short outage hurts nobody.

Twenty stores went live in the first quarter. When the internet dropped in Siliguri during the Durga Puja rush, billing and price labels kept working and synced with head office once the line came back.

---

## 8. Common Myths

**✅ Pros**

- Reality: SNO is a fully supported OpenShift topology for production edge sites.
- Reality: it runs the same release, operators and APIs as a large cluster.
- Reality: it can use local persistent storage through LVM Storage.
- Reality: OpenShift Local is the tool meant for laptops; SNO targets real servers.

**❌ Cons**

- Myth: SNO is only for demos and cannot run production.
- Myth: SNO is a stripped down OpenShift without operators.
- Myth: SNO cannot run stateful apps because there is no shared storage.
- Myth: SNO is the same thing as running OpenShift on a laptop.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using a server below 8 cores and 16 GB | The install stalls or the platform starves apps | Meet the minimum and add headroom for apps |
| installationDisk as /dev/sda or /dev/nvme0n1 | Disk names can change and RHCOS lands on the wrong disk | Use a /dev/disk/by-id path |
| Expecting zero downtime upgrades | Every app stops when the node reboots | Schedule upgrades in a quiet window |
| Putting app data on the OS disk | Apps and the platform fight for one disk | Give LVM Storage its own disk |
| Treating SNO as highly available | One hardware fault takes the site down | Use compact or HA clusters where uptime matters |

---

## 10. Interview Questions on This Topic

SNO questions come up for edge, telecom and retail platform roles, and as a trade off question in system design rounds.

| Question | What a strong answer includes |
|---|---|
| What is Single Node OpenShift? | One node with control plane and worker roles, full OpenShift, no HA |
| What are the minimum requirements? | 8 vCPU, 16 GB RAM, 120 GB disk, plus headroom for apps |
| How does SNO install without a bootstrap machine? | Bootstrap in place: bootstrap runs in memory, writes RHCOS to disk, reboots |
| How do you give apps storage on SNO? | LVM Storage operator, LVMCluster on a local disk, lvms-vg1 storage class |
| When would you not use SNO? | When the site must survive a node failure or zero downtime upgrades |

#### A weak answer and a strong one

> Single Node OpenShift is OpenShift on one node for small setups.

> SNO runs the control plane and worker roles on one server, so you get the full OpenShift API and operators with no load balancer or VIPs, but no high availability: a reboot or upgrade takes every app down. It needs at least 8 vCPU, 16 GB and 120 GB. I installed it with bootstrap in place on store servers, used LVM Storage for local volumes and scheduled upgrades at 3 AM.

The strong answer explains the topology, names the trade off honestly and shows how the candidate designed around it.

---

## 11. Try This Today

You can try SNO for free with a Red Hat developer account and a machine with at least 8 cores and 16 GB of RAM to spare.

- **Create the cluster:** in `console.redhat.com`, choose *Create cluster*, *Datacenter*, then the Assisted Installer and tick the single node option.
- **Boot it:** download the discovery ISO and boot a KVM, VirtualBox or VMware VM with 8 vCPU, 16 GB RAM and a 120 GB disk.
- **Explore:** run `oc get nodes` and note the three roles, then `oc get clusteroperators`.
- **No spare hardware?:** build the bootstrap in place ISO from section 5 anyway and read `bootstrap-in-place-for-live-iso.ign` with `jq .`.

---

## 12. Key Takeaways

- SNO runs the control plane and worker roles on one machine with the full OpenShift API.
- There is no high availability: a reboot or upgrade takes every app down.
- Plan at least 8 vCPU, 16 GB RAM and 120 GB disk, plus room for your apps.
- Bootstrap in place lets one machine install itself with no bootstrap host.
- LVM Storage gives SNO local persistent volumes through the lvms-vg1 storage class.
- Next up is **OpenShift Local**, which runs a small OpenShift cluster inside a VM on your own laptop for learning and development.
