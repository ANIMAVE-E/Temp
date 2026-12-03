# VM networking

*OpenShift › OpenShift Virtualization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-vm-networking

Vanya was a platform engineer at a general insurance company in Pune. The team had just moved 38 virtual machines from an ageing VMware cluster onto OpenShift Virtualization, and the move had gone well until a Monday morning. The claims application, a RHEL 9 VM, sent every approved claim to a partner bank over a private link. The bank's firewall allowed exactly one source address, 172.20.120.45 on VLAN 120, and nothing else.

On OpenShift, the VM came up on the default pod network. Inside the guest it had the address 10.0.2.2, and its traffic left the cluster through the node with a completely different source IP. The bank's firewall dropped every request. For 90 minutes, 3,200 approved claims sat in a queue while customers waited for money and the call centre phones did not stop. Vanya had treated the VM like a pod, and a VM that lives on a real company network often needs more than a pod network.

![Map of this topic. A black header node, VM networking, points to six parts in a dashed box. Default pod network, masquerade NAT. Secondary networks, NAD and Multus. Interface bindings, how each NIC connects. Exposing a VM, Service, Route and NodePort. Bridges on nodes, NMState builds br1. And interview questions, what they really ask, in grey.](../images/openshift-vm-networking/1796028175274-146771501.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What VM Networking Means in OpenShift

> 💡 **In one line**
> 
> VM networking in OpenShift Virtualization is how a virtual machine's network cards are connected, either to the cluster pod network like any pod, or through Multus to extra networks such as a VLAN on the physical datacenter network.

Every VM in OpenShift Virtualization runs inside a pod called `virt-launcher`. That pod has a normal pod IP from OVN-Kubernetes, the default network plugin. The VM is a QEMU process inside that pod, and its virtual network cards have to be plugged into something.

Two fields in the VM spec decide this, and they always come in pairs with the same name:

- **networks:** where the NIC connects. `pod: {}` means the cluster pod network. `multus` means a secondary network described by a NetworkAttachmentDefinition.
- **interfaces:** how the NIC connects, called the binding. `masquerade` puts the VM behind NAT. `bridge` puts the VM directly on a layer 2 network. `sriov` hands the VM a slice of a physical card.

Vanya's VM had only the first kind. It needed both.

---

## 2. The Default: Pod Network With Masquerade

When you create a VM from the console or a template, it gets one NIC named `default` on the pod network with the masquerade binding. Inside the guest, a small DHCP server in virt-launcher always hands out `10.0.2.2/24` with gateway `10.0.2.1`. The pod itself keeps its real pod IP, and NAT translates between the two.

This sounds odd but it has real benefits. Services, Routes and network policies work on the VM exactly as they do for pods, and the VM can live migrate between nodes because the guest address never changes. If you list `ports` on the interface, only those ports are forwarded into the guest; leave the list out and all ports are forwarded.

```bash
oc get vmi -n claims
virtctl console claims-app-01 -n claims
```

*`oc get vmi` shows the running instance and its pod IP. `virtctl console` opens the serial console of the guest.*

```plaintext
NAME            AGE   PHASE     IP            NODENAME                    READY
claims-app-01   6m    Running   10.131.0.48   worker-2.ocp.insure.local   True
```

Inside the RHEL 9 guest, the same NIC tells a different story. This is the output on Vanya's VM; your addresses will match because masquerade always uses this range:

```bash
ip -4 addr show enp1s0
```

```plaintext
2: enp1s0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1400 qdisc fq_codel state UP group default qlen 1000
    inet 10.0.2.2/24 brd 10.0.2.255 scope global dynamic noprefixroute enp1s0
       valid_lft 86313342sec preferred_lft 86313342sec
```

Note the MTU of 1400. OVN-Kubernetes wraps pod traffic in Geneve tunnels, so the pod network MTU is lower than the 1500 of the physical network. Recent OpenShift releases also let a namespace use a user defined network (UDN) as its primary network, which gives VMs an isolated layer 2 segment of their own, but the default for most clusters is still the masquerade setup above.

---

## 3. Interface Bindings Compared

The binding is the most important choice in this topic, because it decides what the outside world sees and whether the VM can move between nodes.

| Binding | Used with | What the guest sees | Live migration | Typical use |
|---|---|---|---|---|
| masquerade | Pod network | Private 10.0.2.2, NAT to the pod IP | Yes | Web apps reached through Services and Routes |
| bridge | Secondary network (Linux bridge or OVN localnet) | A real address on a VLAN or flat network | Yes, on secondary networks | Legacy apps that need a fixed datacenter IP |
| sriov | SR-IOV network from the SR-IOV Network Operator | A virtual function of a physical NIC | Limited, check your release notes | Low latency telecom and trading workloads |
| bridge on pod network | Pod network | The pod IP directly | No, it blocks live migration | Avoid in OpenShift |

Rule of thumb: keep the pod network with masquerade as NIC one, so the VM still works with Services, DNS and monitoring. Add a bridge NIC on a secondary network only when something outside the cluster needs to reach or recognise the VM by a fixed address.

---

## 4. Building a Bridge on the Nodes With NMState

A secondary network needs something on the worker nodes to plug into. In OpenShift you do not SSH into nodes and edit files. You install the **Kubernetes NMState Operator** and describe the node network you want in a `NodeNetworkConfigurationPolicy` (NNCP). The operator applies it on every matching node and rolls back automatically if a node loses connectivity.

Vanya's workers each had a second card, `ens4`, cabled to a switch port configured as a trunk carrying VLANs 110 to 130. This policy turns it into a Linux bridge called `br1`:

```yaml
apiVersion: nmstate.io/v1
kind: NodeNetworkConfigurationPolicy
metadata:
  name: br1-ens4-policy
spec:
  nodeSelector:
    node-role.kubernetes.io/worker: ""
  desiredState:
    interfaces:
      - name: br1
        description: Linux bridge for VM VLANs on ens4
        type: linux-bridge
        state: up
        ipv4:
          enabled: false
        bridge:
          options:
            stp:
              enabled: false
          port:
            - name: ens4
```

*The bridge has no IP of its own. It only carries VM traffic. `nodeSelector` applies it to all workers.*

```bash
oc apply -f br1-ens4-policy.yaml
oc get nncp
oc get nnce
```

*NNCE stands for NodeNetworkConfigurationEnactment, one per node, showing how the policy landed there.*

```plaintext
NAME              STATUS      REASON
br1-ens4-policy   Available   SuccessfullyConfigured

NAME                                        STATUS      STATUS AGE   REASON
worker-0.ocp.insure.local.br1-ens4-policy   Available   2m           SuccessfullyConfigured
worker-1.ocp.insure.local.br1-ens4-policy   Available   2m           SuccessfullyConfigured
worker-2.ocp.insure.local.br1-ens4-policy   Available   3m           SuccessfullyConfigured
```

> **Note**
> 
> Never put the bridge on the NIC that carries the node's own IP unless you really know the node's network layout. A wrong policy on the primary NIC can cut the node off; NMState rolls back, but it is still a scary few minutes.

---

## 5. Attaching the VM to a Secondary Network

Next comes a `NetworkAttachmentDefinition` (NAD) in the VM's namespace. Multus reads it when virt-launcher starts and wires an extra interface from the pod to `br1`, tagged with VLAN 120.

```yaml
apiVersion: k8s.cni.cncf.io/v1
kind: NetworkAttachmentDefinition
metadata:
  name: claims-vlan120
  namespace: claims
  annotations:
    k8s.v1.cni.cncf.io/resourceName: bridge.network.kubevirt.io/br1
spec:
  config: |-
    {
      "cniVersion": "0.3.1",
      "name": "claims-vlan120",
      "type": "bridge",
      "bridge": "br1",
      "vlan": 120,
      "macspoofchk": true,
      "disableContainerInterface": true,
      "preserveDefaultVlan": false
    }
```

*The annotation makes the scheduler place the VM only on nodes that actually have br1. `macspoofchk` stops the guest from faking another MAC address.*

![Path of the secondary network from top to bottom. The VM NIC enp2s0 with 172.20.120.45 inside the guest. Then the NAD claims-vlan120 using the bridge CNI with VLAN 120, in yellow. Then the Linux bridge br1 created by an NNCP, in yellow. Then the physical NIC ens4 on a switch trunk port. At the bottom, in black, the datacenter VLAN 120 where the partner firewall sees the real IP.](../images/openshift-vm-networking/1796028176329-660020484.png)

*The guest's second NIC reaches the datacenter VLAN through the NAD, the bridge and the node's physical card.*

Now the VM gets two NICs. The pod network stays first, the VLAN is second, and cloud-init gives the second NIC its fixed address and a route only to the bank's range:

```yaml
apiVersion: kubevirt.io/v1
kind: VirtualMachine
metadata:
  name: claims-app-01
  namespace: claims
spec:
  runStrategy: Always
  template:
    metadata:
      labels:
        app: claims-app
    spec:
      domain:
        cpu:
          cores: 2
        memory:
          guest: 8Gi
        devices:
          interfaces:
            - name: default
              masquerade: {}
              ports:
                - name: http
                  port: 8080
                - name: ssh
                  port: 22
            - name: partner-net
              bridge: {}
          disks:
            - name: rootdisk
              disk:
                bus: virtio
            - name: cloudinit
              disk:
                bus: virtio
      networks:
        - name: default
          pod: {}
        - name: partner-net
          multus:
            networkName: claims-vlan120
      volumes:
        - name: rootdisk
          persistentVolumeClaim:
            claimName: claims-app-01-root
        - name: cloudinit
          cloudInitNoCloud:
            networkData: |
              version: 2
              ethernets:
                enp1s0:
                  dhcp4: true
                enp2s0:
                  addresses:
                    - 172.20.120.45/24
                  routes:
                    - to: 10.40.0.0/16
                      via: 172.20.120.1
```

*Each name under `interfaces` matches a name under `networks`. The default route stays on the pod network; only 10.40.0.0/16, the bank's range, goes out through VLAN 120.*

Network changes to a VM spec take effect on the next restart (or live migration where hot plug is supported), so restart it and check what the cluster sees. The secondary IP is reported only when the QEMU guest agent is running inside the VM; RHEL cloud images ship with it.

```bash
virtctl restart claims-app-01 -n claims
oc get vmi claims-app-01 -n claims -o jsonpath='{range .status.interfaces[*]}{.name}{"\t"}{.interfaceName}{"\t"}{.ipAddress}{"\n"}{end}'
```

```plaintext
default	enp1s0	10.131.0.48
partner-net	enp2s0	172.20.120.45
```

---

## 6. Exposing a VM to Users

For users inside the company, the claims web app was reached over HTTPS, not by IP. That part belongs on the pod network. Because the VM template carries the label `app: claims-app`, and virt-launcher pods inherit template labels, a plain Service selects the VM just like it would select pods:

```yaml
apiVersion: v1
kind: Service
metadata:
  name: claims-app
  namespace: claims
spec:
  selector:
    app: claims-app
  ports:
    - name: http
      port: 8080
      targetPort: 8080
```

```bash
oc create route edge claims --service=claims-app -n claims
virtctl expose vm claims-app-01 --name claims-ssh --type NodePort --port 22 -n claims
oc get svc -n claims
```

*The edge Route terminates TLS at the router. `virtctl expose` is a shortcut that builds a Service for a VM, here a NodePort for SSH from the admin network.*

```plaintext
NAME         TYPE        CLUSTER-IP      EXTERNAL-IP   PORT(S)        AGE
claims-app   ClusterIP   172.30.41.207   <none>        8080/TCP       3m
claims-ssh   NodePort    172.30.88.14    <none>        22:31522/TCP   8s
```

![Request flow in two rows. Top row: a client opens the claims URL, the Route on the OpenShift router receives it, and the Service claims-app, in yellow, selects pods by the app label. Bottom row: the virt-launcher pod with pod IP 10.131.0.48 receives the traffic, masquerade NAT in yellow forwards it to 10.0.2.2, and the app in the guest listening on 8080 answers, in black.](../images/openshift-vm-networking/1796028177057-572995200.png)

*A user request reaches the VM exactly like a pod request, until masquerade NAT hands it to the guest.*

---

## 7. Vanya's Fix, Step by Step

The second attempt took one afternoon, and the cutover itself took 12 minutes.

1. **Ask the network team first:** confirm that `ens4` on every worker is a trunk carrying VLAN 120.
2. **Build the bridge:** apply the NNCP and wait until every NNCE shows *Available*.
3. **Create the NAD** `claims-vlan120` in the `claims` namespace.
4. **Add the second NIC** with the bridge binding and the cloud-init route to 10.40.0.0/16 only.
5. **Restart and verify:** the VMI reports 172.20.120.45 on enp2s0, and `curl` to the bank's test endpoint returns 200.
6. **Drain the queue:** the 3,200 waiting claims went through in 9 minutes.

> 💡 **What changed**
> 
> The VM did not change at all. Vanya stopped forcing every kind of traffic through one NIC. Users reach the app through a Route on the pod network, and the bank sees the same fixed address on VLAN 120 it always trusted. Each NIC does one job.

---

## 8. Common Myths

**✅ Pros**

- Reality: a VM on the pod network gets Services, Routes and network policies just like a pod.
- Reality: a guest IP of 10.0.2.2 is normal with masquerade, and NAT maps it to the pod IP.
- Reality: secondary networks need node side setup first, usually an NNCP for a bridge.
- Reality: a VM can have many NICs, one on the pod network plus several VLANs.

**❌ Cons**

- Myth: VMs in OpenShift cannot use Kubernetes Services.
- Myth: 10.0.2.2 inside the guest means networking is broken.
- Myth: creating a NAD alone is enough to reach a datacenter VLAN.
- Myth: a VM must choose between the pod network and the company network.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using bridge binding on the pod network | The VM cannot live migrate, and node drains get stuck | Use masquerade on the pod network, bridge only on secondary networks |
| Creating the NAD in a different namespace | The VM fails to start with a network not found error | Keep the NAD in the VM's namespace, or reference it as namespace/name |
| Setting a default route on the VLAN NIC too | Two default routes, traffic leaves from the wrong NIC | Route only the ranges that need the VLAN |
| Forgetting the switch trunk | Bridge is up, but no packet tagged 120 ever arrives | Confirm VLANs on the switch port with the network team |
| Expecting the secondary IP without a guest agent | oc get vmi shows no IP for the second NIC | Install and run qemu-guest-agent in the guest |

---

## 10. Interview Questions on This Topic

Interviewers for OpenShift Virtualization roles almost always probe networking, because most migration projects fail or succeed here.

| Question | What a strong answer includes |
|---|---|
| How does a VM connect to the pod network? | virt-launcher pod, masquerade binding, guest 10.0.2.2, NAT to the pod IP |
| How do you put a VM on a datacenter VLAN? | NNCP for a bridge on nodes, NAD with VLAN, bridge binding, multus network in the VM |
| Masquerade versus bridge? | NAT and Services versus a real layer 2 address; bridge on the pod network blocks live migration |
| How do you expose a VM web app? | Service selecting template labels, then a Route; virtctl expose as a shortcut |
| Where do you see a VM's IPs? | oc get vmi, status.interfaces, guest agent for secondary NICs |

#### A weak answer and a strong one

> I would just create a NetworkAttachmentDefinition and the VM will get the VLAN.

> I keep NIC one on the pod network with masquerade so Services, Routes and live migration keep working. For the VLAN, I use an NMState policy to create a Linux bridge on a trunked NIC on every worker, a NAD with the bridge CNI and the VLAN ID, and a second NIC with the bridge binding. Then I give that NIC a fixed IP with cloud-init and route only the partner range through it. I check the result in the VMI status interfaces, which needs the guest agent.

The strong answer covers the node, the cluster and the guest. Most real failures sit in one of those three layers, and the interviewer knows it.

---

## 11. Try This Today

You can practise the pod network part for free on your laptop with upstream KubeVirt, the project OpenShift Virtualization is built on.

- **Start a cluster:** create a local cluster with `kind create cluster` or `minikube start --memory 8g`.
- **Install KubeVirt:** follow the KubeVirt quickstart on kubevirt.io, which applies the operator and the KubeVirt custom resource; turn on software emulation if your laptop has no nested virtualisation.
- **Start a small VM:** use the quickstart's CirrOS or Fedora VM with a `masquerade` NIC, then run `virtctl console` and `ip addr` to see 10.0.2.2.
- **Expose it:** run `virtctl expose vm testvm --name testvm-ssh --port 22 --type NodePort` and check the Service with `kubectl get svc`.

---

## 12. Key Takeaways

- Each VM NIC has a network (where it connects) and a binding (how it connects), joined by the same name.
- The default pod network with masquerade gives the guest 10.0.2.2 and works with Services, Routes and live migration.
- Datacenter VLANs need an NMState bridge on the nodes, a NAD with the VLAN ID and a bridge binding in the VM.
- Keep NIC one on the pod network and route only specific ranges through secondary NICs.
- Secondary IPs show up in the VMI status only when the guest agent runs.
- Next up is **VM migration**, which shows how to bring whole VMs from VMware and other platforms into OpenShift Virtualization with the Migration Toolkit for Virtualization.
