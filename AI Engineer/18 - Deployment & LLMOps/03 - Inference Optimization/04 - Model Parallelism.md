# Model Parallelism

*AI Engineer › Deployment & LLMOps › Inference Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/model-parallelism

The previous lesson covered data parallelism splitting data while copying the full model. This lesson covers model parallelism the opposite approach: splitting the model itself across multiple GPUs when it is too large to fit on just one.

![A model too large for one GPU split into layers across GPUs with each GPU holding only a piece of the model](../images/model-parallelism/1785865787963-540529333.png)

*This is what model parallelism does: it splits a model too large for one GPU into pieces with each GPU holding only part of it.*

---

## 1. Introduction

### 1.1 What is it?

Model parallelism means splitting one model across several GPUs so that no single GPU holds all of it. It is an umbrella term with two main forms. Inter layer parallelism puts different layers on different GPUs. Intra layer parallelism splits the maths inside a single layer across GPUs.

This lesson covers the simplest inter layer form often called naive or vertical model parallelism. GPU 0 holds the first block of layers and GPU 1 the next block and so on. Activations travel from one GPU to the next. The next lesson covers the intra layer form called tensor parallelism. Pipeline parallelism later in this module improves on the naive inter layer form.

### 1.2 Why does it exist?

Data parallelism needs the full model gradients and optimizer states on every GPU. With Adam and mixed precision that is about 16 bytes per parameter. A 13B model needs over 200 GB for these alone which no single GPU has. Even for inference a 70B model in bf16 needs about 140 GB of weights. The only way to run such models is to split them.

### 1.3 Why should you learn it?

You will meet naive model parallelism the first time you load a large model with device_map="auto" in Hugging Face. It spreads layers across your GPUs and CPU. Knowing how it works explains why that setup is slow for training. It also explains why tensor parallelism pipeline parallelism and FSDP were invented.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a dabbawala relay in Mumbai. One person collects tiffins from homes. Another carries them on the train. A third delivers them to offices. No one person carries a tiffin the whole way. But while the train carrier is travelling the collector and the delivery person mostly wait. Naive model parallelism splits work the same way and has the same waiting problem.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Chennai team wants to fine-tune a 13B model on two 48 GB GPUs. Weights alone in bf16 take 26 GB and full training state is far bigger. Data parallelism would need the whole thing on each GPU and fails. Splitting the layers across both GPUs lets the model fit. Each GPU then carries half the weights and half the optimizer states.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Data parallelism from the previous lesson makes training faster but needs the full model on every GPU. Model parallelism removes that limit by splitting the model itself. It is often combined with data parallelism in large training runs.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Model parallelism | Splitting one model across several GPUs. Covers both inter layer and intra layer splits |
| Inter layer split | Placing different layers on different GPUs. Also called vertical or naive model parallelism |
| Intra layer split | Splitting the weight matrices of a single layer across GPUs. This is tensor parallelism |
| Stage | The group of consecutive layers placed on one GPU |
| Activation transfer | Sending one stage's output tensor to the GPU of the next stage |
| Idle time or bubble | Time a GPU waits because the stage before or after it is still working |

### 3.2 Fundamental principles

Data parallelism copies the model and splits the data. Model parallelism splits the model and sends the same batch through every piece. Memory per GPU falls roughly in proportion to the number of GPUs. Speed does not improve because the stages run one after another.

Between stages only the activations move. For a transformer that is batch × sequence length × hidden size values per boundary. That is much smaller than the weights. So inter layer splits work even over PCIe links.

![Data parallelism copying the full model and splitting data between GPUs compared with model parallelism splitting the model itself](../images/model-parallelism/1785865789918-717982732.png)

*This comparison is why model parallelism solves a different problem than data parallelism targeting model size rather than data volume.*

### 3.3 Important components

- Stages are consecutive blocks of layers each placed on its own GPU. Each stage holds its own weights gradients and optimizer states.
- Activation transfers move outputs forward between GPUs in the forward pass and gradients backward in the backward pass.
- Partition balance decides speed. The slowest or largest stage sets the pace for the whole model.
- Sequential dependency means stage 2 cannot start until stage 1 finishes. This creates idle time.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split the layers into stages and place each stage on a different GPU.
> - The batch enters stage 0 on GPU 0 which runs its forward pass.
> - The activations are copied to GPU 1 which runs stage 1 and so on to the loss.
> - The backward pass runs in reverse. Each GPU sends gradients for its input back to the previous GPU.
> - Each GPU updates only its own stage's weights.

