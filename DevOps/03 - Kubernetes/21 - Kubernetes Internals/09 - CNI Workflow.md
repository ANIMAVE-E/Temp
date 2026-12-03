# CNI Workflow

*Kubernetes › Kubernetes Internals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-cni-workflow

Kartik was a DevOps engineer at an edtech company in Chennai that ran its platform on Amazon EKS in the Mumbai region. On board exam results day, traffic grew eight times in twenty minutes. The cluster autoscaler added nodes as planned, but at 10:14 AM about 180 pods sat in `ContainerCreating` and the results page timed out for students across Tamil Nadu.

The nodes had plenty of CPU and memory. The images were already cached. The events showed one line again and again: `failed to assign an IP address to container`. Kartik had always treated pod networking as something that just happens. That morning it was the only thing standing between 3 lakh students and their marks. This lesson follows what happens when a pod asks for a network, which is exactly what Kartik had to learn in a hurry.

![Map of this topic. A black header node says CNI Workflow and points to six parts. What CNI is, a spec plus plugins. Where the pieces live, net.d and opt/cni/bin. The ADD flow, netns, plugin and IPAM. A plugin by hand, ADD and DEL yourself. CNI at work, Kartik's missing IPs. And interview questions, what they really ask.](../images/kubernetes-cni-workflow/1796029631964-36998128.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CNI Actually Is

> 💡 **In one line**
> 
> CNI, the Container Network Interface, is a small specification and a set of plugins: the container runtime runs a plugin binary with a few environment variables and a JSON config, and the plugin connects the pod's network namespace to the network and returns its IP address.

Kubernetes sets the rules of pod networking but does not implement them. The rules are simple: every pod gets its own IP, and pods can reach each other across nodes without NAT. How that happens is left to a **CNI plugin**, such as Calico, Cilium, Flannel or the Amazon VPC CNI.

CNI itself is a CNCF project with two parts: the **specification**, which defines the contract between runtime and plugin, and a set of **reference plugins** like `bridge`, `host-local` and `portmap`. A plugin is just an executable. There is no long running CNI server in the spec, although many plugins also ship their own daemons for routing and policy.

---

## 2. Where the Pieces Live on a Node

Two folders matter on almost every Linux node, and containerd reads both.

- **/etc/cni/net.d:** network configuration files. containerd loads the first file in name order, which is why plugins use names like `10-calico.conflist`.
- **/opt/cni/bin:** the plugin binaries: bridge, host-local, loopback, portmap and whatever your CNI installed.
- **/var/lib/cni:** state written by some plugins, such as the IP leases kept by host-local.

On a kubeadm worker running Calico the folders look like this; your file list will depend on the plugin:

```bash
ls /etc/cni/net.d /opt/cni/bin
```

```plaintext
/etc/cni/net.d:
10-calico.conflist  calico-kubeconfig

/opt/cni/bin:
bandwidth  bridge  calico  calico-ipam  dhcp  firewall  host-device  host-local
ipvlan  loopback  macvlan  portmap  ptp  sbr  static  tap  tuning  vlan  vrf
```

If the config folder is empty, the runtime reports that networking is not ready and the node stays NotReady. This is the first thing you see on a fresh kubeadm cluster before a CNI is installed:

```plaintext
Ready  False  KubeletNotReady  container runtime network not ready: NetworkReady=false reason:NetworkPluginNotReady message:Network plugin returns error: cni plugin not initialized
```

![Components of the CNI workflow on one node. The kubelet calls RunPodSandbox over CRI on containerd, which creates the network namespace. containerd also reads /etc/cni/net.d, where the first conflist wins. containerd execs the main plugin, highlighted in yellow, such as Calico, Cilium or aws-cni, passing environment variables and stdin. The main plugin calls an IPAM plugin, also yellow, which hands out the pod IP, and chained plugins such as portmap and bandwidth run after it. Both lead to the final black node, pod network ready, with eth0, an IP and routes.](../images/kubernetes-cni-workflow/1796029633155-59430381.png)

*The kubelet never calls CNI itself. The runtime does, during sandbox creation.*

---

## 3. The Contract: Verbs, Environment and stdin

Every call to a plugin follows the same shape. The runtime sets environment variables, writes the network config as JSON to the plugin's stdin and reads a JSON result from stdout.

| Verb (CNI_COMMAND) | When the runtime calls it | What the plugin does |
|---|---|---|
| ADD | A pod sandbox is created | Creates interfaces, assigns an IP, returns the result |
| DEL | A pod sandbox is removed | Removes interfaces and releases the IP; must not fail if already gone |
| CHECK | To verify an existing attachment | Confirms the interface and IP still match |
| VERSION | To find supported spec versions | Prints the versions it understands |
| GC | Cleanup, added in spec 1.1 | Releases leftovers for attachments that no longer exist |
| STATUS | Readiness check, added in spec 1.1 | Says whether the plugin can serve ADD right now |

The other variables are `CNI_CONTAINERID` (the sandbox ID), `CNI_NETNS` (the path to the network namespace), `CNI_IFNAME` (the interface name inside the pod, normally `eth0`) and `CNI_PATH` (where to look for plugin binaries).

---

## 4. The ADD Flow for One Pod

Here is what happens between the kubelet asking for a sandbox and the pod having an IP.

![ADD flow for one pod in two rows. First row: a new network namespace for the pause container. Read conflist, pick the plugin chain. Run ADD, highlighted in yellow, with CNI_COMMAND set to ADD. Second row: IPAM, also yellow, allocates 10.244.1.2. A veth pair is created with eth0 inside the pod and routes added. Finally the result JSON, in black, returns the IP to the runtime.](../images/kubernetes-cni-workflow/1796029634257-897158252.png)

*Every pod start runs this chain. If any step fails, the pod stays in ContainerCreating.*

1. **Namespace:** containerd creates a network namespace for the pause container.
2. **Config:** it reads the conflist and gets the ordered list of plugins.
3. **Main plugin:** runs ADD. A bridge style plugin creates a veth pair, puts one end in the pod as `eth0` and attaches the other to the host.
4. **IPAM:** the main plugin calls its IPAM plugin, which picks a free IP from the node's range and records the lease.
5. **Chain:** each later plugin, such as portmap, gets the previous result and adds its own work.
6. **Result:** the final JSON goes back to containerd, which reports the pod IP to the kubelet, and the kubelet writes it to `status.podIP`.

On delete the runtime calls DEL in reverse order, so the IP returns to the pool. A DEL that never ran, for example after a node crash, leaves leaked IPs behind, which is exactly what the newer GC verb helps clean.

---

## 5. A Conflist, Line by Line

```json
{
  "cniVersion": "1.0.0",
  "name": "lab-net",
  "plugins": [
    {
      "type": "bridge",
      "bridge": "cni0",
      "isGateway": true,
      "ipMasq": true,
      "ipam": {
        "type": "host-local",
        "ranges": [[{ "subnet": "10.244.1.0/24" }]],
        "routes": [{ "dst": "0.0.0.0/0" }]
      }
    },
    {
      "type": "portmap",
      "capabilities": { "portMappings": true }
    }
  ]
}
```

*Saved as `/etc/cni/net.d/10-lab.conflist` on a lab VM.*

- **type:** the binary name to run from `/opt/cni/bin`.
- **bridge and isGateway:** create a Linux bridge named cni0 that also acts as the pods' default gateway.
- **ipMasq:** masquerade traffic leaving the pod range, so pods can reach the internet.
- **ipam:** host-local hands out addresses from 10.244.1.0/24 and stores leases under `/var/lib/cni/networks/lab-net`.
- **portmap:** a chained plugin that handles `hostPort` mappings.

---

## 6. Running a Plugin by Hand

The best way to understand CNI is to play the runtime yourself. On a throwaway Ubuntu VM with the reference plugins in `/opt/cni/bin` and jq installed, run this as root:

```bash
#!/usr/bin/env bash
set -euo pipefail
ip netns add demo
export CNI_COMMAND=ADD
export CNI_CONTAINERID=demo1
export CNI_NETNS=/var/run/netns/demo
export CNI_IFNAME=eth0
export CNI_PATH=/opt/cni/bin
jq '.plugins[0] + {cniVersion: .cniVersion, name: .name}' /etc/cni/net.d/10-lab.conflist | /opt/cni/bin/bridge
ip netns exec demo ip -4 addr show eth0
```

*jq pulls out the first plugin and adds the version and network name, which is what a runtime passes to each plugin in a chain.*

```plaintext
{
    "cniVersion": "1.0.0",
    "interfaces": [
        {"name": "cni0", "mac": "6a:2f:91:0c:7d:e4"},
        {"name": "veth3f2a9c1b", "mac": "b2:14:5e:a8:03:9f"},
        {"name": "eth0", "mac": "9e:c1:47:26:bb:10", "sandbox": "/var/run/netns/demo"}
    ],
    "ips": [
        {"interface": 2, "address": "10.244.1.2/24", "gateway": "10.244.1.1"}
    ],
    "routes": [{"dst": "0.0.0.0/0"}],
    "dns": {}
}
2: eth0@if5: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP group default qlen 1000 link-netnsid 0
    inet 10.244.1.2/24 brd 10.244.1.255 scope global eth0
       valid_lft forever preferred_lft forever
```

The result lists the bridge, the host end of the veth and `eth0` inside the namespace. The gateway 10.244.1.1 sits on cni0. To clean up, run the same script with `CNI_COMMAND=DEL` and finish with `ip netns del demo`. Kubernetes does exactly this for every pod, just through containerd.

---

## 7. Kartik's Missing IPs, Fixed Properly

Back to results day. The pod events made the failing step obvious:

```plaintext
Warning  FailedCreatePodSandBox  41s  kubelet  Failed to create pod sandbox: rpc error: code = Unknown desc = failed to setup network for sandbox "4b9e2c71d0aa": plugin type="aws-cni" name="aws-cni" failed (add): add cmd: failed to assign an IP address to container
```

The Amazon VPC CNI gives every pod a real VPC IP from the node's subnet, and by default each node keeps a warm pool of spare addresses. Each node was holding around 30 addresses while running about 16 pods, so 25 nodes swallowed all 753 usable addresses in three /24 subnets. The IPAM step had nothing left to give.

1. **Confirm:** the subnets showed 0 available IPs in the VPC console, matching the IPAM error.
2. **Add address space:** attach a secondary CIDR, 100.64.0.0/16, to the VPC and create one /19 subnet per availability zone, about 8,187 usable IPs each.
3. **Turn on custom networking:** pods get IPs from the new subnets through one ENIConfig per zone.
4. **Shrink the warm pool:** set `WARM_IP_TARGET` and `MINIMUM_IP_TARGET` so nodes hold a few spare IPs, not a whole spare network interface.
5. **Replace nodes:** custom networking applies to nodes launched after the change, so roll the node group.

```yaml
apiVersion: crd.k8s.amazonaws.com/v1alpha1
kind: ENIConfig
metadata:
  name: ap-south-1a
spec:
  subnet: subnet-0a1b2c3d4e5f60718
  securityGroups:
    - sg-0123456789abcdef0
```

*One ENIConfig per zone, named after the zone. The IDs here are placeholders.*

```bash
kubectl -n kube-system set env daemonset aws-node AWS_VPC_K8S_CNI_CUSTOM_NETWORK_CFG=true ENI_CONFIG_LABEL_DEF=topology.kubernetes.io/zone WARM_IP_TARGET=5 MINIMUM_IP_TARGET=20
```

*aws-node is the VPC CNI DaemonSet. The zone label makes each node pick the ENIConfig for its own zone.*

> **Note**
> 
> With custom networking the node's primary network interface no longer carries pod IPs, so the maximum pods per node drops a little. Recalculate it before the next big day.

On the next results day the cluster went to 70 nodes and more than 1,100 pods, and the new subnets were still less than a fifth used.

> 💡 **What changed**
> 
> Kartik learned that "networking" is a concrete step with a name: the runtime calls a plugin, and the plugin's IPAM must find a free address. Once the failure had a step attached to it, the fix was planning address space, not restarting pods.

---

## 8. Common Myths

**✅ Pros**

- Reality: the container runtime calls CNI; the kubelet only asks for a sandbox.
- Reality: a CNI plugin is a binary run per call; daemons are an extra some plugins add.
- Reality: IP ranges are finite, and IPAM runs out like any pool.
- Reality: Kubernetes defines the network rules but ships no pod network of its own.

**❌ Cons**

- Myth: the kubelet runs the CNI plugin directly.
- Myth: CNI is a server that must always be running.
- Myth: a pod can always get an IP if the node has free CPU.
- Myth: a fresh kubeadm cluster has pod networking out of the box.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Two CNI configs in net.d | The first file by name wins, not the one you expect | Keep exactly one active conflist per node |
| Pod CIDR overlapping the VPC or office network | Routes break and some traffic vanishes | Plan non overlapping ranges before install |
| Small subnets for VPC native CNIs | Pods fail with IP assignment errors on scale out | Size subnets for peak pods plus warm pools |
| Removing a CNI without cleanup | Old bridges, routes and leases confuse the new one | Follow the plugin's uninstall steps and reboot nodes |
| Debugging only from kubectl | Plugin logs live on the node | Check events, then containerd logs and the plugin's own logs |

---

## 10. Interview Questions on This Topic

Senior Kubernetes interviews often ask candidates to walk through pod networking step by step.

| Question | What a strong answer includes |
|---|---|
| Who calls the CNI plugin? | The runtime during RunPodSandbox, not the kubelet |
| What does a plugin receive? | CNI_COMMAND, CNI_NETNS, CNI_IFNAME, CNI_CONTAINERID, CNI_PATH and JSON on stdin |
| What is IPAM? | The part that allocates pod IPs, such as host-local or a cloud IPAM |
| Node is NotReady after kubeadm init. Why? | No CNI config yet, cni plugin not initialized |
| Pods stuck with IP assignment errors? | IP pool or subnet exhausted, warm pool settings, leaked IPs |

#### A weak answer and a strong one

> CNI is the networking plugin for Kubernetes, like Calico, which gives pods network.

> When the kubelet calls RunPodSandbox, containerd creates a network namespace, reads the first conflist in /etc/cni/net.d and runs the plugin from /opt/cni/bin with CNI_COMMAND=ADD and the config on stdin. The plugin creates the interface, its IPAM picks an IP and the JSON result goes back to the runtime. On EKS I once traced pods stuck in ContainerCreating to subnet exhaustion and fixed it with a secondary CIDR and custom networking.

The strong answer walks the real call chain and closes with a production fix the candidate understood end to end.

---

## 11. Try This Today

This runs free on any Linux VM, such as Multipass on a Mac or WSL on Windows, in about 30 minutes.

- **Get the plugins:** download the latest release tarball from the containernetworking/plugins GitHub releases page and extract it into `/opt/cni/bin`.
- **Write the config:** save the conflist from section 5 as `/etc/cni/net.d/10-lab.conflist`.
- **Run ADD:** run the script from section 6 as root and read the JSON result.
- **Test it:** run `ip netns exec demo ping -c 2 10.244.1.1` to reach the gateway.
- **Run DEL:** repeat with `CNI_COMMAND=DEL`, delete the namespace, and confirm the lease file under `/var/lib/cni/networks/lab-net` is gone.

---

## 12. Key Takeaways

- CNI is a spec plus plugins; Kubernetes defines pod networking rules and plugins implement them.
- The container runtime, not the kubelet, runs the plugin during sandbox creation.
- Configs live in /etc/cni/net.d, binaries in /opt/cni/bin, and the first config by name wins.
- Each call passes CNI_COMMAND and friends as environment variables and the config as JSON on stdin.
- IPAM can run out, so plan pod address space as carefully as node capacity.
- Next up is **Pod Creation Flow**, which puts the API server, scheduler, kubelet, runtime and CNI together into one end to end story of a pod being born.
