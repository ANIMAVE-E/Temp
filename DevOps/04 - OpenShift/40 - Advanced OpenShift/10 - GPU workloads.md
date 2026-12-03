# GPU workloads

*OpenShift › Advanced OpenShift*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-gpu-workloads

Vanya ran the ML platform at an edtech company in Bengaluru that had just launched an AI tutor for 4 lakh school students. The data science team trained and tested models on an OpenShift cluster with two GPU worker nodes, `gpu-1` and `gpu-2`, each holding four NVIDIA A100 40GB cards. Those eight GPUs cost the company about ₹19 lakh a month, more than every other node in the cluster put together.

Every Monday the same complaint arrived. Twenty six data scientists opened Jupyter notebooks, each notebook pod asked for one full GPU, the first eight started and the other eighteen sat in `Pending` with `Insufficient nvidia.com/gpu`. The head of data science asked for eight more GPUs, another ₹19 lakh a month. Before signing, the CTO asked Vanya one question: how busy are the GPUs we already have? Vanya pulled a week of metrics. The answer was 11%.

![Map of this topic. A black header node reads GPU workloads on OpenShift and points to six parts in a dashed box. The GPU stack, NFD plus GPU Operator. Sharing one GPU, time slicing and MIG. Requesting a GPU, nvidia.com/gpu in limits. Vanya's idle GPUs, 11% busy with 18 pods waiting. Watching GPUs, DCGM metrics and quotas. Interview questions, what they really ask.](../images/openshift-gpu-workloads/1796028269313-240877839.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What GPU Workloads on OpenShift Means

> 💡 **In one line**
> 
> Running GPU workloads on OpenShift means installing the NVIDIA driver, container toolkit and device plugin on GPU nodes through operators, so pods can ask for `nvidia.com/gpu` the same way they ask for CPU and memory, and then deciding how those expensive cards are shared.

Out of the box the kubelet knows about CPU, memory and storage. It has no idea that a node holds four A100 cards. Something must install a driver that matches the node's kernel, teach CRI-O to pass GPU devices into containers, and tell the scheduler how many GPUs each node has.

On a normal RHEL server you might install the driver with `dnf`. On OpenShift the nodes run Red Hat Enterprise Linux CoreOS (RHCOS), which is image based and updated by the cluster itself. So the driver is built and loaded *in a container*, and an operator rebuilds it whenever an upgrade changes the kernel. Red Hat OpenShift AI, if your company uses it, sits on top of this same stack.

> A GPU that the scheduler cannot see is just very expensive warm metal.

---

## 2. The Stack: Node Feature Discovery and the GPU Operator

Two operators from OperatorHub do the work. Install them in this order.

- **Node Feature Discovery (NFD) Operator:** from Red Hat. It scans node hardware and adds labels. NVIDIA's PCI vendor ID is `10de`, so GPU nodes get `feature.node.kubernetes.io/pci-10de.present=true`.
- **NVIDIA GPU Operator:** a certified operator, installed into the `nvidia-gpu-operator` namespace. You create one `ClusterPolicy` resource, usually named `gpu-cluster-policy`, and the operator deploys everything else on nodes that NFD labelled.

![The GPU stack in two rows. First row, left to right: NFD, Node Feature Discovery, labels GPU nodes. The GPU Operator, in yellow, reads the ClusterPolicy. The driver pod loads the kernel module. Second row, left to right: the container toolkit wires GPUs into CRI-O. The device plugin, in yellow, offers nvidia.com/gpu. In black, the pod gets a GPU and is scheduled like CPU.](../images/openshift-gpu-workloads/1796028270146-182096791.png)

*Each layer depends on the one before it. If the driver pod is not ready, nothing after it works.*

Check that NFD found the cards, then look at what the GPU Operator runs on one node. The outputs below are from an OpenShift 4.20 cluster; your pod names and ages will differ.

```bash
oc get nodes -l feature.node.kubernetes.io/pci-10de.present=true
```

```plaintext
NAME    STATUS   ROLES    AGE   VERSION
gpu-1   Ready    worker   34d   v1.33.5
gpu-2   Ready    worker   34d   v1.33.5
```

```bash
oc get pods -n nvidia-gpu-operator --field-selector spec.nodeName=gpu-1
```

```plaintext
NAME                                          READY   STATUS      RESTARTS   AGE
gpu-feature-discovery-7xq2m                   1/1     Running     0          41m
nvidia-container-toolkit-daemonset-9kq5d      1/1     Running     0          41m
nvidia-cuda-validator-x7m2p                   0/1     Completed   0          38m
nvidia-dcgm-exporter-4wq8n                    1/1     Running     0          41m
nvidia-dcgm-n6v2k                             1/1     Running     0          41m
nvidia-device-plugin-daemonset-h2rzt          1/1     Running     0          41m
nvidia-driver-daemonset-9.6.20251021-0-5bq7x  2/2     Running     0          45m
nvidia-mig-manager-pl9tc                      1/1     Running     0          40m
nvidia-operator-validator-r6xkd               1/1     Running     0          41m
```

| Pod | What it does | Look here when |
|---|---|---|
| nvidia-driver-daemonset | Builds and loads the NVIDIA kernel module for this RHCOS kernel | Nothing else starts after a cluster upgrade |
| nvidia-container-toolkit | Configures CRI-O so containers can see GPU devices | Pods start but CUDA finds no device |
| nvidia-device-plugin | Reports nvidia.com/gpu capacity to the kubelet | Node shows 0 GPUs allocatable |
| gpu-feature-discovery | Adds labels like nvidia.com/gpu.product | nodeSelectors on GPU model do not match |
| nvidia-dcgm-exporter | Exposes GPU metrics on port 9400 | Dashboards are empty |
| nvidia-mig-manager | Splits MIG capable GPUs into slices | MIG config label stays pending or failed |

---

## 3. Requesting a GPU in a Pod

A GPU is an **extended resource**. You put it under `limits`, the request is set to the same value automatically, and you can only ask for whole numbers. Vanya's team also taints GPU nodes so ordinary web pods never land on hardware worth ₹9.5 lakh a month per node.

```bash
oc adm taint nodes gpu-1 gpu-2 nvidia.com/gpu=present:NoSchedule
```

*The GPU Operator's own daemonsets tolerate the nvidia.com/gpu key, so they keep running after the taint.*

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: cuda-vectoradd
  namespace: ds-notebooks
spec:
  restartPolicy: OnFailure
  tolerations:
    - key: nvidia.com/gpu
      operator: Exists
      effect: NoSchedule
  containers:
    - name: vectoradd
      image: nvcr.io/nvidia/k8s/cuda-sample:vectoradd-cuda12.5.0
      securityContext:
        allowPrivilegeEscalation: false
        capabilities:
          drop:
            - ALL
      resources:
        limits:
          nvidia.com/gpu: 1
```

*A small CUDA test that adds two vectors on the GPU. It runs fine under the default restricted-v2 SCC.*

```bash
oc logs cuda-vectoradd -n ds-notebooks
```

```plaintext
[Vector addition of 50000 elements]
Copy input data from the host memory to the CUDA device
CUDA kernel launch with 196 blocks of 256 threads
Copy output data from the CUDA device to the host memory
Test PASSED
Done
```

To see how many GPUs a node offers and which model it has, read the allocatable field and the labels that GPU Feature Discovery added.

```bash
oc get nodes -l feature.node.kubernetes.io/pci-10de.present=true -L nvidia.com/gpu.product -L nvidia.com/gpu.count
```

```plaintext
NAME    STATUS   ROLES    AGE   VERSION   GPU.PRODUCT             GPU.COUNT
gpu-1   Ready    worker   34d   v1.33.5   NVIDIA-A100-SXM4-40GB   4
gpu-2   Ready    worker   34d   v1.33.5   NVIDIA-A100-SXM4-40GB   4
```

---

## 4. Looking at the Cards From the Driver Pod

RHCOS has no `nvidia-smi` on the host. It lives inside the driver container. Vanya ran it on `gpu-1` on a Monday morning with eight notebooks attached.

```bash
POD=$(oc get pods -n nvidia-gpu-operator -l app=nvidia-driver-daemonset --field-selector spec.nodeName=gpu-1 -o name)
oc exec -n nvidia-gpu-operator "$POD" -c nvidia-driver-ctr -- nvidia-smi --query-gpu=index,name,memory.used,memory.total,utilization.gpu --format=csv
```

```plaintext
index, name, memory.used [MiB], memory.total [MiB], utilization.gpu [%]
0, NVIDIA A100-SXM4-40GB, 3914 MiB, 40960 MiB, 7 %
1, NVIDIA A100-SXM4-40GB, 2201 MiB, 40960 MiB, 0 %
2, NVIDIA A100-SXM4-40GB, 5120 MiB, 40960 MiB, 18 %
3, NVIDIA A100-SXM4-40GB, 1876 MiB, 40960 MiB, 3 %
```

Each notebook held a 40 GB card and used 2 to 5 GB of it. Most of the time the data scientist was reading code or writing notes, so the GPU did nothing. The problem was never too few GPUs. It was one GPU per person.

---

## 5. Sharing a GPU With Time Slicing

**Time slicing** tells the device plugin to advertise each physical GPU as several replicas. Pods take turns on the card. It works on any NVIDIA GPU the operator supports, and it needs only a ConfigMap and one patch.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: time-slicing-config
  namespace: nvidia-gpu-operator
data:
  a100-40gb: |-
    version: v1
    sharing:
      timeSlicing:
        resources:
          - name: nvidia.com/gpu
            replicas: 4
```

*Each physical GPU is offered as four nvidia.com/gpu units.*

```bash
oc patch clusterpolicy gpu-cluster-policy --type merge -p '{"spec":{"devicePlugin":{"config":{"name":"time-slicing-config","default":"a100-40gb"}}}}'
```

```plaintext
clusterpolicy.nvidia.com/gpu-cluster-policy patched
```

After the device plugin restarts, `gpu-1` reports 16 allocatable GPUs instead of 4, and the product label gains a `-SHARED` suffix. Vanya tried this on `gpu-1` for one afternoon. Sixteen notebooks started. Then one data scientist loaded a large model, filled the card's memory, and the three other notebooks on that card crashed with `CUDA out of memory`.

> **Note**
> 
> Time slicing shares compute by turns but does **not** split memory or isolate faults. Every replica can use all 40 GB. It suits light inference or CI jobs you trust, not a shared team of people loading random models.

---

## 6. Splitting a GPU With MIG

**Multi Instance GPU (MIG)** is a hardware feature of data centre cards such as the A30, A100 and H100. It cuts one GPU into up to seven instances, each with its own memory and compute. A crash or memory spike in one slice cannot touch another.

| A100 40GB MIG profile | Memory per slice | Slices per GPU | Good for |
|---|---|---|---|
| 1g.5gb | 5 GB | 7 | Notebooks, small inference |
| 2g.10gb | 10 GB | 3 | Medium models, fine tuning experiments |
| 3g.20gb | 20 GB | 2 | Larger inference services |
| 7g.40gb | 40 GB | 1 | Same as a full card |

The GPU Operator's MIG manager applies a layout when you label the node. With the default `single` MIG strategy, slices still appear as `nvidia.com/gpu`, so notebook pods do not change at all. Drain GPU pods from the node first, because the manager stops GPU clients while it reconfigures.

```bash
oc label node gpu-1 nvidia.com/mig.config=all-1g.5gb --overwrite
oc get node gpu-1 -L nvidia.com/mig.config.state -L nvidia.com/gpu.product -L nvidia.com/gpu.count
```

```plaintext
node/gpu-1 labeled
NAME    STATUS   ROLES    AGE   VERSION   MIG.CONFIG.STATE   GPU.PRODUCT                        GPU.COUNT
gpu-1   Ready    worker   34d   v1.33.5   success            NVIDIA-A100-SXM4-40GB-MIG-1g.5gb   28
```

Four cards, seven slices each, 28 schedulable units. Training jobs that need a whole card pin themselves to `gpu-2` with a nodeSelector on `nvidia.com/gpu.product: NVIDIA-A100-SXM4-40GB`, which the MIG node no longer matches.

![Decision flow for sharing a GPU. In black, one GPU, many users. Yellow question: do you need memory isolation, so one crash must not spread? If no, use time slicing, where replicas take turns. If yes, yellow question: is it a MIG capable card of the A30, A100 or H100 class? If yes, use MIG slices such as 1g.5gb. If no, in grey, whole GPUs only, one pod per card.](../images/openshift-gpu-workloads/1796028271057-810523970.png)

*Time slicing shares by turns. MIG shares by walls. Pick based on who is sharing.*

---

## 7. Watching GPU Use and Setting Quotas

Vanya's 11% number came from DCGM. The exporter pod serves metrics on port 9400. Label the operator namespace so the built in OpenShift monitoring stack scrapes it.

```bash
oc label namespace nvidia-gpu-operator openshift.io/cluster-monitoring=true
```

Then, in the console under Observe, Metrics, this query gives the weekly average per card:

```plaintext
avg by (Hostname, gpu) (avg_over_time(DCGM_FI_DEV_GPU_UTIL[7d]))
```

Once cards are split with MIG, per slice utilisation comes from profiling metrics such as `DCGM_FI_PROF_GR_ENGINE_ACTIVE`, because the plain utilisation metric describes the whole card. Finally, Vanya stopped any single project from taking every slice with a quota on the extended resource.

```yaml
apiVersion: v1
kind: ResourceQuota
metadata:
  name: gpu-quota
  namespace: ds-notebooks
spec:
  hard:
    requests.nvidia.com/gpu: "24"
```

*Extended resources can only be limited through the requests. prefix in a quota.*

---

## 8. Vanya's Fix, Step by Step

1. **Measure first:** DCGM showed 11% average utilisation and `nvidia-smi` showed 2 to 5 GB used per 40 GB card.
2. **Taint the GPU nodes:** only pods that tolerate `nvidia.com/gpu` land there.
3. **Test time slicing:** it fit more notebooks but one big model crashed three neighbours, so it was rejected for people.
4. **Split gpu-1 with MIG:** `all-1g.5gb` turned 4 cards into 28 isolated slices for notebooks.
5. **Keep gpu-2 whole:** training jobs select the full A100 product label and get entire cards.
6. **Add quotas and dashboards:** a GPU quota per project and a weekly DCGM panel the CTO can read.

The next Monday all 26 notebooks started in under two minutes and none were Pending. Average utilisation on `gpu-1` rose to 58%, and the request for eight more GPUs was withdrawn. That one decision saved about ₹2.3 crore a year.

> 💡 **What changed**
> 
> No new hardware and no new tool. Vanya changed the unit being handed out, from a whole card per person to a slice sized for the actual work, and made usage visible so the next GPU purchase is decided by data.

---

## 9. Myths and Mistakes

#### Myth vs reality

**✅ Pros**

- Reality: on RHCOS the GPU Operator builds and loads the driver in a container and keeps it matched to the kernel.
- Reality: time slicing shares compute but every replica can use the full card memory.
- Reality: MIG gives each slice its own memory and fault isolation in hardware.
- Reality: low utilisation usually means bad sharing, not too few GPUs.

**❌ Cons**

- Myth: you SSH to each GPU node and install the NVIDIA driver by hand.
- Myth: time slicing gives every pod its own private part of GPU memory.
- Myth: MIG is just time slicing with a different name.
- Myth: Pending GPU pods always mean you must buy more cards.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting nvidia.com/gpu only under requests | The pod is rejected; extended resources need limits | Set it under limits, requests follow |
| Installing the GPU Operator before NFD | No node gets labelled, so no driver pods start | Install NFD and its instance first |
| Leaving GPU nodes untainted | Web pods fill the node and block GPU jobs | Taint with nvidia.com/gpu and add tolerations |
| Time slicing for untrusted users | One big model crashes every neighbour | Use MIG when people share a card |
| Changing MIG layout with pods running | Running jobs are stopped mid training | Drain GPU pods, then relabel the node |

---

## 10. Interview Questions on This Topic

Platform and MLOps roles now ask about GPUs on OpenShift as often as they ask about storage.

| Question | What a strong answer includes |
|---|---|
| How does a pod get a GPU on OpenShift? | NFD labels, GPU Operator, driver, toolkit, device plugin, nvidia.com/gpu in limits |
| Why is the driver a container on OpenShift? | RHCOS is image based; the operator rebuilds it for each kernel |
| Time slicing or MIG? | Time slicing shares by turns without memory isolation; MIG gives hardware slices |
| How do you find idle GPUs? | DCGM exporter on port 9400, utilisation per card in Prometheus, nvidia-smi |
| How do you stop one team taking all GPUs? | Taints, ResourceQuota on requests.nvidia.com/gpu, nodeSelectors on product labels |

#### A weak answer and a strong one

> We install the NVIDIA drivers on the nodes and then pods can use the GPU.

> On OpenShift I install NFD, then the NVIDIA GPU Operator with a ClusterPolicy. It runs the driver as a container for the RHCOS kernel, the toolkit for CRI-O and the device plugin that exposes nvidia.com/gpu. When our 8 A100s were 11% busy with notebooks Pending, I split one node with MIG into 28 slices, kept the other whole for training, and added a GPU quota per project. Nobody waited and we did not buy more cards.

The strong answer names each layer, explains the sharing trade off and backs it with numbers.

---

## 11. Try This Today

You do not need a paid GPU to practise most of this.

- **Read real GPU output:** open a free Google Colab notebook, choose a T4 GPU runtime, and run `!nvidia-smi` and `!nvidia-smi -L`. Name each column you see.
- **See the scheduler refuse:** on OpenShift Local (free with a Red Hat developer account), apply the `cuda-vectoradd` pod above and run `oc describe pod cuda-vectoradd`. Read the `Insufficient nvidia.com/gpu` event and explain why.
- **Practise the configs:** write the time slicing ConfigMap and the ResourceQuota, and check them with `oc apply --dry-run=server -f`.
- **Plan a MIG layout:** for one A100 40GB, write down which profiles you would give to 10 notebook users and 1 inference service.

---

## 12. Key Takeaways

- NFD labels GPU nodes, and the NVIDIA GPU Operator deploys the driver, toolkit, device plugin and DCGM through one ClusterPolicy.
- Pods ask for `nvidia.com/gpu` under limits, in whole numbers, and GPU nodes should be tainted.
- Time slicing shares a card by turns without memory isolation; MIG splits A100 and H100 class cards into isolated slices.
- Measure with DCGM before buying hardware. Vanya turned 8 GPUs at 11% into 28 notebook slices plus 4 training cards.
- Quotas on `requests.nvidia.com/gpu` keep one project from taking every card.
- Next up is **SR-IOV**, which gives pods direct access to slices of a physical network card for very fast, low latency networking.
