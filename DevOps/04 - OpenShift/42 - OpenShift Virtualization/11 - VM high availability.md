# VM high availability

*OpenShift › OpenShift Virtualization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-vm-high-availability

Aadhya was the platform engineer at a logistics company in Pune that ran 14 warehouses across Maharashtra and Gujarat. Earlier that year the team had moved 60 virtual machines from VMware to OpenShift Virtualization, including the warehouse management system: one RHEL 9 VM for the app and one for its PostgreSQL database. About 1,800 handheld scanners talked to that app all day. On VMware, vSphere HA used to restart VMs from a dead host in about three minutes, and everyone assumed OpenShift would do the same.

On the last night of the month, at 11:40 PM, the power supply of worker-3 failed. Both WMS VMs were on it. The node went NotReady, and then nothing happened. The VMs sat there, their virt-launcher pods stuck in Terminating, for 47 minutes, until Aadhya logged in, confirmed with the data centre team that the server was really off, and force deleted the pods. Forty trucks waited at loading bays. The next morning the operations head asked one question: why did the new platform not restart anything on its own?

![Map of this topic. A black header node reads VM high availability and points to six parts in a dashed box. What VM HA means, at two levels. Run strategies, which decide when a VM comes back. Storage and maintenance, RWX disks and live migration. Fencing a dead node, with NHC and SNR. Two VMs, one Service, with anti-affinity and a watchdog. Interview questions, what they really ask.](../images/openshift-vm-high-availability/1796028317268-768318040.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What VM High Availability Means

> 💡 **In one line**
> 
> VM high availability on OpenShift is the set of settings and operators that bring a virtual machine back automatically after a crash, a hung guest or a dead node, and that keep the service running while it happens, ideally by running more than one VM behind a Service.

There are two levels, and it helps to keep them apart:

- **Infrastructure level HA:** the platform restarts the same VM elsewhere after a failure, with a few minutes of downtime. This is what vSphere HA did.
- **Application level HA:** two or more VMs run the same service on different nodes behind a Service, so one can die and users barely notice.

On OpenShift Virtualization, infrastructure level HA needs four things together: the VM's **run strategy**, **fencing** of failed nodes, **shared storage** for the disks and a sensible **eviction strategy** for planned work. Aadhya's cluster had only the first.

---

## 2. What Happens When a Node Dies

Every running VM lives inside a `virt-launcher` pod on one node. When that node stops responding, the control plane cannot tell a powered off node from one that is alive but cut off from the network. Starting the VM elsewhere while the old copy still writes to the disk would corrupt it. This is the **split brain** problem.

So Kubernetes plays safe. After the default 300 second toleration, it marks the pods on the dead node for deletion, but the deletion cannot finish until the kubelet on that node confirms it. That is why Aadhya's pods stayed in Terminating.

```bash
oc get nodes
oc get pods -n wms -o wide
```

*What Aadhya saw at midnight on OpenShift 4.18. Your names will differ.*

```plaintext
NAME                        STATUS     ROLES    AGE    VERSION
worker-1.ocp.pune.example   Ready      worker   212d   v1.31.6
worker-2.ocp.pune.example   Ready      worker   212d   v1.31.6
worker-3.ocp.pune.example   NotReady   worker   212d   v1.31.6

NAME                             READY   STATUS        RESTARTS   AGE   IP            NODE
virt-launcher-wms-app-k4c9t      1/1     Terminating   0          9d    10.130.4.21   worker-3.ocp.pune.example
virt-launcher-wms-db-7xk2p       1/1     Terminating   0          9d    10.130.4.18   worker-3.ocp.pune.example
```

The fix is **fencing**: something must prove the failed node is truly isolated, by rebooting or powering it off, before workloads move. Once fencing is in place, the flow looks like this.

![Node failure flow from top to bottom. A worker node loses power and VM wms-db stops answering. The node turns NotReady, with status Unknown in about a minute. In yellow, Node Health Check waits 300 seconds, then asks for remediation. In yellow, Self Node Remediation fences the node: the node reboots and gets the out of service taint. The pods and volumes are released and the old virt-launcher pod is deleted. In black, the VM starts on a healthy node with the same disk and a new VMI.](../images/openshift-vm-high-availability/1796028318078-651915325.png)

*Automatic failover needs a fencing step. Without it, OpenShift waits for a human.*

---

## 3. Run Strategies: Should the VM Come Back?

A `VirtualMachine`'s `runStrategy` tells the VM controller what to do when the running instance, the `VirtualMachineInstance` or VMI, goes away. The older `spec.running` field is deprecated.

| runStrategy | After a crash or node failure | After the guest shuts itself down | Good for |
|---|---|---|---|
| Always | Starts a new VMI | Starts it again | Servers that must always run |
| RerunOnFailure | Starts a new VMI | Stays stopped | VMs that admins shut down from inside |
| Manual | Stays stopped | Stays stopped | Lab VMs started by hand with virtctl |
| Halted | Not running at all | Not running at all | Keeping a VM defined but off |

Here is the database VM after Aadhya's changes.

```yaml
apiVersion: kubevirt.io/v1
kind: VirtualMachine
metadata:
  name: wms-db
  namespace: wms
spec:
  runStrategy: Always
  template:
    metadata:
      labels:
        app: wms-db
    spec:
      evictionStrategy: LiveMigrate
      domain:
        cpu:
          cores: 4
        memory:
          guest: 16Gi
        devices:
          disks:
            - name: rootdisk
              disk:
                bus: virtio
          watchdog:
            name: wd0
            i6300esb:
              action: poweroff
      volumes:
        - name: rootdisk
          persistentVolumeClaim:
            claimName: wms-db-root
```

*runStrategy Always brings it back, LiveMigrate moves it during drains, and the watchdog catches a hung guest.*

---

## 4. Fencing With Node Health Check and Self Node Remediation

Red Hat ships fencing as a set of operators known as Workload Availability for Red Hat OpenShift. They install into the `openshift-workload-availability` namespace from the console's operator catalog.

- **Node Health Check Operator (NHC):** decides when a node has been unhealthy long enough to act.
- **Self Node Remediation Operator (SNR):** an agent on every node. A node cut off from the API server and its peers reboots itself. No extra hardware needed.
- **Fence Agents Remediation Operator (FAR):** powers off the node through its management board, such as IPMI or Redfish. Common on bare metal.
- **MachineHealthCheck:** on clusters that use the Machine API, deletes the failed Machine and creates a new one.

Aadhya's servers were bare metal, and the team chose SNR because it needed no BMC credentials.

```yaml
apiVersion: remediation.medik8s.io/v1alpha1
kind: NodeHealthCheck
metadata:
  name: nhc-worker-default
spec:
  minHealthy: 51%
  selector:
    matchExpressions:
      - key: node-role.kubernetes.io/worker
        operator: Exists
  remediationTemplate:
    apiVersion: self-node-remediation.medik8s.io/v1alpha1
    kind: SelfNodeRemediationTemplate
    name: self-node-remediation-automatic-strategy-template
    namespace: openshift-workload-availability
  unhealthyConditions:
    - type: Ready
      status: "False"
      duration: 300s
    - type: Ready
      status: Unknown
      duration: 300s
```

*A worker that stays NotReady or Unknown for 5 minutes gets remediated, while at least 51% of workers are healthy.*

- **unhealthyConditions:** how long a bad Ready condition must last. Shorter means faster failover but more reboots during network blips.
- **minHealthy:** a safety brake. If half the cluster looks sick, the problem is probably the network, and mass reboots would make it worse.
- **Automatic strategy:** after the node is safely rebooted, SNR adds the `node.kubernetes.io/out-of-service` taint, so Kubernetes force deletes its pods and detaches their volumes.

---

## 5. Storage and Planned Maintenance

A VM can only restart on another node if its disk is reachable from that node. This decides more about HA than any YAML field.

| Disk storage | Restart elsewhere after node failure | Live migration | Typical use |
|---|---|---|---|
| OpenShift Data Foundation Ceph RBD, RWX block | Yes | Yes | Production VMs |
| Other CSI network storage with RWX | Yes | Yes | Vendor arrays, check support |
| Network storage with RWO only | Yes, once the volume is released | No | When RWX is not offered |
| LVM Storage on local disks | No, the data is on the dead node | No | Single node and edge clusters |
| hostpath provisioner | No | No | Labs and scratch disks |

Half of Aadhya's VMs had been created on LVM Storage during the migration. Those could never fail over, whatever the run strategy said, so moving them to ODF block volumes came first.

#### Draining a node without downtime

With `evictionStrategy: LiveMigrate`, a drain does not kill the VM. KubeVirt live migrates it to another node while it keeps running, and a PodDisruptionBudget stops the old pod being removed early. The HyperConverged resource can set this as a cluster wide default.

```bash
oc adm drain worker-2.ocp.pune.example --ignore-daemonsets --delete-emptydir-data --timeout=15m
oc get vmim -n wms
```

*Drain a node for patching, then list the migrations it triggered.*

```plaintext
node/worker-2.ocp.pune.example cordoned
evicting pod wms/virt-launcher-wms-db-q8z4n
pod/virt-launcher-wms-db-q8z4n evicted
node/worker-2.ocp.pune.example drained

NAME                        PHASE       VMI
kubevirt-evacuation-7dkqp   Succeeded   wms-db
```

> **Note**
> 
> Live migration needs RWX storage and a VM that is live migratable. Check the `LIVE-MIGRATABLE` column of `oc get vmi -o wide` before a maintenance window, not during it.

---

## 6. Two VMs Are Better Than One

Even with perfect fencing, a restart means a few minutes of downtime. The WMS app tier was stateless, so Aadhya ran two copies on different nodes.

![Application level HA. At the top, 1,800 warehouse handheld scanners call the Service wms-app, shown in yellow, which selects VMs with the label app: wms-app. The Service sends traffic to two VMs: wms-app-a on worker-1 and wms-app-b on worker-2. Both app VMs connect to VM wms-db, shown in black, whose disk is on ODF so it can restart on any node.](../images/openshift-vm-high-availability/1796028318874-393394473.png)

*Two app VMs on different nodes keep serving when one node dies. The database VM relies on fencing and shared storage.*

```yaml
apiVersion: kubevirt.io/v1
kind: VirtualMachine
metadata:
  name: wms-app-a
  namespace: wms
spec:
  runStrategy: Always
  template:
    metadata:
      labels:
        app: wms-app
    spec:
      evictionStrategy: LiveMigrate
      affinity:
        podAntiAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
            - labelSelector:
                matchLabels:
                  app: wms-app
              topologyKey: kubernetes.io/hostname
      domain:
        cpu:
          cores: 2
        memory:
          guest: 8Gi
        devices:
          disks:
            - name: rootdisk
              disk:
                bus: virtio
      volumes:
        - name: rootdisk
          persistentVolumeClaim:
            claimName: wms-app-a-root
---
apiVersion: v1
kind: Service
metadata:
  name: wms-app
  namespace: wms
spec:
  selector:
    app: wms-app
  ports:
    - name: http
      port: 80
      targetPort: 8080
```

*wms-app-b is the same apart from its name and disk.*

Labels in `spec.template.metadata.labels` are copied to the virt-launcher pod, so the anti-affinity rule and the Service treat VMs like normal pods. With only two workers, use `preferredDuringSchedulingIgnoredDuringExecution` instead, or a restarted VM may have nowhere to go.

---

## 7. Catching a Hung Guest With a Watchdog

A hung guest is quiet: the VM is *Running* as far as OpenShift knows, but the kernel inside has frozen. The `i6300esb` watchdog device in the `wms-db` manifest handles this. A daemon inside the guest pets it regularly, and if the petting stops, the device takes the configured action.

```bash
sudo dnf install -y watchdog
echo 'watchdog-device = /dev/watchdog' | sudo tee -a /etc/watchdog.conf
sudo systemctl enable --now watchdog
```

*Run inside the RHEL 9 guest.*

With `action: poweroff` and `runStrategy: Always`, a frozen guest is powered off and the VM controller starts it again within seconds. Aadhya tested it on a staging copy by crashing the guest with `echo c | sudo tee /proc/sysrq-trigger`.

---

## 8. Aadhya's Failover Drill

Two weeks later, Aadhya ran a drill on a Saturday morning. This is what the platform now does on its own:

1. **08:00:00** worker-1 is powered off from its management board. wms-app-a and wms-db were on it.
2. **08:00:00 onward** the Service sends every scanner request to wms-app-b on worker-2. No scanner errors.
3. **About 08:01** worker-1 shows NotReady.
4. **About 08:06** Node Health Check passes its 300 second window and creates a SelfNodeRemediation for worker-1.
5. **About 08:07** SNR adds the out of service taint, the old pods are deleted and their volumes released.
6. **About 08:08** wms-db and wms-app-a start on worker-3 from the same ODF disks.

```bash
oc get selfnoderemediation -n openshift-workload-availability
oc get vmi -n wms
```

*Checked during the drill. Note the young ages of the new VMIs.*

```plaintext
NAME                        AGE
worker-1.ocp.pune.example   2m40s

NAME        AGE     PHASE     IP            NODENAME                    READY
wms-app-a   1m52s   Running   10.131.2.49   worker-3.ocp.pune.example   True
wms-app-b   9d      Running   10.129.0.33   worker-2.ocp.pune.example   True
wms-db      2m14s   Running   10.131.2.47   worker-3.ocp.pune.example   True
```

The database was down for about eight minutes and PostgreSQL recovered cleanly, because no second copy had ever touched the disk. The app tier never went down. The 47 minute outage had become an eight minute database blip with no human involved.

> 💡 **What changed**
> 
> OpenShift did not get better at guessing. Aadhya gave it the three things it needs to act safely: a way to prove a node is dead, disks that any node can reach, and VMs that are allowed to come back. Then the important service got a second copy, so a dead node stopped meaning downtime.

---

## 9. Myths and Mistakes

#### Myth vs reality

**✅ Pros**

- Reality: OpenShift restarts VMs from a dead node only after the node is fenced.
- Reality: runStrategy Always restarts the VM, but only if its disk is reachable from another node.
- Reality: live migration handles planned work; failures need fencing and a restart.
- Reality: a running VM can still be frozen inside; a watchdog catches that.

**❌ Cons**

- Myth: OpenShift Virtualization behaves like vSphere HA straight after install.
- Myth: setting runStrategy Always is all the HA a VM needs.
- Myth: live migration protects a VM when its node suddenly dies.
- Myth: if the VMI shows Running, the guest is healthy.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No fencing operator installed | VMs on a dead node wait for a human | Install Node Health Check with SNR or FAR |
| VM disks on local storage | VM cannot start anywhere else | Use RWX network storage such as ODF |
| Force deleting pods before the node is off | Two copies write to one disk | Confirm the node is powered off first |
| Very short NHC durations | Nodes reboot during short network blips | Start at 300s and tune with drills |
| Both app VMs on the same node | One failure takes both down | Add pod anti-affinity on the VM template |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why does a VM not restart at once when its node dies? | Split brain risk; pods cannot be deleted until the node is fenced |
| Always vs RerunOnFailure? | Both restart after failures; only Always restarts after a guest shutdown |
| How do you fence nodes on OpenShift? | Node Health Check with Self Node Remediation, FAR or MachineHealthCheck |
| Live migration vs failover? | Migration is planned and needs RWX; failover is a restart after a crash |
| How do you avoid downtime, not just shorten it? | Two or more VMs, anti-affinity, a Service, replication for data |

#### A weak answer and a strong one

> OpenShift has high availability built in, so if a node goes down the VMs move to another node automatically.

> VM failover on OpenShift needs fencing. Without it, pods on a dead node stay Terminating because a split brain could corrupt the disk. I use Node Health Check with Self Node Remediation, keep VM disks on RWX ODF storage, set runStrategy Always and LiveMigrate for drains, and add a watchdog for hung guests. For services that cannot take minutes of downtime, I run two VMs with anti-affinity behind a Service. In our drill the app tier stayed up and the database came back in about eight minutes.

---

## 11. Try This Today

You can try the VM side of this for free with open source KubeVirt, the upstream project behind OpenShift Virtualization, on minikube.

- **Set up:** follow the KubeVirt minikube quickstart, which installs the operator and `virtctl`.
- **Create a VM:** use the quickstart's small CirrOS VM, but set `runStrategy: Always`.
- **Shut it down from inside:** log in with `virtctl console`, run `sudo poweroff` and watch `kubectl get vmi -w` start a new instance.
- **Compare:** change to `RerunOnFailure`, repeat, and note that the VM now stays stopped.

---

## 12. Key Takeaways

- Infrastructure level HA restarts a VM after a failure; application level HA keeps the service up with more than one VM.
- A VM on a dead node only moves after the node is fenced, through Node Health Check with SNR, FAR or a MachineHealthCheck.
- runStrategy Always or RerunOnFailure decides whether the VM comes back, and RWX network storage decides where it can.
- LiveMigrate eviction keeps VMs running through drains, and a watchdog catches guests that hang.
- Aadhya turned a 47 minute outage into an eight minute database blip with no app downtime.
- Next up is **Kubernetes + VM workloads**, which shows how VMs and containers share one cluster, one network and one set of tools.