### 4.2 Internal processing

In PyTorch naive model parallelism is just moving submodules and tensors to different devices. Autograd handles the backward pass across devices automatically. This code uses two GPUs when available and otherwise runs both stages on the CPU so you can try it anywhere.

```python
import copy
import torch
import torch.nn as nn

two_gpus = torch.cuda.device_count() >= 2
dev0 = torch.device("cuda:0" if two_gpus else "cpu")
dev1 = torch.device("cuda:1" if two_gpus else "cpu")

class TwoStageModel(nn.Module):
    def __init__(self, layers):
        super().__init__()
        half = len(layers) // 2
        self.stage0 = nn.Sequential(*layers[:half]).to(dev0)
        self.stage1 = nn.Sequential(*layers[half:]).to(dev1)

    def forward(self, x):
        h = self.stage0(x.to(dev0))
        return self.stage1(h.to(dev1))

torch.manual_seed(0)
layers = [nn.Linear(64, 64) if i % 2 == 0 else nn.ReLU() for i in range(8)] + [nn.Linear(64, 1)]
reference = nn.Sequential(*copy.deepcopy(layers))
split = TwoStageModel(layers)

x = torch.randn(16, 64)
y = torch.randn(16, 1)
nn.functional.mse_loss(reference(x), y).backward()
nn.functional.mse_loss(split(x), y.to(dev1)).backward()

count = lambda m: sum(p.numel() for p in m.parameters())
print("parameters on stage0:", count(split.stage0), "on stage1:", count(split.stage1))
print("same gradients as unsplit model:", torch.allclose(reference[0].weight.grad, split.stage0[0].weight.grad.cpu()))

# Output:
# parameters on stage0: 8320 on stage1: 8385
# same gradients as unsplit model: True
```

Each stage holds about half the parameters. Gradients match the unsplit model exactly so splitting changes where the work happens but not the maths.

![An input data batch passing through layers on the first GPU output sent to the next GPU final output produced after all GPUs](../images/model-parallelism/1785865791457-927446463.png)

*This flow is how model parallelism processes a single input across a model split into pieces on different GPUs.*

### 4.3 Data flow

With naive model parallelism only one GPU works at a time. With K GPUs each one is busy for roughly 1 out of K parts of the step. The simple timeline below assumes forward and backward take the same time per stage. F is a forward pass and B a backward pass.

```python
def naive_timeline(num_gpus):
    rows = []
    total_slots = 2 * num_gpus
    for gpu in range(num_gpus):
        row = ["."] * total_slots
        row[gpu] = "F"
        row[total_slots - 1 - gpu] = "B"
        rows.append(f"GPU{gpu} " + "".join(row))
    busy = 2 / total_slots
    return rows, busy

if __name__ == "__main__":
    for gpus in [2, 4]:
        rows, busy = naive_timeline(gpus)
        print(f"{gpus} GPUs, each busy {busy:.0%} of the step")
        print("\n".join(rows))

# Output:
# 2 GPUs, each busy 50% of the step
# GPU0 F..B
# GPU1 .FB.
# 4 GPUs, each busy 25% of the step
# GPU0 F......B
# GPU1 .F....B.
# GPU2 ..F..B..
# GPU3 ...FB...
```

This idle time is called the bubble. Pipeline parallelism later in this module shrinks it by splitting each batch into micro batches so that stages can work at the same time.

![Main challenge with model parallelism being GPUs waiting for each other in sequence leaving some GPUs idle at times](../images/model-parallelism/1785865793162-370540383.png)

*This is the inefficiency that pipeline parallelism covered later in this module is designed to reduce.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A 32 layer model on 4 GPUs places layers 0 to 7 on GPU 0 layers 8 to 15 on GPU 1 and so on. The embedding sits with the first stage and the output head with the last. Each GPU holds a quarter of the weights. Data flows through the GPUs in order.

![A very large model spanning GPUs each holding different layers data flowing sequentially model too large for one GPU becoming trainable](../images/model-parallelism/1785865794713-588070172.png)

