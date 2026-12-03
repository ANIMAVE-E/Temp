# Kubernetes + VM workloads

*OpenShift › OpenShift Virtualization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-kubernetes-vm-workloads

Tejas was a platform engineer at a logistics company in Pune that moved about 2 lakh parcels a day. Fourteen Spring Boot microservices already ran on OpenShift. The one thing that did not was the billing database: a PostgreSQL server inside a RHEL virtual machine on an old hypervisor cluster two racks away, managed by a different team with a different console.

Every new service that needed billing data meant a firewall ticket, and those tickets took three working days. At month end the invoice run pushed about 3,000 orders a minute through `order-api`, and each query crossed two firewalls and a load balancer, adding roughly 40 ms per call. Then the renewal quote for the hypervisor licences arrived at ₹38 lakh a year. The database team would not containerise PostgreSQL yet. Tejas was asked a simple question: can the VM just live inside OpenShift, next to the pods that use it?

![Map of this topic. A black header node, Kubernetes plus VM workloads, points to six parts: VMs as Kubernetes objects, VirtualMachine and pods. Services for both, one DNS name and one port. Why run both, legacy and new side by side. NetworkPolicy and migration, same rules and live moves. The VM manifest, disks, network and labels. Interview questions, what they really ask.](../images/openshift-kubernetes-vm-workloads/1796022565493-289918368.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Kubernetes + VM Workloads Means

> 💡 **In one line**
> 
> Running Kubernetes and VM workloads together means your containers and your virtual machines live in the same OpenShift cluster, in the same namespaces, scheduled by the same scheduler and connected through the same Services, NetworkPolicies and storage, so a pod can talk to a VM exactly as it talks to another pod.

OpenShift Virtualization, built on the upstream KubeVirt project, adds custom resources such as `VirtualMachine` and `VirtualMachineInstance` to the cluster. Each running VM is wrapped in an ordinary pod called `virt-launcher`. Because it is a pod, everything you already know about labels, Services, quotas, RBAC and network policies applies to it.

The point is not to turn VMs into containers. The guest still has its own kernel, its own disk and its own operating system. What changes is that you manage it with the same tools, the same YAML and the same GitOps flow as the rest of your applications.

---

## 2. Why Teams Run Both Side by Side

Very few companies can rewrite everything into containers at once. Mixing the two is usually a phase that lasts years, and that is fine.

| Situation | Why a VM stays a VM | What running it on OpenShift gives you |
|---|---|---|
| Legacy database or ERP | Vendor support only on a full OS | Pods reach it through a Service, no firewall tickets |
| Windows Server app | Needs a Windows kernel | Same cluster, same monitoring, same RBAC |
| App with a custom kernel module | Containers share the host kernel | Own kernel inside the guest |
| Slow migration of a monolith | Rewrite takes many quarters | Split services out one by one next to the VM |
| Licence or hypervisor exit | Workload is fine, platform is costly | One platform team, one support contract |

---

## 3. How a VM Becomes a Kubernetes Object

When you create a `VirtualMachine`, a chain of controllers turns it into a running guest. You never start QEMU by hand.

![Flow from top to bottom: a VirtualMachine object created with oc apply minus f vm.yaml. Then virt-controller, which creates a VMI and a pod. Then the virt-launcher pod, highlighted in yellow, scheduled like any pod. Then virt-handler on the node, which starts libvirt and QEMU. At the bottom, in black, the guest OS running on KVM, RHEL 9 with PostgreSQL.](../images/openshift-kubernetes-vm-workloads/1796022566351-886165018.png)

*The VM runs inside a normal pod, so the Kubernetes scheduler places it like any other workload.*

- **VirtualMachine (VM):** the long lived definition, like a Deployment. It survives restarts and holds `runStrategy`.
- **VirtualMachineInstance (VMI):** the running instance, like a pod. It disappears when the VM stops.
- **virt-controller:** a cluster wide controller that watches VMs and creates VMIs and launcher pods.
- **virt-launcher:** one pod per running VM. It holds the cgroups, network and volumes for that guest.
- **virt-handler:** a DaemonSet pod on each node that talks to libvirt and actually starts the guest on KVM.

The labels you put under `spec.template.metadata.labels` are copied onto the launcher pod. That small detail is what lets Services and NetworkPolicies select a VM.

---

## 4. Defining the VM Next to Your Deployments

Tejas created the VM in the same `logistics` namespace as `order-api`. The root disk is cloned from the RHEL 9 boot source that OpenShift Virtualization keeps in the `openshift-virtualization-os-images` namespace.

```yaml
apiVersion: kubevirt.io/v1
kind: VirtualMachine
metadata:
  name: billing-db
  namespace: logistics
spec:
  runStrategy: Always
  dataVolumeTemplates:
    - metadata:
        name: billing-db-root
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
        tier: database
    spec:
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
            - name: cloudinit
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
            name: billing-db-root
        - name: cloudinit
          cloudInitNoCloud:
            userData: |
              #cloud-config
              user: cloud-user
              ssh_authorized_keys:
                - ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIExample tejas@laptop
```

*vm.yaml: a 4 core, 16 GiB RHEL 9 VM on the pod network with labels that Services can select.*

- **runStrategy: Always:** keep the VM running and restart it if it stops, the modern replacement for `running: true`.
- **dataVolumeTemplates:** creates a PVC named `billing-db-root` and fills it from the `rhel9` DataSource.
- **labels:** `app: billing-db` lands on the launcher pod, which is what the Service will match.
- **masquerade with pod: {}:** puts the VM on the normal pod network behind NAT, so it gets cluster DNS and works with Services and live migration.
- **cloudInitNoCloud:** adds the `cloud-user` login and an SSH key on first boot.

```bash
oc apply -f vm.yaml
oc get vm,vmi -n logistics
```

*Create the VM, then list both the definition and the running instance.*

```plaintext
virtualmachine.kubevirt.io/billing-db created

NAME                                    AGE   STATUS    READY
virtualmachine.kubevirt.io/billing-db   6m    Running   True

NAME                                            AGE   PHASE     IP            NODENAME               READY
virtualmachineinstance.kubevirt.io/billing-db   4m    Running   10.128.4.37   worker-2.ocp.example   True
```

This is how it looks on an OpenShift 4.x cluster with OpenShift Virtualization installed; your IPs and node names will differ.

---

## 5. Connecting Pods and VMs With a Service

The pods should never use the VM's IP directly. A Service gives the VM a stable name, exactly as it does for a Deployment.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: billing-db
  namespace: logistics
spec:
  selector:
    app: billing-db
  ports:
    - name: postgres
      port: 5432
      targetPort: 5432
      protocol: TCP
```

*svc.yaml: a ClusterIP Service that selects the VM through its launcher pod label.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-api
  namespace: logistics
spec:
  replicas: 3
  selector:
    matchLabels:
      app: order-api
  template:
    metadata:
      labels:
        app: order-api
    spec:
      containers:
        - name: order-api
          image: quay.io/example/order-api:2.4.1
          ports:
            - containerPort: 8080
          env:
            - name: DB_HOST
              value: billing-db.logistics.svc.cluster.local
            - name: DB_PORT
              value: "5432"
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
            limits:
              memory: 1Gi
```

*deploy.yaml: order-api points at the Service DNS name, not an IP address.*

The Service name `billing-db.logistics.svc.cluster.local` resolves to a ClusterIP, and traffic is sent to whatever launcher pod currently carries the label. If the VM restarts on another node, the name stays the same.

![Request flow in two rows. First row: the order-api pod calls billing-db port 5432. The Service, highlighted in yellow, selects app equals billing-db. The NetworkPolicy, highlighted in yellow, allows app equals order-api. Second row: the virt-launcher pod with IP 10.128.4.37, then PostgreSQL in the VM, in black, listening on 5432.](../images/openshift-kubernetes-vm-workloads/1796022567073-750247765.png)

*A pod reaches the VM through the same Service and NetworkPolicy path it uses to reach any other pod.*

#### Locking it down with a NetworkPolicy

Because the launcher pod has the label `app: billing-db`, a standard NetworkPolicy protects the VM. Only `order-api` pods may reach port 5432.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: billing-db-from-order-api
  namespace: logistics
spec:
  podSelector:
    matchLabels:
      app: billing-db
  policyTypes:
    - Ingress
  ingress:
    - from:
        - podSelector:
            matchLabels:
              app: order-api
      ports:
        - protocol: TCP
          port: 5432
```

*np.yaml: ingress to the VM only from order-api pods on TCP 5432.*

> **Note**
> 
> NetworkPolicy works on VMs attached to the pod network. If you attach a VM to a secondary network through Multus and a bridge on the node, that traffic does not pass through the pod network policies, so it needs its own controls.

---

## 6. Day 2: Checking, Moving and Scheduling the VM

Tejas wrote a small script that the on call engineer can run to see the whole chain in one go.

```bash
#!/usr/bin/env bash
set -euo pipefail
ns="${1:-logistics}"
vm="${2:-billing-db}"
echo "VM status:"
oc get vm "$vm" -n "$ns"
echo "Running instance and node:"
oc get vmi "$vm" -n "$ns" -o wide
echo "Launcher pod:"
oc get pods -n "$ns" -l "vm.kubevirt.io/name=$vm" -o wide
echo "Service endpoints:"
oc get endpointslices -n "$ns" -l "kubernetes.io/service-name=$vm"
```

*check.sh: VM, instance, launcher pod and Service endpoints for one VM. Run it as ./check.sh logistics billing-db.*

```plaintext
VM status:
NAME         AGE   STATUS    READY
billing-db   2d    Running   True
Running instance and node:
NAME         AGE   PHASE     IP            NODENAME               READY   LIVE-MIGRATABLE   PAUSED
billing-db   2d    Running   10.128.4.37   worker-2.ocp.example   True    True
Launcher pod:
NAME                             READY   STATUS    RESTARTS   AGE   IP            NODE                   NOMINATED NODE   READINESS GATES
virt-launcher-billing-db-x7k2p   1/1     Running   0          2d    10.128.4.37   worker-2.ocp.example   <none>           <none>
Service endpoints:
NAME               ADDRESSTYPE   PORTS   ENDPOINTS     AGE
billing-db-4hq9z   IPv4          5432    10.128.4.37   2d
```

#### Live migration before node maintenance

When worker-2 needs patching, the VM can move to another node while PostgreSQL keeps running. Live migration needs the disk on storage that supports `ReadWriteMany`, such as OpenShift Data Foundation Ceph RBD in block mode.

```bash
virtctl migrate billing-db -n logistics
oc get vmim -n logistics
oc get vmi billing-db -n logistics
```

*Ask KubeVirt to move the running VM, watch the migration object, then check the new node.*

```plaintext
VM billing-db was scheduled to migrate
NAME                        PHASE       VMI
kubevirt-migrate-vm-8m2tq   Succeeded   billing-db
NAME         AGE   PHASE     IP            NODENAME               READY
billing-db   2d    Running   10.131.2.19   worker-4.ocp.example   True
```

The pod IP changed because a new launcher pod was created on worker-4. `order-api` did not notice, because it talks to the Service, and the endpoint slice was updated automatically. When you drain a node with `oc adm drain`, VMs with an eviction strategy of `LiveMigrate` are migrated the same way.

---

## 7. Pods and VMs Compared

|  | Pod (container) | VM on OpenShift Virtualization |
|---|---|---|
| Kernel | Shares the node kernel | Own guest kernel on KVM |
| Main object | Deployment, StatefulSet | VirtualMachine |
| Running unit | Pod | VMI inside a virt-launcher pod |
| Start time | Seconds | Tens of seconds to minutes |
| Moving to another node | Pod is replaced | Live migration keeps it running |
| Reaching it from other apps | Service with a label selector | Same, using template labels |
| Storage | PVC | PVC, usually created by a DataVolume |
| Shell access | oc exec, oc rsh | virtctl console, virtctl ssh |

---

## 8. Tejas's Cutover, Done Properly

Here is how the billing database left the old hypervisor without a long outage.

1. **Prepare the namespace:** confirm OpenShift Virtualization is healthy with `oc get hyperconverged -n openshift-cnv` and that an RWX storage class exists.
2. **Create the VM:** apply `vm.yaml` and install PostgreSQL 16 with the same settings as the old server.
3. **Copy data:** set up streaming replication from the old server to the new VM, so the copy stays current.
4. **Add the Service and NetworkPolicy:** apply `svc.yaml` and `np.yaml`, then test from a pod with `pg_isready -h billing-db -p 5432`.
5. **Switch the apps:** change `DB_HOST` in `order-api` to the Service name and roll it out during a 10 minute window.
6. **Retire the old VM:** promote the new database, stop replication and shut down the old server a week later.

> 💡 **What changed**
> 
> The database did not change at all. It is still PostgreSQL in a RHEL VM. What changed is where it lives: inside the same namespace as its callers, reachable by a Service name, protected by a NetworkPolicy and moved by live migration. The firewall ticket queue for billing went from three days to zero, the extra 40 ms per query disappeared, and the hypervisor licence was not renewed.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: the VM keeps its own kernel and OS; only the management layer changes.
- Reality: pods and VMs share Services, DNS and NetworkPolicy on the pod network.
- Reality: live migration keeps the guest running while the node is patched.
- Reality: mixing both is a normal long term setup, not a failed migration.

**❌ Cons**

- Myth: OpenShift Virtualization converts your VM into a container image.
- Myth: VMs need a separate network design to talk to pods.
- Myth: a VM on Kubernetes restarts every time a node is drained.
- Myth: if anything still runs as a VM, the move to containers has failed.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hard coding the VM's pod IP | IP changes after restart or migration | Always use a Service name |
| Labels only on the VM metadata | Service finds no endpoints | Put labels under spec.template.metadata |
| Root disk on RWO storage | Live migration is refused | Use an RWX storage class for migratable VMs |
| Bridge binding on the pod network | VM cannot live migrate | Use masquerade for the pod network |
| No NetworkPolicy for the VM | Every pod in the cluster can reach the database | Select the VM label in a policy |

---

## 10. Interview Questions on This Topic

Platform and OpenShift roles ask these more now that many companies are leaving older hypervisors.

| Question | What a strong answer includes |
|---|---|
| How does a VM run on Kubernetes? | VirtualMachine, VMI, virt-launcher pod, virt-handler, QEMU on KVM |
| How does a pod reach a VM? | Template labels on the launcher pod, a Service selector, cluster DNS |
| Can NetworkPolicy protect a VM? | Yes on the pod network; secondary Multus networks need other controls |
| What does live migration need? | RWX storage, masquerade networking, capacity on another node |
| When keep a VM instead of containerising? | Own kernel, vendor support, Windows, a phased rewrite |

#### A weak answer and a strong one

> OpenShift can run VMs too, so you can put old apps there and the pods can use them.

> In OpenShift Virtualization each VM runs inside a virt-launcher pod, so the labels under spec.template become pod labels. I put a ClusterIP Service in front of our PostgreSQL VM, pointed the Spring Boot pods at its DNS name and added a NetworkPolicy so only order-api could reach port 5432. With RWX storage and masquerade networking the VM live migrates during node patching, and the apps never notice because they use the Service, not the pod IP.

The strong answer explains the mechanism, shows the exact objects used and ends with the operational result. Interviewers often follow up on RWX storage or Multus, and this answer is ready for both.

---

## 11. Try This Today

You do not need bare metal to practise. Upstream KubeVirt, which OpenShift Virtualization is built on, runs on minikube on your laptop, and the same YAML patterns apply.

- **Start a cluster:** `minikube start --cpus 4 --memory 8g`, then `minikube addons enable kubevirt` and wait for the kubevirt pods to be Running.
- **Install virtctl:** download it from the KubeVirt GitHub releases for your OS, or use `kubectl krew install virt`.
- **Create a tiny VM:** use the `quay.io/kubevirt/cirros-container-disk-demo` container disk with labels `app: demo-vm` under `spec.template.metadata.labels`.
- **Mix it with a pod:** run `kubectl run client --image=busybox:1.36 --restart=Never -- sleep 3600`, add a Service on port 22 for the VM, and test with `kubectl exec client -- nc -zv demo-vm 22`.
- **Then explore:** `kubectl get vm,vmi,pods` and find the launcher pod that carries your VM's labels.

---

## 12. Key Takeaways

- OpenShift Virtualization runs each VM inside a virt-launcher pod, so VMs and containers share one cluster and one way of working.
- Labels under spec.template.metadata.labels reach the launcher pod and let Services and NetworkPolicies select the VM.
- Apps should reach a VM through a Service name, never its pod IP, which changes after restarts and migrations.
- Live migration needs RWX storage and masquerade networking on the pod network.
- Running both side by side is a normal way to retire an old hypervisor while modernising step by step.
- Next up is **Compliance Operator**, which starts the security and compliance module by showing how OpenShift scans a cluster against standards and reports what fails.
