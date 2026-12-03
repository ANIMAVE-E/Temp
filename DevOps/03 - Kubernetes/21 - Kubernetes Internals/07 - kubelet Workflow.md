# kubelet Workflow

*Kubernetes › Kubernetes Internals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-kubelet-workflow

Samar was the only platform engineer at a cricket fantasy sports startup in Pune. On match days traffic jumped from 3,000 to 40,000 requests per second within ten minutes of the toss. The cluster autoscaler added 20 fresh nodes right on time, and the scheduler placed 18 pods of the `orders-api` on each of them within seconds. Yet the pods sat in `ContainerCreating` for nearly 9 minutes, and users saw failed team saves for the first two overs.

For two match days Samar blamed the scheduler and kept raising its priority settings. Nothing changed. Then a senior engineer from a partner company asked one question on a call: "The pod already has a node. Who is supposed to start it?" The answer was the kubelet, and Samar had never once looked at it. This lesson follows the same path Samar took, from "what even is the kubelet" to fixing the slow start for good.

![Map of this topic. A black header node says kubelet Workflow and points to six parts. What the kubelet is, the agent on every node. Where work comes from, the API server and static pods. Starting a pod, the sync loop and CRI calls. Probes and heartbeats, status, leases and pressure. kubelet at work, Samar's slow scale out. And interview questions, what they really ask.](../images/kubernetes-kubelet-workflow/1796029307801-260176188.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the kubelet Actually Does

> 💡 **In one line**
> 
> The kubelet is the agent that runs on every Kubernetes node, reads the pods assigned to that node, asks the container runtime to run them, keeps checking their health and reports their status and the node's status back to the API server.

The scheduler only decides *where* a pod should run by writing a node name into `spec.nodeName`. It never starts anything. From that moment the kubelet on the chosen node owns the pod. It is a normal Linux binary, usually managed by systemd, and it is the only Kubernetes component that must run directly on the host rather than inside a pod.

- **It does:** start and stop containers, mount volumes, run probes, restart crashed containers, evict pods under pressure and send heartbeats.
- **It does not:** pick nodes, create ReplicaSets, route Service traffic or run the containers itself. The runtime and kube-proxy handle those parts.

On a kubeadm node you can check it like any other service. The output below is from an Ubuntu 24.04 worker; your PIDs and times will differ.

```bash
systemctl status kubelet --no-pager | head -9
```

```plaintext
● kubelet.service - kubelet: The Kubernetes Node Agent
     Loaded: loaded (/usr/lib/systemd/system/kubelet.service; enabled; preset: enabled)
    Drop-In: /usr/lib/systemd/system/kubelet.service.d
             └─10-kubeadm.conf
     Active: active (running) since Mon 2026-11-23 09:12:41 IST; 1 week 0 days ago
       Docs: https://kubernetes.io/docs/
   Main PID: 1187 (kubelet)
      Tasks: 14 (limit: 9387)
     Memory: 61.2M (peak: 78.4M)
```

---

## 2. Where the kubelet Gets Its Work

The kubelet has more than one source of pods, and it merges them into one desired list.

- **The API server:** the main source. The kubelet keeps a watch open for pods whose `spec.nodeName` equals its own node name, so it hears about new pods almost instantly.
- **Static pods:** YAML files in a folder set by `staticPodPath`, which kubeadm sets to `/etc/kubernetes/manifests`. The control plane itself (etcd, kube-apiserver, scheduler, controller manager) starts this way on kubeadm clusters.
- **Its own config:** `/var/lib/kubelet/config.yaml` holds the KubeletConfiguration: cgroup driver, eviction limits, image settings and the runtime socket.

![Architecture of the kubelet on one node. The API server, which holds pods bound to this node, and the static pod folder at /etc/kubernetes/manifests both feed the kubelet, highlighted in yellow, which runs the sync loop and pod workers. The kubelet talks CRI over gRPC to containerd, which manages sandboxes, images and containers, and the kubelet sends status and lease updates back to the API server. containerd uses runc, shown in black, to create the Linux process, and calls a CNI plugin to give the pod an IP.](../images/kubernetes-kubelet-workflow/1796029308554-442922326.png)

*The kubelet sits between the cluster and the node. It never creates processes itself.*

For each static pod the kubelet also creates a read only **mirror pod** in the API server, named after the pod and the node, such as `kube-apiserver-cp-1`. Deleting that mirror pod with kubectl does nothing useful; the kubelet simply recreates it. To remove a static pod, you remove its file.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: node-echo
  namespace: kube-system
spec:
  containers:
    - name: echo
      image: busybox:1.36
      command: ["sh", "-c", "while true; do date; sleep 30; done"]
      resources:
        requests:
          cpu: 10m
          memory: 16Mi
        limits:
          memory: 32Mi
```

*Save this as `/etc/kubernetes/manifests/node-echo.yaml` on a lab node. Within seconds the kubelet starts it, with no kubectl apply involved.*

---

## 3. The Sync Loop and Pod Workers

Inside the kubelet the heart of the work is a loop called `syncLoop`. It waits on several channels at once and reacts to whichever fires first.

| Signal | Where it comes from | What the kubelet does |
|---|---|---|
| Config change | API server watch, static pod folder | Adds, updates or removes pods from its desired list |
| PLEG event | Pod Lifecycle Event Generator relisting the runtime | Notices a container started, died or vanished |
| Sync tick | A timer checking every second | Resyncs pods that are due for a periodic check |
| Housekeeping | A timer about every two seconds | Cleans up pods that were deleted, orphaned volumes and cgroups |
| Probe result | Liveness, readiness and startup probe workers | Restarts a container or flips the Ready condition |

Each pod gets its own **pod worker**, so one slow pod does not block the others. The worker runs `SyncPod`, which compares the desired spec with what the runtime reports and takes only the actions needed.

**PLEG** deserves a special mention. By default it asks the runtime for the list of all containers about once a second and turns the differences into events. If one relist takes longer than three minutes, the kubelet reports `PLEG is not healthy` and the node goes NotReady. A struggling runtime is a classic cause of flapping nodes. Newer Kubernetes versions also offer an Evented PLEG that listens to runtime events, but it is off by default.

---

## 4. Starting a Pod, Step by Step

When a new pod lands on the node, the worker walks through a fixed order. Every runtime action is a CRI call over the socket at `unix:///run/containerd/containerd.sock`.

![Pod start flow in two rows. First row: Pod bound, its nodeName is set. Admit and prepare, which sets up cgroups and volumes. RunPodSandbox, highlighted in yellow, starts the pause container and gets an IP. Second row: PullImage, also yellow, skipped if the image is cached. Create and Start, with init containers first. Finally probes and status, in black, where the pod is Ready.](../images/kubernetes-kubelet-workflow/1796029309242-907365543.png)

*Six steps from a node name to a Ready pod. The image pull is often the slowest.*

1. **Admit:** the kubelet checks the pod fits, for example enough allocatable CPU and memory, and no node pressure blocks it.
2. **Prepare:** it creates the pod cgroup, waits for volumes to attach and mount, and fetches Secrets and ConfigMaps.
3. **RunPodSandbox:** the runtime starts the small pause container that holds the network namespace, and calls the CNI plugin to give it an IP.
4. **PullImage:** only when the image is missing or `imagePullPolicy` says to pull.
5. **CreateContainer and StartContainer:** init containers run one by one to completion, then the app containers start.
6. **Report:** probes begin, and the status manager patches the pod status in the API server.

You can watch the runtime side with `crictl`, which talks to the same CRI socket. On a containerd node the output looks like this:

```bash
sudo crictl pods --name orders-api
sudo crictl ps --pod 8f1c2d3e4a5b6
```

```plaintext
POD ID              CREATED             STATE               NAME                         NAMESPACE           ATTEMPT             RUNTIME
8f1c2d3e4a5b6       3 minutes ago       Ready               orders-api-7d9c8b6f5-x2kqp   prod                0                   (default)
CONTAINER           IMAGE               CREATED             STATE               NAME                ATTEMPT             POD ID              POD
3b7e91c0d2fa4       5c2a9e7d1f8b3       2 minutes ago       Running             orders-api          0                   8f1c2d3e4a5b6       orders-api-7d9c8b6f5-x2kqp
```

---

## 5. Probes, Status and Heartbeats

Once containers run, the kubelet keeps three promises to the cluster.

- **Probes:** it runs liveness, readiness and startup probes itself, from the node. A failed liveness probe means a container restart; a failed readiness probe removes the pod from Service endpoints.
- **Pod status:** the status manager sends container states, restart counts and conditions such as Ready to the API server.
- **Node heartbeats:** the kubelet renews a Lease object in the `kube-node-lease` namespace every 10 seconds, and posts full node status when something changes or at least every 5 minutes.

```bash
kubectl -n kube-node-lease get lease ip-10-0-12-34 -o jsonpath='{.spec.renewTime}{"\n"}'
```

```plaintext
2026-11-30T04:21:17.402118Z
```

If heartbeats stop for longer than the controller manager's node monitor grace period (around 40 to 50 seconds depending on version), the node is marked `Unknown` and tainted unreachable. Pods on it get evicted after their toleration time, which is 300 seconds by default.

---

## 6. Eviction and Image Garbage Collection

The kubelet also protects the node from running out of memory or disk. These are the Linux defaults you will meet most often:

| Setting | Default | What happens when crossed |
|---|---|---|
| memory.available (evictionHard) | 100Mi | MemoryPressure, kubelet evicts pods, BestEffort first |
| nodefs.available (evictionHard) | 10% | DiskPressure, logs and dead containers cleaned, then evictions |
| imagefs.available (evictionHard) | 15% | Unused images deleted, then evictions |
| imageGCHighThresholdPercent | 85 | Image garbage collection starts |
| imageGCLowThresholdPercent | 80 | Image garbage collection stops here |
| serializeImagePulls | true | Images pull one at a time per node |

To see the settings a running kubelet actually uses, ask its config endpoint through the API server:

```bash
kubectl get --raw "/api/v1/nodes/ip-10-0-12-34/proxy/configz" | jq '.kubeletconfig | {serializeImagePulls, maxParallelImagePulls, imageGCHighThresholdPercent, nodeStatusUpdateFrequency}'
```

```plaintext
{
  "serializeImagePulls": true,
  "maxParallelImagePulls": null,
  "imageGCHighThresholdPercent": 85,
  "nodeStatusUpdateFrequency": "10s"
}
```

> **Note**
> 
> Remember that last table row. With the default of serialized pulls, 18 pods that need the same new image on a fresh node all wait in one queue behind a single puller. That single line explains most of Samar's 9 minutes.

---

## 7. Samar's Slow Scale Out, Fixed Properly

On the next match day Samar skipped the scheduler and went straight to the node. `kubectl describe pod` told the story:

```plaintext
Events:
  Type    Reason     Age    From               Message
  ----    ------     ----   ----               -------
  Normal  Scheduled  9m12s  default-scheduler  Successfully assigned prod/orders-api-7d9c8b6f5-x2kqp to ip-10-0-12-34
  Normal  Pulling    9m11s  kubelet            Pulling image "registry.example.in/orders-api:4.2.0"
  Normal  Pulled     52s    kubelet            Successfully pulled image "registry.example.in/orders-api:4.2.0" in 1m58.204s (8m19.611s including waiting). Image size: 2318806016 bytes.
  Normal  Created    52s    kubelet            Created container: orders-api
  Normal  Started    51s    kubelet            Started container orders-api
```

Scheduling took one second. The pull itself took about 2 minutes for a 2.3 GB image, and the waiting added more than 6. Samar fixed it in layers:

1. **Shrink the image:** a multi stage build with a slim JRE base cut the image from 2.3 GB to 410 MB.
2. **Allow parallel pulls:** set `serializeImagePulls: false` with a cap of 3 so a burst of pulls does not choke the disk.
3. **Pre pull on new nodes:** bake the current image into the node image so fresh nodes already have it cached.
4. **Leave disk headroom:** lower the image GC thresholds so old match day images get cleared before DiskPressure.
5. **Roll out safely:** update the kubelet config on one node group, restart the kubelet, verify with `configz`, then roll to the rest.

```yaml
apiVersion: kubelet.config.k8s.io/v1beta1
kind: KubeletConfiguration
serializeImagePulls: false
maxParallelImagePulls: 3
imageGCHighThresholdPercent: 80
imageGCLowThresholdPercent: 70
evictionHard:
  memory.available: "200Mi"
  nodefs.available: "10%"
  nodefs.inodesFree: "5%"
  imagefs.available: "15%"
```

*The changed fields. On kubeadm clusters, put them in the `kubelet-config` ConfigMap in `kube-system` as well, so upgrades do not undo them. Managed node groups take them through their node bootstrap settings.*

When a node misbehaves, a short script like this gives the first picture in seconds:

```bash
#!/usr/bin/env bash
set -euo pipefail
systemctl is-active kubelet
curl -s http://localhost:10248/healthz
echo
sudo crictl info | jq '.status.conditions[] | {type, status}'
sudo journalctl -u kubelet --since "15 min ago" --no-pager | grep -E "E[0-9]{4}" | tail -5
```

*Port 10248 is the kubelet's local health endpoint. The grep pulls recent error lines, which start with E and the date.*

On the following match, new pods went from Scheduled to Ready in 38 seconds, and the first two overs passed without a single failed save.

> 💡 **What changed**
> 
> Samar stopped treating the cluster as one black box. Scheduling and starting are two separate jobs owned by two separate components. Once the kubelet's events and config were part of the checklist, the real bottleneck was obvious.

---

## 8. Common Myths

**✅ Pros**

- Reality: the scheduler only writes a node name; the kubelet starts the pod.
- Reality: the kubelet runs as a host service, and static pods are how it can run the control plane.
- Reality: containerd and runc create processes; the kubelet only asks through CRI.
- Reality: deleting a mirror pod does nothing; remove the manifest file instead.

**❌ Cons**

- Myth: a pod stuck in ContainerCreating is a scheduler problem.
- Myth: the kubelet runs as a pod like everything else.
- Myth: the kubelet itself runs the containers.
- Myth: kubectl delete removes a static pod for good.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Debugging only with kubectl | Kubelet errors never show up in pod logs | Read journalctl -u kubelet on the node |
| Editing config.yaml on one node only | The next upgrade or new node resets it | Change the shared config source and roll it out |
| Mismatched cgroup driver | kubelet fails to start or pods fail to run | Use systemd for both kubelet and containerd |
| Huge images on autoscaled nodes | Pods wait minutes on every scale out | Slim images, parallel pulls, pre pulled node images |
| No resource requests | BestEffort pods are evicted first under pressure | Set requests so pods get a better QoS class |

---

## 10. Interview Questions on This Topic

Kubernetes internals rounds almost always include at least one kubelet question.

| Question | What a strong answer includes |
|---|---|
| What does the kubelet do? | Watches pods for its node, drives the runtime over CRI, probes, status, heartbeats |
| What are static pods? | Files in staticPodPath, mirror pods, how kubeadm runs the control plane |
| Pod stuck in ContainerCreating. Steps? | describe events, image pull, volume mount, CNI errors, kubelet journal |
| Why would a node go NotReady? | kubelet down, PLEG unhealthy, runtime down, CNI not ready, lease not renewed |
| How does eviction work? | evictionHard thresholds, QoS order, image and container garbage collection |

#### A weak answer and a strong one

> The kubelet is the agent that runs pods on the node and talks to the master.

> The kubelet watches the API server for pods bound to its node and also reads static pods from /etc/kubernetes/manifests. Its sync loop gives each pod a worker that calls the runtime over CRI: RunPodSandbox, PullImage, CreateContainer and StartContainer. It runs probes, patches status and renews a node Lease every 10 seconds. I once traced slow pod starts to serialized image pulls using the Pulled event and fixed it with maxParallelImagePulls and smaller images.

The strong answer names the real steps and ends with a measured fix.

---

## 11. Try This Today

Use a free local cluster to watch the kubelet work in about 30 minutes.

- **Create a cluster:** install kind and run `kind create cluster`. Each kind node is a container running a real kubelet.
- **Open the node:** run `docker exec -it kind-control-plane bash`, then `systemctl status kubelet` and `ls /etc/kubernetes/manifests`.
- **Add a static pod:** write the node-echo manifest from section 2 into that folder and watch `kubectl get pods -n kube-system` show a mirror pod.
- **Watch the runtime:** run `crictl pods` and `crictl ps` inside the node, then delete the file and see the pod disappear.
- **Read the config:** use the `configz` command from section 6 and note your image pull and eviction settings.

---

## 12. Key Takeaways

- The scheduler picks a node; the kubelet on that node actually starts, watches and reports the pod.
- Work comes from the API server watch and from static pod files in /etc/kubernetes/manifests.
- The sync loop reacts to config changes, PLEG events, timers and probe results, with one worker per pod.
- Pods start through CRI calls: RunPodSandbox, PullImage, CreateContainer, StartContainer.
- Node health travels as a Lease renewed every 10 seconds, and eviction thresholds protect memory and disk.
- Next up is **kube-proxy Internals**, which shows how Service traffic finds those running pods through iptables, IPVS and nftables rules on every node.