*This end-to-end view is how model parallelism makes previously infeasible model sizes trainable at all.*

### 5.2 Component interaction

- It is the opposite of data parallelism from the previous lesson. The two are often combined. Each model parallel group is copied several times and each copy trains on different data.
- The next lesson covers tensor parallelism which splits individual layers across GPUs so all GPUs work at once.
- Pipeline parallelism later in this module keeps the layer split from this lesson but removes most of the idle time with micro batches.
- FSDP and ZeRO-3 shard each layer's parameters across GPUs and gather them only when needed. They are an alternative when the model just about fits.

### 5.3 Scalability considerations

Memory scales well. With K GPUs each holds about 1 out of K of the model. Throughput does not scale at all with the naive form because only one GPU is busy at a time. That is why large runs never use naive model parallelism on its own. They use pipeline and tensor parallelism instead.

### 5.4 Where it fits in production

Naive layer splitting is common for inference and small scale fine-tuning on a single machine. Hugging Face device_map="auto" does this. Large training jobs use tensor parallelism inside a node pipeline parallelism across nodes and data parallelism on top.

---

## 6. Examples

### 6.1 Beginner example

The code in section 4.2 is the beginner example. Two stages on two devices with tensors moved between them. Try printing the device of h inside forward to see the hand off.

### 6.2 Intermediate example

Hugging Face Accelerate can split a model automatically. With device_map="auto" it fills GPU 0 then GPU 1 then CPU memory. This is naive model parallelism and works for inference and for fine-tuning methods such as QLoRA on a single machine.

```python
import torch
from transformers import AutoModelForCausalLM

model = AutoModelForCausalLM.from_pretrained(
    "Qwen/Qwen2.5-7B",
    dtype=torch.bfloat16,
    device_map="auto",
    max_memory={0: "20GiB", 1: "20GiB", "cpu": "64GiB"},
)
print(model.hf_device_map)
```

hf_device_map shows which layers went to which device. Layers placed on the CPU will be slow so try to keep everything on GPUs.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Meta's Llama 3 paper describes training the 405B model with four kinds of parallelism together. Tensor parallelism splits layers inside a node. Pipeline parallelism splits layer groups across nodes. Context parallelism splits long sequences. Data parallelism through FSDP replicates the whole setup. Naive model parallelism is the starting idea behind the pipeline part.

---

## 7. Code Implementation

### 7.1 Complete implementation

The old version multiplied a number by 2 and added 5 to imitate two GPUs. Here is a complete training loop with a model split into K stages across available devices. It trains a small regression task and reports parameters and output per stage.

```python
import torch
import torch.nn as nn

def available_devices(k):
    n = torch.cuda.device_count()
    return [torch.device(f"cuda:{i % n}") if n else torch.device("cpu") for i in range(k)]

class StagedModel(nn.Module):
    def __init__(self, num_stages, hidden=64, layers_per_stage=2):
        super().__init__()
        self.devices = available_devices(num_stages)
        self.stages = nn.ModuleList()
        for s, device in enumerate(self.devices):
            in_dim = 8 if s == 0 else hidden
            blocks = [nn.Linear(in_dim, hidden), nn.ReLU()]
            for _ in range(layers_per_stage - 1):
                blocks += [nn.Linear(hidden, hidden), nn.ReLU()]
            if s == num_stages - 1:
                blocks.append(nn.Linear(hidden, 1))
            self.stages.append(nn.Sequential(*blocks).to(device))

    def forward(self, x):
        for stage, device in zip(self.stages, self.devices):
            x = stage(x.to(device))
        return x

if __name__ == "__main__":
    torch.manual_seed(0)
    model = StagedModel(num_stages=3)
    optimizer = torch.optim.Adam(model.parameters(), lr=1e-2)
    x = torch.randn(256, 8)
    y = x.sum(dim=1, keepdim=True)

    for step in range(300):
        pred = model(x)
        loss = nn.functional.mse_loss(pred, y.to(pred.device))
        optimizer.zero_grad()
        loss.backward()
        optimizer.step()

    for i, (stage, device) in enumerate(zip(model.stages, model.devices)):
        print(f"stage {i} on {device}: {sum(p.numel() for p in stage.parameters())} parameters")
    print(f"final loss: {loss.item():.4f}")

# Output on a CPU only machine:
# stage 0 on cpu: 4736 parameters
# stage 1 on cpu: 8320 parameters
# stage 2 on cpu: 8385 parameters
# final loss: 0.0004
```

