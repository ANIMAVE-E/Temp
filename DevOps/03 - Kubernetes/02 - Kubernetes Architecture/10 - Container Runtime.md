# Container Runtime

*Kubernetes › Kubernetes Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-container-runtime

Aarav was the only platform engineer at a logistics company in Pune. The company ran a self managed Kubernetes cluster on 14 EC2 worker nodes, built with kubeadm. Back in 2022, when Kubernetes stopped talking to Docker Engine directly, the team had installed a small adapter called cri-dockerd so nothing would change. Four years later the adapter was still there, and the security team wanted Docker Engine off every node.

Aarav picked a quiet Tuesday evening, stopped Docker on four nodes and restarted the kubelet. All four went *NotReady*. The dispatch service lost a third of its capacity, and for 50 minutes about 3,200 delivery assignments queued up. While debugging, Aarav ran `docker ps` on a node and saw an empty list, which made it look as if every container had died. They had not. Aarav simply did not yet understand what a container runtime is and how the kubelet talks to it.

This lesson covers exactly that gap. By the end you will know what the kubelet asks for, who actually starts the container, and how Aarav finished the migration on all 14 nodes without a single alert.

![Map of this topic. A black header node, Container Runtime, points to six parts. What a runtime does, pulls images and runs containers. High and low level runtimes, containerd, CRI-O and runc. CRI and pod startup, how the kubelet asks. crictl on a node, with ps, pods, images and logs. Configuring containerd, cgroups and RuntimeClass. And interview questions, what they really ask.](../images/kubernetes-container-runtime/1796028166932-554089988.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Container Runtime Actually Is

> 💡 **In one line**
> 
> A container runtime is the software on every Kubernetes node that pulls container images, unpacks them, and creates and stops containers when the kubelet asks it to.

Kubernetes itself never starts a container. The kubelet on each node decides *what* should run, then hands the actual work to the container runtime. The runtime downloads image layers, prepares a root file system, sets up Linux namespaces and cgroups, and starts your process.

Without a working runtime a node cannot run anything, so the kubelet reports the node as **NotReady**. That is exactly what Aarav saw. Every worker node, and every control plane node built with kubeadm, needs one.

> The kubelet is the manager. The container runtime is the worker who actually lifts the boxes.

---

## 2. High Level and Low Level Runtimes

The word "runtime" covers two layers, and mixing them up causes a lot of confusion in interviews.

- **High level runtime:** talks to the kubelet, manages images and storage snapshots, and keeps track of pods. Examples are **containerd** and **CRI-O**.
- **Low level runtime:** does the final step: asks the Linux kernel to create the namespaces and cgroups and starts the process. The standard one is **runc**, which follows the OCI runtime specification.

![Two rows showing how a container is started. Top row from left to right: the kubelet, which wants a pod running, calls the CRI over gRPC through containerd.sock, highlighted in yellow, which reaches containerd, also yellow, handling images, snapshots and the CRI plugin. Bottom row: containerd starts a containerd shim, one per pod, which calls runc, which creates the container, and the result is the container process, shown in black, isolated with namespaces and cgroups.](../images/kubernetes-container-runtime/1796028169119-331173553.png)

*The kubelet talks only to the high level runtime. runc does the last step and then exits.*

After runc starts the process it exits. The small **shim** process stays behind as the parent, so containers keep running even if containerd restarts for an upgrade.

| Runtime | Layer | Where you meet it | Good to know |
|---|---|---|---|
| containerd | High level | EKS, AKS, GKE, most kubeadm clusters | CNCF graduated project, the most common choice |
| CRI-O | High level | OpenShift, some kubeadm clusters | Built only for Kubernetes, versions track Kubernetes minor releases |
| runc | Low level | Under containerd and CRI-O by default | Reference OCI runtime, written in Go |
| crun | Low level | Default in newer Red Hat stacks | Written in C, smaller and starts faster |
| gVisor (runsc) | Low level, sandboxed | Untrusted or multi tenant workloads | Intercepts system calls in a user space kernel |
| Kata Containers | Low level, sandboxed | Strong isolation needs | Runs each pod inside a lightweight VM |

---

## 3. CRI: How the Kubelet Talks to the Runtime

The kubelet does not know containerd or CRI-O specifically. It speaks one gRPC API called the **Container Runtime Interface (CRI)** over a Unix socket. Any runtime that implements CRI can plug in.

| Runtime | Default CRI socket |
|---|---|
| containerd | unix:///run/containerd/containerd.sock |
| CRI-O | unix:///var/run/crio/crio.sock |
| Docker Engine through cri-dockerd | unix:///var/run/cri-dockerd.sock |

Docker Engine never implemented CRI. For years the kubelet carried a built in adapter called **dockershim**. It was removed in Kubernetes 1.24, which is why teams like Aarav's installed cri-dockerd as an external adapter. Images built with `docker build` still run everywhere, because they follow the OCI image format. Only the Docker Engine daemon left the node.

You tell the kubelet which socket to use in its configuration file:

```yaml
apiVersion: kubelet.config.k8s.io/v1beta1
kind: KubeletConfiguration
cgroupDriver: systemd
containerRuntimeEndpoint: unix:///run/containerd/containerd.sock
imageGCHighThresholdPercent: 85
imageGCLowThresholdPercent: 80
```

*Part of /var/lib/kubelet/config.yaml. The image GC values tell the kubelet to delete unused images when the disk crosses 85% until it is back under 80%.*

On kubeadm nodes the endpoint is often passed as a flag instead, in `/var/lib/kubelet/kubeadm-flags.env`, as `--container-runtime-endpoint`. Check both places when you migrate.

---

## 4. What Happens When a Pod Starts

When the scheduler assigns a pod to a node, the kubelet makes a series of CRI calls. Knowing the order tells you where a stuck pod is stuck.

![Pod startup in two rows. Top row: RunPodSandbox, which starts the pause container. Then the CNI plugin assigns the pod IP. Then PullImage, highlighted yellow, pulls from the registry. Bottom row: CreateContainer, where the container joins the pod namespaces. Then StartContainer, highlighted yellow, where runc starts it. Finally Pod Running, in black, where status is reported by the kubelet.](../images/kubernetes-container-runtime/1796028169785-588901080.png)

*Each box is a real CRI call or step. A pod stuck in ContainerCreating has failed somewhere in this chain.*

- **RunPodSandbox:** the runtime creates a tiny *pause* container that holds the network namespace for the whole pod.
- **CNI:** the runtime calls the network plugin (Calico, Cilium, the AWS VPC CNI) to attach an IP address.
- **PullImage:** layers are downloaded and unpacked under `/var/lib/containerd`. ErrImagePull and ImagePullBackOff come from here.
- **CreateContainer and StartContainer:** each app container joins the sandbox namespaces and runc starts it. CrashLoopBackOff means this step keeps repeating.

---

## 5. Hands On: crictl on a Node

On a containerd or CRI-O node, `docker` is either missing or looking at the wrong place. Docker keeps its containers in a containerd namespace called `moby`, while Kubernetes uses `k8s.io`. That is why Aarav's `docker ps` came back empty. The right tool is **crictl**, which speaks CRI just like the kubelet.

```yaml
runtime-endpoint: unix:///run/containerd/containerd.sock
image-endpoint: unix:///run/containerd/containerd.sock
timeout: 10
```

*/etc/crictl.yaml, so you do not have to pass the socket on every command.*

#### Which runtime is this node using?

```bash
kubectl get nodes -o custom-columns=NAME:.metadata.name,RUNTIME:.status.nodeInfo.containerRuntimeVersion
sudo crictl version
```

*The first command runs from your laptop, the second on the node itself.*

```plaintext
NAME        RUNTIME
worker-01   containerd://2.1.4
worker-02   containerd://2.1.4
worker-03   docker://26.1.4

Version:  0.1.0
RuntimeName:  containerd
RuntimeVersion:  v2.1.4
RuntimeApiVersion:  v1
```

*Output from a kubeadm cluster in the middle of a migration; your versions will differ. A node still on cri-dockerd shows docker:// as its runtime.*

#### What is running on this node?

```bash
sudo crictl pods --namespace default
sudo crictl ps --name dispatch-api
```

```plaintext
POD ID              CREATED             STATE               NAME                              NAMESPACE           ATTEMPT             RUNTIME
9c8b7a6d5e4f3       2 hours ago         Ready               dispatch-api-7d9f8c6b5-x2kqp      default             0                   (default)

CONTAINER           IMAGE               CREATED             STATE               NAME                ATTEMPT             POD ID              POD
3f9a1c2d4b5e6       5d1e2f3a4b6c7       2 hours ago         Running             dispatch-api        0                   9c8b7a6d5e4f3       dispatch-api-7d9f8c6b5-x2kqp
```

#### Logs, images and cleanup

```bash
sudo crictl logs --tail 20 3f9a1c2d4b5e6
sudo crictl images
sudo crictl inspect 3f9a1c2d4b5e6 | grep -m1 '"pid"'
sudo crictl rmi --prune
```

*logs and inspect take a container ID. rmi --prune removes images that no container is using.*

> **Note**
> 
> crictl is a debugging tool. Never use it to start or delete pods that the kubelet manages. The kubelet will simply recreate them, and you lose the evidence you were looking for.

---

## 6. Configuring containerd for Kubernetes

containerd reads `/etc/containerd/config.toml`. The single most important setting is the **cgroup driver**. On systemd based distributions the kubelet uses the `systemd` driver, and runc must use the same one. If they disagree, nodes become unstable under memory pressure and pods restart for no obvious reason.

```plaintext
version = 3

[plugins.'io.containerd.cri.v1.runtime'.containerd.runtimes.runc]
  runtime_type = 'io.containerd.runc.v2'

  [plugins.'io.containerd.cri.v1.runtime'.containerd.runtimes.runc.options]
    SystemdCgroup = true

[plugins.'io.containerd.cri.v1.runtime'.containerd.runtimes.runsc]
  runtime_type = 'io.containerd.runsc.v1'
```

*A trimmed containerd 2.x config.toml. The runc section sets the systemd cgroup driver; the runsc section registers gVisor as a second handler. containerd 1.7 uses version 2 and the older plugin name io.containerd.grpc.v1.cri.*

Aarav's first attempt failed on a detail. The `containerd.io` package that Docker installs ships a config.toml containing `disabled_plugins = ["cri"]`, because Docker does not need CRI. The kubelet logs said it plainly:

```plaintext
validate service connection: validate CRI v1 runtime API for endpoint "unix:///run/containerd/containerd.sock": rpc error: code = Unimplemented desc = unknown service runtime.v1.RuntimeService
```

*From journalctl -u kubelet on one of the four broken nodes.*

> 💡 **Read the error, not the symptom**
> 
> NotReady is only a symptom. The kubelet log named the exact socket and said the CRI service was not implemented. Regenerating the default config, which enables the CRI plugin, fixed it in one step. Most runtime problems announce themselves in journalctl -u kubelet and journalctl -u containerd.

#### Picking a different low level runtime with RuntimeClass

Once a handler such as `runsc` is registered in containerd, a **RuntimeClass** lets specific pods use it. Aarav's team later used this to run a third party invoice parser in a gVisor sandbox.

```yaml
apiVersion: node.k8s.io/v1
kind: RuntimeClass
metadata:
  name: gvisor
handler: runsc
---
apiVersion: v1
kind: Pod
metadata:
  name: invoice-parser
spec:
  runtimeClassName: gvisor
  containers:
    - name: parser
      image: python:3.12-slim
      command: ["python", "-c", "print('running inside gVisor')"]
```

*handler must match the runtime name in config.toml. Pods without runtimeClassName keep using runc.*

---

## 7. Aarav's Migration, Done Properly

The second attempt went one node at a time, during working hours, with dispatch traffic flowing normally.

1. **Drain:** `kubectl drain worker-05 --ignore-daemonsets --delete-emptydir-data` moves pods to other nodes.
2. **Swap the runtime:** run the script below on the node, which stops Docker and cri-dockerd, writes a fresh containerd config with the systemd cgroup driver and points the kubelet at the containerd socket.
3. **Fix the kubeadm annotation:** `kubectl annotate node worker-05 --overwrite kubeadm.alpha.kubernetes.io/cri-socket=unix:///run/containerd/containerd.sock` so future kubeadm upgrades use the right socket.
4. **Verify:** `kubectl get node worker-05 -o wide` shows Ready and `containerd://`, and `sudo crictl ps` lists the DaemonSet pods.
5. **Uncordon:** `kubectl uncordon worker-05`, watch for ten minutes, then move to the next node.

```bash
#!/usr/bin/env bash
set -euo pipefail
SOCK="unix:///run/containerd/containerd.sock"
sudo systemctl stop kubelet
sudo systemctl disable --now docker.service docker.socket cri-docker.service cri-docker.socket
sudo mkdir -p /etc/containerd
containerd config default | sudo tee /etc/containerd/config.toml > /dev/null
sudo sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml
sudo systemctl restart containerd
sudo sed -i "s#--container-runtime-endpoint=[^ \"]*#--container-runtime-endpoint=${SOCK}#" /var/lib/kubelet/kubeadm-flags.env
sudo systemctl start kubelet
```

*switch-runtime.sh, run on each drained node. It passes shellcheck.*

Each node took about 12 minutes. All 14 were done by the evening with zero failed deliveries, and the Docker Engine package was removed from the node image for good.

---

## 8. Common Myths

**✅ Pros**

- Reality: Docker built images are OCI images and run on containerd and CRI-O without changes.
- Reality: containerd is the default on EKS, AKS and GKE nodes today.
- Reality: an empty docker ps on a node says nothing about Kubernetes pods; use crictl.
- Reality: containers share the host kernel, so sandboxed runtimes exist for stronger isolation.

**❌ Cons**

- Myth: Kubernetes dropped Docker, so Docker images no longer work.
- Myth: every Kubernetes node still runs Docker under the hood.
- Myth: if docker ps shows nothing, the node has no running containers.
- Myth: containers are as isolated as virtual machines.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Kubelet and runc on different cgroup drivers | Pods restart under memory pressure, nodes flap | Set systemd for both, SystemdCgroup = true |
| Reusing the Docker shipped config.toml | CRI plugin is disabled, node stays NotReady | Regenerate with containerd config default |
| Debugging with docker ps on a containerd node | Empty output sends you the wrong way | Use crictl ps and crictl pods |
| Deleting containers with crictl rm | The kubelet recreates them and evidence is lost | Use kubectl delete pod, read logs first |
| Swapping runtimes without draining | Running pods die with the old runtime | Drain, swap, verify, uncordon, one node at a time |

---

## 10. Interview Questions on This Topic

Runtime questions come up in almost every Kubernetes interview, usually right after the architecture diagram.

| Question | What a strong answer includes |
|---|---|
| What is a container runtime? | Pulls images and runs containers for the kubelet; high level vs low level |
| What is CRI? | gRPC API between kubelet and runtime over a Unix socket; any compliant runtime plugs in |
| Why was dockershim removed? | Docker Engine never spoke CRI; maintaining the adapter in the kubelet was costly; removed in 1.24 |
| How do you debug containers on a node? | crictl ps, pods, logs, inspect; journalctl for kubelet and containerd |
| What is RuntimeClass for? | Choosing a handler like gVisor or Kata per pod for stronger isolation |

#### A weak answer and a strong one

> The container runtime is Docker. Kubernetes uses Docker to run containers on the nodes.

> The kubelet talks to a high level runtime such as containerd or CRI-O through the CRI gRPC API on a Unix socket. That runtime pulls images and creates a pod sandbox, then a low level OCI runtime like runc creates the namespaces and cgroups. dockershim was removed in 1.24, but Docker built images still run because they are OCI images. I recently migrated 14 nodes from cri-dockerd to containerd, and the key fixes were enabling the CRI plugin and matching the systemd cgroup driver.

The strong answer separates the two runtime layers, names the interface and ends with real work, which gives the interviewer good follow up questions to ask.

---

## 11. Try This Today

You can explore a real runtime for free in about 20 minutes.

- **Create a cluster:** install kind and run `kind create cluster`. Each kind node is a container that runs containerd inside it.
- **Get onto the node:** `docker exec -it kind-control-plane bash`.
- **Explore:** run `crictl version`, `crictl pods`, `crictl ps` and `crictl images`, and match each pod to `kubectl get pods -A`.
- **Compare views:** run `ctr namespaces ls` and then `ctr -n k8s.io containers ls`, and notice that every Kubernetes container lives in the k8s.io namespace.
- **Read the config:** open `/etc/containerd/config.toml` inside the node and find the runc options.

---

## 12. Key Takeaways

- The kubelet decides what runs; the container runtime pulls images and starts containers.
- containerd and CRI-O are high level runtimes; runc, crun, gVisor and Kata are low level runtimes.
- The kubelet speaks CRI over a Unix socket, and dockershim was removed in Kubernetes 1.24.
- Use crictl and journalctl on nodes, and keep the kubelet and runc on the same cgroup driver.
- RuntimeClass lets selected pods use a sandboxed runtime.
- Next up is **Node Registration**, which shows how a new machine with a working runtime and kubelet joins the cluster and becomes a Ready node.
