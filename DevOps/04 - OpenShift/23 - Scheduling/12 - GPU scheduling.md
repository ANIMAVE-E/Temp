# GPU scheduling

*OpenShift › Scheduling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-gpu-scheduling

Esha was the platform lead at an AI startup in Bengaluru that trained speech recognition models for Indian languages. The company ran OpenShift 4.18 on AWS with four `g5.12xlarge` GPU nodes, each holding four NVIDIA A10G GPUs with 24 GB of memory. Sixteen GPUs in total, costing the company about ₹14 lakh a month.

Yet the data scientists complained every week. Training jobs waited two or three days for a GPU while the monitoring dashboard showed average GPU utilisation of just 18%. Esha dug in and found three problems. Eleven Jupyter notebook pods each held a whole GPU, mostly idle, for weeks. A CPU only API service had landed on a GPU node and used up its CPU, so a training pod could not start there even though the GPUs were free. And one training job asked for GPUs in a way the cluster did not understand, so it never got any.

![Map of this topic. A black header node, GPU scheduling, points to a dashed box with six parts in two rows. Top row: nvidia.com/gpu, a countable resource, in yellow. GPU Operator stack with NFD, driver and device plugin. GPU nodes for GPU work, with taint and selector. Bottom row: sharing one GPU with time slicing and MIG, in yellow. Esha's GPU cluster, 18% use, fixed properly. Interview questions, what they really ask, in grey.](../images/openshift-gpu-scheduling/1796032557710-943405613.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What GPU Scheduling Is

> 💡 **In one line**
> 
> GPU scheduling is how OpenShift places pods that need GPUs: a device plugin advertises each node's GPUs as a countable resource such as `nvidia.com/gpu`, pods request whole units of it, and the scheduler only places a pod where enough free GPUs exist.

To the scheduler, a GPU is just a number on a node, like CPU and memory. The difference is that GPUs are **extended resources**. They are counted in whole units, they cannot be overcommitted, and a GPU given to one container is not available to any other container until that pod ends.

This topic builds on the last two. GPU nodes are the classic dedicated nodes: expensive hardware that should run GPU work and nothing else. Everything you learnt about labels, taints and scheduling constraints applies here, plus a few GPU specific pieces.

---

## 2. How a GPU Becomes Schedulable

A fresh GPU node does not advertise any GPUs. On OpenShift, two operators from OperatorHub do the work: the **Node Feature Discovery (NFD) Operator** from Red Hat and the **NVIDIA GPU Operator**, which is certified for OpenShift.

![Flow from top to bottom. Node Feature Discovery labels the node with the NVIDIA PCI vendor ID 10de. The NVIDIA GPU Operator installs the driver and container toolkit. In yellow, the device plugin advertises 4 nvidia.com/gpu. The scheduler counts free GPUs per node. The final black node: the kubelet assigns a GPU, and the container sees one device.](../images/openshift-gpu-scheduling/1796032558554-318660331.png)

*Without the device plugin, the scheduler has no idea a node has GPUs at all.*

- **NFD:** inspects hardware and adds labels such as `feature.node.kubernetes.io/pci-10de.present=true`. 10de is NVIDIA's PCI vendor ID.
- **GPU Operator:** watches for those labels and, through its `ClusterPolicy` resource, runs DaemonSets for the driver, the container toolkit, the device plugin, GPU feature discovery and the DCGM metrics exporter.
- **Device plugin:** tells the kubelet how many GPUs the node has, and the kubelet publishes that count in the node's capacity.
- **GPU feature discovery:** adds detailed labels such as `nvidia.com/gpu.product` and `nvidia.com/gpu.memory`, which you can use in selectors.

Once both operators are installed and a ClusterPolicy exists, check that the stack is healthy and the GPUs are visible. These outputs are from Esha's cluster; your names and counts will differ.

```bash
oc get pods -n nvidia-gpu-operator
oc get nodes -l nvidia.com/gpu.present=true -o custom-columns='NAME:.metadata.name,GPUS:.status.allocatable.nvidia\.com/gpu,PRODUCT:.metadata.labels.nvidia\.com/gpu\.product'
```

```plaintext
NAME                                       READY   STATUS      RESTARTS   AGE
gpu-feature-discovery-7xq2m                1/1     Running     0          3d
gpu-operator-6d5b8c7f9-lk2pd               1/1     Running     0          3d
nvidia-container-toolkit-daemonset-4wz9t   1/1     Running     0          3d
nvidia-cuda-validator-8hj2k                0/1     Completed   0          3d
nvidia-dcgm-exporter-m2v7c                 1/1     Running     0          3d
nvidia-device-plugin-daemonset-q9r4x       1/1     Running     0          3d
nvidia-driver-daemonset-418.94.202501221327-0-c8n5f   2/2   Running   0   3d
...
NAME                                        GPUS   PRODUCT
ip-10-0-71-14.ap-south-1.compute.internal   4      NVIDIA-A10G
ip-10-0-72-90.ap-south-1.compute.internal   4      NVIDIA-A10G
ip-10-0-91-33.ap-south-1.compute.internal   4      NVIDIA-A10G
ip-10-0-93-58.ap-south-1.compute.internal   4      NVIDIA-A10G
```

> **Note**
> 
> If a GPU node shows no `nvidia.com/gpu` count, look at the driver DaemonSet pod on that node first. A driver that fails to build or load for the node's RHCOS kernel is the most common reason the device plugin never starts.

---

## 3. Requesting a GPU in a Pod

This was the bug in the stuck training job. Someone had written `gpu: 1` under requests, which is not a resource OpenShift knows, so admission rejected the pods and the job never ran. GPUs are requested by their full resource name, in whole numbers, and normally under `limits`. If you also set a request, it must equal the limit.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: asr-train-hindi
  namespace: ml-training
spec:
  backoffLimit: 2
  template:
    spec:
      restartPolicy: Never
      nodeSelector:
        nvidia.com/gpu.product: NVIDIA-A10G
      tolerations:
        - key: nvidia.com/gpu
          operator: Exists
          effect: NoSchedule
      containers:
        - name: train
          image: quay.io/acme-ai/asr-trainer:1.9.0
          args: ["--epochs", "30", "--lang", "hi"]
          resources:
            requests:
              cpu: "8"
              memory: 48Gi
            limits:
              memory: 48Gi
              nvidia.com/gpu: 2
```

*Two whole GPUs, a selector on the GPU model and a toleration for the GPU taint. The request for nvidia.com/gpu defaults to the limit.*

Inside the running pod, the container sees only the GPUs it was given. A quick check with `nvidia-smi`:

```bash
oc exec -n ml-training job/asr-train-hindi -- nvidia-smi --query-gpu=index,name,memory.total,utilization.gpu --format=csv
```

```plaintext
index, name, memory.total [MiB], utilization.gpu [%]
0, NVIDIA A10G, 23028 MiB, 94 %
1, NVIDIA A10G, 23028 MiB, 91 %
```

| Rule | CPU and memory | nvidia.com/gpu |
|---|---|---|
| Fractions allowed | Yes, such as 250m or 512Mi | No, whole numbers only |
| Overcommit | Limits can exceed requests | No, request must equal limit |
| Where you set it | requests and limits | Usually limits only |
| Shared between containers | Yes, through cgroup shares | No, unless time slicing or MIG is set up |
| Pod stuck message | Insufficient cpu or memory | Insufficient nvidia.com/gpu |

---

## 4. Keeping GPU Nodes for GPU Work

The CPU only API that blocked a training pod is the dedicated nodes problem again. Esha tainted every GPU node so that only pods with a matching toleration could land there. The GPU Operator's own DaemonSets tolerate the `nvidia.com/gpu` taint key by default, so the driver and device plugin keep running.

```bash
oc adm taint nodes -l nvidia.com/gpu.present=true nvidia.com/gpu=present:NoSchedule
oc get pods -A -o wide --field-selector spec.nodeName=ip-10-0-71-14.ap-south-1.compute.internal | grep -v nvidia
```

*Taint all GPU nodes in one command, then list the non GPU pods still sitting on one of them. Drain once to move them off.*

For new GPU nodes, put the same taint and labels in the GPU MachineSet template, exactly as you saw for dedicated nodes. Many teams also run GPU MachineSets with the cluster autoscaler and a minimum of zero, so idle GPU nodes do not burn money overnight.

> 💡 **Two separate questions**
> 
> A taint answers *who may use this node*. The `nvidia.com/gpu` request answers *how many GPUs this pod gets*. A pod needs the toleration to enter and the request to receive a GPU. Missing either one means either no placement or a pod on a GPU node with no GPU.

---

## 5. Sharing One GPU: Time Slicing and MIG

A notebook that runs a few cells an hour does not need a whole A10G. NVIDIA gives two ways to share one physical GPU.

![Decision diagram. A black node at the top asks, what does the job need? For training or a large model, the answer is a whole GPU, nvidia.com/gpu of 1 or more. For small or bursty work, a yellow node asks, need memory isolation, for many users and strict SLAs? If yes, use MIG slices on A100 and H100 class GPUs. If no, use time slicing, where pods share GPU memory.](../images/openshift-gpu-scheduling/1796032559328-221641015.png)

*Whole GPUs for heavy training, time slicing for light shared work, MIG when tenants need hard isolation.*

| Mode | How it works | Isolation | GPU support |
|---|---|---|---|
| Whole GPU | One pod owns the device | Full | Any NVIDIA GPU the operator supports |
| Time slicing | Device plugin advertises each GPU several times; processes take turns | None: memory and faults are shared | Most supported GPUs, including A10G and T4 |
| MIG | GPU is split in hardware into slices with their own memory and compute | Hardware level | A100, A30, H100 and newer data centre GPUs |

#### Time slicing

Time slicing is configured with a ConfigMap and a reference in the ClusterPolicy. With `replicas: 4`, each A10G is advertised as four `nvidia.com/gpu` units, so a node with four GPUs reports 16.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: time-slicing-config
  namespace: nvidia-gpu-operator
data:
  a10g: |-
    version: v1
    sharing:
      timeSlicing:
        resources:
          - name: nvidia.com/gpu
            replicas: 4
```

```bash
oc apply -f time-slicing-config.yaml
oc patch clusterpolicies.nvidia.com/gpu-cluster-policy --type merge -p '{"spec":{"devicePlugin":{"config":{"name":"time-slicing-config","default":"a10g"}}}}'
```

*The ClusterPolicy is cluster scoped. The device plugin restarts and the node capacity changes from 4 to 16.*

The catch: all four pods share the same 24 GB of GPU memory and nothing stops one of them from using it all. Time slicing is good for notebooks, demos and light inference, not for jobs with strict latency or memory needs.

#### MIG

Multi Instance GPU splits supported GPUs in hardware. On an H100 80 GB node you could label it `nvidia.com/mig.config=all-1g.10gb`, and the GPU Operator's MIG manager reconfigures each GPU into seven slices with about 10 GB of memory each. With the *single* strategy the slices still appear as `nvidia.com/gpu`; with the *mixed* strategy they appear as names like `nvidia.com/mig-1g.10gb`. Esha's A10G GPUs do not support MIG, so time slicing was the option for them.

---

## 6. Esha's GPU Cluster, Fixed Properly

Esha split the four GPU nodes into two pools and fixed the requests. It took two days, most of it spent agreeing on the pools with the data science team.

1. **Fix the requests:** every training Job now uses `nvidia.com/gpu` under limits, and the stuck job started within minutes.
2. **Taint all GPU nodes** with `nvidia.com/gpu=present:NoSchedule` and drain once, so the CPU only API moved back to normal workers.
3. **Create two pools:** two nodes labelled for training with whole GPUs, two labelled for notebooks.
4. **Enable time slicing on the notebook pool only**, by leaving out the default in the ClusterPolicy and labelling only those nodes, so the training pool keeps whole GPUs.
5. **Move notebooks** to the notebook pool with a selector and one time sliced GPU each, so 8 physical GPUs now serve up to 32 notebooks.
6. **Watch real usage** with the DCGM exporter metric `DCGM_FI_DEV_GPU_UTIL` in Observe, Metrics in the OpenShift console.

```bash
oc label node ip-10-0-91-33.ap-south-1.compute.internal ip-10-0-93-58.ap-south-1.compute.internal nvidia.com/device-plugin.config=a10g --overwrite
oc describe node ip-10-0-91-33.ap-south-1.compute.internal | grep nvidia.com/gpu:
```

*Esha set the ClusterPolicy config with only the ConfigMap name and no default, so only nodes carrying this label get time slicing.*

```plaintext
  nvidia.com/gpu:     16
  nvidia.com/gpu:     16
```

Within a month the training queue went from days to under two hours, average GPU utilisation rose from 18% to 63%, and the team could release one full GPU node. That alone saved about ₹3.5 lakh a month.

---

## 7. Common Myths

**✅ Pros**

- Reality: GPUs are whole units by default; sharing needs time slicing or MIG set up on purpose.
- Reality: the scheduler only sees GPUs once the device plugin advertises them.
- Reality: time slicing shares memory with no isolation, so one pod can starve the others.
- Reality: a toleration lets a pod onto a GPU node but gives it no GPU without a request.

**❌ Cons**

- Myth: you can request half a GPU with nvidia.com/gpu: 0.5.
- Myth: OpenShift detects GPUs on any node out of the box.
- Myth: time slicing gives each pod its own private slice of GPU memory.
- Myth: if a pod runs on a GPU node, it can use the GPUs there.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing gpu: 1 instead of nvidia.com/gpu: 1 | Pod is rejected or gets no GPU | Use the full resource name under limits |
| GPU nodes without a taint | CPU only pods fill CPU and memory on GPU nodes | Taint GPU nodes and drain once |
| Notebooks holding whole GPUs | Expensive GPUs sit idle for weeks | Time slice a notebook pool or use MIG |
| Time slicing the training pool | Large jobs run out of shared GPU memory | Keep whole GPUs for heavy training |
| Ignoring the driver DaemonSet | Node shows zero GPUs and nobody knows why | Check nvidia-driver-daemonset logs on that node |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does OpenShift know a node has GPUs? | NFD labels, GPU Operator, device plugin advertising nvidia.com/gpu |
| Can you request a fraction of a GPU? | No by default; time slicing or MIG, and their trade offs |
| Time slicing versus MIG? | Software sharing without isolation versus hardware slices on A100 and H100 class GPUs |
| A GPU pod is Pending. What do you check? | Insufficient nvidia.com/gpu, taint toleration, selector labels, device plugin health |
| How do you keep CPU pods off GPU nodes? | Taint GPU nodes, toleration only on GPU workloads, taint in the MachineSet |

#### A weak answer and a strong one

> You install the NVIDIA drivers on the node and then pods can use the GPU.

> NFD labels the GPU nodes, the NVIDIA GPU Operator runs the driver, toolkit and device plugin, and the device plugin advertises nvidia.com/gpu so the scheduler can count it. Pods ask for whole GPUs under limits, and GPU nodes are tainted so only GPU work lands there. On our A10G cluster we time sliced a notebook pool and kept whole GPUs for training, which lifted utilisation from 18% to 63%.

The strong answer walks the full path from hardware to scheduler, names the right resource and shows a real trade off between sharing and isolation.

---

## 10. Try This Today

You do not need a GPU to practise the scheduling part. Kubernetes lets an admin advertise any extended resource on a node, which behaves exactly like `nvidia.com/gpu`. Use OpenShift Local or any kind cluster; it takes about 20 minutes.

```bash
oc proxy --port=8001 &
curl --header 'Content-Type: application/json-patch+json' --request PATCH --data '[{"op":"add","path":"/status/capacity/example.com~1gpu","value":"2"}]' http://localhost:8001/api/v1/nodes/crc/status
```

*Advertise two fake GPUs called example.com/gpu on the node named crc. Check the node name first with `oc get nodes`.*

- **Request them:** create three pods, each with `limits: {example.com/gpu: 1}`.
- **Watch the count:** two pods start and the third stays Pending with *Insufficient example.com/gpu* in its events.
- **Free one:** delete a running pod and watch the Pending one get scheduled.
- **Clean up:** remove the fake resource with a JSON patch using `"op":"remove"` on the same path.

---

## 11. Key Takeaways

- GPUs are extended resources: requested as whole units of nvidia.com/gpu, never overcommitted.
- On OpenShift, NFD and the NVIDIA GPU Operator make GPUs visible through the device plugin.
- Taint GPU nodes so only GPU workloads land there, and put the taint in the MachineSet.
- Time slicing shares a GPU without isolation; MIG splits A100 and H100 class GPUs in hardware.
- Measure with DCGM metrics before buying more GPUs; idle whole GPUs are the usual waste.
- Next up is **OpenShift Pipelines**, which starts the CI/CD module with Tekton based pipelines that build, test and deploy your apps inside the cluster.