### 7.2 Code explanation

- available_devices returns one device per stage. With fewer GPUs than stages it reuses them and on a CPU only machine all stages run on the CPU.
- StagedModel builds each stage on its own device. forward moves the activation to the next stage's device before calling it.
- Autograd sends gradients back across devices automatically and the single Adam optimizer updates every stage's parameters on their own device.
- The output shows stage 0 is smaller because its first layer takes 8 inputs. In a real model you would rebalance so every stage does similar work.

### 7.3 Best coding practices

- Balance stages by compute and memory not by layer count alone. Embeddings and output heads are large and often need their own share.
- Move activations with .to(device, non_blocking=True) on pinned or GPU memory to overlap copies with compute.
- For inference or QLoRA on one machine use device_map="auto" with max_memory instead of placing layers by hand.
- For real multi GPU training prefer FSDP or a pipeline schedule over naive splitting because naive splitting leaves most GPUs idle.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch itself where moving submodules to different devices is enough for naive model parallelism.
- Hugging Face Accelerate with device_map for automatic layer placement across GPUs and CPU.
- Megatron-LM from NVIDIA which implements tensor and pipeline model parallelism for large transformers.
- DeepSpeed which offers pipeline parallelism and ZeRO sharding.

### 8.2 Frameworks

PyTorch's torch.distributed.pipelining and tensor parallel APIs and NVIDIA NeMo build on these ideas. JAX handles model sharding through its sharding and pjit style APIs where you describe how each array is split across devices.

### 8.3 Tools

nvidia-smi or nvitop shows memory and utilisation per GPU. In a naive split you will see one GPU busy at a time. model.hf_device_map shows the placement chosen by Accelerate. The PyTorch profiler shows time spent copying activations between devices.

### 8.4 When to use each

| Situation | Choice |
|---|---|
| Model fits on one GPU for training | Data parallelism |
| Large model inference or QLoRA fine-tune on one multi GPU machine | Naive split with device_map="auto" |
| Single layers too large or need all GPUs busy inside a node | Tensor parallelism |
| Very deep model across many nodes | Pipeline parallelism with micro batches |
| Model just about fits and you want simple code | FSDP or ZeRO-3 |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Lets you train or run models larger than any single GPU's memory.
- Simple to implement in PyTorch by placing layers on different devices.
- Only activations cross GPU boundaries so it works without very fast interconnects.
- Can be combined with data parallelism and other techniques.

### 9.2 Drawbacks

- With K GPUs each is busy only about 1 out of K of the time in the naive form.
- No speedup over one GPU. It only adds memory.
- Unbalanced stages make the slowest GPU the bottleneck.
- Manual placement code is fragile when the model or hardware changes.

### 9.3 Trade-offs

Naive model parallelism buys memory and pays with idle GPUs. Pipeline parallelism buys back most of the idle time with micro batches and some extra memory. Tensor parallelism keeps every GPU busy but needs very fast links. FSDP gets memory savings while staying data parallel but sends more data over the network.

### 9.4 Common mistakes

- Expecting more GPUs to make a naive split faster. It only makes the model fit.
- Forgetting to move the labels to the last stage's device which raises a device mismatch error in the loss.
- Letting device_map="auto" spill layers to the CPU without noticing. Training then becomes very slow.
- Splitting by number of layers when one stage holds a huge embedding or output layer.

---

## 10. Best Practices

### 10.1 Industry standards

Large scale training combines several kinds of parallelism. A common pattern is tensor parallelism inside a node pipeline parallelism across nodes and data parallelism or FSDP on top. Naive layer splitting alone is mainly used for inference and small fine-tunes.

### 10.2 Optimization techniques

Use pipeline schedules with micro batches to overlap stages. Keep each stage on GPUs with fast links. Combine with bf16 and gradient checkpointing so fewer stages are needed.

### 10.3 Performance recommendations

Measure time per stage with the profiler and move layers from the slowest stage to its neighbours. Aim for each stage to take about the same time. Use as few stages as memory allows because every extra stage adds idle time and transfers.

---

## 11. Real Company Usage

### 11.1 Google

Google's 2019 GPipe paper introduced pipeline parallelism to fix the idle time of naive model parallelism. Google trains large models on TPU pods using JAX sharding that splits models across chips.

### 11.2 NVIDIA

NVIDIA's 2019 Megatron-LM paper introduced intra layer tensor model parallelism for transformers. Megatron-LM is widely used for training large language models with tensor and pipeline parallelism.

### 11.3 Meta

Meta's Llama 3 paper describes 4D parallelism combining tensor pipeline context and data parallelism to train the 405B model on thousands of GPUs.

### 11.4 Hugging Face

Hugging Face Accelerate's big model inference feature uses device_map to split layers across GPUs and CPU. This is naive model parallelism and is how many people first run large models.

### 11.5 Amazon

AWS SageMaker offers a model parallelism library that supports tensor and pipeline parallelism for training large models.

### 11.6 Microsoft

Microsoft's DeepSpeed supports pipeline parallelism and works with Megatron-LM in the Megatron-DeepSpeed project used to train large models.

### 11.7 Production architecture

A typical large run uses tensor parallelism across the 8 GPUs of a node. It uses pipeline parallelism across a few nodes and data parallelism across many copies of that group. Smaller teams on one machine usually prefer FSDP or a device_map split.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a stage balancer. Take the StagedModel from section 7.1 and time each stage's forward and backward. Then move layers between stages until the stage times are close.

### 12.2 Step-by-step implementation

1. Start from the code in section 7.1 with 3 stages.
2. Add forward hooks or timers around each stage call to measure its time.
3. Print parameters and time per stage.
4. Change how many layers each stage gets and rerun until the slowest stage is within about 10 percent of the fastest.
5. Compare your balanced split with the timeline in section 4.3 to see that balance helps but idle time remains.

### 12.3 Production-ready approach

In production do not hand write stage placement for training. Use device_map for inference and fine-tunes on one machine. Use FSDP when the model just about fits. Use Megatron-LM DeepSpeed or PyTorch pipelining with micro batches for real model parallel training.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

RuntimeError: Expected all tensors to be on the same device is the most common bug. It happens when the input labels or a skip connection stay on the wrong GPU. Another bug is silent CPU offloading by device_map which makes training many times slower.

### 13.2 Debugging techniques

Print tensor.device at each stage boundary. Check model.hf_device_map for layers on cpu or disk. Run one step under the PyTorch profiler and look for large device to device copies or stages with long idle gaps.

### 13.3 Monitoring

Watch per GPU utilisation. In naive model parallelism a pattern where GPUs take turns at high utilisation is expected. One GPU far busier than the rest means the split is unbalanced.

### 13.4 Logging

Log the stage to device mapping and parameter counts per stage. Without it a checkpoint saved from one split can be hard to reload on different hardware.

### 13.5 Security

Model parallel jobs often load very large checkpoints from shared storage. Load weights in safetensors format rather than pickle files from untrusted sources because pickle can run arbitrary code when loaded.

### 13.6 Cost optimization

Naive model parallelism pays for K GPUs but uses about one at a time. If the model fits with quantisation LoRA or FSDP that is usually cheaper. If it does not use pipeline scheduling so you pay for GPUs that actually work.

---

## 14. Summary

### 14.1 Key takeaways

- Model parallelism splits one model across GPUs. Inter layer splits place layers on different GPUs and intra layer splits divide each layer.
- Naive inter layer splitting lets a large model fit but gives no speedup.
- With K GPUs each is busy only about 1 out of K of the time. This idle time is the bubble.
- Pipeline and tensor parallelism are the practical forms used in large training runs.

### 14.2 Important points to remember

- Data parallelism splits data. Model parallelism splits the model. Large runs combine both.
- device_map="auto" in Hugging Face is naive model parallelism.
- Balance stages by time and memory not just layer count.
- The next lesson covers tensor parallelism which splits individual layers across GPUs so they all work at once.

### 14.3 Quick revision

Model parallelism splits a model across GPUs. The naive form places groups of layers on different GPUs and passes activations between them. It lets huge models fit but each GPU sits idle most of the time. The next lesson covers tensor parallelism which splits individual layers across GPUs so they all work at once.

